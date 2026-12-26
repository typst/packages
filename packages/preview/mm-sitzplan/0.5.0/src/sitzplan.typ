#import "internal/check.typ": fail, check-named, check-type, check-positional
#import "geometry.typ": analyze-layout, is-desk, is-seat, layout-matrix, table-cells

// Zellmaße gehen unverändert an `grid(columns:, rows:)`.
#let _track = (length, ratio, relative, fraction)

/// Zeichnet den Sitzplan eines Klassenraums aus einem Layout-String.
///
/// Der Layout-String verwendet folgende Zeichen:
///
/// / `X`, auch `x`, `.`, `_`: freier Platz (unsichtbar)
/// / `T`: ein Sitzplatz; über Kanten zusammenhängende `T` bilden
///   automatisch einen Gruppentisch
/// / `1`–`9`, `a`–`z`, `A`–`Z`: ein Sitzplatz mit ausdrücklicher
///   Tischzugehörigkeit; gleiches Zeichen = gleicher Gruppentisch
///   (nützlich für Blocktische mit Kopfplätzen, die sich im Raster
///   nur diagonal berühren)
/// / `o`, auch `O`, `#`: Tischfläche ohne Sitzplatz
/// / `P`: Teil des Lehrerpults; alle `P`-Zeichen werden zu einem
///   einzigen Block zusammengeführt
///
/// Leerraum am Zeilenanfang und -ende wird ignoriert, eingerückte
/// mehrzeilige Strings funktionieren also unverändert.
///
/// Die Namen werden *vor* der Drehung zeilenweise (links→rechts, oben→unten)
/// auf die Sitzplätze verteilt und drehen sich anschließend mit dem Layout mit.
///
/// - layout (str): Mehrzeiliger String mit dem Raumlayout.
/// - names (array): Namen, die auf die Sitzplätze verteilt werden.
/// - cell-width (length, ratio, relative, fraction, auto): Breite einer
///   einzelnen Tischzelle (Spaltenmaß des Rasters).
/// - cell-height (length, ratio, relative, fraction, auto): Höhe einer
///   einzelnen Tischzelle (Zeilenmaß des Rasters).
/// - seat-fill (color): Füllfarbe der Sitzplätze.
/// - desk-fill (color): Füllfarbe des Lehrerpults.
/// - desk-label (content, str, none): Beschriftung des Lehrerpults, etwa
///   `[Teacher]` in einem englischen Dokument; `none` lässt sie weg.
/// - table-fill (auto, color, gradient, tiling, none): Füllung der Tischplatte,
///   auf der die Sitzplätze eines Gruppentisches liegen. `auto` leitet sie aus `seat-fill`
///   ab, `none` schaltet sie ab.
/// - number (bool): Platznummern klein mit anzeigen. Diese Nummern sind
///   es, die in der Vorgabe `fixed` von `sitzordnung` verwendet werden.
/// - rotation (angle): Drehung im Uhrzeigersinn: `0deg`, `90deg`, `180deg`
///   oder `270deg`.
/// - ..rest (arguments): fängt unbekannte Namen ab, nimmt nichts an
/// -> content
#let sitzplan(
  layout,
  names: (),
  cell-width: 2cm,
  cell-height: 1.2cm,
  seat-fill: rgb("#eef4fb"),
  desk-fill: rgb("#25364a"),
  desk-label: [Pult],
  table-fill: auto,
  number: false,
  rotation: 0deg,
  ..rest,
) = {
  check-positional(
    "mm-sitzplan",
    "sitzplan",
    rest,
    hint: "nur das Layout steht vorn – die Namen als `names: (…)` schreiben",
  )
  check-named(
    "mm-sitzplan",
    "sitzplan",
    rest,
    allowed: ("names", "cell-width", "cell-height", "seat-fill", "desk-fill", "desk-label", "table-fill", "number", "rotation"),
  )
  check-type("mm-sitzplan", "sitzplan", "layout", layout, str, example: "\"TT.TT\\n..P..\"")
  check-type("mm-sitzplan", "sitzplan", "names", names, array, example: "(\"Anna\", \"Ben\")")
  for (name, wert, beispiel) in (("cell-width", cell-width, "2cm"), ("cell-height", cell-height, "1.2cm")) {
    if wert != auto and type(wert) not in _track {
      fail(
        "mm-sitzplan",
        "sitzplan",
        "`" + name + "` erwartet eine Länge, einen Anteil, einen Bruchteil (`fr`) oder `auto`, bekam `"
          + repr(wert) + "` (" + str(type(wert)) + ") – zum Beispiel `" + beispiel + "`",
      )
    }
  }
  check-type("mm-sitzplan", "sitzplan", "seat-fill", seat-fill, color, example: "rgb(\"#eef4fb\")")
  check-type("mm-sitzplan", "sitzplan", "desk-fill", desk-fill, color, example: "rgb(\"#25364a\")")
  check-type("mm-sitzplan", "sitzplan", "desk-label", desk-label, (content, str, none), example: "[Pult]")
  check-type("mm-sitzplan", "sitzplan", "table-fill", table-fill, (color, gradient, tiling, auto, none), example: "luma(85%)")
  check-type("mm-sitzplan", "sitzplan", "number", number, bool)
  check-type("mm-sitzplan", "sitzplan", "rotation", rotation, angle, example: "90deg")
  // Vierteldrehungen im Uhrzeigersinn; jede andere Angabe ist ein Fehler
  let grad = calc.rem(calc.rem(calc.round(rotation.deg(), digits: 6), 360) + 360, 360)
  if grad not in (0, 90, 180, 270) {
    fail(
      "mm-sitzplan",
      "sitzplan",
      "`rotation: " + repr(rotation) + "` ist keine Vierteldrehung – erlaubt: `0deg`, `90deg`, `180deg`, `270deg`",
    )
  }

  // ── Matrixrotation ──────────────────────────────────────────────────

  // Einmalige 90°-Uhrzeigersinn-Rotation
  let rotate-90cw(m) = {
    let nrows = m.len()
    if nrows == 0 { return m }
    let ncols = m.at(0).len()
    range(ncols).map(c => range(nrows).map(r => m.at(nrows - 1 - r).at(c)))
  }

  let rotate-matrix(m, times) = {
    range(times).fold(m, (acc, _) => rotate-90cw(acc))
  }

  // ── Layout einlesen ─────────────────────────────────────────────────

  let char-matrix = layout-matrix(layout)
  if char-matrix.len() == 0 { return }

  // Tischflächen bestimmen: freie Zellen zwischen Sitzplätzen desselben
  // Gruppentisches werden als Tischkörper gezeichnet.
  let raum = analyze-layout(layout, caller: "sitzplan")
  let koerper = if table-fill == none { (:) } else { table-cells(raum) }

  // Überzählige Namen fielen sonst still weg
  let seat-count = char-matrix.flatten().filter(is-seat).len()
  let zu-viel = names.slice(calc.min(names.len(), seat-count)).filter(n => n not in ("", none, []))
  if zu-viel.len() > 0 {
    fail(
      "mm-sitzplan",
      "sitzplan",
      str(names.len()) + " Namen, aber nur " + str(seat-count) + " Sitzplätze im Layout – Plätze ergänzen oder die Liste kürzen",
    )
  }

  let orig-rows = char-matrix.len()
  let orig-cols = char-matrix.at(0).len()

  // ── Namen VOR der Rotation zuweisen ────────────────────────────────
  // Ergebnis: Matrix aus (kind, name, nummer, tisch)-Tupeln mit kind ∈ seat | desk | table | free

  let full-matrix = ()
  let idx = 0
  for r in range(orig-rows) {
    let row = ()
    for c in range(orig-cols) {
      let ch = char-matrix.at(r).at(c)
      if is-seat(ch) {
        let name = if idx < names.len() { names.at(idx) } else { "" }
        row.push(("seat", name, idx, raum.seats.at(idx).table))
        idx += 1
      } else if is-desk(ch) {
        row.push(("desk", "", -1, none))
      } else if str(r) + "-" + str(c) in koerper {
        row.push(("table", "", -1, none))
      } else {
        row.push(("free", "", -1, none))
      }
    }
    full-matrix.push(row)
  }

  // ── Rotation anwenden ──────────────────────────────────────────────

  let times = int(grad / 90)
  let rotated = rotate-matrix(full-matrix, times)

  let nrows = rotated.len()
  let ncols = rotated.at(0).len()

  // Bei 90°/270° Breite und Höhe tauschen
  let (zell-breite, zell-hoehe) = if calc.rem(times, 2) == 1 {
    (cell-height, cell-width)
  } else {
    (cell-width, cell-height)
  }

  let fuellung = if table-fill == auto { seat-fill.darken(12%).saturate(12%) } else { table-fill }

  // ── P-Block Bounding-Box ermitteln ─────────────────────────────────
  // Alle zusammenhängenden P-Zeichen werden als EIN Block mit
  // colspan + rowspan dargestellt.

  let p-info = range(nrows).fold(
    (min-r: nrows, max-r: -1, min-c: ncols, max-c: -1, has-p: false),
    (state, r) => {
      range(ncols).fold(state, (s, c) => {
        if rotated.at(r).at(c).at(0) == "desk" {
          (
            min-r: calc.min(s.min-r, r),
            max-r: calc.max(s.max-r, r),
            min-c: calc.min(s.min-c, c),
            max-c: calc.max(s.max-c, c),
            has-p: true,
          )
        } else { s }
      })
    },
  )

  // Rechtecke des Pults. Üblich ist ein Block über alle P. Lägen darin
  // Sitzplätze, würden sie samt Namen verdeckt; dann wird das Pult in die
  // Rechtecke zerlegt, die wirklich aus P bestehen.
  let feld(r, c) = str(r) + "-" + str(c)
  let ist-p(r, c) = rotated.at(r).at(c).at(0) == "desk"
  let p-bloecke = ()
  if p-info.has-p {
    let verdeckt = range(p-info.min-r, p-info.max-r + 1).any(r => {
      range(p-info.min-c, p-info.max-c + 1).any(c => rotated.at(r).at(c).at(0) == "seat")
    })
    if not verdeckt {
      p-bloecke.push((
        r: p-info.min-r,
        c: p-info.min-c,
        h: p-info.max-r - p-info.min-r + 1,
        b: p-info.max-c - p-info.min-c + 1,
        text: true,
      ))
    } else {
      let fertig = (:)
      for r in range(nrows) {
        for c in range(ncols) {
          if not ist-p(r, c) or feld(r, c) in fertig { continue }
          let b = 1
          while c + b < ncols and ist-p(r, c + b) and feld(r, c + b) not in fertig { b += 1 }
          let h = 1
          while r + h < nrows and range(c, c + b).all(x => ist-p(r + h, x) and feld(r + h, x) not in fertig) { h += 1 }
          // Beschriftet wird je zusammenhängendem Pult nur das erste Rechteck
          let nachbarn = range(c, c + b).map(x => (r - 1, x)) + range(r, r + h).map(y => (y, c - 1)) + range(r, r + h).map(y => (y, c + b))
          p-bloecke.push((r: r, c: c, h: h, b: b, text: not nachbarn.any(n => feld(..n) in fertig)))
          for y in range(r, r + h) {
            for x in range(c, c + b) { fertig.insert(feld(y, x), true) }
          }
        }
      }
    }
  }
  // Zelle → Block; nur die linke obere Zelle zeichnet ihn
  let p-zellen = (:)
  for p in p-bloecke {
    for y in range(p.r, p.r + p.h) {
      for x in range(p.c, p.c + p.b) { p-zellen.insert(feld(y, x), p) }
    }
  }

  // ── Tischplatten ───────────────────────────────────────────────────
  // Jede Zelle zeichnet ihr Stück der Platte; zu Nachbarn desselben Tisches
  // läuft es durch, sonst bleibt ein schmaler Rand mit runder Ecke.

  // Bei `auto` richtet sich die Zelle nach dem Namen, nicht umgekehrt:
  // dann füllt die Farbe die ganze Zelle, ohne Platte und runde Ecken.
  let schlicht = zell-breite == auto or zell-hoehe == auto

  let verbunden(r, c, dr, dc) = {
    let (y, x) = (r + dr, c + dc)
    if y < 0 or y >= nrows or x < 0 or x >= ncols { return false }
    let a = rotated.at(r).at(c)
    let b = rotated.at(y).at(x)
    if a.at(0) not in ("seat", "table") or b.at(0) not in ("seat", "table") { return false }
    a.at(0) == "table" or b.at(0) == "table" or a.at(3) == b.at(3)
  }

  let belegt(r, c, dr, dc) = {
    let (y, x) = (r + dr, c + dc)
    y >= 0 and y < nrows and x >= 0 and x < ncols and rotated.at(y).at(x).at(0) != "free"
  }

  // Rand der Platte je Seite (Abstand zur Zelle, Abstand zum Platz); die
  // Summe ist immer 2pt, damit alle Plätze gleich groß sind.
  // Durchlaufende Kanten überlappen etwas, sonst blitzt eine Haarlinie durch.
  let platte(r, c, body) = {
    let seiten = (top: (-1, 0), bottom: (1, 0), left: (0, -1), right: (0, 1))
    let an = (:)
    let aussen = (:)
    let innen = (:)
    for (seite, d) in seiten {
      let v = verbunden(r, c, ..d)
      let m = if v { -0.3pt } else if belegt(r, c, ..d) { 0.6pt } else { -1pt }
      an.insert(seite, v)
      aussen.insert(seite, m)
      innen.insert(seite, 2pt - m)
    }
    let ecke(a, b) = if an.at(a) or an.at(b) { 0pt } else { 5pt }
    pad(..aussen, block(
      width: 100%,
      height: 100%,
      fill: fuellung,
      radius: (
        top-left: ecke("top", "left"),
        top-right: ecke("top", "right"),
        bottom-left: ecke("bottom", "left"),
        bottom-right: ecke("bottom", "right"),
      ),
      inset: innen,
      body,
    ))
  }

  // ── Rasterzellen aufbauen ──────────────────────────────────────────
  // Zellen in Lesereihenfolge (zeilenweise); Positionen, die vom
  // P-Block per rowspan/colspan abgedeckt werden, werden übersprungen.

  let cells = range(nrows).fold((), (acc, r) => {
    range(ncols).fold(acc, (a, c) => {
      let entry = rotated.at(r).at(c)
      let kind = entry.at(0)
      let name = entry.at(1)
      let nummer = entry.at(2)

      // Liegt diese Zelle in einem Pultblock?
      let p = p-zellen.at(feld(r, c), default: none)
      let in-p-box = p != none
      let is-p-origin = in-p-box and p.r == r and p.c == c

      if in-p-box and not is-p-origin {
        // Von rowspan/colspan des P-Blocks abgedeckt → überspringen
        a
      } else if is-p-origin {
        // P-Block emittieren
        a + (grid.cell(
          colspan: p.b,
          rowspan: p.h,
          ..if schlicht { (fill: desk-fill, align: center + horizon, inset: 3pt) } else { (inset: 1pt) },
          {
            let schild = if p.text and desk-label != none {
              text(fill: if desk-fill.luma().components().first() < 60% { white } else { black }, weight: "bold", size: 0.85em, desk-label)
            }
            if schlicht { schild } else {
              block(width: 100%, height: 100%, fill: desk-fill, radius: 5pt, align(center + horizon, schild))
            }
          },
        ),)
      } else if kind == "seat" {
        let inhalt = {
          if number {
            place(top + left, text(size: 0.5em, fill: seat-fill.darken(55%), str(nummer)))
          }
          set par(leading: 0.4em, justify: false)
          align(center + horizon, text(size: 0.8em, hyphenate: false, name))
        }
        let linie = 0.6pt + seat-fill.darken(35%)
        a + (if schlicht {
          grid.cell(fill: seat-fill, stroke: linie, inset: 3pt, inhalt)
        } else {
          grid.cell(inset: 0pt, platte(r, c, block(
            width: 100%, height: 100%, fill: seat-fill, stroke: linie, radius: 3pt, inset: 2.5pt, inhalt,
          )))
        },)
      } else if kind == "table" {
        a + (if schlicht { grid.cell(fill: fuellung, []) } else { grid.cell(inset: 0pt, platte(r, c, [])) },)
      } else {
        // freier Platz
        a + (grid.cell(
          fill: none,
          stroke: none,
          [],
        ),)
      }
    })
  })

  grid(
    columns: (zell-breite,) * ncols,
    rows: (zell-hoehe,) * nrows,
    gutter: if schlicht { 2pt } else { 0pt },
    ..cells,
  )
}

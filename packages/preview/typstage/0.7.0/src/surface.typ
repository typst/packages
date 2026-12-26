// Schreibfläche: ein Rahmen mit Raster, auf den während des Vortrags mit dem
// Stift geschrieben wird. Und das Raster selbst, das auch die Tafel trägt.

#import "annotations.typ": gueltige-striche, striche-satz
#import "config.typ": doc-word, margins
#import "internal.typ": (deck-info, ergaenzung-stand, ist-html, name-of,
                         nackt, szene-pruefen, track, umgebungs-block, wirkung-pruefen)
#import "palettes.typ": contrast
#import "notes.typ": loesung-merken, privat-pruefen
#import "richtung.typ": am-ende
#import "themes.typ": font-args
#import "zustand.typ": theme-state

// ── Raster ──────────────────────────────────────────────────────────────────

// Alle Linien einer Lage als ein Pfad: sechzig einzelne machten die HTML groß.
#let gitter(xs, ys, w, h, strich) = place(top + left, curve(stroke: strich, fill: none,
  ..xs.map(x => (curve.move((x, 0pt)), curve.line((x, h)))).flatten(),
  ..ys.map(y => (curve.move((0pt, y)), curve.line((w, y)))).flatten()))

#let linien-grenze = 200

// Jede wievielte Linie eine Zahl trägt: so viele, dass die Zahlen nebeneinander
// passen, und dann solche, die man liest -- 1, 2 oder 5 mal Zehnerpotenz.
#let jede-wievielte(schritt, abstand, platz) = {
  let rund(z) = {
    let m = z / calc.pow(10.0, calc.floor(calc.log(z) + 1e-9))
    (1, 2, 5).any(r => calc.abs(m - r) < 1e-6)
  }
  let n = 1
  while n < 1000 and (abstand * n < platz or n > 1 and not rund(n * schritt)) { n += 1 }
  n
}

/// Das Raster in einem Feld von `w` mal `h`, linke obere Ecke im Ursprung. Die
/// einzige Stelle, die eines zeichnet: Fläche und Tafel, HTML und Papier.
///
/// `farben` ist `(ink: .., boden: ..)`. Mit einem Maß ohne Ende kommt `none`:
/// `track` und `leinwand-mass` messen mit unendlicher Höhe, und ein Raster
/// darin bricht die Übersetzung ab.
#let raster(grund, w, h, farben, cell: 22pt, size: 13pt) = {
  let (ink, boden) = farben
  let endlos = float.inf * 1pt
  if grund == none or w == endlos or h == endlos or w <= 0pt or h <= 0pt { return none }
  let fein = (paint: color.mix((ink, 22%), (boden, 78%)), thickness: 0.5pt, dash: none)
  let reihe(n, start, schritt) = range(n).map(i => start + i * schritt)
  let genug(n) = assert(n <= linien-grenze, message:
    "typstage: this grid would need " + str(n) + " lines in one direction, more "
    + "than " + str(linien-grenze) + ". Give it a larger cell or step.")
  // Waagerecht gehen die Zellen glatt auf, der senkrechte Rest verteilt sich.
  let spalten = calc.max(1, int(calc.round(w / cell)))
  let c = w / spalten
  let zeilen = int(calc.floor(h / c + 1e-6))
  let oben = (h - zeilen * c) / 2
  if grund == "squares" {
    genug(spalten)
    genug(zeilen)
    gitter(reihe(spalten + 1, 0pt, c), reihe(zeilen + 1, oben, c), w, h, fein)
  } else if grund == "lines" {
    let c = cell * 1.5
    let n = int(calc.floor(h / c + 1e-6))
    genug(n)
    // Die unterste Linie mit etwas Luft zum Rahmen, für die Unterlängen.
    gitter((), reihe(n, h - (n - 1) * c - c / 2, c), w, h, fein)
  } else if grund == "dots" {
    genug(spalten)
    genug(zeilen)
    // Der Punkt sitzt mitten in seiner Zelle: eine Linie je Zeile aus Strichen
    // ohne Länge, von denen nur die runden Enden bleiben. Als Kachelmuster
    // rundete poppler die Lage jeder Kachel, und die Spalten standen ungleich.
    // Das Ende liegt ein Stück hinter dem letzten Punkt, sonst fiele er weg.
    place(top + left, curve(fill: none, stroke: (paint: color.mix((ink, 45%), (boden, 55%)),
        thickness: 2.2pt, cap: "round", dash: (array: (0pt, c), phase: 0pt)),
      ..reihe(zeilen, oben + c / 2, c).map(y => (
        curve.move((c / 2, y)), curve.line((w - c / 2 + 1pt, y)))).flatten()))
  } else {
    let (x0, x1) = grund.x
    let (y0, y1) = grund.y
    // Steht eine Achse am Rand, rückt sie so weit herein, dass ihre Pfeilspitze
    // ganz im Feld bleibt.
    let rand = 5pt
    let (l, r) = (if x0 >= 0 { rand } else { 0pt }, if x1 <= 0 { rand } else { 0pt })
    let (o, u) = (if y1 <= 0 { rand } else { 0pt }, if y0 >= 0 { rand } else { 0pt })
    let (innen-w, innen-h) = (calc.max(1pt, w - l - r), calc.max(1pt, h - o - u))
    let (ux, uy) = (innen-w / (x1 - x0), innen-h / (y1 - y0))
    if grund.at("equal", default: true) {
      // Gleich lange Einheiten: der sichtbare Bereich wird weiter, bis er passt.
      let u = calc.min(ux, uy)
      let (mx, my) = ((innen-w / u - (x1 - x0)) / 2, (innen-h / u - (y1 - y0)) / 2)
      (x0, x1, y0, y1) = (x0 - mx, x1 + mx, y0 - my, y1 + my)
      (ux, uy) = (u, u)
    }
    // Eine Schrittweite für beide Achsen oder je eine.
    let s = grund.at("step", default: 1)
    let (sx, sy) = if type(s) == array { s } else { (s, s) }
    let ganze(a, b, s) = {
      let (von, bis) = (int(calc.ceil(a / s - 1e-9)), int(calc.floor(b / s + 1e-9)))
      genug(bis - von + 1)
      range(von, bis + 1)
    }
    let (gx, gy) = (ganze(x0, x1, sx), ganze(y0, y1, sy))
    let px(x) = l + (x - x0) * ux
    let py(y) = o + (y1 - y) * uy
    gitter(gx.map(k => px(k * sx)), gy.map(k => py(k * sy)), w, h, fein)
    // Liegt die Null nicht im Bild, steht die Achse am Rand.
    let (ox, oy) = (px(calc.clamp(0, x0, x1)), py(calc.clamp(0, y0, y1)))
    place(top + left, curve(stroke: (paint: ink, thickness: 1.2pt, dash: none), fill: none,
      curve.move((0pt, oy)), curve.line((w - 4pt, oy)),
      curve.move((ox, 4pt)), curve.line((ox, h))))
    place(top + left, dx: w - 8pt, dy: oy - 4pt,
          polygon(fill: ink, stroke: none, (0pt, 0pt), (8pt, 4pt), (0pt, 8pt)))
    place(top + left, dx: ox - 4pt,
          polygon(fill: ink, stroke: none, (4pt, 0pt), (8pt, 8pt), (0pt, 8pt)))
    // So viele Stellen, wie die feinere Schrittweite braucht.
    let stellen = calc.max(6, 2 - int(calc.floor(calc.log(calc.min(sx, sy)))))
    let zahl(z) = {
      let t = str(calc.round(calc.abs(z), digits: stellen))
      let t = if text.lang in ("en", "zh", "ja", "ko", "he") { t } else { t.replace(".", ",") }
      set text(size: size, fill: ink, top-edge: "cap-height", bottom-edge: "baseline")
      // Auf dem Grund der Fläche, sonst liefe eine Linie durch die Ziffern.
      box(..nackt, fill: boden, outset: 1pt, $#if z < 0 [$-$]#t$)
    }
    let luft = 5pt
    let breiteste = calc.max(0pt, ..(gx.first(default: 0), gx.last(default: 0))
      .map(k => measure(zahl(k * sx)).width))
    let nx = jede-wievielte(sx, sx * ux, breiteste + 0.9 * size)
    let ny = jede-wievielte(sy, sy * uy, 1.5 * size)
    // Eine Zahl steht nur, wo sie ganz ins Feld passt; die 0 entfällt.
    for k in gx.filter(k => k != 0 and calc.rem(k, nx) == 0) {
      let z = zahl(k * sx)
      let b = measure(z).width
      let x = px(k * sx)
      if x - b / 2 < 2pt or x + b / 2 > w - 14pt { continue }
      let unten = oy + luft + size * 0.75 <= h - 2pt
      place(top + left, dx: x - b / 2,
            dy: if unten { oy + luft } else { oy - luft - size * 0.75 }, z)
    }
    for k in gy.filter(k => k != 0 and calc.rem(k, ny) == 0) {
      let z = zahl(k * sy)
      let b = measure(z).width
      let y = py(k * sy)
      if y < 14pt or y + size * 0.4 > h - 2pt { continue }
      let links = ox - luft - b >= 2pt
      place(top + left, dx: if links { ox - luft - b } else { ox + luft },
            dy: y - size * 0.35, z)
    }
    let namen = grund.at("labels", default: ($x$, $y$))
    if namen != none {
      let name(n) = text(size: size * 1.2, fill: ink, top-edge: "bounds",
                         bottom-edge: "bounds", n)
      let (nx, ny) = (name(namen.at(0)), name(namen.at(1)))
      let mx = measure(nx)
      place(top + left, dx: w - mx.width - 3pt,
            dy: if oy - 9pt - mx.height >= 0pt { oy - 9pt - mx.height } else { oy + 9pt }, nx)
      let my = measure(ny)
      place(top + left, dy: 2pt,
            dx: if ox + 9pt + my.width <= w { ox + 9pt } else { ox - 9pt - my.width }, ny)
    }
  }
}

/// Prüft die Angabe `grid:` beim Aufruf, solange die Meldung noch auf die Zeile
/// im Deck zeigt.
#let raster-pruefen(grund) = {
  let kennt = ("squares", "lines", "dots")
  if grund == none { return }
  let hilfe = ("It takes none, \"squares\", \"lines\", \"dots\" or a coordinate "
    + "system such as (x: (-5, 5), y: (-3, 3)).")
  if type(grund) == str {
    assert(grund in kennt, message:
      "typstage: ink-area(grid: …) does not know \"" + grund + "\". " + hilfe)
    return
  }
  assert(type(grund) == dictionary, message:
    "typstage: ink-area(grid: …) got " + str(type(grund)) + ". " + hilfe)
  let felder = ("x", "y", "step", "equal", "labels")
  for k in grund.keys() {
    assert(k in felder, message:
      "typstage: ink-area(grid: …) has no entry \"" + k + "\". A coordinate system takes "
      + felder.join(", ", last: " and ") + ".")
  }
  let zahl(z) = type(z) in (int, float)
  for k in ("x", "y") {
    let r = grund.at(k, default: none)
    assert(type(r) == array and r.len() == 2 and r.all(zahl) and r.at(0) < r.at(1), message:
      "typstage: ink-area(grid: …) wants " + k + " as a range from small to large, "
      + "such as " + k + ": (-5, 5). Not " + repr(r))
  }
  let s = grund.at("step", default: 1)
  let s = if type(s) == array { s } else { (s, s) }
  assert(s.len() == 2 and s.all(z => zahl(z) and z > 0), message:
    "typstage: ink-area(grid: …) wants step as a number above 0, or as a pair of "
    + "them for x and y. Not " + repr(grund.at("step", default: 1)))
  let gleich = grund.at("equal", default: true)
  assert(type(gleich) == bool, message:
    "typstage: ink-area(grid: …) wants equal as true or false, not " + repr(gleich))
  let n = grund.at("labels", default: none)
  assert(n == none or type(n) == array and n.len() == 2, message:
    "typstage: ink-area(grid: …) wants labels as a pair such as ($t$, $s$) or none, "
    + "not " + repr(n))
  for (k, s) in (x: s.at(0), y: s.at(1)) {
    let (a, b) = grund.at(k)
    assert((b - a) / s <= linien-grenze, message:
      "typstage: ink-area(grid: …) would draw " + str(int(calc.ceil((b - a) / s)))
      + " lines along " + k + ", more than " + str(linien-grenze)
      + ". Give it a larger step.")
  }
}

/// Die Gründe der Tafel: Name im Klassendokument und das Raster dazu, für eine
/// Folie von `geo`. Eine Einheit der Achsen ist 36pt, der Ursprung die Mitte.
#let tafel-raster(name, geo, t) = {
  let (w, h) = (geo.width.to-absolute(), geo.height.to-absolute())
  let k = geo.scale
  let grund = if name == "koordinaten" {
    let (x, y) = (w / (72pt * k), h / (72pt * k))
    (x: (-x, x), y: (-y, y), equal: false)
  } else { (karo: "squares", linien: "lines", punkte: "dots").at(name, default: none) }
  raster(grund, w, h, (ink: t.ink, boden: t.paper), cell: 22pt * k, size: 13pt * k)
}
#let tafel-gruende = ("karo", "linien", "punkte", "koordinaten")

/// Die Tafeln, die zu dieser Folie gehören und auf denen etwas steht, als
/// Seiten von der Größe einer Folie. `zahl` ist die Nummer der Folie; sie zählen
/// selbst nicht mit und stehen in keinem Verzeichnis. `style` ist die Hülle des
/// Decks, sonst stünden die Zahlen der Achsen in einer anderen Formelschrift.
#let tafeln-zu(erg, schluessel, zahl, geo, t, style) = {
  if erg == none { return () }
  let hier = erg.at("tafeln", default: (:)).pairs().filter(((_, e)) =>
    e.at("nach", default: none) == schluessel and e.at("weg", default: false) != true)
  if hier.len() == 0 { return () }
  let alle = gueltige-striche(erg)
  let k = geo.scale
  hier.sorted(key: ((id, e)) => (e.at("nr", default: 0), id))
    .map(((id, e)) => (e, alle.filter(s => s.an == "tafel:" + id)))
    .filter(((_, striche)) => striche.len() > 0)
    .enumerate().map(((i, (e, striche))) => block(..nackt, width: geo.width, height: geo.height, {
      set align(top + start)
      set text(..font-args(t.font), size: t.size * k, fill: t.ink)
      place(top + left, rect(width: 100%, height: 100%, inset: 0pt, outset: 0pt,
                             fill: t.paper, stroke: none))
      style(context tafel-raster(e.at("grund", default: "leer"), geo, t))
      place(top + left, striche-satz(striche, erg.at("format", default: none), geo, grund: t.paper))
      am-ende(bottom, margins(geo), dy: -13pt * k, context {
        let wort = text(size: 12pt * k, fill: t.muted,
          (if zahl != none { str(zahl) + " + " }) + doc-word("board") + [ ] + str(i + 1))
        // Auf Papierfarbe, sonst liefe das Raster durch die Zeile.
        box(fill: t.paper, outset: 3pt * k, wort)
      })
    }))
}

// ── Namen ───────────────────────────────────────────────────────────────────

/// Welche Namen im Deck an Textfelder, Lücken, Flächen und Sammlungen vergeben
/// sind, für die Prüfung am Ende: Name zu Art zu der Folie, auf der sie zuerst
/// steht. Unter dem leeren Namen, den es nicht geben kann, steht die laufende
/// Folie: Läse der Eintrag sie selbst, hinge er an einer Lesung mehr.
#let flaechen-buch = state("typstage-flaechen", (:))

/// Welche Sammlungen das Deck zeigt: Name zu Beschreibung und Folie, dazu eine
/// zweite Folie, wo sich zwei widersprechen. Hier und nicht in `collect.typ`,
/// weil beide Bücher die laufende Folie mitführen.
#let sammlung-buch = state("typstage-sammlungen", (:))

/// Schreibt in beide Bücher, auf welcher Folie es weitergeht.
#let flaechen-ort(fakten) = {
  let s = fakten.data.slide
  let ort = if s.numbered { "slide " + str(s.number) } else { "a title or section slide" }
  flaechen-buch.update(b => b + ("": ort))
  sammlung-buch.update(b => b + ("": ort))
}

// Je Folie von vorn: Lücken und Flächen in der Reihenfolge des Dokuments, auch
// benannte. Fortgezählt wird immer, gelesen nur auf Papier. Im Browser stehen
// die Nummern erst fest, wenn die Folie gesetzt ist (`flaechen-benennen`); ein
// `context` um das Element, der hier läse, kostete dort die Konvergenz.
#let luecken-nr = counter("typstage-luecke")
#let flaechen-nr = counter("typstage-flaeche")
#let flaechen-zuruecksetzen(fakten) = {
  luecken-nr.update(0)
  flaechen-nr.update(0)
  flaechen-ort(fakten)
}

/// Name aus dem Deck, geprüft und ins Buch geschrieben. `art` ist der Aufruf.
#let flaechen-name(value, art) = {
  let name = name-of(value)
  assert(name.trim() == name and name != "" and name.codepoints().len() <= 180
         and name.match(regex("\p{Cc}")) == none, message:
    "typstage: " + art + "() wants a name of 1 to 180 characters on one line, "
    + "without spaces around it. Not " + repr(name))
  assert(name not in ("slide", "__proto__", "constructor", "prototype"), message:
    "typstage: " + art + "() needs another name than \"" + name + "\", which the "
    + "speaker view uses itself.")
  name
}
#let flaechen-eintragen(name, art) = flaechen-buch.update(b => {
  let arten = b.at(name, default: (:))
  if art in arten { b } else { b + ((name): arten + ((art): b.at("", default: "a slide"))) }
})

/// Bricht ab, wo zwei verschiedene Bausteine gleich heißen: Geschriebenes und
/// Lösungen liegen unter dem Namen und wären nicht zu unterscheiden. Muss am
/// Ende des Decks stehen.
#let flaechen-bericht() = context {
  for (name, arten) in flaechen-buch.get() {
    if name == "" { continue }
    assert(arten.len() == 1, message:
      "typstage: \"" + name + "\" names " + arten.pairs().map(((art, ort)) =>
        (if art == "ink-area" { "an " } else { "a " }) + art + " (" + ort + ")").join(" and ")
      + ". What is written there and its solution are kept under the name, so each "
      + "needs its own.")
  }
}

/// Der Name einer Fläche oder Lücke auf Papier und ihre Nummer auf der Folie.
/// Muss in einem `context` auf Papier hinter ihrem Zählerschritt stehen.
#let flaechen-hier(name, zaehler, kuerzel) = {
  let nr = zaehler.get().first()
  let d = deck-info.get()
  (nr: nr, name: if name != none { name } else if d != none {
    d.schluessel + "/" + kuerzel + str(nr)
  })
}

/// Dasselbe für den Browser, an der fertigen Liste der Elemente einer Folie:
/// Jede Lücke und jede Fläche bekommt Namen und Nummer in `extra`.
#let flaechen-benennen(liste, schluessel) = {
  let n = (gap: 0, surface: 0)
  let raus = ()
  for sp in liste {
    if sp.kind in n {
      n.at(sp.kind) += 1
      let nr = n.at(sp.kind)
      let eigen = sp.extra.at("fl-name", default: none)
      let zusatz = ("fl-nr": nr, "fl-frei": if eigen != none { 1 },
        "fl-name": if eigen != none { eigen } else {
          schluessel + "/" + (if sp.kind == "gap" { "l" } else { "a" }) + str(nr)
        })
      sp = sp + (extra: sp.extra + zusatz)
    }
    raus.push(sp)
  }
  raus
}

/// Die Lösungen, die an den Flächen und Lücken hängen, in der Form von
/// `solution-state`. Nur im Browser: Papier legt sie mit `loesung-merken` ab.
#let flaechen-loesungen(liste) = {
  let raus = ()
  for sp in liste.filter(sp => sp.kind in ("gap", "surface")) {
    let body = sp.extra.at("musterloesung", default: none)
    let neu = (zu: sp.extra.fl-name, body: body)
    if body != none and neu not in raus { raus.push(neu) }
  }
  raus
}

/// Was eine Klasse auf die Fläche `name` gezeichnet hat, auf Papier.
///
/// Der Kameraausschnitt `k` zählt hier nicht: Ein Strich auf einer Fläche ist
/// in ihren eigenen Maßen gespeichert, die Kamera ändert daran nichts. `grund`
/// ist die Farbe darunter, siehe `striche-satz`.
#let striche-in(name, grund) = {
  let stand = ergaenzung-stand.get()
  if stand == none or name == none { return none }
  let hier = stand.striche.at(name, default: ())
  if hier.len() == 0 { return none }
  // Bühne und Format gleich groß heißt: im Maß, in dem gezeichnet wurde. Das
  // wirkliche Maß täte dasselbe, ist beim Messen aber null oder ohne Ende.
  place(top + left, block(..nackt, align(top + left,
    striche-satz(hier.map(s => s + (k: (0, 0, 1, 1))), (1, 1),
                 (width: 1pt, height: 1pt), grund: grund))))
}

/// Die Marke, an der die Seiten am Ende sehen, dass es die Fläche noch gibt.
#let flaechen-marke(name) = if name != none {
  place(top + left, [#metadata(name) <typstage-flaeche-hier>])
}

// ── Die Fläche ──────────────────────────────────────────────────────────────

/// An area to write on during the talk, with the pen of the speaker view.
///
/// What is drawn on it belongs to the area and not to the slide: it follows a
/// camera, comes and goes with the steps, and two areas of the same name show
/// the same drawing, on one slide or on several. They should have the same
/// size, the drawing is not scaled.
///
/// ```typ
/// #ink-area("graph", grid: (x: (-5, 5), y: (-3, 3)), height: 1fr)
/// #ink-area(grid: "squares", solution: [The slope is $2$.])
/// ```
///
/// - The name is a string or a label and may be left out. Name an area if you
///   will edit the slide between two lessons: without a name it is the first,
///   second, … of its slide, and an area put in front of it moves the drawing.
/// - `grid` is `none`, `"squares"`, `"lines"`, `"dots"` or a coordinate system
///   `(x: (from, to), y: (from, to))`. That also takes `step: 1`, or one step for
///   each axis as in `step: (1, 10)`, `labels: ($x$, $y$)` or `none`, and
///   `equal: true`: units of the same length on both axes, for which the visible
///   range grows as needed.
/// - `height` may also be a fraction such as `1fr`, for the rest of the slide.
/// - `cell` is the width of a cell; lines stand 1.5 cells apart.
/// - `solution` is what the speaker view shows for this area and nobody else
///   sees. See `solution()`.
///
/// On paper the area is empty, a worksheet; with the `annotations` of a class
/// it carries what was drawn.
///
/// Labelled `<ts-ink-area>`; `show <ts-ink-area>: set block(..)` reaches the
/// frame.
#let ink-area(
  ..name,
  grid: none,
  width: 100%,
  height: 160pt,
  cell: 22pt,
  fill: auto,
  stroke: auto,
  radius: 0pt,
  solution: none,
  at: "1-",
  enter: "fade",
) = {
  assert(name.named().len() == 0, message:
    "typstage: ink-area() does not know " + name.named().keys().join(", ")
    + ". It takes a name, grid, width, height, cell, fill, stroke, radius, solution, "
    + "at and enter.")
  assert(name.pos().len() <= 1, message:
    "typstage: ink-area() takes one name at most. It has no body; what stands under "
    + "the pen goes into grid:")
  let name = if name.pos().len() == 0 { none } else {
    flaechen-name(name.pos().first(), "ink-area")
  }
  raster-pruefen(grid)
  // Hier und nicht erst beim Setzen, solange die Meldung auf die Zeile im Deck
  // zeigt.
  let farbig = (std.color, gradient, tiling)
  assert(width == auto or type(width) in (length, relative, ratio), message:
    "typstage: ink-area(width: …) is a length or a share such as 60%, not " + repr(width))
  assert(fill in (auto, none) or type(fill) in farbig, message:
    "typstage: ink-area(fill: …) is a colour, none or auto, not " + repr(fill))
  assert(stroke in (auto, none) or type(stroke) in farbig + (length, std.stroke, dictionary), message:
    "typstage: ink-area(stroke: …) is a stroke such as 1pt + red, none or auto, not " + repr(stroke))
  assert(type(radius) in (length, ratio, relative, dictionary), message:
    "typstage: ink-area(radius: …) is a length, not " + repr(radius))
  wirkung-pruefen(enter, "enter", "ink-area")
  assert(type(cell) == length and (cell.em != 0 or cell >= 4pt), message:
    "typstage: ink-area(cell: …) is the width of a cell, at least 4pt. Not " + repr(cell))
  assert(type(height) in (length, relative, ratio, fraction), message:
    "typstage: ink-area(height: …) is a length or a fraction such as 1fr, not "
    + repr(height))
  if solution != none { privat-pruefen(solution, "ink-area(solution: …)") }

  let feld(hoehe, breite) = {
    // Im `context` und nicht davor: So bleibt die Fläche ein einziges Element,
    // und eine Rasterzelle oder ein `1fr` rechnet damit wie mit jedem anderen.
    context {
      szene-pruefen("ink-area()")
      flaechen-nr.step()
      if name != none { flaechen-eintragen(name, "ink-area") }
      let t = theme-state.get()
      let grund = if fill == auto { t.surface } else { fill }
      let linie = if stroke == auto { 0.7pt + t.border } else { stroke }
      // Verlauf, Muster und Durchsichtiges geben keine Farbe zum Mischen her.
      let boden = if type(grund) == color and rgb(grund).components().last() > 60% {
        grund
      } else { t.paper }
      let zelle = cell.to-absolute()
      let ziffer = calc.clamp((text.size * 0.62).to-absolute().pt(), 9, 16) * 1pt
      let aussen = umgebungs-block()
      let kasten = {
        set block(fill: grund, stroke: linie, radius: radius)
        [#block(width: breite, height: hoehe, inset: 0pt, {
          set block(fill: aussen.fill, stroke: aussen.stroke, radius: aussen.radius)
          // Ausdrücklich oben links: In `side-by-side` erbte das Raster sonst
          // die Ausrichtung der Zelle und rutschte um die halbe Höhe.
          set align(top + left)
          layout(r => {
            // Auf einer dunklen Füllung wäre die Tinte des Themes nicht zu sehen.
            let ink = if type(t.ink) != color or contrast(t.ink, boden) >= 3 { t.ink }
              else if contrast(white, boden) > contrast(black, boden) { white } else { black }
            let bild = raster(grid, r.width, r.height, (ink: ink, boden: boden),
                              cell: zelle, size: ziffer)
            // Runde Ecken schneiden das Raster ab, nicht die Striche darauf.
            if radius == 0pt or bild == none { bild } else {
              place(top + left, block(width: r.width, height: r.height, radius: radius,
                clip: true, fill: none, stroke: none, inset: 0pt, outset: 0pt, bild))
            }
            context if not ist-html() and r.height != float.inf * 1pt {
              let hier = flaechen-hier(name, flaechen-nr, "a")
              flaechen-marke(hier.name)
              if solution != none and hier.name != none {
                loesung-merken(solution, zu: hier.name, wer: "ink-area(solution: …)",
                  titel: if name == none { doc-word("ink-area") + [ ] + str(hier.nr) })
              }
              striche-in(hier.name, boden)
            }
          })
        }) <ts-ink-area>]
      }
      track("surface", kasten, at: at, wer: "ink-area()", extra: (
        "fl-name": name,
        "fl-grund": rgb(boden).to-hex(),
        enter: enter,
        musterloesung: solution,
      ))
    }
  }
  if type(height) == fraction {
    // Wie bei `textbox`: Der Anteil steht erst im Elternblock fest.
    block(width: width, height: height, layout(r => feld(r.height, 100%)))
  } else {
    feld(height, width)
  }
}

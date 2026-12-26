// Werte der Klasse: was gesammelt wird, und die Tabelle dazu.
//
// Eine Sammlung ist nur eine Beschreibung und setzt nichts. Gezeigt wird sie
// von Tabelle, Balken und Punktwolke (`chart.typ`), beliebig oft und auf
// mehreren Folien; die Werte liegen unter ihrem Namen im Dokument der Klasse.
//
// Alles Feste setzt Typst, in jeder Ausgabe: Tabellenkopf, Gruppennamen,
// Balkennamen, Achsentitel. Was von Werten abhängt, kommt aus der Zeichenliste
// in `rechnung.typ`. Auf Papier malt `zeichnen` sie gleich dazu, im Browser die
// Laufzeit in `ts-da`, und die Maße dafür reisen in `da-geo`.

#import "config.typ": doc-word
#import "internal.typ": (ergaenzung-stand, ist-html, nackt, plain-text,
                         szene-pruefen, track, umgebungs-block, wirkung-pruefen)
#import "notes.typ": loesung-merken, privat-pruefen
#import "rechnung.typ": maß, zeichenliste
#import "surface.typ": flaechen-eintragen, flaechen-name, sammlung-buch
#import "textbox.typ": gewicht-zahl, schriftstapel
#import "zustand.typ": theme-state

// ── Beschreiben ─────────────────────────────────────────────────────────────

#let ist-zahl(x) = type(x) in (int, float)

// `(von, bis)`, wie es `axis:` überall nimmt.
#let achse-pruefen(axis, wer) = {
  if axis == auto { return none }
  assert(type(axis) == array and axis.len() == 2 and axis.all(ist-zahl)
         and axis.at(0) < axis.at(1), message:
    "typstage: " + wer + "(axis: …) is auto or two numbers, the smaller one first, "
    + "such as (0, 12). Not " + repr(axis))
  axis.map(float)
}

#let feld-name(name, wer) = {
  let n = if type(name) == int { str(name) } else { name }
  assert(type(n) == str and n.trim() == n and n != "" and n.codepoints().len() <= 60
         and n.match(regex("\p{Cc}")) == none
         and n not in ("__proto__", "constructor", "prototype"), message:
    "typstage: " + wer + " wants a name of 1 to 60 characters on one line, or a whole "
    + "number. Not " + repr(name))
  n
}

/// One measured quantity of a `collection`, such as a voltage in volts.
///
/// ```typ
/// #number-field("U", label: [$U$], unit: [V], min: 0, axis: (0, 12))
/// ```
///
/// - `name` is what the value is kept under; it should survive later edits of
///   the deck.
/// - `label` and `unit` are what the class reads.
/// - `min` and `max` are refused beyond, `integer: true` takes whole numbers
///   only.
/// - `axis: (0, 12)` keeps the axis of a `scatter-chart` where it is, whatever
///   is measured. A value beyond it becomes an arrow at the edge.
#let number-field(name, label: auto, unit: none, min: none, max: none,
                  integer: false, axis: auto) = {
  let n = feld-name(name, "number-field()")
  for (k, v) in (min: min, max: max) {
    assert(v == none or ist-zahl(v), message:
      "typstage: number-field(\"" + n + "\", " + k + ": …) is a number or none, not " + repr(v))
  }
  assert(min == none or max == none or min <= max, message:
    "typstage: number-field(\"" + n + "\") has a min above its max.")
  assert(type(integer) == bool, message:
    "typstage: number-field(\"" + n + "\", integer: …) is true or false.")
  for (k, v) in (label: label, unit: unit) {
    assert(v in (none, auto) or type(v) in (str, content), message:
      "typstage: number-field(\"" + n + "\", " + k + ": …) is content, not " + repr(v))
  }
  (kind: "ts-number-field", name: n, label: if label in (auto, none) { [#n] } else { [#label] },
   unit: if unit == none { none } else { [#unit] }, min: min, max: max,
   integer: integer, count: false, axis: achse-pruefen(axis, "number-field"))
}

/// What a class counts or measures, for `data-table`, `bar-chart` and
/// `scatter-chart`. Sets nothing by itself.
///
/// ```typ
/// #let dice = collection("dice", fields: range(1, 7), groups: 7, total: 80)
/// #let ohm = collection("ohm", multiple: true, fields: (
///   number-field("I", label: [$I$], unit: [A], min: 0),
///   number-field("U", label: [$U$], unit: [V], min: 0),
/// ))
/// #let votes = collection("votes", fields: ("for", "against"))
/// ```
///
/// The values are typed in the speaker view during the lesson and are kept per
/// class. The class sees them once "Result" is pressed, and what was never
/// shown stays empty in the PDF as well.
///
/// With the Mac app the class can also hand in its values from iPads on the
/// same Wi-Fi. That works for every collection with `groups` or with
/// `multiple: true`; a show of hands has neither and is counted by the teacher.
///
/// - `name` is what the values are kept under.
/// - `fields` lists what one entry consists of. A bare number or string counts
///   something (whole numbers from 0), `number-field()` measures.
/// - `groups` is a whole number, the *highest* group number, or a list of names.
///   The speaker view says how many groups there are today. Each group has one
///   entry, unless `multiple` is on.
/// - `multiple: true` takes any number of entries, such as a series of
///   measurements.
/// - `total` is what the counts of one entry should add up to. It warns and does
///   not refuse.
#let collection(name, fields: (), groups: none, multiple: false, total: none) = {
  let name = flaechen-name(name, "collection")
  let hier = "typstage: collection(\"" + name + "\", "
  let ist-feld(f) = type(f) == dictionary and f.at("kind", default: none) == "ts-number-field"
  assert(type(fields) == array and fields.len() > 0, message:
    hier + "fields: …) is a list of what is counted or measured, such as range(1, 7), "
    + "(\"yes\", \"no\") or (number-field(\"U\"),). Not " + repr(fields))
  assert(fields.len() <= 12, message:
    hier + "fields: …) takes at most 12 fields, not " + str(fields.len()) + ".")
  assert(total == none or type(total) == int and total > 0, message:
    hier + "total: …) is a whole number above 0, not " + repr(total))
  let f = fields.map(f => if ist-feld(f) { f } else {
    assert(type(f) in (int, str), message:
      hier + "fields: …) takes whole numbers, strings and number-field(). Not " + repr(f))
    let n = feld-name(f, "collection(\"" + name + "\", fields: …)")
    (kind: "ts-number-field", name: n, label: [#n], unit: none, min: 0,
     max: if total == none { 99999 } else { total }, integer: true, count: true, axis: none)
  })
  let namen = f.map(f => f.name)
  assert(namen.dedup().len() == namen.len(), message:
    hier + "fields: …) names a field twice: "
    + repr(namen.find(n => namen.filter(m => m == n).len() > 1)))
  assert(total == none or f.all(f => f.count), message:
    hier + "total: …) adds up counts, and " + repr(f.filter(f => not f.count).map(f => f.name).first(default: ""))
    + " is measured with number-field(). Leave total out.")
  assert(type(multiple) == bool, message: hier + "multiple: …) is true or false.")
  let g = if groups == none { none } else if type(groups) == int {
    assert(groups >= 1 and groups <= 30, message:
      hier + "groups: …) is a number from 1 to 30, not " + str(groups) + ".")
    range(1, groups + 1).map(str)
  } else {
    assert(type(groups) == array and groups.len() in range(1, 31) and groups.all(g => type(g) == str), message:
      hier + "groups: …) is the highest group number or a list of up to 30 names. Not " + repr(groups))
    let g = groups.map(g => feld-name(g, "collection(\"" + name + "\", groups: …)"))
    assert(g.dedup().len() == g.len(), message: hier + "groups: …) names a group twice.")
    g
  }
  (kind: "ts-collection", name: name, fields: f, groups: g,
   highest: if type(groups) == int { groups }, multiple: multiple, total: total)
}

#let sammlung-pruefen(data, wer) = assert(
  type(data) == dictionary and data.at("kind", default: none) == "ts-collection", message:
  "typstage: " + wer + "() shows a collection. Write "
  + "`#let dice = collection(\"dice\", fields: range(1, 7))` and hand over `dice`. Not "
  + (if type(data) == str { repr(data) } else { "a value of type " + str(type(data)) }))

// ── Das Buch der Sammlungen ─────────────────────────────────────────────────

#let sammlung-eintragen(data) = {
  flaechen-eintragen(data.name, "collection")
  sammlung-buch.update(b => {
    let hier = b.at("", default: "a slide")
    if data.name not in b { b + ((data.name): (data: data, ort: hier)) }
    else if b.at(data.name).data == data or "zweite" in b.at(data.name) { b }
    else { b + ((data.name): b.at(data.name) + (zweite: hier)) }
  })
}

/// Bricht ab, wo zwei verschiedene Sammlungen gleich heißen: Ihre Werte lägen
/// unter demselben Namen. Muss am Ende des Decks stehen.
#let sammlung-bericht() = context {
  for (name, s) in sammlung-buch.get() {
    if name == "" { continue }
    assert("zweite" not in s, message:
      "typstage: two different collections are called \"" + name + "\" (" + s.ort
      + if s.ort != s.at("zweite", default: none) { " and " + s.at("zweite", default: "") }
      + "). The values are kept under the name. Write the collection once, with #let, and hand it to every "
      + "table and chart, or give the second one another name.")
  }
}

// ── Für die Zeichenliste ────────────────────────────────────────────────────

#let lesbar(c) = plain-text(c).replace(regex("\s+"), " ").trim()

// Muss in einem `context` stehen: Dezimalzeichen und Wörter hängen an der
// Sprache.
#let def-von(data) = (
  n: data.name,
  f: data.fields.map(f => {
    let l = lesbar(f.label)
    (n: f.name, l: if l == "" { f.name } else { l },
     e: if f.unit == none { "" } else { lesbar(f.unit) },
     min: f.min, max: f.max, ganz: f.integer, zaehl: f.count, achse: f.axis)
  }),
  g: data.groups, gz: data.highest, m: data.multiple, s: data.total,
  k: if text.lang in ("en", "he", "ar", "fa") { "." } else { "," },
  w: (gruppe: doc-word("group-n"), aelter: doc-word("older-n"), von: doc-word("n-of"),
      wert: doc-word("value-one"), werte: doc-word("values-n"), da: doc-word("entered"), aus: doc-word("hidden-n")),
)

/// Ein Text, dessen Versalhöhe um `y` mittig steht, so wie ihn die Laufzeit in
/// ihr SVG schreibt. `anker` ist `start`, `middle` oder `end`.
#let hinschreiben(x, y, anker, inhalt, größe, farbe, fett: false) = {
  let t = text(size: größe * 1pt, fill: farbe, top-edge: "cap-height", bottom-edge: "baseline",
               ..if fett { (weight: 600) }, inhalt)
  let m = measure(t)
  place(top + left, dy: y * 1pt - m.height / 2,
        dx: x * 1pt - m.width * (start: 0, middle: 0.5, end: 1).at(anker),
        block(..nackt, width: m.width, t))
}

/// Setzt `inhalt` so klein, dass er in `breite` Punkte passt, bis auf die
/// Hälfte. Gibt die Größe zurück.
#let passende-größe(inhalt, größe, breite) = {
  let b = measure(text(size: größe * 1pt, inhalt)).width.pt()
  if b <= breite or b == 0 { größe } else { calc.max(größe * 0.5, größe * breite / b) }
}

#let strich(a, b, wie) = place(top + left, curve(fill: none, stroke: wie,
  curve.move((a.at(0) * 1pt, a.at(1) * 1pt)), curve.line((b.at(0) * 1pt, b.at(1) * 1pt))))

/// Malt eine Zeichenliste. Das Gegenstück für den Browser ist `daMalen` in der
/// Laufzeit; die Tabelle der Stile steht in beiden.
#let zeichnen(liste, geo, farben) = {
  let (ink, leise, linie, fill) = farben
  let g = geo.g
  for z in liste {
    let art = z.at(0)
    if art == "l" {
      let (_, x1, y1, x2, y2, stil) = z
      strich((x1, y1), (x2, y2), (
        gitter: (paint: linie, thickness: 0.5pt, dash: none),
        achse: (paint: ink, thickness: 1pt, dash: none),
        gerade: (paint: ink, thickness: 1.6pt, cap: "round", dash: none),
        bezug: (paint: ink, thickness: 1.3pt, dash: (5pt, 4pt)),
      ).at(stil))
    } else if art == "r" {
      let (_, x, y, b, h) = z
      place(top + left, dx: x * 1pt, dy: y * 1pt,
        rect(width: b * 1pt, height: h * 1pt, inset: 0pt, outset: 0pt, radius: 0pt,
             fill: fill, stroke: 0.7pt + ink))
    } else if art == "p" {
      let r = 0.2 * g
      place(top + left, dx: (z.at(1) - r) * 1pt, dy: (z.at(2) - r) * 1pt,
        circle(radius: r * 1pt, inset: 0pt, outset: 0pt, fill: fill, stroke: 0.7pt + ink))
    } else if art == "a" {
      let (_, x, y, wohin) = z
      let (l, q) = (0.4 * g, 0.2 * g)
      let (ux, uy) = (l: (-1, 0), r: (1, 0), o: (0, -1), u: (0, 1)).at(wohin)
      place(top + left, polygon(fill: ink, stroke: none, ..(
        (x, y), (x - ux * l + uy * q, y - uy * l + ux * q),
        (x - ux * l - uy * q, y - uy * l - ux * q)).map(p => (p.at(0) * 1pt, p.at(1) * 1pt))))
    } else if art == "t" {
      let (_, x, y, anker, was, stil, größe) = z
      hinschreiben(x, y, anker, was, größe,
        if stil in ("wert", "gleichung", "summe") { ink } else { leise },
        fett: stil in ("gleichung", "summe"))
    }
    // Ein Haken (`h`) kommt auf Papier nicht vor.
  }
}

// ── Das Element ─────────────────────────────────────────────────────────────

// So hoch, wo der Platz nach unten offen ist, etwa bei `1fr` in `side-by-side`.
#let ersatz-höhe = 220.0

/// Der gemeinsame Rahmen von Tabelle und Diagrammen.
///
/// `bauen(def, w, h, g, kap)` gibt die Maße für `da-geo` und das Feste zurück,
/// als Funktion der Farben. Gerechnet wird mit dem Maß, das der Kasten am Ort
/// wirklich hat: Eine geratene Breite schöbe die Balkennamen neben die Balken.
#let daten-element(data, art, bauen, wer: "", marke: none, höhe: none, width: 100%,
                   height: 240pt, size: auto, fill: auto, at: "1-", enter: "fade",
                   solution: none) = {
  assert(size == auto or type(size) == length and size.abs >= 0pt and size.em >= 0 and size != 0pt, message:
    "typstage: " + wer + "(size: …) is a length above 0 or auto, not " + repr(size))
  assert(width == auto or type(width) in (length, relative, ratio, fraction), message:
    "typstage: " + wer + "(width: …) is a length or a share such as 60%, not " + repr(width))
  assert(height == auto and höhe != none or type(height) in (length, relative, ratio, fraction), message:
    "typstage: " + wer + "(height: …) is a length or a fraction such as 1fr, not " + repr(height))
  assert(fill == auto or type(fill) == color, message:
    "typstage: " + wer + "(fill: …) is a colour or auto, not " + repr(fill))
  wirkung-pruefen(enter, "enter", wer)
  if solution != none { privat-pruefen(solution, wer + "(solution: …)") }
  let kasten(hoch) = block(width: width, height: hoch, layout(r => context {
    szene-pruefen(wer + "()")
    sammlung-eintragen(data)
    loesung-merken(solution, zu: data.name, wer: wer + "(solution: …)")
    let t = theme-state.get()
    let def = def-von(data)
    let g = maß((if size == auto { text.size * 0.8 } else { size }).to-absolute().pt())
    // Nie null: Beim Messen kommt der Kasten auch ohne Platz vorbei.
    let w = maß(if r.width == float.inf * 1pt { 370.0 } else { calc.max(10, r.width.pt()) })
    let h = maß(if r.height == float.inf * 1pt { ersatz-höhe } else { calc.max(10, r.height.pt()) })
    // Bei `1fr` reicht der Kasten bis an den unteren Rand, und ein Theme mit
    // Fußlinie (`editorial`) zieht sie dort durch die letzte Zeile.
    let h = if type(height) == fraction and t.at("footer-rule", default: 0pt) > 0pt { maß(calc.max(10, h - 18)) } else { h }
    let kap = maß(measure(text(size: g * 1pt, top-edge: "cap-height",
                               bottom-edge: "baseline")[H]).height.pt() / g)
    // Wo Rahmen so schwarz sind wie die Schrift (`kontur`), stünde das Gitter
    // sonst gleich stark wie Achse und Gerade.
    let farben = (ink: t.ink, leise: t.muted,
                  linie: if t.border == t.ink { color.mix((t.muted, 35%), (t.paper, 65%)) } else { t.border },
                  fill: if fill == auto { t.accent } else { fill })
    let (geo, fest) = bauen(def, w, h, g)
    let geo = (w: w, h: h, kap: kap) + geo
    let aussen = umgebungs-block()
    let bild = {
      set block(fill: none, stroke: none)
      [#block(width: w * 1pt, height: h * 1pt, inset: 0pt, {
        set block(fill: aussen.fill, stroke: aussen.stroke, radius: aussen.radius)
        set align(top + left)
        set par(justify: false, first-line-indent: 0pt, hanging-indent: 0pt)
        // Von links nach rechts, auch in einem arabischen Deck: Die Maße
        // zählen von links, und Zahlen und Achsen laufen dort ebenso.
        set text(dir: ltr, hyphenate: false)
        fest(geo, farben)
        context if not ist-html() {
          let stand = ergaenzung-stand.get()
          let s = if stand != none { stand.sammlungen.at(data.name, default: none) }
          zeichnen(zeichenliste(art, def, geo, if s == none { (:) } else { s }, true), geo, farben)
        }
      }) #marke]
    }
    track("data", bild, at: at, wer: wer + "()", extra: (
      "da-name": data.name,
      "da-art": art,
      "da-def": json.encode(def, pretty: false),
      "da-geo": json.encode(geo, pretty: false),
      "da-farben": json.encode(farben.pairs().map(((k, f)) => (k, if type(f) == color { f.to-hex() } else { "#000000" })).to-dict(), pretty: false),
      "da-font": schriftstapel(text.font),
      "da-weight": gewicht-zahl(text.weight),
      enter: enter,
    ))
  }))
  if height != auto { kasten(height) } else {
    context kasten(höhe((if size == auto { text.size * 0.8 } else { size }).to-absolute()))
  }
}

// ── Tabelle ─────────────────────────────────────────────────────────────────

/// A table of the values in a `collection`, one row per group or entry.
///
/// - `rows` is the number of rows with `multiple: true`, 8 by default. More
///   entries make the rows smaller; when that is not enough the newest ones
///   stay.
/// - `sum: auto` adds a line with sums where every field counts something and
///   there is more than one row.
/// - `height` may also be a fraction such as `1fr`, for the rest of the slide.
/// - `size` is the text size, by default 0.8 of the running one.
/// - `solution` is what the speaker view shows for this table and nobody else
///   sees. See `solution()`.
///
/// On paper the rows are empty, a worksheet; with the `annotations` of a class
/// they carry what the class was shown.
///
/// Labelled `<ts-data-table>`; `show <ts-data-table>: set block(..)` reaches the
/// surface.
#let data-table(data, rows: auto, sum: auto, width: 100%, height: auto,
                size: auto, at: "1-", enter: "fade", solution: none) = {
  sammlung-pruefen(data, "data-table")
  assert(rows == auto or data.multiple, message:
    "typstage: data-table(rows: …) belongs to a collection with multiple: true. "
    + "Here the groups say how many rows there are.")
  assert(rows == auto or type(rows) == int and rows >= 1 and rows <= 40, message:
    "typstage: data-table(rows: …) is a number from 1 to 40, not " + repr(rows))
  assert(sum in (auto, true, false), message: "typstage: data-table(sum: …) is true, false or auto.")
  let zeilen = if data.multiple { if rows == auto { 8 } else { rows } }
    else if data.groups != none { data.groups.len() } else { 1 }
  let zählt = data.fields.all(f => f.count)
  assert(sum != true or zählt, message:
    "typstage: data-table(sum: true) adds up counts. \"" + data.name + "\" also measures.")
  let summe = if sum == auto { zählt and zeilen > 1 } else { sum }
  let reihen = 1 + zeilen + int(summe)

  let bauen(def, w, h, g) = {
    let zeile = maß(h / reihen)
    // Eine Zeile braucht 1,3 Schriftgrößen, sonst stehen die Zahlen ineinander.
    let g = maß(calc.min(g, zeile / 1.3))
    let rand = maß(0.4 * g)
    let breit(t) = measure(text(size: g * 1pt, t)).width.pt()
    let vorn = if data.groups != none {
      data.groups.map(n => if data.highest != none { def.w.gruppe.replace("{}", n) } else { n })
    } else if data.multiple { ("000",) } else { () }
    let namen = if summe { vorn + (doc-word("sum"),) } else { vorn }
    let x0 = if namen.len() == 0 { 0.0 } else {
      maß(calc.min(w * 0.45, calc.max(..namen.map(breit)) + 2 * rand))
    }
    let F = data.fields.len()
    let sx = range(F).map(j => maß(x0 + (j + 1) * (w - x0) / F - rand))
    let geo = (g: g, x0: x0, y0: zeile, x1: w, y1: h, kopf: zeile, zeile: zeile,
               zeilen: zeilen, sx: sx, nx: if data.multiple { rand }, summe: summe)
    (geo, (geo, farben) => {
      let köpfe = data.fields.map(f => if f.unit == none { f.label } else {
        f.label + [ ] + doc-word("axis-in") + [ ] + f.unit
      })
      let kg = calc.min(..köpfe.map(k => passende-größe(k, g, (w - x0) / F - 1.5 * rand)))
      for (j, k) in köpfe.enumerate() {
        hinschreiben(sx.at(j), zeile / 2, "end", k, kg, farben.ink)
      }
      strich((0, zeile), (w, zeile), 1pt + farben.ink)
      if not data.multiple {
        for (i, n) in vorn.enumerate() {
          hinschreiben(rand, zeile * (i + 1.5), "start", n, passende-größe(n, g, x0 - 1.5 * rand), farben.leise)
        }
        for i in range(1, zeilen + 1) {
          strich((0, zeile * (i + 1)), (w, zeile * (i + 1)), 0.5pt + farben.linie)
        }
      }
      if summe {
        let y = zeile * (zeilen + 1)
        strich((0, y), (w, y), 1pt + farben.ink)
        hinschreiben(rand, y + zeile / 2, "start", doc-word("sum"), g, farben.ink)
      }
    })
  }
  daten-element(data, "tab", bauen, wer: "data-table", marke: <ts-data-table>,
    höhe: g => reihen * 1.9 * g, width: width, height: height, size: size,
    at: at, enter: enter, solution: solution)
}

// ── Was es im Deck nicht mehr gibt ──────────────────────────────────────────

/// Sammlungen, die das Deck nicht mehr zeigt, als einfache Zahlentabellen für
/// die Seiten am Ende: eine Liste aus Name und Inhalt.
///
/// Auch hier steht nur, was die Klasse sehen durfte: die Gruppen, die dabei
/// waren, und davon die gezeigten. Waren nur die ersten Gruppen gezeigt und lässt
/// sich ihr Platz nicht mehr sagen, steht nichts da.
/// Muss in einem `context` hinter allen Folien stehen.
#let rest-sammlungen(erg) = {
  let da = sammlung-buch.get()
  let raus = ()
  for (name, s) in erg.at("sammlungen", default: (:)) {
    if name in da or s.at("weg", default: false) == true or s.at("gezeigt", default: false) != true { continue }
    let a = s.at("ansicht", default: none)
    let bis = if a != none { a.at("bis", default: none) }
    let heute = s.at("heute", default: none)
    let e = s.at("eintraege", default: none)
    let e = (if e == none { (:) } else { e }).pairs()
      .filter(((_, e)) => {
        let g = e.at("g", default: none)
        let roh = e.at("roh", default: none)
        let nr = if g != none and g.match(regex("^[0-9]{1,2}$")) != none { int(g) }
        (e.at("weg", default: false) != true and e.at("st", default: "ok") != "aus" and roh != none
         and roh.values().any(v => v != none)
         and (bis == none or nr != none and nr <= bis)
         and (heute == none or nr == none or nr <= heute))
      })
      .sorted(key: ((id, e)) => (e.at("nr", default: 0), id)).map(x => x.at(1))
    if e.len() == 0 { continue }
    let felder = e.map(e => e.roh.keys()).flatten().dedup()
    let mit-g = e.any(e => e.at("g", default: none) != none)
    raus.push((name, table(
      columns: felder.len() + int(mit-g), inset: (x: 0.6em, y: 0.35em), stroke: none, fill: none,
      align: (x, _) => if mit-g and x == 0 { left } else { right },
      ..if mit-g { ([],) }, ..felder.map(f => [#f]), table.hline(stroke: 0.7pt),
      ..e.map(e => (if mit-g { ([#e.at("g", default: "")],) } else { () })
        + felder.map(f => { let v = e.roh.at(f, default: none); if v == none [] else [#v.trim()] })).flatten())))
  }
  raus
}

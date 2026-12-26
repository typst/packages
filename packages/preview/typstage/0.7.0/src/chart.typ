// Balken und Punktwolke zu einer Sammlung. Der Rahmen, das Malen und der Grund
// dafür stehen in `collect.typ`, das Rechnen in `rechnung.typ`; hier nur, was
// an einem Diagramm fest ist.

#import "config.typ": doc-word
#import "collect.typ": (achse-pruefen, daten-element, hinschreiben, ist-zahl, lesbar,
                        passende-größe, sammlung-pruefen)
#import "internal.typ": nackt
#import "rechnung.typ": maß

// Das Zeichenfeld: links Platz für fünf Zeichen, oben für die Zahl über dem
// höchsten Balken und den Achsentitel, unten für zwei Zeilen.
#let zeichenfeld(w, h, g) = {
  let g = maß(calc.min(g, h / 9, w / 9))
  (g: g, x0: maß(3.0 * g), y0: maß(1.4 * g), x1: maß(w - 1.2 * g), y1: maß(h - 2.6 * g),
   yn: maß(h - 0.5 * g))
}

// Die Balkennamen: alle gleich groß, sonst sähe der längste wie der
// unwichtigste aus. Passen sie nicht nebeneinander, brechen sie in zwei Zeilen um.
#let balkennamen(namen, geo, b, farbe) = {
  let g = geo.g
  let platz = b - 0.3 * g
  let eine = calc.min(..namen.map(n => passende-größe(n, g, platz)))
  let satz(n, gr) = text(size: gr * 1pt, fill: farbe, top-edge: "cap-height", bottom-edge: "baseline",
    { set par(leading: 0.45em); set align(center); n })
  // Umgebrochen lohnt es nur, wenn die Schrift dabei größer bleibt und kein
  // einzelnes Wort über seinen Platz ragt.
  let zwei = (0.9, 0.8, 0.7, 0.6).map(k => k * g).find(gr => gr > eine and namen.all(n => {
    let m = measure(block(..nackt, width: platz * 1pt, satz(n, gr)))
    let wort = calc.max(0pt, ..lesbar(n).split(regex("[\s\-]+")).map(w => measure(satz(w, gr)).width))
    m.height <= 1.4 * g * 1pt and wort <= platz * 1pt
  }))
  for (i, n) in namen.enumerate() {
    let x = geo.x0 + b * (i + 0.5)
    if zwei == none { hinschreiben(x, geo.y1 + 0.8 * g, "middle", n, eine, farbe) } else {
      place(top + left, dx: (x - platz / 2) * 1pt, dy: (geo.y1 + 0.35 * g) * 1pt,
        block(..nackt, width: platz * 1pt, satz(n, zwei)))
    }
  }
}

/// Bars for the counts of a `collection`, one per field, summed over all
/// entries.
///
/// - `percent: true` starts with shares instead of counts; the speaker view
///   switches between the two.
/// - `reference` is an expected share, a dashed line: a number from 0 to 1 such
///   as `1/6` for a fair die, or a ratio such as `25%`.
/// - `axis: (0, 120)` keeps the axis where it is.
/// - `height` may also be a fraction such as `1fr`, for the rest of the slide.
/// - `size` is the text size, by default 0.8 of the running one, and `fill` the
///   colour of the bars.
/// - `solution` is what the speaker view shows for this chart and nobody else
///   sees. See `solution()`.
///
/// On paper the axes are empty, to draw into; with the `annotations` of a class
/// they carry what the class was shown.
///
/// Labelled `<ts-chart>`; `show <ts-chart>: set block(..)` reaches the surface.
#let bar-chart(data, percent: false, reference: none, axis: auto, width: 100%,
               height: 240pt, size: auto, fill: auto, at: "1-", enter: "fade",
               solution: none) = {
  sammlung-pruefen(data, "bar-chart")
  assert(type(percent) == bool, message: "typstage: bar-chart(percent: …) is true or false.")
  // Die Summe gemessener Spannungen über alle Gruppen sagt nichts. Ganze Zahlen
  // aus `number-field(integer: true)` sind Anzahlen mit eigener Aufschrift.
  let gemessen = data.fields.find(f => not (f.count or f.integer))
  assert(gemessen == none, message:
    "typstage: bar-chart() adds up counts over all entries. \"" + data.name + "\" measures \""
    + (if gemessen == none { "" } else { gemessen.name })
    + "\"; show it with scatter-chart() or data-table().")
  let reference = if type(reference) == ratio { reference / 100% } else { reference }
  assert(reference == none or ist-zahl(reference) and reference >= 0 and reference <= 1, message:
    "typstage: bar-chart(reference: …) is a share from 0 to 1, such as 1/6 or 25%. Not " + repr(reference))
  let achse = achse-pruefen(axis, "bar-chart")
  let bauen(def, w, h, g) = {
    let geo = zeichenfeld(w, h, g) + (prozent: percent,
      bezug: if reference == none { none } else { float(reference) }, achse: achse)
    (geo, (geo, farben) => {
      let b = (geo.x1 - geo.x0) / data.fields.len()
      balkennamen(data.fields.map(f => f.label), geo, b, farben.ink)
    })
  }
  daten-element(data, "balken", bauen, wer: "bar-chart", marke: <ts-chart>, width: width,
    height: height, size: size, fill: fill, at: at, enter: enter, solution: solution)
}

/// Points for two fields of a `collection`, one per entry, with a line of best
/// fit that the speaker view switches on.
///
/// - `x` and `y` are the names of the fields, by default the first two.
/// - `fit` is `none`, `"linear"` or `"proportional"` (through the origin). The
///   equation stands in the chart.
/// - `height`, `size`, `fill` and `solution` are those of `bar-chart()`. A fixed
///   axis is part of the field, `number-field(axis: …)`.
///
/// Labelled `<ts-chart>`.
#let scatter-chart(data, x: auto, y: auto, fit: none, width: 100%, height: 240pt,
                   size: auto, fill: auto, at: "1-", enter: "fade", solution: none) = {
  sammlung-pruefen(data, "scatter-chart")
  let namen = data.fields.map(f => f.name)
  assert(namen.len() >= 2, message:
    "typstage: scatter-chart() needs a collection with two fields, one for each axis. \""
    + data.name + "\" has only " + repr(namen.first()) + ".")
  let platz(v, sonst, wer) = {
    if v == auto { return sonst }
    let i = namen.position(n => n == (if type(v) == int { str(v) } else { v }))
    assert(i != none, message:
      "typstage: scatter-chart(" + wer + ": " + repr(v) + ") is no field of \"" + data.name
      + "\". It has " + namen.map(repr).join(", ") + ".")
    i
  }
  let ix = platz(x, if y != auto and platz(y, 1, "y") == 0 { 1 } else { 0 }, "x")
  let iy = platz(y, if ix == 1 { 0 } else { 1 }, "y")
  assert(ix != iy, message: "typstage: scatter-chart() shows the same field on both axes.")
  assert(fit in (none, "linear", "proportional"), message:
    "typstage: scatter-chart(fit: …) is none, \"linear\" or \"proportional\", not " + repr(fit))
  let bauen(def, w, h, g) = {
    let feld = zeichenfeld(w, h, g)
    let geo = feld + (yt: maß(feld.y1 + 0.8 * feld.g), x: ix, y: iy, fit: fit,
                      ax: data.fields.at(ix).axis, ay: data.fields.at(iy).axis)
    (geo, (geo, farben) => {
      let titel(f) = if f.unit == none { f.label } else {
        f.label + [ ] + doc-word("axis-in") + [ ] + f.unit
      }
      let (tx, ty) = (titel(data.fields.at(ix)), titel(data.fields.at(iy)))
      // Mittig unter der Achse: Rechts außen läge der Titel bei `1fr` auf der
      // Seitenzahl. Links davon steht „n = …“, oben rechts „… ausgeblendet“.
      let halb = geo.x1 - geo.x0 - 8.0 * geo.g
      hinschreiben((geo.x0 + geo.x1) / 2, geo.yn, "middle", tx, passende-größe(tx, geo.g, halb), farben.ink)
      hinschreiben(0, 0.5 * geo.g, "start", ty, passende-größe(ty, geo.g, geo.x1 - 6.8 * geo.g), farben.ink)
    })
  }
  daten-element(data, "punkte", bauen, wer: "scatter-chart", marke: <ts-chart>, width: width,
    height: height, size: size, fill: fill, at: at, enter: enter, solution: solution)
}

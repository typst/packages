// mm-spickzettel – handgezeichnete Formen: Karopapier (`paper: "grid"`),
// Klebestreifen (`"tape"`), Textmarkerstrich (`"highlighter"`) und
// Freihandlinien (`"hand"`). Reine Zeichenfunktionen ohne Zustand; alle
// Unregelmäßigkeiten hängen nur vom `seed` ab und sind in jedem Lauf gleich.

/// Pseudozufall in [-1, 1], abhängig von `seed` und laufender Nummer.
#let jitter(seed, i) = {
  let v = calc.sin(seed * 12.9898 + i * 78.233) * 4375.85453
  (v - calc.floor(v)) * 2 - 1
}

/// Karopapier: Linien im Abstand `pitch` über die ganze Fläche (Seitengrund).
/// Die Linien sind schmale Flächen statt Striche: Anzeigeprogramme runden
/// dünne Striche auf ganze Pixel und machen sie dadurch ungleich dick.
#let grid-paper(pitch, width, paint) = block(width: 100%, height: 100%, {
  set align(top + left)
  layout(size => {
    // Zur Blattmitte ausrichten: an gegenüberliegenden Kanten ist gleich viel
    // Karo angeschnitten, und zwar möglichst ein halbes statt eines Streifens
    let steps(total) = {
      let on-line = calc.rem(total / pitch / 2, 1)
      let on-square = calc.rem(on-line + 0.5, 1)
      let start = if calc.abs(on-line - 0.5) < calc.abs(on-square - 0.5) { on-line } else { on-square }
      range(calc.floor(total / pitch - start) + 1).map(i => (start + i) * pitch - width / 2)
    }
    for x in steps(size.width) { place(dx: x, rect(width: width, height: size.height, fill: paint)) }
    for y in steps(size.height) { place(dy: y, rect(width: size.width, height: width, fill: paint)) }
  })
})

/// Freihandlinie der Länge `length`: kaum merklich schwingend, Enden auf der
/// Achse. Waagerecht oder senkrecht (`vertical: true`).
#let hand-line(length, stroke, vertical: false, seed: 1, wobble: 0.15mm, step: 17mm) = {
  if length <= 0pt { return }
  let n = int(calc.max(2, calc.round(length / step)))
  let d = length / n
  let at(along, off) = if vertical { (off, along) } else { (along, off) }
  let offs = range(n + 1).map(i => if i == 0 or i == n { 0pt } else { wobble * jitter(seed, i) })
  curve(
    stroke: stroke,
    curve.move(at(0pt, 0pt)),
    ..range(1, n + 1).map(i => curve.cubic(
      at(d * (i - 1) + d * 0.4, offs.at(i - 1)),
      at(d * i - d * 0.4, offs.at(i)),
      at(d * i, offs.at(i)),
    )),
  )
}

/// Textmarkerstrich: ein Zug, schräg angesetzt, mit leicht schwankenden Kanten,
/// die etwas über `width` und `height` hinausragen; mit `place` setzen.
#let highlighter-stroke(width, height, fill, seed: 1) = {
  let j(i) = jitter(seed, i)
  let soft = 0.25mm
  let slant = height * 0.26
  let wob = 0.16mm
  let start = (slant + 0.2mm * j(0), wob * j(1))
  curve(
    fill: fill,
    stroke: none,
    curve.move(start),
    curve.cubic((width * 0.35, -wob), (width * 0.65, wob * 1.5), (width + 0.2mm * j(2), wob * j(3))),
    // rechtes Ende: Keilspitze, unten etwas zurück
    curve.quad((width + soft, height * 0.45), (width - slant * 0.8, height + wob * j(4))),
    curve.cubic((width * 0.65, height + wob * 1.2), (width * 0.35, height - wob), (0.1mm, height + wob * j(5))),
    curve.quad((-soft, height * 0.55), start),
    curve.close(mode: "straight"),
  )
}

/// Klebestreifen mit gezackten Enden.
#let tape-strip(width, height, fill, teeth: 5, depth: 0.9mm) = {
  let d = height / teeth
  let right-side = range(teeth).map(i => (
    (width - depth, d * (i + 0.5)),
    (width, d * (i + 1)),
  )).flatten()
  let pairs(xs) = xs.chunks(2)
  let left-side = range(teeth).map(i => (
    (depth, height - d * (i + 0.5)),
    (0pt, height - d * (i + 1)),
  )).flatten()
  polygon(fill: fill, stroke: none, (0pt, 0pt), (width, 0pt), ..pairs(right-side), (0pt, height), ..pairs(left-side))
}

/// Titel in Handschrift: ein `I` ohne Serifen läse sich dort wie eine Eins
/// („SEK 11“). Römische Zahlen bekommen deshalb Querstriche wie von Hand.
#let hand-title(body) = {
  show regex("\\bI{1,3}\\b"): it => it.text.clusters().map(_ => {
    box(inset: (x: 0.09em), {
      "I"
      context {
        let tall = measure(text(top-edge: "bounds", bottom-edge: "baseline", "I")).height
        let wide = measure("I").width
        let bar = 0.085em.to-absolute()
        let reach = 0.13em.to-absolute()
        let lean = calc.max(0pt, tall * 0.13)
        let pen = std.stroke(paint: text.fill, thickness: bar, cap: "round")
        let serif(shift, up) = place(bottom + left, dx: shift + wide / 2 - reach, dy: -up, line(end: (2 * reach, 0pt), stroke: pen))
        serif(-lean / 2, bar / 2)
        serif(lean / 2, tall - bar / 2)
      }
    })
  }).join(h(-0.08em)) // die Querstriche nebeneinanderstehender I rücken zusammen
  body
}

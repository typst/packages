// A drawing that moves: shapes set in Typst, animated on a canvas.
//
// Typst knows the geometry, the browser moves it. `shape` describes one shape,
// `model` collects them, hands them to the frame as JSON and draws the same
// list with Typst's own means where nothing moves: on paper and in the
// overview.

#import "config.typ": ohne-kommentare
#import "internal.typ": ist-html, name-of
#import "themes.typ": theme-state
#import "media.typ": embed
#import "bridge.typ": bridge-job

/// Das Bootskript, beim Übersetzen gelesen. Wie `geogebra-boot.js` ohne
/// Versionsnummer, denn es geht nie über ein CDN: es steht im `srcdoc`.
#let boot = ohne-kommentare(read("../assets/model-boot.js"))

#let punkt(p, was) = {
  assert(type(p) == array and p.len() == 2
    and p.all(x => type(x) in (int, float)), message:
    "typstage: " + was + " takes points as pairs of plain numbers such as "
    + "`(2, 1.5)`, in the model's own units, not " + repr(p) + ".")
  p
}

/// One shape of a `model`.
///
/// Points are pairs of plain numbers in units of your choosing, with y
/// pointing *up* as in a coordinate system. `model` decides through its
/// `camera` how large a unit becomes.
///
/// - `group` names the shape so `motion` can move it. Neighbouring shapes with
///   the same name move as one. `parent` puts a second name around several
///   groups, for fading them together.
/// - `view` says where the shape shows: `0` only in the first view, `1` only
///   in the second, `auto` in both.
/// - `fill` is a color or a linear or radial gradient, `stroke` a dictionary
///   `(paint: .., thickness: ..)` with the thickness as a plain number in the
///   same units as the points. Both `none` draws nothing.
/// - `label` writes text centred on the first point instead of drawing a path;
///   `size` is its height in model units and `fill` its color.
/// - `paint` replaces `view`, `fill`, `stroke` and `shift` by a list of
///   dictionaries with those keys, each painting the same outline once more:
///   a pipe is a dark line, a lighter one on it and a highlight `shift`ed
///   aside.
#let shape(
  ..points,
  closed: true,
  fill: none,
  stroke: none,
  view: auto,
  shift: (0, 0),
  group: none,
  parent: none,
  label: none,
  size: 0.3,
  paint: none,
) = {
  assert(points.named().len() == 0, message:
    "typstage: shape() does not know " + points.named().keys().map(k => "`" + k + "`").join(", ")
    + ". It takes points and `closed`, `fill`, `stroke`, `view`, `shift`, `group`, "
    + "`parent`, `label`, `size`, `paint`.")
  let pts = points.pos()
  // Ein Feld von Punkten ist so gut wie die Punkte einzeln.
  if pts.len() == 1 and type(pts.first()) == array and pts.first().len() > 0 and type(pts.first().first()) == array { pts = pts.first() }
  assert(pts.len() > 0, message: "typstage: shape() needs at least one point.")
  let pts = pts.map(p => punkt(p, "shape()"))
  assert(label == none or type(label) == str, message:
    "typstage: the `label` of a shape is drawn by the browser and has to be a string, not "
    + str(type(label)) + ".")
  let anstriche = if paint != none { paint } else { ((view: view, fill: fill, stroke: stroke, shift: shift),) }
  anstriche = anstriche.map(a => {
    let a = (view: view, fill: none, stroke: none, shift: (0, 0)) + a
    assert(a.view in (auto, 0, 1), message:
      "typstage: the `view` of a shape is 0, 1 or auto, not " + repr(a.view) + ".")
    assert(a.fill == none or type(a.fill) in (color, gradient), message:
      "typstage: the `fill` of a shape is a color, a gradient or none, not " + str(type(a.fill)) + ".")
    assert(type(a.fill) != gradient or a.fill.kind() != gradient.conic, message:
      "typstage: a shape can be filled with a linear or a radial gradient, not with a conic one.")
    assert(a.stroke == none or (type(a.stroke) == dictionary
      and type(a.stroke.at("paint", default: none)) == color
      and type(a.stroke.at("thickness", default: none)) in (int, float)), message:
      "typstage: the `stroke` of a shape is `(paint: <color>, thickness: <number>)`, with the "
      + "thickness in the model's own units, not " + repr(a.stroke) + ".")
    let _ = punkt(a.shift, "the `shift` of a shape")
    a
  })
  ((points: pts, closed: closed, group: group, parent: parent, label: label, size: size, paint: anstriche),)
}

// ── Für den Browser ───────────────────────────────────────────────────────
#let rd(x, stellen: 3) = calc.round(x, digits: stellen)
/// Wie viele Nachkommastellen ein Modell braucht: ein Zehntausendstel der
/// engsten Kamera, mindestens drei.
///
/// Drei Stellen fest galten einmal für alle. Ein Modell in Metern, dessen
/// Zelle 20 Mikrometer misst, kam im Browser als lauter Nullen an, während
/// das Papier es richtig zeichnete.
#let stellen-fuer(kameras) = {
  let b = calc.min(..kameras.map(k => calc.min(k.at(2) - k.at(0), k.at(3) - k.at(1))))
  calc.max(3, 4 - int(calc.floor(calc.log(b))))
}
#let hex(c) = rgb(c).to-hex()
// Zwischen den Stufen rechnet Typst in seinem eigenen Farbraum, die Leinwand
// in sRGB. Elf Zwischenstufen gleichen das an.
#let verlauf(v) = {
  if v == none { return none }
  if type(v) == color { return hex(v) }
  let stellen = (v.stops().map(s => s.at(1)) + range(11).map(i => i * 10%)).dedup().sorted()
  let z = stellen.map(p => (rd(p / 100%), hex(v.sample(p))))
  if v.kind() == gradient.linear { (w: calc.round(v.angle().deg(), digits: 1), z: z) }
  else { (m: v.center().map(x => x / 100%), r: v.radius() / 100%, z: z) }
}
#let export(formen, stellen: 3) = formen.map(t => (
  g: t.group, o: t.parent, z: t.closed,
  p: t.points.map(p => (rd(p.at(0), stellen: stellen), rd(p.at(1), stellen: stellen))).flatten(),
  b: t.paint.map(a => (
    a: if a.view == auto { none } else { a.view },
    ..if t.label != none { (t: t.label, gr: t.size, f: hex(if a.fill == none { black } else { a.fill })) } else {
      (f: verlauf(a.fill), s: if a.stroke == none { none } else { (hex(a.stroke.paint), rd(a.stroke.thickness, stellen: stellen)) }, d: a.shift)
    },
  )),
))
// Was in ein `<script>` geht, darf kein `</` enthalten: ein `</script>` in
// einer Beschriftung beendete sonst das Skript mitten im Wort.
#let js(x) = json.encode(x, pretty: false).replace("</", "<\\/")

// ── Standbild ─────────────────────────────────────────────────────────────
#let blass(v, o) = {
  if v == none or o >= 1 { return v }
  let q = (1 - o) * 100%
  if type(v) == color { return v.transparentize(q) }
  let st = v.stops().map(s => (s.at(0).transparentize(q), s.at(1)))
  if v.kind() == gradient.linear { gradient.linear(..st, angle: v.angle()) }
  else { gradient.radial(..st, center: v.center(), radius: v.radius()) }
}
#let zeichnung(formen, kamera, breite, hoehe, ansicht, schilder, schrift, tinte, grund, saumbreite) = {
  let (x0, y0, x1, y1) = kamera
  let q = calc.min(breite / 1pt / (x1 - x0), hoehe / 1pt / (y1 - y0))
  // Ursprung der Zeichnung im Kasten
  let (ox, oy) = (breite / 1pt / 2 - (x0 + x1) / 2 * q, hoehe / 1pt / 2 + (y0 + y1) / 2 * q)
  let ort((x, y)) = ((ox + x * q) * 1pt, (oy - y * q) * 1pt)
  block(width: breite, height: hoehe, clip: true, {
    for t in formen { for a in t.paint {
      if a.view != auto and a.view != ansicht { continue }
      let o = t.at("opacity", default: 1)
      if t.label != none {
        let (x, y) = ort(t.points.first())
        place(top + left, dx: x, dy: y, place(center + horizon, text(
          font: schrift, size: t.size * q * 1pt, weight: 600, fill: blass(if a.fill == none { black } else { a.fill }, o),
          top-edge: "bounds", bottom-edge: "bounds", t.label)))
        continue
      }
      let pts = t.points.map(p => ort((p.at(0) + a.shift.at(0), p.at(1) + a.shift.at(1))))
      // Auf die eigene Ecke bezogen: daran misst Typst den Verlauf.
      let l = calc.min(..pts.map(p => p.at(0)))
      let r = calc.min(..pts.map(p => p.at(1)))
      let pts = pts.map(p => (p.at(0) - l, p.at(1) - r))
      place(top + left, dx: l, dy: r, curve(
        fill: blass(a.fill, o),
        stroke: if a.stroke == none { none } else {
          (paint: blass(a.stroke.paint, o), thickness: a.stroke.thickness * q * 1pt, cap: "round", join: "round") },
        curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p)),
        ..if t.closed { (curve.close(mode: "straight"),) }))
    } }
    if saumbreite > 0 {
      let saum(b, h, w, wo) = place(wo, rect(width: b, height: h, stroke: none, fill: gradient.linear(
        (grund, 0%), (grund, 12%), (grund.transparentize(40%), 50%), (grund.transparentize(100%), 100%), angle: w)))
      let (a, b) = (breite * 4.5% * saumbreite, hoehe * 6% * saumbreite)
      saum(a, 100%, 0deg, left + top); saum(a, 100%, 180deg, right + top)
      saum(100%, b, 90deg, left + top); saum(100%, b, 270deg, left + bottom)
    }
    for s in schilder {
      let (u, v) = s.at
      let hh = s.size * 0.75
      if s.target != none {
        let (zx, zy) = ort(s.target)
        place(top + left, line(start: (u, v + if v < zy { hh } else { -hh }), end: (zx, zy), stroke: 1.3pt + tinte))
        place(top + left, dx: zx - 3pt, dy: zy - 3pt, circle(radius: 3pt, fill: tinte, stroke: 1pt + grund))
      }
      place(top + left, dx: u, dy: v, place(center + horizon, box(fill: grund, radius: 3pt, height: 2 * hh, inset: (x: 5pt),
        align(horizon, text(font: schrift, size: s.size, weight: 600, fill: tinte, top-edge: "ascender", bottom-edge: "descender", s.text)))))
    }
  })
}

#let formen-pruefen(shapes, wer) = assert(
  type(shapes) == array and shapes.len() > 0
    and shapes.all(t => type(t) == dictionary and "points" in t and "paint" in t),
  message: "typstage: " + wer + " takes the shapes joined in a block: "
    + "`{ shape(..); shape(..) }`.")
#let kamera-pruefen(k) = assert(
  type(k) == array and k.len() == 4 and k.all(x => type(x) in (int, float))
    and k.at(2) > k.at(0) and k.at(3) > k.at(1),
  message: "typstage: the `camera` of a model is `(left, bottom, right, top)` in model units, "
    + "with left < right and bottom < top, not " + repr(k) + ".")
/// Ohne `camera` ist die ganze Zeichnung zu sehen, mit etwas Luft ringsum.
#let kamera-oder-alles(k, shapes) = {
  if k != none { kamera-pruefen(k); return k }
  let p = shapes.map(t => t.points).join()
  let (x, y) = (p.map(q => q.at(0)), p.map(q => q.at(1)))
  let gross = calc.max(calc.max(..x) - calc.min(..x), calc.max(..y) - calc.min(..y))
  // Ein einzelner Punkt hat keine Ausdehnung, die Kamera braucht aber eine.
  let rand = 0.08 * if gross > 0 { gross } else { 0.1 }
  (calc.min(..x) - rand, calc.min(..y) - rand, calc.max(..x) + rand, calc.max(..y) + rand)
}
// Braucht einen Kontext.
#let aussehen(font, ink, background) = (
  if font == auto { text.font } else { font },
  if ink != auto { ink } else if type(text.fill) == color { text.fill } else { black },
  if background == auto { theme-state.get().paper } else { background },
)
#let schilder-lesen(labels) = labels.map(s => {
  assert(type(s) == dictionary and "name" in s and "text" in s and "at" in s, message:
    "typstage: a label of a model is `(name: .., text: .., at: (x, y), target: (x, y))`, not " + repr(s) + ".")
  assert(type(s.text) == str, message:
    "typstage: the `text` of a model's label is set by the browser and has to be a string, not " + str(type(s.text)) + ".")
  let s = (target: none, size: 16pt) + s
  s + (at: s.at.map(x => x.to-absolute()), size: s.size.to-absolute())
})

/// The still picture of a model, on its own.
///
/// What `model` puts on paper, for places where nothing is to move: a title
/// slide, a handout, a worksheet. Takes the same `shapes`, `camera`, `labels`
/// and looks; every label given is drawn. A shape may carry `opacity`.
#let model-still(
  shapes,
  camera: none,
  width: 100%,
  height: 200pt,
  view: 0,
  labels: (),
  edges: 1,
  font: auto,
  ink: auto,
  background: auto,
) = {
  formen-pruefen(shapes, "model-still()")
  block(width: width, height: height, std.layout(platz => {
    let (schrift, tinte, grund) = aussehen(font, ink, background)
    zeichnung(shapes, kamera-oder-alles(camera, shapes), platz.width, height.to-absolute(), view,
      schilder-lesen(labels), schrift, tinte, grund, edges)
  }))
}

/// A moving drawing with two views, a camera and labels.
///
/// `name` identifies it on the slide. Give the same model the same `key` on
/// neighbouring slides and it carries on across the slide change: the next
/// slide takes over picture, view and motion where they stood and the camera
/// travels on from there.
///
/// - `shapes` is everything `shape(..)` returned, joined; drawn in this order.
/// - `camera` is the part of the drawing to show, `(left, bottom, right, top)`
///   in model units. It is fitted into `width` × `height`.
/// - `view` is `0` or `1`. Between the two the picture cross-fades.
/// - `labels` are dictionaries `(name: .., text: .., at: (x, y), target: (x, y))`:
///   `at` in lengths from the top left of the box, `target` in model units or
///   `none`. `visible` says which are visible: `"all"` or a list of names.
/// - `state` is a dictionary of your own, read by `motion`.
/// - `steps` is a list of pairs `(step, changes)`. Changes may carry `camera`,
///   `view`, `visible` and every key of `state`.
/// - `motion` is JavaScript, usually `read("motion.js")`. See the manual.
/// - `data` is handed to `motion` as `m.data`.
/// - `still` describes the picture on paper: `camera`, `view`, `visible`, and
///   `pose`, a function from the list of shapes to the list to draw. A shape
///   may carry `opacity` there.
/// - `frame` is the height the model may use while it travels, if that is more
///   than `height`: room below that belongs to something else once it stands.
/// - `edges` scales the soft edge into the paper, `0` leaves it off.
/// - `toggle` lets a click on the model switch the view.
/// - `css` goes into the frame, for an `@font-face`.
///
/// On paper and in the overview the still stands in its place. There it is
/// labelled `<ts-model-still>`.
#let model(
  name,
  shapes,
  camera: none,
  width: 100%,
  height: 200pt,
  view: 0,
  labels: (),
  visible: (),
  state: (:),
  steps: (),
  motion: none,
  data: (:),
  still: (:),
  key: auto,
  frame: auto,
  edges: 1,
  toggle: true,
  font: auto,
  ink: auto,
  background: auto,
  css: "",
  at: "1-",
  enter: "fade",
) = context {
  let name = name-of(name)
  formen-pruefen(shapes, "model()")
  assert(type(height) == length, message:
    "typstage: the `height` of a model has to be a length such as `200pt`, not " + repr(height) + ".")
  let hoehe = height.to-absolute()
  let rahmen = if frame == auto { hoehe } else { calc.max(frame.to-absolute(), hoehe) }
  let camera = kamera-oder-alles(camera, shapes)
  let (schrift, tinte, grund) = aussehen(font, ink, background)
  let labels = schilder-lesen(labels)
  let zeigen(n) = {
    if n == "all" { return labels.map(s => s.name) }
    assert(type(n) == array, message:
      "typstage: `visible` of a model is \"all\" or a list of label names, not " + repr(n) + ".")
    for x in n { assert(x in labels.map(s => s.name), message:
      "typstage: a model makes the label \"" + str(x) + "\" visible, but none of its labels has that name.") }
    n
  }
  let ansicht-pruefen(v) = assert(v in (0, 1), message: "typstage: the `view` of a model is 0 or 1, not " + repr(v) + ".")
  let eigen = ("camera", "view", "visible")
  for k in state.keys() { assert(k not in eigen, message:
    "typstage: `" + k + "` is a parameter of model() itself and cannot be a key of its `state`.") }
  ansicht-pruefen(view)
  let start = (camera: camera, view: view, visible: zeigen(visible)) + state
  let steps = steps.map(p => {
    assert(type(p) == array and p.len() == 2 and type(p.at(1)) == dictionary, message:
      "typstage: the `steps` of a model are pairs `(step, changes)`, for example "
      + "`((2, (view: 1)),)`, not " + repr(p) + ".")
    let (n, z) = p
    for k in z.keys() { assert(k in start, message:
      "typstage: a step of a model changes `" + k + "`, which is neither `camera`, `view` or `visible` "
      + "nor a key of its `state`.") }
    if "camera" in z { kamera-pruefen(z.camera) }
    if "view" in z { ansicht-pruefen(z.view) }
    if "visible" in z { z.visible = zeigen(z.visible) }
    (n, z)
  })
  assert(motion == none or type(motion) == str, message:
    "typstage: the `motion` of a model is JavaScript as a string, usually `read(\"motion.js\")`, not " + str(type(motion)) + ".")
  assert(motion == none or not lower(motion).contains("</script"), message:
    "typstage: the `motion` of a model must not contain `</script`.")
  for k in still.keys() { assert(k in ("camera", "view", "visible", "pose"), message:
    "typstage: the `still` of a model knows `camera`, `view`, `visible` and `pose`, not `" + k + "`.") }

  let familien = if type(schrift) == str { (schrift,) } else { schrift.map(f => if type(f) == dictionary { f.name } else { f }) }
  let stapel = (familien.map(f => "'" + f + "'") + ("system-ui", "sans-serif")).join(",")
  let dokument = ("<!doctype html><meta charset=\"utf-8\"><style>" + css
    + "html,body{overflow:hidden;margin:0}body{position:absolute;inset:0;background:" + hex(grund) + "}"
    + "canvas,svg{position:absolute;inset:0;width:100%;height:100%;display:block}"
    + "svg{user-select:none;-webkit-user-select:none}"
    // Gedruckt wird das Standbild darunter: die Leinwand ist auf das Fenster
    // gerechnet und nicht auf das Blatt.
    + "@media print{html,body{background:none}canvas,svg{display:none}}</style><body><script>"
    + "var FORMEN=" + js(export(shapes, stellen: stellen-fuer(
        (camera,) + steps.map(p => p.at(1)).filter(z => "camera" in z).map(z => z.camera)))) + ",DATEN=" + js(data) + ",START=" + js(start)
    + ",HOEHE=" + str(hoehe.pt()) + ",SCHLUESSEL=" + js(if key == auto { name } else { name-of(key) })
    + ",GRUND=" + js(hex(grund)) + ",TINTE=" + js(hex(tinte)) + ",SCHRIFT=" + js(stapel)
    + ",SAUMBREITE=" + str(edges) + ",KLICK=" + js(toggle)
    + ",SCHILDER=" + js(labels.map(s => (name: s.name, text: s.text, pos: s.at.map(x => x.pt()), ziel: s.target, gr: s.size.pt())))
    + ";var BEWEGUNG=" + (if motion == none { "null" } else { "function(m){\"use strict\";\n" + motion + "\n}" })
    + ";</script><script>" + boot + "</script></body>")

  let pose = still.at("pose", default: t => t)
  let papier = start + still
  papier.visible = zeigen(papier.visible)
  let bild = [#block(width: 100%, height: rahmen, align(top + left, model-still(
    pose(shapes), camera: papier.camera, height: hoehe, view: papier.view,
    labels: labels.filter(s => s.name in papier.visible), edges: edges, font: schrift, ink: tinte,
    background: grund)))<ts-model-still>]
  // Im Browser steht der Rahmen in einem Block, der `width` schon trägt; ein
  // Prozentwert zählte sonst zweimal, aus der Hälfte wurde ein Viertel.
  let breite = if ist-html() { 100% } else { width }
  let lebend = embed(html: dokument, bridge: name, width: breite, height: rahmen, at: at, enter: enter, fallback: bild)
  if ist-html() {
    // Unter dem Rahmen liegt das Standbild. Im Vortrag ist es verdeckt und
    // wird nicht gezeichnet (Stilblatt, `ts-model-still`); gebraucht wird es,
    // wo typstage die Rahmen weglaesst: Uebersicht, Vorschau, Druck.
    block(width: width, height: rahmen, {
      place(top + left, bild)
      place(top + left, lebend)
    })
  } else { lebend }
  for (n, z) in steps { bridge-job(name, (s: z), at: n) }
}

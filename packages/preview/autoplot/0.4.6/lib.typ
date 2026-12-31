// autoplot: the graph and the study of a function, with no ranges or domains to give.
//
//   #import "@preview/autoplot:0.4.6": autoplot
//   #autoplot($x^3 / (x^2 - 1)$)
//   #autoplot($x e^(-x)$, study: true)
//   #autoplot($x^2$, $x + 2$, areas: true)
//
// autoplot.wasm does the maths (Rust, see the repository); this file only writes and draws.

#import "lang.typ": languages

#let _motor = plugin("autoplot.wasm")

// ───────────── From a Typst formula to plain text ─────────────

#let _texto(it) = {
  if type(it) == str { return it }
  if type(it) == symbol { return str(it) }
  let n = repr(it.func())
  if n == "equation" { _texto(it.body) }
  else if n == "sequence" { it.children.map(_texto).join("") }
  else if n == "space" or n == "h" or n == "align-point" { " " }
  else if n == "text" or n == "symbol" { it.text }
  else if n == "frac" { "((" + _texto(it.num) + ")/(" + _texto(it.denom) + "))" }
  else if n == "root" {
    if it.at("index", default: none) == none { " sqrt(" + _texto(it.radicand) + ")" }
    else { " root(" + _texto(it.index) + " , " + _texto(it.radicand) + ")" }
  } else if n == "attach" {
    let r = _texto(it.base)
    if it.at("b", default: none) != none { r += "_(" + _texto(it.b) + ")" }
    if it.at("t", default: none) != none { r += "^(" + _texto(it.t) + ")" }
    " " + r
  } else if n == "lr" {
    let s = _texto(it.body).trim()
    if s.starts-with("|") { " abs(" + s.slice(1, s.len() - 1) + ")" } else { s }
  } else if n == "cases" {
    " cases:" + it.children.map(fila => {
      let partes = if repr(fila.func()) == "sequence" { fila.children } else { (fila,) }
      let i = partes.position(p => repr(p.func()) == "align-point")
      let palabra = regex("^\s*(if|si|se|wenn|baldin)\b")
      if i == none { i = partes.position(p => repr(p.func()) == "text" and p.text.contains(palabra)) }
      if i == none { panic("autoplot: every piece needs its condition: cases(x^2 & \"if\" x<1, …)") }
      let junta(v) = v.filter(p => repr(p.func()) != "align-point").map(_texto).join("")
      junta(partes.slice(0, i)) + " @ " + junta(partes.slice(i)).replace(palabra, "")
    }).join(" # ")
  } else if n == "op" { " " + _texto(it.text) + " " }
  else if n == "styled" { _texto(it.child) }
  else { panic("autoplot: cannot read '" + n + "' inside a formula") }
}

/// The computed data, in case you want to use it yourself: one study per function, the intersections and the axes.
///
/// - functions (content, str): Each function of x, as a formula (`$x^2 - 1$`) or as text (`"x^2 - 1"`).
/// - study (bool): Look for exact forms (roots, e, logarithms) of every number.
/// - areas (bool): Also compute the regions between the graphs.
#let data(..functions, study: true, areas: false, commands: ()) = json(_motor.plot_all(
  bytes(functions.pos().map(_texto).join("\u{1}")),
  bytes(((if study { ("estudio",) } else { () }) + (if areas { ("areas",) } else { () }) + commands).join(" ", default: "")),
))

/// `data`, en español.
#let datos(..funciones, estudio: true, areas: false) = data(..funciones, study: estudio, areas: areas)

// ───────────── Elements added to the graph ─────────────

// English values are turned into the internal (Spanish) ones; the Spanish ones are accepted as they are
#let _valores = (cross: "cruz", outside: "fuera", below: "debajo", above: "encima", box: "caja",
  disc: "disco", hollow: "hueco", square: "cuadrado", diamond: "rombo")
#let _valor(v) = if type(v) != str { v } else if v == "cross" { "cruz" } else { _valores.at(v, default: v) }
// As a point shape, "cross" is the marker, not the axes style
#let _forma(v) = if v == "cross" { "cruz" } else { _valor(v) }

/// A function with its own stroke or name.
///
/// - formula (content, str): Like the ones passed directly to `autoplot`.
/// - stroke (auto, stroke): Colour, thickness and dash: `red`, `2pt`, `(paint: red, dash: "dashed")`.
/// - name (auto, content): What the legend says.
#let graph(formula, stroke: auto, name: auto) = (autoplot: "funcion", formula: formula, trazo: stroke, nombre: name)

/// A point. The window grows so that it can be seen.
///
/// - x (float): Abscissa.
/// - y (float): Ordinate.
/// - label (none, content): Text next to the point.
/// - color (color): Colour of the marker.
/// - shape (str): `"disc"`, `"hollow"`, `"cross"`, `"square"` or `"diamond"`.
/// - size (length): Radius of the marker.
/// - position (auto, alignment): Where the label goes (`top`, `bottom + left`…); `auto` looks for room.
/// - legend (none, content): Entry in the legend.
#let point(x, y, label: none, color: black, shape: "disc", size: 2.2pt, position: auto, legend: none) = (
  autoplot: "punto", x: x, y: y, etiqueta: label, color: color, forma: _forma(shape), tam: size, posicion: position, leyenda: legend)

#let _linea(clase, a, b, trazo, etiqueta, posicion, leyenda) = (
  autoplot: clase, a: a, b: b, trazo: trazo, etiqueta: etiqueta, posicion: posicion, leyenda: leyenda)

/// The segment joining two points `(x, y)`.
#let segment(a, b, stroke: auto, label: none, position: auto, legend: none) = _linea("segmento", a, b, stroke, label, position, legend)

/// The straight line through two points `(x, y)`.
#let line-through(a, b, stroke: auto, label: none, position: auto, legend: none) = _linea("recta", a, b, stroke, label, position, legend)

/// The vertical line `x = value`.
#let vline(x, stroke: auto, label: none, position: auto, legend: none) = _linea("vertical", (x, 0), none, stroke, label, position, legend)

/// The horizontal line `y = value`.
#let hline(y, stroke: auto, label: none, position: auto, legend: none) = _linea("horizontal", (0, y), none, stroke, label, position, legend)

/// A vector: `arrow-to(end)` starts at the origin; `arrow-to(start, end)`, wherever you say.
#let arrow-to(..points, stroke: auto, label: none, position: auto, legend: none) = {
  let p = points.pos()
  let (a, b) = if p.len() == 1 { ((0, 0), p.first()) } else { (p.at(0), p.at(1)) }
  _linea("vector", a, b, stroke, label, position, legend)
}

/// A text at the coordinates `(x, y)`.
///
/// - position (alignment): On which side of the point it goes (`top`, `bottom + left`…); centred by default.
/// - fill (auto, str, none): `"box"`, `"halo"` or `none`; `auto`, the one of the labels (`label-fill`).
#let note(x, y, body, position: center + horizon, fill: auto) = (autoplot: "texto", x: x, y: y, cuerpo: body, posicion: position, fondo: _valor(fill), leyenda: none)

/// A shaded region: vertical band (`x`), horizontal band (`y`) or rectangle (both).
#let shade(x: auto, y: auto, color: rgb("#1f77b4").transparentize(85%), legend: none) = (autoplot: "franja", x: x, y: y, color: color, leyenda: legend)

// Los mismos elementos, en español

/// Una función con su propio trazo o nombre.
#let funcion(formula, trazo: auto, nombre: auto) = graph(formula, stroke: trazo, name: nombre)
/// Un punto: `forma` es `"disco"`, `"hueco"`, `"cruz"`, `"cuadrado"` o `"rombo"`.
#let punto(x, y, etiqueta: none, color: black, forma: "disco", tam: 2.2pt, posicion: auto, leyenda: none) = point(x, y, label: etiqueta, color: color, shape: forma, size: tam, position: posicion, legend: leyenda)
/// El segmento que une dos puntos.
#let segmento(a, b, trazo: auto, etiqueta: none, posicion: auto, leyenda: none) = _linea("segmento", a, b, trazo, etiqueta, posicion, leyenda)
/// La recta que pasa por dos puntos.
#let recta(a, b, trazo: auto, etiqueta: none, posicion: auto, leyenda: none) = _linea("recta", a, b, trazo, etiqueta, posicion, leyenda)
/// La recta vertical `x = valor`.
#let vertical(x, trazo: auto, etiqueta: none, posicion: auto, leyenda: none) = vline(x, stroke: trazo, label: etiqueta, position: posicion, legend: leyenda)
/// La recta horizontal `y = valor`.
#let horizontal(y, trazo: auto, etiqueta: none, posicion: auto, leyenda: none) = hline(y, stroke: trazo, label: etiqueta, position: posicion, legend: leyenda)
/// Un vector: `vector(hasta)` o `vector(desde, hasta)`.
#let vector(..puntos, trazo: auto, etiqueta: none, posicion: auto, leyenda: none) = arrow-to(..puntos.pos(), stroke: trazo, label: etiqueta, position: posicion, legend: leyenda)
/// Un texto en las coordenadas `(x, y)`; `fondo` es `"caja"`, `"halo"` o `none`.
#let texto(x, y, cuerpo, posicion: center + horizon, fondo: auto) = note(x, y, cuerpo, position: posicion, fill: fondo)
/// Una zona sombreada.
#let franja(x: auto, y: auto, color: rgb("#1f77b4").transparentize(85%), leyenda: none) = shade(x: x, y: y, color: color, legend: leyenda)

// ───────────── Writing ─────────────

#let _m(s) = eval(s, mode: "math")
// With decimal commas, the separator of intervals and points becomes ";" next to a decimal number
#let _sep(t, a, b) = if t.decimal == "," and (a.contains("\"") or b.contains("\"")) { "\";\" " } else { ", " }
#let _intervalo(tx, a, b, ia: false, ib: false) = {
  let abre = if ia { "[" } else if tx.open { "]" } else { "(" }
  let cierra = if ib { "]" } else if tx.open { "[" } else { ")" }
  // As symbols with `lr`, so that reversed brackets still size and space well
  if tx.open { "lr(\\" + abre + " " + a.s + _sep(tx, a.s, b.s) + b.s + " \\" + cierra + ")" }
  else { abre + a.s + _sep(tx, a.s, b.s) + b.s + cierra }
}
#let _punto(tx, x, y) = "(" + x.s + _sep(tx, x.s, y.s) + y.s + ")"
#let _ecuacion(v, x) = v + (if x.exact { " = " } else { " approx " }) + x.s
#let _recta(m, n) = {
  let mx = if m.s == "1" { "x" } else if m.s == "-1" { "-x" } else { m.s + " x" }
  if n.s == "0" { "y = " + mx } else if n.s.starts-with("-") { "y = " + mx + " - " + n.s.slice(1) } else { "y = " + mx + " + " + n.s }
}

// ───────────── Dibujo ─────────────

#let _azul = rgb("#1f77b4")
#let _rojo = rgb("#d62728")
#let _gris = luma(120)
#let _colores = (_azul, rgb("#ff7f0e"), rgb("#9467bd"), rgb("#8c564b"))
#let _nombres = ("f", "g", "h", "j")

// Un trazo del usuario sobre el de partida: lo que no diga se queda como estaba
#let _trazo(dado, base) = {
  if dado == auto or type(dado) == bool { return base }
  let s = stroke(dado)
  let out = base
  for (k, v) in (paint: s.paint, thickness: s.thickness, dash: s.dash, cap: s.cap, join: s.join) {
    if v != auto { out.insert(k, v) }
  }
  out
}

// Fondo de un texto: caja traslúcida, borde blanco alrededor de las letras o nada
#let _caja(c, estilo) = if estilo == "caja" {
  box(fill: white.transparentize(20%), inset: 1pt, c)
} else if estilo == "halo" {
  box(inset: 1pt, { place(top + left, { set text(stroke: 2.4pt + white); c }); c })
} else if estilo == none { box(inset: 1pt, c) } else {
  panic("autoplot: a fill is \"box\", \"halo\" or none")
}

// La caja de un rótulo es la de sus letras de verdad (paréntesis, fracciones y raíces incluidos)
#let _fondo(c, estilo) = _caja({ set text(top-edge: "bounds", bottom-edge: "bounds"); c }, estilo)

// Marcas cada `paso`, escritas en múltiplos de π cuando el paso lo es
#let _marcas(paso, lo, hi, coma) = {
  let r = paso / calc.pi * 12
  let en-pi = calc.abs(r - calc.round(r)) < 1e-9
  range(int(calc.ceil(lo / paso - 1e-9)), int(calc.floor(hi / paso + 1e-9)) + 1).filter(k => k != 0).map(k => {
    let v = k * paso
    let t = if en-pi {
      let num = int(calc.round(r)) * k
      let g = calc.gcd(num, 12)
      let (n, q) = (calc.quo(num, g), calc.quo(12, g))
      let arriba = if n == 1 { "pi" } else if n == -1 { "-pi" } else { str(n).replace("−", "-") + " pi" }
      if q == 1 { arriba } else { "(" + arriba + ")/" + str(q) }
    } else {
      let d = str(calc.round(v, digits: 6)).replace("−", "-")
      if d.contains(".") { "\"" + d.replace(".", coma).replace("-", "−") + "\"" } else { d }
    }
    (v, t)
  })
}

#let _marca(forma, color, r) = {
  let t = 0.9pt + color
  if forma == "disco" { circle(radius: r, fill: color, stroke: 0.8pt + color) }
  else if forma == "hueco" { circle(radius: r, fill: white, stroke: 0.8pt + color) }
  else if forma == "cuadrado" { rect(width: 2 * r, height: 2 * r, fill: color) }
  else if forma == "rombo" { polygon(fill: color, (r, -0.3 * r), (2.3 * r, r), (r, 2.3 * r), (-0.3 * r, r)) }
  else if forma == "cruz" { box(width: 2 * r, height: 2 * r, { place(line(start: (0pt, 0pt), end: (2 * r, 2 * r), stroke: t)); place(line(start: (0pt, 2 * r), end: (2 * r, 0pt), stroke: t)) }) }
  else { panic("autoplot: unknown point shape: " + forma) }
}

#let _dibujo(d, w, h, op) = {
  let varias = d.funcs.len() > 1
  let (x0, x1) = d.xrange
  let (y0, y1) = d.yrange
  let px(x) = (x - x0) / (x1 - x0) * w
  let py(y) = (y1 - y) / (y1 - y0) * h
  let fuera = op.ejes == "fuera"
  // Dónde se escriben los números de cada eje
  let ox = if fuera { 0pt } else { calc.max(0pt, calc.min(w, px(0))) }
  let oy = if fuera { h } else { calc.max(0pt, calc.min(h, py(0))) }
  let xticks = if op.paso-x == auto { d.xticks } else { _marcas(op.paso-x, x0, x1, op.tx.decimal) }
  let yticks = if op.paso-y == auto { d.yticks } else { _marcas(op.paso-y, y0, y1, op.tx.decimal) }
  let pon(dx, dy, c) = place(top + left, dx: dx, dy: dy, c)
  let raya(a, b, s) = pon(0pt, 0pt, line(start: a, end: b, stroke: s))
  // Un rótulo colocado respecto a un punto: (ax, ay) en 0, 0.5 o 1
  let rotulo(x, y, c, ax, ay) = context {
    let m = measure(c)
    pon(x - m.width * ax, y - m.height * ay, c)
  }
  let visible(x, y) = x >= x0 and x <= x1 and y >= y0 and y <= y1
  let disco(x, y, color, hueco: false, r: 2pt, forma: auto) = if visible(x, y) {
    let forma = if forma != auto { forma } else if hueco { "hueco" } else { "disco" }
    pon(px(x) - r, py(y) - r, _marca(forma, color, r))
  }
  let recortado(c) = pon(0pt, 0pt, box(width: w, height: h, clip: true, c))
  // Trazo y color de cada función
  let estilo(k) = {
    let dado = d.estilos.at(k).trazo
    if dado == auto and op.trazo != auto { dado = if type(op.trazo) == array { op.trazo.at(k, default: auto) } else { op.trazo } }
    _trazo(dado, (paint: op.colores.at(calc.rem(k, op.colores.len())), thickness: 1.3pt, cap: "round", join: "round"))
  }
  let numeros-ejes = {
    let pie(c) = _fondo(c, op.fondo-numeros)
    let (nx, ny) = op.nombres
    if fuera {
      rotulo(w + 5pt, h, pie(nx), 0, 0.5)
      rotulo(0pt, -5pt, pie(ny), 0.5, 1)
    } else {
      rotulo(w + 6pt, oy, pie(nx), 0, 0.5)
      rotulo(ox + 5pt, -3pt, pie(ny), 0, 0.5)
    }
    for (v, t) in xticks {
      if v < x0 or v > x1 or (not fuera and px(v) > w - 6pt) { continue }
      raya((px(v), oy - 2pt), (px(v), oy + 2pt), 0.6pt)
      rotulo(px(v), oy + 3pt, pie(_m(t)), 0.5, 0)
    }
    for (v, t) in yticks {
      if v < y0 or v > y1 or (not fuera and py(v) < 6pt) { continue }
      raya((ox - 2pt, py(v)), (ox + 2pt, py(v)), 0.6pt)
      rotulo(ox - 3pt, py(v), pie(_m(t)), 1, 0.5)
    }
    // Con los ejes por fuera, el cero también se numera
    if fuera {
      if x0 <= 0 and x1 >= 0 { rotulo(px(0), h + 3pt, pie($0$), 0.5, 0) }
      if y0 <= 0 and y1 >= 0 { rotulo(-3pt, py(0), pie($0$), 1, 0.5) }
    }
  }

  block(width: w, height: h, breakable: false, {
    set text(size: 0.75em)
    // Rejilla: una línea en cada marca y otra entre cada dos
    if op.rejilla != false {
      let lineas(marcas, lo, hi) = {
        let v = marcas.map(m => m.at(0))
        if v.len() == 0 { return () }
        let paso = if v.len() == 1 { calc.abs(v.first()) } else { calc.min(..v.windows(2).map(p => p.at(1) - p.at(0))) }
        // El cero falta en las marcas, así que un hueco doble no cuenta
        let medio = paso / 2
        range(int(calc.ceil(lo / medio)), int(calc.floor(hi / medio)) + 1).map(k => (k * medio, calc.even(k)))
      }
      let gruesa = _trazo(op.rejilla, (paint: luma(195), thickness: 0.4pt))
      let fina = gruesa + (paint: gruesa.paint.lighten(40%), thickness: gruesa.thickness * 0.6)
      for (v, marca) in lineas(xticks, x0, x1) { raya((px(v), 0pt), (px(v), h), if marca { gruesa } else { fina }) }
      for (v, marca) in lineas(yticks, y0, y1) { raya((0pt, py(v)), (w, py(v)), if marca { gruesa } else { fina }) }
    }
    // Zonas sombreadas y recintos, por debajo de todo lo demás
    recortado({
      for e in op.elementos.filter(e => e.autoplot == "franja") {
        let (a, b) = if e.x == auto { (x0, x1) } else { e.x }
        let (c, f) = if e.y == auto { (y0, y1) } else { e.y }
        pon(px(a), py(f), rect(width: px(b) - px(a), height: py(c) - py(f), fill: e.color))
      }
      let relleno = if type(op.areas) == color { op.areas } else { _azul.transparentize(80%) }
      for t in d.areas {
        pon(0pt, 0pt, polygon(fill: relleno, ..range(0, t.len(), step: 2).map(i => (t.at(i) * w, (1 - t.at(i + 1)) * h))))
      }
    })
    // Ejes
    if op.ejes == "cruz" {
      raya((0pt, oy), (w, oy), 0.6pt)
      raya((ox, 0pt), (ox, h), 0.6pt)
      pon(w - 1pt, oy - 2.5pt, polygon(fill: black, (0pt, 0pt), (5pt, 2.5pt), (0pt, 5pt)))
      pon(ox - 2.5pt, -4pt, polygon(fill: black, (0pt, 5pt), (2.5pt, 0pt), (5pt, 5pt)))
    } else if fuera {
      if y0 < 0 and y1 > 0 { raya((0pt, py(0)), (w, py(0)), 0.5pt + luma(150)) }
      if x0 < 0 and x1 > 0 { raya((px(0), 0pt), (px(0), h), 0.5pt + luma(150)) }
      raya((0pt, h), (w, h), 0.6pt)
      raya((0pt, 0pt), (0pt, h), 0.6pt)
    } else if op.ejes != none { panic("autoplot: axes is \"cross\", \"outside\" or none") }
    if op.ejes != none and op.numeros == "debajo" { numeros-ejes }

    for (k, f) in d.funcs.enumerate() {
      let curva = estilo(k)
      // Asíntotas: rojas; con varias funciones, del color de la suya
      let a = _trazo(op.asintotas, (paint: if varias { curva.paint.lighten(25%) } else { _rojo }, thickness: 0.8pt, dash: "dashed"))
      let verticales = f.vertical.map(v => v.x.v)
      if f.period != none and verticales.len() > 0 {
        let t = f.period_v
        verticales = verticales.map(v => range(-4, 5).map(k => v + k * t)).flatten().dedup()
      }
      if op.asintotas != false {
        for v in verticales { if v >= x0 and v <= x1 { raya((px(v), 0pt), (px(v), h), a) } }
      }
      recortado({
        // Cada una solo en su lado (si es la misma por los dos, se dibuja entera)
        let corte = calc.clamp(0, x0 + 0.25 * (x1 - x0), x1 - 0.25 * (x1 - x0))
        let rectas = f.horizontal.map(r => (side: r.side, m: 0, n: r.y.v)) + f.oblique.map(r => (side: r.side, m: r.m.v, n: r.n.v))
        for r in rectas {
          if op.asintotas == false { break }
          let ambos = rectas.any(o => o.side != r.side and o.m == r.m and o.n == r.n)
          if ambos and r.side < 0 { continue }
          let (desde, hasta) = if ambos { (x0, x1) } else if r.side > 0 { (corte, x1) } else { (x0, corte) }
          raya((px(desde), py(r.m * desde + r.n)), (px(hasta), py(r.m * hasta + r.n)), a)
        }
        // La curva
        for t in f.curves {
          let p(i) = (t.at(i) * w, (1 - t.at(i + 1)) * h)
          pon(0pt, 0pt, curve(stroke: curva,
            curve.move(p(0)),
            ..range(2, t.len(), step: 6).map(i => curve.cubic(p(i), p(i + 2), p(i + 4)))))
        }
      })
    }

    // Rectas, segmentos y vectores añadidos
    let extremos(e) = {
      if e.autoplot == "vertical" { ((e.a.at(0), y0), (e.a.at(0), y1)) }
      else if e.autoplot == "horizontal" { ((x0, e.a.at(1)), (x1, e.a.at(1))) }
      else if e.autoplot == "recta" {
        let ((ax, ay), (bx, by)) = (e.a, e.b)
        if ax == bx { ((ax, y0), (ax, y1)) } else {
          let y(x) = ay + (by - ay) / (bx - ax) * (x - ax)
          ((x0, y(x0)), (x1, y(x1)))
        }
      } else { (e.a, e.b) }
    }
    let lineales = op.elementos.filter(e => e.autoplot in ("segmento", "recta", "vertical", "horizontal", "vector"))
    let trazo-de(e) = _trazo(e.trazo, (paint: black, thickness: 1pt, cap: "round",
      dash: if e.autoplot in ("vertical", "horizontal") { "dashed" } else { "solid" }))
    recortado({
      for e in lineales {
        let (a, b) = extremos(e).map(p => (px(p.at(0)), py(p.at(1))))
        let t = trazo-de(e)
        if e.autoplot != "vector" { raya(a, b, t); continue }
        let (dx, dy) = ((b.at(0) - a.at(0)) / 1pt, (b.at(1) - a.at(1)) / 1pt)
        let n = calc.sqrt(dx * dx + dy * dy)
        if n < 1e-6 { continue }
        let (ux, uy) = (dx / n, dy / n)
        let largo = 4 + 2.5 * t.thickness.pt()
        let base = (b.at(0) - ux * largo * 1pt, b.at(1) - uy * largo * 1pt)
        let lado = (-uy * largo * 0.45 * 1pt, ux * largo * 0.45 * 1pt)
        raya(a, base, t)
        pon(0pt, 0pt, polygon(fill: t.paint, b, (base.at(0) + lado.at(0), base.at(1) + lado.at(1)), (base.at(0) - lado.at(0), base.at(1) - lado.at(1))))
      }
    })

    // Puntos notables
    if op.marcas {
      for (k, f) in d.funcs.enumerate() {
        let color = estilo(k).paint
        for e in f.ends { disco(e.x.v, e.y.v, color, hueco: not e.closed) }
        for e in f.holes { disco(e.x.v, e.y.v, color, hueco: true) }
        for e in f.extrema { disco(e.x.v, e.y.v, if varias { color } else { _rojo }) }
        for e in f.inflections { disco(e.x.v, e.y.v, if varias { color } else { rgb("#2ca02c") }) }
      }
      // Cortes entre las gráficas
      for e in d.crosses { disco(e.x.v, e.y.v, black, r: 2.2pt) }
    }
    let puntos = op.elementos.filter(e => e.autoplot == "punto")
    for e in puntos { disco(e.x, e.y, e.color, r: e.tam, forma: e.forma) }
    if op.ejes != none and op.numeros == "encima" { numeros-ejes }
    else if op.numeros not in ("encima", "debajo") { panic("autoplot: numbers is \"above\" or \"below\"") }

    // Etiquetas: (x, y, texto, preferida arriba, posición fijada)
    let coords = if op.coordenadas == auto { op.rotulos and not varias } else { op.coordenadas }
    let cruces = if op.coordenadas == false or d.crosses.len() > 8 { () } else { d.crosses }
    let etiquetas = cruces.map(e => (e.x.v, e.y.v, _m(_punto(op.tx, e.x, e.y)), true, auto))
    if coords {
      for f in d.funcs {
        etiquetas += f.extrema.map(e => (e.x.v, e.y.v, _m(_punto(op.tx, e.x, e.y)), e.kind == 1, auto))
        etiquetas += f.inflections.filter(e => not d.crosses.any(c => c.x.s == e.x.s)).map(e => (e.x.v, e.y.v, _m(_punto(op.tx, e.x, e.y)), true, auto))
      }
    }
    etiquetas += puntos.filter(e => e.etiqueta != none).map(e => (e.x, e.y, e.etiqueta, true, e.posicion))
    for e in lineales.filter(e => e.etiqueta != none) {
      // En el extremo de un vector; en las rectas, hacia el final de lo que se ve
      let (a, b) = extremos(e)
      let t = if e.autoplot == "vector" { 1 } else if e.autoplot == "segmento" { 0.5 } else { 0.9 }
      let p = (a.at(0) + t * (b.at(0) - a.at(0)), a.at(1) + t * (b.at(1) - a.at(1)))
      if e.autoplot == "recta" {
        // El punto de la recta que aún se ve más a la derecha
        for k in range(19, -1, step: -1) {
          let q = (a.at(0) + k / 20 * (b.at(0) - a.at(0)), a.at(1) + k / 20 * (b.at(1) - a.at(1)))
          if q.at(1) > y0 and q.at(1) < y1 and q.at(0) < x0 + 0.95 * (x1 - x0) { p = q; break }
        }
      }
      etiquetas.push((p.at(0), p.at(1), e.etiqueta, true, e.posicion))
    }
    // Las de las asíntotas van las últimas: los puntos eligen sitio antes
    let en-asintotas = ()
    if op.rotular and op.asintotas != false {
      let puestos = ()
      for (k, f) in d.funcs.enumerate() {
        let color = _trazo(op.asintotas, (paint: if varias { estilo(k).paint.lighten(25%) } else { _rojo })).paint
        // Sobre la asíntota, hacia el extremo de lo que se ve
        let nueva(clave, x, y) = if clave not in puestos { ((clave, x, y, color),) } else { () }
        let lista = ()
        for v in f.vertical { lista += nueva(op.tx.va + ": " + _ecuacion("x", v.x), v.x.v, y0 + 0.85 * (y1 - y0)) }
        for r in f.horizontal { lista += nueva(op.tx.ha + ": " + _ecuacion("y", r.y), x0 + (if r.side < 0 { 0.12 } else { 0.88 }) * (x1 - x0), r.y.v) }
        for r in f.oblique {
          let pasos = range(18, 1, step: -1).map(i => i / 20)
          if r.side < 0 { pasos = pasos.map(t => 1 - t) }
          let t = pasos.find(t => { let y = r.m.v * (x0 + t * (x1 - x0)) + r.n.v; y > y0 + 0.08 * (y1 - y0) and y < y1 - 0.08 * (y1 - y0) })
          if t != none { let x = x0 + t * (x1 - x0); lista += nueva(op.tx.oa + ": " + _recta(r.m, r.n), x, r.m.v * x + r.n.v) }
        }
        for (clave, x, y, color) in lista {
          if clave in puestos { continue }
          puestos.push(clave)
          let (tipo, ecuacion) = (clave.slice(0, clave.position(": ")), clave.slice(clave.position(": ") + 2))
          en-asintotas.push((x, y, text(fill: color.darken(20%))[#tipo: #_m(ecuacion)], true, auto))
        }
      }
    }
    etiquetas += en-asintotas
    etiquetas = etiquetas.filter(e => visible(e.at(0), e.at(1)))
    if etiquetas.len() > 0 {
      // Lo que conviene no tapar: los puntos marcados y las curvas
      let marcados = d.crosses
      for f in d.funcs { marcados += f.extrema + f.inflections + f.ends + f.holes }
      let discos = marcados.map(e => (px(e.x.v), py(e.y.v))) + puntos.map(e => (px(e.x), py(e.y)))
      let trazo = ()
      for f in d.funcs {
        for t in f.curves {
          for i in range(0, t.len() - 2, step: 6) {
            for k in range(4) {
              let u = k / 4
              let b(j) = calc.pow(1 - u, 3) * t.at(i + j) + 3 * u * calc.pow(1 - u, 2) * t.at(i + j + 2) + 3 * u * u * (1 - u) * t.at(i + j + 4) + calc.pow(u, 3) * t.at(i + j + 6)
              trazo.push((b(0) * w, (1 - b(1)) * h))
            }
          }
        }
      }
      if op.rotular and op.asintotas != false {
        for f in d.funcs {
          for k in range(41) {
            let (x, t) = (x0 + k / 40 * (x1 - x0), y0 + k / 40 * (y1 - y0))
            trazo += f.vertical.map(v => (px(v.x.v), py(t)))
            trazo += f.horizontal.map(r => (px(x), py(r.y.v))) + f.oblique.map(r => (px(x), py(r.m.v * x + r.n.v)))
          }
        }
      }
      context {
        // Los números y los nombres de los ejes, medidos donde de verdad están escritos
        let numeros = ()
        if op.ejes != none {
          let mide(t) = measure(_fondo(t, op.fondo-numeros))
          let marcas-x = xticks.filter(((v, _)) => v >= x0 and v <= x1).map(((v, t)) => (v, _m(t)))
          let marcas-y = yticks.filter(((v, _)) => v >= y0 and v <= y1).map(((v, t)) => (v, _m(t)))
          if fuera {
            if x0 <= 0 and x1 >= 0 { marcas-x.push((0, $0$)) }
            if y0 <= 0 and y1 >= 0 { marcas-y.push((0, $0$)) }
          }
          for (v, t) in marcas-x {
            let m = mide(t)
            numeros.push((px(v) - m.width / 2, oy + 3pt, px(v) + m.width / 2, oy + 3pt + m.height))
          }
          for (v, t) in marcas-y {
            let m = mide(t)
            numeros.push((ox - 3pt - m.width, py(v) - m.height / 2, ox - 3pt, py(v) + m.height / 2))
          }
          let (nx, ny) = op.nombres
          let (mx, my) = (mide(nx), mide(ny))
          if fuera {
            numeros.push((w + 5pt, h - mx.height / 2, w + 5pt + mx.width, h + mx.height / 2))
            numeros.push((-my.width / 2, -5pt - my.height, my.width / 2, -5pt))
          } else {
            numeros.push((w + 6pt, oy - mx.height / 2, w + 6pt + mx.width, oy + mx.height / 2))
            numeros.push((ox + 5pt, -3pt - my.height / 2, ox + 5pt + my.width, -3pt + my.height / 2))
          }
        }
        let puestas = ()
        let guias = ()
        // Cuánto se pisan dos cajas (izquierda, arriba, derecha, abajo)
        let pisa(a, b) = a.at(0) < b.at(2) and b.at(0) < a.at(2) and a.at(1) < b.at(3) and b.at(1) < a.at(3)
        let dentro(c, p) = p.at(0) > c.at(0) and p.at(0) < c.at(2) and p.at(1) > c.at(1) and p.at(1) < c.at(3)
        let zonas = discos.map(p => (p.at(0) - 3pt, p.at(1) - 3pt, p.at(0) + 3pt, p.at(1) + 3pt))
        for (ex, ey, contenido, arriba, posicion) in etiquetas {
          let cuerpo = _fondo(contenido, op.fondo-etiquetas)
          let m = measure(cuerpo)
          let (cx, cy, an, al) = (px(ex), py(ey), m.width, m.height)
          // Un eje por encima de «x = −1» hace del menos un «÷»: las de las asíntotas lo evitan más
          let cruzar = if en-asintotas.any(a => a.at(2) == contenido) { 80 } else { 8 }
          let en(x, y) = (x, y, x + an, y + al)
          let sobre = cy - 5pt - al
          let bajo = cy + 5pt
          let (v1, v2) = if arriba { (sobre, bajo) } else { (bajo, sobre) }
          // Pegadas al punto, de la preferida a la menos
          let sitios = (
            en(cx - an / 2, v1),
            en(cx + 3pt, v1), en(cx - an - 3pt, v1),
            en(cx + 6pt, cy - al / 2), en(cx - an - 6pt, cy - al / 2),
            en(cx - an / 2, v2), en(cx + 3pt, v2), en(cx - an - 3pt, v2),
          )
          // Y cada vez más lejos, en doce direcciones: estas llevarán una línea hasta su punto
          for r in (16pt, 26pt, 38pt, 52pt) {
            for k in range(12) {
              let g = 30deg * k + 15deg
              let (c, s) = (calc.cos(g), calc.sin(g))
              sitios.push(en(cx + r * c - an * (1 - c) / 2, cy - r * s - al * (1 + s) / 2))
            }
          }
          // Del punto al borde más cercano de la caja
          let cerca(c) = (calc.max(c.at(0), calc.min(cx, c.at(2))), calc.max(c.at(1), calc.min(cy, c.at(3))))
          let lejos(c) = {
            let q = cerca(c)
            calc.sqrt(calc.pow((q.at(0) - cx) / 1pt, 2) + calc.pow((q.at(1) - cy) / 1pt, 2))
          }
          // Dónde llega la línea: al medio del lado que mira al punto; y ese lado, para marcarlo
          let ancla(c) = {
            let (mx, my) = ((c.at(0) + c.at(2)) / 2, (c.at(1) + c.at(3)) / 2)
            let hx = calc.max(c.at(0) - cx, cx - c.at(2))
            let hy = calc.max(c.at(1) - cy, cy - c.at(3))
            if hx >= hy {
              let x = if c.at(0) > cx { c.at(0) } else { c.at(2) }
              let l = (c.at(3) - c.at(1)) * 0.3
              let fuera = if x > cx { -0.2pt } else { 0.2pt }
              ((x + fuera, my), (x + fuera, my - l), (x + fuera, my + l))
            } else {
              let y = if c.at(1) > cy { c.at(1) } else { c.at(3) }
              let l = calc.min((c.at(2) - c.at(0)) * 0.3, 7pt)
              let fuera = if y > cy { -0.2pt } else { 0.2pt }
              ((mx, y + fuera), (mx - l, y + fuera), (mx + l, y + fuera))
            }
          }
          let muestras(c) = {
            let q = ancla(c).first()
            range(1, 8).map(i => (cx + (q.at(0) - cx) * (i / 8), cy + (q.at(1) - cy) * (i / 8)))
          }
          let coste(k, c) = {
            let d = lejos(c)
            let total = k * 0.05 + d * 0.6
            // Prohibido: otra etiqueta, un punto o un número de un eje, y salirse
            total += puestas.filter(o => pisa(c, o)).len() * 1000
            total += zonas.filter(o => pisa(c, o)).len() * 800
            total += numeros.filter(o => pisa(c, o)).len() * 600
            if c.at(0) < 0pt or c.at(2) > w or c.at(1) < -8pt or c.at(3) > h + 10pt { total += 700 }
            total += guias.filter(p => dentro(c, p)).len() * 100
            // Que no parezca de otro punto: si lo parece, mejor alejarla y unirla con una línea
            if d <= 9 {
              let (mx, my) = ((c.at(0) + c.at(2)) / 2, (c.at(1) + c.at(3)) / 2)
              let dist(p) = calc.sqrt(calc.pow((p.at(0) - mx) / 1pt, 2) + calc.pow((p.at(1) - my) / 1pt, 2))
              let propia = dist((cx, cy))
              if discos.any(p => (calc.abs((p.at(0) - cx) / 1pt) > 1 or calc.abs((p.at(1) - cy) / 1pt) > 1) and dist(p) < propia * 0.9) { total += 40 }
            }
            total += trazo.filter(p => dentro(c, p)).len() * 4
            if c.at(0) < ox and ox < c.at(2) { total += cruzar }
            if c.at(1) < oy and oy < c.at(3) { total += cruzar }
            // Una línea de unión que no atraviese nada
            if d > 9 {
              total += 15
              let linea = muestras(c)
              total += puestas.filter(o => linea.any(p => dentro(o, p))).len() * 200
              total += zonas.filter(o => linea.slice(1).any(p => dentro(o, p))).len() * 100
            }
            total
          }
          let mejor = if posicion == auto {
            // El coste nunca baja de la distancia, así que se para en cuanto ninguna lejana puede ganar
            let elegido = none
            for (k, c) in sitios.enumerate() {
              if elegido != none and k >= 8 and lejos(c) * 0.6 + 15 >= elegido.at(0) { continue }
              let v = coste(k, c)
              if elegido == none or v < elegido.at(0) { elegido = (v, c) }
            }
            elegido.at(1)
          } else {
            let ax = if posicion.x == left { cx - an - 4pt } else if posicion.x == right { cx + 4pt } else { cx - an / 2 }
            let ay = if posicion.y == top { sobre } else if posicion.y == bottom { bajo } else { cy - al / 2 }
            en(ax, ay)
          }
          puestas.push(mejor)
          let d = lejos(mejor)
          pon(mejor.at(0), mejor.at(1), cuerpo)
          if d > 9 {
            let (q, a, b) = ancla(mejor)
            let largo = calc.sqrt(calc.pow((q.at(0) - cx) / 1pt, 2) + calc.pow((q.at(1) - cy) / 1pt, 2))
            let t = 3 / largo
            raya((cx + (q.at(0) - cx) * t, cy + (q.at(1) - cy) * t), q, (paint: luma(90), thickness: 0.6pt, cap: "round"))
            raya(a, b, (paint: luma(90), thickness: 0.6pt, cap: "round"))
            guias += muestras(mejor)
          }
        }
      }
    }
  for e in op.elementos.filter(e => e.autoplot == "texto" and visible(e.x, e.y)) {
      let c = _fondo(e.cuerpo, if e.fondo == auto { op.fondo-etiquetas } else { e.fondo })
      context {
        let m = measure(c)
        let fx = if e.posicion.x == left { 1 } else if e.posicion.x == right { 0 } else { 0.5 }
        let fy = if e.posicion.y == top { 1 } else if e.posicion.y == bottom { 0 } else { 0.5 }
        pon(px(e.x) - m.width * fx, py(e.y) - m.height * fy, c)
      }
    }
  })
}

#let _leyenda(d, op) = {
  let base(k) = {
    let dado = d.estilos.at(k).trazo
    if dado == auto and op.trazo != auto { dado = if type(op.trazo) == array { op.trazo.at(k, default: auto) } else { op.trazo } }
    _trazo(dado, (paint: op.colores.at(calc.rem(k, op.colores.len())), thickness: 1.5pt))
  }
  let muestra(s, c) = box({
    box(width: 14pt, height: 0.7em, align(center + horizon, s))
    h(4pt)
    c
  })
  let out = ()
  let nombradas = d.estilos.any(e => e.nombre != auto)
  if d.funcs.len() > 1 or nombradas or op.leyenda != auto {
    for (k, f) in d.funcs.enumerate() {
      let nombre = d.estilos.at(k).nombre
      out.push(muestra(line(length: 14pt, stroke: base(k)), if nombre == auto { _m(_nombres.at(k) + "(x) = " + f.short) } else { nombre }))
    }
  }
  for e in op.elementos.filter(e => e.leyenda != none) {
    let s = if e.autoplot == "punto" { _marca(e.forma, e.color, e.tam) }
      else if e.autoplot == "franja" { rect(width: 14pt, height: 7pt, fill: e.color) }
      else { line(length: 14pt, stroke: _trazo(e.trazo, (paint: black, thickness: 1pt, dash: if e.autoplot in ("vertical", "horizontal") { "dashed" } else { "solid" }))) }
    out.push(muestra(s, e.leyenda))
  }
  out
}

#let _grafica(d, ancho, alto, op) = align(center, layout(area => {
  let w = if type(ancho) == ratio { area.width * ancho } else { ancho }
  let fuera = op.ejes == "fuera"
  let entradas = if op.leyenda == none { () } else { _leyenda(d, op) }
  let dentro = type(op.leyenda) == alignment
  // Los márgenes crecen con la letra
  let em = 1em.to-absolute()
  let izquierda = if fuera { 2.2 * em } else { 0pt }
  let interior = w - izquierda - if fuera { 14pt } else { 16pt }
  // Con todo el ancho: si no, detrás del estudio la gráfica se queda a la izquierda
  block(width: 100%, breakable: false, {
    set align(center)
    pad(top: if fuera { 1.5 * em } else { 8pt }, bottom: calc.max(14pt, 1.6 * em), left: izquierda, {
      box(width: interior, height: alto, {
        _dibujo(d, interior, alto, op)
        if op.borde != false {
          place(top + left, rect(width: 100%, height: 100%, stroke: _trazo(op.borde, (paint: luma(90), thickness: 0.6pt))))
        }
        if dentro and entradas.len() > 0 {
          place(op.leyenda, box(inset: 4pt, box(fill: white.transparentize(10%), stroke: 0.5pt + luma(180), inset: 5pt, radius: 2pt,
            align(left, text(size: 0.8em, stack(spacing: 5pt, ..entradas))))))
        }
      })
    })
    if not dentro and entradas.len() > 0 { entradas.join(h(1.5em)) }
  })
}))

// ───────────── Tablas de monotonía y curvatura ─────────────

// Columnas: cada intervalo y cada punto crítico que lo limita
#let _columnas(tramos) = {
  let out = ()
  for (i, t) in tramos.enumerate() {
    let antes = if i > 0 { tramos.at(i - 1) }
    if t.a.v != none and (antes == none or antes.b.s != t.a.s) { out.push((punto: t.a)) }
    out.push((tramo: t))
    if t.b.v != none { out.push((punto: t.b)) }
  }
  out
}

#let _tabla(tx, d, nombre, tramos, derivada, simbolos, especiales) = {
  let en-dominio(x) = d.domain.any(p => (p.a.v == none or x.v > p.a.v) and (p.b.v == none or x.v < p.b.v)
    or (p.ina and p.a.s == x.s) or (p.inb and p.b.s == x.s))
  let cols = _columnas(tramos).map(c => {
    if "tramo" in c {
      let t = c.tramo
      (_m(_intervalo(tx, t.a, t.b)),
        _m(if t.sign > 0 { "+" } else if t.sign < 0 { "-" } else { "0" }),
        if t.sign > 0 { simbolos.at(0) } else if t.sign < 0 { simbolos.at(1) } else { [—] })
    } else {
      let x = c.punto
      let cabeza = _m("{" + x.s + "}")
      if not en-dominio(x) { return (cabeza, $exists.not$, $exists.not$) }
      let e = especiales.find(e => e.x.s == x.s)
      let izq = tramos.find(t => t.b.s == x.s)
      let der = tramos.find(t => t.a.s == x.s)
      let v = if izq != none { izq.at_b } else { der.at_a }
      // En el borde del dominio no hay derivada que estudiar (salvo donde empieza un periodo)
      if (izq == none or der == none) and not (d.period != none and (x.s == "0" or x.s == d.period) and v != "no") { return (cabeza, [—], [—]) }
      (cabeza, if v == "no" { $exists.not$ } else { _m(v) }, if e != none { e.nombre } else { [—] })
    }
  })
  let n = cols.len() + 1
  let tabla = table(
    columns: n, align: center + horizon, inset: 5pt, stroke: 0.5pt + luma(150),
    fill: (x, y) => if x == 0 or y == 0 { luma(235) },
    $x$, ..cols.map(c => c.at(0)),
    derivada, ..cols.map(c => c.at(1)),
    _m(nombre + "(x)"), ..cols.map(c => c.at(2)),
  )
  align(center, layout(area => {
    let m = measure(tabla)
    if m.width <= area.width { tabla } else { scale(area.width / m.width * 100%, reflow: true, box(width: m.width, tabla)) }
  }))
}

// Los tramos de cada signo, escritos como intervalos. Dos seguidos se unen si la derivada vale 0 entre ambos
#let _resumen(tx, tramos, verbos) = {
  let out = ()
  for (signo, verbo) in ((1, verbos.at(0)), (-1, verbos.at(1))) {
    let juntos = ()
    for t in tramos.filter(t => t.sign == signo) {
      let u = if juntos.len() > 0 { juntos.last() }
      if u != none and u.b.s == t.a.s and u.at_b == "0" and t.at_a == "0" { juntos.last() = (..u, b: t.b, at_b: t.at_b) }
      else { juntos.push(t) }
    }
    if juntos.len() > 0 {
      out.push([#verbo #_m(juntos.map(t => _intervalo(tx, t.a, t.b)).join(" union "))])
    }
  }
  out
}

// ───────────── Estudio ─────────────

#let _seccion(t) = block(above: 1.1em, below: 0.6em, strong(t))

#let _estudio(tx, d, nombre) = {
  let periodo = if d.period != none [ (#tx.one-period, $T = #_m(d.period)$)]
  math.equation(block: true, _m(nombre + "(x) = " + d.formula).body)
  let dn = _m(nombre)

  _seccion(tx.domain)
  let dominio = {
    let dom = d.domain.map(p => _intervalo(tx, p.a, p.b, ia: p.ina, ib: p.inb)).join(" union ")
    if d.period != none {
      // Lo que falta de [0, T) en cada periodo
      let t = d.domain
      let entero = t.len() == 1 and t.first().ina and t.first().inb
      let sueltos = t.windows(2).all(w => w.at(0).b.s == w.at(1).a.s) and t.first().a.s == "0" and t.last().b.s == d.period
      if entero { $"Dom" #dn = RR$ }
      else if sueltos {
        let fuera = t.slice(1).map(p => p.a.s)
        if not t.first().ina { fuera.insert(0, "0") }
        $"Dom" #dn = RR - {#_m(fuera.map(x => if x == "0" { "k dot " + d.period } else { x + " + k dot " + d.period }).join(", ")) : k in ZZ}$
      } else [#tx.per-period $#_m(dom)$]
    }
    else if d.domain.len() == 1 and d.domain.first().a.v == none and d.domain.first().b.v == none { $"Dom" #dn = RR$ }
    // Toda la recta menos puntos sueltos: ℝ − {…}
    else if d.domain.len() > 1 and d.domain.first().a.v == none and d.domain.last().b.v == none and d.domain.windows(2).all(w => w.at(0).b.s == w.at(1).a.s and not w.at(0).inb and not w.at(1).ina) {
      $"Dom" #dn = RR - {#_m(d.domain.slice(1).map(p => p.a.s).join(if tx.decimal == "," and d.domain.any(p => p.a.v != none and p.a.s.contains("\"")) { "\";\" " } else { ", " }))}$
    } else { $"Dom" #dn = #_m(dom)$ }
  }
  list([#dominio#periodo])

  _seccion(tx.symmetry)
  let simetria = (if d.symmetry == 1 [#tx.even, $#dn (-x) = #dn (x)$: #tx.even-about.]
    else if d.symmetry == -1 [#tx.odd, $#dn (-x) = -#dn (x)$: #tx.odd-about.]
    else [#tx.neither],)
  if d.period != none { simetria.push([#tx.periodic $#_m(d.period)$.]) }
  list(..simetria)

  _seccion(tx.intercepts)
  let cortes = d.zeros.map(x => _m(_punto(tx, x, (s: "0"))))
  list([#tx.x-axis: #if d.zero_pieces.len() > 0 [#tx.all-zero #d.zero_pieces.map(p => _m(_intervalo(tx, p.a, p.b))).join([, ]).] else if cortes.len() > 0 [#cortes.join([, ]).] else [#tx.no-cut]], [#tx.y-axis: #if d.ycut != none [#_m(_punto(tx, (s: "0"), d.ycut)).] else [#tx.no-cut]])

  _seccion(tx.asymptotes)
  let lineas = ()
  for v in d.vertical {
    let lados = ()
    if v.left != none and v.left.ends-with("oo") { lados.push($lim_(x -> #_m(v.x.s)^-) #dn (x) = #_m(v.left)$) }
    if v.right != none and v.right.ends-with("oo") { lados.push($lim_(x -> #_m(v.x.s)^+) #dn (x) = #_m(v.right)$) }
    lineas.push([#tx.vertical #_m(_ecuacion("x", v.x)): #lados.join([, ])])
  }
  for (lista, clase, recta) in ((d.horizontal, tx.horizontal, r => _ecuacion("y", r.y)), (d.oblique, tx.oblique, r => _recta(r.m, r.n))) {
    if lista.len() == 2 and recta(lista.at(0)) == recta(lista.at(1)) {
      lineas.push([#clase #_m(recta(lista.at(0))) #tx.as-x $x -> plus.minus oo$])
    } else {
      for r in lista { lineas.push([#clase #_m(recta(r)) #tx.as-x $x -> #_m(if r.side > 0 { "+oo" } else { "-oo" })$]) }
    }
  }
  list(..if lineas.len() == 0 { ([#tx.none-found],) } else { lineas })

  _seccion(tx.monotony)
  $ #dn '(x) = #_m(d.d1) $
  let extremos = d.extrema.map(e => (x: e.x, nombre: [#if e.kind == 1 { tx.max } else { tx.min }]))
  _tabla(tx, d, nombre, d.mono, $#dn '(x)$, ($arrow.tr$, $arrow.br$), extremos)
  list(.._resumen(tx, d.mono, ([#tx.increasing], [#tx.decreasing])),
    ..if d.extrema.len() == 0 { ([#tx.no-extrema],) }
    else { d.extrema.map(e => [#if e.kind == 1 { tx.rel-max } else { tx.rel-min } #_m(_punto(tx, e.x, e.y))]) })

  _seccion(tx.curvature)
  $ #dn ''(x) = #_m(d.d2) $
  _tabla(tx, d, nombre, d.curv, $#dn ''(x)$, ($union$, $inter$), d.inflections.map(e => (x: e.x, nombre: [#tx.inflection])))
  list(.._resumen(tx, d.curv, ([#tx.convex ($union$):], [#tx.concave ($inter$):])),
    if d.inflections.len() == 0 [#tx.no-inflections]
    else [#tx.inflections #d.inflections.map(e => _m(_punto(tx, e.x, e.y))).join([, ]).])
}

// Nombres en español de los parámetros
#let _alias = (estudio: "study", ancho: "width", alto: "height", rejilla: "grid", paso-x: "x-step", paso-y: "y-step",
  ejes: "axes", borde: "frame", nombres: "axis-labels", numeros: "numbers", fondo-numeros: "number-fill",
  fondo-etiquetas: "label-fill", coordenadas: "coordinates", marcas: "marks", asintotas: "asymptotes", trazo: "stroke",
  etiquetas-asintotas: "asymptote-labels", colores: "colors", leyenda: "legend", letra: "text-size", idioma: "lang", terminos: "terms")

/// The graph of one or several functions of x, with ranges chosen automatically; with `study: true`, its results first.
/// Everything else is optional. Spanish parameter names (`estudio`, `ancho`, `rejilla`…) are accepted too.
///
/// - items (content, str, dictionary): One to four formulas (`$x^2 - 1$`, `"x^2 - 1"` or `graph(…)`) and, mixed with them, the elements to add: `point`, `segment`, `line-through`, `vline`, `hline`, `arrow-to`, `note`, `shade`.
/// - study (bool): Domain, symmetry, intercepts, asymptotes, monotonicity, concavity and graph.
/// - width (relative): Width of the graph.
/// - height (length): Height of the graph.
/// - grid (bool, stroke): Grid behind the graph.
/// - areas (bool, color): Fill the regions enclosed by the graphs.
/// - x (auto, array): Horizontal window `(from, to)`.
/// - y (auto, array): Vertical window `(from, to)`.
/// - x-step (auto, float): Distance between ticks on the x axis (`calc.pi / 2`, `0.5`…).
/// - y-step (auto, float): The same on the y axis.
/// - axes (str, none): `"cross"` (through the origin), `"outside"` (bottom and left) or `none`.
/// - frame (bool, stroke): Frame around the drawing.
/// - axis-labels (array): The names of the axes.
/// - numbers (str): Axis numbers `"below"` or `"above"` the curves.
/// - number-fill (str, none): `"halo"` (white outline), `"box"` (translucent) or `none`.
/// - label-fill (str, none): The same for the labels of the points.
/// - coordinates (auto, bool): Write the coordinates of the notable points; `auto`, only in the study.
/// - marks (bool): Draw the notable points.
/// - asymptotes (bool, stroke): Draw the asymptotes, and with which stroke.
/// - asymptote-labels (bool): Write next to each asymptote its kind (VA, HA, OA) and equation.
/// - stroke (auto, stroke, array): Stroke of the curves; with a list, one for each.
/// - colors (array): Colours of the curves.
/// - text-size (auto, length): Size of all the text (`14pt`, `1.3em`).
/// - legend (auto, none, alignment): `auto`, below when there are several; a corner (`top + left`) puts it inside.
/// - lang (auto, str): Language of the texts; `auto` follows `text.lang`. en, es, ca, fr, pt, de, it, gl, eu.
/// - terms (dictionary): Replaces any of those texts, e.g. `(convex: "Convex", concave: "Concave")`.
/// ```typst
/// #autoplot($x^3 / (x^2 - 1)$, study: true)
/// #autoplot($x^2$, $x + 2$, areas: true)
/// #autoplot($x^2$, point(1, 1, label: $P$), line-through((1, 1), (2, 3)), axes: "outside", frame: true)
/// ```
#let autoplot(
  ..items,
  study: false,
  width: 85%,
  height: 7cm,
  grid: false,
  areas: false,
  x: auto,
  y: auto,
  x-step: auto,
  y-step: auto,
  axes: "cross",
  frame: false,
  axis-labels: ($x$, $y$),
  numbers: "below",
  number-fill: none,
  label-fill: "box",
  coordinates: auto,
  marks: true,
  asymptotes: true,
  asymptote-labels: false,
  stroke: auto,
  colors: _colores,
  legend: auto,
  text-size: auto,
  lang: auto,
  terms: (:),
) = {
  // Every parameter is in the signature, so that editors can offer it; the Spanish names arrive in `items`
  let o = (
    study: study,
    width: width,
    height: height,
    grid: grid,
    areas: areas,
    x: x,
    y: y,
    x-step: x-step,
    y-step: y-step,
    axes: axes,
    frame: frame,
    axis-labels: axis-labels,
    numbers: numbers,
    number-fill: number-fill,
    label-fill: label-fill,
    coordinates: coordinates,
    marks: marks,
    asymptotes: asymptotes,
    asymptote-labels: asymptote-labels,
    stroke: stroke,
    colors: colors,
    legend: legend,
    text-size: text-size,
    lang: lang,
    terms: terms,
  )
  for (k, v) in items.named() {
    if k not in _alias { panic("autoplot: unknown argument: " + k) }
    o.insert(_alias.at(k), v)
  }
  let (x, y) = (o.x, o.y)
  let funciones = items
  let es-elemento(a) = type(a) == dictionary and "autoplot" in a
  let formulas = funciones.pos().filter(a => not es-elemento(a) or a.autoplot == "funcion")
  let elementos = funciones.pos().filter(a => es-elemento(a) and a.autoplot != "funcion")
  if formulas.len() == 0 { panic("autoplot: at least one function is needed") }
  let estilos = formulas.map(f => if es-elemento(f) { (trazo: f.trazo, nombre: f.nombre) } else { (trazo: auto, nombre: auto) })

  // Lo que la ventana tiene que abarcar
  let ordenes = ()
  let num(v) = str(float(v)).replace("−", "-")
  for e in elementos {
    let ps = if e.autoplot in ("punto", "texto") { ((e.x, e.y),) }
      else if e.autoplot in ("segmento", "vector", "recta") { (e.a, e.b) }
      else if e.autoplot in ("vertical", "horizontal") { (e.a,) }
      else { () }
    ordenes += ps.map(p => "p:" + num(p.at(0)) + ":" + num(p.at(1)))
  }
  // Si se van a escribir coordenadas, en su forma exacta
  if o.coordinates == true { ordenes.push("exacto") }
  if x != auto { ordenes.push("x:" + num(x.at(0)) + ":" + num(x.at(1))) }
  if y != auto { ordenes.push("y:" + num(y.at(0)) + ":" + num(y.at(1))) }
  let formulas = formulas.map(f => if es-elemento(f) { f.formula } else { f })

  let salida = context {
    let idioma = if o.lang == auto { text.lang } else { o.lang }
    let tx = languages.at(idioma, default: languages.en) + o.terms
    let extra = (if tx.decimal == "." { ("point",) } else { () }) + (if tx.sine == "sin" { ("sin",) } else { () })
    let d = data(..formulas, study: o.study, areas: o.areas != false, commands: ordenes + extra)
    d.insert("estilos", estilos)
    let op = (
      elementos: elementos, rejilla: o.grid, areas: o.areas, paso-x: o.x-step, paso-y: o.y-step, ejes: _valor(o.axes), borde: o.frame,
      nombres: o.axis-labels, numeros: _valor(o.numbers), fondo-numeros: _valor(o.number-fill), fondo-etiquetas: _valor(o.label-fill),
      coordenadas: o.coordinates, marcas: o.marks, asintotas: o.asymptotes, rotular: o.asymptote-labels, trazo: o.stroke, colores: o.colors, leyenda: o.legend,
      rotulos: o.study, tx: tx,
    )
    let ventana = d.funcs.find(f => f.window_only != none)
    if not d.complete or ventana != none {
      block(width: 100%, inset: 6pt, stroke: _rojo, radius: 3pt, text(fill: _rojo, size: 0.85em)[
        #if ventana != none [#tx.oscillating $#_m(ventana.window_only.at(0))$ #tx.and-word $#_m(ventana.window_only.at(1))$.]
        #if not d.complete [*#tx.incomplete*]
      ])
    }
    if o.study {
      for (k, f) in d.funcs.enumerate() { _estudio(tx, f, _nombres.at(k)) }
      if d.funcs.len() > 1 {
        _seccion(tx.crossings)
        list(if d.crosses.len() == 0 [#tx.no-crossings]
          else [#d.crosses.map(e => _m(_punto(tx, e.x, e.y))).join([, ]).])
      }
      block(breakable: false, {
        _seccion(tx.graph)
        _grafica(d, o.width, o.height, op)
      })
    } else {
      _grafica(d, o.width, o.height, op)
    }
  }
  if o.text-size == auto { salida } else { text(size: o.text-size, salida) }
}

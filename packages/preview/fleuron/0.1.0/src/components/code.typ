// Code and documentation figures: file trees, diffs, API routes, KPI rows.
#import "../theme.typ": theme-state, tint, without-raw-style
#import "../look.typ": *

#let source-text(body) = if type(body) == str { body } else if body.has("text") { body.text } else {
  panic("expected a string or a raw block")
}

/// A file tree from indented text (2 spaces per level). Names ending in `/`
/// are folders; `# text` after a name becomes a note; a trailing ` *`
/// highlights the line.
///
/// ```typ
/// #tree(```
/// src/
///   theme.typ   # tokens
///   lib.typ *
/// ```)
/// ```
#let tree(body, title: none, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let lines = source-text(body).trim("\n").split("\n").filter(l => l.trim() != "")
  let items = lines.map(l => {
    let depth = int((l.len() - l.trim(at: start).len()) / 2)
    let rest = l.trim()
    let note = none
    if rest.contains("#") {
      let k = rest.position("#")
      note = rest.slice(k + 1).trim()
      rest = rest.slice(0, k).trim()
    }
    let hl = rest.ends-with(" *") or rest.ends-with("*")
    if hl { rest = rest.trim("*", at: end).trim() }
    (depth: depth, name: rest, note: note, hl: hl)
  })
  // For each item, is it the last among its siblings? And for each ancestor
  // level, does that ancestor have later siblings (draw a │)?
  let is-last(i) = {
    let d = items.at(i).depth
    for j in range(i + 1, items.len()) {
      let dj = items.at(j).depth
      if dj < d { return true }
      if dj == d { return false }
    }
    true
  }
  let lasts = range(items.len()).map(is-last)
  let guide = text.with(fill: tint(t, t.foreground, amount: 35%))
  panel(t, title: title, frame: frame, inset: (12pt), {
    // Each row is exactly ascender-to-descender tall with no gutter, so the
    // box-drawing guides join into continuous lines.
    set text(font: t.mono, size: 0.84em, top-edge: "ascender", bottom-edge: "descender")
    grid(columns: (auto, 1fr), column-gutter: 16pt, row-gutter: 0pt,
      ..items.enumerate().map(((i, it)) => {
        let prefix = ""
        for d in range(1, it.depth + 1) {
          // Find the ancestor at depth d-1 ... we need whether the ancestor at depth `d` (the
          // one on this path) is last; walk back to it.
          let anc = i
          while items.at(anc).depth > d { anc -= 1 }
          if d < it.depth { prefix += if lasts.at(anc) { "    " } else { "│   " } }
        }
        if it.depth > 0 { prefix += if lasts.at(i) { "└── " } else { "├── " } }
        let folder = it.name.ends-with("/")
        let name = if it.hl {
          box(fill: tint(t, ink(t), amount: 16%), outset: (x: 2pt, y: 0pt), radius: if ed { 0pt } else { 2pt },
            text(weight: 700, fill: if ed { ink(t) } else { t.foreground }, it.name))
        } else if folder { text(weight: 650, it.name) } else { it.name }
        (guide(prefix) + name, if it.note != none { text(fill: t.muted-foreground, if ed { "# " + it.note } else { it.note }) })
      }).flatten())
  })
}

/// A unified diff. Lines starting with `+` / `-` are added / removed;
/// `@@` lines are hunk headers. Shows old and new line numbers.
#let diff(body, file: none, frame: true) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let lines = source-text(body).trim("\n").split("\n")
  // File headers (`diff`, `---`, `+++`) aren't edits: drop them before counting.
  let lines = lines.filter(l => not (l.starts-with("+++") or l.starts-with("---") or l.starts-with("diff ") or l.starts-with("index ")))
  let added = lines.filter(l => l.starts-with("+")).len()
  let removed = lines.filter(l => l.starts-with("-")).len()
  let (o, n) = (1, 1)
  let rows = ()
  for l in lines {
    if l.starts-with("@@") {
      let m = l.match(regex("-(\d+)(?:,\d+)? \+(\d+)"))
      if m != none { o = int(m.captures.at(0)); n = int(m.captures.at(1)) }
      rows.push(("hunk", none, none, l))
    } else if l.starts-with("+") { rows.push(("add", none, n, l.slice(1))); n += 1 }
    else if l.starts-with("-") { rows.push(("del", o, none, l.slice(1))); o += 1 }
    else { rows.push(("ctx", o, n, if l.starts-with(" ") { l.slice(1) } else { l })); o += 1; n += 1 }
  }
  let bg(k) = if k == "add" { tint(t, t.success, amount: 11%) } else if k == "del" { tint(t, t.danger, amount: 11%) } else if k == "hunk" { t.muted } else { none }
  let mark(k) = if k == "add" { text(fill: t.success, "+") } else if k == "del" { text(fill: t.danger, "−") } else { " " }
  without-raw-style(block(width: 100%, breakable: false, clip: true, radius: t.radius, stroke: (paint: t.border, thickness: 0.6pt, dash: if ed { (3pt, 2pt) } else { none }), fill: t.card, {
    set block(above: 0pt, below: 0pt)
    if file != none {
      block(width: 100%, inset: (x: 10pt, y: 7pt), stroke: (bottom: 0.6pt + t.border), fill: t.muted, grid(columns: (1fr, auto),
        text(font: t.mono, size: 0.78em, weight: 600, file),
        text(font: t.mono, size: 0.74em)[#text(fill: t.success)[+#added] #h(2pt) #text(fill: t.danger)[−#removed]]))
    }
    set text(font: t.mono, size: 0.78em)
    grid(columns: (auto, auto, auto, 1fr), inset: (x: 5pt, y: 2.6pt), fill: (x, y) => bg(rows.at(y).at(0)),
      ..rows.map(((k, a, b, s)) => if k == "hunk" {
        (grid.cell(colspan: 4, inset: (x: 10pt, y: 3pt), text(fill: t.muted-foreground, s)),)
      } else {
        (
          text(fill: t.muted-foreground, if a != none { str(a) }),
          text(fill: t.muted-foreground, if b != none { str(b) }),
          mark(k),
          raw(s),
        )
      }).flatten())
  }))
}

#let method-color(t, m) = (GET: t.info, POST: t.success, PUT: t.warning, PATCH: t.warning, DELETE: t.danger).at(m, default: t.muted-foreground)

/// An HTTP route: method badge, path with `{params}` highlighted, a
/// description, a parameter list and an optional example response.
#let endpoint(method, path, body, params: (), response: none) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let mc = method-color(t, method)
  let parts = path.split(regex("(\{[^}]+\})"))
  let ps = path.matches(regex("\{[^}]+\}")).map(m => m.text)
  let p = ()
  for (i, s) in parts.enumerate() {
    p.push(text(s))
    if i < ps.len() { p.push(text(fill: ink(t), weight: 700, ps.at(i))) }
  }
  panel(t, frame: true, inset: 0pt, {
    set block(above: 0pt, below: 0pt)
    block(width: 100%, inset: (x: 12pt, y: 9pt), stroke: (bottom: (paint: t.border, thickness: 0.6pt, dash: if ed { (3pt, 2pt) } else { none })), {
      if ed { text(font: t.mono, size: 0.82em, weight: 700, fill: mc, method) } else {
        box(fill: tint(t, mc, amount: 13%), stroke: 0.5pt + tint(t, mc, amount: 40%), radius: 3pt, inset: (x: 5pt), outset: (y: 2.5pt),
          text(font: t.mono, size: 0.74em, weight: 700, fill: mc, method))
      }
      h(8pt)
      text(font: t.mono, size: 0.86em, p.join())
    })
    block(width: 100%, inset: (x: 12pt, top: 9pt, bottom: 11pt), {
      text(size: 0.9em, body)
      if params.len() > 0 {
        v(9pt, weak: true)
        label(t, "Parameters", size: 0.74em)
        v(5pt, weak: true)
        grid(columns: (auto, auto, 1fr), column-gutter: 10pt, row-gutter: 6pt, align: (left + top, left + top, left + top),
          ..params.map(((n, ty, d)) => (text(font: t.mono, size: 0.78em, weight: 600, n), text(font: t.mono, size: 0.74em, fill: t.muted-foreground, ty), text(size: 0.84em, d))).flatten())
      }
      if response != none {
        v(10pt, weak: true)
        label(t, "Response", size: 0.74em)
        v(5pt, weak: true)
        block(width: 100%, fill: t.muted, radius: if ed { 0pt } else { 3pt }, inset: (x: 9pt, y: 7pt),
          text(font: t.mono, size: 0.76em, raw(source-text(response), lang: if type(response) != str and response.has("lang") { response.lang } else { none })))
      }
    })
  })
}

/// A KPI row: several big numbers with a sparkline each, on one hairline.
/// Items: (label, value, trend) arrays, with an optional fourth `delta` string.
#let kpi(..items) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let items = items.pos()
  let spark(vals) = layout(size => {
    need(vals, "kpi trend")
    let vals = two-plus(vals)
    let w = size.width
    let h = 18pt
    let lo = calc.min(..vals)
    let hi = calc.max(..vals)
    let pts = vals.enumerate().map(((i, v)) => (w * i / (vals.len() - 1), h - h * (v - lo) / calc.max(hi - lo, 0.0001)))
    box(width: w, height: h, {
      place(polygon(fill: tint(t, ink(t), amount: 12%), stroke: none, (0pt, h), ..pts, (w, h)))
      place(curve(stroke: (paint: ink(t), thickness: 1.1pt, join: "round"), curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))
    })
  })
  block(width: 100%, above: 1.2em, below: 1.2em, stroke: (y: (paint: t.border, thickness: 0.6pt, dash: if ed { (3pt, 2pt) } else { none })), inset: (y: 12pt),
    grid(columns: (1fr,) * items.len(), column-gutter: 16pt,
      ..items.enumerate().map(((i, (l, val, tr, ..rest))) => {
        let d = rest.at(0, default: none)
        block(inset: (left: if i > 0 { 0pt } else { 0pt }), {
          label(t, l, size: 0.76em)
          v(4pt, weak: true)
          text(size: 1.5em, weight: 700, tracking: -0.02em, font: if ed { t.mono } else { t.font }, val)
          if d != none { h(5pt); text(size: 0.74em, weight: 600, font: t.mono, fill: if d.starts-with("-") or d.starts-with("−") { t.danger } else { t.success }, d) }
          v(6pt, weak: true)
          spark(tr)
        })
      })))
}

#import "@preview/great-theorems:0.1.2": *
#import "@preview/rich-counters:0.2.2": *
#import "@preview/cetz:0.5.3"
#import "@preview/tablem:0.3.0": tablem

#let _treemap(is-root: false, max-columns: 3, is-child-of-root: false, tree) = {
  if is-root {
    table(
      inset: (x: 0.2em, y: 0.6em),
      columns: calc.min(tree.children.len(), max-columns),
      ..tree.children.map(_treemap.with(is-child-of-root: true)),
    )
  } else {
    if tree.children == () {
      box(inset: (x: 0.2em, y: 0em), rect(tree.title))
    } else {
      let res = stack(
        {
          set align(center)
          set text(size: 1.25em, weight: "bold")
          tree.title
        },
        v(0.8em),
        {
          tree.children.map(_treemap).sum()
        },
      )
      if is-child-of-root {
        res
      } else {
        box(
          inset: (x: 0.2em, y: 0em),
          rect(
            width: 100%,
            inset: (x: 0.2em, y: 0.6em),
            res,
          ),
        )
      }
    }
  }
}

#let _list-title(cont) = {
  let res = ([],)
  for child in cont.children {
    if child.func() != list.item {
      res.push(child)
    } else {
      break
    }
  }
  res.sum()
}

#let _treemap-converter(cont) = {
  if not cont.has("children") {
    if cont.func() == list.item {
      (title: cont.body, children: ())
    } else {
      (title: cont, children: ())
    }
  } else {
    (
      title: _list-title(cont),
      children: cont.children
        .filter(it => it.func() == list.item)
        .map(it => _treemap-converter(it.body))
    )
  }
}

#let treemap(cont) = _treemap(is-root: true, _treemap-converter(cont))

#let mathcounter = rich-counter(
  identifier: "mathblocks",
  inherited_levels: 0,
)

#let _make-theorem-block(blocktitle, italic-body: false, italic-label: false) = {
  let base = mathblock(
    blocktitle: blocktitle,
    counter: mathcounter,
    numbering: "1",
    bodyfmt: if italic-body { emph } else { body => body },
    above: 1em,
    below: 1em,
  )
  (title: none, ..args, body) => {
    let label-fn = if italic-label {
      if title != none {
        n => [_#blocktitle #n (#title)._]
      } else {
        n => [_#blocktitle #n._]
      }
    } else {
      if title != none {
        n => [*#blocktitle #n (#title).*]
      } else {
        n => [*#blocktitle #n.*]
      }
    }
    base(prefix: label-fn, ..args, body)
  }
}

#let theorem = _make-theorem-block("Theorem", italic-body: true)
#let lemma = _make-theorem-block("Lemma", italic-body: true)
#let proposition = _make-theorem-block("Proposition", italic-body: true)
#let corollary = _make-theorem-block("Corollary", italic-body: true)
#let definition = _make-theorem-block("Definition")
#let remark = _make-theorem-block("Remark", italic-label: true)

#let proof = proofblock(
  prefix: [_Proof._],
  prefix_with_of: of => [_Proof of #of._],
  suffix: [#h(0.5em)#h(1fr) $qed$],
  above: 1em,
  below: 1em,
)

#let eq(content) = math.equation(
  block: true,
  numbering: none,
  supplement: auto,
  content,
)

// Native equivalents for the four table helpers exported by the 0.10 starter.
#let hlinex = table.hline
#let _span-cell(body, ..options) = {
  if type(body) == content and body.func() == table.cell {
    let fields = body.fields()
    let inner = fields.remove("body")
    table.cell(..(fields + options.named()), inner)
  } else {
    table.cell(..options, body)
  }
}
#let rowspanx(length, body, ..options) = _span-cell(body, rowspan: length, ..options)
#let colspanx(length, body, ..options) = _span-cell(body, colspan: length, ..options)

#let tablex(auto-lines: true, auto-hlines: auto, auto-vlines: auto, stroke: 0.5pt, ..options) = {
  let horizontal = if auto-hlines == auto { auto-lines } else { auto-hlines }
  let vertical = if auto-vlines == auto { auto-lines } else { auto-vlines }
  let rule = if stroke == auto { 0.5pt } else { stroke }
  let horizontal-stroke = if horizontal { rule }
  let vertical-stroke = if vertical { rule }
  // Legacy tables may mark positions already occupied by a span with ().
  let cells = options.pos().filter(cell => cell != ())
  table(
    stroke: (top: horizontal-stroke, bottom: horizontal-stroke,
             left: vertical-stroke, right: vertical-stroke),
    ..options.named(), ..cells,
  )
}

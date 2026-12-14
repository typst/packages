// Internal state shared with paper.typ to replicate LaTeX \@afterheading indent suppression.
#let after-heading-state = state("crisp-econ-after-heading", false)

// Internal list of theorem-like figure kinds styled by paper.typ.
#let theorem-kinds = (
  "crisp-econ-theorem",
  "crisp-econ-proposition",
  "crisp-econ-lemma",
  "crisp-econ-corollary",
  "crisp-econ-assumption",
  "crisp-econ-definition",
  "crisp-econ-remark",
)

#let is-element(val, elem) = type(val) == content and val.func() == elem

#let count-cell-slots(items) = {
  let total = 0
  for item in items {
    if is-element(item, table.hline) or is-element(item, table.vline) {
      continue
    } else if is-element(item, table.cell) {
      total += item.fields().at("colspan", default: 1)
    } else {
      total += 1
    }
  }
  total
}

/// Centered ALL-CAPS bold 11.955pt section divider matching `{.supplementary}`
/// in `hchulkim/econ-paper-template` (`APPENDIX`, `SUPPLEMENTARY`, etc.).
/// Does not suppress first-line indent of the following paragraph.
#let supplementary-heading(title) = {
  block(
    width: 100%,
    above: 29.91pt,
    below: 19.47pt,
    sticky: true,
    {
      set par(first-line-indent: 0pt, justify: false)
      set text(size: 11.955pt, weight: "bold")
      align(center, upper(title))
    },
  )
  after-heading-state.update(false)
}

/// Top horizontal rule for booktabs tables (`0.868pt` solid black).
#let top-rule(stroke: 0.868pt + black, ..args) = table.hline(stroke: stroke, ..args)

/// Middle horizontal rule for booktabs tables (`0.542pt` solid black).
#let mid-rule(stroke: 0.542pt + black, ..args) = table.hline(stroke: stroke, ..args)

/// Bottom horizontal rule for booktabs tables (`0.868pt` solid black).
#let bottom-rule(stroke: 0.868pt + black, ..args) = table.hline(stroke: stroke, ..args)

/// Partial sub-rule for booktabs tables (`0.325pt` solid black).
#let cmid-rule(stroke: 0.325pt + black, ..args) = table.hline(stroke: stroke, ..args)

#let collect-rule-rows(items, col-count, row-offset) = {
  let rows = ()
  let slots = 0
  for item in items {
    if is-element(item, table.hline) {
      let row-idx = row-offset + calc.floor(slots / col-count)
      if row-idx not in rows {
        rows.push(row-idx)
      }
    } else if is-element(item, table.vline) {
      continue
    } else if is-element(item, table.cell) {
      slots += item.fields().at("colspan", default: 1)
    } else {
      slots += 1
    }
  }
  rows
}

/// Publication-grade booktabs table with zero vertical rules, exact `0.868pt` /
/// `0.542pt` horizontal rules, and calibrated LaTeX booktabs vertical spacing.
#let booktabs-table(
  columns: auto,
  align: auto,
  inset: auto,
  column-gutter: 11.955pt,
  row-gutter: 0pt,
  stroke: none,
  ..args,
) = {
  let items = args.pos()
  let named = args.named()
  let out = ()
  let has-header = items.len() > 0 and is-element(items.first(), table.header)
  let header-slots = 0
  let body-items = ()

  if has-header {
    let hdr = items.first()
    let hdr-fields = hdr.fields()
    let hdr-children = hdr-fields.at("children", default: ())
    let repeat-val = hdr-fields.at("repeat", default: true)
    let has-top = hdr-children.len() > 0 and is-element(hdr-children.first(), table.hline)
    let has-mid-in-hdr = hdr-children.len() > 0 and is-element(hdr-children.last(), table.hline)
    let next-is-hline = items.len() > 1 and is-element(items.at(1), table.hline)
    let new-hdr = ()
    if not has-top {
      new-hdr.push(top-rule())
    }
    new-hdr += hdr-children
    if not has-mid-in-hdr and not next-is-hline {
      new-hdr.push(mid-rule())
    }
    header-slots = count-cell-slots(hdr-children)
    body-items = items.slice(1)
    out.push(table.header(repeat: repeat-val, ..new-hdr))
    out += body-items
  } else {
    let has-top = items.len() > 0 and is-element(items.first(), table.hline)
    if not has-top {
      out.push(top-rule())
    }
    body-items = items
    out += items
  }

  let has-bottom = out.len() > 0 and is-element(out.last(), table.hline)
  if not has-bottom {
    out.push(bottom-rule())
  }

  let col-count = if type(columns) == int {
    columns
  } else if type(columns) == array {
    columns.len()
  } else {
    none
  }

  let body-slots = count-cell-slots(body-items)
  let resolved-inset = if inset != auto {
    inset
  } else if col-count != none and col-count > 0 {
    let header-rows = if has-header { calc.ceil(header-slots / col-count) } else { 0 }
    let body-rows = calc.ceil(body-slots / col-count)
    let total-rows = header-rows + body-rows
    let rule-rows = collect-rule-rows(body-items, col-count, header-rows)
    if has-header and header-rows not in rule-rows {
      rule-rows.push(header-rows)
    }
    (col, row) => (
      left: 0pt,
      right: 0pt,
      top: if row == 0 {
        7.2pt
      } else if row in rule-rows {
        7.1pt
      } else {
        4.355pt
      },
      bottom: if (row + 1) in rule-rows {
        7.0pt
      } else if total-rows > 0 and row == total-rows - 1 {
        7.2pt
      } else {
        4.355pt
      },
    )
  } else {
    (x: 0pt, y: 4.355pt)
  }

  {
    set par(first-line-indent: 0pt, justify: false)
    table(
      columns: columns,
      align: align,
      inset: resolved-inset,
      column-gutter: column-gutter,
      row-gutter: row-gutter,
      stroke: stroke,
      ..named,
      ..out,
    )
  }
}

/// Compact `\footnotesize` (`8.966pt`) note block placed beneath a table.
#let table-note(body, width: 100%) = {
  block(
    width: width,
    above: 6pt,
    below: 0pt,
    {
      set text(size: 8.966pt)
      set par(justify: true, leading: 4.755pt, spacing: 4.755pt, first-line-indent: 0pt)
      align(left, body)
    },
  )
}

/// Compact `\footnotesize` (`8.966pt`) note block placed beneath a figure.
#let figure-note(body, width: 100%) = {
  block(
    width: width,
    above: 6pt,
    below: 0pt,
    {
      set text(size: 8.966pt)
      set par(justify: true, leading: 4.755pt, spacing: 4.755pt, first-line-indent: 0pt)
      align(left, body)
    },
  )
}

#let make-theorem-block(
  kind,
  supplement,
  header-style,
  body-style,
  title: none,
  numbered: true,
  body,
) = {
  let fig-kind = "crisp-econ-" + kind
  figure(
    kind: fig-kind,
    supplement: supplement,
    numbering: if numbered { "1" } else { none },
    outlined: false,
    caption: if numbered { [] } else { none },
    {
      set par(first-line-indent: (amount: 16.936pt, all: false))
      let head = context {
        let num-part = if numbered {
          [ #counter(figure.where(kind: fig-kind)).display("1")]
        } else {
          []
        }
        let label-content = [#supplement#num-part]
        let styled-label = if header-style == "bold" {
          strong(label-content)
        } else {
          emph(label-content)
        }
        let title-part = if title != none {
          [ (#title)]
        } else {
          []
        }
        let punct = if header-style == "bold" { strong[.] } else { emph[.] }
        [#styled-label#title-part#punct#h(0.5em)]
      }
      let styled-body = if body-style == "italic" {
        emph(body)
      } else {
        body
      }
      [#head#styled-body]
    },
  )
}

/// Theorem environment (`amsthm` plain style: bold header, italic body).
#let theorem(title: none, numbered: true, body) = make-theorem-block(
  "theorem",
  [Theorem],
  "bold",
  "italic",
  title: title,
  numbered: numbered,
  body,
)

/// Proposition environment (`amsthm` plain style: bold header, italic body).
#let proposition(title: none, numbered: true, body) = make-theorem-block(
  "proposition",
  [Proposition],
  "bold",
  "italic",
  title: title,
  numbered: numbered,
  body,
)

/// Lemma environment (`amsthm` plain style: bold header, italic body).
#let lemma(title: none, numbered: true, body) = make-theorem-block(
  "lemma",
  [Lemma],
  "bold",
  "italic",
  title: title,
  numbered: numbered,
  body,
)

/// Corollary environment (`amsthm` plain style: bold header, italic body).
#let corollary(title: none, numbered: true, body) = make-theorem-block(
  "corollary",
  [Corollary],
  "bold",
  "italic",
  title: title,
  numbered: numbered,
  body,
)

/// Assumption environment (`amsthm` definition style: bold header, upright body).
#let assumption(title: none, numbered: true, body) = make-theorem-block(
  "assumption",
  [Assumption],
  "bold",
  "upright",
  title: title,
  numbered: numbered,
  body,
)

/// Definition environment (`amsthm` definition style: bold header, upright body).
#let definition(title: none, numbered: true, body) = make-theorem-block(
  "definition",
  [Definition],
  "bold",
  "upright",
  title: title,
  numbered: numbered,
  body,
)

/// Remark environment (`amsthm` remark style: italic header, upright body).
#let remark(title: none, numbered: true, body) = make-theorem-block(
  "remark",
  [Remark],
  "italic",
  "upright",
  title: title,
  numbered: numbered,
  body,
)

/// Proof environment (`amsthm` proof style: italic header, upright body, right-aligned QED box).
#let proof(title: none, qed: sym.square.stroked, body) = {
  after-heading-state.update(false)
  let head = if title != none {
    [#emph[#title.]#h(0.5em)]
  } else {
    [#emph[Proof.]#h(0.5em)]
  }
  block(
    width: 100%,
    above: 12pt,
    below: 15pt,
    breakable: true,
    {
      set par(first-line-indent: (amount: 16.936pt, all: false))
      if qed != none {
        [#head#body#h(1fr)#box(qed)]
      } else {
        [#head#body]
      }
    },
  )
}

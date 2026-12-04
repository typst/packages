// Pseudocode as data, so one algorithm can be drawn in full and again with some lines in focus (a
// storyboard step) without being written twice:
//
//   #let alg = (require[...], ensure[...], ln(0, [*repeat*]), ln(1, [$x <- y$], note: [why]))
//   #pseudocode(alg)                             // every line
//   #pseudocode(alg, focus: (2, 3))              // lines 2-3 highlighted, the rest dimmed
//   #pseudocode(alg, focus: (7,), window: 1)     // only lines 6-8, the rest elided
//
// Keywords are bold in the body; notes are small grey italics after `//` at the line's end; there
// are no end keywords and no indentation guides. On the web each line is a
// `<div class="ep-line" data-n="...">`, so a live figure can light lines up as it runs.

#import "theme.typ": theme, web

/// One numbered line at indentation `depth` (0 for the outermost), with an optional end-of-line
/// note saying why the line is there.
#let ln(depth, body, note: none) = (depth: depth, body: body, note: note, numbered: true)
/// The algorithm's input, as an unnumbered "Require:" line.
#let require(body) = (depth: 0, body: [*Require:* #body], note: none, numbered: false)
/// The algorithm's output, as an unnumbered "Ensure:" line.
#let ensure(body) = (depth: 0, body: [*Ensure:* #body], note: none, numbered: false)

/// Draws pseudocode `lines` (made with `ln`, `require` and `ensure`). `focus`: line numbers to
/// highlight, and `"in"` for the Require/Ensure lines; the other lines are dimmed and lose their
/// notes, so the eye lands on the focus. `notes: false` drops every note (for narrow columns).
/// `window: w` shows only lines within `w` of the focus and elides each run of the others as one
/// "⋮" line.
#let pseudocode(lines, focus: none, notes: true, window: none) = context {
  let t = theme()
  let rows = ()
  let number = 0
  for line in lines {
    let n = none
    if line.numbered {
      number += 1
      n = number
    }
    rows.push((line: line, n: n))
  }
  let in-focus(row) = focus != none and (if row.n == none { "in" in focus } else { row.n in focus })
  let visible(k) = (
    window == none
      or focus == none
      or range(calc.max(0, k - window), calc.min(rows.len(), k + window + 1)).any(j => in-focus(rows.at(j)))
  )

  // HTML: one element per line, with its number in data-n and its depth in --depth, so the
  // page can style the focus and a live figure can light lines up as it runs.
  if web() {
    let out = ()
    let elided = false
    for (k, row) in rows.enumerate() {
      if not visible(k) {
        if not elided { out.push(html.elem("div", attrs: (class: "ep-line ep-elided", style: "--depth: " + str(row.line.depth)))[⋮]) }
        elided = true
        continue
      }
      elided = false
      let classes = ("ep-line",)
      if focus != none { classes.push(if in-focus(row) { "ep-focus" } else { "ep-dim" }) }
      if row.n == none { classes.push("ep-spec") }
      let attrs = (class: classes.join(" "), style: "--depth: " + str(row.line.depth))
      if row.n != none { attrs.insert("data-n", str(row.n)) }
      out.push(html.elem("div", attrs: attrs, {
        html.elem("span", attrs: (class: "ep-n"), if row.n != none [#row.n])
        html.elem("span", attrs: (class: "ep-body"), row.line.body)
        if notes and row.line.note != none and (focus == none or in-focus(row)) {
          html.elem("span", attrs: (class: "ep-note"), row.line.note)
        }
      }))
    }
    html.elem("div", attrs: (class: "ep-code"), out.join())
  } else {
    let cells = ()
    let elided = false
    for (k, row) in rows.enumerate() {
      if not visible(k) {
        if not elided { cells += ([], text(fill: t.dimmed)[#h(row.line.depth * 1.25em)⋮]) }
        elided = true
        continue
      }
      elided = false
      let active = focus == none or in-focus(row)
      let lit = focus != none and active
      let colour = if active { black } else { t.dimmed }
      let body = pad(left: row.line.depth * 1.25em, {
        row.line.body
        if notes and row.line.note != none and active {
          h(1fr)
          h(0.8em)
          text(fill: t.comment, size: 0.88em, style: "italic")[#"//" #row.line.note]
        }
      })
      cells.push(grid.cell(
        fill: if lit { t.focus },
        stroke: if lit { (left: 2pt + t.focus-rule) },
        align(right, text(0.8em, fill: if active { t.muted } else { t.dimmed }, if row.n != none [#row.n])),
      ))
      cells.push(grid.cell(fill: if lit { t.focus }, {
        set text(fill: colour)
        show ref: set text(fill: colour)
        body
      }))
    }
    set par(justify: false, leading: 0.45em)
    grid(columns: (1.4em, 1fr), column-gutter: 0.5em, inset: (x: 2pt, y: 0.3em), ..cells)
  }
}

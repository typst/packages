// Horizontal rules with the default weights of LaTeX's booktabs.

/// Heavy rule for the top of a table.
#let toprule = table.hline(stroke: 0.8pt)

/// Light rule between the header and the body of a table.
#let midrule = table.hline(stroke: 0.5pt)

/// Heavy rule for the bottom of a table.
#let bottomrule = table.hline(stroke: 0.8pt)

/// Thin rule under some of the columns. `start` and `end` are the first and
/// last column it spans, counted from 1 as in LaTeX's `\cmidrule{1-2}`.
#let cmidrule(start, end) = {
  assert(
    1 <= start and start <= end,
    message: "arxiv: cmidrule("
      + str(start)
      + ", "
      + str(end)
      + ") is not a range of columns counted from 1",
  )
  table.hline(start: start - 1, end: end, stroke: 0.3pt)
}

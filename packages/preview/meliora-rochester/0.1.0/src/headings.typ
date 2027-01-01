// Chapter and section headings (`ur_thesis.sty` and `report.cls`).
//
// Vertical positions are given as TeX would compute them: each `*-gap` is the
// distance between consecutive baselines. A Typst line box reaches one
// normal `\baselineskip` (`line-top`) above its baseline, so block spacing is
// the gap minus `line-top`.

#import "metrics.typ": *
#import "page-shrink.typ": body-stream, gap-marker, shrunk

/// Baseline of a `\chapter` heading below the top of LaTeX's text area:
/// `\topskip` rule + `\vspace*{50pt}` + `\parskip` + huge `\baselineskip`.
#let chapter-baseline = 12 * tpt + 50 * tpt + par-skip + baseline-skip("huge")

/// Gap from the last title line of a `\chapter` heading to the next block's
/// spacing: an empty overflow line (`\parbox` plus a space is wider than the
/// line), then `\vskip 40pt`, then the next paragraph's `\parskip`.
#let chapter-below = baseline-skip("huge") + 40 * tpt + par-skip

/// Baseline of a `\chapter*` heading: `\topskip` rule + 50pt + the `center`
/// environment's top space (13pt) + `\parskip` + normal `\baselineskip`
/// (the `\huge` group closes before the paragraph ends).
#let starred-chapter-baseline = 12 * tpt + 50 * tpt + 13 * tpt + par-skip + line-top

/// Space below a `\chapter*` heading: end of `center` (13pt) + 40pt +
/// `\parskip` of the next paragraph.
#let starred-chapter-below = 13 * tpt + 40 * tpt + par-skip

/// `\section`-level spacing from `report.cls`, in `ex` of 12pt Times (5.4pt).
#let ex = 0.45 * 12 * tpt
#let section-styles = (
  // level: (size, space above, space below)
  "2": (size: "Large", above: 3.5 * ex, below: 2.3 * ex),
  "3": (size: "large", above: 3.25 * ex, below: 1.5 * ex),
  "4": (size: "normal", above: 3.25 * ex, below: 1.5 * ex),
)

/// Place a heading's first baseline `baseline` below LaTeX's text top, when
/// the heading starts a page.
#let drop-to(baseline) = v(top-overhang + baseline - line-top)

/// The heading number as LaTeX prints it (`1`, `A`, `2.1`, ...).
#let heading-number(it) = counter(heading).display(it.numbering)

/// Counters that LaTeX resets at each chapter.
#let reset-chapter-counters() = {
  for kind in query(figure).map(f => f.kind).dedup() {
    counter(figure.where(kind: kind)).update(0)
  }
  counter(math.equation).update(0)
  counter(footnote).update(0)
}

/// Space below a `\chapter` title. The title is a top-aligned `\parbox`
/// followed by an overflow line; when the title has several lines, the box is
/// deeper than a `\baselineskip`, so TeX separates the overflow line by
/// `\lineskip` (1pt) from the box's depth instead.
#let chapter-title-below(title, width) = {
  let styled(edges, body) = {
    set text(..text-size("huge"), weight: "bold")
    set text(..edges)
    set par(leading: leading-for("huge"))
    body
  }
  let height = measure(styled((:), title), width: width).height
  let lines = calc.round((height - line-top) / baseline-skip("huge")) + 1
  if lines == 1 { return chapter-below }
  // Depth below the baseline, approximated by the deepest glyph of the title.
  let depth = measure(styled((top-edge: "baseline", bottom-edge: "bounds"), title)).height
  depth + 1 * tpt + 40 * tpt + par-skip
}

/// A numbered `\chapter` heading: the number, a 1em gap, and the title in a
/// ragged-right box beside it.
#let numbered-chapter(it) = context {
  reset-chapter-counters()
  set text(..text-size("huge"), weight: "bold")
  set par(justify: false, first-line-indent: 0pt, leading: leading-for("huge"))
  let number = heading-number(it)
  let title-width = text-width - measure(text(..text-size("huge"), weight: "bold", number)).width - sizes.huge.size
  block(width: 100%, below: chapter-title-below(it.body, title-width), sticky: true, {
    drop-to(chapter-baseline)
    grid(columns: (auto, 1fr), column-gutter: 1em, number, it.body)
  })
}

/// Shrinkability of the glue above a `\chapter*` title (`center`'s top space
/// and `\parskip`) and below it (`center`'s bottom space and the next
/// `\parskip`).
#let starred-chapter-shrink = (above: 8 * tpt + 1.5 * tpt, below: 8 * tpt + 1.5 * tpt)

/// A `\chapter*` heading: the title centered in `\huge`, not bold.
///
/// - shrink (int, float): fraction of its glue's shrinkability to use, on
///   pages that TeX squeezes to fit (see `outlines.typ`).
#let starred-chapter(it, shrink: 0) = block(
  width: 100%,
  below: starred-chapter-below - shrink * starred-chapter-shrink.below,
  sticky: true,
  {
    drop-to(starred-chapter-baseline - shrink * starred-chapter-shrink.above)
    set text(..text-size("huge"), weight: "regular")
    // The `\huge` group closes before the paragraph ends, so lines are one
    // normal `\baselineskip` apart.
    set par(justify: false, first-line-indent: 0pt, leading: 0pt)
    align(center, it.body)
  },
)

/// Block-level content that separates a heading from the one before it.
#let body-content = selector.or(
  par,
  figure,
  raw,
  math.equation,
  list,
  enum,
  terms,
  table,
  image,
  quote,
)

/// Whether a heading directly follows a chapter heading, with no text in
/// between.
#let follows-chapter(it) = {
  let location = it.location()
  let before = query(selector(heading).before(location)).filter(h => h.location() != location)
  if before.len() == 0 or before.last().level != 1 { return false }
  query(body-content.after(before.last().location()).before(location)).len() == 0
}

/// A `\section`, `\subsection` or `\subsubsection` heading. The number and a
/// quad hang to the left of the title, like LaTeX's `\@hangfrom`.
///
/// TeX merges the space above a heading with a preceding skip, but always
/// adds `\parskip` and the heading's own `\baselineskip` on top. Block
/// spacing covers that, except after a chapter title, whose 40pt exceed the
/// heading's own space: the part of the heading's `\baselineskip` beyond a
/// normal line then goes into its first line box.
#let section(it, page-shrink) = context {
  let stream = if page-shrink { body-stream }
  let style = section-styles.at(str(calc.min(it.level, 4)))
  let extra = baseline-skip(style.size) - line-top
  let after-chapter = follows-chapter(it)
  block(
    width: 100%,
    // TeX may shrink the space above by 0.2ex and `\parskip` by 1.5pt.
    above: shrunk(style.above + par-skip + extra, 0.2 * ex + 1.5 * tpt, stream),
    below: style.below + par-skip,
    sticky: true,
    {
      gap-marker(0.2 * ex + 1.5 * tpt, stream)
      set text(..text-size(style.size), weight: "bold")
      set text(top-edge: line-top + extra) if after-chapter
      set par(first-line-indent: 0pt, leading: leading-for(style.size))
      if it.numbering == none {
        it.body
      } else {
        grid(columns: (auto, 1fr), column-gutter: 1em, heading-number(it), it.body)
      }
    },
  )
}

/// A run-in heading, LaTeX's `\paragraph` (level 5) and `\subparagraph`
/// (level 6, indented by `\parindent`): bold, followed by 1em and the text of
/// its paragraph. 3.25ex and `\parskip` above; weak, so they replace the
/// spacing before and vanish at the top of a page, as TeX's skips do.
#let run-in(it) = {
  // A paragraph after a block is not indented: the heading supplies its
  // own indent.
  block(height: 0pt, above: 0pt, below: 0pt)
  v(3.25 * ex + par-skip, weak: true)
  if it.level > 5 { h(par-indent) }
  box(text(weight: "bold", it.body))
  // Weak, so it absorbs the space that follows the heading in the source.
  h(1em, weak: true)
}

/// Show rule for all headings. Chapters start a new page.
///
/// - page-shrink (bool): whether section spacing takes part in TeX's page
///   shrinking (see `page-shrink.typ`).
#let show-heading(it, page-shrink: false) = {
  if it.level > 4 { return run-in(it) }
  if it.level > 1 { return section(it, page-shrink) }
  pagebreak(weak: true)
  if it.numbering == none { starred-chapter(it) } else { numbered-chapter(it) }
}

/// Numbering of chapters and sections; LaTeX numbers down to `\subsection`
/// (`secnumdepth` 2), so deeper headings get none; see `unnumbered-deep`.
#let numbering-main = "1.1"

/// Numbering in the appendix: chapters are lettered.
#let numbering-appendix = "A.1"

/// Headings below `\subsection` are unnumbered.
#let unnumbered-deep(body) = {
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 5): set heading(numbering: none)
  show heading.where(level: 6): set heading(numbering: none)
  body
}

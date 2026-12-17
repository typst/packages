# procrustes reference

This is the full description of procrustes: how it shares out the space,
all options, the building blocks for templates, what it was tested with,
and its limitations. For an introduction, see the [README](README.md).

Contents:

- [How the space is shared out](#how-the-space-is-shared-out)
- [Glue](#glue)
- [Setting up flush-bottom](#setting-up-flush-bottom)
- [Automatic spaces: paragraphs and headings](#automatic-spaces-paragraphs-and-headings)
- [Spaces at chosen points](#spaces-at-chosen-points)
- [Other helpers](#other-helpers)
- [Tested templates](#tested-templates)
- [Differences from LaTeX](#differences-from-latex)
- [Troubleshooting](#troubleshooting)
- [Development](#development)

## How the space is shared out

Typst fills a page with lines until the next line no longer fits. What
remains between the last line and the bottom margin is usually less than one
line high. We call it the *leftover space*. Without procrustes, it stays at the
bottom of the page. With procrustes, it is shared out over spaces inside the
page, so that the last line moves down to the bottom margin.

Each space that may change has two sizes:

- The **natural size** is the size the space has when nothing needs to be
  adjusted, for example 10pt above a heading.
- The **stretch** says how willing the space is to grow. It is not a limit
  but a share: a space with 2pt of stretch takes twice as much of the
  leftover space as a space with 1pt.
Together they are called *glue*, a term from TeX, the typesetting system
behind LaTeX. In TeX, glue also has a *shrink*: how much smaller the space
may get, so that one more line fits on a page. procrustes does not shrink
spaces (see [Differences from LaTeX](#differences-from-latex)).

**Stretching.** Suppose a page has 6pt of leftover space and three spaces
that can stretch: two gaps between paragraphs with 1pt of stretch each, and
the space above a heading with 4pt of stretch. The stretches add up to 6pt.
So each gap between paragraphs gets 1/6 of the leftover space (1pt), and the
space above the heading gets 4/6 (4pt). The last line then sits exactly on
the bottom margin. Spaces without stretch keep their natural size.

If the leftover space is larger than the total stretch, the spaces still
grow in the same proportions, just by more than their stretch. A page with
very little stretch can therefore end up with large gaps. LaTeX would
instead report an "underfull" page. See
[Differences from LaTeX](#differences-from-latex).

## Glue

`glue(natural, plus: 0pt, minus: 0pt)` makes a glue: a natural size and
how much it can stretch (`plus`), both Typst lengths. LaTeX writes the same
glue as `12pt plus 2pt`; here it is `glue(12pt, plus: 2pt)`. `minus`, the
shrink, is accepted so that glue can be copied from LaTeX unchanged, but
procrustes ignores it for now: spaces never get smaller than their natural
size.

Wherever procrustes expects a glue, a plain length such as `12pt` also works.
It means a space that does not stretch.

**Units.** Any Typst length works:

- Absolute lengths (`pt`, `mm`, `in`) are the simplest choice and mean the
  same everywhere.
- Font-relative lengths (`em`) are resolved where the space is placed,
  against the font size there.
- Typst has no `ex`. If you copy glue from a LaTeX class that uses `ex`,
  convert it to `pt` with the x-height of the font that LaTeX uses for it.
  For example, in an 11pt Times body 1ex is about 4.9pt, so `2.0ex plus
  0.5ex` becomes `glue(9.82pt, plus: 2.45pt)`. tracl's `src/tracl.typ` does
  this for the stretch of acl.sty's glue. Converting to `em` instead (1ex is about
  0.45em in Times) is less faithful: LaTeX evaluates the `ex` of a heading
  skip in the body font, but an `em` in the glue around a heading would be
  resolved against the heading's larger font.
- Typst's `pt` is 1/72 inch. TeX's `pt` is slightly smaller, 1/72.27 inch.
  If you need TeX points exactly, use `72 / 72.27 * 1pt`. For glue, the
  difference hardly matters.

Only the ratios between stretches matter: 2pt and 1pt share the space just
as 4pt and 2pt do.

## Setting up flush-bottom

Apply `flush-bottom` to the whole document with a show rule:

```typ
#show: flush-bottom.with(
  enabled: true,
  paragraphs: none,
  headings: none,
  blocks: auto,
  floats: auto,
  stretch: (:),
)
```

- `enabled` (default `true`): with `false`, every space keeps its natural
  size and pages are ragged. This is useful for a template option that turns
  flush-bottom pages off.
- `paragraphs`: the glue between two paragraphs, or `none`. See
  [Automatic spaces](#automatic-spaces-paragraphs-and-headings).
- `headings`: the glue around headings, by level, or `none`. See
  [Automatic spaces](#automatic-spaces-paragraphs-and-headings).
- `blocks`: the glue around lists, equations, figures and other elements
  in the flow; `auto` (the default) for the stretch of the paragraph glue,
  or `none`. See [Automatic spaces](#automatic-spaces-paragraphs-and-headings).
- `floats`: the glue above a floating figure at the bottom of a column;
  `auto` (the default) for twice the stretch of the paragraph glue (as
  LaTeX's `\textfloatsep`, 2pt of stretch, to `\parskip`'s 1pt), or
  `none`.
- `stretch`: a dictionary of *named kinds* of space, for the building blocks
  in [Spaces at chosen points](#spaces-at-chosen-points). Each entry is
  either one glue, used both above and below the element, or `(above: glue,
  below: glue)`.

```typ
#show: flush-bottom.with(
  stretch: (
    display: glue(12pt, plus: 2pt),
    proof: glue(6pt, plus: 6pt),
    extract: (above: glue(14pt, plus: 2pt), below: glue(12pt, plus: 2pt)),
  ),
)
```

Outside `flush-bottom`, nothing changes size.

## Automatic spaces: paragraphs and headings

The simplest way to use procrustes is to let it handle the spaces between
paragraphs and around headings:

- `paragraphs: glue(0pt, plus: 1pt)` lets every gap between two
  consecutive paragraphs stretch.
- `headings: ("1": (above: ..., below: ...), "2": ...)` lets the spaces
  above and below each heading stretch, by level. Instead of a dictionary
  with the keys `"1"`, `"2"`, ..., you can give a function from the level
  to `(above: ..., below: ...)`, or to `none`. A level that is missing (or
  `none`) gets no glue.

As in LaTeX, the paragraph glue is added on both sides of a heading, on top
of the heading's own glue.

procrustes uses only the stretch of the glue here. The natural sizes are the
ones your document already has: `par.spacing` between paragraphs, the
heading's own spacing around headings. procrustes keeps them exactly, so
the page and column breaks are the same as without procrustes.

Where a space stretches:

- **Between two paragraphs**, if both are in the same completed column. A
  column is completed if it is not the last one of the document, or the
  last one before a `#pagebreak()` or `#colbreak()`. procrustes finds this
  out by looking at where the paragraphs ended up. It recognizes the
  columns of the page (`set page(columns: 2)`) as well as those of the
  `columns` function.
- **Above and below a heading**, if a paragraph is on the other side, in
  the same completed column. This works for headings that the template sets
  as blocks (the default, and most templates). Some templates set a heading
  as a line of text with spacing around it, or as a run-in heading at the
  start of the following paragraph. Such headings get no stretch, because
  procrustes cannot add any without changing their spacing.
- **Before and after lists, enumerations, term lists, equations, code,
  block quotes, tables and figures** in the flow (`blocks`, by default
  with the stretch of the paragraph glue), if the paragraph or element on
  the other side is in the same completed column. procrustes frames each such
  element with zero-height blocks in the element's show rule (an idea from
  [faithful-acmart](https://github.com/fzaiser/faithful-acmart)). These get the
  spacing that the template gives the element, so the natural spacing stays
  exactly as it is, and the stretch goes between them and the element.
  Lists, enumerations and term lists are split into one list per item, so
  that a column can break, and stretch, between items.
- **Above a floating figure at the bottom of a column** (`floats`), at the
  end of a completed column, after its last paragraph or element. This is
  the space between the text and the figure (LaTeX's `\textfloatsep`), so
  the text ends higher above the figure instead of opening up all its other
  spaces. A zero-height block after this space keeps the natural spacing,
  so the column breaks where it would without procrustes. (Not when the next
  column starts with a heading: Typst would move that block along with the
  sticky heading. Not below a float at the top of a column: a fractional
  space at the top of a column would go to the end of the previous one.)
- Footnotes, captions, floating figures and other nested text keep their
  spacing.

With `blocks: none`, or where an element breaks across columns, there are
two consequences, which you can see on some pages:

- A column without a stretchable space stays short, for example a column
  that holds one long paragraph, or only a list and an equation. LaTeX
  reports such a page as "underfull".
- A column that ends in the middle of a list, a table or a code block stays
  short by up to one item or line. Typst gives such a block the whole rest
  of the column when it continues in the next one, so the spaces above it
  cannot take over that rest.

## Spaces at chosen points

Templates often have their own elements with glue around them in LaTeX:
displayed equations, theorems, proofs, block quotes. For these, declare a
named kind in `stretch:` and call the building blocks in the element's show
rule:

```typ
#show: flush-bottom.with(stretch: (extract: glue(12pt, plus: 2pt)))

#show quote.where(block: true): it => {
  stretch-before("extract")
  context block(
    above: natural("extract"),
    below: natural("extract", side: "below"),
    [#it.body#end-mark],
  )
  stretch-after("extract")
}
```

- `stretch-before(kind, adjust: 0pt)` goes before an element. It places the
  natural size of the kind's `above` glue, plus `adjust` (for example a
  baseline correction), and then the part that stretches. At the
  top of a page, the space is left out, as in LaTeX. The element's own
  `above` should not be larger than the natural size.
- `end-mark` goes at the very end of the element's content. It records where
  the element ends.
- `stretch-after(kind, need: 40pt)` goes after the element. It adds the
  part of the kind's `below` glue that stretches. The natural
  size is the element's own `below`. If less than `need` is left below the
  element on the page, the space is left out. This is necessary because
  Typst keeps such a space at the end of a column when the next paragraph
  does not fit there any more.
- `run-in-start(kind, adjust: 0pt, need: 40pt)` goes before a run-in
  heading, whose text starts the following paragraph.
- `natural(kind, side: "above")` gives the natural size of a kind's glue as
  a length, for the element's own `above` and `below`. Call it from a
  `context`.

Instead of a kind's name, all of these also accept a glue directly, as in
`stretch-before(glue(12pt, plus: 2pt))`. A name that was not declared is an
error, so that a typo does not silently remove the space.

These spaces are used wherever procrustes is enabled and the element is in the
main text (not inside `no-flush`). The last page, and pages that end with
`#pagebreak()`, are kept ragged by a very large fill at their end, which
takes practically all of their leftover space.

The automatic spaces and the spaces at chosen points can be used together.

## Other helpers

- `no-flush(body)`: natural spacing inside `body`, for example in
  footnotes, floating figures and the bibliography.
- `separator`: a block of zero height. Typst's flexible spacing absorbs any
  other spacing directly next to it, so a fixed space and a flexible one
  must be kept apart by a separator. You only need it when you build your
  own spacing next to procrustes's.
- `at-top()`: whether the current position is at the top of a page. Call it
  from a `context`.
- `ragged-fill`: the large fill that keeps a page ragged. `flush-bottom`
  puts it at the end of the document and before each `#pagebreak()` when you
  use spaces at chosen points.
- `flush-enabled`: the state that says whether procrustes is enabled at a
  position.

## Tested templates

`tests/universe/` compiles 18 templates from Typst
Universe and two plain Typst setups (one and two columns) with ten generated
texts each: long paragraphs, many headings, lists, equations, code, tables
and figures, floating figures, and many footnotes. Each document is
compiled with and without procrustes, using the paragraph and heading glue
above for all levels. The templates are arkheion, bamdone-ieeeconf,
basic-report, blind-cvpr, charged-ieee, classic-jmlr, clean-acmart,
clean-math-paper, elsearticle, graceful-genetics, ieee-vgtc, ilm,
orange-book, rubber-article, smooth-tmlr, tufte-memo, unequivocal-ams and
versatile-apa. (classic-jmlr does not compile with the texts that contain
figures, also without procrustes.)

The results, for 196 documents with 1,703 completed columns (not counting
the last column and columns before a page break). The test checks each
column against the bottom of its region as Typst reports it (without the
footnotes and bottom floats), and it compiles every document a third time
with all stretch set to zero, which must give exactly the document without
procrustes.

- The completed columns needed very different amounts of stretch: from none
  to more than 50pt (for example before a large figure).
- 1,691 completed columns (99%) end at the bottom of their region, 44 of
  them with some of the stretch above a floating figure at the bottom
  (counted as flush). The 12 others are all in basic-report, short by
  8.8pt (or less, where the region ends sooner). The template puts strong
  spacing, `v(0.8 * body-size)`, in its show rule for headings. When the
  heading moves on to the next column, Typst keeps that spacing at the end
  of the column, and procrustes cannot remove spacing that a template makes
  inside its own show rule. (With `v(..., weak: true)` in the template, the
  columns end flush.)
- With all stretch set to zero, 183 of the 196 documents are exactly as
  without procrustes. The 13 others:
  - orange-book (6): the template gives lists and enumerations their spacing
    in a show rule that transforms them (`show list: it => { set par(spacing:
    1em); it }`), and puts weak spacing after in-flow figures in another one.
    Both happen inside the template's rule, after procrustes's: the
    zero-height blocks do not see the first, and the stretch next to the
    figure swallows the second. blind-cvpr (2) does the same for block
    quotes. (With show-set rules, `show list: set par(spacing: 1em)`, the
    spacing is exact.)
  - elsearticle (4): the template finds the paragraph after an equation (to
    leave out its indent) by comparing the paragraph's position with that of
    a marker after the equation. procrustes puts its zero-height block, and
    the stretch, between the two, so the paragraph is indented. (A state
    that the equation sets and the next paragraph reads would work with
    procrustes.)
  - bamdone-ieeeconf (1): only with a weight of exactly zero, Typst puts
    the template's bottom float (whose text is taller than its frame) 9.8pt
    higher. With any positive stretch, the float is where it is without
    procrustes.
- In 11 documents, some lines are in another column than without procrustes.
  9 of these are the documents above whose templates change spacing inside
  their own rules. The other 2 (clean-math-paper) and the one warning (a
  layout of blind-cvpr that does not converge within five passes) come from
  Typst itself. Both templates put the body into a `columns` container. In
  such a container, Typst decides whether a footnote stays with the line of
  its reference at the end of a column differently as soon as the column
  contains added space, fractional or fixed (even 2pt);
  `tests/universe/fr-footnote.typ` shows this without procrustes. In
  blind-cvpr, this makes the layout alternate: stretching the last full
  column moves a footnote to the next page, which makes that column the last
  one, which ends the stretch, which brings the footnote back. Reserving the
  space above the footnotes as fixed height (as faithful-acmart does) does
  not avoid this, since fixed space moves the footnote too. Leaving such
  columns unstretched avoids it, but procrustes cannot tell from inside a
  document whether it is in a container, and doing it for all columns with a
  footnote reference near a column break leaves about 70 more columns short
  in the tests.

## Layout passes

Typst lays out a document up to five times, until nothing that a document
asks about its own layout changes any more. procrustes adds one pass:

1. Nothing is known yet, so no space stretches: the layout is Typst's own.
   procrustes's markers record where every paragraph and heading ended up.
2. From these positions, procrustes decides which spaces lie inside a
   completed column and lets them stretch. Since the natural spacing stays
   the same, no line moves to another column; the lines of each completed
   column only move down.
3. The positions have changed, so Typst lays out once more to check them.
   The decisions are the same, and the layout is stable.

A document that Typst alone settles in two passes therefore needs three
with procrustes (measured with the layout-ltd package on tracl's tests and on
the tested templates). The extra pass runs at the same time as those of
other packages: tracl's own documentation, which also resolves references
and a Pergamon bibliography, needs three passes with and without procrustes.
procrustes needs one more pass only after the last pass in which other
content changes the page breaks (for example citations that are resolved
late), so a document that already needs five passes without procrustes may
not converge with it.

## Differences from LaTeX

- **No badness.** The `plus` values only set the ratio in which the spaces
  share what is left over; neither TeX nor procrustes stops at them. TeX also
  stretches a page beyond its total `plus` when it has to, but it rates how
  far (badness), reports an underfull page when that is too far, and weighs
  badness when it chooses page breaks. procrustes does none of this: a page
  with very little stretch gets large gaps without a warning.
- **No shrinking.** TeX can make spaces smaller than their natural size
  (the `minus` part of glue), so that one more line fits on a page. procrustes
  accepts `minus` but ignores it, and Typst breaks every page where the next
  line no longer fits at the natural sizes. Where LaTeX shrinks a page, the
  LaTeX document therefore has one more line on that page, and the breaks
  that follow can differ.
- **Page breaks.** procrustes leaves the choice of page breaks to Typst
  (sticky headings, widows and orphans with `text.costs`). TeX also weighs
  how good a break is (penalties) against how much the page has to stretch,
  and may break a page earlier, for example in front of a heading.
- **Your own decisions.** A decision whether to place a flexible space must
  not depend on its own result, or Typst never reaches a stable layout.
  procrustes's building blocks take care of this. Keep it in mind if you build
  your own on top of them.

## Limitations

Each with the reason, and whether it could be fixed.

- **The last column stays ragged**, and so does the column before an
  explicit `#pagebreak()` or `#colbreak()`. This is intended, as with
  LaTeX's `\clearpage`: there is nothing below them to align with.
- **A column with nothing to stretch stays short.** procrustes stretches only
  the spaces between two elements of the flow (paragraphs, headings, lists,
  equations, ...) in the same column, and the space above a floating figure
  at its bottom. A column that holds a single paragraph below a floating
  figure at its top (and nothing at the bottom) has no such space. LaTeX
  reports such a page as underfull. Inherent.
- **A column that ends inside a broken list item, table or code block can
  stay short** by up to one line. Typst gives a block that continues in the
  next column the whole rest of the column, so the spaces above it cannot
  take that rest over. Lists are split into one list per item, which avoids
  this between items, but not inside one. Inherent in how Typst breaks
  blocks.
- **Very loose pages, without a warning.** When the next element (a large
  table or figure) does not fit, all the leftover height goes into the few
  spaces of the column. TeX would do the same, but report the page as
  underfull; procrustes has no measure of badness. A warning could be added;
  choosing other page breaks, as TeX does, would mean taking the page
  breaks out of Typst's hands.
- **No stretch below a floating figure at the top of a column**, and none
  above a bottom float when the next column starts with a heading (see
  [Automatic spaces](#automatic-spaces-paragraphs-and-headings)). A
  fractional space in front of the first element of a column belongs to the
  end of the previous column in Typst, and fixed space there would change
  where the column breaks.
- **No shrinking.** procrustes ignores `minus` (see above). Shrinking would
  change where Typst breaks pages, which then changes what has to shrink;
  this needs more algorithmic thought.
- **Footnotes in a `columns` container.** Many templates put the body into
  `columns(...)`. There, Typst decides differently whether a footnote stays
  with the line of its reference at the end of a column as soon as the
  column contains any added space, fractional or fixed (even 2pt), so a
  line or a footnote can move to the next page, and in rare cases the layout
  alternates and does not converge (2 documents and 1 non-converging one in
  the tests; `tests/universe/fr-footnote.typ` shows it without procrustes).
  Reserving the space above footnotes as fixed height does not help, since
  fixed space moves the footnote too. Leaving such columns unstretched
  avoids it, but procrustes cannot tell whether it is inside a container, and
  doing it everywhere leaves many more columns short. A fix belongs in
  Typst; Typst's own page-level layout is not affected.
- **Spacing that a template sets inside a transforming show rule.** procrustes
  reads an element's spacing in its own show rule, which runs before the
  template's. Spacing that the template sets inside a rule like `show list:
  it => { set par(spacing: 1em); it }`, or weak spacing it adds after the
  element there, is not seen and can change (orange-book, block quotes in
  blind-cvpr). With a show-set rule (`show list: set par(spacing: 1em)`),
  the spacing is exact. procrustes could instead frame the block that the
  element produces, inside the template's styles; this is not done yet.
- **Strong spacing in a template's heading rule.** A template that puts
  `v(...)` without `weak: true` around its headings leaves that space at the
  bottom of a column when the heading moves on (8.8pt in basic-report).
  procrustes cannot remove space inside a template's rule; the template should
  make it weak.
- **Templates that compare positions.** A template that finds "the paragraph
  right after an equation" by comparing positions (elsearticle, to drop the
  indent) no longer finds it, because procrustes's zero-height frame sits
  between the two. Such a template would work with a state instead.
- **Headings set as text** (a line of text with spacing around it, or a
  run-in heading) get no stretch, because procrustes cannot add any without
  changing their spacing. Their template can add it with the
  [building blocks](#spaces-at-chosen-points).
- **One more layout pass.** procrustes decides from where the previous pass
  put things, so a document that Typst settles in two passes needs three.
  Its pass runs at the same time as those of other packages (such as a
  bibliography), but a document that already needs all five passes can
  stop converging. Inherent in deciding from positions.

## Troubleshooting

- **"unknown kind" error.** The name given to `stretch-before` and the other
  building blocks must be declared in `flush-bottom(stretch: ...)`.
- **Large gaps on a page.** The page had little stretch and a lot of
  leftover space, for example before a large figure or table that did not
  fit. Give more spaces some stretch, or move the figure.
- **The last page is stretched.** Make sure that the whole document is
  inside `flush-bottom`, so that it can put its ragged fill at the end.
## Development

The package lives in its own repository, https://github.com/alexanderkoller/procrustes.

```sh
./scripts/make-release.sh 0.1.0   # builds release/preview/procrustes/0.1.0
./scripts/publish-local.sh        # installs it on this machine
```

`publish-local.sh` installs the release under both `@local` and `@preview`.
tracl and tracoli import `@preview/procrustes:...`, and Typst looks in the
local data directory before downloading, so this lets them use a version
that is not on Typst Universe yet. To submit a release to Typst Universe,
run [typst-publish](https://github.com/alexanderkoller/typst-publish) in this
directory; it takes the package from `release/preview/procrustes/<version>`.

`tests/universe/` checks procrustes with templates from Typst Universe (see
[Tested templates](#tested-templates)); it needs only Typst and Python with
PyMuPDF:

```sh
PYTHON="uv run -q --with pymupdf python" tests/universe/run.sh
```

It tests the installed `@preview/procrustes`, so run `publish-local.sh`
first. More tests use procrustes through the templates of the [tracl
repository](https://github.com/coli-saar/tracl): the regression tests of
tracl (`tests/flushbottom/`) and tracoli (`coli/tests/`), and
`tests/latex-breaks/`, which compares page and column breaks with LaTeX's
`acl.sty` on generated documents.

## License

Apache-2.0.

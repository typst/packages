#import "../class.typ": document-class
#import "../defaults.typ": defaults, merge
#import "../themes.typ": theme-config
#import "defaults.typ": defaults as article-defaults

/// An article with a full-width title/author/abstract block and native columns.
///
/// Defaults to two columns, ordinary page numbering, and no automatic front
/// matter. Set `config: (page: (columns: 1))` for a one-column assignment or
/// article. Figures can span both columns with `scope: "parent", placement: top`.
///
/// ```example
/// #show: article.with(
///   title: [A short article],
///   authors: ((name: "Alex Example", affiliations: (1,)),),
///   affiliations: ("Example Institute",),
///   abstract: [We test a small example.],
/// )
/// = Introduction
/// #lorem(80)
/// ```
///
/// - title (str, content, none): article title, default `none`
/// - authors (dictionary or array): defaults to `()`. One author record may be passed directly,
///   e.g. `authors: (name: "Alex Example")`; multiple authors use an array of
///   records, e.g. `authors: ((name: "Alex Example"), (name: "Sam Example"))`.
///   Each record has a `name` and optional `affiliations`.
/// - affiliations (array of str, content): empty by default, displayed in order. Author records
///   reference them with one-based indices, e.g. `affiliations: (1, 2)`.
/// - abstract (content, none): full-width abstract, default `none`
/// - date (str, content, none): optional date beneath the authors, default `none`
/// - theme (str, none): `neutral` (default), `slate`, `soft-jade`, `soft-slate`,
///   `warm-editorial`, `plum`, or `soft-rose`; explicit `config.colors` wins
/// - body (content): the article
/// - config (dictionary): defaults to `(:)`. Nested overrides merge recursively.
///   Set `page.columns: 1` for one column. The `article` group sets title-size, author-size, affiliation-size, abstract-size, abstract-inset, title-gap, author-gap and body-gap. A nonzero `toc.depth` adds an inline outline using title, depth, indent and below.
///
/// **Template defaults**
/// Defaults to `theme: "neutral"`; `page.columns: 2`; `typography.size: 10pt`, `hyphenate: true`; heading numbering `none`, sizes `12pt`, `10.5pt`, `10pt`, `10pt`; `toc.depth`, `lof.depth`, `lot.depth: 0`; white paper. Article layout fields: title `18pt`, author `11pt`, affiliation `8.5pt`, abstract `9pt`, abstract inset `5%`, title gap `1.2em`, author gap `0.8em`, body gap `2.2em`.
///
/// **Shared fields**
/// Template values above take precedence over the baseline below.
/// The document class styles tables with `tables.font-size` and `tables.inset`.
/// Configure callouts and scientific table captions on their components.
/// Journal metadata settings do not apply here.
/// This template does not generate figure or table lists.
///
/// **`page`**
/// - `paper` (paper name or custom size; `"a4"`): page format.
/// - `margin` (dictionary of edge lengths; 2.5cm on every edge): page margins. Use `top`, `bottom`, `left`, and `right`; two-sided layouts may instead derive inside/outside margins. `x` and `y` are shorthand for horizontal and vertical margins.
/// - `binding` (`none`, `left`, or `right`; `none`): enables two-sided layout and selects the binding edge where supported.
/// - `binding-correction` (length; `0pt`): extra space at the binding edge.
/// - `headers` (bool; `false`): enables the template's running header where implemented.
/// - `columns` (positive integer; `1`): number of text columns where supported.
/// - `column-gutter` (length; `5mm`): gap between columns.
///
/// **`typography`**
/// - `font` (font name; `"Libertinus Serif"`): body text typeface.
/// - `heading-font` (font name or `auto`; `auto`): heading typeface. `auto` uses the body font. Heading sizes still come from `headings`.
/// - `math-font` (font name or `auto`; `auto`): math typeface. `auto` leaves math font selection to Typst.
/// - `math-scale` (positive number; `1`): size factor for math content, for example `1.08` next to a body font with a larger x-height. Equation numbers scale with the content.
/// - `mono-font` (font name or `auto`; `auto`): monospace typeface. `auto` leaves raw text in Typst's native style.
/// - `size` (length; `11pt`): body text size.
/// - `line-spacing` (positive number or `none`; `none`): optional baseline to baseline distance as a multiple of body size, for example `1.25`. Satz uses the selected font's metrics to calculate leading. When set, it overrides `leading`.
/// - `leading` (length; `0.65em`): Typst's gap between adjacent line boxes. This is a direct length, not a baseline-distance multiplier.
/// - `list-spacing` (non-negative number; `0.5`): additional gap between list items as a fraction of the calculated body baseline distance. Zero adds no extra gap. The baseline follows `line-spacing` when set, or the selected font metrics and `leading` otherwise.
/// - `paragraph-spacing` (length or `auto`; `1.2em`): vertical gap between paragraphs. `auto` uses one leading, which keeps the baseline grid when `line-spacing` is set. An explicit value below the leading makes consecutive paragraphs overlap.
/// - `first-line-indent` (bool; `false`): use a one-em indent in consecutive paragraphs (`11pt` at an `11pt` text size). The first paragraph and paragraphs directly after headings or other blocks start flush left. The indent leaves line and paragraph spacing unchanged.
/// - `hyphenate` (bool; `false`): automatic word hyphenation in body text.
/// - `justify` (bool; `true`): justify body paragraphs where supported.
///
/// **`headings`**
/// - `numbering` (Typst numbering pattern/function or `none`; `"1.1"`): numbering for native headings.
/// - `hyphenate` (bool; `false`): allow line breaks by hyphenation in headings.
/// - `h1-pagebreak` (bool; `false`): start level-one headings on a new page where supported.
/// - `spacing` (`"koma"` or `"native"`; `"koma"`): `"koma"` derives heading gaps from KOMA-style baseline skips and font metrics; `"native"` keeps Typst's native spacing policy.
/// - `h1-size` … `h4-size` (lengths; `14pt`, `12pt`, `11pt`, `11pt`): text size for heading levels one through four.
/// - `h1-above` … `h4-above` (`auto` or length; `auto`): gap before each level. `auto` follows the selected spacing policy.
/// - `h1-below` … `h4-below` (`auto` or length; `auto`): gap after each level. An explicit length overrides the template's automatic value.
///
/// **`decorative`**
/// - `header-size` (length; `9pt`): running-header text size.
///
/// **`page-footer`**
/// - `format` (Typst numbering pattern/function; `"1"`): page-number format.
/// - `size` (length; `10pt`): page-number text size.
/// - `weight` (Typst font weight; `"regular"`): page-number text weight.
///
/// **`line-numbers`**
/// - `enabled` (bool; `false`): show line numbers in templates that support draft line numbering.
/// - `format` (Typst numbering pattern; `"1"`): line-number format.
/// - `scope` (`"document"` or `"page"`; `"document"`): keep numbering continuous across pages or restart on each page.
/// - `size` (length; `8pt`): line-number text size.
/// - `color` (color; `#64748B`): line-number color.
/// - `clearance` (`auto` or length; `auto`): gap between numbers and body text.
///
/// **`links`**
/// - `color` (color; `#0563C1`): color of internal references.
/// - `url-color` (color; `#0563C1`): color of external URLs.
///
/// **`tables`**
/// - `inset` (length or dictionary; `(x: 8pt, y: 4pt)`): cell padding. A dictionary can set horizontal and vertical padding independently.
/// - `font-size` (length; `10pt`): text size in shared styled tables.
///
/// **`figures`**
/// - `placement` (`auto`, `none`, or vertical alignment; `none`): native placement policy for figures, including tables represented as figures. `none` keeps them in source order; `auto` lets Typst place them at a suitable page edge. Templates may override this baseline.
///
/// **`captions`**
/// - `size` (length; `10pt`): caption text size.
/// - `weight` (Typst font weight; `"regular"`): caption text weight.
/// - `alignment` (Typst alignment; `left`): caption alignment when not hanging.
/// - `label-weight` (Typst font weight; `"regular"`): weight of the caption label, independently of the rest of the caption.
/// - `hanging` (boolean; `true`): put the label in its own column so wrapped lines align with the caption text. Set to `false` for inline labels.
///
/// **`bibliography`**
/// - `style` (CSL style name; `"apa"`): citation style where bibliography support is enabled.
///
/// **`colors`**
/// - `bg-paper` (color; `white`): page or paper background.
/// - `bg-subtle` (color; `white`): subtle surface/background color.
/// - `brand-primary` (color; `black`): primary brand and heading accent.
/// - `brand-accent` (color; `black`): secondary accent.
/// - `text-main` (color; `black`): primary body text.
/// - `text-muted` (color; `black`): secondary or muted text.
#let article(title: none, authors: (), affiliations: (), abstract: none, date: none, config: (:), theme: "neutral", body) = {
  let authors = if type(authors) == dictionary { (authors,) } else { authors }
  assert(type(authors) == array, message: "article authors must be a record or an array of records.")
  assert(type(affiliations) == array, message: "article affiliations must be an array of strings or content.")
  for (index, affiliation) in affiliations.enumerate() {
    assert(type(affiliation) == str or type(affiliation) == content,
      message: "Article affiliation " + str(index + 1) + " must be a string or content.")
  }
  for (author-index, author) in authors.enumerate() {
    assert(type(author) == dictionary,
      message: "Article author " + str(author-index + 1) + " must be a dictionary with a name field.")
    assert("name" in author and (type(author.name) == str or type(author.name) == content),
      message: "Article author " + str(author-index + 1) + " must have a string or content `name`.")
    let author-affiliations = author.at("affiliations", default: ())
    assert(type(author-affiliations) == array,
      message: "Article author affiliations must be an array of one-based affiliation indices.")
    for index in author-affiliations {
      assert(type(index) == int and index >= 1 and index <= affiliations.len(),
        message: "Author affiliation indices must refer to an entry in affiliations.")
    }
  }
  let config = theme-config(theme, config: config)
  let c = merge(merge(defaults, article-defaults), config)
  let front = [
    #set par(justify: false, first-line-indent: 0pt, spacing: 0.5em)
    #align(center)[
      #set text(hyphenate: false)
      #if title != none { block(below: c.article.title-gap, text(size: c.article.title-size, weight: "bold", title)) }
      #if authors.len() > 0 {
        block(below: c.article.at("author-gap", default: 0.8em), text(size: c.article.author-size,
          authors.map(author => [
            #author.name#if author.at("affiliations", default: ()) != () {
              super(author.affiliations.map(str).join(","))
            }
          ]).join(h(1em))))
      }
      #for (index, affiliation) in affiliations.enumerate() {
        block(above: 0.35em, text(size: c.article.affiliation-size)[#super(str(index + 1)) #affiliation])
      }
      #if date != none { block(above: 0.6em, date) }
    ]
    #if abstract != none {
      block(above: c.article.title-gap, inset: (x: c.article.abstract-inset))[
        #set text(size: c.article.abstract-size)
        #set par(justify: true)
        #align(center, text(size: 1.1em, weight: "bold")[Abstract])
        #v(0.5em, weak: true)
        #abstract
      ]
    }
  ]
  document-class(
    kind: "article",
    // Article outlines are inline, rather than report front matter/counter reset.
    config: merge(c, (toc: (depth: 0))),
    footer: context align(center, text(
      size: c.page-footer.size,
      weight: c.page-footer.weight,
      fill: c.colors.brand-primary,
      counter(page).display(c.page-footer.format),
    )),
    [
      #set page(numbering: "1")
      #if title != none or authors.len() > 0 or affiliations.len() > 0 or abstract != none or date != none {
        if c.page.columns > 1 {
          place(top + center, scope: "parent", float: true, clearance: c.article.body-gap, block(width: 100%, front))
        } else {
          block(width: 100%, below: c.article.body-gap, front)
        }
      }
      #if c.toc.depth != 0 {
        outline(title: c.toc.title, depth: c.toc.depth, indent: c.toc.indent)
        v(c.toc.below)
      }
      #body
    ],
  )
}

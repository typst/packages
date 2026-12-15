#import "../class.typ": document-class
#import "../defaults.typ": defaults as root-defaults, merge
#import "defaults.typ": defaults as nwo-defaults
#import "profiles.typ": nwo-profile

/// Format the hierarchical section numbers used by supported NWO forms.
///
/// The form pattern alternates decimal and alphabetic parts: `form-number(2)`
/// returns `2`, `form-number(2, 1)` returns `2a.`,
/// `form-number(2, 1, 3)` returns `2a1.`, and a fourth part returns `2a1a.`.
/// The NWO template passes this function to `headings.numbering`; users do not
/// normally need to call it directly.
///
/// - ..parts (integers): nested section numbers; the NWO template supplies up
///   to four positive values
/// -> str: formatted NWO section number
#let form-number(..parts) = {
  let n = parts.pos()
  let result = str(n.first())
  if n.len() > 1 { result += numbering("a", n.at(1)) }
  if n.len() > 2 { result += str(n.at(2)) }
  if n.len() > 3 { result += numbering("a", n.at(3)) }
  result + if n.len() > 1 { "." } else { "" }
}

/// NWO Talent Programme application layout using an explicit checked profile.
///
/// Ordinary headings continue to work. There is no cover, contents, or page
/// counter reset. Pages have a stable current/total header from page 1. This is
/// a source-checked authoring aid, not universal submission certification.
///
/// ```example
/// #show: nwo-proposal.with(
///   scheme: "veni",
///   domain: "science",
///   stage: "pre",
///   applicant: [Alex Example],
///   title: [Example research idea],
/// )
/// = Research idea
/// #nwo-text("research-idea", "A short plain-text response.")
/// ```
///
/// - scheme (str): `"veni"` (default), `"vidi"`, or `"vici"`
/// - domain (str): `"science"` (default), `"ssh"`, `"aes"`, or `"zonmw"`
/// - stage (str): `"pre"` (default) or `"full"`. In 2026, only Vici full
///   proposals are represented; other full-proposal forms fail explicitly
/// - year (int): source-checked form year; must be 2026
/// - applicant (content, str): applicant block; defaults to empty
/// - title (content, str): proposal title; defaults to empty
/// - body (content): the application sections
/// - config (dictionary): defaults to `(:)`. Nested overrides merge recursively.
///   NWO supports page.header-ascent. Profile typography varies with the selected scheme and stage; explicit config overrides profile values.
///
/// **Template defaults**
/// Only source-checked 2026 profiles; A4 with `25mm` margins; Arial, 9.5pt pre-proposal or 10pt Vici full form; no contents/lists; black text/links. Form profile controls remaining typography and page budget.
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
#let nwo-proposal(
  scheme: "veni", domain: "science", stage: "pre", year: 2026,
  applicant: [], title: [], config: (:), body,
) = {
  let profile = nwo-profile(scheme: scheme, domain: domain, stage: stage, year: year)
  let sized = (
    typography: (size: profile.size), tables: (font-size: profile.size),
    captions: (size: profile.size),
    headings: (numbering: form-number, h1-size: 14pt, h2-size: 12pt, h3-size: 11pt, h4-size: profile.size),
  )
  let c = merge(merge(merge(root-defaults, nwo-defaults), sized), config)
  let furniture = context {
    text(size: 8pt, fill: black)[
      NWO · #upper(scheme) #year · #if stage == "pre" [Pre-proposal] else [Full proposal]
      #h(1fr) Page #here().page() / #counter(page).final().first()
    ]
  }
  document-class(kind: "proposal", config: c, header: furniture)[
    #set text(lang: "en")
    #set page(numbering: none, footer: none)
    #show heading: set heading(bookmarked: false)
    #state("satz-nwo-profile").update(profile)
    #counter("satz-nwo-output").update(0)
    #state("satz-nwo-page-height").update(297mm - c.page.margin.top - c.page.margin.bottom)
    #align(left)[
      #text(size: 16pt, weight: "bold", fill: c.colors.brand-primary)[NWO Talent Programme – #upper(scheme)]
      #parbreak()
      #text(weight: "bold")[Grant application #if stage == "pre" [pre-proposal] else [full proposal] form #year]
      #parbreak()
      #profile.domain-name
      #if applicant != [] { parbreak(); applicant }
      #if title != [] { parbreak(); strong(title) }
    ]
    #body
    #context {
      assert(query(<satz-nwo-key-output>).len() <= 10, message: "NWO allows at most ten key output items.")
    }
  ]
}

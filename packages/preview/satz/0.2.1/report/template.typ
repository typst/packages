// Report template — thin wrapper around the unified satz class.

#import "../class.typ": document-class
#import "../defaults.typ": merge
#import "../themes.typ": theme-config
#import "defaults.typ": defaults as report-defaults

/// A report with numbered headings and page numbers.
///
/// Start with `#show: report.with()`. Add settings only as you need them.
/// This example adds a contents page and changes the body size:
///
/// ```example
/// #show: report.with(config: (
///   toc: (depth: 2),
///   typography: (size: 12pt),
/// ))
/// = Introduction
/// Write your first paragraph here.
/// ```
///
/// - body (content): your text
/// - theme (str, none): palette applied before `config`, so explicit `config.colors`
///   values take precedence. Choices: `neutral` (default), `slate`, `soft-jade`,
///   `soft-slate`, `warm-editorial`, `plum`, `soft-rose`; `none` skips the
///   named palette.
/// - config (dictionary): defaults to `(:)`. Nested overrides merge recursively.
///   For a contents page with two levels use `config: (toc: (depth: 2))`. Bound pages need `page.headers: true` for running titles.
///
/// **Template defaults**
/// Defaults to `theme: "neutral"`, `figures.placement: auto`, and `toc.depth`, `lof.depth`, `lot.depth: 0` (no automatic lists); set a depth to `none` to enable that list. Other appearance defaults come from the shared document class. Set `figures.placement: none` to keep figures in source order. `theme: none` skips a named palette and uses shared defaults.
///
/// **Shared fields**
/// Template values above take precedence over the baseline below.
/// The document class styles tables with `tables.font-size` and `tables.inset`.
/// Configure callouts and scientific table captions on their components.
/// Journal metadata settings do not apply here.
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
/// **`toc`**
/// - `depth` (`none` or non-negative integer; `none`): included heading depth. In report/thesis documents, `0` disables the automatic contents.
/// - `title` (content or `none`; `[Table of Contents]`): title above the list; `none` omits it.
/// - `indent` (`auto` or length; `auto`): indentation of nested entries.
/// - `entry-size` (length; `10pt`): entry text size.
/// - `leading` (length; `0.65em`): line gap in wrapped entries.
/// - `entry-above` (length; `0.65em`): gap between ordinary entries.
/// - `main-entry-above` (length; `1.25em`): extra gap before main-section entries.
/// - `title-below` (length; `1.5em`): gap between title and first entry.
/// - `below` (length; `2em`): gap after the contents.
///
/// **`lof`, `lot`**
/// Both groups use the same fields and meanings as `toc`, with these defaults: `depth: none` (automatic depth), `title: [List of Figures]` or `[List of Tables]`, `indent: auto`, `entry-size: 10pt`, `leading: 0.65em`, `entry-above: 0.85em`, `title-below: 1.5em`, and `below: 2em`.
/// - `compact` (bool; `false`): when true, show only the figure/table label and page number, omitting caption text.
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
#let report(body, config: (:), theme: report-defaults.theme) = {
  let config = merge(report-defaults, config)
  document-class(kind: "report", config: theme-config(theme, config: config), body)
}

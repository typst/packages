# Scholia

Fill-in study notes for STEM: read one layer, *fill* the other. Theorem **knots**,
intuition **notes**, margin **threads**, and `fillin` blanks, in light or dark.

![Scholia, in light and dark](gallery/preview.png)

Most notes are read-only and forgotten by the next page. Scholia typesets the
*active* layer too: statements and intuition to take in, blanks and proof-skeletons
to work out. The source is your answer key.

> Start a new notebook with `typst init @preview/scholia:0.2.0`, or import the library:

## Use

```typ
#import "@preview/scholia:0.2.0": *

// options: theme · prose · layout · margin · header · fonts
#show: scholia

#cover("Title", subtitle: "subtitle", author: "Your Name", date: "2026")

= First course

#note[The big idea, in your own words. The passive layer.]

#definition[a name][State the object, leave a clause blank: #fillin(width: 3cm).] <def:thing>

#theorem[attribution][State the result, then refer back to @def:thing.] <thm:main>
#proof[Skeleton: (i) … (ii) … #TODO[the step that makes it work]]

#yourturn[Restage it as your own computation. #workspace(n: 3)]
```

Knots are built on [`@preview/frame-it`](https://typst.app/universe/package/frame-it):
each is a `figure`, so they get **native `@label` cross-references** and shared,
section-tied numbering for free. The title is the first argument, the body the
last: `#theorem[title][body]` (omit the title with `#theorem[body]`). An optional
middle slot is a small **tag** (a source or claim-ID, styled by `label-it`):
`#theorem[title][GSM 211, Thm 2.16][body]`.

Compile [`examples/example.typ`](examples/example.typ) to see every device in one
mini-chapter. It defaults to the light `notes` theme; uncomment the `theme: "dark"`
or `prose: "book"` line at the top to see the other modes. Focused regression
examples cover specific features:

- [`examples/inline-frac-table.typ`](examples/inline-frac-table.typ): inline-fraction line bounds, display math preservation, and non-justified table typography.
- [`examples/font-theming.typ`](examples/font-theming.typ): full `fonts:` propagation via `active-fonts` state across every component.
- [`examples/runin-headings.typ`](examples/runin-headings.typ): true run-in level-2 and level-3 headings, outline/numbering preservation, and standalone fallbacks before non-paragraph blocks.
- [`examples/workbook-wide.typ`](examples/workbook-wide.typ): wide/workbook layout preset, custom running headers, `answer`/`solution` aliases, and wide-mode `sidenote`/`recall` fallback.

## The toolkit

| you want… | you write… |
|---|---|
| the cover | `cover(title, subtitle: …, author: …, date: …, kicker: …)` |
| a result (blue) | `theorem[t][b]` · `lemma` · `proposition` · `corollary` · `conjecture` · `claim` |
| a definition (teal) | `definition[t][b]` · `axiom` · `assumption` · `notation` |
| an example / remark (amber / plain) | `example[t][b]` · `remark[b]` |
| cross-reference a knot | label with `<thm:x>`, refer with `@thm:x` (native) |
| a source / claim-ID tag | a middle slot `theorem[t][tag][b]`, or `label-it[…]` inline |
| the intuition voice | `note[…]` · `whisper[…]` · `keyword[…]` |
| a blank to fill | `fillin(width: 2.2cm)` |
| a proof gap | `TODO[the missing step]` |
| a do-it-yourself / answer box | `yourturn[…]` · `answer[…]` · `solution[…]` + `workspace(n: 3)` |
| a margin note | `sidenote[…]` · `recall[…]` (the `?` preset; degrades to aside in wide layout) |

## Options (`#show: scholia.with(…)`)

| option | values | effect |
|---|---|---|
| `theme` | `"light"` (default) · `"dark"` | swaps the whole colour card: page, text, knots, accents (dark = slate) |
| `prose` | `"notes"` (default) · `"book"` | notes = no indent + paragraph spacing; book = first-line indent + tight |
| `paper` | `"a4"` (default) · `"us-letter"` · … | page size |
| `layout` | `"marginalia"` (default) · `"wide"` / `"workbook"` | `"marginalia"` reserves the right margin column; `"wide"` / `"workbook"` disables it for symmetric full-width pages |
| `margin` | `auto` (default) · Typst page margin | overrides page margins in `"wide"` / `"workbook"` mode (default `(x: 2cm, top: 2.2cm, bottom: 2.2cm)`) |
| `header` | `auto` (default) · `none` · content, string, or `(palette, fonts) => content` | `auto` preserves any outer `#set page(header: …)`; `none` suppresses headers; custom values render a theme-aware running header above a subtle hairline (always hidden on `cover` pages) |
| `fonts` | dict overriding `default-fonts` | e.g. `(heading: ("Gill Sans",), body: (name: "Georgia", covers: "latin-in-cjk"))`; propagates via state to every component |

By default, Scholia expands line bounds (`top-edge: "bounds"`, `bottom-edge: "bounds"`)
on inline equations that contain stacked fractions so adjacent lines do not overlap,
while leaving display equations and custom `text` edge overrides intact. Tables also
disable paragraph justification (`show table: set par(justify: false)`) so narrow cells
stay ragged-right instead of stretching; override locally or globally with
`#show table: set par(justify: true)`.

Level-2 (`==`) and level-3 (`===`) headings are true run-in headings that flow inline
into an immediately following paragraph (avoiding duplicate trailing punctuation when
the heading already ends with `.`, `?`, `!`, `:`, `;`, or `…`, including inside inline
code), while keeping full numbering, native `@label` cross-references, `heading.offset`
handling, and `outline()` visibility. When followed by a non-paragraph block (another
heading, list, enumeration, table, figure, theorem knot, callout, block quote, display
equation, or raw block), they automatically fall back to standalone sticky block
headings. Downstream `#show heading.where(level: 2)` / `level: 3` rules consistently
take priority over Scholia's default run-in rules.

For workbook scaffolds, `answer[…]` and `solution[…]` are provided as thin semantic
aliases over `yourturn(body, title: …)`. They reuse the exact active-layer amber box
and theme font/colour state (no extra visual box or palette slot) while giving each
prompt its own label (`Answer.` / `Solution.`), and downstream files can still shadow
them locally with zero warnings.

| Light | Dark |
|:---:|:---:|
| ![Cover, light theme](gallery/cover-light.png) | ![Cover, dark theme](gallery/cover-dark.png) |

## Fonts

Every role is a **fallback list (the nice face first, an embedded face last)** so
output never breaks and degrades gracefully when a font is missing:

| role | default list |
|---|---|
| body | `("STIX Two Text", "Libertinus Serif")` |
| math | `("STIX Two Math", "New Computer Modern Math")` |
| heading | `("Optima", "Libertinus Serif")` |
| sans (intuition voice) | `("Avenir Next", "Libertinus Serif")` |
| mono | `("Menlo", "DejaVu Sans Mono")` |

A Typst package cannot ship fonts, so the universal baseline is Typst's four
embedded faces (Libertinus Serif, New Computer Modern + Math, DejaVu Sans Mono).
For the intended look install **STIX Two** (Text + Math, free/OFL); on macOS, Optima
and Avenir Next are already present. Override any role via `fonts:` (font strings,
Typst font descriptor dicts `(name: …, covers: …)`, or arrays of them; propagated
through `active-fonts` state to body, math, headings, cover, footer, header, `note`,
`whisper`, `sidenote`, `recall`, `TODO`, `knot-style`, `label-it`, `proof`,
`block-head`, `trigger`, `yourturn`, `answer`, and `solution`), or retune the
defaults in [`src/fonts.typ`](src/fonts.typ).

## Internals

`src/` is modular: [`colors.typ`](src/colors.typ) (palettes + theme state) ·
[`fonts.typ`](src/fonts.typ) · [`visual.typ`](src/visual.typ) ·
[`theorems.typ`](src/theorems.typ) (frame-it knots) ·
[`lib.typ`](src/lib.typ) (pedagogy, margins, cover, wrapper).

## License & credits

MIT © Eric Yang. An independent Typst reimplementation, inspired by the design of the
[loom-notes](https://github.com/Polaris-Aeterna/loom-notes) XeLaTeX project (no source
code reused). Example notes restate cited results for educational use; the mathematics
belongs to its authors.

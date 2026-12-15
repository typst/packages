# sci-brain-slides

Scientific presentation slides for Typst, built on [Touying](https://typst.app/universe/package/touying/).
Five color themes, nine reusable layouts, and components for figures, equations,
tables, and conclusions. Extracted from the
[sci-brain](https://github.com/QuantumBFS/sci-brain) `write-slides` skill.

![Six slides showing a cover, two-column explanation, equation, figure with commentary, comparison, and focus statement](docs/preview.png)

[Starter PDF](docs/starter.pdf) · [Full gallery PDF](docs/gallery.pdf) ·
[Layout guide](docs/layout-patterns.md) · [Style tokens](docs/style-tokens.md)

## Get started

Install Typst 0.14.0 or newer and [DejaVu Sans](https://dejavu-fonts.github.io/).
On Debian or Ubuntu, install `fonts-dejavu-core`; on macOS, run
`brew install --cask font-dejavu` or pass an installed system sans font such as
`--input font="Avenir Next"`. Math and monospace fonts are bundled with Typst.

```sh
typst init @preview/sci-brain-slides:0.2.0 my-talk
cd my-talk
typst compile main.typ
```

To try a theme or larger text, compile with
`--input theme=dark --input text-size=22`.

## Write a talk

```typst
#import "@preview/sci-brain-slides:0.2.0": *

#let deck = setup(theme: "academic", text-size: 22pt)
#let (twocol,) = deck.layouts
#show: deck.theme.with(
  config-info(title: [Measuring a noisy signal], author: [Your name]),
)
#title-slide()

== What does averaging change?
#twocol([
  *One measurement*
  $ x_i = mu + epsilon_i $
  The signal plus a random error.
], [
  *Many independent measurements*
  $ "SE"(hat(mu)) = sigma / sqrt(N) $
  Uncertainty falls as the sample count grows.
])

#focus-slide[Check the noise before collecting more samples.]
```

`==` starts a content slide. `=` introduces a section divider. `#pause` reveals
more content on another PDF page, retaining the slide number. `#focus-slide[...]`
creates a full-color statement with no running header or footer.

Use [the starter source](template/main.typ) as a complete talk and
[the gallery source](gallery.typ) for individual examples. Bind only the names
you use from `deck.layouts` and `deck.gadgets`.

## Choose a layout

| Layout | Use |
|---|---|
| `spread` | Wide figure beside a narrower interpretation column |
| `twocol` | Two equal columns for a comparison |
| `threecol` | Three parallel concepts |
| `hero` | One centered equation or statement |
| `band` | One row of equal-width items |
| `cards` | A grid of related cards |
| `card` | A single bordered panel |
| `punch` | A quantity emphasized within a statement |
| `centered_figure` | A visual with a caption |

The starter uses `twocol`, `hero`, `spread`, and `cards`, then closes with a
focus slide. The [gallery](docs/gallery.pdf) demonstrates every layout and
component; the layout examples begin on page 10.

Figure frames, compact domain callouts, prose comparison tables, semantic links,
co-author avatars and chips, slide-bottom takeaways, pure-Typst stacked bars,
QR link cards, statistics, theorem and proof boxes, conclusion components, and
optional dialogue bubbles via `chat-gadgets` are documented in the
[layout guide](docs/layout-patterns.md).
Pass ready-made image content, such as `image("figure.svg")`, to image helpers
so paths resolve in your talk's directory.

## Themes and text size

| Theme | Appearance |
|---|---|
| `academic` | Indigo and lavender on white |
| `dark` | Light text and gold accents on slate |
| `minimal` | Black on white |
| `vibrant` | Metropolis frame with teal title bars and magenta accents |
| `brand` | Colors derived from a primary color |

`vibrant` uses the original Metropolis appearance: white headings on full-width
teal bars, vertically centered content, and a slide-count/progress footer.
Its cover uses a teal divider; section slides use a progress rule. The other
themes retain the shared thin-rule header. Version 0.2.0 restores this
Metropolis frame; v0.1.0 used the thin-rule header for `vibrant`.

```typst no-run
#let deck = setup(theme: "brand", primary: rgb("#aa1e2b"), font: fonts.macos,
  text-size: 22pt, sizes: (xlarge: 36pt, caption: 16pt, chrome: 12pt))
#show: deck.theme.with(lang: "en",
  config-info(title: [My talk]))
```

The default body text is 20 pt in `"DejaVu Sans"`. Pass `font` to `setup(...)` or
use `fonts.linux`, `fonts.macos`, or `fonts.cjk_macos`; `deck.theme.with(font: ...)`
can still override it per show rule. `text-size` scales the typography; `sizes`
overrides individual tokens afterward. Available tokens are `xlarge`, `large`,
`normal`, `caption`, and `chrome`. Values must be positive absolute lengths.
Use `deck.sizes` for custom text and `deck.palette` for custom colors.

Fixed figure dimensions do not scale with the text. Metropolis margins in
`vibrant` follow body size; the other themes use fixed margins. The starter
fits at 20, 22, and 24 pt in all five themes. The template never shrinks content
automatically. Recompile and inspect the PDF after changing text, fonts, or
page dimensions; shorten or split an overfull slide.

The default footer shows only a slide number in four themes. `vibrant` shows
current/total slide numbers and a progress bar. Use `footer: [...]` for repeated
footer text and `footer-progress: true` or `false` to control the progress bar.
Labels preserve the capitalization you write. See [style tokens](docs/style-tokens.md)
for page geometry, palette fields, and typography defaults.

## Development

Python 3.11 or newer is needed only for the checks:

```sh
python3 tests/check.py
python3 tests/check.py --typst /path/to/another/typst --font-path /path/to/fonts --output /tmp/slides-check
git diff --check
```

The checks initialize a fresh project, compile every theme, verify the starter
at three text sizes, and exercise invalid inputs, custom colors, font configuration,
local images, long titles, reveal timing, dialogue bubbles, and optional diagrams.
When `DejaVu Sans` is absent from system fonts on macOS, `tests/check.py` searches
local font directories or accepts `--font-path`. Generated PDFs go into
`previews/`. CI runs the same checks on Typst 0.14.0 and 0.15.1.

Core slides use Touying 0.7.4. Optional diagram helpers load CeTZ 0.5.2;
annotation helpers load pinit 0.2.2. All dependency versions are pinned.

See the [changelog](CHANGELOG.md) for releases. Bug reports should include a
minimal `.typ` example, Typst version, and the theme and text size used.

## License

[MIT](LICENSE). The initial components came from sci-brain's `write-slides/zoo`
library. Touying is distributed under its own license. Sample values are
analytical examples; all sample graphics are drawn from source in this repository.

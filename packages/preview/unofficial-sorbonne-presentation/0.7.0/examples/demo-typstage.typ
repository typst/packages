// The typstage-engine counterpart of demo.typ.
//
// demo.typ is the manual for the presentate-based themes (lib.typ); this is
// the manual for the typstage-based Example theme (lib-typstage.typ). It is
// deliberately *not* a translation of demo.typ slide for slide: features
// that engine does not have are gone rather than faked, and the features
// typstage brings of its own -- animations above all -- have a section here
// that demo.typ has no equivalent of.
//
//   typst compile --root .. demo-typstage.typ demo-typstage.pdf
//   typst compile --root .. --features html --format html \
//         demo-typstage.typ demo-typstage.html
//
// See compile.sh for the four variants (16:9 / 4:3, PDF / HTML).

#import "../lib-typstage.typ": *

#let is-dark = sys.inputs.at("dark", default: "false") == "true"
#let aspect = sys.inputs.at("aspect", default: "16-9")

#show: sorbonne-typstage-template.with(
  title: [(Unofficial) Example Template: typstage Edition],
  subtitle: [The same theme, on a second engine],
  author: [David Hajage],
  affiliation: [Example University],
  short-title: [typstage edition],
  short-author: [D. Hajage],
  faculty: "univ",
  dark-mode: is-dark,
  aspect-ratio: aspect,
  // One structural level: `=` is a section, `==` is a slide. This is the
  // typstage spelling of demo.typ's own `mapping: (section: 1)`.
  // slide-level: 2 below means every slide-break() in this file needs
  // depth: 2 -- bound once here instead of repeated at each call site; see
  // "Manual slide breaks" for the plain, unbound form.
  slide-level: 2,
  // Left at typstage's own default (`pages: "slide"`, one PDF page per
  // slide, showing only its *final* step -- see the Animations section
  // below). `pages: "step"` -- one page per step, a real storyboard -- is a
  // tempting choice for this particular file, but is not used here: tested,
  // and it does not converge (Typst's own "did not converge" warning) once a
  // deck has any section transition at all -- confirmed on both this file
  // and the much smaller tests/typstage/example.typ. The instability traces
  // to this theme's heading bridge (sorbonne-section, src/typstage/core.typ,
  // the `place(hide(heading(...)))` it inserts on every section-transition
  // render), not to typstage itself or to deck size. Left as a known
  // limitation rather than worked around here.
  pages: "slide",
)

// Bound once, matching slide-level: 2 above, so every slide-break() call
// later in this file needs no depth: of its own. See make-slide-break's own
// doc comment (src/typstage/core.typ) and the "Manual slide breaks" slide.
#let slide-break = make-slide-break(2)

// ==========================================
= How to use this Demo
// ==========================================

== Compiling this Gallery

This file (`demo-typstage.typ`) is a living manual. Unlike `demo.typ` it
targets a single theme, so the only `--input` flags are the mode and the
aspect ratio --- but it has a second output format that `demo.typ` has not:

```bash
# PDF, 16:9, light (the defaults)
typst compile --root .. demo-typstage.typ demo-typstage.pdf

# PDF, 4:3, dark
typst compile --root .. demo-typstage.typ \
  --input aspect=4-3 --input dark=true demo-typstage-4-3-dark.pdf

# HTML: this is what typstage is for -- the slides animate in a browser
typst compile --root .. --features html --format html \
  demo-typstage.typ demo-typstage.html
```

== Current settings used to generate this file

#highlight-box(title: "Engine", fill-mode: "fill")[typstage (`lib-typstage.typ`)]
#v(0.4em)
#highlight-box(title: "Mode", fill-mode: "fill", if is-dark [Dark] else [Light])
#v(0.4em)
#highlight-box(title: "Aspect ratio", fill-mode: "fill", raw(aspect))

// ==========================================
= Two engines, one theme
// ==========================================

== Which entry point to import

This package ships two independent entry points. They draw the *same* Example
identity --- literally the same code, in `src/shared/` --- but they sit on
different slide frameworks.

#two-col(
  [
    *`lib.typ`* --- on `presentate`

    - Every theme, PDF only.
    - Animations: `pause`, `uncover`, `only`.
  ],
  [
    *`typstage-themes`* --- on `typstage`

    - Example, Laboratory; PDF *and* HTML.
    - Animations: typstage's own, richer.
  ],
)

#alert-box(title: "One import, not both")[
  Both define `slide`, `pause`… For this one: `#import typstage-themes: *`.
]

== Writing slides: headings, not functions

In `lib.typ` a slide is a call: `#slide(title: "…")[…]`. In typstage a slide
is a *heading*, and `slide-level` says which depth is a slide:

```typ
#show: sorbonne-typstage-template.with(slide-level: 2, ...)

= A section          // draws a section transition slide
== A slide           // draws an ordinary slide, titled "A slide"
Body content here.
```

- Everything above `slide-level` is structure and gets a transition slide.
- Everything at `slide-level` is a slide; its body is the content after it.
- `#slide(...)`, `#section(...)` and `#title-slide(...)` still exist for decks
  that would rather pass slides as arguments.

#alert-box(title: "A common first error")[
  Content placed directly under a *section* heading belongs to no slide, and
  typstage says so rather than guessing. Put it under a `==`.
]

// ==========================================
= Basic Components & Layout
// ==========================================

== Slides & Lists

Slide bodies are ordinary Typst content. Lists and enumerations pick up the
faculty's marker color automatically, the same way they do in `lib.typ`.

+ First item
+ Second item
  - Sub-item
  - Another sub-item

== Text Styles

Three functions to prioritize information --- the same three `lib.typ` offers,
reading their colors from the same faculty palette:

- *Alert*: for #alert[critical] information.
- *Muted*: for #muted[secondary] information.
- *Subtle*: for #subtle[tertiary] information.

== Multi-column Layouts

`two-col`, `three-col` and `grid-2x2` come straight from `src/shared/` --- the
very same functions `lib.typ` exports:

#two-col(
  [*Two-col*: default equal width. #lorem(6)],
  [#lorem(10)],
)
#v(0.4em)
#two-col(
  [*Custom width*: `columns: (1fr, 2fr)`.], [#lorem(10)],
  columns: (1fr, 2fr),
)
#v(0.4em)
#three-col([*Three-col*], [equal width], [distribution])
#v(0.4em)
#grid-2x2([*Grid-2x2*], [Top right], [Bottom left], [Bottom right])

== typstage's own layout helpers

Alongside those, typstage brings layout functions of its own. They are not
Example-specific, but they are available in any deck built on this engine:

#side-by-side(
  [*`side-by-side`* --- like `two-col`, but its default split is
   `(1.25fr, 1fr)` and it aligns on the horizon.],
  [*`tiles`* --- a grid that can reveal its cells one step at a time.],
)

#v(0.4em)

#statement(color: sorbonne-red)[`statement()` centers what matters.]

#v(0.4em)

`fit(body)` scales one block down to the room it has --- for the wide table or
the generated diagram whose size the deck does not control.

== Manual slide breaks

For content too long for one slide, `#slide-break(title, depth: ..)` starts a
continuation --- same idea as presentate's own, but two things are passed in
rather than guessed: typstage consumes a deck's headings while building its
slide list, so by the time a break runs, neither the original title nor the
deck's own `slide-level` (`depth:`, default `3`) is there to recover.

```typ
== A long slide
First part.
#slide-break([A long slide], depth: 2)
Second part, titled "A long slide (cont.)".
```

#alert-box(title: "Not allow-slide-breaks")[
  No automatic version: typstage never splits a slide by itself. For one
  block that is merely too large, `fit()` is the right tool.
]

== Binding depth once

`depth:` can't default to this deck's own `slide-level` --- reading it back
would need `context`, and typstage builds its slide list by walking the
document *before* layout, where `context` is invisible (see `slide-break`'s
own doc comment for the confirmed failure). `make-slide-break(depth)` still
saves the repetition, bound once right after `slide-level: 2`:

```typ
#show: sorbonne-typstage-template.with(slide-level: 2, ...)
#let slide-break = make-slide-break(2)
// every #slide-break(title) from here on needs no depth: of its own
```

#alert-box(title: "This file uses it")[
  The `#slide-break([The fix, live])` three slides from here has no `depth:`
  --- it is already using the bound version above.
]

== When a slide is too full

The slide stays whole, but typstage (not this theme) shows it differently:

- *HTML*: the view pans down to follow the content; the title stays put.
- *PDF*: the _whole_ slide --- logo, title, footer --- is scaled down to fit
  the page, so its side margins widen. A small line underneath says so:
  "canvas 1 × 1.3 slides, panned in the talk".

This cannot be turned off, but it can be detected. This command fails and
lists the slides concerned:

```sh
typst compile --input typstage-overflow=error deck.typ
```

To avoid it: shorten, use `fit()`, or split with `slide-break()`.

== The problem, live

#muted[No `slide-break()` on this slide --- it is too full, so the PDF shrinks it.]

In `lib.typ` a slide is a call: `#slide(title: "…")[…]`. In typstage a slide
is a *heading*, and `slide-level` says which depth is a slide:

```typ
#show: sorbonne-typstage-template.with(slide-level: 2, ...)

= A section          // draws a section transition slide
== A slide           // draws an ordinary slide, titled "A slide"
Body content here.
```

- Everything above `slide-level` is structure and gets a transition slide.
- Everything at `slide-level` is a slide; its body is the content after it.

The argument notation exists too, for a deck that would rather pass slides as
values than write headings:

```typ
#(
  slide(title: [A slide])[Body content here.],
  slide(title: [Another slide])[More body content.],
)
```

- `#slide(...)`, `#section(...)` and `#title-slide(...)` build the same
  objects the heading notation builds behind the scenes.
- The two notations mix freely in one deck.

#alert-box(title: "A common first error")[
  Content placed directly under a *section* heading belongs to no slide.
]

== The fix, live

In `lib.typ` a slide is a call: `#slide(title: "…")[…]`. In typstage a slide
is a *heading*, and `slide-level` says which depth is a slide:

```typ
#show: sorbonne-typstage-template.with(slide-level: 2, ...)

= A section          // draws a section transition slide
== A slide           // draws an ordinary slide, titled "A slide"
Body content here.
```

- Everything above `slide-level` is structure and gets a transition slide.
- Everything at `slide-level` is a slide; its body is the content after it.

#slide-break([The fix, live])

The argument notation exists too, for a deck that would rather pass slides as
values than write headings:

```typ
#(
  slide(title: [A slide])[Body content here.],
  slide(title: [Another slide])[More body content.],
)
```

- `#slide(...)`, `#section(...)` and `#title-slide(...)` build the same
  objects the heading notation builds behind the scenes.
- The two notations mix freely in one deck.

#alert-box(title: "A common first error")[
  Content placed directly under a *section* heading belongs to no slide.
]

== Dark Mode Support

This engine has the same built-in dark mode as `lib.typ`, with the same
per-faculty formulas.

- *Usage*: `dark-mode: true` in the template configuration.
- *Behavior*: the page, the text, the boxes and the marker color all switch
  together; the marker lightens by a faculty-dependent amount so it keeps its
  contrast against the dark ground.
- *Logos*: the light-on-dark transition logo is used on ordinary slides too,
  since there is no separate dark asset.

// ==========================================
= Boxes & Blocks
// ==========================================

== Institutional Boxes

These five are ported from `lib.typ` and call the same drawing code, so a deck
moved between the two engines keeps exactly the same boxes:

#highlight-box(title: "Highlight Box")[Key points, using the theme color.]
#v(0.4em)
#alert-box(title: "Alert Box", fill-mode: "fill")[Warnings, using the alert color.]
#v(0.4em)
#example-box(title: "Example Box", fill-mode: "full")[Examples, using green.]

== Technical Blocks

#algorithm-box(title: "Algorithm Box")[
  + Step 1: initialize
  + Step 2: process
  + Step 3: report
]

#v(0.6em)

#themed-block(title: "Themed Block")[
  Takes the chosen faculty's color automatically --- no `color` parameter.
]

== typstage's own: card and callout

typstage has a box family of its own, which stays available. It is a
*different* family, not a competing spelling of the one above: it reads its
colors from typstage's theme rather than from the faculty palette.

#two-col(
  [
    #card(title: [card], number: 1)[
      A titled surface with a numbered bar.
    ]
  ],
  [
    #callout(title: [callout])[
      A tinted aside, keyed to the theme's accent.
    ]
  ],
)

// ==========================================
= Animations, typstage style
// ==========================================

== The model in one slide

typstage does not have `pause`/`uncover`/`only` in presentate's sense. A slide
has *steps*, and every element says which steps it lives on.

- In *HTML*, each step is a click: the deck really animates.
- In *PDF*, a slide is one page showing only its *final* step --- a flattened
  "where the slide ends up", not every step printed together.
- `pages: "step"` on `sorbonne-typstage-template` prints one page per step
  instead, for a real storyboard --- available, not used in this file.

#alert-box(title: "Reading this in the PDF?")[
  These slides show only their last step here. Open the HTML build to see
  them move.
]

== `#pause`: the short form

The one to reach for when a slide simply unfolds. No step numbers, no
wrapping --- everything after it appears one step later.

```typ
== A slide
First this.
#pause
Then that.
```

#v(0.5em)

First this.
#pause
Then that.
#pause
And finally this.

== `anim()`: say which step

`anim(body, at: …)` is the precise form. `at` is a step selector: `auto` takes
the next free step, `2` means "from step two on", `"3"` that one step alone,
`"2-4"` a range, `(2, 4)` a pair.

#anim[Appears on the next free step (`at: auto`).]
#anim(at: 3)[From step three on (`at: 3`).]
#anim(at: 4, enter: "fade-left")[Entering from the left (`enter: "fade-left"`).]

#v(0.5em)

`enter` plays in reverse when you page back, so a deck stays coherent in both
directions. `exit` concerns only a real departure.

== `after: "dimmed"`: a point that stays

By default an element leaving its range goes and keeps its room. `after:
"dimmed"` leaves it standing at 65% opacity instead, so a point remains
legible after the talk has moved on.

#muted[This is an HTML-only effect --- opacity is a browser thing, so on
paper a "dimmed" element behaves exactly like the default once its range has
passed: not printed. Only the HTML build shows the dimming itself.]

#anim(at: "1-2", after: "dimmed")[This point is made first,]
#anim(at: "2-3", after: "dimmed")[then this one takes over,]
#anim(at: 4)[and this one closes the argument.]

#v(0.5em)

#muted[It needs a range that *ends*, and a step left to be dim on: `at: auto`
and `at: 3` run to the end of the slide, so there is no "after" for the
element to rest in, and typstage says so rather than doing nothing.]

== `stagger()`: a list, one point at a time

The common case gets its own function. Hand it a list and its items are
revealed in order; hand it several blocks and they are revealed in order.

```typ
#stagger[
  - this first
  - then this
]
```

#v(0.4em)

#stagger[
  - The bullet marks belong to the tracked item,
  - so a mark never appears before its point,
  - which is why `stagger` sets them itself.
]

== `stagger(dim: true)`: a walk

The same function with `dim: true` turns the sequence into a walk: the point
being discussed stands out, the ones already made stay legible but muted.
#muted[Same HTML-only muting as `after: "dimmed"` above --- on paper only the
last point prints.]

#stagger(dim: true)[
  - Collect the data,
  - clean it,
  - fit the model,
  - report what it says.
]

== `alternatives()`: one slot, several contents

For the thing that *changes* rather than accumulates. Each variant occupies
the same place, and the slot is as tall as the tallest of them, so nothing
jumps.

#alternatives(
  [A first formulation of the result.],
  [A second, sharper formulation.],
  [The formulation that actually goes in the paper.],
)

#v(0.5em)

#muted[`align:` says where a shorter variant sits inside the shared slot.]

== `morph()`: the same thing, in a new place

Give two pieces the same name and typstage flies one into the other --- across
a step, or across a slide boundary. `alternatives(morph: true, ...)` is the
in-place case: same spot, the glyphs rearranging themselves, which is what a
rewritten formula does.

#alternatives(morph: true,
  $ x^2 + 6 x + 2 = 0 $,
  $ (x + 3)^2 - 7 = 0 $,
  $ x = -3 plus.minus sqrt(7) $,
)

#v(0.4em)

#muted[On paper only the last version is set, same as a plain
`alternatives()`. `morph(name, body, at: …)`, the general form, is what
carries a figure from one *slide* to the next unchanged while everything
around it is replaced --- `stagger(morph: true)` is its shorthand for a whole
sequence.]

== Where the markers are not seen

`#pause` is read at the top level of a slide body. Inside a grid cell, a table
or a figure the content is a field of an element rather than part of the body,
and the marker is not seen there.

#alert-box(title: "The rule")[
  In those places reach for `anim()` instead --- it is a call, not a marker,
  so it works wherever content works.
]

#v(0.5em)

#two-col(
  [#anim(at: 2)[Inside a column: `anim` works,]],
  [#anim(at: 3)[and so does the one beside it.]],
)

== Speaker notes and timing

typstage carries a presenter view in the HTML build, and two functions feed it:

- `#speaker-note[…]` attaches a note to the current slide.
- `#class-clock(8)` says how many minutes the slide is meant to take.

#speaker-note[
  This note is invisible on the slide. Open the HTML build and press `S` to
  see the presenter view it belongs to.
]

Neither prints anything on the slide itself.

// ==========================================
= Citations & References
// ==========================================

== Bibliography

Citations are plain Typst: @smith2023 and @einstein1905 behave exactly as they
do in any other document.

#v(0.5em)

#bibliography("refs.bib", title: none)

// ==========================================
= Template Configuration
// ==========================================

== Hierarchy Control

Where `lib.typ` takes a `mapping` dictionary, this engine takes typstage's own
`slide-level` and derives the mapping from it, following presentate's own
convention of filling the roles from `section` downwards:

- `slide-level: 2` --- `=` is a section, `==` is a slide. *(This deck.)*
- `slide-level: 3` --- `=` section, `==` subsection, `===` slide.
- `slide-level: 4` --- `=` part, `==` section, `===` subsection, `====` slide.

#v(0.4em)

Transition slides and the footer breadcrumb adapt to these roles the same way
they do on the presentate side.

== Theme Configuration Reference (1/2)

#text(size: 0.85em, two-col(
  [
    *Identification & Date*
    - `title`, `short-title`, `subtitle`.
    - `author`, `short-author`, `affiliation`.
    - `date`: defaults to today.

    *Visual Identity*
    - `faculty`: `"univ"` (default), `"sante"`, `"sciences"`, `"lettres"`.
    - `dark-mode`: boolean.
    - `primary-color` / `alert-color`: manual overrides.
    - `logo-slide` / `logo-transition`: image paths or content.
  ],
  [
    *Typography & Geometry*
    - `text-font` / `text-size`: e.g. `"Fira Sans"`, `20pt`.
    - `code-font`: used by `algorithm-box`.
    - `aspect-ratio`: `"16-9"` (default) or `"4-3"`.

    *Structure & Numbering*
    - `slide-level`: typstage's own; see the previous slide.
    - `section-numbering`: typstage's own; `none` keeps this theme's
      part/section numbering.
    - `title-smallcaps`: boolean, for the slide title.
  ],
))

== Theme Configuration Reference (2/2)

*Transitions & Footer*
- `transition-part-layout`: `"centered"` (default) or `"grid"`.
- `transition-section-layout`: `"stack"` (default) or `"grid"`.
- `transition-roadmap-width`: width of the roadmap column (default `60%`).
- `footer-author` / `footer-title`: boolean toggles for the footer.
- `progress`: typstage's own progress indicator.

#v(0.4em)

*Passed straight through to `typstage.presentation`*
- `pages`: `"slide"` (default) or `"step"`.
- `handout`: `true`, or 1--6 slides per printed page.
- `transition`, `transition-duration`, `duration`: how slides and steps move.
- `speaker-view`, `overflow`, `drift`, `assets`.

== What this engine does not have yet

Honest limits, so nothing here is a surprise in front of an audience:

#two-col(
  [
    *No theme but Example, Laboratory* --- AP-HP lives on `lib.typ` only.

    *No annex mode* --- there is no `appendix()` here.

    *No `focus-slide` / `ending-slide`* --- typstage draws its own full-bleed
    slides differently; use `slide(invert: true)` or `#invert`.
  ],
  [
    *No `cite-box`* --- plain Typst citations instead.

    *No `allow-slide-breaks`* --- typstage never splits a slide by
    itself; `slide-break(title)` covers the manual case.

    *No `note()` handout pages* --- `speaker-note` feeds the HTML presenter
    view instead.
  ],
)

== Where to go next

#highlight-box(title: "This package")[
  `README.md` documents both entry points side by side; `demo.typ` is the
  manual for the presentate-based themes.
]

#v(0.5em)

#highlight-box(title: "The engine")[
  Everything in the animation section above is typstage's own. Its manual
  documents the full step model, the presenter view and the HTML runtime.
]

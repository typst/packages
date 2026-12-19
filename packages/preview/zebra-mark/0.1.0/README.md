<p align="center">
  <img src="assets/logo.svg" alt="zebra-mark logo" width="96" />
</p>

<h1 align="center">zebra-mark</h1>

<p align="center">
  <strong>Mark the draft. Keep the page.</strong>
</p>

<p align="center">
  Inline and anchored notes, track changes, four output modes, and margin marks for <a href="https://typst.app">Typst</a>.
</p>

## Features

- **Notes & custom types**: `todo`, `fixed`, `comment`, `note`, and `placeholder` (inline or dashed block), plus `zebra-new-note` for custom note types.
- **Anchored notes (`on:`)**: Tie feedback to a specific span (`#comment(on: [phrase])[feedback]`). Outside `draft` mode, the anchored prose renders untouched.
- **Track changes**: `add`, `del` (inline or `block: true`), `replace`, and `hl`, with optional per-edit `note:` annotations and `tag:` labels.
- **Four output modes**: `draft`, `diff`, `revised`, and `final` — where `revised` preserves identical line breaks and page numbers to `final`.
- **Strict mode**: Set `strict: true` to fail compilation in `revised` or `final` when unresolved marks or dangling mark references remain.
- **Margin overlay**: Rendered in `page.foreground` with automatic single-column (`right`) and multi-column (`nearest`) placement, explicit `left`/`right`/`"outside"`/`"nearest"` options, same-line clustering, and vertical collision avoidance.
- **Outlines, references & export**: Safe in `#outline()` and PDF bookmarks (even inside headings), native `<label>` / `@label` cross-references, built-in `en`/`zh` localization, and `<zebra-mark>` metadata export.

## Quick Start

```typst
#import "@preview/zebra-mark:0.1.0": *

#set page(paper: "a4", margin: 2.5cm)
#show: zebra-init.with(mode: sys.inputs.at("mode", default: "draft"))

= Introduction #todo(by: "alice")[Tighten the title]

Our motivation needs a concrete example. #todo(by: "alice")[add running example] <t-intro>
Consider revisiting #comment(by: "bob", on: [this strong claim])[See @t-intro; cite baseline numbers.].

Latency dropped from #replace(by: "alice", tag: "R1-Q2")[15 ms][11 ms]
#add(by: "alice", tag: "R1-Q2")[with 34% higher throughput].

#placeholder(by: "eve", height: 4cm)[Figure 1: System Architecture]
```

Switch output modes from the CLI without editing the document:

```sh
typst compile main.typ --input mode=revised
typst compile main.typ --input mode=final
```

## Output Modes

| Feature | `draft` | `diff` | `revised` | `final` |
|---|---|---|---|---|
| Notes (`todo`, `comment`, `note`, `fixed`, `placeholder`) | Shown (with `on:`) | Hidden (`on:` kept) | Hidden (`on:` kept) | Hidden (`on:` kept) |
| `add` / `replace` new text | Blue | Blue | Blue | Plain text |
| `del` / `replace` old text | Red strike / block | Red strike / block | Hidden | Hidden |
| `hl` highlight | Highlighted | Highlighted | Highlighted | Plain text |
| Margin layer (`margin: auto`) | Symbols + numbers + tags | Symbols + numbers + tags | `[tag]` pills only | Off |
| Auto summary (`summary: auto`) | On | Off | Off | Off |
| Mark refs (`@label` / `zebra-ref`) | Clickable link | Clickable (changes) / `[hidden mark]` (notes) | `[hidden mark]` (or panics if `strict`) | `[hidden mark]` (or panics if `strict`) |
| `strict: true` check | Off | Off | Blocks unresolved marks & dangling refs | Blocks unresolved marks & dangling refs |
| Layout parity with `final` | — | — | Identical | Baseline |

## API Reference

### Initialization

```typst no-run
#show: zebra-init.with(
  mode: "draft",                       // "draft" | "diff" | "revised" | "final"
  numbering: true,                     // Per-type sequential numbering
  margin: auto,                        // auto | none | left | "left" | right | "right" | "outside" | "nearest"
  sort: "document",                    // "document" | "type" | "author"
  summary: auto,                       // auto | true | false
  filter: auto,                        // auto | none | (types: ..., by: ..., tags: ...)
  lang: auto,                          // auto | "en" | "zh" | dictionary
  strict: false,                       // Fail revised/final on unresolved marks or dangling refs
  strict-types: ("todo", "placeholder"), // none | str | array of type names
  types: (:),                          // Per-type visual overrides (see below)
)
```

> **Setup notes:**
> - Call `#show: zebra-init.with(...)` *after* your template's `#set page(...)` rules so the automatic summary inherits your page settings and `page.foreground` is not overwritten. If your document switches `#set page(...)` mid-document (for example, Roman frontmatter to Arabic mainmatter), pass `summary: false` and place `#zebra-summary()` manually at the end (guarded by `mode == "draft"` if you want `summary: auto` behavior) so the summary keeps your mainmatter page style. `zebra-init` is required for native `@label` mark references, `#outline()` replay suppression, and the margin overlay.
> - `margin: auto` uses the right margin in single-column pages and the nearest margin when `page.columns > 1`. If you use block-level `#columns(2)[...]` instead of `#set page(columns: 2)`, pass `margin: "nearest"`. Passing `margin: "outside"` alternates left/right margins on odd/even pages and respects `page.binding`.
> - If your template sets its own `page.foreground`, pass `margin: none` and invoke `#zebra-margin-layer()` (or `#zebra-margin-layer(margin: "outside")`) inside your foreground block.
> - Place transform-style `#show outline.entry` rules *after* `zebra-init`; if a custom `outline.entry` rule rebuilds the entry from scratch, wrap `it.body()` in `#zebra-suppress(it.body())`.

#### Filtering (`filter:`)

Pass a dictionary with any combination of `"types"`, `"by"`, and `"tags"`. Each key accepts `auto`, `none`, a single string, or an array of strings:

```typst no-run
#show: zebra-init.with(
  filter: (types: ("todo", "replace"), by: "alice", tags: ("R1-Q1", "R1-Q2")),
)
```

#### Customizing Types (`types:`)

Each key in `types:` maps a built-in or custom mark name to a dictionary supporting:
- `color`: primary accent color
- `del-color`: deletion color (for `replace`)
- `fill`: highlight background color (for `hl`)
- `symbol`: icon for margins and summaries as content, `(color) => content`, `none`, or `auto` (built-in icon)

If your template uses dark-background heading banners, override mark colors via `types:` for readable contrast.

```typst no-run
#show: zebra-init.with(
  types: (
    todo: (color: orange.darken(10%), symbol: [!]),
    replace: (color: teal.darken(15%), del-color: maroon),
    hl: (fill: rgb("#bbf7d0")),
  ),
)
```

#### Localization (`lang:`)

`lang: auto` follows `text.lang` (`"zh"` for Chinese, `"en"` otherwise). You can force `"en"` or `"zh"`, or pass a partial dictionary merged onto the active language:

```typst no-run
#show: zebra-init.with(
  lang: (
    summary-title: "Review Notes",
    list-title: "Details",
    col-type: "Kind",
    col-count: "Items",
    total: "Total",
    unassigned: "Unassigned",
    page-prefix: "p. ",
    page-suffix: "",
    dangling-ref: "[hidden mark]",
    figure-label: "Figure",
    kind-labels: (todo: "Task", question: "Question"),
  ),
)
```

### Notes & Custom Types

```typst no-run
#todo(by: none, on: none, tag: none)[body]
#fixed(by: none, on: none, tag: none)[body]
#comment(by: none, on: none, tag: none)[body]
#note(by: none, on: none, tag: none)[body]
#placeholder(by: none, on: none, tag: none, height: none, width: auto, block: false)[body]

#let question = zebra-new-note("question", color: rgb("#6b7280"), symbol: auto)
#question(by: ("alice", "bob"), tag: "R2-Q1")[Move proof to appendix?]
```

- Both `by:` and `tag:` accept `none`, a single string, or an array of strings (e.g., `by: ("alice", "bob")`, `tag: ("R1-Q2", "R2-Q1")`).
- `placeholder` renders inline by default and switches to a dashed block (defaulting to `width: 100%`) whenever `block: true`, `height != none`, or `width != auto`.
- `zebra-new-note(kind, color: rgb("#6b7280"), symbol: auto)` creates a custom note function automatically recognized by margins, filtering, numbering, and summaries (`kind` must be a non-empty name that does not collide with built-in types; customize built-ins via `types:`).
- Avoid nesting marks inside note bodies or edit `note:` fields — hidden outer notes do not evaluate their bodies outside `draft` mode.

### Track Changes

```typst no-run
#add(by: none, tag: none, note: none)[new text]
#del(by: none, tag: none, note: none, block: false)[deleted text]
#replace(by: none, tag: none, note: none)[old text][new text]
#hl(by: none, tag: none, note: none, color: auto)[highlighted text]
```

- `note:` attaches an explanation rendered inline after the edit and in the summary in `draft` mode (hidden in `diff`, `revised`, and `final`).
- `del(block: true)` renders a red left-bordered tinted block without strikethrough, suited for multi-paragraph or display-math deletions. (Typst's native `strike` and `highlight` do not draw lines or backgrounds over math equations, so prefer `del(block: true)` for deleted display math and note that inline `#hl[$...$]` does not paint a background behind math.)
- `hl(color: ...)` overrides the highlight background fill (the accent color used for margin marks and summary entries is darkened automatically; setting `types: (hl: (fill: ...))` without `color:` likewise derives a darkened accent).

### References, Summary, Margin Layer & Replay Suppression

- **References**: Attach any standard `<label>` directly to a mark (`#todo[...]<t1>`) and reference it with `@t1` or `#zebra-ref(<t1>, supplement: auto)` (pass `supplement: none` to omit the type label; when `numbering: false`, empty supplements fall back to the type label so links stay visible). When a referenced mark is hidden (or in `revised`/`final`), it renders `[hidden mark]` (localized) or triggers a panic if `strict: true` in `revised`/`final`. Place internal mark cross-references inside notes if you intend to compile `revised`/`final` without removing them.
- **Summary**: Call `#zebra-summary(sort: auto, filter: auto)` to place the count table and clickable list manually (set `summary: false` in `zebra-init` to avoid duplicating the automatic end-of-document summary). Summaries only include marks visible in the active mode (so nothing renders in `final` mode even with `summary: true`). Passing an explicit `filter:` evaluates against all marks visible in the current mode, keeping body numbers for visible marks and omitting numbers for marks hidden in the body.
- **Margin layer**: Call `#zebra-margin-layer(margin: auto)` inside a custom `page.foreground` when `margin: none` is set in `zebra-init` (pass an explicit side such as `margin: "outside"`, `"nearest"`, `left`, or `right` to override automatic placement).
- **Replay suppression**: Wrap replayed heading content in `#zebra-suppress[...]` to suppress mark rendering and duplicate labels (calls can be nested safely). For `context`-based running headers (including `hydra`) when headings contain labeled marks, wrap the resolved heading body inside the callback — e.g. `context { zebra-suppress(hs.last().body) }` or `hydra(display: (_, it) => zebra-suppress(it.body))`.

### Exporting Structured Metadata

Every mark emits a `<zebra-mark>` `metadata` element containing `kind`, `category`, `visible`, `margin-visible`, `by`, `tags`, `body`, `old`, `anchor`, `note`, `color`, `del-color`, `fill`, `symbol`, and `is-block`.

```sh
typst eval 'query(<zebra-mark>)' --in main.typ
```

## Development

Self-checking fixtures live under `tests/` and can be compiled directly with `typst` from a local clone (passing an output path outside the repository keeps the working tree clean):

```sh
typst compile --root . tests/test-modes.typ ../out.pdf --input mode=revised
```

The full verification matrix across modes, filters, geometry variants, and strict checks lives under `tests/` in the source repository.

## License

MIT.

Inspired by the LaTeX [`zebra`](https://ctan.org/pkg/zebra) package.

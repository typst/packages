# `thyme`

Static sites and blogs from Typst documents.

[![Manual PDF](https://img.shields.io/badge/docs-manual.pdf-black)](docs/manual.pdf)
[![Typst >= 0.15.0](https://img.shields.io/badge/typst-%3E%3D%200.15.0-239dad)](https://typst.app)
[![License: MIT AND MIT-0](https://img.shields.io/badge/license-MIT%20AND%20MIT--0-444444)](LICENSE)

|         Light (`oklch` monochrome)         |          Dark (`light-dark()`)           |
| :----------------------------------------: | :--------------------------------------: |
| ![Light preview](assets/preview-light.png) | ![Dark preview](assets/preview-dark.png) |

The standard `typst` CLI does all the work. There is no wrapper CLI and no
client-side JavaScript.

```mermaid
flowchart LR
  src[.typ documents] --> core[thyme core]
  blog[blog preset] -.-> core
  core -->|typst compile, bundle| out[HTML, .typ sources, feeds, sitemap, 404]
```

- **Core**: no design. Bring your own stylesheet, or a preset of your own.
- **`blog` preset**: a monochrome scholarly theme, built on the same public names.

## Features

| Area        | What you get                                                                             |
| ----------- | ---------------------------------------------------------------------------------------- |
| Source      | each page is published with its `.typ` file                                              |
| Markup      | Typst's own typed `html.*`; no second HTML builder                                       |
| Languages   | `#tr(en: [...], de: [...])`, CSS switcher, `hreflang`; labels in English, German, French |
| Syndication | `sitemap.xml`, RSS, Atom, summary or full HTML                                           |
| Metadata    | OpenGraph, Twitter, JSON-LD and Google Scholar, opt-in                                   |
| Structure   | collections, tag archives, feeds per collection, slots for every part of a page          |
| Styling     | all rules in `@layer thyme`; design tokens; parts of the stylesheet, or none             |
| `blog`      | MathML, sidenotes, margin citations, tags, backlinks, proofs, Mermaid, print             |

## Quick Start

### 1. Scholarly Blog (`blog` Preset)

Scaffold a ready-to-compile blog with `typst init`:

```sh
typst init @preview/thyme:0.6.0 my-blog
cd my-blog
typst compile --features html,bundle --format bundle site.typ public
```

Or wire `site.typ` by hand:

```typst
#import "@preview/thyme:0.6.0": *
#import "@preview/thyme:0.6.0": blog

#show: blog.site.with(
  description: "Notes on programming languages, formal methods, and systems.",
  url: "https://blog.example.org",
  authors: "Ada Lovelace",
  src: path("site.typ"),
  // Web fonts from jsDelivr; serve them yourself with `fonts: (base: "/fonts/")`.
  theme: (fonts: (cdn: true)),
)

= `folio`

Notes on programming languages, formal methods, mathematics, and systems.

#blog.links(
  direction: "row",
  link("https://example.org")[example.org],
  [@rss[rss]],
  [@atom[atom]],
)

== Posts

#blog.post(path("posts/fixed-points.typ")) <fixed-points>
#blog.post(path("posts/minimal-bundles.typ")) <minimal-bundles>
```

### 2. Custom Portfolio / Landing Site (Unopinionated Core)

Bring your own `styles.css` with zero preset styles injected (see [`examples/portfolio/`](examples/portfolio)):

```typst
#import "@preview/thyme:0.6.0": *

#show: site.with(
  url: "https://example.org",
  title: "Ada Lovelace",
  description: "Symbolic computation and analytical engines.",
  stylesheets: (path("styles.css"),),
  src: path("site.typ"),
  wrap: false,
)

#file("pgp.txt", path("pgp.txt"))
#mount(path("contact.typ")) <contact>

#html.elem("header", attrs: (class: "hero"), {
  html.elem("p", attrs: (class: "eyebrow"),
    tr(en: [Symbolic Computation], de: [Symbolische Berechnung]))
  html.h1("Ada Lovelace")
  html.p[Bernoulli schedules in $O(n^2)$ operations · #link(<contact>)[contact]]
})
```

## `robots.txt` and `llms.txt`

You write these files. thyme copies them into the bundle root without changes.

```typ
#show: site.with(
  url: "https://example.org",
  robots: path("robots.txt"),
  llms: path("llms.txt"),
)
```

Without a path, no file is written. `robots-txt(...)` prints a starting point.

## Serving `.typ` Sources Inline (`Content-Type: text/plain`)

To ensure browsers display co-emitted `.typ` sources inline in a tab rather than downloading them, configure your static web server to send `Content-Type: text/plain; charset=utf-8` for `*.typ`. With [`static-web-server`](https://static-web-server.net) (`sws.toml`):

```toml
[[advanced.headers]]
source = "**/*.typ"
headers = { Content-Type = "text/plain; charset=utf-8", Content-Disposition = "inline" }
```

## Stability & Versioning

`thyme` follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html). The names of 0.5 are
meant to be those of 1.0: until then a rename needs a reason, and every one is in the changelog. Because Typst packages
are pinned per-version (`@preview/thyme:0.6.0`), upgrading is always an explicit, reviewable change
in the imports next to `typst.toml`. Nothing is fetched at compile time beyond the version you
name.

What the version number promises:

| Surface                                                                                                                                                                  | Guarantee                                                                                                                            |
| :----------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------- |
| Names re-exported by `#import "@preview/thyme:0.6.0": *`                                                                                                                 | **Stable** across `0.x` patch releases; renamed only in a minor release, with the old name gone (no deprecation aliases; see below). |
| Names re-exported by `#import blog: *`                                                                                                                                   | Same as above.                                                                                                                       |
| Names in `kit`                                                                                                                                                           | Same as above.                                                                                                                       |
| Design tokens (CSS variables) and class names listed in `docs/styling.md`                                                                                                | Same as above: renamed only in a minor release, with a CHANGELOG entry.                                                              |
| Everything else in `src/` (module-level functions)                                                                                                                       | **Not public.** Importable, and the module paths are stable, but the names change whenever the engine or a preset needs them to.     |
| Named arguments of `site`, `blog.site`, `webpage`, `post`, `mount`, `file`                                                                                               | **Stable** across patch releases. Additive parameters are non-breaking.                                                              |
| Emitted file layout (`index.html`, `404.html`, `.typ` siblings, `sitemap.xml`, `rss.xml`, `atom.xml`, `tags/`, plus `robots.txt` / `llms.txt` when you pass `path(...)`) | **Stable**; new optional outputs only behind opt-in options.                                                                         |
| CSS class names (`blog-*`, `thyme-*`)                                                                                                                                    | Treat as **semi-public**. They are used for theming and styling, so a change ships with a CHANGELOG note.                            |
| Anything prefixed `_` in `src/`                                                                                                                                          | **Private**. No guarantee; may change in any release.                                                                                |

A rename removes the old name in the same release. `CHANGELOG.md` records it. There are no aliases.

## Documentation & Examples

- **[API Surface (`docs/api.md`)](docs/api.md)**: the exported surface of the core and the `blog` preset, collections, slots and presets.
- **[Styling (`docs/styling.md`)](docs/styling.md)**: the four levels of customization, the design tokens and the stable class names.
- **[Package Reference Manual (`docs/manual.pdf`)](docs/manual.pdf)**: API documentation generated from source doc-comments with `@preview/tidy:0.4.3`.
- **[`template/`](template)**: starter monochrome blog (`typst init @preview/thyme:0.6.0`).
- **[`examples/portfolio/`](examples/portfolio)**: zero-CSS core `thyme` site using a custom `styles.css`, plus native `html.elem`, `#tr(en: ..., de: ...)`, `file` and `webpage`.
- **[`examples/blog/`](examples/blog)**: a `blog.site` showcase with bilingual `en`/`de` switching (`#tr(...)` and `lang.toml`), co-located folder assets (`posts/state-machine/{site.typ,dfa.svg}`), mounted `webpage` subpages (`about.typ`), full-HTML Atom and RSS feeds, static `/tags/` archives, `#toc()`, `#mcite(...)` margin citations, compile-time backlinks, post navigation, and OpenGraph and Google Scholar `<meta>` tags.

## License

Dual-licensed under **`MIT AND MIT-0`** ([`LICENSE`](LICENSE)):

- Library source (`src/`): **MIT**
- Starter template & examples (`template/`, `examples/`): **MIT-0** (No Attribution)

## Contributing

### Hacking on thyme

`just check` verifies the whole repository: the three example sites, the unit tests and the
manual. It uses the compiler version pinned in `typst.toml` and does not write to the worktree.

```sh
just fmt           # format every .typ file
just fmt --check   # verify formatting without writing
just lint          # ruff over the Python, typstyle over the Typst
just check         # the full gate; read-only, writes nothing
just preview       # template/ + examples/ into a browsable preview/
```

`typstyle` is not part of the Typst CLI. Install it with
`cargo install typstyle --version 0.15.2 --locked`.
The CI setup action pins the same version, so local and CI formatting cannot drift.

### Releasing

To publish a version, run `just release`. The recipe reads the version from `typst.toml` and
derives the `vX.Y.Z` tag from it (an explicit `X.Y.Z` argument is optional and must match). It
checks the version against `CHANGELOG.md`, requires a clean worktree, and requires your branch to match `origin`. It then
runs the full gate, rebuilds `docs/manual.pdf` and `thumbnail.png`, commits, and pushes the
commit and the tag together. The commit is `Release X.Y.Z` and the tag `thyme X.Y.Z`, so the
release never stops to ask for a message; the changelog section is only used for the release
notes. The tag starts
`.github/workflows/release.yaml`, which publishes a GitHub Release with `docs/manual.pdf`
attached and pushes the submission branch to your fork. It then tries to open the Typst
Universe PR. The `typst` org does not let a fine-grained token do that, so when it is refused the
job writes the compare link to its summary and one click finishes the submission.

The workflow opens the submission PR as a draft with the package description from
`typst.toml` as its body; edit the body by hand — for an update release especially.

Releasing is one command, with a read-only mode so you can validate before you tag:

```sh
just release --check           # version vs typst.toml vs CHANGELOG.md, nothing written
just release                   # the gate, then commit, tag vX.Y.Z, and push
just release --notes           # the CHANGELOG section, as CI publishes it
```

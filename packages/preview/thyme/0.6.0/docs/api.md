# API surface

The public surface of `@preview/thyme` is **eleven names in core, forty-two in `blog`, and
the module `kit`** for presets and slots. Core and `blog` hold what a site author writes by
hand; everything that `site`, the page shell or the presets apply for you is not in them.

Everything else in `src/` is a module-level function. The modules can be imported
directly (`#import "../src/text.typ": to-plain-text`) and their paths stay stable, but
the names inside them carry no guarantee.

This file is the index; `docs/manual.pdf` is the reference. If a name is listed here but
missing from the manual, treat this file as authoritative for _existence_ and the source
doc-comment for _behaviour_.

## Core — `#import "@preview/thyme:<v>": *`

| Name         | Purpose                                                                                                                |
| :----------- | :--------------------------------------------------------------------------------------------------------------------- |
| `site`       | Root site bundler: `#show: site.with(title:, url:, ...)`.                                                              |
| `webpage`    | A mounted sub-page document: `#show: webpage.with(...)`.                                                               |
| `mount`      | Mount a `.typ` file, a directory, or a literal body into the bundle.                                                   |
| `file`       | Co-emit a static file at a bundle route.                                                                               |
| `backlinks`  | Compile-time backlinks to the pages that link here.                                                                    |
| `posts`      | List of the entries of a collection: `posts(collection: "notes", limit: 5)`.                                           |
| `tag-cloud`  | The tags with their number of entries.                                                                                 |
| `pager`      | Links to the older and newer entry of the same collection.                                                             |
| `preset`     | Describe a design for `site(preset: ...)`.                                                                             |
| `tr`         | Declare a document's text once per language: `tr(en: [...], de: [...])`. `switch: false` shows every language at once. |
| `robots-txt` | Build a `robots.txt` string, as a starting point you then own.                                                         |

The options of `site`, beyond `title`, `url`, `description`, `lang` and `src`:

| Option                                      | What it does                                                                                                                                                       |
| :------------------------------------------ | :----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `authors`                                   | Who writes the site: `("Ada Lovelace", "Grace Hopper")`, or one name. Pages inherit it.                                                                            |
| `collections`                               | Groups of pages with a route, index, feed, tags and older/newer links (below).                                                                                     |
| `preset`                                    | A design (below).                                                                                                                                                  |
| `slots`                                     | Functions in place of `top-bar`, `article-header`, `entry-card`, `footer`, `not-found` (below).                                                                    |
| `nav`, `footer`                             | Section links in the top bar; the same footer on every page. Use absolute or `<label>` links.                                                                      |
| `pages`                                     | Pages written in the site file: `(slug:, title:, body:, class:)`.                                                                                                  |
| `missing`                                   | The page for a URL that is not there (`404.html`): `true`, your content, or `false`.                                                                               |
| `tags`                                      | Directory of the tag archives, one page per tag, or `none`.                                                                                                        |
| `pager`                                     | Older and newer links under every entry.                                                                                                                           |
| `backlinks`                                 | The pages that link here, under every page.                                                                                                                        |
| `permalinks`                                | A `§` link on every section heading.                                                                                                                               |
| `entries`                                   | Entry cards: `level`, `date`, `dates`, `reading`, `summary`, `tags`, `image`.                                                                                      |
| `rss`, `atom`, `sitemap`, `feed`, `epoch`   | Paths of the feeds and the sitemap (`none` for none), `"summary"` or the `"full"` text in a feed entry, and the date in the feeds' ids.                            |
| `robots`, `llms`                            | Your `robots.txt` and `llms.txt`, as `path(...)`, copied as they are.                                                                                              |
| `head`                                      | Content for every page's `<head>`, or a function of the page.                                                                                                      |
| `stylesheets`, `scripts`, `assets`          | Files for every page: `path(...)`, `(path:, data:)`, and for scripts a URL or `(type:, defer:, async:)`.                                                           |
| `favicon`, `image`                          | The icon, and the image for pages without their own (`og:image`).                                                                                                  |
| `class`                                     | Class of `<body>`, or a function of the page. `<body data-page>` is always the kind of the page: `home`, `post`, `page`, `collection`, `tags`, `tag`, `not-found`. |
| `labels`, `symbols`, `dates`, `wpm`         | Every word, sign, date and reading time thyme writes (English, German and French are built in: `src/labels.typ`).                                                  |
| `opengraph`, `twitter`, `schema`, `scholar` | Metadata: OpenGraph, Twitter cards, structured data (schema.org; a function gets `(page, default)`), Google Scholar. A page has its own `image` and `schema`.      |
| `source`                                    | Publish each page's `.typ` file and link it (`true`, `false`, or the label of the link).                                                                           |
| `css`                                       | `false` drops the only CSS the core has (language switcher, top bar).                                                                                              |
| `hash`                                      | `?v=<hash>` on `stylesheets` and `scripts`.                                                                                                                        |
| `wrap`                                      | Put the homepage's body in `<main>`.                                                                                                                               |

A misspelled option, slot, label, theme key or collection option is an error.

### Collections

```typst
#show: blog.site.with(
  collections: (
    notes: (title: [Notes], index: true, feed: (atom: "notes/atom.xml")),
    projects: (route: (slug, meta) => "work/" + slug, feed: false, tags: false),
  ),
)

#post(path("notes/a.typ")) <a>    // the file says `post.with(collection: "notes")`
```

| Key           | Default  | What it does                                                                                          |
| :------------ | :------- | :---------------------------------------------------------------------------------------------------- |
| `title`       | the name | heading of the index and of the feed                                                                  |
| `dir`         | the name | `<dir>/<slug>/index.html`                                                                             |
| `route`       | `none`   | `(slug, meta) => path`, in place of `dir`                                                             |
| `list`        | `true`   | a mounted page shows as an entry card where it stands                                                 |
| `feed`        | `true`   | in the main feed; `false` in none; `(rss:, atom:)` in its own, labelled `<notes-rss>`, `<notes-atom>` |
| `tags`, `nav` | `true`   | counted in the tag archives; older and newer links                                                    |
| `index`       | `false`  | an index page at `<dir>/`, labelled with the name                                                     |

`blog` has one collection, `posts`. The core has none: there, pages keep the route of
their file, and the feeds have every page.

### Slots

A slot is `(data, default) => content`. `default(data)` renders what it replaces, so a slot
can change the data, wrap the result, or ignore it. Slots are for HTML output.

```typst
#show: blog.site.with(
  slots: (
    footer: (data, default) => { hr; default(data) },
    entry-card: (data, default) => default(data + (date: none)),
  ),
)
```

| Slot             | `data`                                                                                                      |
| :--------------- | :---------------------------------------------------------------------------------------------------------- |
| `top-bar`        | `back`, `nav`, `langs`, `source-href`, `source-label`, `path`, `kind`                                       |
| `article-header` | `title`, `subtitle`, `props` (`key`, `label`, `value`), `meta`, `langs`                                     |
| `entry-card`     | `title`, `dest`, `level`, `date`, `iso`, `reading`, `summary`, `tags`, `image`, `collection`, `tag`, `meta` |
| `footer`         | `content`, `kind`, `path`, `lang`                                                                           |
| `not-found`      | `title`, `message`, `lang`                                                                                  |

### Presets

A preset is a dictionary of defaults and a few functions; `preset(...)` builds it, and
`blog` is one (`blog.blog-preset`). See `tests/preset/site.typ` for a whole one.

```typst
#import "@preview/thyme:0.6.0": kit, preset

#let plain = preset(
  shell: (..args, body) => kit.shell(..args, html.div(class: "frame", body)),
  stylesheets: ((path: "plain.css", data: read("plain.css")),),
  collections: (notes: (index: true)),
  slots: (footer: (data, default) => html.footer[Made with Typst]),
)
```

`kit` has what a shell or a slot needs: `site-config`, `use-slot`, `shell`, `site-nav`,
`top-bar`, `article-header`, `article-props`, `entry-card`, `image-href`, `page-meta`,
`query-pages`, `current-document`, `canonical-page-url`, `join-path`, `rel-href`, `rel-root`,
`slugify`, `with-html-headings`, `with-smart-refs`, the `ui-*` functions for words and dates,
`css-*` for CSS values, `css-font-stack`, `font-assets`, `font-face-css`, `font-preloads`,
`short-hash` and `to-plain-text`. It changes only with a minor version.

**Applied for you, so not exported:**

- Inline MathML is normalised for HTML export. No show rule to install.
- Markup that content cannot express uses Typst's own `html.elem`. There is no builder to
  learn and none to keep working.
- `sitemap.xml`, `rss.xml` and `atom.xml` are emitted by `site`. Pass `path(...)` to
  `robots` or `llms` to have your own file copied into the bundle.
- Per-page assets go in the page's `assets:` parameter, not through a helper.

## Blog preset — `#import "@preview/thyme:<v>": blog` then `#import blog: *`

### Engine

| Name                                    | Purpose                                                                                        |
| :-------------------------------------- | :--------------------------------------------------------------------------------------------- |
| `site`                                  | The core's `site` with the blog preset: `#show: blog.site.with(...)`. Takes every core option. |
| `blog-preset`                           | That preset, to pass to the core or to build on.                                               |
| `webpage`, `mount`, `file`, `backlinks` | As in core.                                                                                    |
| `post`                                  | One blog post, with its route, feed entry and metadata.                                        |
| `posts`, `tag-cloud`, `pager`           | As in core.                                                                                    |

### Theme

| Name            | Purpose                                                                  |
| :-------------- | :----------------------------------------------------------------------- |
| `theme-default` | The palette dictionary, for reading a colour or font in your own markup. |

### Notes and margin material

| Name       | Purpose                                     |
| :--------- | :------------------------------------------ |
| `sidenote` | Numbered note in the right margin.          |
| `sn`       | Short form of `sidenote`.                   |
| `mn`       | Margin note without a number.               |
| `mcite`    | Bibliography citation placed in the margin. |

### Blocks

| Name                                                                                                 | Purpose                                                     |
| :--------------------------------------------------------------------------------------------------- | :---------------------------------------------------------- |
| `callout`, `note`, `tip`, `warning`, `important`                                                     | Boxed asides.                                               |
| `sbox`                                                                                               | Generic boxed block.                                        |
| `definition`, `theorem`, `lemma`, `proposition`, `corollary`, `example`, `recipe`, `remark`, `proof` | Academic environments.                                      |
| `epigraph`                                                                                           | Opening quotation.                                          |
| `codeblock`                                                                                          | Fenced code with a copy button.                             |
| `diagram`                                                                                            | Captioned figure for a diagram.                             |
| `wide`                                                                                               | Pictures and figures across the text column and the margin. |
| `kbd`                                                                                                | Keyboard key.                                               |
| `hr`                                                                                                 | Section divider.                                            |
| `links`                                                                                              | Inline link row (`links(direction: "row", ...)`).           |
| `toc`                                                                                                | Table of contents for the current document.                 |

### Tables

| Name       | Purpose                                                                     |
| :--------- | :-------------------------------------------------------------------------- |
| `tablem`   | Markdown-style table.                                                       |
| `booktab`  | Booktabs-style table: rules at the top, under the header and at the bottom. |
| `crosstab` | Crosshair table: hairlines between cells, no outer frame.                   |
| `zebraw`   | Striped table rows.                                                         |

**Options of `blog.site` next to the core's:**

- `theme`, `stylesheet` — see [`styling.md`](styling.md).
- `props` — the rows of a post's head, in order: `("created", (key: "tags", label: [topics]), (label: "DOI", value: [...]))`. A post can set its own.
- `copy` — the copy button's script: `auto`, `true`, `false`, or a script of yours.
- Tag archives (`tags: "tags"`), `rss.xml` and `atom.xml` are on.

**Applied for you, so not exported:**

- `post-asset` — a post's `assets: ((name, bytes),)` parameter does the same job.
- `with-html-math` — applied by the page shell.

## What left the surface

| Name                                                                                                                                       | Now                                  | Why                                                                                                          |
| :----------------------------------------------------------------------------------------------------------------------------------------- | :----------------------------------- | :----------------------------------------------------------------------------------------------------------- |
| `heading-anchor-id`, `source-path-for`, `query-backlinks`                                                                                  | `src/paths.typ`                      | `site` and `webpage` call them. A site file sets `path:` and `title:` instead.                               |
| `sitemap-xml`, `rss-xml`, `atom-xml`, `render-seo-meta`, `content-to-feed-html`                                                            | `src/seo.typ`                        | `site` emits these files.                                                                                    |
| `count-words`, `estimate-reading-minutes`, `word-hint`                                                                                     | `src/text.typ`                       | Internal text measurement.                                                                                   |
| `any-content`, `collect-content`, `find-content`, `map-containers`                                                                         | `src/tree.typ`                       | Content-tree walks used by the engine.                                                                       |
| `resolve-page-langs`, `i18n-css`, `lang-switcher`, `normalize-alternates`, `missing-translations`, `assert-complete-translations`          | `src/i18n.typ`                       | `site` and `blog.post` drive these. `tr` is the only one a site file writes.                                 |
| `with-html-math`                                                                                                                           | `src/shell.typ`                      | The page shell applies it. Installing a show rule was never the author's job.                                |
| `htm`, `h`                                                                                                                                 | removed                              | Typst's own `html.*` constructors do the same, so a second builder was an opinion with a parser to maintain. |
| `page-asset`, `post-asset`                                                                                                                 | `src/pages.typ`, `src/blog/post.typ` | The `assets:` parameter on `webpage` and `post` replaces them.                                               |
| `query-pages`                                                                                                                              | `kit`                                | `posts` is the one an author writes.                                                                         |
| `stylesheet-css`, `stylesheet-href`, `stylesheet-asset-path`, `resolve-theme`, `active-theme`, `theme-override-css`, `default-woff2-files` | `src/blog/theme.typ`                 | Palette construction. `theme:` takes a dictionary.                                                           |
| `container`, `marginnote`                                                                                                                  | `src/blog/notes.typ`                 | `sidenote`, `sn`, `mn` and `mcite` cover the use.                                                            |
| `checklist`, `showybox`, `zebraw-init`, `zebraw-themes`                                                                                    | `@preview` packages                  | `blog` wraps them. Import them from their own package.                                                       |

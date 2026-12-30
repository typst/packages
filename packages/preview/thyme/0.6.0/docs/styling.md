# Styling a `blog` site

thyme ships one look, but it is a default, not a lock-in. There are four levels of
customization. Each one goes further than the one before, and you only need the
first that does the job.

| Level                   | What you change                                                    | Where                            |
| ----------------------- | ------------------------------------------------------------------ | -------------------------------- |
| 1. `theme:`             | palette (light and dark), font stacks, self-hosted fonts, PDF page | `blog.site(theme: (...))`        |
| 2. Design tokens        | type scale, measure, spacing, radius, links, code chips            | CSS variables in your stylesheet |
| 3. Your own rules       | anything, on the stable class names below                          | your stylesheet                  |
| 4. Less or no thyme CSS | parts of the design, or all of it                                  | `blog.site(stylesheet: ...)`     |

Add your stylesheet with `blog.site(stylesheets: (path("site.css"),))`. It is copied
into the bundle and linked on every page, after thyme's.

## Why your rules always win

Every thyme rule sits in a cascade layer, `@layer thyme`. Rules outside a layer
beat layered rules whatever their specificity. So `h2 { border: none }` in your
stylesheet beats thyme's `article.numbered-sections h2`. No `!important`, no copied
selectors.

Inside it there are sub-layers, in this order: `thyme.tokens`, `thyme.base` (elements),
`thyme.components` (everything with a class), `thyme.print`; then `thyme.i18n`, the
language switcher. A rule of yours in `@layer thyme.components { … }` still loses to
thyme's print rules.

A plain rule of yours also beats thyme's print rules. If it is for the screen only,
put it in `@media screen`.

## 1. `theme:`

The theme dictionary sets the palette and the fonts for both HTML and paged output
(PDF). See `theme-default` in `src/blog/theme.typ` for every key, for example:

```typst
#show: blog.site.with(
  theme: (
    paper: (light: oklch(98%, 0.01, 90deg)),
    text: (light: oklch(20%, 0.02, 260deg)),
    sans: ("Inter",),
    fonts: (base: "/fonts/"),
  ),
)
```

A colour has a `light` and a `dark` value; give one and the other stays. Every dictionary
in the theme works that way: it merges into the default's.

### Fonts

| Key                             | Default                                                   | What it does                                                                                                              |
| ------------------------------- | --------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `serif`, `sans`, `mono`, `math` | STIX Two Text, Helvetica Neue, Commit Mono, STIX Two Math | the font stacks, for HTML and PDF. In HTML each ends with its generic family, and a web font is followed by its fallback. |
| `fonts`                         | below                                                     | the web fonts                                                                                                             |

The keys of `fonts`:

| Key               | Default                        | What it does                                                                                                                  |
| ----------------- | ------------------------------ | ----------------------------------------------------------------------------------------------------------------------------- |
| `faces`           | STIX Two, Commit Mono          | the faces, as data (below); one of the preset's is emitted when a stack names its family                                      |
| `fallbacks`       | Times New Roman, Menlo, scaled | local fonts scaled to the metrics of a web font, so text does not move when it arrives                                        |
| `display`         | `"swap"`                       | one value, or `("STIX Two Text": "optional", default: "swap")`                                                                |
| `preload`         | `()`                           | file names to preload on every page                                                                                           |
| `files`           | `()`                           | the files themselves, as `path(...)`: each serves the faces whose `file` has its name, and goes to `fonts/` with a `?v=` hash |
| `base`, `version` | `none`                         | or where you serve the files, and their `?v=`                                                                                 |
| `cdn`             | `false`                        | `true`: without a `base`, load the preset's fonts from jsDelivr. Otherwise the reader's own fonts are used.                   |

To serve the preset's own fonts from your repository:

```typst
theme: (fonts: (files: theme-default.fonts.faces.map(f => path("fonts/" + f.file))))
```

(Filter the list to self-host only some of them.)

A face is a dictionary. `files` are names under `base`, URLs, or `path(...)`: a `path` is
copied to `fonts/` in the bundle and linked with a `?v=` hash.

```typst
theme: (
  serif: ("Literata",),
  fonts: (
    display: "optional",
    faces: theme-default.fonts.faces + (
      (family: "Literata", files: (path("literata.woff2"),), weight: "400 700", preload: true),
    ),
    fallbacks: (
      (family: "Literata Fallback", fallback-for: "Literata", local: "Georgia",
       size-adjust: 103%, ascent-override: 92%),
    ),
  ),
)
```

Other keys of a face: `style`, `stretch`, `display`, `unicode-range`, `local`,
`descent-override`, `line-gap-override`. A fallback goes into the stack right after the
family it stands in for.

### Light, dark, breakpoint, print

| Key                       | Default                   | What it does                                                   |
| ------------------------- | ------------------------- | -------------------------------------------------------------- |
| `mode`                    | `auto`                    | `auto` follows the system, `"light"` and `"dark"` are fixed    |
| `breakpoint`              | `"1100px"`                | below it the sidenotes fold into the text                      |
| `numbering`               | `"01"`                    | numbers of sections: `"01"`, `"1"`, `"I"`, `"i"`, `"A"`, `"a"` |
| `mermaid`                 | neutral, `#f1f1f1` labels | arguments for `@preview/merman`                                |
| `print`                   | `"1.6cm 1.4cm"`           | the page margin on paper                                       |
| `width`, `margin`, `size` | `22cm`, …, `10.8pt`       | the page and the text size of paged output (PDF)               |

`<html data-theme="dark">` (or `"light"`) wins over the system and over `mode`, so a
switch of your own only has to set that attribute.

### Tokens from Typst

`vars` sets any token below from the theme, for the site or for one post:
`vars: (measure: "70%", accent: (light: red, dark: rgb("#f88")))`. Typst lengths, ratios
and colours work; `(light:, dark:)` becomes `light-dark()`. A post's `theme` emits only
the keys it changes, in `@layer thyme`, so your stylesheet still wins.

## 2. Design tokens

Set any of these on `:root` in your stylesheet. The defaults are thyme's look.

### Colours

| Token                                                                        | Default                        | Controls                                                     |
| ---------------------------------------------------------------------------- | ------------------------------ | ------------------------------------------------------------ |
| `--bg`, `--fg`, `--muted`, `--line`, `--frame`, `--surface-1`, `--surface-2` | from `theme:`                  | the palette (light and dark resolved for you)                |
| `--accent`                                                                   | `var(--fg)`                    | focus ring, hover, callouts                                  |
| `--link`, `--link-hover`                                                     | `inherit`, `var(--accent)`     | links                                                        |
| `--link-underline`, `--link-thickness`, `--link-offset`                      | 42 % of `--fg`, `1px`, `0.2em` | their underline                                              |
| `--selection`                                                                | 22 % of `--fg`                 | selected text                                                |
| `--callout-note`, `-tip`, `-warning`, `-important`                           | `var(--accent)`                | bar and title of each callout                                |
| `--callout-bg`, `--quote-color`                                              | `--surface-1`, `--muted`       | callouts, quotations                                         |
| `--code-filter-dark`, `--diagram-filter-dark`                                | brighten, invert               | code colours and diagrams in dark mode (`none` turns it off) |

### Type and headings

| Token                                                               | Default                            | Controls                                 |
| ------------------------------------------------------------------- | ---------------------------------- | ---------------------------------------- |
| `--serif`, `--sans`, `--mono`, `--math`                             | from `theme:`                      | font stacks                              |
| `--body-font`, `--body-size`, `--body-leading`                      | `--serif`, `--step-0`, `1.66`      | running text                             |
| `--step--2` … `--step-3`                                            | fluid `clamp()` scale              | the type scale every size uses           |
| `--heading-font`, `--heading-weight`                                | `--serif`, `600`                   | `h1` to `h6` and entry titles            |
| `--heading-leading`, `--heading-tracking`                           | `1.18`, `-0.015em`                 | every level, unless it has its own       |
| `--h1-leading`, `--h1-tracking`, `--h1-margin`, … `--h4-*`          | the two above; per level           | one level                                |
| `--h2-size`, `--h3-size`, `--h4-size`                               | `--step-2`, `--step-1`, `--step-0` | one level                                |
| `--title-size`, `--title-leading`, `--title-tracking`               | `--step-3`, `1`, `-0.03em`         | the homepage title (`main.home > h1`)    |
| `--page-title-size`                                                 | `--step-3`                         | every other `h1` (posts, pages, tags)    |
| `--entry-title-size`, `--entry-summary-size`, `--entry-image-ratio` | `--step-0`, `0.96rem`, `16 / 9`    | entry cards                              |
| `--section-rule`                                                    | `1px solid var(--line)`            | the rule under `h2` (`none` removes it)  |
| `--section-counter`                                                 | from `theme.numbering`             | the CSS counter style of section numbers |

### Space

`--space` (`1rem`) scales every margin, padding and gap. The main ones are tokens
of their own: `--flow-space` (paragraphs), `--quote-space`, `--callout-space`,
`--callout-padding`, `--code-block-space`, `--table-space`, `--table-padding`,
`--box-space`, `--box-padding`, `--figure-space`, `--list-indent`,
`--article-header-space`, `--topbar-space`, `--props-label-width`.

### Page and sidenotes

| Token                                                       | Default                             | Controls                                                            |
| ----------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------- |
| `--page-max`, `--page-padding`                              | `76rem`, fluid                      | the page, sidenote margin included                                  |
| `--measure-ratio`                                           | `0.62`                              | the column as a share of the page; sidenotes and wide blocks follow |
| `--sidenote-width`, `--sidenote-gap`                        | shares of the free margin           | the sidenote column                                                 |
| `--sidenote-size`, `--sidenote-leading`, `--sidenote-space` | `0.88rem`, `1.46`, 1.05 × `--space` | sidenotes                                                           |
| `--sidenote-offset`, `--wide-width`                         | from the above                      | where notes hang, how wide `wide` is                                |
| `--page-padding-narrow`, `--measure-narrow`                 | `2rem 1.25rem 3.5rem`, `44rem`      | the same below the breakpoint                                       |
| `--code-scroll-fade`                                        | `1.5rem`                            | the same for long inline code on a narrow screen                    |
| `--scroll-fade`                                             | `3rem`                              | how far a wide table fades out at the edge where more of it is      |

Set `--measure-ratio`, not `--measure`: CSS cannot divide two percentages, so the
sidenotes cannot follow a `--measure` in percent. (`theme: (vars: (measure: 70%))` sets
both.)

### Rules, corners, motion

| Token                                                        | Default                                           | Controls                                                       |
| ------------------------------------------------------------ | ------------------------------------------------- | -------------------------------------------------------------- |
| `--rule-width`, `--rule-hair`                                | `1px`, `0.75px`                                   | hairlines                                                      |
| `--rule`, `--frame-rule`, `--side-rule`                      | `--rule-width` in `--line`, in `--frame`; `1.5px` | separators, boxes, the bar of proofs and the table of contents |
| `--quote-bar`, `--callout-bar`                               | `2px solid var(--fg)`, `2.5px`                    | quotations, callouts                                           |
| `--table-rule`, `--table-head-rule`, `--table-row-rule`      | `1.5px`, `1px`, `--rule`                          | tables                                                         |
| `--focus-ring`, `--focus-offset`                             | `1.5px solid var(--accent)`, `3px`                | keyboard focus                                                 |
| `--radius`, `--radius-small`                                 | `3px`, `2px`                                      | corners                                                        |
| `--transition-duration`, `--transition`, `--scroll-behavior` | `0.15s`, `… ease`, `smooth`                       | motion (off when the reader asks for less)                     |
| `--link-separator`                                           | `"·"`                                             | between the links of `links(...)`                              |

### Code, tables, print

| Token                                                                                                                    | Default                        | Controls                                                        |
| ------------------------------------------------------------------------------------------------------------------------ | ------------------------------ | --------------------------------------------------------------- |
| `--code-size`, `--code-bg`, `--code-border`, `--code-padding`                                                            | `0.84em`, …                    | inline code chips                                               |
| `--code-block-size`, `-leading`, `-bg`, `-border`, `-padding-x`, `-padding-y`                                            | `0.83rem`, `1.52`, …           | code blocks                                                     |
| `--pre-size`                                                                                                             | `0.84rem`                      | code blocks without `zebraw`                                    |
| `--code-gutter-size`, `-space`, `-rule`                                                                                  | `0.78rem`, …                   | line numbers                                                    |
| `--code-badge-size`, `--code-badge-row`                                                                                  | `0.68rem`, `2.1rem`            | language badge and copy button; the row they get above the code |
| `--code-highlight-bg`, `-color`, `-width`                                                                                | `--surface-2`, `--fg`, `2.5px` | highlighted lines                                               |
| `--table-size`                                                                                                           | `0.95rem`                      | tables                                                          |
| `--print-size`, `--print-leading`, `--print-measure`, `--print-sidenote-width`, `-offset`, `-size`, `--print-wide-width` | `10.5pt`, …                    | paper                                                           |

Example, a sans-serif site with a wider column and no heading rules:

```css
:root {
  --body-font: var(--sans);
  --heading-font: var(--sans);
  --heading-weight: 500;
  --measure-ratio: 0.7;
  --section-rule: none;
}
```

## 3. Your own rules: stable class names

These names are part of the API. They change only with a minor version and a
CHANGELOG entry.

| Selector                                                                                                                        | What it is                                                                                                                                    |
| ------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `body[data-page]`                                                                                                               | the kind of the page: `home`, `post`, `page`, `collection`, `tags`, `tag`, `not-found`; `class:` on `site`, `post` and `webpage` adds a class |
| `main.home`                                                                                                                     | the homepage `main` (its first `h1` is the site title)                                                                                        |
| `nav.back-home`, `.site-nav`, `.top-actions`, `.source-link`                                                                    | the top bar: backlink or `nav:` links, language switch, `.typ` link                                                                           |
| `footer.site-footer`, `ul.links`                                                                                                | `blog.site(footer: ...)`, `links(...)`                                                                                                        |
| `ul.entries`, `.entry`, `.entry-head`, `.entry-title`, `.reading`, `time.when`, `.entry-summary`, `.entry-tags`, `.entry-image` | entry cards (`#post(...)`, `#posts()`, tag pages)                                                                                             |
| `header.article-header`, `.article-subtitle`, `dl.post-props`, `.prop-tag`                                                      | the head of a post                                                                                                                            |
| `article.numbered-sections`                                                                                                     | a post with numbered `h2`                                                                                                                     |
| `.sidenote`, `.sidenote-number`, `.margin-toggle`                                                                               | sidenotes                                                                                                                                     |
| `ul.tag-cloud`, `.tag-count`                                                                                                    | `/tags/`                                                                                                                                      |
| `.blog-wide`, `.blog-table`, `.blog-crosstab`                                                                                   | wide blocks and tables (a wide table scrolls sideways)                                                                                        |
| `.expressive-code`, `.ec-line`, `.gutter`, `.ln`, `.code`, `.code-lang`, `.copy-button`                                         | code blocks                                                                                                                                   |
| `.blog-toc`, `.blog-post-nav`                                                                                                   | table of contents, older/newer links                                                                                                          |
| `.blog-proof`, `.blog-qed`, `.blog-sbox`                                                                                        | proofs and statement boxes                                                                                                                    |
| `.blog-diagram`                                                                                                                 | diagrams                                                                                                                                      |

## 4. Less or no thyme CSS

The stylesheet has five parts: `"fonts"`, `"tokens"`, `"base"`, `"components"` and
`"print"`. `blog.site(stylesheet: ("fonts", "tokens"))` emits only those, for a site that
keeps the tokens and writes its own rules.

`stylesheet: false` emits no `css/style.css` and links only your `stylesheets`. The
HTML stays the same, so the class names above are your hooks. (To change the HTML, use
`slots`: [`api.md`](api.md).) Paged output (PDF) is not
affected; it never used the stylesheet.

The language switcher has its own CSS, only on pages in several languages, and a core `site`
without a preset has a few rules for its top bar. `css: false` drops both; then your
stylesheet has to hide the languages that are not chosen.

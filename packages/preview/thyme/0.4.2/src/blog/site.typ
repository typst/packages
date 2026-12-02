// The `blog` preset as data, and `blog.site`: the core's `site` with that preset and the
// defaults of a blog.

#import "../config.typ": site-config
#import "../core.typ": site as core-site
#import "../preset.typ": preset
#import "../text.typ": short-hash
#import "html.typ": render-html-shell
#import "theme.typ": (
  resolve-theme, stylesheet-asset-path, stylesheet-css, theme-color-of, theme-font-assets, theme-font-preloads,
)

// `pdf`, `png` and `svg`: the first mounted post, or the homepage when there is none.
#let _paged(data) = {
  if data.mounts.len() > 0 {
    data.mounts.first().body
    for m in data.mounts.slice(1) {
      if data.declared.all(el => el.at("label", default: none) != m.label) {
        [#metadata((thyme-paged-ref: true, meta: m.orig.meta))#m.label]
      }
    }
  } else {
    set text(lang: data.lang)
    if data.auto-title { heading(level: 1, data.title) }
    data.body
  }
}

/// The preset behind `blog.site`, to pass to the core's `site(preset: ...)` or to build another
/// preset from (`blog.blog-preset(...) + (slots: ...)`).
/// -> dictionary
#let blog-preset(
  /// Theme overrides merged onto `theme-default`.
  /// -> dictionary
  theme: (:),
  /// Parts of thyme's stylesheet (`docs/styling.md`), or `true` / `false` for all or none.
  /// -> bool | array
  base-stylesheet: true,
  /// Where the stylesheet goes in the bundle.
  /// -> str
  stylesheet-path: stylesheet-asset-path,
  /// Output directory of posts.
  /// -> str
  posts-dir: "posts",
  /// `auto`, `true` or `false` for the copy-button script, or a script in its place.
  /// -> auto | bool | str | path
  copy-button: auto,
) = {
  let t = resolve-theme(theme)
  let css = stylesheet-css(theme: t, modules: base-stylesheet, sheet: stylesheet-path)
  // No rules for the fonts, no files and no preloads either.
  let with-fonts = base-stylesheet == true or (type(base-stylesheet) in (array, str) and "fonts" in base-stylesheet)
  let script = if type(copy-button) == path { read(copy-button) } else { copy-button }
  preset(
    title: [Blog],
    shell: (..args, body) => render-html-shell(theme-config: t, copy-button: script, ..args, body),
    collections: (posts: (dir: posts-dir)),
    stylesheets: if base-stylesheet in (false, none, ()) { () } else {
      ((path: stylesheet-path, href: stylesheet-path + "?v=" + short-hash(css), data: css, label: <stylesheet>),)
    },
    assets: if with-fonts { theme-font-assets(t, sheet: stylesheet-path) } else { () },
    font-preloads: if with-fonts { theme-font-preloads(t, sheet: stylesheet-path) } else { () },
    theme-color: theme-color-of(t),
    config: (theme: t, copy-button: script),
    paged-style: (mono: t.mono-fonts, muted: t.muted-light, rule: t.border-light),
    paged: _paged,
  )
}

/// Scholarly monochrome blog (`#show: site.with(...)` after `#import blog: *`, or
/// `#show: blog.site.with(...)`): the core's `site` with `blog-preset`.
///
/// Renders the body of the site file as `index.html` (`<site>`), emits every mounted
/// `#post(path("posts/foo.typ")) <foo>` as `<posts-dir>/foo/index.html` (`<foo>`) and any
/// `#mount(path("about.typ")) <about>` subpages, static `/tags/` archive pages, sibling
/// `.typ` sources, `css/style.css` (`<stylesheet>`), `404.html`, `sitemap.xml` (`<sitemap>`),
/// `rss.xml` (`<rss>`) and `atom.xml` (`<atom>`).
///
/// Every other option is the core's: see `site` there.
/// -> content
#let site(
  /// Theme overrides merged onto `theme-default`, for HTML and for paged output.
  /// -> dictionary
  theme: (:),
  /// Emit and link thyme's stylesheet. `false`: only `stylesheets` style the site. An array
  /// takes parts of it: `("fonts", "tokens", "base", "components", "print")`.
  /// -> bool | array
  base-stylesheet: true,
  /// Where the stylesheet goes in the bundle.
  /// -> str
  stylesheet-path: stylesheet-asset-path,
  /// Output directory of posts (`posts/<slug>/index.html`).
  /// -> str
  posts-dir: "posts",
  /// Show an estimated reading time beside the title on every entry card
  /// (`entries: (reading: true)`).
  /// -> bool
  show-reading: false,
  /// Copy-button script: `auto` injects it only on pages with `#zebraw` code blocks; a `str`
  /// or `path(...)` is a script of yours in its place.
  /// -> auto | bool | str | path
  copy-button: auto,
  /// Emit an archive page per tag and link the tags.
  /// -> bool
  tag-pages: true,
  /// Output path of the RSS 2.0 feed, or `none`.
  /// -> str | none
  rss-path: "rss.xml",
  /// Output path of the Atom 1.0 feed, or `none`.
  /// -> str | none
  atom-path: "atom.xml",
  /// Entry cards, as in the core.
  /// -> dictionary
  entries: (:),
  /// Rows of a post's head, in order: names (`"author"`, `"monograph"`, `"created"`,
  /// `"modified"`, `"words"`, `"reading"`, `"tags"`), `(key:, label:)` to rename one, or
  /// `(label:, value:)` to add one. `auto` is all of them.
  /// -> auto | array
  props: auto,
  /// Any option of the core's `site`.
  /// -> any
  ..options,
  /// Homepage markup and mounted `#post(path("...")) <slug>` entries.
  /// -> content
  body,
) = {
  let design = blog-preset(
    theme: theme,
    base-stylesheet: base-stylesheet,
    stylesheet-path: stylesheet-path,
    posts-dir: posts-dir,
    copy-button: copy-button,
  )
  design.config.insert("props", props)
  core-site(
    preset: design,
    tag-pages: tag-pages,
    rss-path: rss-path,
    atom-path: atom-path,
    entries: (reading: show-reading) + entries,
    ..options,
    body,
  )
}

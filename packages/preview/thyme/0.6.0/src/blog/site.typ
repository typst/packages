// The `blog` preset as data, and `blog.site`: the core's `site` with that preset and the
// defaults of a blog.

#import "../config.typ": site-config
#import "../core.typ": site as core-site
#import "../preset.typ": preset
#import "../text.typ": short-hash
#import "html.typ": render-html-shell
#import "../fonts.typ": paged-fonts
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
  stylesheet: true,
  /// `auto`, `true` or `false` for the copy script, or a script in its place.
  /// -> auto | bool | str | path
  copy: auto,
) = {
  let t = resolve-theme(theme)
  let css = stylesheet-css(theme: t, modules: stylesheet)
  // No rules for the fonts, no files and no preloads either.
  let fonts = stylesheet == true or (type(stylesheet) in (array, str) and "fonts" in stylesheet)
  let script = if type(copy) == path { read(copy) } else { copy }
  preset(
    title: [Blog],
    shell: (..args, body) => render-html-shell(theme-config: t, copy: script, ..args, body),
    collections: (posts: (:)),
    stylesheets: if stylesheet in (false, none, ()) { () } else {
      let path = stylesheet-asset-path
      ((path: path, href: path + "?v=" + short-hash(css), data: css, label: <stylesheet>),)
    },
    assets: if fonts { theme-font-assets(t) } else { () },
    preloads: if fonts { theme-font-preloads(t) } else { () },
    tint: theme-color-of(t),
    config: (theme: t, copy: script),
    style: (mono: paged-fonts(t.mono), muted: t.muted.light, rule: t.border.light),
    paged: _paged,
  )
}

/// Scholarly monochrome blog (`#show: site.with(...)` after `#import blog: *`, or
/// `#show: blog.site.with(...)`): the core's `site` with `blog-preset`, tag archives in
/// `tags/` and feeds in `rss.xml` and `atom.xml`.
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
  stylesheet: true,
  /// Copy-button script: `auto` injects it only on pages with `#zebraw` code blocks; a `str`
  /// or `path(...)` is a script of yours in its place.
  /// -> auto | bool | str | path
  copy: auto,
  /// Rows of a post's head, in order: names (`"authors"`, `"monograph"`, `"created"`,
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
  let design = blog-preset(theme: theme, stylesheet: stylesheet, copy: copy)
  design.config.insert("props", props)
  core-site(preset: design, tags: "tags", rss: "rss.xml", atom: "atom.xml", ..options, body)
}

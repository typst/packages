// Presets: a design for the core's `site`, as data. `blog` is one; a site or a package can
// bring its own.

#import "config.typ": check-keys, slot-names

/// Describe a design for `site(preset: ...)`.
///
/// ```typ
/// #let plain = preset(
///   stylesheets: ((path: "plain.css", data: "body { max-width: 40rem }"),),
///   slots: (footer: (data, default) => html.footer[Made with Typst]),
///   collections: (notes: (index: true)),
/// )
/// #show: site.with(preset: plain)
/// ```
/// -> dictionary
#let preset(
  /// Title of a site that has none.
  /// -> content
  title: [Site],
  /// The HTML document of every page, `(..args, body) => content`: named arguments and a
  /// body, as `kit.shell` takes them. `auto` is `kit.shell`; wrap it to add show rules or
  /// something to the head.
  /// -> auto | function
  shell: auto,
  /// Replacements for parts of a page (`site(slots: ...)` goes on top).
  /// -> dictionary
  slots: (:),
  /// Collections (`site(collections: ...)` goes on top, key by key).
  /// -> dictionary
  collections: (:),
  /// Stylesheets before the site's own: `(path:, data:, href:, label:)` or `path(...)`.
  /// -> array
  stylesheets: (),
  /// Files to add to the bundle: `(path:, data:)`.
  /// -> array
  assets: (),
  /// Fonts to preload on every page: `(href:, type:)`.
  /// -> array
  font-preloads: (),
  /// `<meta name="theme-color">`: a colour, or `(light:, dark:)`.
  /// -> color | str | dictionary | none
  theme-color: none,
  /// Keep the core's rules for the top bar.
  /// -> bool
  topbar-css: false,
  /// Keys for `kit.site-config()`, for the preset's own functions.
  /// -> dictionary
  config: (:),
  /// Fonts and colours of lists in paged output: `(mono: "...", muted: gray, rule: gray)`.
  /// -> dictionary
  paged-style: (:),
  /// What `pdf`, `png` and `svg` output shows, `data => content` with `mounts`, `declared`,
  /// `lang`, `title`, `auto-title` and `body`. `none` is the homepage's markup.
  /// -> function | none
  paged: none,
) = {
  check-keys("slot", slots, slot-names)
  (
    thyme-preset: true,
    title: title,
    shell: shell,
    slots: slots,
    collections: collections,
    stylesheets: stylesheets,
    assets: assets,
    font-preloads: font-preloads,
    theme-color: theme-color,
    topbar-css: topbar-css,
    config: config,
    paged-style: paged-style,
    paged: paged,
  )
}

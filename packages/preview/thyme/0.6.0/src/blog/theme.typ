// Perceptual `oklch` monochrome theme tokens, configurable font stacks,
// layout geometry, and content-addressed CSS stylesheet builder for the `blog` preset.

#import "../css.typ": css-hex, css-oklch, css-value, css-vars
#import "../fonts.typ": css-font-stack, font-assets, font-face-css, font-preloads
#import "../text.typ": short-hash

#let stylesheet-asset-path = "css/style.css"

#let _stix-cdn = "https://cdn.jsdelivr.net/gh/stipub/stixfonts@v2.13b171/fonts/static_otf_woff2/"
#let _commit-mono-cdn = "https://cdn.jsdelivr.net/npm/@fontsource/commit-mono@5.2.5/files/commit-mono-"

#let _stix-text(name, weight, style) = (
  family: "STIX Two Text",
  file: "STIXTwoText-" + name + ".woff2",
  cdn: _stix-cdn + "STIXTwoText-" + name + ".woff2",
  weight: weight,
  style: style,
)

#let _commit-mono(name, weight, style) = (
  family: "CommitMono",
  file: "CommitMono-" + str(weight) + "-" + name + ".woff2",
  cdn: _commit-mono-cdn + "latin-" + str(weight) + "-" + style + ".woff2",
  weight: weight,
  style: style,
)

/// The web fonts of the preset: upstream _STIX Two_ (`v2.13b171`) and _Commit Mono_
/// (`v1.143`). The default of `theme.fonts.faces`; a face is emitted when its family is in a stack.
/// -> array
#let default-fonts = (
  _stix-text("Regular", 400, "normal"),
  _stix-text("Italic", 400, "italic"),
  _stix-text("SemiBold", 600, "normal"),
  _stix-text("SemiBoldItalic", 600, "italic"),
  _stix-text("Bold", 700, "normal"),
  _stix-text("BoldItalic", 700, "italic"),
  (
    family: "STIX Two Math",
    file: "STIXTwoMath-Regular.woff2",
    cdn: _stix-cdn + "STIXTwoMath-Regular.woff2",
    weight: 400,
  ),
  _commit-mono("Regular", 400, "normal"),
  _commit-mono("Italic", 400, "italic"),
  _commit-mono("Regular", 700, "normal"),
  _commit-mono("Italic", 700, "italic"),
)

/// Canonical `.woff2` filenames expected under `theme.fonts.base` when self-hosting.
/// -> array
#let default-woff2-files = default-fonts.map(f => f.file)

// A local font set to the metrics of the web font it stands in for, so that the text does
// not move when the web font arrives. The numbers come from the font files: `size-adjust`
// is the ratio of the mean advance widths over English letter frequencies, the overrides
// are the web font's own ascent and descent divided by it.
#let _fallback(family, locals, weight, style, size, ascent, descent, gap) = (
  family: family + " Fallback",
  fallback-for: family,
  local: locals,
  weight: weight,
  style: style,
  size-adjust: size,
  ascent-override: ascent,
  descent-override: descent,
  line-gap-override: gap,
)
#let _times(weight, style, ..nums) = {
  let face = if weight >= 600 { " Bold" } else { "" } + if style == "italic" { " Italic" } else { "" }
  let ps = if face == "" { "TimesNewRomanPSMT" } else { "TimesNewRomanPS-" + face.replace(" ", "") + "MT" }
  // Liberation Serif has the metrics of Times New Roman.
  _fallback("STIX Two Text", ("Times New Roman" + face, ps, "Liberation Serif" + face), weight, style, ..nums)
}
#let _menlo(weight, style) = {
  let face = if weight >= 700 { "Bold" } else { "" } + if style == "italic" { "Italic" } else { "" }
  let menlo = if face == "" { "Regular" } else { face }
  // DejaVu Sans Mono has the metrics of Menlo, and calls its italics oblique.
  let dejavu = face.replace("Italic", "Oblique")
  _fallback(
    "CommitMono",
    (
      "Menlo " + menlo.replace("BoldItalic", "Bold Italic"),
      "Menlo-" + menlo,
      "DejaVu Sans Mono" + if dejavu != "" { " " + dejavu.replace("BoldOblique", "Bold Oblique") } else { "" },
    ),
    weight,
    style,
    99.66%,
    90.31%,
    20.07%,
    0%,
  )
}

/// Metric-matched local fallbacks for the preset's fonts. The default of `theme.fonts.fallbacks`.
/// -> array
#let default-font-fallbacks = (
  _times(400, "normal", 105.37%, 72.32%, 22.59%, 23.73%),
  _times(400, "italic", 100.94%, 75.49%, 23.58%, 24.77%),
  _times(600, "normal", 105.78%, 72.03%, 22.5%, 23.63%),
  _times(600, "italic", 105.07%, 72.52%, 22.65%, 23.79%),
  _times(700, "normal", 109.73%, 69.44%, 21.69%, 22.78%),
  _times(700, "italic", 108.88%, 69.98%, 21.86%, 22.96%),
  _menlo(400, "normal"),
  _menlo(400, "italic"),
  _menlo(700, "normal"),
  _menlo(700, "italic"),
)

/// Default perceptual `oklch(L, 0, 0deg)` monochrome palette, unified _STIX Two_ +
/// _Helvetica Neue_ + _Commit Mono_ font stacks, and paged preview geometry.
/// -> dictionary
#let theme-default = (
  // Each colour for light and for dark mode.
  paper: (light: oklch(96%, 0, 0deg), dark: oklch(17%, 0, 0deg)),
  text: (light: oklch(21%, 0, 0deg), dark: oklch(95%, 0, 0deg)),
  muted: (light: oklch(47%, 0, 0deg), dark: oklch(70%, 0, 0deg)),
  border: (light: oklch(47%, 0, 0deg), dark: oklch(70%, 0, 0deg)),
  frame: (light: oklch(21%, 0, 0deg), dark: oklch(95%, 0, 0deg)),
  surface-1: (light: oklch(96%, 0, 0deg), dark: oklch(17%, 0, 0deg)),
  surface-2: (light: oklch(92%, 0, 0deg), dark: oklch(27%, 0, 0deg)),
  // The four font stacks, for HTML and for paged output. In HTML each ends with its generic
  // family (`serif`, `sans-serif`, `ui-monospace, monospace`, `math`), and a web font is
  // followed by its metric-matched fallback.
  serif: ("STIX Two Text", "Libertinus Serif"),
  sans: ("Helvetica Neue", "Helvetica", "Arial", "DejaVu Sans"),
  mono: ("CommitMono", "DejaVu Sans Mono"),
  math: ("STIX Two Math", "New Computer Modern Math"),
  // Web fonts (`src/fonts.typ`).
  fonts: (
    // The faces, as data; a face of the preset's is emitted when a stack names its family.
    faces: default-fonts,
    // Local fonts scaled to the metrics of a web font, so that text does not move.
    fallbacks: default-font-fallbacks,
    // One `font-display` value, or `("STIX Two Text": "optional", default: "swap")`.
    display: "swap",
    // File names to preload on every page (or `preload: true` in a face).
    preload: (),
    // Where the files of the preset's fonts are: your server (`base: "/fonts/"`, with a
    // `version` for their `?v=`), jsDelivr (`cdn: true`), or the files themselves
    // (`files: (path("fonts/STIXTwoText-Regular.woff2"), ...)`), which go to `fonts/` in the
    // bundle and serve every face whose `file` has their name.
    base: none,
    version: none,
    cdn: false,
    files: (),
  ),
  // `auto` follows the system; `"light"` and `"dark"` are fixed. `<html data-theme="dark">`
  // (or `"light"`) wins over all three, for a switch of your own.
  mode: auto,
  // Below this width the sidenotes fold into the text. A media query cannot read a CSS
  // variable, so this is a theme key. A `str` is CSS as it is (`"60rem"`).
  breakpoint: "1100px",
  // Numbers of top-level sections: `"01"`, `"1"`, `"I"`, `"i"`, `"A"` or `"a"`.
  numbering: "01",
  // Arguments for `@preview/merman`.
  mermaid: (
    theme-name: "neutral",
    // The default paper: the theme's white label boxes show on it.
    theme-variables: (edgeLabelBackground: "#f1f1f1"),
    background: "transparent",
  ),
  // Page margin on paper (CSS `@page`).
  print: "1.6cm 1.4cm",
  // Any CSS custom property: `vars: (measure: "70%", accent: (light: red, dark: blue))`.
  vars: (:),
  // Paged output (PDF): page width, margins, text size.
  width: 22cm,
  margin: (
    left: 2.2cm,
    right: 7.4cm,
    top: 2.0cm,
    bottom: 2.2cm,
  ),
  size: 10.8pt,
)

/// Merge a user `theme` override dictionary onto `theme-default`.
/// -> dictionary
#let resolve-theme(
  /// Partial theme dictionary overriding any subset of `theme-default` keys.
  /// -> dictionary | none
  overrides,
  /// The theme they apply to.
  /// -> dictionary
  base: theme-default,
) = {
  let merged = base
  for (k, v) in if overrides == none { (:) } else { overrides } {
    if k not in theme-default {
      panic("unknown theme key `" + k + "`; the keys are " + theme-default.keys().join(", "))
    }
    // A dictionary merges into the default's: `paper: (light: red)` keeps the dark paper.
    let old = merged.at(k)
    merged.insert(k, if type(old) == dictionary and type(v) == dictionary and k != "vars" { old + v } else { v })
  }
  merged
}

/// The theme here: the site's, with the overrides of the post. Needs `context`.
///
/// A post publishes only its own overrides (`<blog-post-theme>`), which no query changes.
/// Publishing the merged theme would make every reader wait for two queries in a row, and
/// the sidenotes of a paged post then run out of layout passes.
/// -> dictionary
#let active-theme() = {
  let found = query(<site-config>)
  let site = if found.len() > 0 { found.first().value.at("theme", default: none) }
  let base = if site != none { site } else { theme-default }
  let post-themes = query(selector(<blog-post-theme>).before(here()))
  if post-themes.len() > 0 { base + post-themes.last().value } else { base }
}

// Options for `src/fonts.typ` from a resolved theme.
#let _font-opts(t, sheet: stylesheet-asset-path) = t.fonts + (sheet: sheet)

// The faces a theme really uses: the preset's own (they carry a `cdn` URL) and the fallbacks
// only when a stack names them, every face the site adds itself.
#let _used-faces(t) = {
  let names(x) = if type(x) == array { x } else { (x,) }
  let used = ("serif", "sans", "mono", "math").map(k => names(t.at(k))).flatten()
  (
    faces: t.fonts.faces.filter(f => "cdn" not in f or f.family in used),
    fallbacks: t.fonts.fallbacks.filter(f => f.at("fallback-for", default: none) in used),
  )
}

#let _resolve-font-faces(t, sheet: stylesheet-asset-path) = {
  let used = _used-faces(t)
  font-face-css(used.faces + used.fallbacks, opts: _font-opts(t, sheet: sheet))
}

/// Fonts the pages of a theme preload, as `(href:, type:)` records.
/// -> array
#let theme-font-preloads(theme, sheet: stylesheet-asset-path) = font-preloads(
  _used-faces(theme).faces,
  opts: _font-opts(theme, sheet: sheet),
)

/// Font files a theme adds to the bundle (faces given as `path(...)`).
/// -> array
#let theme-font-assets(theme, sheet: stylesheet-asset-path) = font-assets(
  _used-faces(theme).faces,
  opts: _font-opts(theme, sheet: sheet),
)

#let _generic = (serif: ("serif",), sans: ("sans-serif",), mono: ("ui-monospace", "monospace"), math: ("math",))

#let _stack(t, kind) = css-font-stack(
  t.at(kind),
  tail: _generic.at(kind),
  fallbacks: t.fonts.fallbacks,
)

// Palette: `theme` key -> CSS custom property.
#let _palette = (
  paper: "--bg",
  text: "--fg",
  muted: "--muted",
  border: "--line",
  frame: "--frame",
  surface-1: "--surface-1",
  surface-2: "--surface-2",
)

/// `theme-color` of a theme, as `site(theme-color: ...)` takes it.
/// -> color | dictionary
#let theme-color-of(theme) = if theme.mode == auto { theme.paper } else { theme.paper.at(theme.mode) }

// Colours of one theme as declarations: `(light, dark, both)`, for all keys or `only` some.
#let _palette-decls(t, only: auto) = {
  let light = ()
  let dark = ()
  let both = ()
  for (key, prop) in _palette {
    if only == auto or key in only {
      let l = css-value(t.at(key).light)
      let d = css-value(t.at(key).dark)
      light.push("  " + prop + ": " + l + ";")
      dark.push("  " + prop + ": " + d + ";")
      both.push("  " + prop + ": light-dark(" + l + ", " + d + ");")
    }
  }
  (light: light, dark: dark, both: both)
}

// Light and dark for one mode. `decls` goes to a browser without `light-dark()` as two
// plain sets. `data-theme` on the root element always decides. `:where()` keeps every
// selector at the specificity of `:root`.
#let _scheme-css(mode, decls) = {
  let rule(sel, lines) = if lines.len() == 0 { "" } else { sel + " {\n" + lines.join("\n") + "\n}" }
  let on(name) = ":root:where([data-theme=\"" + name + "\"])"
  let off(name) = ":root:where(:not([data-theme=\"" + name + "\"]))"
  let blocks = if mode == "light" {
    (rule(":root", decls.light), rule(on("dark"), decls.dark))
  } else {
    (
      rule(":root", decls.dark),
      if mode == auto {
        let r = rule(off("dark"), decls.light)
        if r != "" { "@media (prefers-color-scheme: light) {\n" + r + "\n}" } else { "" }
      } else { "" },
      rule(on("light"), decls.light),
    )
  }
  let both = rule(":root", decls.both)
  if both != "" {
    blocks.push("@supports (color: light-dark(oklch(0% 0 0), oklch(100% 0 0))) {\n" + both + "\n}")
  }
  blocks.filter(b => b != "").join("\n\n", default: "")
}

#let _mode(t) = {
  if t.mode not in (auto, "light", "dark") { panic("`theme.mode` is auto, \"light\" or \"dark\"") }
  t.mode
}

// `color-scheme`, the palette, and the filters that only dark mode needs.
#let _scheme(t) = {
  let mode = _mode(t)
  let filters = ("code", "diagram")
  let none-of = filters.map(f => "  --" + f + "-filter: none;")
  let dark-of = filters.map(f => "  --" + f + "-filter: var(--" + f + "-filter-dark);")
  let scheme = if mode == auto { "dark light" } else { mode }
  let root = (
    ":root {\n  color-scheme: " + scheme + ";\n}",
    ":root:where([data-theme=\"light\"]) {\n  color-scheme: light;\n}",
    ":root:where([data-theme=\"dark\"]) {\n  color-scheme: dark;\n}",
  ).join("\n\n")
  (
    root
      + "\n\n"
      + _scheme-css(mode, _palette-decls(t))
      + "\n\n"
      + _scheme-css(mode, (light: none-of, dark: dark-of, both: ()))
  )
}

// `--measure: 70%` alone would leave the sidenotes behind, so a percentage also sets the
// ratio they follow.
#let _vars-css(vars) = {
  if vars.len() == 0 { return "" }
  let extra = (:)
  for k in ("measure", "--measure") {
    let v = vars.at(k, default: none)
    let ratio = if type(v) == std.ratio { v / 100% } else if type(v) == str and v.match(regex("^[0-9.]+%$")) != none {
      float(v.trim("%")) / 100
    }
    if ratio != none and "measure-ratio" not in vars and "--measure-ratio" not in vars {
      extra.insert("measure-ratio", ratio)
    }
  }
  ":root {\n" + css-vars(extra + vars) + "\n}"
}

#let _counter-styles = (
  "01": "decimal-leading-zero",
  "1": "decimal",
  "I": "upper-roman",
  "i": "lower-roman",
  "A": "upper-alpha",
  "a": "lower-alpha",
)

/// Parts of the stylesheet, each its own sub-layer (`@layer thyme.tokens`, ...) except `fonts`.
/// -> array
#let stylesheet-modules = ("fonts", "tokens", "base", "components", "print")

#let _modules(which) = {
  if which == true or which == auto {
    stylesheet-modules
  } else if which == false or which == none {
    ()
  } else {
    let which = if type(which) == str { (which,) } else { which }
    for m in which {
      if m not in stylesheet-modules {
        panic("unknown stylesheet module `" + m + "`; the modules are " + stylesheet-modules.join(", "))
      }
    }
    which
  }
}

/// Build the stylesheet of a theme. Every rule sits in a sub-layer of `@layer thyme`, in the
/// order `tokens`, `base`, `components`, `print`, so a site stylesheet outside it wins over
/// every thyme rule, whatever the specificity (`docs/styling.md`).
/// -> str
#let stylesheet-css(
  /// Theme dictionary (`theme-default` or user overrides).
  /// -> dictionary
  theme: theme-default,
  /// `true` for all of `stylesheet-modules`, or an array of names.
  /// -> bool | array
  modules: true,
  /// Where the stylesheet goes in the bundle; font URLs are relative to it.
  /// -> str
  sheet: stylesheet-asset-path,
) = {
  let t = resolve-theme(theme)
  let which = _modules(modules)
  let counter = _counter-styles.at(t.numbering, default: none)
  if counter == none {
    panic("`theme.numbering` is one of " + _counter-styles.keys().join(", "))
  }
  // The parts of the tokens that depend on the theme. The static ones are in `css/tokens.css`.
  let tokens = (
    ":root {\n"
      + _generic.keys().map(k => "  --" + k + ": " + _stack(t, k) + ";").join("\n")
      + "\n  --section-counter: "
      + counter
      + ";\n}",
    _scheme(t),
  )
  // A media query and `@page` cannot read a custom property, so Typst writes them. The rules
  // for either side of the breakpoint are in files of their own.
  let breakpoint = css-value(t.breakpoint)
  let media = (
    base: (("narrow", "<="),),
    components: (("narrow", "<="), ("wide", ">")),
  )
  let module(m) = {
    let css = (read("css/" + m + ".css"),)
    for (part, op) in media.at(m, default: ()) {
      css.push(
        "@media only screen and (width "
          + op
          + " "
          + breakpoint
          + ") {\n"
          + read("css/" + m + "." + part + ".css")
          + "}",
      )
    }
    if m == "print" { css.push("@page {\n  margin: " + css-value(t.print) + ";\n}") }
    css.map(str.trim).join("\n\n")
  }
  let parts = ()
  if "fonts" in which {
    let faces = _resolve-font-faces(t, sheet: sheet)
    if faces != "" { parts.push(faces) }
  }
  let layers = which.filter(m => m != "fonts")
  if layers.len() > 0 {
    parts.push("@layer " + stylesheet-modules.slice(1).map(m => "thyme." + m).join(", ") + ";")
  }
  for m in stylesheet-modules.slice(1) {
    if m in which {
      let css = module(m)
      // The theme's tokens before the static ones, `vars` after them so that they win.
      if m == "tokens" { css = (..tokens, css, _vars-css(t.vars)).filter(s => s != "").join("\n\n") }
      parts.push("@layer thyme." + m + " {\n" + css + "\n}")
    }
  }
  parts.join("\n\n", default: "") + "\n"
}

// The CSS of a post whose `theme` differs from the site's: only the keys it changes, in
// thyme's layer, so the site's own stylesheet keeps the last word.
#let theme-override-css(overrides, base: theme-default) = {
  let o = if overrides == none { (:) } else { overrides }
  let t = resolve-theme(o, base: base)
  let css = ()

  let root = ()
  for kind in _generic.keys() {
    if kind in o or "fonts" in o {
      root.push("--" + kind + ": " + _stack(t, kind) + ";")
    }
  }
  if "numbering" in o {
    root.push("--section-counter: " + _counter-styles.at(t.numbering) + ";")
  }
  if root.len() > 0 { css.push(":root { " + root.join(" ") + " }") }
  let scheme = if "mode" in o { _scheme(t) } else { _scheme-css(_mode(t), _palette-decls(t, only: o)) }
  if scheme != "" { css.push(scheme) }
  let vars = _vars-css(o.at("vars", default: (:)))
  if vars != "" { css.push(vars) }
  let faces = if "fonts" in o { _resolve-font-faces(t) } else { "" }
  let layered = if css.len() > 0 { "@layer thyme.tokens {\n" + css.join("\n") + "\n}" } else { "" }
  let out = (faces, layered).filter(s => s != "")
  if out.len() == 0 { none } else { out.join("\n") }
}

// Compute a deterministic content-addressed `style.css?v=<hash>` href from the rendered CSS.
#let stylesheet-href(root-prefix: "", css: none, theme: theme-default) = {
  let rendered = if css != none { css } else { stylesheet-css(theme: theme) }
  root-prefix + stylesheet-asset-path + "?v=" + short-hash(rendered)
}

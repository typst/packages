#import "theme.typ": native-theme-selection, theme-catalog
#import "units.typ": binding-value, canonical-css-px-string, css-px-number-string, typst-length-to-css-px

#let render-keys = (
  "site-config", "typography", "theme", "appearance", "theme-precedence", "pipeline", "svg-profile",
  "compatibility", "prefer-shoal",
  "id", "diagram-id", "background", "layout", "environment", "drop-native-duplicate-fallbacks",
  "text-measurement", "math-renderer", "container-width", "container-height",
  "fixed-today", "fixed-local-offset-minutes", "resources", "max-layout-work-units", "max-source-bytes",
)

#let dictionary-or-none(value, name) = {
  if value == none {
    none
  } else if type(value) == dictionary {
    value
  } else {
    panic(name + " must be a dictionary")
  }
}

#let profile-field(profile, key, alt: none) = {
  let profile = dictionary-or-none(profile, "merman profile")
  if profile == none {
    none
  } else if key in profile {
    profile.at(key)
  } else if alt != none and alt in profile {
    profile.at(alt)
  } else {
    none
  }
}

#let choose-value(profile-value, direct-value, default: none) = {
  if direct-value != none {
    direct-value
  } else if profile-value != none {
    profile-value
  } else {
    default
  }
}

#let resolve-diagram-id(profile-id, profile-diagram-id, direct-id, direct-diagram-id) = {
  if direct-diagram-id != none {
    direct-diagram-id
  } else if direct-id != none {
    direct-id
  } else if profile-diagram-id != none {
    profile-diagram-id
  } else {
    profile-id
  }
}

#let merge-dict(base, override, name) = {
  let base = dictionary-or-none(base, name)
  let override = dictionary-or-none(override, name)
  if base == none {
    override
  } else if override == none {
    base
  } else {
    (: ..base, ..override)
  }
}

#let validated-profile(profile) = {
  let profile = dictionary-or-none(profile, "merman profile")
  if profile == none {
    none
  } else {
    for key in ("presentation-profile", "presentation_profile") {
      if key in profile {
        panic("merman profile field `" + key + "` was removed; use `theme`")
      }
    }
    for key in ("host-theme", "host_theme") {
      if key in profile {
        panic("merman profile field `" + key + "` was removed; use `theme` or `typography`")
      }
    }
    for key in ("scoped-css", "scoped_css") {
      if key in profile {
        panic(
          "merman profile field `" + key + "` was removed; use `theme`, `site-config`, or `background`",
        )
      }
    }
    for key in ("css-override-policy", "css_override_policy") {
      if key in profile {
        panic(
          "merman profile field `" + key + "` was removed; CSS override policy is restricted to trusted Rust or native CLI hosts",
        )
      }
    }
    for key in ("diagram-theme", "theme-preset", "theme-recipe", "theme-appearance", "theme-variables", "theme-name", "base-theme") {
      if key in profile or key.replace("-", "_") in profile {
        panic("merman profile field `" + key + "` was removed; use `theme`, `appearance`, or `site-config`")
      }
    }
    let allowed = ("options", "figure") + render-keys + render-keys.map(key => key.replace("-", "_"))
    for key in profile.keys() {
      if key not in allowed { panic("unsupported merman profile field: `" + key + "`") }
    }
    profile
  }
}

#let render-shorthands(args) = {
  if args.pos().len() > 0 { panic("merman render settings must be named arguments") }
  let fields = args.named()
  for key in fields.keys() {
    if key not in render-keys { panic("unexpected argument: " + key) }
  }
  fields.pairs().filter(pair => pair.last() != none).to-dict()
}

#let check-raw-options(options, fields, document-context: false) = {
  if options == none { return }
  let conflicts = render-keys.filter(key => key in fields)
  if document-context { conflicts.push("document-context") }
  if conflicts.len() > 0 {
    panic("merman `options` cannot be combined with render shorthands: " + conflicts.join(", "))
  }
}

#let font-descriptor-name(font) = {
  if type(font) == str {
    font
  } else if type(font) == dictionary {
    if "name" not in font or type(font.at("name")) != str {
      panic("merman typography font descriptor must contain a string name")
    }
    font.at("name")
  } else {
    panic("merman typography font must contain only strings or font descriptors")
  }
}

#let font-stack-value(font) = {
  if font == none {
    none
  } else if type(font) == array {
    if font.len() == 0 { none } else { font.map(font-descriptor-name) }
  } else {
    (font-descriptor-name(font),)
  }
}

#let font-size-value(size) = {
  if size == none {
    none
  } else if type(size) == str {
    let canonical = canonical-css-px-string(size, name: "merman typography size")
    float(canonical.slice(0, -2))
  } else if type(size) == length {
    typst-length-to-css-px(size, name: "merman typography size")
  } else if type(size) == int or type(size) == float {
    let _ = css-px-number-string(size, name: "merman typography size")
    size
  } else {
    panic("merman typography size must be a CSS px string, absolute Typst length, or pixel number")
  }
}

#let text-style-from-font(font-family, font-size) = {
  let stack = font-stack-value(font-family)
  let size = font-size-value(font-size)
  if stack == none and size == none {
    none
  } else {
    let out = if stack == none { (:) } else { (font_stack: stack) }
    if size == none { out } else { (: ..out, font_size_px: size) }
  }
}

#let context-text-style(font-family, font-size) = {
  let style = text-style-from-font(font-family, font-size)
  if style != none and "font_size_px" in style {
    style.font_size_px = calc.clamp(style.font_size_px, 10, 24)
  }
  style
}

#let field3(dict, a, b, c) = {
  if dict == none {
    none
  } else if a in dict {
    dict.at(a)
  } else if b in dict {
    dict.at(b)
  } else if c in dict {
    dict.at(c)
  } else {
    none
  }
}

#let typography-text-style(typography) = {
  let typography = dictionary-or-none(typography, "merman typography")
  if typography == none {
    none
  } else {
    let allowed = (
      "font",
      "font-family",
      "font_family",
      "size",
      "font-size",
      "font_size",
    )
    for key in typography.keys() {
      if not allowed.contains(key) {
        panic("unsupported merman typography key: " + key)
      }
    }
    let style = text-style-from-font(
      field3(typography, "font", "font-family", "font_family"),
      field3(typography, "size", "font-size", "font_size"),
    )
    if style != none and "font_size_px" in style and not (10 <= style.font_size_px and style.font_size_px <= 24) {
      panic("merman typography size must be between 10 and 24 CSS px (7.5pt to 18pt)")
    }
    style
  }
}

#let checked-text-style(style) = {
  if style.at("font_stack", default: ()).any(font => font.trim() == "") {
    panic("merman typography font names must not be empty or whitespace")
  }
  style
}

#let css-font-family(font) = {
  let reserved = ("default", "inherit", "initial", "revert", "revert-layer", "unset")
  if (
    font.match(regex("^(?:-?[a-zA-Z_]|--)[a-zA-Z0-9_-]*$")) != none
      and not reserved.contains(lower(font))
  ) {
    return font
  }
  // Either quote can delimit a CSS string. Prefer the one that avoids an escape.
  let quote = if font.contains("\"") and not font.contains("'") { "'" } else { "\"" }
  let escaped = font.replace(regex("[\\p{Cc}\\\\]"), match => {
    let char = match.text
    if char == "\\" {
      "\\" + char
    } else if char == "\u{0}" {
      "\u{fffd}"
    } else {
      "\\" + str(str.to-unicode(char), base: 16) + " "
    }
  }).replace(quote, "\\" + quote)
  quote + escaped + quote
}

#let apply-mermaid-style(site-config, theme, text-style) = {
  if theme == none and text-style.len() == 0 { return site-config }

  let config = if site-config == none { (:) } else { site-config }
  if theme != none { config.insert("theme", theme) }
  if text-style.len() > 0 {
    let variables = dictionary-or-none(
      config.at("themeVariables", default: none),
      "merman site-config.themeVariables",
    )
    let variables = if variables == none { (:) } else { variables }
    if "font_stack" in text-style {
      let family = text-style.font_stack.map(css-font-family).join(", ")
      config.insert("fontFamily", family)
      variables.insert("fontFamily", family)
    }
    if "font_size_px" in text-style {
      variables.insert("fontSize", css-px-number-string(text-style.font_size_px))
    }
    config.insert("themeVariables", variables)
  }
  config
}

#let build-group-options(name, shorthands, profile, direct) = {
  let out = (:)
  for fields in (profile, direct) {
    let group = fields.at(name, default: none)
    if group != none { out = merge-dict(out, group, "merman " + name) }
    for (key, wire-key) in shorthands {
      if key in fields { out.insert(wire-key, fields.at(key)) }
    }
  }
  out
}

#let build-layout-options(profile, direct) = {
  build-group-options(
    "layout",
    (container-width: "container_width", container-height: "container_height", prefer-shoal: "prefer_shoal"),
    profile,
    direct,
  )
}

#let build-resource-options(profile, direct) = {
  let out = (:)
  let limits = (:)
  let shorthands = (max-layout-work-units: "max_layout_work_units", max-source-bytes: "max_source_bytes")
  for fields in (profile, direct) {
    let resources = dictionary-or-none(fields.at("resources", default: none), "merman resources")
    if resources != none {
      out = (: ..out, ..resources)
      limits = merge-dict(limits, resources.at("limits", default: none), "merman resources.limits")
    }
    for (key, wire-key) in shorthands {
      if key in fields { limits.insert(wire-key, fields.at(key)) }
    }
  }
  if limits.len() > 0 { out.insert("limits", limits) }
  out
}

#let mermaid-profile(options: none, figure: none, ..args) = {
  let fields = render-shorthands(args)
  check-raw-options(options, fields)
  (: ..fields, options: options, figure: figure)
}

#let render-config(
  options: none,
  profile: none,
  use-document-context: false,
  context-dark: false,
  context-text-style: none,
  ..args,
) = {
  let profile = validated-profile(profile)
  let direct = render-shorthands(args)
  let defaults = render-keys.map(key => (
    key,
    profile-field(profile, key, alt: key.replace("-", "_")),
  )).filter(pair => pair.last() != none).to-dict()
  let raw-options = choose-value(profile-field(profile, "options"), options)
  if raw-options != none {
    check-raw-options(
      raw-options,
      (: ..defaults, ..direct),
      document-context: use-document-context or context-text-style != none or context-dark,
    )
    return (
      binding_options: binding-value(raw-options),
      infer_context_width: false,
      preset_origin: none,
    )
  }

  let value = key => direct.at(key, default: defaults.at(key, default: none))
  let theme-modifier = key => direct.at(
    key,
    default: if "theme" not in direct { defaults.at(key, default: none) },
  )
  let theme = value("theme")
  let appearance = theme-modifier("appearance")
  let precedence = theme-modifier("theme-precedence")
  if theme != none and type(theme) != dictionary and (type(theme) != str or theme.trim() == "") {
    panic("merman theme must be a non-empty theme ID, Theme v2 document, or theme selection dictionary")
  }
  if appearance != none and appearance not in ("light", "dark") {
    panic("merman appearance must be `light` or `dark`")
  }
  if precedence != none and precedence not in ("host", "source") {
    panic("merman theme-precedence must be `host` or `source`")
  }
  let classic-theme = if type(theme) == str and theme-catalog().mermaid_themes.contains(theme) { theme }
  let native = theme != none and theme != "none" and classic-theme == none
  if not native {
    if appearance != none { panic("merman appearance requires a Merman theme preset or document") }
    if precedence != none { panic("merman theme-precedence requires a Merman theme preset or document") }
  }

  let site-config = dictionary-or-none(value("site-config"), "merman site-config")
  let inferred = if context-text-style == none { (:) } else { checked-text-style(context-text-style) }
  let explicit = checked-text-style(merge-dict(
    merge-dict((:), typography-text-style(defaults.at("typography", default: none)), "merman typography"),
    typography-text-style(direct.at("typography", default: none)),
    "merman typography",
  ))
  let background = value("background")
  if background == "none" { background = "transparent" }
  if context-dark and not native {
    let name = if classic-theme != none { classic-theme } else if site-config != none {
      site-config.at("theme", default: none)
    }
    let dark-variants = (default: "dark", neo: "neo-dark", redux: "redux-dark", redux-color: "redux-dark-color")
    if name == none {
      classic-theme = "redux-dark-color"
    } else if type(name) == str and name in dark-variants {
      classic-theme = dark-variants.at(name)
    } else if background == none and name in ("base", "forest", "neutral") {
      background = white
    }
  }
  let prefer-shoal = value("prefer-shoal")
  if prefer-shoal != none and type(prefer-shoal) != bool {
    panic("merman `prefer-shoal` must be a boolean")
  }
  let compatibility = value("compatibility")
  if compatibility != none and (
    type(compatibility) != str
      or lower(compatibility.trim()) not in ("mermaid-12", "mermaid-13", "mermaid12", "mermaid13", "v12", "v13")
  ) {
    panic("merman `compatibility` must be `mermaid-12` or `mermaid-13`")
  }
  let layout = build-layout-options(defaults, direct)
  let resources = build-resource-options(defaults, direct)
  let svg-profile = value("svg-profile")
  if svg-profile != none and svg-profile not in ("parity", "compact", "auto") {
    panic("merman `svg-profile` must be `parity`, `compact`, or `auto`")
  }
  let binding-options = (
    version: 4,
    fixed_today: value("fixed-today"),
    fixed_local_offset_minutes: value("fixed-local-offset-minutes"),
    site_config: apply-mermaid-style(site-config, classic-theme, if native { (:) } else { (: ..inferred, ..explicit) }),
    layout: layout,
    environment: build-group-options(
      "environment",
      (text-measurement: "text_measurement", math-renderer: "math_renderer"),
      defaults,
      direct,
    ),
    svg: (
      diagram_id: resolve-diagram-id(
        defaults.at("id", default: none),
        defaults.at("diagram-id", default: none),
        direct.at("id", default: none),
        direct.at("diagram-id", default: none),
      ),
      pipeline: choose-value(none, value("pipeline"), default: "resvg-safe"),
      drop_native_duplicate_fallbacks: value("drop-native-duplicate-fallbacks"),
      ..if svg-profile == none { (:) } else { (profile: svg-profile) },
    ),
  )
  if compatibility != none { binding-options.insert("compatibility", compatibility) }
  let preset-origin = none
  if native {
    let selection = native-theme-selection(theme, appearance, precedence, context-dark, inferred, explicit)
    binding-options.insert("theme", selection.theme)
    preset-origin = selection.at("preset_origin", default: none)
  }
  if background != none { binding-options.insert("background", background) }
  if resources.len() > 0 { binding-options.insert("resources", resources) }
  (
    binding_options: binding-value(binding-options),
    infer_context_width: layout.at("container_width", default: none) == none,
    preset_origin: preset-origin,
  )
}

#let config-with-context-width(config, width) = {
  if width == none or not config.infer_context_width {
    config
  } else {
    let binding-options = config.binding_options
    let layout = (: ..binding-options.layout, container_width: width)
    (: ..config, binding_options: (: ..binding-options, layout: layout))
  }
}

#let build-binding-options(..args) = {
  render-config(..args).binding_options
}

#let options-bytes(options) = {
  if options == none {
    bytes(())
  } else {
    bytes(json.encode(options))
  }
}

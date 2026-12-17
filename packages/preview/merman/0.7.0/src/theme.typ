#import "plugin.typ": merman-plugin
#import "units.typ": binding-value

#let theme-operation(operation, input) = {
  let envelope = json(
    merman-plugin.theme_operation_json(bytes(operation), input, bytes(())),
  )
  if envelope.operation != operation {
    panic("merman Typst plugin returned an unexpected theme operation")
  }
  if not envelope.ok { panic(envelope.message) }
  envelope.data.result
}

#let theme-document-value(document) = {
  if type(document) == dictionary and document.at("version", default: none) == 2 and "schema_version" not in document {
    document.insert("schema_version", document.remove("version"))
  }
  document
}

#let resolve-theme(document, appearance: none, auto-fix-contrast: false, expand: false) = {
  let request = (document: theme-document-value(document), auto_fix_contrast: auto-fix-contrast, expand: expand)
  if appearance != none { request.insert("appearance", appearance) }
  theme-operation("resolve-theme", bytes(json.encode(binding-value(request, name: "merman theme"))))
}

#let export-theme-preset(preset-id) = {
  if type(preset-id) != str or preset-id.trim() == "" {
    panic("merman theme preset ID must be a non-empty string")
  }
  theme-operation("export-theme-preset", bytes(preset-id))
}

#let theme-catalog() = {
  let envelope = json(merman-plugin.theme_catalog_json())
  if envelope.operation != "theme-catalog" {
    panic("merman Typst plugin returned an unexpected theme catalog operation")
  }
  if not envelope.ok { panic(envelope.message) }
  envelope.data.result
}

#let prepend-font-stack(preferred, inherited, generic) = {
  let preferred = preferred.dedup(key: lower).filter(font => lower(font) != generic)
  let inherited = inherited.dedup(key: lower)
  let inherited-names = inherited.map(lower)
  let extra = preferred.filter(font => lower(font) not in inherited-names)
  let room = calc.max(0, 8 - inherited.len())
  let extra = extra.slice(0, calc.min(room, extra.len()))
  let leading = preferred.filter(font => lower(font) in inherited-names or font in extra)
  (leading + inherited).dedup(key: lower)
}

#let patch-native-typography(document, preset, inferred-style, explicit-style) = {
  let authored = "typography" in document
  let patch = document.at("typography", default: (:))
  let style = if authored { explicit-style } else { (: ..inferred-style, ..explicit-style) }
  if type(patch) != dictionary or style.len() == 0 { return document }

  let base = if preset == none { (:) } else { export-theme-preset(preset.id).typography }
  let role = patch.at("body_family", default: base.at("body_family", default: "sans"))
  let code-role = patch.at("code_family", default: base.at("code_family", default: "mono"))
  let fallbacks = (sans: ("Arial", "sans-serif"), serif: ("Georgia", "serif"), mono: ("Consolas", "monospace"))
  if "font_stack" in style and type(role) == str and role in fallbacks and not (role == "mono" and code-role == "mono") {
    let inherited = patch.at(role, default: base.at(role, default: fallbacks.at(role)))
    if type(inherited) == array and inherited.all(font => type(font) == str) {
      let stack = prepend-font-stack(style.font_stack, inherited, fallbacks.at(role).last())
      if stack != inherited { patch.insert(role, stack) }
    }
  }
  if "font_size_px" in style and style.font_size_px != patch.at(
    "base_size_px",
    default: base.at("base_size_px", default: 14),
  ) {
    patch.insert("base_size_px", style.font_size_px)
  }
  if patch.len() > 0 { document.insert("typography", patch) }
  document
}

#let native-theme-selection(theme, appearance, precedence, dark, inferred-style, explicit-style) = {
  let theme = theme-document-value(theme)
  let bare-document = type(theme) == dictionary and "schema_version" in theme
  let selection = if type(theme) == str {
    (preset: theme)
  } else if bare-document {
    (document: theme)
  } else {
    theme
  }
  let preset-id = selection.at("preset", default: none)
  let document = theme-document-value(selection.at("document", default: none))
  let from-preset = "preset" in selection
  let from-document = "document" in selection
  if from-preset == from-document { return (theme: theme) }

  let base-id = if from-preset { preset-id } else if type(document) == dictionary {
    document.at("extends", default: none)
  }
  let preset = if type(base-id) == str {
    theme-catalog().presets.find(entry => entry.id == base-id)
  }
  let appearance = if appearance == none { selection.at("appearance", default: none) } else { appearance }
  if appearance == none and "appearance" not in selection and dark {
    let layers = if type(document) == dictionary { document.at("appearances", default: (:)) } else { (:) }
    if (type(layers) == dictionary and "dark" in layers) or (preset != none and "dark" in preset.appearances) {
      appearance = "dark"
    }
  }
  if appearance != none { selection.insert("appearance", appearance) }
  if precedence != none { selection.insert("precedence", precedence) }

  let preset-origin = none
  if from-preset and preset != none and (appearance == none or appearance in preset.appearances) {
    let extension = patch-native-typography(
      (schema_version: 2, id: preset-id, extends: preset-id),
      preset,
      inferred-style,
      explicit-style,
    )
    if "typography" in extension {
      let _ = selection.remove("preset")
      selection.insert("document", extension)
      preset-origin = preset-id
    }
  } else if from-document {
    if type(document) == dictionary {
      document = patch-native-typography(document, preset, inferred-style, explicit-style)
    }
    selection.insert("document", document)
  }
  let value = if type(theme) == str and selection.keys() == ("preset",) {
    theme
  } else if (bare-document or preset-origin != none) and selection.keys() == ("document",) {
    selection.document
  } else {
    selection
  }
  (theme: value, preset_origin: preset-origin)
}

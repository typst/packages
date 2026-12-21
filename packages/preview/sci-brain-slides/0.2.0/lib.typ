// Public entrypoint. Touying remains responsible for slides and reveals.
#import "src/lib.typ": *
#import "src/scale.typ": type-scale
#import "src/palettes/brand.typ": build as brand-palette

// Bind the theme and its components together, including custom brand colors and fonts.
#let setup(theme: "academic", primary: none, font: "DejaVu Sans", text-size: 20pt, sizes: (:)) = {
  assert(theme in themes, message: "theme must be academic, dark, minimal, vibrant, or brand")
  assert(primary == none or theme == "brand", message: "primary requires theme: \"brand\"")
  let valid-font = (type(font) == str and font.len() > 0) or (
    type(font) == array and font.len() > 0 and font.all(f => type(f) == str and f.len() > 0)
  )
  assert(valid-font, message: "font must be a nonempty font name or array of font names")
  let pal = if primary == none { palettes.at(theme) } else { brand-palette(primary) }
  let apply = if primary == none { themes.at(theme) } else { themes.brand.with(primary: primary) }
  let scale = type-scale(text-size: text-size, overrides: sizes)
  (theme: apply.with(sizes: scale, font: font), palette: pal, sizes: scale, font: font,
    gadgets: gadgets(pal, sizes: scale), layouts: layouts(pal, sizes: scale))
}

// Load drawing packages only when these helpers are called.
#let cetz-gadgets(pal) = {
  import "src/gadgets_cetz.typ": make
  make(pal)
}
#let pin-gadgets(pal, sizes: sizes) = {
  import "src/gadgets_pin.typ": make
  make(pal, sizes: sizes)
}
#let chat-gadgets(pal, sizes: sizes) = {
  import "src/gadgets_chat.typ": make
  make(pal, sizes: sizes)
}

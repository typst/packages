// Font roles as fallback lists: the "nice" face first, an embedded face last.
// Typst embeds Libertinus Serif, New Computer Modern (+ Math), and DejaVu Sans Mono,
// so every list degrades to something that exists everywhere with zero install.
// (A Typst package cannot ship fonts; downstream users only have embedded +
//  their own system fonts. Missing first choices just warn and fall back.)

#let default-fonts = (
  body: ("STIX Two Text", "Libertinus Serif"),
  math: ("STIX Two Math", "New Computer Modern Math"),
  heading: ("Optima", "Libertinus Serif"),
  sans: ("Avenir Next", "Libertinus Serif"), // the informal "intuition voice"
  mono: ("Menlo", "DejaVu Sans Mono"),
  cjk: ("Songti SC",), // appended after body/sans for 中文 glyph fallback
)

// The active resolved font map; the document wrapper updates it from `fonts`.
#let active-fonts = state("scholia-fonts", default-fonts)

#let _is-font-spec(x) = (
  (type(x) == str and x.trim().len() > 0)
    or (
      type(x) == dictionary
        and "name" in x
        and type(x.name) == str
        and x.name.trim().len() > 0
        and x.keys().all(k => k in ("name", "covers"))
        and (not ("covers" in x) or x.covers == "latin-in-cjk" or type(x.covers) == regex)
    )
)

// Shallow-merge user overrides over the defaults, normalizing single font
// strings or font descriptor dicts to single-element arrays.
#let resolve-fonts(overrides) = {
  assert(
    overrides == none or type(overrides) == dictionary,
    message: "scholia: `fonts` must be none or a dictionary overriding default-fonts",
  )
  let f = default-fonts
  if overrides != none {
    for (k, v) in overrides {
      assert(
        k in default-fonts,
        message: "scholia: unknown font role `" + k + "` (expected one of: body, math, heading, sans, mono, cjk)",
      )
      assert(
        _is-font-spec(v) or (type(v) == array and (k == "cjk" or v.len() > 0) and v.all(_is-font-spec)),
        message: "scholia: font role `" + k + "` must be a non-empty font string, a font descriptor dictionary `(name: ..., covers: \"latin-in-cjk\" | regex)`, or a non-empty array of them (empty array allowed only for `cjk`)",
      )
      f.insert(k, if type(v) == array { v } else { (v,) })
    }
  }
  f
}

// Immutable design tokens. `auto` falls through; `none` is a real value.
#let inherit(values, fallback) = {
  for value in values { if value != auto { return value } }
  fallback
}

// Package components fit their labels; raw custom nodes keep explicit geometry.
#let flexible-roles = ("token", "token-block", "character", "annotation", "representation",
  "hidden-state", "recurrent-cell", "gate", "attention", "normalization", "projection",
  "activation", "feed-forward", "transformer-stack", "embedding", "prediction", "concatenation", "cache", "matrix-cell", "attention-cell", "mask-blocked")

#let classic = (
  name: "classic",
  scales: (attention: (start: white, end: rgb("afd7e6"), masked: rgb("eceff1"),
    text: auto, contrast: false, mask-stroke: auto,
    legend: [White: 0 · blue: 1 · grey: masked])),
  global: (
    font: "New Computer Modern Math", math-font: auto, math-style: "serif", text-size: 11pt,
    text-fill: auto, fill: white, stroke: 0.8pt + rgb("333333"),
    label-fill: none, radius: 0pt, arrow: true,
    arrow-length: 0.17, arrow-width: 0.075, cell-padding: 0.75em,
    highlight-color: rgb("247b98"), highlight-stroke: 1.6pt,
    dim-text: rgb("bbc1c5"), dim-stroke: 0.6pt + rgb("c9cdd0"),
    dim-fill: auto, highlight-fill: auto,
  ),
  components: (
    neuron: (show-labels: true),
    token: (fill: none),
    "matrix-cell": (fill: none, group-highlight: true),
    "attention-cell": (group-highlight: true),
    character: (fill: none, stroke: 0.45pt + rgb("aeb6bc"), cell-padding: 0.08em),
    annotation: (fill: none, stroke: none),
    representation: (fill: none),
    prediction: (fill: none),
    pooling: (fill: white),
    "mask-blocked": (fill: none, group-highlight: true),
    junction: (fill: rgb("333333")),
    enclosure: (fill: rgb("f6f5fb"), radius: 3pt,
      stroke: (paint: rgb("555555"), thickness: 0.7pt, dash: "dashed")),
  ),
)

// The only sans-serif embedded in the stock CLI. Proportional document fonts
// can be inherited with font: none, without guessing installed font families.
#let minimal = (
  name: "minimal",
  scales: (attention: (start: rgb("f5f8fa"), end: rgb("7b9ead"), masked: rgb("e7ebee"),
    text: auto, contrast: true,
    mask-stroke: (paint: rgb("89949d"), thickness: 0.5pt, dash: "dashed"),
    legend: auto)),
  global: (
    ..classic.global,
    font: "DejaVu Sans Mono", math-font: "New Computer Modern Math",
    math-style: "sans",
    text-fill: rgb("303438"), fill: none, stroke: 0.55pt + rgb("858b90"),
    arrow-length: 0.14, arrow-width: 0.06,
    highlight-color: rgb("286b80"), highlight-stroke: 1.3pt,
    dim-text: rgb("a9aeb2"), dim-stroke: 0.45pt + rgb("d5d8da"),
    dim-fill: rgb("e5e7e9"), highlight-fill: auto, highlight-tint: 15%,
  ),
  components: (
    neuron: (fill: rgb("d0d4d7"), stroke: none, dim-stroke: none, show-labels: false),
    "network-edge": (arrow: false),
    "calculation-edge": (arrow: true),
    "weight-label": (stroke: 0.55pt + rgb("858b90"), radius: 0pt),
    state: (fill: none, stroke: 0.65pt + rgb("636b72")),
    token: (fill: rgb("f1f3f4"), stroke: 0.5pt + rgb("a4adb4"), radius: 1.5pt),
    "token-block": (fill: rgb("f1f3f4"), stroke: 0.5pt + rgb("a4adb4"), radius: 1.5pt),
    character: (fill: none, stroke: 0.4pt + rgb("bdc4ca"), cell-padding: 0.08em),
    "attention-cell": (stroke: 0.45pt + rgb("aeb6bd"), radius: 0pt,
      group-highlight: true, highlight-stroke: 0.85pt),
    "matrix-cell": (fill: rgb("f7f8f9"), stroke: 0.45pt + rgb("aeb6bd"), radius: 0pt,
      dim-fill: rgb("fcfcfd"), group-highlight: true, highlight-stroke: 0.85pt),
    annotation: (fill: none, stroke: none),
    representation: (fill: rgb("f3f5f6"), radius: 1.5pt),
    concatenation: (fill: rgb("f3f5f6"), radius: 1.5pt),
    cache: (fill: rgb("f3f5f6"), radius: 1.5pt),
    "mask-blocked": (fill: rgb("e7ebee"),
      stroke: (paint: rgb("89949d"), thickness: 0.5pt, dash: "dashed"),
      group-highlight: true, highlight-stroke: 0.85pt),
    "hidden-state": (fill: rgb("edf1f3"), radius: 1.5pt),
    "cell-state": (stroke: 0.75pt + rgb("687680")),
    "recurrent-cell": (fill: rgb("edf0f2"), radius: 2pt),
    gate: (fill: rgb("e9edf0"), stroke: 0.6pt + rgb("7d8992"), radius: 2pt),
    operator: (fill: rgb("f8f9fa"), stroke: 0.6pt + rgb("747d84"), radius: 0pt),
    pooling: (fill: rgb("f8f9fa"), stroke: 0.6pt + rgb("747d84")),
    junction: (fill: rgb("59636c"), stroke: none, dim-stroke: none),
    attention: (fill: rgb("eaf0f3"), radius: 2pt),
    normalization: (fill: none, stroke: 0.65pt + rgb("7d8992"), radius: 0pt),
    projection: (fill: rgb("f2f4f5"), radius: 1.5pt),
    activation: (fill: rgb("f6f7f8"), radius: 2pt),
    "feed-forward": (fill: rgb("edf0f2"), radius: 2pt),
    "transformer-stack": (fill: rgb("edf0f2"), radius: 2pt),
    embedding: (fill: rgb("f3f5f6"), radius: 1.5pt),
    prediction: (fill: rgb("f2f4f5"), radius: 1.5pt),
    "cell-enclosure": (fill: none, radius: 3pt,
      stroke: (paint: rgb("a9aeb2"), thickness: 0.55pt, dash: "dashed")),
    enclosure: (fill: none, radius: 3pt,
      stroke: (paint: rgb("a9aeb2"), thickness: 0.55pt, dash: "dashed")),
  ),
)

#let resolve-theme(value) = {
  if type(value) == str {
    assert(value in ("classic", "minimal"), message: "nlpict: unknown theme " + value)
    return if value == "classic" { classic } else { minimal }
  }
  assert(type(value) == dictionary and "global" in value and "components" in value
    and type(value.global) == dictionary and type(value.components) == dictionary,
    message: "nlpict: a theme needs global and components dictionaries")
  assert(value.components.values().all(v => type(v) == dictionary),
    message: "nlpict: theme component properties must be dictionaries")
  value
}

// Merge each component separately so a fill override retains its other tokens.
#let theme(base: minimal, global: (:), components: (:), scales: (:)) = {
  let base = resolve-theme(base)
  assert(type(global) == dictionary and type(components) == dictionary and type(scales) == dictionary
    and (..components.values(), ..scales.values()).all(v => type(v) == dictionary),
    message: "nlpict: theme overrides must be dictionaries")
  let roles = base.components
  for (role, properties) in components { roles.insert(role, (: ..roles.at(role, default: (:)), ..properties)) }
  let palettes = base.at("scales", default: classic.scales)
  for (name, properties) in scales { palettes.insert(name, (: ..palettes.at(name, default: (:)), ..properties)) }
  (..base, global: (: ..base.global, ..global), components: roles, scales: palettes)
}

// Rendering encodings are separate from numerical data. Byte-rounded sRGB
// interpolation preserves the classic attention palette exactly.
#let scale-color(t, name, value, masked: false) = {
  let s = t.at("scales", default: classic.scales).at(name)
  if masked { return s.masked }
  assert(type(value) in (int, float) and 0 <= value and value <= 1,
    message: "nlpict: color scale values must lie between zero and one")
  let start = rgb(s.start).components(alpha: false).map(c => calc.round(c / 100% * 255))
  let end = rgb(s.end).components(alpha: false).map(c => calc.round(c / 100% * 255))
  rgb(..start.zip(end).map(((a, b)) => int(calc.round(a + (b - a) * value))))
}

#let scale-text(t, name, fill) = {
  let s = t.at("scales", default: classic.scales).at(name)
  if s.text != auto { return s.text }
  // Classic inherits document ink as before. Minimal/custom palettes choose
  // black or white from linear luminance, keeping numeric values readable.
  if not s.at("contrast", default: true) { return auto }
  let linear = rgb(fill).components(alpha: false).map(c => {
    let c = c / 100%
    if c <= 0.04045 { c / 12.92 } else { calc.pow((c + 0.055) / 1.055, 2.4) }
  })
  let luminance = linear.zip((0.2126, 0.7152, 0.0722)).map(((c, w)) => c * w).sum()
  if luminance > 0.179 { black } else { white }
}

#let scale-legend(t, name) = {
  let s = t.at("scales", default: classic.scales).at(name)
  if s.legend != auto { return s.legend }
  let swatch(value, label, masked: false) = [
    #box(width: 11pt, height: 8pt, fill: scale-color(t, name, value, masked: masked),
      stroke: if masked { s.mask-stroke } else { 0.4pt + rgb("89949d") })
    #h(2pt)#label
  ]
  text(size: 0.8em, grid(columns: (auto,) * 6, column-gutter: 7pt,
    ..range(5).map(i => swatch(i / 4, str(i / 4))),
    swatch(0, [masked], masked: true)))
}

#let property(theme, role, key, explicit: auto, fallback: none) = inherit((
  explicit,
  theme.components.at(role, default: (:)).at(key, default: auto),
  theme.global.at(key, default: auto),
), fallback)

// Resolve at render time so a diagram's accent also controls its pale surfaces.
// Classic has no tint token and retains the original fill. Explicit fill/none
// overrides win; quantitative encodings bypass this teaching transformation.
#let highlight-surface(theme, role, accent, original) = {
  let fill = property(theme, role, "highlight-fill", fallback: auto)
  if fill != auto { return fill }
  let amount = property(theme, role, "highlight-tint", fallback: none)
  if amount == none { return original }
  assert(type(amount) == ratio and 0% <= amount and amount <= 100%,
    message: "nlpict: highlight-tint must be a percentage between 0% and 100%, or none")
  rgb(..rgb(accent).components(alpha: false).map(c =>
    int(calc.round(255 * ((1 - amount / 100%) + c / 100% * amount / 100%)))))
}

// One wrapper for both pre-render weight measurements and the final renderer.
// `none` means no package font/size override: inherit the document's typography.
#let typography(body, theme: minimal, font: auto, math-font: auto, math-style: auto, text-size: auto, text-fill: auto) = {
  let t = resolve-theme(theme)
  let font = property(t, "diagram", "font", explicit: font, fallback: "New Computer Modern Math")
  let math-font = property(t, "diagram", "math-font", explicit: math-font, fallback: font)
  let math-style = property(t, "diagram", "math-style", explicit: math-style, fallback: "serif")
  assert(math-style in ("serif", "sans"), message: "nlpict: math-style must be serif or sans")
  let size = property(t, "diagram", "text-size", explicit: text-size, fallback: 11pt)
  let fill = property(t, "diagram", "text-fill", explicit: text-fill, fallback: auto)
  let options = (:)
  if font != none { options.insert("font", font) }
  if size != none { options.insert("size", size) }
  if fill != auto and fill != none { options.insert("fill", fill) }
  set text(..options)
  show math.equation: it => {
    set text(..if math-font == none { (:) } else { (font: math-font) })
    if math-style == "sans" { math.sans(it) } else { it }
  }
  body
}

// Per-row marker shape resolution shared by the geoms that draw markers.

#import "./palette.typ": default-shapes, palette-at, spec-palette
#import "./level-resolve.typ": (
  bin-index, discrete-index, is-missing-index, missing-value-of,
)
#import "./late-binding.typ": after-scale-source, apply-after-scale

// Build a function from a data row to its marker shape keyword.
//
// A fixed `shape` parameter wins, then the trained shape scale, then
// "circle". Layer-constant fields are read once, outside the row loop.
#let make-shape-resolver(layer, mapping, ctx) = {
  let shape-param = layer.params.shape
  let shape-pinned = shape-param != auto
  let shape-spec = mapping.at("shape", default: none)
  let shape-col = after-scale-source(shape-spec)
  let shape-trained = ctx.trained.at("shape", default: none)
  let shape-palette = spec-palette(shape-trained, default-shapes)
  let default-shape-kind = if shape-pinned { shape-param } else { "circle" }

  let shape-scale-spec = if shape-trained == none { none } else {
    shape-trained.at("spec", default: none)
  }
  let shape-binned = (
    shape-scale-spec != none and shape-scale-spec.at("binned", default: false)
  )
  let shape-bin-lo = if shape-binned { shape-trained.domain.at(0) } else { 0 }
  let shape-bin-hi = if shape-binned { shape-trained.domain.at(1) } else { 0 }
  let shape-bin-n = if shape-binned {
    shape-scale-spec.at("n-breaks", default: 4)
  } else { 4 }

  row => {
    let shape-kind = if shape-pinned {
      shape-param
    } else if shape-col == none or shape-trained == none {
      default-shape-kind
    } else if shape-trained.type == "identity" {
      let v = row.at(shape-col, default: none)
      if v == none or v == "" { default-shape-kind } else { str(v) }
    } else if shape-binned {
      let raw = row.at(shape-col, default: none)
      if raw == none { default-shape-kind } else {
        palette-at(
          shape-palette,
          bin-index(raw, shape-bin-lo, shape-bin-hi, shape-bin-n),
        )
      }
    } else {
      let idx = discrete-index(
        shape-trained,
        row.at(shape-col, default: none),
      )
      if idx == none { default-shape-kind } else if is-missing-index(
        shape-trained,
        idx,
      ) {
        missing-value-of(shape-trained, "shape", default-shape-kind)
      } else {
        palette-at(shape-palette, idx)
      }
    }
    apply-after-scale(shape-kind, shape-spec, ctx, row)
  }
}

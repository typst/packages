// Compact little-endian binary serialization between Typst and `liquid-glass.wasm`.

#let u8(v) = bytes((calc.clamp(int(v), 0, 255),))
#let u16(v) = int(calc.clamp(int(v), 0, 65535)).to-bytes(size: 2, endian: "little")
#let u32(v) = int(calc.max(0, int(v))).to-bytes(size: 4, endian: "little")
#let f32(v) = float(v).to-bytes(size: 4, endian: "little")

#let to-unit(v) = {
  if type(v) == ratio {
    v / 100%
  } else {
    float(v)
  }
}

#let to-deg(v) = {
  if type(v) == angle {
    v.deg()
  } else {
    float(v)
  }
}

#let to-pt(v) = {
  if type(v) == length {
    v.to-absolute().pt()
  } else {
    float(v)
  }
}

#let color-rgba(c) = {
  let comps = color.rgb(c).components()
  (
    comps.at(0) / 100%,
    comps.at(1) / 100%,
    comps.at(2) / 100%,
    comps.at(3) / 100%,
  )
}

/// Encode 144-byte `GlassParams` header matching `lg-core/src/params.rs`.
#let encode-params(
  canvas-w: 400,
  canvas-h: 240,
  dpr: 2.0,
  page-w: 0.0,
  page-h: 0.0,
  roi-x: 0.0,
  roi-y: 0.0,
  roi-w: 0.0,
  roi-h: 0.0,
  merge-rate: 0.05,
  blur: 12,
  blur-edge: true,
  ref-thickness: 20.0,
  ref-distance: 0.05,
  ref-factor: 1.4,
  dispersion: 7.0,
  tint: rgb(255, 255, 255, 0%),
  fresnel-range: 30.0,
  fresnel-hardness: 20%,
  fresnel-factor: 20%,
  glare-angle: 0deg,
  glare-range: 30.0,
  glare-hardness: 20%,
  glare-convergence: 50%,
  glare-opposite: 80%,
  glare-factor: 90%,
  dark-edge-width: 1.0,
  dark-edge-factor: 60%,
  dark-edge-softness: 0.0,
  dark-edge-fade: 67%,
  dark-edge-range: 75%,
  dark-edge-lighting: 25%,
  shadow-expand: 25.0,
  shadow-factor: 15%,
  shadow-offset: (0pt, 10pt),
  transparent-exterior: true,
  edge: "vector",
  exact-gaussian: false,
) = {
  let (tr, tg, tb, ta) = color-rgba(tint)
  let sdx = to-pt(shadow-offset.at(0))
  let sdy = to-pt(shadow-offset.at(1))
  let edge-id = if edge == "vector" { 1 } else { 0 }

  (
    u32(canvas-w)
    + u32(canvas-h)
    + f32(dpr)
    + f32(page-w)
    + f32(page-h)
    + f32(roi-x)
    + f32(roi-y)
    + f32(roi-w)
    + f32(roi-h)
    + f32(merge-rate)
    + u32(blur)
    + f32(ref-thickness)
    + f32(ref-distance)
    + f32(ref-factor)
    + f32(dispersion)
    + f32(tr)
    + f32(tg)
    + f32(tb)
    + f32(ta)
    + f32(fresnel-range)
    + f32(to-unit(fresnel-hardness))
    + f32(to-unit(fresnel-factor))
    + f32(to-deg(glare-angle))
    + f32(glare-range)
    + f32(to-unit(glare-hardness))
    + f32(to-unit(glare-convergence))
    + f32(to-unit(glare-opposite))
    + f32(to-unit(glare-factor))
    + f32(dark-edge-width)
    + f32(to-unit(dark-edge-factor))
    + f32(dark-edge-softness)
    + f32(to-unit(dark-edge-fade))
    + f32(to-unit(dark-edge-range))
    + f32(to-unit(dark-edge-lighting))
    + f32(shadow-expand)
    + f32(to-unit(shadow-factor))
    + f32(sdx)
    + f32(sdy)
    + bytes((
      if blur-edge { 1 } else { 0 },
      if transparent-exterior { 1 } else { 0 },
      edge-id,
      if exact-gaussian { 1 } else { 0 },
    ))
  )
}

/// Encode one 25-byte `ShapeSpec` record matching `lg-core/src/params.rs`.
#let encode-shape(
  kind: "rect",
  cx: 0.0,
  cy: 0.0,
  width: 100.0,
  height: 100.0,
  radius: 20.0,
  smoothing: 100%,
) = (
  u8(if kind == "circle" { 1 } else { 0 })
  + f32(cx)
  + f32(cy)
  + f32(width)
  + f32(height)
  + f32(radius)
  + f32(to-unit(smoothing))
)

/// Encode a procedural/solid/gradient backdrop specification for `load_procedural`.
#let encode-procedural-backdrop(bg) = {
  if bg == "grid" {
    u8(0)
  } else if bg == "bars" {
    u8(1)
  } else if bg == "half" {
    u8(2)
  } else if type(bg) == color {
    let (r, g, b, _) = color-rgba(bg)
    u8(3) + f32(r) + f32(g) + f32(b)
  } else if type(bg) == gradient {
    // Sample 65 points through Typst's own `gradient.sample(t)` so Oklab / Oklch / HSL /
    // linear-rgb / sharp / repeated color spaces match native Typst PDF shading identically!
    let n = 65
    let stop-bytes = bytes(())
    for i in range(n) {
      let off = i / float(n - 1)
      let (r, g, b, _) = color-rgba(bg.sample(off * 100%))
      stop-bytes += f32(off) + f32(r) + f32(g) + f32(b)
    }
    if bg.kind() == gradient.linear {
      let ang = bg.angle().deg()
      u8(4) + f32(ang) + u8(n) + stop-bytes
    } else if bg.kind() == gradient.radial {
      let ctr = bg.center()
      let cx = ctr.at(0) / 100%
      let cy = ctr.at(1) / 100%
      let rad = bg.radius() / 100%
      u8(5) + f32(cx) + f32(cy) + f32(rad) + u8(n) + stop-bytes
    } else {
      panic("liquid-glass: unsupported gradient kind (use gradient.linear or gradient.radial)")
    }
  } else {
    panic("liquid-glass: unsupported backdrop type: " + str(type(bg)))
  }
}

#let fit-to-id(fit) = {
  if fit == "contain" {
    1
  } else if fit == "stretch" {
    2
  } else {
    0
  }
}

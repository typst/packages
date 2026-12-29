// Core `#liquid-glass` element: auto-sizing layout, ROI coordinate alignment,
// Tier 1/2 WASM rendering (PDF vector G² clip or direct RGBA PNG), Tier 3 pure-vector
// G² fallback via Typst `curve`, and Typst 0.15 HTML target support.

#import "protocol.typ": color-rgba, encode-params, encode-shape, to-pt, to-unit
#import "preset.typ": resolve-style
#import "state.typ": resolve-backdrop-context

/// Compute smooth corner transition parameters [b, c, d, extra] in pure Typst (for vector fallback).
#let _transition(angle) = {
  if angle < 0.0001 {
    return (0.0, 0.0, 0.0, 0.0)
  }
  let sine = calc.sin(angle * 1rad)
  let s2 = calc.sin(angle * 0.5 * 1rad)
  let d = 2.0 * s2 * s2
  let c = d / calc.tan(angle * 1rad)
  let b = 3.0 * d * d / (2.0 * sine * sine * sine)
  (b, c, d, 3.0 * b + c - sine)
}

#let _fit-transition(smoothing, avail) = {
  let lo = 0.0
  let hi = calc.clamp(smoothing, 0.0, 1.0) * calc.pi * 0.25
  if _transition(hi).at(3) <= avail {
    return _transition(hi)
  }
  for _ in range(24) {
    let mid = 0.5 * (lo + hi)
    if _transition(mid).at(3) > avail {
      hi = mid
    } else {
      lo = mid
    }
  }
  _transition(lo)
}

/// Build a pure-Typst vector `curve(...)` with exact G² continuous corners (Tier 3 no-backdrop fallback).
#let draw-vector-g2-glass(w, h, r, smoothing, style) = {
  let hw = w * 0.5
  let hh = h * 0.5
  let rr = calc.clamp(r, 0.0, calc.min(hw, hh))
  let (tr, tg, tb, ta) = color-rgba(style.tint)
  let fill-a = calc.max(ta * 0.65, 0.14)
  let fill-c = rgb(
    int(calc.round(tr * 255)),
    int(calc.round(tg * 255)),
    int(calc.round(tb * 255)),
    int(calc.round(fill-a * 100)) * 1%,
  )
  let stroke-grad = gradient.linear(
    rgb(255, 255, 255, 82%),
    rgb(255, 255, 255, 22%),
    rgb(30, 41, 59, int(calc.round(to-unit(style.dark-edge-factor) * 45)) * 1%),
    rgb(255, 255, 255, 72%),
    angle: style.glare-angle + 45deg,
  )

  if rr < 0.1 {
    return rect(width: w * 1pt, height: h * 1pt, fill: fill-c, stroke: 0.9pt + stroke-grad)
  }

  let k-top = _fit-transition(smoothing, if rr > 0.0 { calc.max(0.0, hw / rr - 1.0) } else { 0.0 })
  let k-side = _fit-transition(smoothing, if rr > 0.0 { calc.max(0.0, hh / rr - 1.0) } else { 0.0 })

  let pt(sx, sy, lx, ly) = ((hw + sx * lx) * 1pt, (hh - sy * ly) * 1pt)
  let top-pt(sx, sy, u, v) = pt(sx, sy, hw - rr * (1.0 + k-top.at(3)) + rr * u, hh - rr * v)
  let side-pt(sx, sy, u, v) = pt(sx, sy, hw - rr * v, hh - rr * (1.0 + k-side.at(3)) + rr * u)

  let from-a = if k-side.at(2) > 0.0 { calc.atan2(k-side.at(1), k-side.at(2)).rad() } else { 0.0 }
  let to-a = calc.pi * 0.5 - (if k-top.at(2) > 0.0 { calc.atan2(k-top.at(1), k-top.at(2)).rad() } else { 0.0 })
  let delta = calc.max(0.0, to-a - from-a)
  let kappa = 4.0 / 3.0 * calc.tan(delta * 0.25 * 1rad) * rr

  let arc-cubic(sx, sy, reverse: false) = {
    let a1 = if reverse { from-a } else { to-a }
    let a2 = if reverse { to-a } else { from-a }
    let sgn = if reverse { 1.0 } else { -1.0 }
    let x1 = hw - rr + rr * calc.cos(a1 * 1rad)
    let y1 = hh - rr + rr * calc.sin(a1 * 1rad)
    let x2 = hw - rr + rr * calc.cos(a2 * 1rad)
    let y2 = hh - rr + rr * calc.sin(a2 * 1rad)
    let c1x = x1 + sgn * (-calc.sin(a1 * 1rad)) * kappa
    let c1y = y1 + sgn * calc.cos(a1 * 1rad) * kappa
    let c2x = x2 - sgn * (-calc.sin(a2 * 1rad)) * kappa
    let c2y = y2 - sgn * calc.cos(a2 * 1rad) * kappa
    curve.cubic(pt(sx, sy, c1x, c1y), pt(sx, sy, c2x, c2y), pt(sx, sy, x2, y2))
  }

  let segs = (curve.move(top-pt(-1.0, 1.0, 0.0, 0.0)),)
  // Top -> TR
  segs.push(curve.line(top-pt(1.0, 1.0, 0.0, 0.0)))
  if k-top.at(2) > 0.0 {
    segs.push(curve.cubic(
      top-pt(1.0, 1.0, 2.0 * k-top.at(0), 0.0),
      top-pt(1.0, 1.0, 3.0 * k-top.at(0), 0.0),
      top-pt(1.0, 1.0, 3.0 * k-top.at(0) + k-top.at(1), k-top.at(2)),
    ))
  }
  if delta > 0.001 { segs.push(arc-cubic(1.0, 1.0, reverse: false)) }
  if k-side.at(2) > 0.0 {
    segs.push(curve.cubic(
      side-pt(1.0, 1.0, 3.0 * k-side.at(0), 0.0),
      side-pt(1.0, 1.0, 2.0 * k-side.at(0), 0.0),
      side-pt(1.0, 1.0, 0.0, 0.0),
    ))
  }
  // Right -> BR
  segs.push(curve.line(side-pt(1.0, -1.0, 0.0, 0.0)))
  if k-side.at(2) > 0.0 {
    segs.push(curve.cubic(
      side-pt(1.0, -1.0, 2.0 * k-side.at(0), 0.0),
      side-pt(1.0, -1.0, 3.0 * k-side.at(0), 0.0),
      side-pt(1.0, -1.0, 3.0 * k-side.at(0) + k-side.at(1), k-side.at(2)),
    ))
  }
  if delta > 0.001 { segs.push(arc-cubic(1.0, -1.0, reverse: true)) }
  if k-top.at(2) > 0.0 {
    segs.push(curve.cubic(
      top-pt(1.0, -1.0, 3.0 * k-top.at(0), 0.0),
      top-pt(1.0, -1.0, 2.0 * k-top.at(0), 0.0),
      top-pt(1.0, -1.0, 0.0, 0.0),
    ))
  }
  // Bottom -> BL
  segs.push(curve.line(top-pt(-1.0, -1.0, 0.0, 0.0)))
  if k-top.at(2) > 0.0 {
    segs.push(curve.cubic(
      top-pt(-1.0, -1.0, 2.0 * k-top.at(0), 0.0),
      top-pt(-1.0, -1.0, 3.0 * k-top.at(0), 0.0),
      top-pt(-1.0, -1.0, 3.0 * k-top.at(0) + k-top.at(1), k-top.at(2)),
    ))
  }
  if delta > 0.001 { segs.push(arc-cubic(-1.0, -1.0, reverse: false)) }
  if k-side.at(2) > 0.0 {
    segs.push(curve.cubic(
      side-pt(-1.0, -1.0, 3.0 * k-side.at(0), 0.0),
      side-pt(-1.0, -1.0, 2.0 * k-side.at(0), 0.0),
      side-pt(-1.0, -1.0, 0.0, 0.0),
    ))
  }
  // Left -> TL
  segs.push(curve.line(side-pt(-1.0, 1.0, 0.0, 0.0)))
  if k-side.at(2) > 0.0 {
    segs.push(curve.cubic(
      side-pt(-1.0, 1.0, 2.0 * k-side.at(0), 0.0),
      side-pt(-1.0, 1.0, 3.0 * k-side.at(0), 0.0),
      side-pt(-1.0, 1.0, 3.0 * k-side.at(0) + k-side.at(1), k-side.at(2)),
    ))
  }
  if delta > 0.001 { segs.push(arc-cubic(-1.0, 1.0, reverse: true)) }
  if k-top.at(2) > 0.0 {
    segs.push(curve.cubic(
      top-pt(-1.0, 1.0, 3.0 * k-top.at(0), 0.0),
      top-pt(-1.0, 1.0, 2.0 * k-top.at(0), 0.0),
      top-pt(-1.0, 1.0, 0.0, 0.0),
    ))
  }
  segs.push(curve.close())

  let sh-a = int(calc.round(to-unit(style.shadow-factor) * 38)) * 1%
  let sdx = style.shadow-offset.at(0)
  let sdy = style.shadow-offset.at(1)
  box(width: w * 1pt, height: h * 1pt)[
    #if sh-a > 0% {
      place(top + left, dx: sdx * 0.35, dy: sdy * 0.35, pdf.artifact(curve(fill: rgb(0, 0, 0, sh-a), stroke: none, ..segs)))
    }
    #place(top + left, pdf.artifact(curve(fill: fill-c, stroke: 0.9pt + stroke-grad, ..segs)))
  ]
}

/// Compute dynamic ROI padding (pt) so blur, refraction, and shadow taper cleanly to alpha=0.
#let compute-roi-pad(style) = {
  let sdx = calc.abs(to-pt(style.shadow-offset.at(0)))
  let sdy = calc.abs(to-pt(style.shadow-offset.at(1)))
  let sh-pad = if to-unit(style.shadow-factor) > 0.001 {
    float(style.shadow-expand) * 2.0 + calc.max(sdx, sdy)
  } else {
    0.0
  }
  let base = calc.max(float(style.blur) * 0.6, float(style.ref-thickness))
  calc.max(20.0, calc.max(base, sh-pad))
}

/// Primary Liquid Glass card / pill / lens component.
#let liquid-glass(
  width: auto,
  height: auto,
  inset: 14pt,
  shape: "rect",
  radius: auto,
  smoothing: auto,
  merge-rate: auto,
  blur: auto,
  blur-edge: auto,
  ref-thickness: auto,
  ref-distance: auto,
  ref-factor: auto,
  dispersion: auto,
  tint: auto,
  fresnel-range: auto,
  fresnel-hardness: auto,
  fresnel-factor: auto,
  glare-angle: auto,
  glare-range: auto,
  glare-hardness: auto,
  glare-convergence: auto,
  glare-opposite: auto,
  glare-factor: auto,
  dark-edge-width: auto,
  dark-edge-factor: auto,
  dark-edge-softness: auto,
  dark-edge-fade: auto,
  dark-edge-range: auto,
  dark-edge-lighting: auto,
  shadow-expand: auto,
  shadow-factor: auto,
  shadow-offset: auto,
  preset: none,
  ppi: auto,
  edge: "vector",
  exact-gaussian: false,
  html-mode: "image",
  body,
) = {
  let style = resolve-style(preset, (
    radius: radius,
    smoothing: smoothing,
    merge-rate: merge-rate,
    blur: blur,
    blur-edge: blur-edge,
    ref-thickness: ref-thickness,
    ref-distance: ref-distance,
    ref-factor: ref-factor,
    dispersion: dispersion,
    tint: tint,
    fresnel-range: fresnel-range,
    fresnel-hardness: fresnel-hardness,
    fresnel-factor: fresnel-factor,
    glare-angle: glare-angle,
    glare-range: glare-range,
    glare-hardness: glare-hardness,
    glare-convergence: glare-convergence,
    glare-opposite: glare-opposite,
    glare-factor: glare-factor,
    dark-edge-width: dark-edge-width,
    dark-edge-factor: dark-edge-factor,
    dark-edge-softness: dark-edge-softness,
    dark-edge-fade: dark-edge-fade,
    dark-edge-range: dark-edge-range,
    dark-edge-lighting: dark-edge-lighting,
    shadow-expand: shadow-expand,
    shadow-factor: shadow-factor,
    shadow-offset: shadow-offset,
  ))

  // Typst 0.15 HTML target branch (checked inside context)
  context {
    let tgt = target()
    if tgt == "html" and html-mode == "css" {
      let (tr, tg, tb, ta) = color-rgba(style.tint)
      let bg-css = "rgba(" + str(calc.round(tr * 255)) + "," + str(calc.round(tg * 255)) + "," + str(calc.round(tb * 255)) + "," + str(calc.round(calc.max(ta, 0.14) * 100) / 100.0) + ")"
      let rad-css = if type(style.radius) == length { str(style.radius.pt()) + "pt" } else if type(style.radius) == ratio and style.radius >= 50% { "9999px" } else { "20pt" }
      let blur-css = str(calc.max(2, calc.round(float(style.blur) * 0.8))) + "px"
      let pad-css = if type(inset) == dictionary {
        let rest = inset.at("rest", default: 0pt)
        let py-t = to-pt(inset.at("top", default: inset.at("y", default: rest)))
        let px-r = to-pt(inset.at("right", default: inset.at("x", default: rest)))
        let py-b = to-pt(inset.at("bottom", default: inset.at("y", default: rest)))
        let px-l = to-pt(inset.at("left", default: inset.at("x", default: rest)))
        str(py-t) + "pt " + str(px-r) + "pt " + str(py-b) + "pt " + str(px-l) + "pt"
      } else {
        str(to-pt(inset)) + "pt"
      }
      let css = (
        "display:inline-block;padding:" + pad-css + ";"
        + "border-radius:" + rad-css + ";"
        + "background:" + bg-css + ";"
        + "backdrop-filter:blur(" + blur-css + ") saturate(160%);"
        + "-webkit-backdrop-filter:blur(" + blur-css + ") saturate(160%);"
        + "border:1px solid rgba(255,255,255,0.55);"
        + "box-shadow:0 8px 28px rgba(0,0,0," + str(calc.round(to-unit(style.shadow-factor) * 100) / 100.0) + "), inset 0 1px 0 rgba(255,255,255,0.7);"
      )
      return html.elem("div", attrs: (class: "liquid-glass", style: css), body)
    }

    let render-paged = layout(avail => context {
      let resolved-w = if width == auto {
        auto
      } else if type(width) == ratio {
        avail.width * (width / 100%)
      } else {
        width.to-absolute()
      }
      let resolved-h = if height == auto {
        auto
      } else if type(height) == ratio {
        avail.height * (height / 100%)
      } else {
        height.to-absolute()
      }

      let inner = block(width: resolved-w, height: resolved-h, inset: inset, body)
      let sz = measure(
        width: if resolved-w == auto { avail.width } else { resolved-w },
        inner,
      )
      let cw = calc.max(sz.width.pt(), 1.0)
      let ch = calc.max(sz.height.pt(), 1.0)
      let r-pt = if type(style.radius) == ratio {
        calc.min(cw, ch) * 0.5 * (style.radius / 100%)
      } else {
        to-pt(style.radius)
      }

      let bctx = resolve-backdrop-context(ppi-override: ppi)

      // Pass 1 of 2-Pass mode: preserve exact layout space while hiding glass overlay
      if bctx.pass-mode == "bg" {
        return hide(box(width: cw * 1pt, height: ch * 1pt, inner))
      }

      // Tier 3: No declared backdrop -> pure Typst G² vector fallback
      if not bctx.has-backdrop {
        return box(width: cw * 1pt, height: ch * 1pt)[
          #place(top + left, draw-vector-g2-glass(cw, ch, r-pt, to-unit(style.smoothing), style))
          #inner
        ]
      }

      // Tier 1 & Tier 2: Optical WASM rendering aligned to exact element position on page/box!
      let pad = compute-roi-pad(style)
      let rw = cw + 2.0 * pad
      let rh = ch + 2.0 * pad
      let dpr = bctx.ppi / 72.0
      let px-w = calc.max(4, calc.round(rw * dpr))
      let px-h = calc.max(4, calc.round(rh * dpr))

      box(width: cw * 1pt, height: ch * 1pt)[
        #context {
          let pos = here().position()
          let rel-x = pos.x.pt() - bctx.origin-x
          let rel-y = pos.y.pt() - bctx.origin-y
          let rx = rel-x - pad
          let ry = rel-y - pad

          let payload = (
            encode-params(
              canvas-w: px-w,
              canvas-h: px-h,
              dpr: dpr,
              page-w: bctx.space-w,
              page-h: bctx.space-h,
              roi-x: rx,
              roi-y: ry,
              roi-w: rw,
              roi-h: rh,
              merge-rate: style.merge-rate,
              blur: style.blur,
              blur-edge: style.blur-edge,
              ref-thickness: style.ref-thickness,
              ref-distance: style.ref-distance,
              ref-factor: style.ref-factor,
              dispersion: style.dispersion,
              tint: style.tint,
              fresnel-range: style.fresnel-range,
              fresnel-hardness: style.fresnel-hardness,
              fresnel-factor: style.fresnel-factor,
              glare-angle: style.glare-angle,
              glare-range: style.glare-range,
              glare-hardness: style.glare-hardness,
              glare-convergence: style.glare-convergence,
              glare-opposite: style.glare-opposite,
              glare-factor: style.glare-factor,
              dark-edge-width: style.dark-edge-width,
              dark-edge-factor: style.dark-edge-factor,
              dark-edge-softness: style.dark-edge-softness,
              dark-edge-fade: style.dark-edge-fade,
              dark-edge-range: style.dark-edge-range,
              dark-edge-lighting: style.dark-edge-lighting,
              shadow-expand: style.shadow-expand,
              shadow-factor: style.shadow-factor,
              shadow-offset: style.shadow-offset,
              transparent-exterior: true,
              edge: edge,
              exact-gaussian: exact-gaussian,
            )
            + encode-shape(
              kind: shape,
              cx: rw * 0.5,
              cy: rh * 0.5,
              width: cw,
              height: ch,
              radius: r-pt,
              smoothing: style.smoothing,
            )
          )

          let raw = (bctx.handle.render_card)(payload)
          let fmt = if edge == "vector" { "svg" } else { "png" }
          place(
            top + left,
            dx: -pad * 1pt,
            dy: -pad * 1pt,
            pdf.artifact(image(raw, format: fmt, width: rw * 1pt, height: rh * 1pt)),
          )
        }
        #place(top + left, inner)
      ]
    })

    if tgt == "html" {
      html.frame(render-paged)
    } else {
      render-paged
    }
  }
}

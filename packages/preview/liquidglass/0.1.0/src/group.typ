// Multi-shape `smin` liquid fusion groups (`#glass-group`, `#glass-rect`, `#glass-circle`).

#import "protocol.typ": encode-params, encode-shape, to-pt, to-unit, u16
#import "preset.typ": resolve-style
#import "state.typ": resolve-backdrop-context
#import "glass.typ": compute-roi-pad, draw-vector-g2-glass

/// Declare a continuous-corner rectangle inside `#glass-group`.
/// `(x, y)` is the center position relative to the group's top-left corner.
#let glass-rect(
  x: 0pt,
  y: 0pt,
  width: 140pt,
  height: 90pt,
  radius: 50%,
  smoothing: 100%,
  inset: 12pt,
  body,
) = (
  _lg-shape: true,
  kind: "rect",
  cx: x,
  cy: y,
  width: width,
  height: height,
  radius: radius,
  smoothing: smoothing,
  inset: inset,
  body: body,
)

/// Declare a circle inside `#glass-group`.
/// `(x, y)` is the center position relative to the group's top-left corner.
#let glass-circle(
  x: 0pt,
  y: 0pt,
  radius: 50pt,
  inset: 8pt,
  body,
) = (
  _lg-shape: true,
  kind: "circle",
  cx: x,
  cy: y,
  width: radius * 2,
  height: radius * 2,
  radius: radius,
  smoothing: 100%,
  inset: inset,
  body: body,
)

/// Render multiple shapes fused with smooth polynomial union (`smin`) in a single shared ROI.
///
/// ```typst
/// #glass-group(
///   width: 320pt, height: 220pt, merge-rate: 0.05,
///   shapes: (
///     glass-circle(x: 110pt, y: 110pt, radius: 60pt)[A],
///     glass-rect(x: 200pt, y: 110pt, width: 150pt, height: 110pt)[B],
///   ),
/// )
/// ```
#let glass-group(
  width: auto,
  height: auto,
  shapes: (),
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
  exact-gaussian: false,
) = {
  assert(shapes.len() > 0, message: "glass-group requires at least one shape in `shapes`")

  let style = resolve-style(preset, (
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

  let render-body = context {
    // Resolve lengths inside `context` so `em` and absolute units both work cleanly
    let resolved-shapes = shapes.map(s => (
      kind: s.kind,
      cx: to-pt(s.cx),
      cy: to-pt(s.cy),
      width: to-pt(s.width),
      height: to-pt(s.height),
      radius: s.radius,
      smoothing: s.smoothing,
      inset: s.inset,
      body: s.body,
    ))

    let max-x = 0.0
    let max-y = 0.0
    for s in resolved-shapes {
      max-x = calc.max(max-x, s.cx + s.width * 0.5)
      max-y = calc.max(max-y, s.cy + s.height * 0.5)
    }
    let gw = if width == auto { calc.max(max-x, 1.0) } else { to-pt(width) }
    let gh = if height == auto { calc.max(max-y, 1.0) } else { to-pt(height) }

    let bctx = resolve-backdrop-context(ppi-override: ppi)
    let overlays = for s in resolved-shapes {
      place(
        top + left,
        dx: (s.cx - s.width * 0.5) * 1pt,
        dy: (s.cy - s.height * 0.5) * 1pt,
        box(width: s.width * 1pt, height: s.height * 1pt, inset: s.inset)[
          #align(center + horizon, s.body)
        ],
      )
    }

    if bctx.pass-mode == "bg" {
      return hide(box(width: gw * 1pt, height: gh * 1pt, overlays))
    }

    if not bctx.has-backdrop {
      return box(width: gw * 1pt, height: gh * 1pt)[
        #for s in resolved-shapes {
          let r-pt = if type(s.radius) == ratio {
            calc.min(s.width, s.height) * 0.5 * (s.radius / 100%)
          } else {
            to-pt(s.radius)
          }
          place(
            top + left,
            dx: (s.cx - s.width * 0.5) * 1pt,
            dy: (s.cy - s.height * 0.5) * 1pt,
            draw-vector-g2-glass(s.width, s.height, r-pt, to-unit(s.smoothing), style),
          )
        }
        #overlays
      ]
    }

    let pad = compute-roi-pad(style)
    let rw = gw + 2.0 * pad
    let rh = gh + 2.0 * pad
    let dpr = bctx.ppi / 72.0
    let px-w = calc.max(4, calc.round(rw * dpr))
    let px-h = calc.max(4, calc.round(rh * dpr))

    box(width: gw * 1pt, height: gh * 1pt)[
      #context {
        let pos = here().position()
        let rel-x = pos.x.pt() - bctx.origin-x
        let rel-y = pos.y.pt() - bctx.origin-y
        let rx = rel-x - pad
        let ry = rel-y - pad

        let shape-bytes = bytes(())
        for s in resolved-shapes {
          let r-pt = if type(s.radius) == ratio {
            calc.min(s.width, s.height) * 0.5 * (s.radius / 100%)
          } else {
            to-pt(s.radius)
          }
          shape-bytes += encode-shape(
            kind: s.kind,
            cx: s.cx + pad,
            cy: s.cy + pad,
            width: s.width,
            height: s.height,
            radius: r-pt,
            smoothing: s.smoothing,
          )
        }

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
            edge: "raster",
            exact-gaussian: exact-gaussian,
          )
          + u16(resolved-shapes.len())
          + shape-bytes
        )

        let raw = (bctx.handle.render_group)(payload)
        place(
          top + left,
          dx: -pad * 1pt,
          dy: -pad * 1pt,
          pdf.artifact(image(raw, format: "png", width: rw * 1pt, height: rh * 1pt)),
        )
      }
      #overlays
    ]
  }

  context {
    if target() == "html" {
      html.frame(render-body)
    } else {
      render-body
    }
  }
}

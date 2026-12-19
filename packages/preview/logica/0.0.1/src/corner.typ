#import "@preview/mannot:0.4.0": core-mark
#import "shared/pdf-copy.typ": copy-layer

#let _align-point = $&$.body.func()

#let _has-layout-break(it) = {
  if type(it) == content {
    if it.func() in (linebreak, _align-point) { return true }
    return it.fields().values().any(_has-layout-break)
  } else if type(it) == array {
    return it.any(_has-layout-break)
  } else if type(it) == dictionary {
    return it.values().any(_has-layout-break)
  }
  false
}

/// Draws top-aligned corner quotes around a single math expression.
///
/// Inherits the surrounding math style. Supports detached measurement.
/// Corners stay at least `0.7em` above the baseline and rise for taller content.
/// Internal line breaks and alignment points are unsupported.
///
/// #example(`$ corner(2^2) quad corner(phi -> psi) $`)
///
/// - body (content): The expression to enclose.
/// -> content
#let corner(body) = {
  assert(
    not _has-layout-break(body),
    message: "corner expects a single math expression; "
      + "put line breaks and alignment points outside the quotes",
  )

  math.class("normal", context {
    let em = 1em.to-absolute()
    let arm = 0.2 * em
    let gap = 0.08 * em
    let min-height = 0.7 * em
    let thickness = 0.045 * em
    let half = thickness / 2
    let stroke = (paint: text.fill, thickness: thickness, cap: "butt", join: "miter")
    let mark(flipped: false) = box(width: arm, height: arm, {
      let x-outer = if flipped { arm - half } else { half }
      let x-inner = if flipped { 0pt } else { arm }
      place(top + left, curve(
        stroke: stroke,
        curve.move((x-outer, arm)),
        curve.line((x-outer, half)),
        curve.line((x-inner, half)),
      ))
    })
    // Keep Unicode text for PDF copying without changing the visible geometry.
    let copy-space(glyph) = box(
      width: arm + gap,
      height: 0pt,
      baseline: bottom,
      place(top + left, dy: -min-height, copy-layer(glyph, em)),
    )
    copy-space(sym.corner.l.t)
    // Detached measurement has no corresponding marker in the document.
    // Emit the same body and spacing, and defer the overlay until actual layout.
    let origin = here()
    [#metadata(origin)<_logica-corner-render>]
    let rendered = query(<_logica-corner-render>).any(it => it.value == origin)
    // A zero-width strut reserves the minimum corner height above the baseline.
    // Mark the whole expression so context-generated content is also labeled.
    let strut = box(width: 0pt, height: min-height, baseline: bottom)
    let body = math.class("normal", body + strut)
    if rendered {
      core-mark(body, overlay: (width, height, _) => {
        box(width: width, height: height, {
          place(top + left, dx: -(arm + gap), mark())
          place(top + right, dx: arm + gap, mark(flipped: true))
        })
      })
    } else {
      body
    }
    copy-space(sym.corner.r.t)
  })
}

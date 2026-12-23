#import "geometry.typ": transform as map-coordinates, clip-segment, clip-segment-ellipse, riemann-heights
#import "drawing.typ": cetz, draw-markers, polyline, _line

// Insets use the plot's resolved options and paint functions.
#let draw-insets(zoom-specs, all-funcs, viewport, axes, s, to-canvas,
                 apply-font, series-paint, is-area-spec) = {
  import cetz.draw: *
  let line = _line
  let (xmin, xmax, ymin, ymax, x-scale, y-scale, width, height) = viewport
  let (draw-x-axis, draw-y-axis, x-axis-y, y-axis-x, x-ticks, y-ticks) = axes
  for zs in zoom-specs {
    // Resolve zoom region: explicit corners or center+size-cm (square on canvas)
    let (zx1, zy1, zx2, zy2) = if "zoom-center" in zs and "zoom-size-cm" in zs {
      let (zcx, zcy) = zs.at("zoom-center")
      let sz = zs.at("zoom-size-cm")
      let hx = sz / (2 * x-scale)
      let hy = sz / (2 * y-scale)
      (zcx - hx, zcy - hy, zcx + hx, zcy + hy)
    } else {
      let r = zs.at("zoom-region")
      (r.at(0), r.at(1), r.at(2), r.at(3))
    }

    let lens-shape  = zs.at("lens-shape", default: "rect")
    let is-circle   = lens-shape == "circle"

    // Canvas coords of the zoom region bounding box.
    // For a circle lens, the spy glass is a true canvas circle covering the
    // region's bounding box, and the inset magnifies uniformly in canvas
    // space (shapes are preserved; a circle stays a circle).
    let (crx1, cry1) = to-canvas(zx1, zy1)
    let (crx2, cry2) = to-canvas(zx2, zy2)
    let lens-cx = (crx1 + crx2) / 2
    let lens-cy = (cry1 + cry2) / 2
    let lens-rx = (crx2 - crx1) / 2
    let lens-ry = (cry2 - cry1) / 2
    let lens-r  = calc.max(lens-rx, lens-ry)

    // Resolve inset size: explicit, magnification-based, or default
    let z-mag  = zs.at("magnification", default: none)
    let zoom-w = if "zoom-width" in zs   { zs.at("zoom-width") }
                 else if z-mag != none   {
                   if is-circle { 2 * lens-r * z-mag }
                   else         { (zx2 - zx1) * x-scale * z-mag }
                 }
                 else                    { 3.5 }
    let zoom-h = if is-circle            { zoom-w }
                 else if "zoom-height" in zs { zs.at("zoom-height") }
                 else if z-mag != none   { (zy2 - zy1) * y-scale * z-mag }
                 else                    { 3.5 }

    // Cap the inset size so it can never dwarf the plot itself
    let size-f = calc.min(1.0, 0.8 * width / zoom-w, 0.8 * height / zoom-h)
    zoom-w = zoom-w * size-f
    zoom-h = zoom-h * size-f

    // Circle lens: widen the effective data region to the circle's bounding
    // box so sampling, grid and mapping cover the whole lens uniformly.
    if is-circle {
      zx1 = xmin + (lens-cx - lens-r) / x-scale
      zx2 = xmin + (lens-cx + lens-r) / x-scale
      zy1 = ymin + (lens-cy - lens-r) / y-scale
      zy2 = ymin + (lens-cy + lens-r) / y-scale
    }

    let do-connect  = zs.at("connect", default: true)
    let accent-col  = zs.at("accent", default: rgb("#4a90d9"))
    let reg-fill    = zs.at("region-fill", default: none)
    let reg-stk     = zs.at("region-stroke", default: accent-col + 0.9pt)
    let box-fill-v  = zs.at("box-fill", default: white)
    let box-stk     = zs.at("box-stroke", default: accent-col + 1pt)
    let conn-stk    = zs.at("connector-stroke", default: (paint: luma(140), thickness: 0.5pt, dash: "dashed"))
    let conn-fill   = zs.at("connector-fill", default: none)
    // Shadow: on by default only for rect with a solid background fill
    let shadow-default = lens-shape != "circle" and box-fill-v != none
    let do-shadow   = zs.at("shadow", default: shadow-default)
    // Grid inside inset: only useful when background is opaque
    let do-igrid    = zs.at("show-inset-grid", default: box-fill-v != none)
    let do-mag      = zs.at("show-magnification", default: false)
    let z-label     = zs.at("label", default: none)

    // Canvas center of the inset box
    let (cix, ciy) = {
      let at-val = zs.at("at", default: auto)
      let margin-x = zoom-w / 2 + 0.2
      let margin-y = zoom-h / 2 + 0.2
      if at-val == auto {
        // Smart default: opposite quadrant from zoom center, kept on canvas
        let nc-x = ((zx1 + zx2) / 2 - xmin) / (xmax - xmin)
        let nc-y = ((zy1 + zy2) / 2 - ymin) / (ymax - ymin)
        let tx = if nc-x > 0.5 { 0.25 } else { 0.75 }
        let ty = if nc-y > 0.5 { 0.25 } else { 0.75 }
        (calc.max(margin-x, calc.min(width - margin-x, width * tx)),
         calc.max(margin-y, calc.min(height - margin-y, height * ty)))
      } else if type(at-val) == str {
        // Named placement keywords: keep inset inside the canvas with margin
        if at-val == "top-right"    { (width  - margin-x, height - margin-y) }
        else if at-val == "top-left"     { (margin-x,          height - margin-y) }
        else if at-val == "bottom-right" { (width  - margin-x, margin-y) }
        else if at-val == "bottom-left"  { (margin-x,          margin-y) }
        else if at-val == "top"          { (width / 2,          height - margin-y) }
        else if at-val == "bottom"       { (width / 2,          margin-y) }
        else if at-val == "left"         { (margin-x,           height / 2) }
        else if at-val == "right"        { (width - margin-x,   height / 2) }
        else { (width * 0.75, height * 0.75) }
      } else {
        to-canvas(at-val.at(0), at-val.at(1))
      }
    }

    let bx1 = cix - zoom-w / 2
    let by1 = ciy - zoom-h / 2
    let bx2 = cix + zoom-w / 2
    let by2 = ciy + zoom-h / 2

    // Connector lines between the spy glass and the inset.
    // Circle: the two external tangent lines of the two circles — they touch
    // both borders exactly and never cross either shape.
    // Rect: two non-crossing corner pairs facing each other.
    if do-connect {
      if is-circle {
        let ins-r = zoom-w / 2
        let ddx = cix - lens-cx
        let ddy = ciy - lens-cy
        let d = calc.sqrt(ddx * ddx + ddy * ddy)
        // Skip when one circle contains the other (no external tangents)
        if d > calc.abs(ins-r - lens-r) + 0.01 {
          let phi  = calc.atan2(ddx, ddy)
          let beta = calc.acos((lens-r - ins-r) / d)
          let tangent-pts = (-1.0, 1.0).map(sgn => {
            let a = phi + sgn * beta
            ((lens-cx + lens-r * calc.cos(a), lens-cy + lens-r * calc.sin(a)),
             (cix     + ins-r  * calc.cos(a), ciy     + ins-r  * calc.sin(a)))
          })
          let ((f1, t1), (f2, t2)) = tangent-pts
          if conn-fill != none {
            line(f1, t1, t2, f2, close: true, fill: conn-fill, stroke: none)
          }
          line(f1, t1, stroke: conn-stk)
          line(f2, t2, stroke: conn-stk)
        }
      } else {
        let ddx = cix - lens-cx
        let ddy = ciy - lens-cy
        let (cf1, cf2, ct1, ct2) = if calc.abs(ddx) >= calc.abs(ddy) {
          if ddx > 0 { ((crx2, cry1), (crx2, cry2), (bx1, by1), (bx1, by2)) }
          else       { ((crx1, cry1), (crx1, cry2), (bx2, by1), (bx2, by2)) }
        } else {
          if ddy > 0 { ((crx1, cry2), (crx2, cry2), (bx1, by1), (bx2, by1)) }
          else       { ((crx1, cry1), (crx2, cry1), (bx1, by2), (bx2, by2)) }
        }
        if conn-fill != none {
          line(cf1, ct1, ct2, cf2, close: true, fill: conn-fill, stroke: none)
        }
        line(cf1, ct1, stroke: conn-stk)
        line(cf2, ct2, stroke: conn-stk)
      }
    }

    // Drop shadow (shape-aware)
    if do-shadow {
      let sh = 0.07
      if lens-shape == "circle" {
        let ic-x = (bx1 + bx2) / 2 + sh
        let ic-y = (by1 + by2) / 2 - sh
        let sh-pts = range(65).map(i => {
          let t = i * 360deg / 64
          (ic-x + zoom-w / 2 * calc.cos(t), ic-y + zoom-h / 2 * calc.sin(t))
        })
        polyline(sh-pts, close: true, fill: luma(185), stroke: none)
      } else {
        rect((bx1 + sh, by1 - sh), (bx2 + sh, by2 - sh), fill: luma(185), stroke: none)
      }
    }

    // Inset background (circle: filled ellipse; rect: filled rectangle)
    if box-fill-v != none {
      if lens-shape == "circle" {
        let ic-x = (bx1 + bx2) / 2
        let ic-y = (by1 + by2) / 2
        let bg-pts = range(65).map(i => {
          let t = i * 360deg / 64
          (ic-x + zoom-w / 2 * calc.cos(t), ic-y + zoom-h / 2 * calc.sin(t))
        })
        polyline(bg-pts, close: true, fill: box-fill-v, stroke: none)
      } else {
        rect((bx1, by1), (bx2, by2), fill: box-fill-v, stroke: none)
      }
    }

    // Subtle grid inside inset aligned to main plot tick spacing
    let ic-cx = (bx1 + bx2) / 2
    let ic-cy = (by1 + by2) / 2
    let ic-rx = zoom-w / 2
    let ic-ry = zoom-h / 2

    if do-igrid {
      let g-stk = luma(210) + 0.4pt
      let gx = calc.ceil(zx1 / x-ticks.step) * x-ticks.step
      while gx <= zx2 + 0.0001 {
        let cx-g = bx1 + (gx - zx1) * zoom-w / (zx2 - zx1)
        if cx-g >= bx1 - 0.001 and cx-g <= bx2 + 0.001 {
          if lens-shape == "circle" {
            let cl = clip-segment-ellipse((cx-g, by1), (cx-g, by2), ic-cx, ic-cy, ic-rx, ic-ry)
            if cl != none { let (p1, p2) = cl; line(p1, p2, stroke: g-stk) }
          } else {
            line((cx-g, by1), (cx-g, by2), stroke: g-stk)
          }
        }
        gx = gx + x-ticks.step
      }
      let gy = calc.ceil(zy1 / y-ticks.step) * y-ticks.step
      while gy <= zy2 + 0.0001 {
        let cy-g = by1 + (gy - zy1) * zoom-h / (zy2 - zy1)
        if cy-g >= by1 - 0.001 and cy-g <= by2 + 0.001 {
          if lens-shape == "circle" {
            let cl = clip-segment-ellipse((bx1, cy-g), (bx2, cy-g), ic-cx, ic-cy, ic-rx, ic-ry)
            if cl != none { let (p1, p2) = cl; line(p1, p2, stroke: g-stk) }
          } else {
            line((bx1, cy-g), (bx2, cy-g), stroke: g-stk)
          }
        }
        gy = gy + y-ticks.step
      }
    }

    // Re-render plot series inside the inset (clipped to circle or rect)
    let z-x-sc = zoom-w / (zx2 - zx1)
    let z-y-sc = zoom-h / (zy2 - zy1)
    let to-zoom = map-coordinates(zx1, zy1, z-x-sc, z-y-sc, left: bx1, bottom: by1)

    // Clip a segment against the inset shape (rect box or circle lens)
    let clip-seg-z(p1, p2) = if lens-shape == "circle" {
      clip-segment-ellipse(p1, p2, ic-cx, ic-cy, ic-rx, ic-ry)
    } else {
      clip-segment(p1, p2, bx1, by1, bx2, by2)
    }
    // Vertical extent of the inset at canvas x — column-wise clipping for
    // area fills (exact for x-monotone bands, including the circle lens).
    let z-band(px) = if lens-shape == "circle" {
      let t = (px - ic-cx) / ic-rx
      if calc.abs(t) >= 0.9995 { none }
      else {
        let h = ic-ry * calc.sqrt(1 - t * t)
        (ic-cy - h, ic-cy + h)
      }
    } else {
      if px < bx1 - 0.0001 or px > bx2 + 0.0001 { none } else { (by1, by2) }
    }
    // Fill the band between two sampled edges given as columns
    // (px, py-top, py-bot); none entries mark breaks and are skipped.
    let fill-band(cols, paint) = {
      let top-pts = ()
      let bot-pts = ()
      for c in cols {
        if c == none { continue }
        let (px, pt, pb) = c
        let b = z-band(px)
        if b == none { continue }
        let (blo, bhi) = b
        top-pts.push((px, calc.max(blo, calc.min(bhi, pt))))
        bot-pts.push((px, calc.max(blo, calc.min(bhi, pb))))
      }
      if top-pts.len() > 1 {
        polyline((top-pts + bot-pts.rev()), close: true, fill: paint, stroke: none)
      }
    }

    // Two passes like the main renderer: area fills first, curves on top.
    for z-pass in ("area", "line") {
    for fs in all-funcs {
      let fs = if type(fs) == function { (fn: fs) } else { fs }
      if (z-pass == "area") != is-area-spec(fs) { continue }
      let fs-stk = fs.at("stroke", default: s.plot.stroke)

      if "fn" in fs {
        let fn-z   = fs.at("fn")
        let z-samp = fs.at("samples", default: s.plot.samples)
        let fs-dom = fs.at("domain", default: none)
        let d1-z   = if fs-dom != none { calc.max(float(fs-dom.at(0)), zx1) } else { zx1 }
        let d2-z   = if fs-dom != none { calc.min(float(fs-dom.at(1)), zx2) } else { zx2 }
        if d1-z < d2-z {
          let stp-z = (d2-z - d1-z) / z-samp
          let z-pts = ()
          for i in range(z-samp + 1) {
            let xv = d1-z + i * stp-z
            let yv = fn-z(xv)
            if yv != none and not float(yv).is-nan() {
              z-pts.push(to-zoom(xv, float(yv)))
            } else {
              z-pts.push(none)
            }
          }
          for j in range(z-pts.len() - 1) {
            let p1 = z-pts.at(j)
            let p2 = z-pts.at(j + 1)
            if p1 != none and p2 != none {
              let cl = clip-seg-z(p1, p2)
              if cl != none {
                let (cp1, cp2) = cl
                line(cp1, cp2, stroke: fs-stk)
              }
            }
          }
        }

      } else if "points" in fs {
        let pts-z    = fs.at("points")
        let conn-z   = fs.at("connect", default: true)
        let canvas-z = ()
        for pt in pts-z {
          let (xv, yv) = pt
          let in-zx = xv >= zx1 - 0.0001 and xv <= zx2 + 0.0001
          let in-zy = yv >= zy1 - 0.0001 and yv <= zy2 + 0.0001
          if in-zx and in-zy {
            canvas-z.push(to-zoom(xv, yv))
          }
        }
        if conn-z and canvas-z.len() > 1 {
          polyline(canvas-z, stroke: fs-stk)
        }
        let mk-z = fs.at("mark", default: "none")
        if mk-z != "none" {
          draw-markers(canvas-z, mk-z,
            fs.at("mark-size",   default: s.marker.size),
            fs.at("mark-fill",   default: s.marker.fill),
            fs.at("mark-stroke", default: s.marker.stroke))
        }

      // ── Fill below a curve (fill-area) ───────────────────────────────
      } else if "fill" in fs {
        let fill-fn  = fs.at("fill")
        let baseline = float(fs.at("baseline", default: 0.0))
        let (fd1, fd2) = fs.at("domain", default: (xmin, xmax))
        let fd1 = calc.max(float(fd1), zx1)
        let fd2 = calc.min(float(fd2), zx2)
        let n-samp = fs.at("samples", default: 80)
        if fd2 - fd1 > 1e-9 {
          let stp = (fd2 - fd1) / n-samp
          let cols = range(n-samp + 1).map(i => {
            let x = fd1 + i * stp
            let y = fill-fn(x)
            if y == none or float(y).is-nan() { none }
            else {
              let (px, pt) = to-zoom(x, float(y))
              let (_, pb) = to-zoom(x, baseline)
              (px, pt, pb)
            }
          })
          fill-band(cols, series-paint(fs, fs.at("color", default: luma(220))))
        }

      // ── Fill between two curves (area-between) ───────────────────────
      } else if "fill-between" in fs or "fill-fn1" in fs {
        let (fn1, fn2) = if "fill-between" in fs { fs.at("fill-between") }
          else { (fs.at("fill-fn1"), fs.at("fill-fn2", default: x => 0.0)) }
        let (fd1, fd2) = fs.at("domain", default: (xmin, xmax))
        let fd1 = calc.max(float(fd1), zx1)
        let fd2 = calc.min(float(fd2), zx2)
        let n-samp = fs.at("samples", default: 80)
        if fd2 - fd1 > 1e-9 {
          let stp = (fd2 - fd1) / n-samp
          let cols = range(n-samp + 1).map(i => {
            let x = fd1 + i * stp
            let y1 = fn1(x)
            let y2 = fn2(x)
            if (y1 == none or float(y1).is-nan()
                or y2 == none or float(y2).is-nan()) { none }
            else {
              let (px, pt) = to-zoom(x, calc.max(float(y1), float(y2)))
              let (_, pb) = to-zoom(x, calc.min(float(y1), float(y2)))
              (px, pt, pb)
            }
          })
          fill-band(cols, series-paint(fs,
            fs.at("color", default: fs.at("fill", default: luma(220)))))
        }

      // ── Riemann rectangles ───────────────────────────────────────────
      } else if "riemann" in fs {
        let r-fn = fs.at("riemann")
        let (rd1, rd2) = fs.at("domain", default: (xmin, xmax))
        let r-method = fs.at("method", default: "right")
        let r-base = float(fs.at("baseline", default: 0.0))
        let rect-stk = fs.at("stroke", default: luma(80) + 0.6pt)
        let paint = series-paint(fs, fs.at("color", default: luma(220)))
        for r in riemann-heights(r-fn, rd1, rd2, fs.at("n", default: 4),
                                 r-method, fs.at("samples", default: 20)) {
          if r.y == none { continue }
          let xl-c = calc.max(float(r.xl), zx1)
          let xr-c = calc.min(float(r.xr), zx2)
          if xr-c - xl-c <= 1e-9 { continue }
          let (pxl, pyb) = to-zoom(xl-c, r-base)
          let (pxr, pyt) = to-zoom(xr-c, r.y)
          // Fill: column-clipped band across the rectangle
          let m = 16
          fill-band(range(m + 1).map(j =>
            (pxl + j * (pxr - pxl) / m, pyt, pyb)), paint)
          // Border: the four edges, segment-clipped to the inset shape
          for (p1, p2) in (
            ((pxl, pyb), (pxl, pyt)), ((pxl, pyt), (pxr, pyt)),
            ((pxr, pyt), (pxr, pyb)), ((pxr, pyb), (pxl, pyb)),
          ) {
            let cl = clip-seg-z(p1, p2)
            if cl != none { line(cl.at(0), cl.at(1), stroke: rect-stk) }
          }
        }

      // ── Closed parametric fill (fill-closed) ─────────────────────────
      } else if "fill-closed" in fs {
        let (par-x, par-y) = fs.at("fill-closed")
        let (t1, t2) = fs.at("domain", default: (0.0, 1.0))
        let n-samp = fs.at("samples", default: 80)
        let stp = (t2 - t1) / n-samp
        let pts = ()
        for i in range(n-samp + 1) {
          let t = t1 + i * stp
          let px-d = par-x(t)
          let py-d = par-y(t)
          if (px-d == none or py-d == none
              or float(px-d).is-nan() or float(py-d).is-nan()) { continue }
          let (px, py) = to-zoom(float(px-d), float(py-d))
          // Cheap clip: clamp into the inset (radially for the circle
          // lens), mirroring the clamp-x/clamp-y clip of the main renderer.
          pts.push(if lens-shape == "circle" {
            let dx = (px - ic-cx) / ic-rx
            let dy = (py - ic-cy) / ic-ry
            let d = calc.sqrt(dx * dx + dy * dy)
            if d <= 1.0 { (px, py) }
            else { (ic-cx + dx / d * ic-rx, ic-cy + dy / d * ic-ry) }
          } else {
            (calc.max(bx1, calc.min(bx2, px)), calc.max(by1, calc.min(by2, py)))
          })
        }
        if pts.len() > 2 {
          polyline(pts, close: true,
            fill: series-paint(fs, fs.at("color", default: luma(220))), stroke: none)
        }

      // ── Reference lines ──────────────────────────────────────────────
      } else if "vline" in fs {
        let x0 = fs.at("vline")
        let cl = clip-seg-z(
          to-zoom(x0, fs.at("ymin", default: ymin)),
          to-zoom(x0, fs.at("ymax", default: ymax)))
        if cl != none { line(cl.at(0), cl.at(1), stroke: fs-stk) }

      } else if "hline" in fs {
        let y0 = fs.at("hline")
        let cl = clip-seg-z(
          to-zoom(fs.at("xmin", default: xmin), y0),
          to-zoom(fs.at("xmax", default: xmax), y0))
        if cl != none { line(cl.at(0), cl.at(1), stroke: fs-stk) }

      // ── Parametric curve ─────────────────────────────────────────────
      } else if "parametric" in fs {
        let (par-x, par-y) = fs.at("parametric")
        let (t1, t2) = fs.at("domain", default: (0.0, 1.0))
        let n-samp = fs.at("samples", default: 100)
        let stp = (t2 - t1) / n-samp
        let prev = none
        for i in range(n-samp + 1) {
          let t = t1 + i * stp
          let px-d = par-x(t)
          let py-d = par-y(t)
          let p = if (px-d == none or py-d == none
              or float(px-d).is-nan() or float(py-d).is-nan()) { none }
            else { to-zoom(float(px-d), float(py-d)) }
          if prev != none and p != none {
            let cl = clip-seg-z(prev, p)
            if cl != none { line(cl.at(0), cl.at(1), stroke: fs-stk) }
          }
          prev = p
        }
      }
    }
    }  // end area/line inset passes

    // Draw axis lines inside the inset if they pass through the zoom region
    let draw-inset-line(p1, p2) = {
      let cl = clip-seg-z(p1, p2)
      if cl != none { let (cp1, cp2) = cl; line(cp1, cp2, stroke: s.axis.stroke) }
    }
    // X-axis
    if draw-x-axis and x-axis-y >= zy1 - 0.0001 and x-axis-y <= zy2 + 0.0001 {
      let (_, y-ax-z) = to-zoom(zx1, x-axis-y)
      draw-inset-line((bx1, y-ax-z), (bx2, y-ax-z))
    }
    // Y-axis
    if draw-y-axis and y-axis-x >= zx1 - 0.0001 and y-axis-x <= zx2 + 0.0001 {
      let (x-ax-z, _) = to-zoom(y-axis-x, zy1)
      draw-inset-line((x-ax-z, by1), (x-ax-z, by2))
    }

    // Spy glass shape on the main plot (drawn on top of all content)
    if lens-shape == "circle" {
      let n-c = 64
      let circ-pts = range(n-c + 1).map(i => {
        let t = i * 360deg / n-c
        (lens-cx + lens-r * calc.cos(t), lens-cy + lens-r * calc.sin(t))
      })
      polyline(circ-pts, close: true, stroke: reg-stk, fill: reg-fill)
    } else {
      rect((crx1, cry1), (crx2, cry2), stroke: reg-stk, fill: reg-fill)
    }

    // Inset border
    if lens-shape == "circle" {
      let ic-x = (bx1 + bx2) / 2
      let ic-y = (by1 + by2) / 2
      let n-c = 64
      let circ-pts = range(n-c + 1).map(i => {
        let t = i * 360deg / n-c
        (ic-x + zoom-w / 2 * calc.cos(t), ic-y + zoom-h / 2 * calc.sin(t))
      })
      polyline(circ-pts, close: true, fill: none, stroke: box-stk)
    } else {
      rect((bx1, by1), (bx2, by2), fill: none, stroke: box-stk)
    }

    // Optional label / magnification factor
    let eff-lbl = if z-label != none {
      z-label
    } else if do-mag {
      let mag-v = calc.round(z-x-sc / x-scale * 10) / 10
      text(size: 7pt, fill: accent-col)[×#mag-v]
    } else { none }
    if eff-lbl != none {
      if is-circle {
        // Top of the circle, inside the border
        content(((bx1 + bx2) / 2, by2 - 0.12), apply-font(eff-lbl), anchor: "north")
      } else {
        content((bx1 + 0.12, by2 - 0.06), apply-font(eff-lbl), anchor: "north-west")
      }
    }
  }
}

// A comic-style portrait: head and shoulders of a person.
//
// Frame: x from -1.05 to 1.05, y from -1.75 to 1.0. The head is drawn in its
// own units (face about -0.84 … 0.84 × -1.02 … 1.02) and placed by head().
#import "geometry.typ": smooth, ellipse-pts, fill-part, line-part, merged, place-parts, navy

#let mirror(p) = p.map(((x, y)) => (-x, y))

/// Returns the list of parts of one portrait.
/// All values are already checked and resolved (colours, not names).
#let drawing-parts(
  hair: "short", h: rgb("#6b4529"), hf: rgb("#f5cfae"), shirt: rgb("#3f6f9a"),
  extras: (), top: "t-shirt", expression: "happy", age: "child", iris: rgb("#4a2d1a"),
) = {
  let adult = age != "child"
  let senior = age == "senior"
  let k = 0.05
  let body-part(p, c) = fill-part(p, c, s: navy, w: k)
  let q = if adult { 0.6 } else { 0.66 }
  let head-y = (if adult { 0.15 } else { 0.06 }) - (if hair in ("curls", "afro") { 0.1 } else { 0 })
  let head(t) = place-parts(t, x: 0, y: head-y, q: q)
  let kq = k/q
  let head-part(p, c) = fill-part(p, c, s: navy, w: kq)
  let accent = shirt.rotate(150deg).lighten(25%)
  let has(e) = e in extras
  let has-cap = has("cap")
  let has-headscarf = has("headscarf")
  // Face shape: adults narrower and longer, with smaller eyes
  let fx = if adult { 0.92 } else { 1 }
  let fy = if adult { 1.07 } else { 1 }
  let F(p) = p.map(((x, y)) => (x*fx, y*fy))
  let eye-scale = if adult { 0.8 } else { 1 }
  let brow-color = h.darken(if h.to-hex() == "#e0b659" or hair == "bald" { 25% } else { 12% })
  let mouth-red = rgb("#8c2f2c"); let mouth-edge = rgb("#6d2320")

  // ── Hair and headscarf behind the body ──
  if has-headscarf {
    head(head-part(smooth(((-1.0, 0.5), (-1.16, -0.3), (-1.25, -1.15), (0, -1.5), (1.25, -1.15), (1.16, -0.3), (1.0, 0.5), (0.62, 1.12), (0, 1.3), (-0.62, 1.12)), closed: true), accent))
  } else if hair == "long" {
    head(head-part(smooth(((-1.0, 0.4), (-1.12, -0.5), (-1.1, -1.3), (0, -1.55), (1.1, -1.3), (1.12, -0.5), (1.0, 0.4), (0, 1.1)), closed: true), h.darken(14%)))
  } else if hair == "ponytail" and not has-cap {
    head({
      head-part(smooth(((0.5, 0.95), (1.05, 0.8), (1.3, 0.15), (1.24, -0.7), (1.06, -1.25), (0.94, -0.6), (0.92, 0.1), (0.68, 0.55)), closed: true), h)
      line-part(smooth(((1.1, 0.4), (1.16, -0.2), (1.1, -0.8))), h.lighten(26%), w: 0.055)
      head-part(ellipse-pts(1.1, 0.6, 0.13, 0.16, n: 18), accent)
    })
  }

  // ── Upper body ──
  let breadth = if adult { 1.04 } else { 0.94 }
  let left = smooth(((-0.24, -0.62), (-0.62, -0.76), (-0.9*breadth, -0.96), (-1.0*breadth, -1.3), (-1.02*breadth, -1.72)))
  let torso = left + mirror(left).rev()
  body-part(torso, shirt)
  let shade = shirt.darken(15%)
  fill-part(smooth(((0.52, -0.76), (0.82*breadth, -0.94), (0.91*breadth, -1.3), (0.93*breadth, -1.7))) + smooth(((0.5, -1.7), (0.62, -1.2), (0.52, -0.76))), shade)
  for v in (-1, 1) { line-part(smooth(((v*0.6*breadth, -1.12), (v*0.66*breadth, -1.4), (v*0.66*breadth, -1.71))), navy, w: 0.04) }

  // ── Neck ──
  let neck = smooth(((-0.2, -0.3), (-0.2, -0.6), (-0.31, -0.71), (0, -0.88), (0.31, -0.71), (0.2, -0.6), (0.2, -0.3)), closed: true, n: 5)
  if top == "hoodie" {
    body-part(smooth(((-0.3, -0.5), (-0.56, -0.62), (-0.5, -0.84), (0, -1.06), (0.5, -0.84), (0.56, -0.62), (0.3, -0.5)), closed: true, n: 6), shirt.lighten(10%))
  }
  fill-part(neck, hf.darken(6%), s: navy, w: k)
  fill-part(smooth(((-0.18, -0.5), (0.18, -0.5), (0.2, -0.62), (0, -0.74), (-0.2, -0.62)), closed: true, n: 4), hf.darken(17%))
  let neckline = smooth(((-0.32, -0.68), (-0.2, -0.82), (0, -0.89), (0.2, -0.82), (0.32, -0.68)))
  let stripe(y0, y1, clear) = fill-part(((-0.63*breadth, y0), (0.63*breadth, y0), (0.645*breadth, y1), (-0.645*breadth, y1)), white.transparentize(clear))
  if top == "hoodie" {
    line-part(smooth(((-0.34, -0.7), (0, -0.93), (0.34, -0.7))), navy, w: k)
    for v in (-1, 1) { line-part(smooth(((v*0.13, -0.95), (v*0.16, -1.15), (v*0.13, -1.34))), navy, w: 0.05); line-part(smooth(((v*0.13, -0.95), (v*0.16, -1.15), (v*0.13, -1.34))), white, w: 0.028) }
    line-part(smooth(((-0.42, -1.71), (-0.34, -1.5), (0.34, -1.5), (0.42, -1.71))), shirt.darken(32%), w: 0.026)
  } else if top == "shirt" {
    line-part(((0, -0.9), (0, -1.71)), shirt.darken(38%), w: 0.022)
    for v in (-1, 1) { body-part(((v*0.2, -0.56), (v*0.4, -0.72), (v*0.3, -1.0), (0, -0.86)), shirt.lighten(22%)) }
    for y in (-1.1, -1.34, -1.58) { fill-part(ellipse-pts(0.0, y, 0.035, 0.035, n: 12), white, s: navy, w: 0.014) }
  } else if top == "blazer" {
    // Shirt in the V, collar, lapels
    let shirt-white = rgb("#f4f2ec")
    body-part(((-0.28, -0.64), (0.28, -0.64), (0, -1.36)), shirt-white)
    line-part(smooth(((-0.22, -0.66), (0, -0.78), (0.22, -0.66))), navy, w: 0.035)
    for v in (-1, 1) { body-part(((v*0.26, -0.68), (v*0.5, -0.84), (v*0.37, -0.98), (v*0.45, -1.06), (0, -1.42)), shirt.darken(10%)) }
    fill-part(ellipse-pts(0.0, -1.6, 0.04, 0.04, n: 12), shirt.darken(45%))
  } else if top == "sweater" {
    line-part(neckline, navy, w: 0.13)
    line-part(neckline, shirt.darken(14%), w: 0.085)
    line-part(smooth(((-0.63*breadth, -1.6), (0, -1.63), (0.63*breadth, -1.6))), shirt.darken(22%), w: 0.022)
  } else {
    line-part(neckline, navy, w: 0.1)
    line-part(neckline, shirt.lighten(30%), w: 0.05)
    if top == "stripes" { for (y0, y1) in ((-1.02, -1.13), (-1.25, -1.36), (-1.48, -1.59)) { stripe(y0, y1, 12%) } }
    else { stripe(-1.22, -1.4, 10%) }
  }
  if has("tie") {
    let c = shirt.rotate(150deg).darken(12%)
    body-part(((-0.07, -0.84), (0.07, -0.84), (0.055, -0.96), (-0.055, -0.96)), c)
    body-part(((-0.055, -0.96), (0.055, -0.96), (0.11, -1.38), (0, -1.5), (-0.11, -1.38)), c)
  }
  if has("scarf") {
    body-part(smooth(((-0.44, -0.58), (0, -0.7), (0.44, -0.58), (0.5, -0.78), (0, -0.96), (-0.5, -0.78)), closed: true, n: 5), accent)
    body-part(((0.14, -0.86), (0.38, -0.88), (0.42, -1.46), (0.18, -1.5)), accent.darken(8%))
    for x in (0.22, 0.29, 0.36) { line-part(((x + 0.01, -1.5), (x + 0.02, -1.58)), accent.darken(20%), w: 0.025) }
    line-part(smooth(((-0.4, -0.72), (0, -0.83), (0.4, -0.72))), accent.darken(18%), w: 0.025)
  }

  // ── Braids in front of the shoulders ──
  if not has-headscarf and hair == "braids" {
    for v in (-1, 1) {
      head({
        head-part(smooth(((1.0, 0.18), (1.42, 0.2), (1.62, -0.3), (1.5, -0.95), (1.2, -1.3), (1.16, -0.85), (1.0, -0.4)), closed: true).map(((x, y)) => (v*x*0.93, y)), h)
        line-part(smooth(((1.2, 0.0), (1.36, -0.35), (1.28, -0.85))).map(((x, y)) => (v*x*0.93, y)), h.lighten(26%), w: 0.05)
        head-part(ellipse-pts(v*0.95, 0.06, 0.15, 0.19, n: 18), accent)
      })
    }
  }

  // ── Head ──
  head({
    let face = F(smooth(((-0.84, 0.25), (-0.8, -0.3), (-0.5, -0.82), (0, -1.02), (0.5, -0.82), (0.8, -0.3), (0.84, 0.25), (0.6, 0.85), (0, 1.02), (-0.6, 0.85)), closed: true))
    // Hair behind the head
    if not has-headscarf {
      if hair == "curls" {
        merged(range(11).map(i => { let w = -18deg + i*21.6deg; (ellipse-pts(0.86*calc.cos(w), 0.3 + 0.82*calc.sin(w), 0.34, 0.33, n: 18), h) }), navy, kq)
      } else if hair == "afro" {
        merged(range(15).map(i => { let w = -40deg + i*18.5deg; (ellipse-pts(1.02*calc.cos(w), 0.3 + 0.92*calc.sin(w), 0.36, 0.34, n: 18), h) }) + ((ellipse-pts(0, 0.3, 1.1, 1.0), h),), navy, kq)
      } else if hair == "bun" {
        head-part(ellipse-pts(0, 1.38, 0.42, 0.36), h); line-part(smooth(((-0.26, 1.34), (0, 1.5), (0.26, 1.4))), h.darken(30%), w: 0.045); head-part(ellipse-pts(0, 0.25, 0.98, 0.95), h)
      } else if hair == "bob" {
        head-part(smooth(((-1.0, 0.45), (-1.08, -0.3), (-1.02, -0.8), (-0.6, -0.86), (0, -0.8), (0.6, -0.86), (1.02, -0.8), (1.08, -0.3), (1.0, 0.45), (0, 1.12)), closed: true), h.darken(14%))
      } else if hair not in ("long", "bald") { head-part(F(ellipse-pts(0, 0.22, 0.95, 0.93)), h) }
      // Ears
      for v in (-1, 1) { head-part(ellipse-pts(v*0.86*fx, -0.1, 0.15, 0.22), hf); line-part(smooth(((v*0.9*fx, 0.02), (v*0.94*fx, -0.1), (v*0.86*fx, -0.2))), hf.darken(35%), w: 0.045) }
      if has("earrings") { for v in (-1, 1) { fill-part(ellipse-pts(v*0.88*fx, -0.37, 0.065, 0.065, n: 14), rgb("#e2b43c"), s: navy, w: 0.03) } }
    }
    fill-part(face, hf, s: navy, w: kq)
    fill-part(F(smooth(((0.84, 0.25), (0.8, -0.3), (0.5, -0.82), (0.0, -1.02), (0.3, -0.72), (0.58, -0.25), (0.66, 0.3)), closed: true)), hf.darken(9%))

    // Beard below the facial features
    if has("beard") {
      // Full beard: follows sideburns and jaw, leaves cheeks and mouth free.
      // Inner edge: sideburns, an arc below the cheeks to the moustache, around the mouth.
      let right = ((0.88, 0.12), (0.86, -0.3), (0.62, -0.84), (0.32, -1.06), (0, -1.14))
      let inner = ((0.72, 0.1), (0.68, -0.18), (0.56, -0.4), (0.4, -0.5), (0.34, -0.44), (0.18, -0.4), (0, -0.39))
      let jaw = F(smooth(mirror(right).slice(0, -1) + right.rev(), n: 6))
      let upper = F(smooth(mirror(inner) + inner.rev().slice(1), n: 6))
      let beard-shape = jaw + upper.rev()
      fill-part(beard-shape, h, s: navy, w: kq)
      // Mouth opening in the beard
      fill-part(F(smooth(((-0.3, -0.47), (0, -0.5), (0.3, -0.47), (0.26, -0.62), (0, -0.7), (-0.26, -0.62)), closed: true, n: 5)), hf.darken(4%))
      // Shade at the bottom, tufts as fine strokes
      fill-part(F(smooth(((-0.8, -0.4), (-0.56, -0.86), (0, -1.1), (0.56, -0.86), (0.8, -0.4), (0.6, -0.7), (0, -0.92), (-0.6, -0.7)), closed: true, n: 5)), h.darken(16%).transparentize(30%))
      for (a, b) in (((-0.64, -0.3), (-0.6, -0.48)), ((0.64, -0.3), (0.6, -0.48)), ((-0.42, -0.66), (-0.36, -0.82)), ((0.42, -0.66), (0.36, -0.82)), ((-0.12, -0.84), (-0.1, -0.98)), ((0.12, -0.84), (0.1, -0.98))) {
        line-part(F((a, b)), h.lighten(22%), w: 0.035)
      }
    }
    if has("stubble") {
      fill-part(F(smooth(((-0.8, -0.1), (-0.72, -0.5), (-0.4, -0.88), (0, -0.99), (0.4, -0.88), (0.72, -0.5), (0.8, -0.1), (0.5, -0.4), (0, -0.44), (-0.5, -0.4)), closed: true, n: 5)), h.transparentize(52%))
    }
    // Wrinkles
    if senior {
      let wrinkle = hf.darken(28%)
      for v in (-1, 1) {
        line-part(smooth(((v*0.2, -0.36), (v*0.3, -0.48), (v*0.34, -0.6))), wrinkle, w: 0.03)
        for d in (0.0, 0.08) { line-part(((v*(0.6 + d*0.3), -0.0 + d), (v*(0.68 + d*0.3), 0.04 + d*1.3)), wrinkle, w: 0.025) }
        line-part(smooth(((v*0.2, -0.24), (v*0.3, -0.29), (v*0.42, -0.25))), wrinkle, w: 0.025)
      }
      for y in (0.56, 0.64) { line-part(smooth(((-0.28, y), (0, y + 0.02), (0.28, y))), wrinkle, w: 0.025) }
    }

    // ── Eyes and brows by expression ──
    let e = expression
    let eye(v, s: 1, dx: 0, dy: 0, closed: false, half: false) = {
      let x = v*0.34*fx
      if closed {
        line-part(ellipse-pts(x, -0.1, 0.15*eye-scale, 0.11*eye-scale, a0: 20deg, a1: 160deg, n: 14), navy, w: 0.055)
      } else {
        let r = s*eye-scale
        fill-part(ellipse-pts(x, -0.02, 0.17*r, 0.23*r), white, s: navy, w: 0.035)
        fill-part(ellipse-pts(x + dx, -0.04 + dy, 0.105*r, 0.155*r), iris)
        fill-part(ellipse-pts(x + dx, -0.05 + dy, 0.055*r, 0.085*r, n: 14), black)
        fill-part(ellipse-pts(x + dx + 0.035*r, 0.04 + dy, 0.04*r, 0.05*r), white)
        if half {
          // Half-closed lid
          fill-part(ellipse-pts(x, -0.02, 0.19*r, 0.25*r, a0: 0deg, a1: 180deg, n: 14) + ((x - 0.19*r, 0.0), (x + 0.19*r, 0.0)), hf)
          line-part(((x - 0.18*r, 0.0), (x + 0.18*r, 0.0)), navy, w: 0.045)
        }
      }
    }
    let brow(v, dy: 0, inner: 0) = {
      let x = v*0.34*fx
      let by = if adult { 0.3 } else { 0.32 }
      line-part(smooth(((x - v*0.17, by + dy + inner), (x, by + 0.06 + dy + inner*0.4), (x + v*0.18, by - 0.01 + dy))), brow-color, w: if adult { 0.07 } else { 0.08 })
    }
    let bearded = has("beard")
    let cheeks(clear: 45%) = for v in (-1, 1) { fill-part(ellipse-pts(v*(0.5*fx), if bearded { -0.22 } else { -0.36 }, if bearded { 0.12 } else { 0.15 }, 0.07), rgb("#ec8f7d").transparentize(if bearded { calc.max(clear/1%, 60)*1% } else { clear })) }
    if e == "happy" or e == "smile" { for v in (-1, 1) { eye(v); brow(v) }; cheeks() }
    else if e == "laughing" { for v in (-1, 1) { eye(v, closed: true); brow(v, dy: 0.05) }; cheeks(clear: 30%) }
    else if e == "wink" { eye(-1); eye(1, closed: true); brow(-1, dy: 0.03); brow(1, dy: -0.02); cheeks() }
    else if e == "neutral" { for v in (-1, 1) { eye(v); brow(v, dy: -0.02) }; cheeks(clear: 75%) }
    else if e == "surprised" { for v in (-1, 1) { eye(v, s: 1.12); brow(v, dy: 0.12, inner: 0.02) }; cheeks(clear: 65%) }
    else if e == "thinking" { eye(-1, dx: 0.035, dy: 0.06); eye(1, dx: 0.035, dy: 0.06); brow(-1, dy: 0.1); brow(1, dy: -0.03, inner: -0.03); cheeks(clear: 75%) }
    else if e == "sad" { for v in (-1, 1) { eye(v, dy: -0.035); brow(v, dy: -0.02, inner: 0.11) }; cheeks(clear: 80%) }
    else if e == "skeptical" { eye(-1, half: true); eye(1); brow(-1, dy: -0.06, inner: -0.04); brow(1, dy: 0.1); cheeks(clear: 80%) }
    else if e == "angry" { for v in (-1, 1) { eye(v, half: true); brow(v, dy: -0.04, inner: -0.12) }; cheeks(clear: 70%) }

    // Nose
    line-part(smooth(((0.0, -0.1), (0.09, -0.3), (-0.02, -0.33))), hf.darken(32%), w: 0.045)
    // Mouth by expression
    let open-mouth(b: 0.3, t: 0.0) = {
      fill-part(smooth(((-b, -0.49), (0, -0.55), (b, -0.49))) + smooth(((b, -0.49), (b*0.57, -0.71 - t), (0, -0.78 - t), (-b*0.57, -0.71 - t), (-b, -0.49))), mouth-red, s: mouth-edge, w: 0.03)
      fill-part(smooth(((-b*0.83, -0.52), (0, -0.57), (b*0.83, -0.52), (b*0.6, -0.6), (0, -0.64), (-b*0.6, -0.6)), closed: true), white)
    }
    let mouth-line(..p) = line-part(smooth(p.pos()), mouth-edge, w: 0.055)
    if e == "happy" { open-mouth() }
    else if e == "laughing" { open-mouth(b: 0.34, t: 0.08); fill-part(ellipse-pts(0, -0.76, 0.12, 0.05, n: 14), rgb("#e07a78")) }
    else if e == "wink" { open-mouth(b: 0.26) }
    else if e == "smile" { mouth-line((-0.27, -0.5), (0, -0.63), (0.27, -0.5)); for v in (-1, 1) { line-part(((v*0.27, -0.5), (v*0.31, -0.46)), mouth-edge, w: 0.04) } }
    else if e == "neutral" { mouth-line((-0.17, -0.59), (0, -0.6), (0.17, -0.58)) }
    else if e == "surprised" { fill-part(ellipse-pts(0, -0.63, 0.11, 0.14, n: 18), mouth-red, s: mouth-edge, w: 0.035) }
    else if e == "thinking" { mouth-line((-0.1, -0.61), (0.08, -0.59), (0.22, -0.53)) }
    else if e == "sad" { mouth-line((-0.22, -0.65), (0, -0.57), (0.22, -0.65)) }
    else if e == "skeptical" { mouth-line((-0.2, -0.61), (0.02, -0.6), (0.21, -0.55)) }
    else if e == "angry" { mouth-line((-0.2, -0.63), (0, -0.59), (0.2, -0.63)) }
    if has("mustache") {
      for v in (-1, 1) { fill-part(smooth(((0, -0.4), (v*0.2, -0.38), (v*0.36, -0.5), (v*0.24, -0.5), (0, -0.47)), closed: true, n: 4), h, s: navy, w: 0.03) }
    }
    if has("freckles") { for v in (-1, 1) { for (x, y) in ((0.4, -0.24), (0.52, -0.2), (0.48, -0.33), (0.6, -0.3), (0.36, -0.36)) { fill-part(ellipse-pts(v*x*fx, y, 0.026, 0.026, n: 8), hf.darken(34%)) } } }

    // ── Front hair ──
    let strands(..ls) = for l in ls.pos() { line-part(smooth(l), h.lighten(26%), w: 0.055) }
    if has-headscarf {
      let outer = ellipse-pts(0, 0.1, 1.06, 1.18)
      let inner = smooth(((0, 0.66), (-0.55, 0.5), (-0.74, 0.0), (-0.6, -0.6), (0, -1.0), (0.6, -0.6), (0.74, 0.0), (0.55, 0.5)), closed: true)
      fill-part(outer + inner.rev() + (inner.last(), outer.last()), accent)
      for p in (outer, inner + (inner.first(),)) { line-part(p, navy, w: kq) }
      for l in (((-0.75, 0.75), (-0.95, 0.2), (-0.88, -0.5)), ((0.72, 0.8), (0.95, 0.2), (0.86, -0.55)), ((-0.5, -0.9), (0, -1.12), (0.5, -0.95))) { line-part(smooth(l), accent.darken(24%), w: 0.045) }
    } else if has-cap {
      let cap-color = shirt.rotate(180deg).darken(8%)
      if hair != "bald" { for v in (-1, 1) { head-part(smooth(((v*0.95, 0.5), (v*0.97, 0.05), (v*0.84, -0.12), (v*0.76, 0.2), (v*0.6, 0.45)), closed: true, n: 5), h) } }
      head-part(ellipse-pts(0, 0.42, 1.04, 0.88, a0: 0deg, a1: 180deg) + smooth(((-1.04, 0.42), (0, 0.58), (1.04, 0.42))), cap-color)
      for v in (-1, 1) { line-part(smooth(((0, 1.3), (v*0.42, 1.0), (v*0.5, 0.54))), cap-color.darken(30%), w: 0.045) }
      fill-part(ellipse-pts(0, 1.3, 0.09, 0.06, n: 14), cap-color.darken(15%), s: navy, w: 0.045)
      head-part(smooth(((-1.0, 0.5), (-0.55, 0.66), (0, 0.7), (0.55, 0.66), (1.0, 0.5), (0.95, 0.34), (0.5, 0.4), (0, 0.42), (-0.5, 0.4), (-0.95, 0.34)), closed: true), cap-color.darken(14%))
    } else if hair == "curls" or hair == "afro" {
      let r = if hair == "afro" { 0.25 } else { 0.27 }
      let front = ((-0.8, 0.52), (-0.5, 0.72), (-0.17, 0.83), (0.18, 0.8), (0.52, 0.71), (0.82, 0.5)).map(((x, y)) => (ellipse-pts(x, y, r, r*0.93, n: 18), h))
      let upper = if hair == "curls" { ((-0.62, 1.0), (-0.22, 1.16), (0.22, 1.16), (0.62, 1.0)).map(((x, y)) => (ellipse-pts(x, y, 0.3, 0.27, n: 18), h)) } else { () }
      merged(upper + front, navy, kq)
      if hair == "curls" { fill-part(ellipse-pts(0, 0.95, 0.6, 0.2), h) }
      let curl-marks = if hair == "curls" { ((-0.78, 0.55), (-0.45, 0.78), (-0.12, 0.88), (0.22, 0.84), (0.55, 0.76), (0.82, 0.52), (-0.6, 1.06), (-0.2, 1.22), (0.24, 1.2), (0.62, 1.04), (-1.0, 0.1), (1.0, 0.1)) }
        else { ((-0.78, 0.55), (-0.45, 0.78), (-0.12, 0.86), (0.22, 0.84), (0.55, 0.76), (0.82, 0.52), (-0.7, 1.05), (-0.3, 1.25), (0.15, 1.3), (0.6, 1.12), (-1.05, 0.55), (1.05, 0.55), (-1.15, 0.1), (1.15, 0.1), (-0.95, 0.95), (0.95, 0.95)) }
      for (x, y) in curl-marks { line-part(ellipse-pts(x, y, 0.13, 0.12, a0: 20deg, a1: 230deg, n: 10), h.lighten(24%), w: 0.045) }
    } else if hair == "spiky" {
      head-part(((-0.92, 0.0), (-1.06, 0.55), (-0.82, 0.6), (-0.86, 1.1), (-0.5, 0.98), (-0.36, 1.42), (-0.06, 1.1), (0.2, 1.48), (0.4, 1.08), (0.8, 1.26), (0.78, 0.78), (1.08, 0.62), (0.92, 0.0), (0.78, 0.36), (0.5, 0.62), (0.2, 0.5), (0, 0.66), (-0.3, 0.5), (-0.6, 0.58), (-0.78, 0.34)), h)
    } else if hair == "long" {
      let left-hair = ((-0.2, 1.24), (-0.68, 1.12), (-1.02, 0.6), (-1.1, -0.1), (-1.16, -0.9), (-1.2, -1.6), (-0.98, -1.95), (-0.78, -1.5), (-0.84, -0.8), (-0.82, -0.1), (-0.7, 0.35), (-0.42, 0.72), (-0.2, 0.98))
      let right-hair = ((-0.26, 1.25), (0.3, 1.25), (0.84, 0.98), (1.06, 0.45), (1.1, -0.2), (1.16, -0.9), (1.2, -1.6), (0.98, -1.95), (0.78, -1.5), (0.84, -0.8), (0.83, -0.1), (0.74, 0.32), (0.36, 0.66), (-0.05, 0.82), (-0.26, 0.98))
      head-part(smooth(right-hair, closed: true, n: 6), h); head-part(smooth(left-hair, closed: true, n: 6), h)
      strands(((-0.55, 0.98), (-0.88, 0.5), (-0.95, -0.2)), ((-1.0, -0.6), (-1.02, -1.1), (-0.98, -1.6)), ((0.1, 1.08), (0.62, 0.86), (0.9, 0.35)), ((1.0, -0.6), (1.02, -1.1), (0.98, -1.6)))
    } else if hair in ("braids", "bun", "ponytail") {
      let left-hair = ((-0.02, 1.2), (-0.5, 1.14), (-0.94, 0.72), (-1.0, 0.1), (-0.86, -0.02), (-0.76, 0.3), (-0.42, 0.62), (-0.02, 0.92))
      head-part(smooth(mirror(left-hair), closed: true, n: 6), h); head-part(smooth(left-hair, closed: true, n: 6), h)
      strands(((-0.25, 1.06), (-0.66, 0.8), (-0.88, 0.35)), ((0.25, 1.06), (0.66, 0.8), (0.88, 0.35)))
    } else if hair == "bob" {
      head-part(smooth(((-0.98, -0.62), (-1.06, 0.3), (-0.9, 0.9), (-0.46, 1.18), (0, 1.24), (0.46, 1.18), (0.9, 0.9), (1.06, 0.3), (0.98, -0.62), (0.82, -0.66), (0.8, 0.0), (0.74, 0.42), (0.4, 0.5), (0, 0.47), (-0.4, 0.5), (-0.74, 0.42), (-0.8, 0.0), (-0.82, -0.66)), closed: true, n: 5), h)
      strands(((-0.4, 1.05), (-0.5, 0.75), (-0.45, 0.55)), ((0.05, 1.1), (0.05, 0.8), (0.02, 0.55)), ((0.5, 1.02), (0.55, 0.75), (0.5, 0.56)), ((-0.92, 0.3), (-0.94, -0.1), (-0.9, -0.5)), ((0.92, 0.3), (0.94, -0.1), (0.9, -0.5)))
    } else if hair == "side-part" {
      head-part(F(smooth(((-0.93, -0.02), (-1.06, 0.5), (-0.9, 0.98), (-0.45, 1.2), (0.1, 1.28), (0.6, 1.18), (0.95, 0.85), (1.0, 0.4), (0.93, -0.02), (0.84, 0.32), (0.7, 0.58), (0.35, 0.6), (-0.1, 0.66), (-0.36, 0.8), (-0.52, 0.7), (-0.72, 0.56), (-0.84, 0.3)), closed: true, n: 6)), h)
      line-part(F(smooth(((-0.38, 0.82), (-0.36, 1.0), (-0.3, 1.16)))), navy, w: 0.035)
      strands(F(((-0.25, 1.0), (0.2, 0.98), (0.7, 0.78))), F(((-0.2, 0.86), (0.25, 0.8), (0.62, 0.64))), F(((-0.5, 0.98), (-0.75, 0.8), (-0.86, 0.5))))
    } else if hair == "buzz" {
      head-part(F(smooth(((-0.93, -0.02), (-1.0, 0.45), (-0.85, 0.92), (-0.45, 1.13), (0, 1.18), (0.45, 1.13), (0.85, 0.92), (1.0, 0.45), (0.93, -0.02), (0.84, 0.3), (0.72, 0.55), (0.4, 0.66), (0, 0.69), (-0.4, 0.66), (-0.72, 0.55), (-0.84, 0.3)), closed: true, n: 6)), h.lighten(10%))
      for (x, y) in ((-0.5, 0.9), (-0.2, 1.0), (0.15, 1.0), (0.45, 0.92), (-0.7, 0.7), (0.72, 0.72), (-0.3, 0.8), (0.3, 0.82), (0, 0.9)) { fill-part(ellipse-pts(x*fx, y*fy, 0.02, 0.02, n: 6), h.darken(20%)) }
    } else if hair == "bald" {
      for v in (-1, 1) { head-part(F(smooth(((v*0.86, 0.48), (v*0.97, 0.15), (v*0.88, -0.12), (v*0.8, 0.12), (v*0.76, 0.42)), closed: true, n: 5)), h) }
      line-part(F(ellipse-pts(-0.3, 0.72, 0.26, 0.14, a0: 100deg, a1: 190deg, n: 10)), white.transparentize(35%), w: 0.07)
    } else {
      // short
      head-part(smooth(((-0.93, -0.02), (-1.06, 0.45), (-0.9, 0.95), (-0.5, 1.18), (-0.28, 1.12), (0.1, 1.32), (0.3, 1.16), (0.72, 1.08), (0.98, 0.62), (0.95, 0.0), (0.82, 0.3), (0.6, 0.56), (0.3, 0.42), (0.08, 0.62), (-0.3, 0.42), (-0.52, 0.56), (-0.8, 0.25)), closed: true, n: 6), h)
      strands(((-0.6, 0.65), (-0.5, 0.9), (-0.25, 1.02)), ((0.05, 0.75), (0.2, 0.95), (0.45, 1.0)))
    }
    let tall = hair in ("curls", "afro", "bun")
    if has("headband") and not has-headscarf and not has-cap {
      let p = ellipse-pts(0, 0.22, 1.0, if tall { 1.0 } else { 0.88 }, a0: 12deg, a1: 168deg)
      line-part(p, navy, w: 0.25); line-part(p, accent, w: 0.15)
    }
    if has("bow") and not has-headscarf and not has-cap {
      let (bx, by) = if tall { (0.72, 1.12) } else { (0.66, 0.96) }
      let c = rgb("#d9485f")
      for v in (-1, 1) { fill-part(smooth(((bx, by), (bx + v*0.3, by + 0.22), (bx + v*0.4, by + 0.02), (bx + v*0.3, by - 0.2)), closed: true, n: 4), c, s: navy, w: 0.045) }
      fill-part(ellipse-pts(bx, by, 0.09, 0.1, n: 12), c.darken(15%), s: navy, w: 0.045)
    }
    for (kind, lens) in (("glasses", white.transparentize(82%)), ("sunglasses", luma(40).transparentize(8%))) {
      if has(kind) {
        let x = 0.35*fx; let glass-y = -0.03; let r = 0.28*(if adult { 0.9 } else { 1 })
        for v in (-1, 1) {
          fill-part(ellipse-pts(v*x, glass-y, r, if kind == "sunglasses" { r*0.85 } else { r }), lens, s: navy, w: 0.065)
          line-part(((v*(x + r), 0.0), (v*0.82*fx, 0.06)), navy, w: 0.06)
          if kind == "sunglasses" { line-part(ellipse-pts(v*x, glass-y, r*0.6, r*0.5, a0: 110deg, a1: 160deg, n: 8), white.transparentize(40%), w: 0.04) }
        }
        line-part(smooth(((-x + r, 0.0), (0, 0.06), (x - r, 0.0))), navy, w: 0.06)
      }
    }
    if has("headphones") {
      let ry = if tall { 1.3 } else if hair == "spiky" { 1.35 } else { 1.08 }
      let arc = ellipse-pts(0, 0.0, 1.06, ry, a0: 8deg, a1: 172deg, n: 30)
      line-part(arc, navy, w: 0.2); line-part(arc, luma(70), w: 0.12)
      for v in (-1, 1) {
        fill-part(smooth(((v*0.9, 0.25), (v*1.12, 0.22), (v*1.16, -0.35), (v*0.92, -0.38)), closed: true, n: 4), luma(60), s: navy, w: kq)
        fill-part(ellipse-pts(v*1.04, -0.06, 0.06, 0.2, n: 14), accent)
      }
    }
  })
}

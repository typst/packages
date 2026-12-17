// =========================================================
// SANG-EXAM.TYP v6.0 — Engine thi THPT chuẩn ex_test.sty
// =========================================================

// ── Beamer-mode flag (set by sang-beamer.typ to suppress print-only elements) ──
#let _beamer-mode = state("_beamer-mode", false)
#let set-beamer-mode() = { _beamer-mode.update(true) }

// ── Font viết tay toàn cục ────────────────────────────────
// Được set bởi thpt-school-exam(handwriting-font: ...)
// Dùng #hw[text] ở bất kỳ đâu trong file .typ
#let _hw-font = state("_hw-font", none)
#let _hw-size = state("_hw-size", 1em)
#let hw(it) = context {
  let f = _hw-font.get()
  if f != none {
    text(font: f, size: _hw-size.get())[#it]
  } else {
    text(style: "italic")[#it]
  }
}

// ── Màu ──────────────────────────────────────────────────
#let palette = (
  ink: black,
  muted: rgb("#555"),
  border: rgb("#bbb"),
  accent: rgb("#0057b8"),
  correct: rgb("#1a7a2e"),
  wrong: rgb("#cc2200"),
  sol-bg: rgb("#f0f6ff"),
)
#let classic = (
  blue: rgb("#0057b8"),
  emerald: rgb("#1a7a2e"),
  crimson: rgb("#cc2200"),
  ink: black,
)

// Let each paragraph/grid cell reserve its actual first/last glyph bounds,
// including inline math ascenders and descenders, while retaining the baseline.
#let _math-flow(body) = {
  set text(top-edge: "bounds", bottom-edge: "bounds")
  body
}

// ── sang-setup: wrapper đặt show rules ───────────────────
// Dùng: #show: sang-setup
//       #show: sang-setup.with(math-color: accent)
#let sang-setup(body, math-color: black) = {
  // Chỉ phóng riêng phân số. Không biến cả phương trình inline thành display:
  // làm vậy sẽ phá baseline và chiều cao dòng trong bảng/cột hẹp.
  show math.frac: math.display
  show math.cases: math.display
  show math.equation: set text(fill: math-color)

  // Tự động chuyển C, A, P (những chữ số gán sub/sup) thành chữ đứng để in đúng C_n^k
  show math.attach: it => {
    let f = it.base.fields()
    if "text" in f and f.text in ("C", "A", "P") {
      return math.attach(math.upright(f.text), t: it.t, b: it.b, tl: it.tl, bl: it.bl, tr: it.tr, br: it.br)
    }
    it
  }

  show list: it => {
    let any-frac = it.children.any(item => {
      let r = repr(item.body)
      r.contains("frac") and not r.contains("list(")
    })
    if any-frac {
      {
        set list(spacing: 2.8em)
        it
      }
    } else { it }
  }
  body
}

// ── Helpers ───────────────────────────────────────────────
#let True(body) = (body: body, correct: true)
#let False(body) = (body: body, correct: false)

// ═══════════════════════════════════════════════════════════
// HỘP SƯ PHẠM — 5 kiểu hình thức khác nhau
// ═══════════════════════════════════════════════════════════
//
// ① BANNER   — thanh tiêu đề màu trên cùng (ppgiai, lythuyet)
// ② ALERT    — viền trái 6pt + all-around thin border (luuy)
// ③ PILL     — full border 2pt + góc tròn 10pt, tiêu đề inline (meo)
// ④ DASHED   — viền chấm-chấm + dải phân cách (nhanxet, note)
// ⑤ THEOREM  — đường kẻ trên 2.5pt + dưới 1pt (dn, dl, tc, bode)

// ① BANNER ─────────────────────────────────────────────────
#let _panel-banner(body, title, hdr-fill, body-fill) = block(
  width: 100%,
  below: 0.85em,
  radius: 5pt,
  clip: true,
)[
  #block(width: 100%, fill: hdr-fill, inset: (x: 12pt, y: 6pt), below: 0pt)[
    #text(fill: white, weight: "bold", size: 10.5pt)[#title]
  ]
  #block(width: 100%, fill: body-fill, inset: (x: 13pt, y: 9pt), above: 0pt)[
    #set text(fill: luma(30))
    #body
  ]
]

// ② ALERT ──────────────────────────────────────────────────
#let _panel-alert(body, title, accent, fill) = block(
  width: 100%,
  below: 0.85em,
  stroke: (left: 6pt + accent, rest: 0.8pt + accent.lighten(50%)),
  inset: (left: 14pt, right: 12pt, top: 8pt, bottom: 8pt),
  radius: (right: 5pt),
  fill: fill,
)[
  #text(weight: "bold", fill: accent)[#title]
  #v(0.25em)
  #set text(fill: luma(30))
  #body
]

// ③ PILL ───────────────────────────────────────────────────
#let _panel-pill(body, title, accent, fill) = block(
  width: 100%,
  below: 0.85em,
  stroke: 2pt + accent,
  inset: (x: 14pt, y: 9pt),
  radius: 10pt,
  fill: fill,
)[
  #set text(fill: luma(30))
  #text(weight: "bold", fill: accent)[#title] #h(3pt) #body
]

// ④ DASHED ─────────────────────────────────────────────────
#let _panel-dashed(body, title, accent, fill) = block(
  width: 100%,
  below: 0.85em,
  stroke: (paint: accent, thickness: 1pt, dash: "dashed"),
  inset: (x: 12pt, y: 8pt),
  radius: 4pt,
  fill: fill,
)[
  #text(weight: "bold", fill: accent)[#title]
  #v(0.15em)
  #line(length: 100%, stroke: (paint: accent, thickness: 0.5pt, dash: "dotted"))
  #v(0.2em)
  #set text(fill: luma(30))
  #body
]

// ⑤ THEOREM ────────────────────────────────────────────────
#let _panel-theorem(body, title, accent, fill) = block(
  width: 100%,
  below: 0.85em,
)[
  #line(length: 100%, stroke: 2.5pt + accent)
  #block(
    width: 100%,
    fill: fill,
    inset: (x: 13pt, top: 7pt, bottom: 9pt),
  )[
    #set text(fill: luma(30))
    #text(weight: "bold", fill: accent, style: "italic")[#title.] #h(4pt) #body
  ]
  #line(length: 100%, stroke: 1pt + accent.lighten(35%))
]

// ── Hộp lời giải ──────────────────────────────────────────

// 💡 Phương pháp giải — Banner xanh lá
#let ppgiai(body, title: [💡 Phương pháp giải], ..args) = _panel-banner(
  body,
  title,
  rgb("#1a7a2e"),
  rgb("#eef6ed"),
)

// ⚠ Lưu ý — Alert cam, viền trái 6pt
#let luuy(body, title: [⚠ Lưu ý], ..args) = _panel-alert(
  body,
  title,
  rgb("#e65100"),
  rgb("#fff4e5"),
)

// 🚀 Mẹo nhanh — Pill tròn hồng, tiêu đề inline
#let meo(body, title: [🚀 Mẹo nhanh], ..args) = _panel-pill(
  body,
  title,
  rgb("#c2185b"),
  rgb("#fce4ec"),
)

// 📝 Nhận xét — Dashed tím, có gạch phân cách
#let nhanxet(body, title: [📝 Nhận xét], ..args) = _panel-dashed(
  body,
  title,
  rgb("#6b21a8"),
  rgb("#faf5ff"),
)

#let giainhanh(body, title: [🚀 Mẹo nhanh], ..args) = meo(body, title: title)

// 📖 Lý thuyết — Banner xanh dương (hỗ trợ tùy biến accent/fill từ sang-book)
#let lythuyet(body, title: [📖 Lý thuyết], ..args) = _panel-banner(
  body,
  title,
  args.named().at("accent", default: rgb("#1553a0")),
  args.named().at("fill", default: rgb("#eef4ff")),
)

// Ghi chú — Dashed teal (hỗ trợ tùy biến accent/fill từ sang-book)
#let note(body, title: [Ghi chú], ..args) = _panel-dashed(
  body,
  title,
  args.named().at("accent", default: rgb("#0f766e")),
  args.named().at("fill", default: rgb("#f0fdfa")),
)

// ── Hộp học thuật — Kiểu Theorem (⑤) ─────────────────────

// Định nghĩa — đường kẻ xanh dương
#let dn(body, title: [Định nghĩa], ..args) = _panel-theorem(
  body,
  title,
  rgb("#1d4ed8"),
  rgb("#eff6ff"),
)

// Định lý — đường kẻ đỏ đậm
#let dl(body, title: [Định lý], ..args) = _panel-theorem(
  body,
  title,
  rgb("#b91c1c"),
  rgb("#fff1f2"),
)

// Tính chất — đường kẻ xanh lá
#let tc(body, title: [Tính chất], ..args) = _panel-theorem(
  body,
  title,
  rgb("#15803d"),
  rgb("#f0fdf4"),
)

// Bổ đề — đường kẻ cam đậm
#let bode(body, title: [Bổ đề], ..args) = _panel-theorem(
  body,
  title,
  rgb("#c2410c"),
  rgb("#fff7ed"),
)

// ── Bộ đếm & state ────────────────────────────────────────
#let _q-cnt = counter("se-q")
#let _global-q-cnt = counter("se-g-q")
#let _part-cnt = counter("se-p-cnt")
#let _mcq-meta = state("se-mcq", ())
#let _tf-meta = state("se-tf", ())
#let _sh-meta = state("se-sh", ())
#let _tl-meta = state("se-tl", ())

// - #resetexamstate() -> xoá đáp án đã gom, reset số câu và số phần về đầu đề mới
#let resetexamstate(question-start: 1, part-start: 1) = {
  let current-question = if question-start > 0 { question-start - 1 } else { 0 }
  let current-part = if part-start > 0 { part-start - 1 } else { 0 }
  [
    #_q-cnt.update(current-question)
    #_global-q-cnt.update(current-question)
    #_part-cnt.update(current-part)
    #_mcq-meta.update(_ => ())
    #_tf-meta.update(_ => ())
    #_sh-meta.update(_ => ())
    #_tl-meta.update(_ => ())
    #metadata((kind: "question", current: current-question)) <se-q-reset>
  ]
}

#let _q-marker = <se-q-marker>
#let _q-reset-marker = <se-q-reset>

#let _resolve-loigiai(loigiai, args) = {
  if loigiai != none {
    loigiai
  } else {
    let s = args.named().at("solution", default: none)
    if s != none { s } else { args.named().at("sol", default: none) }
  }
}

// Giữ nguyên node Typst (đặc biệt nhãn, kiểu chữ và công thức).
#let _flow-parts(body) = {
  if type(body) != content { return (body,) }
  if body.func() == ([a]+[b]).func() {
    return body.children.map(_flow-parts).flatten()
  }
  if body.func() in (strong, emph) and not body.has("label") and body.fields().keys() == ("body",) {
    let wrap = body.func()
    return _flow-parts(body.body).map(p => if p == [ ] { p } else { wrap(p) })
  }
  if body.func() == text {
    return body.text.split(" ").intersperse([ ]).map(x => if type(x) == str { text(x) } else { x })
  }
  (body,)
}

#let _flow-width(w, total) = {
  if type(w) == ratio { total * w }
  else if type(w) == relative { total * w.ratio + w.length.to-absolute() }
  else { w.to-absolute() }
}

// Phần sau câu dẫn chỉ được ghép vào cột chữ khi đủ chỗ cho cả khối.
#let _flow(fig, body, fig-pos, fig-width, gutter: 0.9em, after: none, after-width: 0pt) = layout(area => context {
  assert(fig-pos in (auto, "auto", "left", "right", "center"), message: "Vị trí hình không hợp lệ")
  let w = area.width
  let gap = _flow-width(gutter, w)
  let line = measure([Ag]).height + par.leading.to-absolute()
  let adaptive = fig-pos in (auto, "auto")
  let limit = if fig-width == auto { w * 0.39 } else { _flow-width(fig-width, w) }
  assert(limit > 0pt and gap >= 0pt, message: "Chiều rộng hình phải dương và khoảng cách không âm")
  let natural = measure(fig, width: w)
  let frame = box(width: natural.width, fig)
  let fit(target) = {
    if natural.width == 0pt or natural.width == target { return frame }
    let r = target / natural.width * 100%
    scale(frame, x: r, y: r, reflow: true)
  }
  let below() = {
    let target = if fig-pos == "center" and fig-width != auto {
      calc.min(w, limit)
    } else { calc.min(w, natural.width, if fig-width == auto { w } else { limit }) }
    body
    v(0.45em, weak: true)
    align(center, fit(target))
    after
  }
  if fig-pos == "center" or natural.width == 0pt { return below() }
  let parts = _flow-parts(body)
  let min-text = if adaptive { 13em.to-absolute() } else { 9em.to-absolute() }
  for p in parts {
    if type(p) != content { continue }
    if (p.func() in (block, grid, table, align, parbreak, linebreak, list.item, enum.item, stack, pad, par, v)
      or (p.func() == math.equation and p.block)) { return below() }
    if p.func() in (math.equation, box) {
      min-text = calc.max(min-text, measure(p, width: w).width)
    }
  }
  // So sánh kích thước gần với hình gốc. Không thu nhỏ nhãn quá mức
  // chỉ để tiết kiệm một dòng. Khi bằng điểm, giữ hình lớn hơn.
  let max-w = calc.min(natural.width, limit, w * 0.50, w - gap - min-text)
  if max-w <= 0pt or (adaptive and fig-width == auto and max-w < 0.65 * natural.width) {
    return below()
  }
  let height(x, width) = measure(block(width: width, x)).height
  let best = none
  let factors = if adaptive and fig-width == auto { (1, 0.92, 0.84) } else { (1,) }
  for factor in factors {
    let fw = max-w * factor
    if factor < 1 and fw < 0.65 * natural.width { continue }
    let tw = w - fw - gap
    let fh = natural.height * (fw / natural.width)
    let th = height(body, tw)
    let combined = if after != none and tw >= after-width and th < fh { height([#body#after], tw) } else { none }
    let tuck = combined != none and combined <= fh + 0.4 * line
    let used = if tuck { combined } else { th }
    let cost = calc.max(fh, used) + 0.5 * calc.max(0pt, fh - used) + (1 - factor) * 4 * line
    if after != none and not tuck { cost += line }
    if best == none or cost < best.cost {
      best = (cost: cost, fw: fw, tw: tw, fh: fh, th: th, tuck: tuck)
    }
  }
  let (fw: fw, tw: tw, fh: fh, th: th, tuck: tuck, ..) = best
  if adaptive and not tuck and fh > 2.6 * th and fh > 4 * line { return below() }
  let row(x) = {
    let lhs = fig-pos == "left"
    let pic = fit(fw)
    block(breakable: false, width: 100%, above: 0pt, below: 0pt, grid(
      columns: if lhs { (fw, 1fr) } else { (1fr, fw) },
      column-gutter: gap, align: left + top,
      if lhs { pic } else { x }, if lhs { x } else { pic },
    ))
  }
  if tuck { return row([#body#after]) }
  let whole() = [#row(body)#after]
  if th <= fh + line { return whole() }
  // Tìm điểm ngắt tại khoảng trắng. Không tách công thức hay nhóm định dạng.
  let cuts = parts.enumerate().filter(((i, p)) => p == [ ] and i > 1 and i < parts.len() - 4)
  let lo = 0
  let hi = cuts.len()
  while lo < hi {
    let mid = calc.quo(lo + hi, 2)
    let end = cuts.at(mid).first()
    if height(parts.slice(0, end).join(), tw) <= fh + 0.15 * line {
      lo = mid + 1
    } else { hi = mid }
  }
  if lo == 0 { return whole() }
  let end = cuts.at(lo - 1).first()
  let tail = parts.slice(end + 1).join()
  if measure(tail).width < tw * 0.45 { return whole() }
  row([#parts.slice(0, end).join()#linebreak(justify: par.justify)])
  v(par.leading, weak: true)
  block(width: 100%, above: 0pt, below: 0pt, { set par(first-line-indent: 0pt); tail })
  after
})

#let text-fig(fig, body, fig-pos: auto, fig-width: auto, gutter: 0.9em) = {
  _flow(fig, body, fig-pos, fig-width, gutter: gutter)
}

#let _question-frame(
  body,
  above: auto,
  below: 1em,
  breakable: true,
  boxed: false,
  fill: white,
  stroke: 0.6pt + palette.border,
  inset: (x: 10pt, y: 8pt),
  radius: 4pt,
) = {
  if boxed {
    block(width: 100%, above: above, below: below, breakable: breakable, fill: fill, stroke: stroke, inset: inset, radius: radius)[#_math-flow(body)]
  } else {
    block(width: 100%, above: above, below: below, breakable: breakable)[#_math-flow(body)]
  }
}

#let _next-question-num(num: auto) = {
  let resets = query(selector(_q-reset-marker).before(here()))
  let resolved = if num == auto {
    if resets.len() == 0 {
      query(selector(_q-marker).before(here())).len() + 1
    } else {
      let reset = resets.last()
      let base = reset.value.current
      let seen = query(selector(_q-marker).after(reset.location()).before(here())).len()
      base + seen + 1
    }
  } else {
    num
  }
  (
    num: resolved,
    markers: [
      #if num != auto {
        [#metadata((kind: "question", current: num - 1)) <se-q-reset>]
      }
      #metadata("question") <se-q-marker>
      #counter("se-step").update(0)
    ],
  )
}

// ── Điều khiển bộ đếm ────────────────────────────────────
// - #resetcau()      -> câu kế tiếp là Câu 1
// - #setcau(13)      -> câu kế tiếp là Câu 13
// - #resetphan()     -> phần kế tiếp là PHẦN I
// - #setphan(3)      -> phần kế tiếp là PHẦN III
// - #exam-part(..., reset-counter: true) -> reset số câu về 1 ngay đầu phần đó
#let setcounter(env, start) = {
  let current = if start > 0 { start - 1 } else { 0 }
  let name = if type(env) == str { lower(env) } else { env }
  if ("cau", "question", "tn", "ds", "tln", "tl").contains(name) {
    [
      #metadata((kind: "question", current: current)) <se-q-reset>
    ]
  } else if ("part", "phan").contains(name) {
    [#_part-cnt.update(current)]
  } else {
    none
  }
}

#let resetcounter(env, start: 1) = setcounter(env, start)
#let setcau(start) = setcounter("cau", start)
#let resetcau(start: 1) = resetcounter("cau", start: start)
#let setphan(start) = setcounter("part", start)
#let resetphan(start: 1) = resetcounter("part", start: start)

// ── Kẻ dòng chấm cho HS ───────────────────────────────────
#let draw-lines(n) = {
  v(0.2em)
  for i in range(n) {
    v(0.6em)
    line(length: 100%, stroke: (paint: rgb("#b0b0b0"), thickness: 0.6pt, dash: "dotted"))
    v(0.8em)
  }
}

// ── Ô ly và điền khuyết ──────────────────────────────────
#let dien-khuyet(lines: 4) = {
  v(0.5em)
  for _ in range(lines) {
    box(width: 100%, stroke: (bottom: 0.5pt + luma(150), rest: none), height: 1.5em)
    v(0em)
  }
}

#let o-ly(rows: 5) = {
  v(0.5em)
  let cell-content = []
  let grid-content = grid(
    columns: (1.5em,) * 25,
    rows: (1.5em,) * rows,
    stroke: 0.5pt + luma(200),
    ..([#cell-content],) * 25 * rows
  )
  align(center, grid-content)
}

// ─────────────────────────────────────────────────────────
// CÁC BƯỚC GIẢI CHI TIẾT (có tự động đổi màu)
// ─────────────────────────────────────────────────────────
#let _step-colors = (
  rgb("#1565c0"),
  rgb("#e65100"),
  rgb("#2e7d32"),
  rgb("#6a1b9a"),
  rgb("#00838f"),
  rgb("#c62828"),
)
#let _step-cnt = counter("se-step")
#let _step-reveal-config = state("se-step-reveal-config", (before_nonfirst: none, max_visible: none))
#let configure-step-reveal(before_nonfirst: none, max_visible: none) = [
  #_step-reveal-config.update((before_nonfirst: before_nonfirst, max_visible: max_visible))
]
#let step(
  body,
  fig: none, fig-pos: auto, fig-width: auto,
  color: auto,
  before_nonfirst: auto,
  above: 0.55em,
  below: 0.45em,
) = {
  _step-cnt.step()
  context {
    let n = _step-cnt.get().first()
    let c = _step-colors.at(calc.rem(n - 1, _step-colors.len()))
    let text-color = if color != auto { color } else { c.darken(10%) }
    let border-color = if color != auto { color } else { c }
    let reveal-cfg = _step-reveal-config.get()
    let max-vis = reveal-cfg.at("max_visible", default: none)
    let reveal = if before_nonfirst != auto {
      before_nonfirst
    } else if n > 1 {
      reveal-cfg.at("before_nonfirst", default: none)
    } else {
      none
    }
    let content-step = [#text(fill: text-color, weight: "bold")[Bước #n.] #h(0.3em) #body]
    let step-block = block(
      width: 100%,
      stroke: (left: 1.5pt + border-color),
      inset: (left: 8pt, right: 0pt, top: 1.5pt, bottom: 1.5pt),
      below: below,
      above: above,
      if fig == none { content-step } else {
        text-fig(fig, content-step, fig-pos: fig-pos, fig-width: fig-width)
      },
    )
    if max-vis != none and n > max-vis {
      hide(step-block)
    } else if reveal == none {
      step-block
    } else {
      [#reveal #step-block]
    }
  }
}
#let reset-step() = [#_step-cnt.update(0)]

// ── Lời giải block ────────────────────────────────────────
#let _sol(s, a) = block(
  width: 100%,
  fill: palette.sol-bg,
  stroke: (left: 3pt + a),
  inset: (left: 10pt, right: 8pt, top: 6pt, bottom: 6pt),
  radius: (right: 4pt),
)[#reset-step()#text(weight: "bold", fill: a)[Lời giải.] #s]

#let _q-label(prefix, num, accent, style: "plain") = {
  if style == "pill" {
    box(
      fill: accent.lighten(82%),
      stroke: 0.7pt + accent.lighten(35%),
      inset: (x: 7pt, y: 2pt),
      radius: 999pt,
      text(weight: "bold", fill: accent)[#prefix #num.]
    )
    h(4pt)
  } else if style == "badge" {
    box(
      fill: accent,
      inset: (x: 7pt, y: 2.5pt),
      radius: 4pt,
      text(weight: "bold", fill: white)[#prefix #num.]
    )
    h(5pt)
  } else if style == "solid-pill" {
    box(
      fill: accent,
      inset: (x: 8pt, y: 2.3pt),
      radius: 999pt,
      text(weight: "bold", fill: white)[#prefix #num]
    )
    text(weight: "bold", fill: accent)[. ]
  } else if style == "underline" {
    box(
      stroke: (bottom: 1.1pt + accent),
      inset: (bottom: 1.5pt),
      text(weight: "bold", fill: accent)[#prefix #num]
    )
    text(weight: "bold", fill: accent)[. ]
  } else if style == "ribbon" {
    box(width: 3pt, height: 1.25em, fill: accent, radius: 1pt)
    h(4pt)
    text(weight: "bold", fill: accent)[#prefix #num.]
    h(3pt)
  } else if style == "flag" {
    box(
      fill: accent,
      inset: (left: 7pt, right: 10pt, y: 2pt),
      radius: (left: 3pt),
      text(weight: "bold", fill: white)[#prefix #num]
    )
    text(weight: "bold", fill: accent)[. ]
  } else if style == "spark" {
    box(
      stroke: 0.8pt + accent,
      fill: accent.lighten(88%),
      inset: (x: 6pt, y: 2pt),
      radius: 3pt,
      text(weight: "bold", fill: accent)[#prefix #num]
    )
    text(weight: "bold", fill: accent)[. ]
  } else {
    text(weight: "bold", fill: accent)[#prefix #num. ]
  }
}

#let _option-label(label, col, style: "plain") = {
  let content = text(size: 0.86em, weight: "bold", fill: col)[#label]
  let white-content = text(size: 0.86em, weight: "bold", fill: white)[#label]
  let poly-label(vertices, fill: col.lighten(88%), stroke: 0.75pt + col, label-body: content, angle: 0deg) = box(width: 1.45em, height: 1.45em)[
    #place(center + horizon)[
      #rotate(angle)[
        #polygon.regular(
          vertices: vertices,
          size: 1.35em,
          fill: fill,
          stroke: stroke,
        )
      ]
    ]
    #place(center + horizon)[#label-body]
  ]
  if style == "circled" or style == "circle" {
    box(stroke: 0.75pt + col, radius: 50%, width: 1.35em, height: 1.35em, align(center + horizon)[#content])
  } else if style == "double-circle" {
    box(stroke: 1.25pt + col, radius: 50%, inset: 1.1pt)[
      #box(stroke: 0.45pt + col.lighten(35%), radius: 50%, width: 1.2em, height: 1.2em, align(center + horizon)[#content])
    ]
  } else if style == "solid-circle" {
    box(fill: col, radius: 50%, width: 1.35em, height: 1.35em, align(center + horizon)[#text(size: 0.86em, weight: "bold", fill: white)[#label]])
  } else if style == "square" {
    box(stroke: 0.75pt + col, width: 1.28em, height: 1.28em, align(center + horizon)[#content])
  } else if style == "solid-square" {
    box(fill: col, width: 1.28em, height: 1.28em, align(center + horizon)[#white-content])
  } else if style == "rounded-square" {
    box(stroke: 0.75pt + col, fill: col.lighten(90%), radius: 3pt, width: 1.35em, height: 1.35em, align(center + horizon)[#content])
  } else if style == "diamond" {
    poly-label(4, angle: 45deg)
  } else if style == "solid-diamond" {
    poly-label(4, fill: col, stroke: 0.75pt + col, label-body: white-content, angle: 45deg)
  } else if style == "triangle" {
    poly-label(3)
  } else if style == "solid-triangle" {
    poly-label(3, fill: col, stroke: 0.75pt + col, label-body: white-content)
  } else if style == "pentagon" {
    poly-label(5)
  } else if style == "solid-pentagon" {
    poly-label(5, fill: col, stroke: 0.75pt + col, label-body: white-content)
  } else if style == "hexagon" {
    poly-label(6)
  } else if style == "solid-hexagon" {
    poly-label(6, fill: col, stroke: 0.75pt + col, label-body: white-content)
  } else if style == "vietnam-star" or style == "star" {
    // Nhãn "sao vàng": vòng tròn đỏ cờ, ngôi sao 5 cánh vàng, chữ cái đỏ đậm nằm giữa sao
    let big = 0.72em
    let small = 0.32em
    let pts = range(10).map(i => {
      let r = if calc.rem(i, 2) == 0 { big } else { small }
      let a = -90deg + i * 36deg
      (0.725em + r * calc.cos(a), 0.725em + r * calc.sin(a) + 0.03em)
    })
    box(width: 1.45em, height: 1.45em, baseline: 0.33em, fill: rgb("da251d"), radius: 50%)[
      #place(top + left, polygon(fill: rgb("ffce00"), stroke: none, ..pts))
      #place(center + horizon, dy: 0.07em, text(size: 0.8em, weight: "bold", fill: rgb("991b1b"))[#label])
    ]
  } else if style == "badge" {
    box(fill: col.lighten(85%), stroke: 0.55pt + col, inset: (x: 5pt, y: 1.2pt), radius: 3pt)[#content]
  } else {
    text(weight: "bold", fill: col)[#label.]
  }
}

#let _draft-box(lines: 5, title: [Nháp], accent: palette.accent) = block(
  width: 100%,
  fill: luma(252),
  stroke: (paint: accent.lighten(45%), thickness: 0.7pt, dash: "dotted"),
  inset: (x: 7pt, y: 6pt),
  radius: 4pt,
)[
  #text(size: 8.5pt, weight: "bold", fill: accent)[#title]
  #v(0.35em)
  #for _ in range(lines) {
    line(length: 100%, stroke: 0.35pt + luma(210))
    v(0.72em)
  }
]

#let _maybe-draft(body, draft: false, draft-width: 30%, draft-lines: 5, draft-title: [Nháp], accent: palette.accent) = {
  if draft {
    grid(
      columns: (1fr, draft-width),
      column-gutter: 10pt,
      align: (left + top, left + top),
      body,
      _draft-box(lines: draft-lines, title: draft-title, accent: accent),
    )
  } else {
    body
  }
}

// ─────────────────────────────────────────────────────────
// MCQ
// Auto-col: đo text width vs 0.25L / 0.50L (chuẩn ex_test)
// fig: / fig-pos: auto|"right"|"left"|"center" / fig-width: / cols: 0|1|2|4
// opt-fig: true  → 4 options là hình vẽ (cetz canvas…), bỏ qua measure()
// opt-fig-cols:  → số cột khi options là hình (mặc định 2)
// ─────────────────────────────────────────────────────────
#let mcq(
  stem,
  options,
  correct: (),
  loigiai: none,
  mode: "dethi",
  accent: palette.accent,
  fig: none,
  fig-pos: auto,
  fig-width: auto,
  cols: 0,
  row-gutter: auto,
  options-gap: auto,
  question-gap: auto,
  option-leading: auto,
  breakable: auto,
  opt-fig: false,
  opt-fig-cols: 2,
  opt-style: "plain",
  opt-label-color: auto,
  lines: 0,
  num: auto,
  prefix: "Câu",
  q-label-style: "plain",
  tags: (),
  show-tags: true,
  draft: false,
  draft-width: 30%,
  draft-lines: 5,
  draft-title: [Nháp],
  boxed: false,
  box-fill: white,
  box-stroke: 0.6pt + palette.border,
  box-inset: (x: 10pt, y: 8pt),
  box-radius: 4pt,
  ..args,
) = context {
  let loigiai = _resolve-loigiai(loigiai, args)
  let q-state = _next-question-num(num: num)
  let num = q-state.num
  let labels = ("A", "B", "C", "D", "E", "F")

  let render-label(i, col) = {
    let label-col = if opt-label-color == auto { col } else { opt-label-color }
    _option-label(labels.at(i), label-col, style: opt-style)
  }

  // Tìm đáp án đúng & lưu state
  let ai = -1
  let idx = 0
  for opt in options {
    let ok = if type(opt) == dictionary { opt.at("correct", default: false) } else { correct.contains(idx + 1) }
    if ok { ai = idx }
    idx += 1
  }
  // Mảng text và correct cho từng option
  let opt-texts = options.map(o => if type(o) == dictionary { o.body } else { o })
  let opt-oks = options
    .enumerate()
    .map(((i, o)) => if type(o) == dictionary { o.at("correct", default: false) } else { correct.contains(i + 1) })

  // ── Phát hiện options là hình ────────────────────────────
  // cetz canvas dùng layout() bên trong → measure() sẽ crash.
  // Kiểm tra repr: nếu bất kỳ option nào chứa "layout(" thì coi là hình.
  // Người dùng cũng có thể đặt opt-fig: true để ép chế độ hình.
  let _is-fig = opt-fig or opt-texts.any(t => repr(t).contains("layout("))

  let em-sz = text.size
  let compact = mode == "dethi"
  let label-width = if compact and opt-style == "plain" { em-sz } else { 1.6 * em-sz }
  let label-gap = if compact { 0.35 * em-sz } else { 0.3 * em-sz }
  let option-top-gap = if options-gap != auto { options-gap } else if compact { 0.45em } else { 0.16em }
  let option-indent = if _is-fig { 0pt } else if compact { em-sz } else { 1.1 * em-sz }

  // Đo inline width và height — BỎ QUA nếu options là hình
  let mw = 0pt
  let max-inline-h = 0pt
  let option-ascents = ()
  let has-frac = false
  if not _is-fig {
    for t in opt-texts {
      let sz = measure(box[#t])
      // Reserve a shared first-line ascent per row without wrapping equations
      // or changing their native baseline/math style.
      option-ascents.push(measure(box(text(top-edge: "bounds", bottom-edge: "baseline", t)), width: 100000pt).height)
      if sz.width > mw { mw = sz.width }
      if sz.height > max-inline-h { max-inline-h = sz.height }
      let rt = repr(t)
      if (
        rt.contains("frac(")
          or rt.contains("binom(")
          or rt.contains("integral(")
          or rt.contains("sum(")
          or rt.contains("limits(")
          or rt.contains("mat(")
          or rt.contains("cases(")
          or rt.contains("vec(")
      ) {
        has-frac = true
      }
    }
  }
  let has-tall-math = max-inline-h > 1.45 * em-sz or has-frac
  // Grid rows already reserve the tallest cell. Do not add another full
  // formula height as gutter/leading; wrapped options still need breathing room.
  let calc-option-leading = if option-leading != auto { option-leading } else if compact {
    0.5em
  } else if has-tall-math { 1.8em } else { 0.95em }

  // ── Render options ──────────────────────────────────────
  let opts-r = if _is-fig {
    // Chế độ hình: thẻ card 2×2, label ở góc trên-trái, hình căn giữa
    let is_arr = type(cols) == array
    let nc = if is_arr { cols.len() } else if cols != 0 { cols } else { opt-fig-cols }
    let grid-cols = if is_arr { cols } else { nc }
    grid(
      columns: grid-cols,
      row-gutter: 8pt,
      column-gutter: 8pt,
      align: left + top,
      ..opt-texts
        .enumerate()
        .map(((i, t)) => {
          let hi = (mode == "loigiai" or mode == "solcolor") and opt-oks.at(i)
          let col = if hi { rgb("#cc2200") } else { black }
          let card-stroke = if hi {
            (paint: col, thickness: 2pt)
          } else {
            0.7pt + luma(180)
          }
          block(
            width: 100%,
            stroke: card-stroke,
            radius: 5pt,
            inset: (x: 8pt, top: 6pt, bottom: 8pt),
            fill: if hi { rgb("#fff5f5") } else { white },
          )[
            #render-label(i, col)
            #v(0.3em)
            #align(center)[#t]
          ]
        })
    )
  } else {
    // Chế độ văn bản / toán — logic cũ
    layout(sz => {
      let lw = sz.width
      let nc = if cols != 0 {
        cols
      } else {
        let chosen = 1
        for candidate in (4, 2) {
          if chosen == 1 {
            let gutter = if candidate == 4 { 11pt } else { 13pt }
            let cell-width = (lw - gutter * (candidate - 1)) / candidate
            let text-width = cell-width - label-width - label-gap
            if text-width > 0pt and mw <= text-width * 0.95 {
              chosen = candidate
            }
          }
        }
        chosen
      }
      let row-cols = if type(nc) == array { nc.len() } else { nc }
      let column-gutter = if row-cols == 1 { 0pt } else if row-cols == 4 { 11pt } else { 13pt }
      let calc-row-gutter = if row-gutter != auto { row-gutter } else if compact { 0.35em } else if row-cols == 4 { 0.45em } else {
        calc-option-leading
      }
      grid(
        columns: if type(cols) == array { cols } else { (1fr,) * nc },
        row-gutter: calc-row-gutter,
        column-gutter: column-gutter,
        align: left + top,
        ..opt-texts
          .enumerate()
          .map(((i, t)) => {
            let hi = (mode == "loigiai" or mode == "solcolor") and opt-oks.at(i)
            let col = if hi { rgb("#cc2200") } else { black }
            let row-start = calc.floor(i / row-cols) * row-cols
            let row-ascent = calc.max(
              measure(box(text(top-edge: "ascender", bottom-edge: "baseline")[A])).height,
              ..option-ascents.slice(row-start, calc.min(row-start + row-cols, option-ascents.len())),
            )
            // Hanging indent giữ nhãn A/B/C/D cùng baseline với phương án,
            // kể cả khi phương án bắt đầu bằng số mũ hoặc phân số cao.
            par(
              justify: false,
              leading: calc-option-leading,
              hanging-indent: label-width + label-gap,
            )[
              // A zero-width first-line strut aligns labels across this row;
              // it leaves wrapped lines and native math baselines untouched.
              #box(width: 0pt, height: row-ascent, baseline: 0pt)#box(width: label-width)[#render-label(i, col)]#h(label-gap)#text(
                fill: col,
                weight: if hi { "bold" } else { "regular" },
              )[#t]
            ]
          })
      )
    })
  }

  // ── Sinh Tags (Nếu có) ─────────────────────────────────
  let _render-tags = if show-tags and tags.len() > 0 {
    (
      h(1fr)
        + box[
          #for t in tags {
            box(fill: luma(240), inset: (x: 4pt, y: 3pt), radius: 2pt, text(
              size: 0.7em,
              fill: luma(80),
              weight: "bold",
              t,
            ))
            h(2pt)
          }]
    )
  } else { none }

  // Stem row: [Câu N.] [stem] [fig?]
  let q-label = _q-label(prefix, num, accent, style: q-label-style)
  let _stem-w-tags = [#stem #_render-tags]
  let choices = [#v(option-top-gap, weak: compact)#pad(left: option-indent)[#opts-r]]
  let stem-row = if fig == none {
    [#q-label #_stem-w-tags#choices]
  } else if not _is-fig and cols == 0 and fig-pos in (auto, "auto", "left", "right") {
    // Không ép phương án thành một cột hẹp để lấp khoảng trống.
    let pair-width = option-indent + 13pt + 2 * (label-width + label-gap + mw / 0.95)
    _flow(fig, [#q-label #_stem-w-tags], fig-pos, fig-width, after: choices, after-width: pair-width)
  } else {
    text-fig(fig, [#q-label #_stem-w-tags], fig-pos: fig-pos, fig-width: fig-width)
    choices
  }
  [
    #q-state.markers
    #_mcq-meta.update(m => (
      m
        + (
          (
            num: num,
            id: args.named().at("id", default: none),
            tags: tags,
            ans: if ai >= 0 { labels.at(ai) } else { "?" },
          ),
        )
    ))
    #_question-frame(
      [
        #_maybe-draft(
          [
            // Explicit gaps replace inherited paragraph/block spacing only
            // inside the printed MCQ; solutions retain their existing layout.
            #if compact {
              set par(spacing: 0.45em)
              set block(spacing: 0.45em)
              stem-row
            } else { stem-row }
            #if lines > 0 { draw-lines(lines) }
            #if mode == "loigiai" and loigiai != none {
              v(0.7em)
              _sol(loigiai, accent)
            }
          ],
          draft: draft,
          draft-width: draft-width,
          draft-lines: draft-lines,
          draft-title: draft-title,
          accent: accent,
        )
      ],
      above: if compact { 0pt } else { auto },
      below: if question-gap != auto { question-gap } else if compact { 0.8em } else { 1.05em },
      breakable: if breakable == auto { not compact } else { breakable },
      boxed: boxed,
      fill: box-fill,
      stroke: box-stroke,
      inset: box-inset,
      radius: box-radius,
    )
  ]
}

// ─────────────────────────────────────────────────────────
// TF — True([...]) = đúng, [...] = sai
// Bảng: Phát biểu | □Đ | □S
// ─────────────────────────────────────────────────────────
#let tf(
  stem,
  statements,
  loigiai: none,
  mode: "dethi",
  options-gap: auto,
  question-gap: auto,
  option-leading: auto,
  row-gutter: auto,
  breakable: auto,
  accent: palette.accent,
  fig: none,
  fig-pos: auto,
  fig-width: auto,
  ds-style: "table",
  use-table: auto,
  lines: 0,
  num: auto,
  prefix: "Câu",
  q-label-style: "plain",
  tags: (),
  show-tags: true,
  draft: false,
  draft-width: 30%,
  draft-lines: 5,
  draft-title: [Nháp],
  boxed: false,
  box-fill: white,
  box-stroke: 0.6pt + palette.border,
  box-inset: (x: 10pt, y: 8pt),
  box-radius: 4pt,
  ..args,
) = context {
  let loigiai = _resolve-loigiai(loigiai, args)
  let q-state = _next-question-num(num: num)
  let num = q-state.num
  let vis-ans = mode != "dethi"
  let alpha = ("a", "b", "c", "d", "e", "f")
  let legacy-table = args.named().at("table", default: auto)
  let style = if use-table == false or legacy-table == false {
    if ds-style == "table" { "list" } else { ds-style }
  } else if use-table == true or legacy-table == true {
    "table"
  } else {
    ds-style
  }
  let valid-styles = (
    "table",
    "list",
    "pill",
    "modern",
    "minimal",
    "bookmark",
    "folder",
    "diamond",
    "gradient",
    "checklist",
  )
  assert(
    valid-styles.contains(style),
    message: "ds-style không hợp lệ. Dùng: " + valid-styles.join(", "),
  )

  // Lưu state TF: mảng Đ/S cho từng phát biểu
  let tf-row = statements.map(s => if type(s) == dictionary and s.at("correct", default: false) { "Đ" } else { "S" })

  // Xây dựng các hàng của bảng Đ/S chuẩn.
  let table-rows = statements
    .enumerate()
    .map(((i, s)) => {
      let ok = if type(s) == dictionary { s.at("correct", default: false) } else { false }
      let txt = if type(s) == dictionary { s.body } else { s }
      let md = if vis-ans and ok { text(fill: palette.correct, weight: "bold")[✓] } else { none }
      let ms = if vis-ans and not ok { text(fill: palette.wrong, weight: "bold")[✓] } else { none }
      let fd = if vis-ans and ok { palette.correct.lighten(80%) } else { white }
      let fs = if vis-ans and not ok { palette.wrong.lighten(85%) } else { white }
      (
        pad(x: 6pt, y: 4pt)[#text(weight: "bold")[#alpha.at(i))] #h(3pt) #txt],
        align(center + horizon)[
          #box(width: 1.8em, height: 1.8em, stroke: 0.6pt + palette.border, fill: fd, align(center + horizon)[#md])
        ],
        align(center + horizon)[
          #box(width: 1.8em, height: 1.8em, stroke: 0.6pt + palette.border, fill: fs, align(center + horizon)[#ms])
        ],
      )
    })
    .flatten()

  let tbl = table(
    columns: (1fr, auto, auto),
    stroke: 0.5pt + palette.border,
    align: (left + horizon, center + horizon, center + horizon),
    table.cell(fill: accent, align: center + horizon, pad(left: 6pt, y: 5pt)[#text(
      fill: white,
      weight: "bold",
    )[Phát biểu]]),
    table.cell(fill: accent, align: center + horizon, pad(x: 8pt, y: 5pt)[#text(fill: white, weight: "bold")[Đ]]),
    table.cell(fill: accent, align: center + horizon, pad(x: 8pt, y: 5pt)[#text(fill: white, weight: "bold")[S]]),
    ..table-rows,
  )

  // Các kiểu danh sách gọn. Ở mode "dethi" không để lộ đáp án;
  // ở mode "loigiai"/"solcolor" mới hiện dấu và màu Đúng/Sai.
  let compact = mode == "dethi"
  let calc-stmt-leading = if option-leading != auto {
    option-leading
  } else if compact {
    0.45em
  } else {
    0.65em
  }
  let calc-stmt-spacing = if row-gutter != auto {
    row-gutter
  } else if style == "folder" {
    10pt
  } else if style == "list" {
    if compact { 0.42em } else { 0.52em }
  } else {
    7pt
  }
  let list-rows = statements
    .enumerate()
    .map(((i, s)) => {
      let ok = if type(s) == dictionary { s.at("correct", default: false) } else { false }
      let txt = if type(s) == dictionary { s.body } else { s }
      let answer-color = if ok { palette.correct } else { palette.wrong }
      let answer-text = if ok { [✓ ĐÚNG] } else { [✗ SAI] }
      let marker = if vis-ans {
        text(fill: answer-color, weight: "bold", size: 0.82em)[#answer-text]
      } else {
        none
      }
      let label = alpha.at(i)
      let row-fill = if vis-ans {
        if ok { palette.correct.lighten(94%) } else { palette.wrong.lighten(95%) }
      } else {
        white
      }
      let row-border = if vis-ans { answer-color.lighten(45%) } else { palette.border }
      let _inline-statement(lbl, gap) = {
        let lbl-w = measure(text(weight: "bold")[d)]).width
        // Dùng set par trong block thay vì par(...)[...] để không đánh rơi
        // công thức display, ngắt đoạn hoặc hình khối bên trong mệnh đề.
        let stmt-body = block(width: 100%)[
          #set par(
            justify: false,
            leading: calc-stmt-leading,
            spacing: calc-stmt-leading,
            hanging-indent: lbl-w + gap,
          )
          #box(width: lbl-w)[#lbl]#h(gap)#txt
        ]
        if marker != none {
          grid(
            columns: (1fr, auto),
            column-gutter: gap,
            align: (left + top, right + top),
            stmt-body,
            marker,
          )
        } else {
          stmt-body
        }
      }

      if style == "list" {
        _inline-statement(text(weight: "bold", fill: accent)[#label)], 6pt)
      } else if style == "pill" {
        block(
          width: 100%,
          fill: row-fill,
          stroke: 0.7pt + row-border,
          radius: 999pt,
          inset: (x: 11pt, y: 6pt),
        )[
          #grid(
            columns: (auto, 1fr, auto),
            column-gutter: 8pt,
            align: (center + horizon, left + horizon, right + horizon),
            box(
              width: 1.65em,
              height: 1.65em,
              fill: accent,
              radius: 999pt,
              align(center + horizon)[#text(fill: white, weight: "bold")[#label]],
            ),
            txt,
            marker,
          )
        ]
      } else if style == "modern" {
        block(
          width: 100%,
          fill: row-fill,
          stroke: (left: 3pt + accent, rest: 0.5pt + row-border),
          radius: (right: 5pt),
          inset: (x: 10pt, y: 7pt),
        )[
          #_inline-statement(text(weight: "bold", fill: accent)[#label.], 8pt)
        ]
      } else if style == "minimal" {
        block(
          width: 100%,
          stroke: (bottom: 0.5pt + row-border),
          inset: (x: 2pt, y: 6pt),
        )[
          #_inline-statement(text(weight: "bold", fill: accent)[#label)], 7pt)
        ]
      } else if style == "bookmark" {
        block(
          width: 100%,
          fill: row-fill,
          stroke: 0.6pt + row-border,
          radius: 4pt,
          inset: (left: 0pt, right: 9pt, y: 0pt),
        )[
          #grid(
            columns: (auto, 1fr, auto),
            column-gutter: 9pt,
            align: (center + horizon, left + horizon, right + horizon),
            box(
              fill: accent,
              inset: (x: 9pt, y: 8pt),
              radius: (left: 4pt),
            )[#text(fill: white, weight: "bold")[#label]],
            txt,
            marker,
          )
        ]
      } else if style == "folder" {
        block(width: 100%)[
          #box(
            fill: accent,
            radius: (top: 5pt),
            inset: (x: 10pt, y: 3pt),
          )[#text(fill: white, weight: "bold", size: 0.85em)[Ý #label]]
          #block(
            width: 100%,
            fill: row-fill,
            stroke: 0.7pt + row-border,
            radius: (top-right: 5pt, bottom: 5pt),
            inset: (x: 10pt, y: 7pt),
          )[
            #grid(
              columns: (1fr, auto),
              column-gutter: 8pt,
              align: (left + top, right + top),
              txt,
              marker,
            )
          ]
        ]
      } else if style == "diamond" {
        block(
          width: 100%,
          fill: row-fill,
          stroke: 0.6pt + row-border,
          radius: 4pt,
          inset: (x: 9pt, y: 7pt),
        )[
          #grid(
            columns: (auto, 1fr, auto),
            column-gutter: 8pt,
            align: (center + horizon, left + horizon, right + horizon),
            text(fill: accent, weight: "bold", size: 1.25em)[◆],
            [#text(weight: "bold", fill: accent)[#label)] #txt],
            marker,
          )
        ]
      } else if style == "gradient" {
        let grad = gradient.linear(
          if vis-ans { answer-color.lighten(88%) } else { accent.lighten(88%) },
          white,
          angle: 0deg,
        )
        block(
          width: 100%,
          fill: grad,
          radius: 7pt,
          inset: (x: 9pt, y: 7pt),
        )[
          #grid(
            columns: (auto, 1fr, auto),
            column-gutter: 8pt,
            align: (center + horizon, left + horizon, right + horizon),
            box(
              width: 1.6em,
              height: 1.6em,
              fill: gradient.linear(accent, accent.lighten(35%), angle: 0deg),
              radius: 999pt,
              align(center + horizon)[#text(fill: white, weight: "bold")[#label]],
            ),
            txt,
            marker,
          )
        ]
      } else {
        // checklist
        let mark-icon = if vis-ans {
          text(fill: white, weight: "bold", size: 0.8em)[#if ok { [✓] } else { [✗] }]
        } else {
          none
        }
        let check-box = box(
          width: 1.3em,
          height: 1.3em,
          fill: if vis-ans { answer-color } else { white },
          stroke: if vis-ans { none } else { 0.8pt + palette.border },
          radius: 3pt,
          align(center + horizon)[#mark-icon],
        )
        block(
          width: 100%,
          stroke: (bottom: 0.5pt + luma(225)),
          inset: (x: 3pt, y: 6pt),
        )[
          #grid(
            columns: (auto, auto, 1fr),
            column-gutter: 8pt,
            align: (center + horizon, left + horizon, left + horizon),
            check-box,
            text(weight: "bold", fill: accent)[#label)],
            txt,
          )
        ]
      }
    })
  let statement-render = if style == "table" {
    tbl
  } else {
    stack(
      dir: ttb,
      spacing: calc-stmt-spacing,
      ..list-rows,
    )
  }

  // ── Sinh Tags (Nếu có) ─────────────────────────────────
  let _render-tags = if show-tags and tags.len() > 0 {
    (
      h(1fr)
        + box[
          #for t in tags {
            box(fill: luma(240), inset: (x: 4pt, y: 3pt), radius: 2pt, text(
              size: 0.7em,
              fill: luma(80),
              weight: "bold",
              t,
            ))
            h(2pt)
          }]
    )
  } else { none }

  let q-label = _q-label(prefix, num, accent, style: q-label-style)
  let _stem-w-tags = [#stem #_render-tags]
  let stem-row = if fig == none { [#q-label #_stem-w-tags] } else {
    text-fig(fig, [#q-label #_stem-w-tags], fig-pos: fig-pos, fig-width: fig-width)
  }
  [
    #q-state.markers
    #_tf-meta.update(m => m + ((num: num, id: args.named().at("id", default: none), tags: tags, ans: tf-row),))
    #_question-frame(
      [
        #_maybe-draft(
          [
            #let tf-top-gap = if options-gap != auto { options-gap } else if compact { 0.45em } else { 0.6em }
            #if compact {
              set par(spacing: 0.45em)
              set block(spacing: 0.45em)
              [#stem-row #v(tf-top-gap, weak: true) #pad(left: if style == "table" { 1.5em } else { 1em })[#statement-render]]
            } else [
              #stem-row
              #v(tf-top-gap)
              #pad(left: if style == "table" { 1.5em } else { 1em })[#statement-render]
            ]
            #if lines > 0 { draw-lines(lines) }
            #if mode == "loigiai" and loigiai != none {
              v(0.7em)
              _sol(loigiai, accent)
            }
          ],
          draft: draft,
          draft-width: draft-width,
          draft-lines: draft-lines,
          draft-title: draft-title,
          accent: accent,
        )
      ],
      above: if mode == "dethi" { 0pt } else { auto },
      below: if question-gap == auto { 1.4em } else { question-gap },
      breakable: if breakable == auto { mode != "dethi" } else { breakable },
      boxed: boxed,
      fill: box-fill,
      stroke: box-stroke,
      inset: box-inset,
      radius: box-radius,
    )
  ]
}
#let hoac(..args) = math.cases(delim: "[", ..args.named(), ..args.pos().map(math.display))
#let heva(..args) = math.cases(delim: "{", ..args.named(), ..args.pos().map(math.display))
// tfrac: phân số cỡ inline — dùng trong math mode: $tfrac(1, 2)$
#let tfrac(a, b) = {
  show math.frac: f => f
  scale(x: 72%, y: 72%, origin: center + horizon, reflow: true, math.inline(math.frac(a, b)))
}
// Hệ thống STEP được định nghĩa một lần ở phần đầu file (bản lặp đã gỡ ở 1.1.1).
// ─────────────────────────────────────────────────────────
// SHORT — 4 ô trống / hiện đáp án
// ─────────────────────────────────────────────────────────
#let short(
  stem,
  answer,
  loigiai: none,
  mode: "dethi",
  options-gap: auto,
  question-gap: auto,
  breakable: auto,
  accent: palette.accent,
  fig: none,
  fig-pos: auto,
  fig-width: auto,
  show-boxes: true,
  lines: 0,
  num: auto,
  prefix: "Câu",
  q-label-style: "plain",
  tags: (),
  show-tags: true,
  draft: false,
  draft-width: 30%,
  draft-lines: 5,
  draft-title: [Nháp],
  box-count: 4,
  boxed: false,
  box-fill: white,
  box-stroke: 0.6pt + palette.border,
  box-inset: (x: 10pt, y: 8pt),
  box-radius: 4pt,
  ..args,
) = context {
  let loigiai = _resolve-loigiai(loigiai, args)
  let q-state = _next-question-num(num: num)
  let num = q-state.num

  let widget = if mode == "dethi" {
    stack(dir: ltr, spacing: 3pt, ..range(box-count).map(_ => box(width: 1.9em, height: 1.9em, stroke: 0.7pt + black)))
  } else {
    box(fill: palette.correct.lighten(85%), stroke: 1pt + palette.correct, inset: (x: 10pt, y: 3pt), radius: 3pt)[
      #text(weight: "bold", fill: palette.correct, size: 1.05em)[#answer]
    ]
  }

  // ── Sinh Tags (Nếu có) ─────────────────────────────────
  let _render-tags = if show-tags and tags.len() > 0 {
    (
      h(1fr)
        + box[
          #for t in tags {
            box(fill: luma(240), inset: (x: 4pt, y: 3pt), radius: 2pt, text(
              size: 0.7em,
              fill: luma(80),
              weight: "bold",
              t,
            ))
            h(2pt)
          }]
    )
  } else { none }

  let q-label = _q-label(prefix, num, accent, style: q-label-style)
  let _stem-w-tags = [#stem #_render-tags]
  let sh-top-gap = if options-gap != auto { options-gap } else if mode == "dethi" { 0.45em } else { 0.6em }
  let answer-bar = if show-boxes [
    #v(sh-top-gap, weak: mode == "dethi")
    #pad(left: 1.5em)[
      #stack(dir: ltr, spacing: 6pt, text(weight: "bold")[Đáp số:], widget)
    ]
  ]
  let stem-row = if fig == none { [#q-label #_stem-w-tags#answer-bar] } else {
    _flow(fig, [#q-label #_stem-w-tags], fig-pos, fig-width, after: answer-bar,
      after-width: 1.5em.to-absolute() + 6pt + measure(text(weight: "bold")[Đáp số:]).width + measure(widget).width)
  }
  [
    #q-state.markers
    #_sh-meta.update(m => m + ((num: num, id: args.named().at("id", default: none), tags: tags, ans: answer),))
    #_question-frame(
      [
        #_maybe-draft(
          [
            #if mode == "dethi" {
              set par(spacing: 0.45em)
              set block(spacing: 0.45em)
              stem-row
            } else { stem-row }
            #if lines > 0 { draw-lines(lines) }
            #if mode == "loigiai" and loigiai != none {
              v(0.7em)
              _sol(loigiai, accent)
            }
          ],
          draft: draft,
          draft-width: draft-width,
          draft-lines: draft-lines,
          draft-title: draft-title,
          accent: accent,
        )
      ],
      above: if mode == "dethi" { 0pt } else { auto },
      below: if question-gap == auto { 1.4em } else { question-gap },
      breakable: if breakable == auto { mode != "dethi" } else { breakable },
      boxed: boxed,
      fill: box-fill,
      stroke: box-stroke,
      inset: box-inset,
      radius: box-radius,
    )
  ]
}

#let tl(
  stem,
  loigiai: none,
  mode: "dethi",
  accent: palette.accent,
  fig: none,
  fig-pos: auto,
  fig-width: auto,
  lines: 6,
  num: auto,
  prefix: "Câu",
  q-label-style: "plain",
  draft: false,
  draft-width: 30%,
  draft-lines: 6,
  draft-title: [Nháp],
  boxed: false,
  box-fill: white,
  box-stroke: 0.6pt + palette.border,
  box-inset: (x: 10pt, y: 8pt),
  box-radius: 4pt,
  ..args,
) = context {
  let loigiai = _resolve-loigiai(loigiai, args)
  let q-state = _next-question-num(num: num)
  let num = q-state.num

  let q-label = _q-label(prefix, num, accent, style: q-label-style)
  let stem-row = if fig == none { [#q-label #stem] } else {
    text-fig(fig, [#q-label #stem], fig-pos: fig-pos, fig-width: fig-width)
  }
  [
    #q-state.markers
    #_tl-meta.update(m => m + ((num: num, id: args.named().at("id", default: none)),))
    #_question-frame(
      [
        #_maybe-draft(
          [
            #stem-row
            #if lines > 0 { draw-lines(lines) }
            #if mode == "loigiai" and loigiai != none {
              v(0.7em)
              _sol(loigiai, accent)
            }
          ],
          draft: draft,
          draft-width: draft-width,
          draft-lines: draft-lines,
          draft-title: draft-title,
          accent: accent,
        )
      ],
      below: 1.4em,
      boxed: boxed,
      fill: box-fill,
      stroke: box-stroke,
      inset: box-inset,
      radius: box-radius,
    )
  ]
}

#let tn = mcq
#let ds = tf
#let tln = short

// ── exam-mode ─────────────────────────────────────────────
#let exam-mode(
  mode: "dethi",
  accent: palette.accent,
  opt-style: "plain",
  opt-label-color: auto,
  q-label-style: "plain",
  show-tags: true,
  draft: false,
  draft-width: 30%,
  draft-lines: 5,
  boxed: false,
  box-fill: white,
  box-stroke: 0.6pt + palette.border,
  ..args
) = {
  let params = (
    mode: mode,
    accent: accent,
    opt-style: opt-style,
    opt-label-color: opt-label-color,
    q-label-style: q-label-style,
    show-tags: show-tags,
    draft: draft,
    draft-width: draft-width,
    draft-lines: draft-lines,
    boxed: boxed,
    box-fill: box-fill,
    box-stroke: box-stroke,
    ..args.named()
  )

  (
    tn: tn.with(..params),
    ds: ds.with(..params),
    tln: tln.with(..params),
    tl: tl.with(..params),
    mcq: mcq.with(..params),
    tf: tf.with(..params),
    short: short.with(..params),
  )
}

// ── het (HẾT ĐỀ) ───────────────────────────────────────────
#let het = align(center)[
  #v(2.5em)
  #text(weight: "bold")[----------- HẾT -----------] <end-exam>
  #v(0.4em)
  #text(style: "italic", size: 11pt)[
    Thí sinh không được sử dụng tài liệu. \
    Giám thị không giải thích gì thêm.
  ]
  #v(1.5em)
]

// ── exam-part ─────────────────────────────────────────────
// Mặc định `reset-counter: false` để số câu chạy liên tục toàn đề.
// Nếu muốn một phần bắt đầu lại từ Câu 1, dùng `reset-counter: true`.
#let exam-part(title, count: auto, reset-counter: false, above: 0.65em, below: 0.6em) = {
  // In beamer mode: skip print-only section headers
  if sys.inputs.at("beamer", default: "0") == "1" { return }
  [
    #if reset-counter {
      [#metadata((kind: "question", current: 0)) <se-q-reset>]
    }
    #_part-cnt.step()
    #metadata("part") <ep-marker>
    #block(
      width: 100%,
      above: above,
      below: below,
      sticky: true,
      fill: rgb("#e8f0fc"),
      stroke: (left: 4pt + palette.accent),
      inset: (left: 10pt, right: 8pt, top: 7pt, bottom: 7pt),
      radius: (right: 4pt),
    )[
      #text(weight: "bold")[#title]
      #context {
        let c = count
        if c == auto {
          let markers = query(<ep-marker>)
          let ends = query(<end-exam>)
          let p-idx = query(selector(<ep-marker>).before(here())).len()
          let current-marker = markers.at(p-idx - 1)

          if p-idx < markers.len() {
            c = query(selector(_q-marker).after(current-marker.location()).before(markers.at(p-idx).location())).len()
          } else if ends.len() > 0 {
            c = query(selector(_q-marker).after(current-marker.location()).before(ends.last().location())).len()
          } else {
            c = query(selector(_q-marker).after(current-marker.location())).len()
          }
        }
        let title-str = repr(title)
        let has-cau = title-str.contains("câu") or title-str.contains("câ u")
        if c > 0 and not has-cau {
          h(1fr)
          text(style: "italic", fill: palette.muted)[(#c câu)]
        }
      }
    ]
  ]
}

// ─────────────────────────────────────────────────────────
// HEADER — Tiêu đề đề thi (v7 — nhiều tuỳ chọn)
// ─────────────────────────────────────────────────────────
#let thpt-school-exam(
  body,
  department: "BỘ GIÁO DỤC VÀ ĐÀO TẠO",
  school: "SỞ GIÁO DỤC VÀ ĐÀO TẠO",
  exam-title: "THI THỬ THPT QUỐC GIA 2026",
  subject: "TOÁN - LỚP 12",
  duration: "90 phút",
  structure: auto, // auto = tự đếm từ exam-part
  code: "101",
  footer-left: none,
  accent: palette.accent,
  // ── Tuỳ chọn nâng cao ──
  show-topbar: false, // thanh màu accent trên đỉnh trang
  header-border: true, // đường kẻ dưới tiêu đề
  header-font: "Times New Roman",
  body-font: "Times New Roman",
  body-size: 12pt,
  identity-gap: 0.8em,
  header-gap: 0.45em,
  // ── Font viết tay (tuỳ chọn) ──
  // Truyền tên font để dùng #hw[...] trong nội dung
  // Ví dụ: handwriting-font: "HP001 4 hàng"
  //         handwriting-font: "Bradley Hand"
  handwriting-font: none,
  handwriting-size: 1em, // cỡ chữ tương đối so với body-size
  q-style: "bold", // "bold" | "boxed" | "pill"
  q-color: auto, // auto = accent
  watermark: none, // Chữ in chìm phía sau bộ đề
  watermark-opacity: 0.1,
  watermark-angle: -30deg,
  beamer: sys.inputs.at("beamer", default: "0") == "1", // auto-detect via --input beamer=1
  margin: auto,
) = {
  // In beamer mode: skip all page/header setup, just return body
  if beamer { return body }

  let _q-color = if q-color == auto { accent } else { q-color }

  set page(
    paper: "a4",
    margin: if margin != auto { margin } else { (top: 2cm, bottom: 2cm, x: 1.5cm) },
    background: if show-topbar or watermark != none [
      #if show-topbar {
        place(top + left, context if counter(page).get().first() == 1 {
          rect(width: 100%, height: 5pt, fill: accent)
        })
      }
      #if watermark != none {
        align(center + horizon, rotate(watermark-angle, text(
          size: 60pt,
          fill: luma(100).transparentize(100% - watermark-opacity * 100%),
          weight: "bold",
        )[#watermark]))
      }
    ] else { none },
    footer: context {
      set text(size: 9pt, fill: palette.muted)
      line(length: 100%, stroke: 0.4pt + palette.border)
      v(1pt)
      let locs = query(<end-exam>)
      let cur = counter(page).get().first()
      let final-page = counter(page).final().first()
      let exam-pages = if locs.len() > 0 { locs.last().location().page() } else { final-page }
      let total = if cur > exam-pages { final-page } else { exam-pages }
      grid(
        columns: (1fr, auto),
        align: (left, right),
        if footer-left != none { footer-left } else { [#exam-title — #subject] },
        [Trang #counter(page).display() / #total #if code != "" [— Mã Đề: #code]],
      )
    },
  )
  set text(font: body-font, size: body-size, lang: "vi")
  set par(justify: true, leading: 0.75em)
  show math.frac: math.display
  show math.cases: math.display

  // ── Kích hoạt font viết tay toàn cục ─────────────────────
  // Hàm #hw[...] đã được export ở đầu sang-exam.typ
  // Chỉ cần update state để hw() đọc đúng font
  _hw-font.update(handwriting-font)
  _hw-size.update(handwriting-size)

  // Tự đếm structure nếu = auto
  let struct-content = if structure != auto { structure } else {
    context {
      let mc = _mcq-meta.final().len()
      let tf = _tf-meta.final().len()
      let sh = _sh-meta.final().len()
      let essay = _tl-meta.final().len()
      let parts = ()
      if mc > 0 { parts.push([#mc câu trắc nghiệm]) }
      if tf > 0 { parts.push([#tf đúng/sai]) }
      if sh > 0 { parts.push([#sh trả lời ngắn]) }
      if essay > 0 { parts.push([#essay câu tự luận]) }
      parts.join([, ])
    }
  }

  // Header 2 cột
  v(0.3em)
  grid(
    columns: (1fr, 1fr),
    column-gutter: 8pt,
    align(center)[
      #set text(font: header-font)
      #text(weight: "bold", size: 12pt)[#department] \
      #text(weight: "bold", size: 12pt, fill: accent)[#school] \
      #v(-3pt) #line(length: 35%, stroke: 1pt + accent) #v(1pt)
      #text(style: "italic", size: 10pt)[
        (Đề thi có #context {
          let locs = query(<end-exam>)
          if locs.len() > 0 { locs.last().location().page() } else { counter(page).final().first() }
        } trang)
      ]
    ],
    align(center)[
      #set text(font: header-font)
      #text(weight: "bold", size: 13.5pt, fill: accent)[#upper(exam-title)] \
      #text(weight: "bold", size: 12pt)[MÔN #upper(subject)] \
      #text(style: "italic", size: 10.5pt)[Thời gian làm bài: #duration] \
      #text(style: "italic", size: 10pt)[(Đề có #struct-content)]
    ],
  )

  v(identity-gap)
  grid(
    columns: (1fr, auto),
    column-gutter: 14pt,
    align: (left + bottom, center + bottom),
    {
      set text(size: 11.5pt)
      grid(
        columns: (auto, 1fr),
        row-gutter: 9pt,
        column-gutter: 3pt,
        align: (left + bottom, left + bottom),
        text(weight: "bold")[Họ và tên thí sinh:],
        line(length: 100%, stroke: (paint: black, thickness: 0.6pt, dash: "dotted")),

        text(weight: "bold")[Số Báo Danh:],
        line(length: 100%, stroke: (paint: black, thickness: 0.6pt, dash: "dotted")),
      )
    },
    if code != "" {
      box(stroke: 0.8pt + black, inset: (x: 12pt, y: 7pt))[
        #text(weight: "bold", size: 12pt)[Mã đề thi #code]
      ]
    },
  )
  v(0.55em)
  if header-border { line(length: 100%, stroke: 0.8pt + black) }
  v(header-gap)
  body
}


// ─────────────────────────────────────────────────────────
// PRINT-ANSWER-KEY — 3 bảng đáp án: MCQ / TF / Short
// ─────────────────────────────────────────────────────────
#let _chunk(arr, n) = {
  let out = ()
  let cur = ()
  for x in arr {
    cur.push(x)
    if cur.len() == n {
      out.push(cur)
      cur = ()
    }
  }
  if cur.len() > 0 { out.push(cur) }
  out
}

#let print-answer-key() = context {
  let mcq-ans = _mcq-meta.get()
  let tf-ans = _tf-meta.get()
  let sh-ans = _sh-meta.get()

  v(1.5em)

  // ── Bảng 1: Trắc nghiệm ──────────────────────────────
  if mcq-ans.len() > 0 {
    v(0.8em)
    align(center)[
      #text(weight: "bold", size: 12pt, fill: palette.accent)[BẢNG ĐÁP ÁN — TRẮC NGHIỆM]
    ]
    v(0.3em)
    align(center, table(
      columns: (1fr,) * 5,
      stroke: 0.5pt + rgb("#cbd5e1"),
      align: center + horizon,
      inset: (x: 8pt, y: 6pt),
      ..mcq-ans.map(it => [
        #text(weight: "bold", fill: rgb("#475569"))[#it.num.]
        #h(0.3em)
        #text(weight: "bold", fill: palette.accent)[#it.ans]
      ])
    ))
    v(1em)
  }

  // ── Bảng 2: Đúng/Sai ─────────────────────────────────
  if tf-ans.len() > 0 {
    let tf-cols = calc.max(4, ..tf-ans.map(it => it.ans.len()))
    let tf-labels = ("a", "b", "c", "d", "e", "f").slice(0, calc.min(tf-cols, 6))
    v(0.8em)
    align(center)[
      #text(weight: "bold", size: 12pt, fill: palette.accent)[BẢNG ĐÁP ÁN — ĐÚNG/SAI]
    ]
    v(0.3em)
    align(center, table(
      columns: (1.5fr,) + (1fr,) * tf-labels.len(),
      stroke: 0.5pt + rgb("#cbd5e1"),
      align: center + horizon,
      inset: (x: 8pt, y: 6pt),
      table.cell(fill: rgb("#f1f5f9"), pad(y: 4pt)[#text(weight: "bold", fill: rgb("#334155"))[Câu]]),
      ..(
        tf-labels.map(l => {
          table.cell(fill: rgb("#f1f5f9"), pad(y: 4pt)[#text(weight: "bold", fill: rgb("#334155"))[#l)]])
        })
      ),
      ..tf-ans
        .map(item => {
          let cells = (
            table.cell(fill: rgb("#f8fafc"), pad(y: 4pt)[#text(weight: "bold", fill: rgb("#475569"))[Câu #item.num]]),
          )
          for idx in range(tf-labels.len()) {
            if idx < item.ans.len() {
              let vv = item.ans.at(idx)
              let col = if vv == "Đ" { palette.correct } else { palette.wrong }
              cells = cells + (pad(y: 4pt)[#text(weight: "bold", fill: col)[#vv]],)
            } else {
              cells = cells + ([],)
            }
          }
          cells
        })
        .flatten(),
    ))
    v(1em)
  }

  // ── Bảng 3: Điền số ───────────────────────────────────
  if sh-ans.len() > 0 {
    v(0.8em)
    align(center)[
      #text(weight: "bold", size: 12pt, fill: palette.accent)[BẢNG ĐÁP ÁN — ĐIỀN SỐ]
    ]
    v(0.3em)
    align(center, table(
      columns: (1fr,) * 5,
      stroke: 0.5pt + rgb("#cbd5e1"),
      align: center + horizon,
      inset: (x: 8pt, y: 6pt),
      ..sh-ans.map(it => [
        #text(weight: "bold", fill: rgb("#475569"))[#it.num.]
        #h(0.3em)
        #text(weight: "bold", fill: palette.accent)[#it.ans]
      ])
    ))
  }
}

// ─────────────────────────────────────────────────────────
// CÔNG CỤ TOÁN HỌC (MATH TOOLS)
// ─────────────────────────────────────────────────────────
// vect(AB) → dấu mũi tên chuẩn LaTeX \overrightarrow
#let vect(..args) = {
  let body = args.pos().map(a => if type(a) == str { math.upright(a) } else { a }).join()
  math.accent(body, math.arrow.r)
}

// ─────────────────────────────────────────────────────────
// OMR QR CODE GENERATION (TỰ ĐỘNG TẠO MÃ QR ĐÁP ÁN CHO CHẤM THI)
// ─────────────────────────────────────────────────────────
#import "omr-qr.typ": sang-omr-qr

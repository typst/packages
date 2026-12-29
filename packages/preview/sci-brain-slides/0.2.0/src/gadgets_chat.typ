// sci-brain-slides . dialogue and prompt-transcript gadgets
// ==========================================================
// Pure-Typst chat bubbles (no external package dependency) adapted from
// `pixel-chat.typ` to use `_tint` palette mixing so transcripts remain
// legible across academic, dark, minimal, vibrant, and brand themes.
//
//   #let (chat, msg, chat_sys) = chat-gadgets(deck.palette, sizes: deck.sizes)
//   #chat(
//     chat_sys[Stage 1 · Prompt 2],
//     msg([You], name: [Researcher], me: true)[State the problem, not the method.],
//     msg([AI], name: [Coding Agent])[Locked held-out benchmark.],
//   )

#import "scale.typ": sizes as default-sizes
#import "gadgets_prose.typ": tint-paper, valid-len

#let make(pal, sizes: default-sizes) = {
  let tint = tint-paper.with(pal)

  let msg-fn = (avatar, body, name: none, me: false) => {
    assert(type(avatar) == content or type(avatar) == function,
      message: "msg avatar expects content or a character function; pass image(\"avatar.png\") or initials")
    assert(type(me) == bool, message: "msg me must be a boolean")
    (kind: "msg", avatar: avatar, body: body, name: name, me: me)
  }

  let sys-fn = (body) => (kind: "sys", body: body)

  let chat-fn = (
    ..items,
    width: 100%,
    compact: false,
    size: auto,
    avatar-size: auto,
    reserve: 10%,
  ) => {
    let entries = items.pos()
    assert(entries.len() > 0, message: "chat requires at least one message")
    for it in entries {
      assert(type(it) == dictionary and "kind" in it and it.kind in ("msg", "sys"),
        message: "chat items must be created with msg or chat_sys")
    }
    let fsz = if size == auto { if compact { sizes.caption } else { sizes.normal } } else { size }
    assert(valid-len(fsz), message: "chat size must be a positive absolute length")
    let av-sz = if avatar-size == auto { if compact { 24pt } else { 30pt } } else { avatar-size }
    assert(valid-len(av-sz), message: "chat avatar-size must be a positive absolute length")

    let bg = tint(pal.ink, 5%)
    let me-fill = tint(pal.primary, 16%)
    let me-stroke = 0.5pt + tint(pal.primary, 38%)
    let them-fill = pal.paper_bg
    let them-stroke = 0.5pt + pal.hairline
    let sys-fill = tint(pal.ink, 10%)
    let tail-w = 5pt
    let row-gap = if compact { 6pt } else { 8pt }
    let pad-xy = if compact { (x: 8pt, y: 5.5pt) } else { (x: 10pt, y: 7pt) }

    block(
      fill: bg,
      stroke: 0.6pt + pal.hairline,
      radius: 7pt,
      inset: if compact { 9pt } else { 11pt },
      width: width,
      stack(spacing: row-gap, ..entries.map(m => {
        if m.kind == "sys" {
          align(center, box(
            fill: sys-fill, radius: 3pt, inset: (x: 6.5pt, y: 2.5pt),
            text(size: sizes.chrome, fill: pal.text_soft, m.body),
          ))
        } else {
          let av-box = box(
            width: av-sz, height: av-sz, radius: 4pt,
            fill: pal.paper_bg, stroke: 0.6pt + pal.hairline, clip: true,
            {
              set text(fill: pal.ink, size: sizes.chrome, weight: "bold")
              align(center + horizon, if type(m.avatar) == function {
                (m.avatar)(size: av-sz * 0.86)
              } else {
                set image(width: av-sz, height: av-sz, fit: "cover")
                m.avatar
              })
            },
          )
          let bfill = if m.me { me-fill } else { them-fill }
          let bstroke = if m.me { me-stroke } else { them-stroke }
          let box-part = block(
            fill: bfill, stroke: bstroke, radius: 5pt, inset: pad-xy,
            width: auto, breakable: false,
            {
              set text(size: fsz, fill: pal.text)
              set par(leading: 0.46em, justify: false)
              set align(left)
              m.body
            },
          )
          let tail-part = pad(top: 6pt, polygon(
            fill: bfill,
            ..if m.me { ((0pt, 0pt), (tail-w, 3.5pt), (0pt, 7pt)) }
              else { ((tail-w, 0pt), (0pt, 3.5pt), (tail-w, 7pt)) },
          ))
          let bubble-row = box(grid(
            columns: if m.me { (auto, tail-w) } else { (tail-w, auto) }, align: top,
            ..if m.me { (box-part, tail-part) } else { (tail-part, box-part) },
          ))
          let side = if m.me { right } else { left }
          let labeled = align(side, stack(
            dir: ttb, spacing: 2pt,
            ..if m.name != none { (text(size: sizes.chrome, fill: pal.text_soft)[#m.name],) } else { () },
            bubble-row,
          ))
          block(breakable: false, if m.me {
            grid(columns: (reserve, 1fr, av-sz), column-gutter: 5pt, align: top, [], labeled, av-box)
          } else {
            grid(columns: (av-sz, 1fr, reserve), column-gutter: 5pt, align: top, av-box, labeled, [])
          })
        }
      })),
    )
  }

  (
    chat: chat-fn,
    msg: msg-fn,
    chat_sys: sys-fn,
  )
}

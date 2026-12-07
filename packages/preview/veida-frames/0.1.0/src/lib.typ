/// Resolve a standard photographic aspect ratio label into (w, h) numbers.
#let ratio-dimensions(ratio) = {
  if ratio == "1:1" { (w: 1, h: 1) }
  else if ratio == "4:5" { (w: 4, h: 5) }
  else if ratio == "3:4" { (w: 3, h: 4) }
  else if ratio == "9:16" { (w: 9, h: 16) }
  else if ratio == "3:2" { (w: 3, h: 2) }
  else if ratio == "4:3" { (w: 4, h: 3) }
  else if ratio == "16:9" { (w: 16, h: 9) }
  else if ratio == "21:9" { (w: 21, h: 9) }
  else { (w: 16, h: 9) }
}

/// Render a proportioned photographic aspect-ratio frame box for visual briefs
/// and storyboard layouts.
#let aspect-frame(
  ratio: "16:9",
  width: 100%,
  title: none,
  caption: none,
  accent: rgb("#1d4ed8"),
  fill: luma(248),
  body: none,
) = {
  let dims = ratio-dimensions(ratio)
  block(
    width: width,
    breakable: false,
    radius: 6pt,
    stroke: 0.75pt + luma(215),
    fill: fill,
    inset: 10pt,
  )[
    #if title != none {
      grid(
        columns: (1fr, auto),
        align: (left + horizon, right + horizon),
        text(size: 9.5pt, weight: "semibold", fill: luma(30))[#title],
        box(
          fill: white,
          stroke: 0.5pt + accent,
          radius: 3pt,
          inset: (x: 5pt, y: 2pt),
          text(size: 7.5pt, weight: "semibold", fill: accent)[#ratio],
        ),
      )
      v(6pt)
    }
    #layout(bounds => {
      let frame-h = calc.min(bounds.width * dims.h / dims.w, 160pt)
      rect(
        width: 100%,
        height: frame-h,
        radius: 4pt,
        fill: white,
        stroke: 0.6pt + luma(200),
        inset: 8pt,
      )[
        #align(center + horizon)[
          #if body != none {
            body
          } else {
            text(size: 8.5pt, fill: luma(120))[#ratio Frame]
          }
        ]
      ]
    })
    #if caption != none {
      v(5pt)
      text(size: 8pt, fill: luma(90))[#caption]
    }
  ]
}

/// Render a structured AI image prompt specification card with model, ratio,
/// lighting, lens, and editorial notes.
#let prompt-card(
  title,
  prompt,
  model: "Veida AI Image v1",
  ratio: "4:5",
  lighting: none,
  lens: none,
  notes: none,
  accent: rgb("#1d4ed8"),
) = {
  block(
    width: 100%,
    breakable: false,
    radius: 6pt,
    stroke: 0.75pt + luma(215),
    fill: white,
    inset: 12pt,
  )[
    #grid(
      columns: (1fr, auto),
      align: (left + horizon, right + horizon),
      text(size: 10.5pt, weight: "bold", fill: luma(25))[#title],
      stack(
        dir: ltr,
        spacing: 4pt,
        box(
          fill: luma(242),
          radius: 3pt,
          inset: (x: 6pt, y: 2.5pt),
          text(size: 7.5pt, weight: "semibold", fill: luma(60))[#model],
        ),
        box(
          fill: luma(242),
          radius: 3pt,
          inset: (x: 6pt, y: 2.5pt),
          text(size: 7.5pt, weight: "semibold", fill: accent)[#ratio],
        ),
      ),
    )
    #v(7pt)
    #block(
      width: 100%,
      fill: luma(248),
      stroke: 0.5pt + luma(225),
      radius: 4pt,
      inset: 8pt,
      text(size: 8.5pt, fill: luma(40))[#raw(prompt, block: true)],
    )
    #if lighting != none or lens != none {
      v(6pt)
      let meta = ()
      if lighting != none { meta.push([*Lighting:* #lighting]) }
      if lens != none { meta.push([*Lens:* #lens]) }
      text(size: 8pt, fill: luma(80))[#meta.join([ · ])]
    }
    #if notes != none {
      v(4pt)
      text(size: 8pt, style: "italic", fill: luma(100))[#notes]
    }
  ]
}

/// Arrange multiple aspect frames or prompt cards into a balanced multi-column
/// creative brief grid.
#let shot-sheet(columns: 2, gutter: 10pt, ..items) = {
  grid(
    columns: (1fr,) * columns,
    gutter: gutter,
    ..items.pos(),
  )
}

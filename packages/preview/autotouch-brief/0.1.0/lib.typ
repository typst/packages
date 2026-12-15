// Autotouch Brief — B2B account research dossier and outbound sales brief.
// https://www.autotouch.ai

#let _ink = rgb("#0f172a")
#let _muted = rgb("#475569")
#let _border = rgb("#cbd5e1")
#let _surface = rgb("#f8fafc")

/// Render a key metric tile for executive account summaries.
#let metric-card(label, value, detail: none, accent: rgb("#2563eb")) = {
  box(
    width: 100%,
    inset: 10pt,
    radius: 5pt,
    fill: _surface,
    stroke: (left: 2.5pt + accent, rest: 0.5pt + _border),
  )[
    #text(size: 7.5pt, weight: "semibold", fill: _muted, tracking: 0.05em)[#upper(label)]
    #v(2pt)
    #text(size: 13pt, weight: "bold", fill: _ink)[#value]
    #if detail != none [
      #v(1pt)
      #text(size: 8pt, fill: _muted)[#detail]
    ]
  ]
}

/// Render a horizontal grid of metric cards.
#let metric-grid(..cards, columns: 3) = {
  grid(
    columns: (1fr,) * columns,
    gutter: 8pt,
    ..cards.pos(),
  )
}

/// Highlight a buying signal, trigger event, or timing insight.
#let signal-box(title, body, tag: "Signal", accent: rgb("#2563eb")) = {
  block(
    width: 100%,
    breakable: false,
    inset: 11pt,
    radius: 5pt,
    fill: _surface,
    stroke: (left: 3pt + accent, rest: 0.5pt + _border),
  )[
    #grid(
      columns: (1fr, auto),
      align: horizon,
      text(size: 9.5pt, weight: "bold", fill: _ink)[#title],
      box(
        inset: (x: 6pt, y: 2pt),
        radius: 3pt,
        fill: accent.lighten(85%),
      )[#text(size: 7.5pt, weight: "semibold", fill: accent)[#upper(tag)]],
    )
    #v(4pt)
    #text(size: 9pt, fill: _ink)[#body]
  ]
}

/// Render a clean stakeholder map table.
#let stakeholder-table(rows, accent: rgb("#2563eb")) = {
  table(
    columns: (1.3fr, 1.4fr, 0.9fr, 1.8fr),
    inset: 7pt,
    stroke: (x: none, y: 0.5pt + _border),
    fill: (_, y) => if y == 0 { accent.lighten(90%) } else if calc.odd(y) { white } else { _surface },
    table.header(
      text(size: 8pt, weight: "bold", fill: _ink)[Name],
      text(size: 8pt, weight: "bold", fill: _ink)[Role],
      text(size: 8pt, weight: "bold", fill: _ink)[Priority],
      text(size: 8pt, weight: "bold", fill: _ink)[Outreach Angle],
    ),
    ..rows.flatten().map(cell => text(size: 8.5pt, fill: _ink)[#cell]),
  )
}

/// Render a multi-touch sequence outline block.
#let touch-step(day, channel, objective, message) = {
  block(
    width: 100%,
    breakable: false,
    inset: 9pt,
    radius: 4pt,
    stroke: 0.5pt + _border,
  )[
    #grid(
      columns: (auto, auto, 1fr),
      column-gutter: 8pt,
      align: horizon,
      box(inset: (x: 6pt, y: 2pt), radius: 3pt, fill: _ink)[
        #text(size: 7.5pt, weight: "bold", fill: white)[Day #day]
      ],
      text(size: 8pt, weight: "semibold", fill: _muted)[#upper(channel)],
      text(size: 9pt, weight: "bold", fill: _ink)[#objective],
    )
    #v(4pt)
    #text(size: 8.8pt, fill: _muted)[#message]
  ]
}

/// Main document template for an executive B2B account research dossier.
#let account-brief(
  account: "Target Account",
  domain: none,
  prepared-by: "Revenue Team",
  date: none,
  fit-score: none,
  summary: none,
  accent: rgb("#2563eb"),
  body,
) = {
  set document(title: account + " — Account Research Brief", author: prepared-by)
  set page(
    paper: "us-letter",
    margin: (x: 0.75in, top: 0.8in, bottom: 0.75in),
    header: context {
      if counter(page).get().first() > 1 {
        set text(size: 8pt, fill: _muted)
        grid(
          columns: (1fr, auto),
          [#account — Account Research Brief],
          [#if date != none { date }],
        )
        line(length: 100%, stroke: 0.5pt + _border)
      }
    },
    footer: context {
      line(length: 100%, stroke: 0.5pt + _border)
      v(3pt)
      set text(size: 8pt, fill: _muted)
      grid(
        columns: (1fr, auto),
        [Prepared by #prepared-by],
        [Page #counter(page).display("1 of 1", both: true)],
      )
    },
  )

  set text(size: 9.5pt, fill: _ink, lang: "en")
  set par(leading: 0.65em, justify: false)

  show heading.where(level: 1): it => {
    v(10pt)
    text(size: 11.5pt, weight: "bold", fill: accent)[#it.body]
    v(2pt)
    line(length: 100%, stroke: 0.75pt + accent.lighten(60%))
    v(4pt)
  }

  show heading.where(level: 2): it => {
    v(6pt)
    text(size: 10pt, weight: "bold", fill: _ink)[#it.body]
    v(2pt)
  }

  // Title banner
  block(
    width: 100%,
    inset: 14pt,
    radius: 6pt,
    fill: _ink,
  )[
    #grid(
      columns: (1fr, auto),
      align: (left + horizon, right + horizon),
      [
        #text(size: 8pt, weight: "semibold", fill: accent.lighten(55%), tracking: 0.08em)[ACCOUNT RESEARCH BRIEF]
        #v(3pt)
        #text(size: 18pt, weight: "bold", fill: white)[#account]
        #if domain != none [
          #v(2pt)
          #text(size: 9pt, fill: rgb("#cbd5e1"))[#domain]
        ]
      ],
      [
        #if fit-score != none [
          #box(inset: (x: 10pt, y: 6pt), radius: 4pt, fill: accent)[
            #align(center)[
              #text(size: 7pt, weight: "semibold", fill: white.darken(5%))[ICP FIT]
              #linebreak()
              #text(size: 13pt, weight: "bold", fill: white)[#fit-score]
            ]
          ]
        ]
      ],
    )
    #v(8pt)
    #line(length: 100%, stroke: 0.5pt + rgb("#334155"))
    #v(5pt)
    #text(size: 8pt, fill: rgb("#cbd5e1"))[
      Prepared by *#prepared-by*
      #if date != none [ #h(10pt) · #h(10pt) #date ]
    ]
  ]

  if summary != none {
    v(8pt)
    block(
      width: 100%,
      inset: 10pt,
      radius: 5pt,
      fill: _surface,
      stroke: 0.5pt + _border,
    )[
      #text(size: 9pt, fill: _ink)[#summary]
    ]
  }

  v(4pt)
  body
}

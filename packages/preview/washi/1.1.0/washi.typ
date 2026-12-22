#import "@preview/nth:1.0.1": nth
#import "@preview/num2words:0.2.0": num2words
#import "@preview/decasify:0.11.4": titlecase
#import "@preview/valkyrie:0.2.2" as z

#let _washi-schema = z.dictionary((
  chamber: z.choice(("house", "senate")),
  bill-no: z.integer(min: 1),
  substitute: z.integer(min: 0),
  engrossed: z.integer(min: 0),
  legislature: z.integer(min: 1),
  year: z.integer(min: 1889),
  session: z.string(),
  sponsors: z.array(z.string()),
  title: z.string(),
  requested-by: z.string(optional: true),
  prefiled: z.string(optional: true),
  read-first-time: z.string(optional: true),
  referred-to: z.string(optional: true),
  show-heading: z.boolean(),
  font: z.string(),
))

#let _ord-prefix(n, long-word, short-code) = {
  if n == 0 {
    ([], "")
  } else if n == 1 {
    ([#long-word ], short-code)
  } else {
    ([#upper(num2words(n, lang: "en", form: "ordinal")) #long-word ], str(n) + short-code)
  }
}

#let washi(
  chamber: "house",          // "house" | "senate" (case-insensitive)
  bill-no: 1000,             // int >= 1
  substitute: 0,             // int >= 0
  engrossed: 0,              // int >= 0
  legislature: 70,           // int >= 1
  year: 2027,                // int >= 1889
  session: "regular",        // e.g. "regular", "1st special"
  sponsors: (),              // array of strings
  title: "",                 // text after "AN ACT "
  requested-by: none,
  prefiled: none,
  read-first-time: none,
  referred-to: none,
  show-heading: true,
  font: "Courier New",
  body,
) = {
  let chamber = if type(chamber) == str { lower(chamber.trim()) } else { chamber }
  let _ = z.parse(
    (
      chamber: chamber,
      bill-no: bill-no,
      substitute: substitute,
      engrossed: engrossed,
      legislature: legislature,
      year: year,
      session: session,
      sponsors: sponsors,
      title: title,
      requested-by: requested-by,
      prefiled: prefiled,
      read-first-time: read-first-time,
      referred-to: referred-to,
      show-heading: show-heading,
      font: font,
    ),
    _washi-schema,
  )

  let is-senate = chamber == "senate"
  let (eng-long, eng-short) = _ord-prefix(engrossed, "ENGROSSED", "E")
  let (sub-long, sub-short) = _ord-prefix(substitute, "SUBSTITUTE", "S")

  let long-id = eng-long + sub-long + (if is-senate { [SENATE BILL ] } else { [HOUSE BILL ] }) + [#bill-no]
  let short-id = eng-short + sub-short + (if is-senate { "SB " } else { "HB " }) + str(bill-no)

  let part-counter = counter("washi-part")
  let sec-counter = counter("washi-sec")
  part-counter.update(0)
  sec-counter.update(0)

  let sp2 = [\u{00A0}\u{00A0}]
  let sec-num = context {
    let p = part-counter.get().first()
    let s = sec-counter.get().first()
    if p > 0 { str(p * 100 + s) } else { str(s) }
  }

  set page(
    paper: "us-letter",
    margin: (top: 0.75in, bottom: 0.85in, left: 1.0in, right: 0.9in),
    header: none,
    footer: context {
      set text(font: font, size: 9pt)
      grid(
        columns: (1fr, 1fr, 1fr),
        align: (left, center, right),
        [],
        [p. #counter(page).display()],
        if show-heading { [#short-id] } else { [] },
      )
    },
  )

  set text(font: font, size: 10pt, lang: "en")
  set par(
    leading: 1.05em,
    spacing: 1.15em,
    justify: false,
    first-line-indent: (amount: 0pt, all: true),
  )

  set par.line(
    numbering: none,
    number-align: right,
    number-margin: left,
    numbering-scope: "page",
    number-clearance: 1.5em,
  )

  set underline(stroke: 0.5pt, offset: 2pt, evade: false)
  set strike(stroke: 0.5pt, offset: -0.32em)
  show strike: it => [((] + it + [))]

  show heading: set text(size: 10pt, weight: "regular")

  show heading.where(level: 1): it => {
    part-counter.step()
    sec-counter.update(0)
    v(0.9em)
    block(width: 100%, {
      set par(first-line-indent: (amount: 0pt, all: true))
      align(center, {
        strong([PART ] + context part-counter.display("I"))
        if it.body != [] {
          linebreak()
          strong(upper(it.body))
        }
      })
    })
    v(0.5em)
  }

  show heading.where(level: 2): it => {
    sec-counter.step()
    par(strong([Sec. ] + sec-num + [.]) + sp2 + it.body)
  }

  show heading.where(level: 3): it => {
    sec-counter.step()
    par(strong(underline[NEW SECTION.]) + sp2 + strong([Sec. ] + sec-num + [.]) + sp2 + it.body)
  }

  if show-heading {
    align(center, {
      line(length: 60%, stroke: 0.6pt)
      v(-0.55em)
      strong(long-id)
      v(-0.55em)
      line(length: 60%, stroke: 0.6pt)
    })

    v(0.7em)

    grid(
      columns: (1fr, 1fr, 1fr),
      align: (left + horizon, center + horizon, right + horizon),
      strong[State of Washington],
      strong[#nth(legislature) Legislature],
      strong[#year #titlecase(session.trim()) Session],
    )

    v(0.8em)

    if sponsors.len() > 0 {
      let role = if is-senate {
        if sponsors.len() > 1 { "Senators" } else { "Senator" }
      } else {
        if sponsors.len() > 1 { "Representatives" } else { "Representative" }
      }
      let last-sep = if sponsors.len() == 2 { " and " } else { ", and " }
      par(strong[By] + [ #role #sponsors.join(", ", last: last-sep)])
    }

    block(spacing: 0.35em, {
      set par(leading: 0.55em, spacing: 0.35em)
      if prefiled != none { par([Prefiled #prefiled.]) }
      if read-first-time != none {
        let ref = if referred-to != none { [ Referred to Committee on #referred-to.] } else { [] }
        linebreak()
        par([Read first time #read-first-time.] + ref)
      }
      if requested-by != none { par([Requested by #requested-by.]) }
    })

    v(2.2em)
  }

  let trimmed-title = title.trim()
  if trimmed-title != "" {
    par(strong[AN ACT] + [ #trimmed-title])
    v(1.2em)
  }

  set par.line(numbering: "1")

  par(first-line-indent: (amount: 0pt, all: true))[
    BE IT ENACTED BY THE LEGISLATURE OF THE STATE OF WASHINGTON:
  ]

  set par(
    first-line-indent: (amount: 0.5in, all: true),
    leading: 1.05em,
    spacing: 1.15em,
  )

  body

  v(1.4em)
  set par.line(numbering: none)
  set par(first-line-indent: (amount: 0pt, all: true))
  align(center, "--- END ---")
}

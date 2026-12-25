// Poster: A3–A0, the A4 design scaled up with the paper.
//
// All length tokens are multiplied by (short side of the paper / 210mm), so
// an A1 poster has the proportions of an A4 page, only 2.83× larger.

#import "../tokens.typ": resolve, merge, scale-tokens, u
#import "../grid.typ": span-row-with, check-columns
#import "../components.typ": old-name, names, author-meta, fill-of, one-of, base, content-rules, hrule-with, type-size-with, md, check-flags
#import "../band.typ": slots, page-band, logo-image
#import "../i18n.typ": format-date

// Short side of the ISO papers a poster is usually printed on.
#let _short-side = (a4: 210mm, a3: 297mm, a2: 420mm, a1: 594mm, a0: 841mm)

// Poster defaults at A4 scale (before scaling).
#let _poster = (
  margin: (left: 20mm, right: 12mm, top: 16mm, bottom: 20mm),
  size: (small: 7.5pt, body: 9.5pt, large: 14pt, display: 34pt),
  pitch: (small: 0.875, body: 1, large: 1.5, display: 3.5),
)

/// Scientific or exhibition poster.
///
/// - title, subtitle: content or markup string
/// - authors: string | content | array of strings (joined with commas)
/// - institution: e.g. university and department, top left
/// - event, date: shown top right
/// - logo: none | path(..) | image(..). Top left; also `logo` in a header or
///   footer slot
/// - paper: "a3" | "a2" | "a1" (default) | "a0"
/// - landscape: turn the paper to landscape
/// - columns: text columns of the body (default 3; must divide 12 for grid alignment)
/// - footer: none (default) | content for the bottom row (contact, URL, QR
///   code, …) | (left:, middle:, right:) slots
/// - header: none (default) | slots | content, above the head
/// - head-fill: none (default) | "accent" | "ink": the head on a full-bleed
///   colour field, with white text
/// - numbering: "01" (default) | "1" | none; section numbers, none for plain headings
/// - tokens, accent: design overrides, applied before scaling
/// - equation-numbering: "all" (default) | "labelled" | none.
///   Which equations get a number: all, only those with a label, or none
/// - affiliation, band: (old name) stops the build with the new name
#let poster(
  title: none,
  subtitle: none,
  authors: none,
  institution: none,
  event: none,
  date: none,
  logo: none,
  paper: "a1",
  landscape: false,
  columns: 3,
  footer: none,
  header: none,
  head-fill: none,
  numbering: "01",
  equation-numbering: "all",
  tokens: (:),
  accent: auto,
  affiliation: auto,
  band: auto,
  body,
) = {
  one-of("poster", "equation-numbering", equation-numbering, ("all", "labelled", none))
  old-name("poster", "affiliation", affiliation, "`institution`")
  old-name("poster", "band", band, "`head-fill: \"accent\"` (or `\"ink\"`, `none`)")
  one-of("poster", "head-fill", head-fill, (none, "none", "accent", "ink"))
  let filled = head-fill in ("accent", "ink")
  one-of("poster", "paper", paper, _short-side.keys())
  check-flags("poster", (landscape: landscape,))
  let k = _short-side.at(paper) / 210mm
  let t = scale-tokens(resolve(merge(merge(_poster, tokens), (paper: paper)), accent: accent, logo: logo), k)
  let logo = t.logo
  set document(title: if type(title) == str { title } else { none }, author: author-meta(authors))
  show: base.with(t)
  show: content-rules.with(t, equations: equation-numbering)
  set page(flipped: landscape)

  check-columns("poster", columns)
  let span = calc.div-euclid(t.columns, columns)
  // The head's right block: one text column, at most 4 grid columns wide,
  // so a one- or two-column poster keeps event and date beside the title.
  let side = calc.min(span, 4)
  set page(
    header: page-band(t, kind: "header", spans: (left: 6, right: 2), slots(header, (first: true), who: "poster", kind: "header")),
    footer: page-band(t, rule: "regular", gap: u(t, 1), fill: t.ink, spans: (left: 6, right: 2), slots(footer, (:), who: "poster")),
    footer-descent: u(t, 1.5),
  )

  // Section headings: accent number and title, hair rule above.
  set heading(numbering: numbering)
  show heading.where(level: 1): it => block(above: u(t, 3), below: u(t, 1.25), sticky: true, {
    hrule-with(t, strength: "hair", below: u(t, 1))
    type-size-with(t, "large", weight: "bold", {
      if it.numbering != none {
        text(fill: t.accent, number-type: "lining", number-width: "tabular", counter(heading).display(it.numbering))
        h(u(t, 1))
      }
      it.body
    })
  })
  show heading.where(level: 2): it => block(above: u(t, 1.5), below: u(t, 0.75), sticky: true, text(weight: "bold", it.body))

  // ---- Head
  let fg = if filled { white } else { t.ink }
  let soft = if filled { white } else { t.gray }
  let head = {
  set text(fill: fg)
  span-row-with(t,
    (calc.min(2 * span, t.columns - side), {
      if logo != none {
        logo-image(logo, u(t, 3), who: "poster")
        v(u(t, 1))
      }
      if institution != none { text(weight: "bold", md(institution)) }
    }),
    (x: t.columns - side + 1, span: side, body: {
      (
        if event != none { text(weight: "bold", md(event)) },
        if date != none { text(fill: soft, format-date(t, date)) },
      ).filter(x => x != none).join(linebreak())
    }),
  )
  v(u(t, 3))
  if not filled { hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 2)) }
  block({
    set text(hyphenate: false)
    type-size-with(t, "display", weight: "bold", fill: fg, md(title))
  })
  if subtitle != none {
    v(u(t, 1))
    span-row-with(t, (t.columns - side, type-size-with(t, "large", fill: soft, md(subtitle))))
  }
  if authors != none {
    v(u(t, 2))
    span-row-with(t, (t.columns - side, type-size-with(t, "large", fill: fg, names(authors))))
  }
  }
  if filled {
    // Bleed the field to the page edges, the text stays on the grid.
    pad(left: -t.margin.left, right: -t.margin.right, top: -t.margin.top, block(
      fill: fill-of(t, head-fill),
      width: 100%,
      inset: (left: t.margin.left, right: t.margin.right, top: t.margin.top, bottom: u(t, 3)),
      below: u(t, 3),
      head,
    ))
  } else {
    head
    v(u(t, 3))
  }

  // ---- Body
  std.columns(columns, gutter: t.gutter, body)
}

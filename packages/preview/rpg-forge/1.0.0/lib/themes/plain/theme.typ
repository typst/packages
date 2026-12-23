// "plain": a sober theme with no image, cheap to print at home.
// It only uses fonts embedded in Typst, so it works everywhere.
// It is also the reference for the keys a theme must define (see theme/schema.typ).
#let plain = (
  name: "plain",
  fonts: (
    body: ("Libertinus Serif", "New Computer Modern"),
    heading: ("Libertinus Serif", "New Computer Modern"),
    display: ("Libertinus Serif", "New Computer Modern"),
    mono: ("DejaVu Sans Mono",),
  ),
  sizes: (
    body: 10pt,
    title: 30pt,
    subtitle: 14pt,
    h1: 18pt,
    h2: 13.5pt,
    h3: 11pt,
  ),
  colors: (
    ink: rgb("#1c1c1c"),
    paper: none,             // no fill: the paper colour of the printer
    primary: rgb("#1f3a5f"),
    on-primary: white,       // text drawn on a primary background (title bands, table headers)
    secondary: rgb("#5b7290"),
    accent: rgb("#9c3a2a"),
    muted: rgb("#6e6e6e"),
    table-stripe: rgb("#eef1f5"),
  ),
  page: (
    background: none,        // content drawn behind every page, or none
    margin: (x: 2cm, top: 2.5cm, bottom: 2.5cm),
    column-gutter: 0.8cm,
    screen-margin: 1.5cm,    // margin of gm-screen panels
    header-rule: true,       // thin line under the running title
  ),
  // Frame settings by usage: see frames/frame.typ. Functions follow `customize`.
  frames: (
    callout: (theme, accent) => (stroke: 0.8pt + accent),
    sidebar: (theme, accent) => (
      fill: theme.colors.table-stripe,
      stroke: none,
      title-style: "inline",
      title-fill: accent,
    ),
    read-aloud: (theme, accent) => (
      fill: theme.colors.accent.lighten(92%),
      stroke: (left: 2.5pt + theme.colors.accent),
      radius: 0pt,
    ),
    stat-block: (theme, accent) => (
      stroke: (top: 2pt + accent, bottom: 2pt + accent),
      radius: 0pt,
      inset: (x: 2pt, y: 6pt),
      breakable: false,
    ),
    // A dashed border to cut along.
    handout: (theme, accent) => (
      stroke: (paint: theme.colors.muted, thickness: 0.8pt, dash: "dashed"),
      radius: 0pt,
      inset: (x: 12pt, y: 10pt),
      title-style: "inline",
      title-fill: theme.colors.ink,
      title-align: center,
    ),
  ),
  ornaments: (
    heading-rule: true,      // thin line under level-1 headings
    // Term lists: the term in bold, primary colour, followed by a colon
    // (with a non-breaking space before it in French).
    terms: theme => (
      term: t => text(fill: theme.colors.primary, t),
      separator: context if text.lang == "fr" { [~: ] } else { [: ] },
    ),
  ),
  components: (:),
)

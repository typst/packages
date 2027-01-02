// The 2014 look: the values `default-config-14` shows and that every config
// group with `style: 2014` (or `auto` under a 2014 document) starts from.
// Keys here are the API: the 2024 preset has the same ones.
#import "../utils/config-utils.typ": colors, font-family, font-size, font-weight
#import "../utils/utils.typ": faux-smallcaps, merge-dicts
#import "../components/monster/styles.typ": monster-2014

#let style = 2014

#let page = (
  paper: "us-letter",
  fill: auto, // white
  background: image("/assets/paper/default-2014.jpg", width: 100%, height: 100%),
  // as `x` / `y`, so a user's `left`, `top`, `inside` / `outside` merge over it
  margin: (x: 0.70in, y: 0.75in),
  // footer-descent: -100em,
)

#let theme-base = (
  text: (
    fill: colors.darkest,
    font: font-family.main,
    size: font-size.normalsize,
    weight: font-weight.normal,
    hyphenate: true,
    tracking: -0.2pt,
  ),
  heading: (
    level-1: (
      text: (
        fill: colors.titlered,
        font: font-family.main,
        weight: font-weight.normal,
        size: font-size.Huge,
        stroke: none, // no outline (0pt still draws a hairline in PDF viewers)
      ),
      text-style: none, // smallcaps, emph, etc
      // // linespread: 0.9pt,
      to: none, // odd, even
      // the "Part N" prefix (with `show-part`), inside the title's text
      label: (text: (:), text-style: none),
      // an ornament under the title (content, e.g. an image), or none
      decoration: none,
    ),
    level-2: (
      text: (
        fill: colors.titlered,
        font: font-family.main,
        weight: font-weight.normal,
        size: font-size.huge,
        stroke: none, // no outline (0pt still draws a hairline in PDF viewers)
      ),
      // linespread: 0.9pt,
      text-style: none,
      // the "Chapter N:" prefix (with `show-chapter`), inside the title's text
      label: (text: (:), text-style: none),
      // an ornament under the title (content, e.g. an image), or none
      decoration: none,
    ),
    level-3: (
      text: (
        fill: colors.titlered,
        font: font-family.main,
        weight: font-weight.normal,
        size: font-size.LARGE,
      ),
      // linespread: 0.9pt,
      text-style: smallcaps,
    ),
    level-4: (
      text: (
        fill: colors.titlered,
        font: font-family.main,
        weight: font-weight.normal,
        size: font-size.Large,
      ),
      // linespread: 0.9pt,
      text-style: smallcaps,
      decorative-line: line(stroke: (paint: colors.titlegold, thickness: 1.2pt), length: 100%),
      spacing: 3pt,
      vertical-spacing: -4pt,
    ),
    level-5: (
      text: (
        fill: colors.titlered,
        font: font-family.main,
        weight: font-weight.normal,
        size: font-size.large,
      ),
      // linespread: 0.9pt,
      text-style: smallcaps,
    ),
    level-6: (
      text: (
        font: font-family.main,
        size: font-size.normalsize,
      ),
      text-style: emph,
    ),
    level-7: (
      text: (
        font: font-family.main,
        size: font-size.normalsize,
      ),
      text-style: emph,
    ),
  ),
  outline: (
    indent: true,
    repeated-sequence: box(width: 1fr, repeat([.], gap: 0.15em, justify: true)),
    decorative-spacer: box(width: 1fr, line(stroke: (paint: colors.titlegold, thickness: 1.2pt), length: 100%)),
    heading: (
      level-1: (
        text: (
          fill: colors.titlered,
          font: font-family.main,
          weight: font-weight.normal,
          size: font-size.LARGE,
        ),
        text-style: smallcaps,
      ),
      level-2: (
        text: (
          fill: colors.titlered,
          font: font-family.main,
          weight: font-weight.normal,
          size: font-size.Large,
        ),
        text-style: smallcaps,
      ),
      level-3: (
        text: (
          fill: colors.titlered,
          font: font-family.main,
          weight: font-weight.normal,
          size: font-size.large,
        ),
        text-style: none,
      ),
      level-4: (
        text: (
          fill: colors.darkest,
          font: font-family.main,
          weight: font-weight.normal,
          size: font-size.normalsize,
        ),
        text-style: none,
      ),
      level-5: (
        text: (
          fill: colors.darkest,
          font: font-family.main,
          weight: font-weight.normal,
          size: font-size.normalsize,
        ),
        text-style: none,
      ),
    ),
  ),
  table: (
    title: (
      text: (
        fill: colors.darkest,
        font: font-family.secondary,
        weight: font-weight.bold,
        size: font-size.large,
      ),
      text-style: faux-smallcaps,
    ),
    header: (
      text: (
        weight: font-weight.bold,
        fill: colors.darkest,
        font: font-family.secondary,
      ),
    ),
    text: (
      fill: colors.darkest,
      font: font-family.secondary,
      size: font-size.small,
    ),
    cell: (
      primary: (
        fill: colors.PhbLightGreen,
      ),
      secondary: (
        fill: none,
      ),
    ),
  ),
  dropcap: (
    dropcap: (
      height: 4,
      justify: true,
      gap: 4pt,
      font: font-family.initial,
      fill: colors.darkest,
    ),
    first-line-style: smallcaps,
  ),
  area: (
    heading: (
      level-1: (
        text: (
          fill: colors.titlered,
          font: font-family.main,
          weight: font-weight.normal,
          size: font-size.Large,
        ),
        text-style: smallcaps,
        numbering: "1",
      ),
      level-2: (
        text: (
          fill: colors.titlered,
          font: font-family.main,
          weight: font-weight.normal,
          size: font-size.normalsize,
        ),
        text-style: smallcaps,
        numbering: "1.a",
      ),
    ),
    text: (
      fill: colors.darkest,
      font: font-family.main,
    ),
    decorative-line: line(stroke: (paint: colors.titlegold, thickness: 1.2pt), length: 100%),
  ),
  commentbox: (
    // a notched double frame instead of `background` (see the 2024 preset)
    frame: none,
    // the disc of `dnd-comment(badge: 1)`
    badge: (
      fill: colors.titlered,
      stroke: none,
      size: 1.4em,
      text: (fill: white, font: font-family.secondary, weight: font-weight.bold, size: font-size.footnotesize),
      // the center of the disc, from the top-left of the box's content
      dx: -8pt,
      dy: -8pt,
    ),
    background: (
      fill: colors.PhbLightGreen,
      inset: 3pt,
      outset: 5pt,
      width: 100%,
    ),
    heading: (
      level-1: (
        text: (
          font: font-family.secondary,
          fill: colors.darkest,
          weight: font-weight.bold,
          size: font-size.small,
        ),
        text-style: faux-smallcaps,
      ),
    ),
    text: (
      fill: colors.darkest,
      font: font-family.secondary,
      size: font-size.small,
      weight: font-weight.normal,
    ),
  ),
  feat: (
    heading: (
      level-1: (
        text: (
          fill: colors.titlered,
          font: font-family.main,
          size: font-size.large,
          weight: font-weight.normal,
        ),
        text-style: smallcaps,
      ),
      level-2: (
        text: (
          fill: colors.titlered,
          font: font-family.main,
          size: font-size.small,
          weight: font-weight.normal,
        ),
        text-style: emph,
      ),
    ),
    text: (
      fill: colors.darkest,
      font: font-family.main,
      size: font-size.normalsize,
    ),
    decorative-line: line(stroke: (paint: colors.titlegold, thickness: 1.2pt), length: 100%),
  ),
  item: (
    heading: (
      level-1: (
        text: (
          fill: colors.titlered,
          font: font-family.main,
          size: font-size.small,
          weight: font-weight.normal,
        ),
        text-style: smallcaps,
      ),
      level-2: (
        text: (font: font-family.main, size: font-size.small, weight: font-weight.normal),
        text-style: emph,
      ),
    ),
    text: (
      font: font-family.main,
      size: font-size.small,
      fill: colors.darkest,
    ),
  ),
  // `dnd-image`: a framed picture with a caption over it or next to it
  image: (
    frame: (
      stroke: 1.2pt + colors.titlegold, // the outer line (none: no frame)
      shape: "square", // its corners: "square", "concave", "chamfer", "step", or one per corner
      notch: 0pt, // the size of shaped corners
      inner: 0.4pt + colors.titlegold, // the inner line (or none)
      inner-offset: 1.5pt, // its distance inside the outer line
      inner-shape: "square",
      inner-notch: 0pt,
      inset: 3.5pt, // from the outer line to the picture (0pt: the picture runs under the lines)
      corner: none, // content centered on each outer corner
      clip: "outer", // the line the picture is cut to (to its shape): "outer" or "inner"
    ),
    caption: (
      text-style: none,
      align: center,
      width: 90%, // of the picture
      // captions over the picture (position: "bottom" / "top")
      inside: (
        text: (fill: white, font: font-family.caption, size: font-size.small, tracking: 0.04em),
        // behind the caption, for legibility: the color a gradient fades to
        // (towards the caption), or a gradient, or none
        backdrop: black.transparentize(45%),
        inset: (x: 1em, top: 1.4em, bottom: 0.8em),
        header: none, // an ornament above the caption
        footer: none, // an ornament below it
      ),
      // captions outside the frame (position: "below" / "above")
      outside: (
        text: (fill: colors.darkest, font: font-family.caption, size: font-size.small, tracking: 0.04em),
        gap: 0.5em,
        header: none,
        footer: none,
      ),
    ),
    spacing: 1em,
  ),
  readaloud: (
    block: (
      width: 100%,
      inset: 1em,
      above: 1em,
      below: 1em,
      stroke: (
        left: 1.2pt + colors.titlered,
        right: 1.2pt + colors.titlered,
      ),
      breakable: true,
      fill: colors.bgtan.transparentize(30%),
    ),
    corner: (
      dx: 1em,
      dy: 1em,
      radius: 2pt,
      fill: colors.titlered, // the color of the default ornament
      draw: auto, // the ornament: auto (a circle of `radius` and `fill`), any content, or none
    ),
    text: (
      fill: colors.darkest,
      font: font-family.secondary,
      size: 0.82em,
    ),
  ),
  sidebar: (
    // I'm not making this as customizable as the readaloud. Open an Issue or PR if you want more customization options.
    background: (fill: colors.PhbLightGreen),
    edge: (fill: colors.darkest),
    heading: (
      level-1: (
        text: (
          font: font-family.secondary,
          fill: colors.darkest,
          weight: font-weight.bold,
          size: font-size.small,
        ),
        text-style: faux-smallcaps,
      ),
    ),
    text: (
      font: font-family.secondary,
      size: font-size.small,
      fill: colors.darkest,
    ),
  ),
  spell: (
    title: (
      text: (
        fill: colors.titlered,
      ),
      text-style: smallcaps,
    ),
    level: (
      text: (
        style: "italic",
      ),
    ),
    text: (
      font: font-family.main,
      size: font-size.normalsize,
      fill: colors.darkest,
      weight: font-weight.normal,
    ),
  ),
  // Monster statblocks: the options below, plus the statblock look from
  // lib/components/monster/styles.typ (merged in at the end of this file).
  monster: (
    // sections after the statblock body: lair actions / regional effects /
    // mythic encounter (needs `legendary-groups:`), and variant sidebars /
    // dragon spellcasting / footer / "Summoned By". Per call: `dnd-monster(m, lair: false, variants: false)`.
    show-lair: true,
    show-variants: true,
    // variants left out by name (case ignored), e.g. ("Customizing Dragons",
    // "Dragons as Innate Spellcasters"); the others stay. Per call:
    // `dnd-monster(m, hide-variants: (..))`.
    hide-variants: (),
    // list every statblock in the outline (table of contents) at this heading
    // level, e.g. 3 under the chapters of a compendium; none: not listed.
    // Per call: `dnd-monster(m, outline: 2)`.
    outline: none,
    // the user's non-SRD content (not shipped), e.g. `json("non-srd.json")`; see docs/non-srd.example.json
    non-srd: none,
  ),
  footer: (
    // 2024 only for now: distances from the paper's edges (see the 2024 preset)
    edge: none,
    rule-at: 50%, // 2024 layout only: the height of the art's hairline
    image: (
      left: image("/assets/footer/default/l.png"),
      right: image("/assets/footer/default/r.png"),
      scale: 133%,
    ),
    number: (
      text: (
        fill: colors.titlegold,
        font: font-family.main,
        size: font-size.normalsize, //or normal
        weight: font-weight.medium,
      ),
      dx: -15.5%,
      dy: 77%,
      debug-circle-fill: none,
    ),
    chapter: (
      text: (
        fill: colors.titlegold,
        font: font-family.main,
        size: font-size.small,
        weight: font-weight.medium,
      ),
      text-style: smallcaps,
      dx: -6%,
      dy: 76%,
    ),
  ),
  // The cover (`title-page`): a full page without footer. Over cover art
  // (`image:`), `on-image` recolors the texts and a scrim darkens the art
  // behind the title (a gradient from the title's side of the page).
  title-page: (
    // where the title sits on the page (top, horizon or bottom), and its
    // distance from that side, without and with cover art
    position: (plain: top, image: top),
    dy: (plain: 18%, image: 4%),
    label: (
      text: (fill: colors.titlered, font: font-family.main, size: font-size.large, tracking: 0.06em),
      text-style: smallcaps,
    ),
    title: (
      text: (fill: colors.titlered, font: font-family.main, size: 44pt, weight: font-weight.normal),
      text-style: smallcaps,
    ),
    // under the title (content, e.g. an `ornament(..)`), or none
    decoration: line(stroke: (paint: colors.titlegold, thickness: 1.2pt), length: 45%),
    subtitle: (
      text: (fill: colors.darkest, font: font-family.main, size: font-size.Large, style: "italic"),
      text-style: none,
    ),
    author: (text: (fill: colors.darkest, font: font-family.main, size: font-size.large), text-style: smallcaps),
    date: (text: (fill: colors.darkest, font: font-family.main, size: font-size.normalsize)),
    // the `publisher:` mark, a logo (`width` sizes an image) or a name
    publisher: (align: bottom + left, width: 18%),
    on-image: (
      // the fill of the title, subtitle, authors and date, and of the label
      // (none: its own)
      fill: colors.bgtan,
      label-fill: colors.titlegold,
      title-stroke: 0.8pt + colors.titlered,
      scrim: black.transparentize(35%),
      scrim-height: 45%,
    ),
  ),
  // The credits page (`credits-page`), as page 2 of a book: credits, the
  // cover note and a disclaimer at the top, legal notices at the bottom.
  credits-page: (
    title: (
      text: (fill: colors.titlered, font: font-family.main, size: font-size.LARGE),
      text-style: smallcaps,
    ),
    text: (fill: colors.darkest, font: font-family.main, size: font-size.small),
    // "run-in": "Role: names" on one line; "stacked": the role over the names
    layout: "run-in",
    columns: 2,
    gutter: 2em,
    // the indent of a credit's second line, the space between lines (and
    // credits), and between groups
    indent: 1em,
    spacing: 0.5em,
    group-spacing: 1.1em,
    role: (text: (weight: font-weight.bold), text-style: none),
    names: (text: (:)),
    // "On the Cover", "Disclaimer": run-in labels
    label: (text: (weight: font-weight.bold), text-style: none),
    legal: (text: (size: font-size.scriptsize), spacing: 0.7em),
  ),
  bibliography: (),
)

// the statblock look lives in monster/styles.typ; the group shows it in full
#let theme = merge-dicts(theme-base, (monster: merge-dicts(monster-2014, theme-base.monster)))

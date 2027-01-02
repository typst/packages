#import "../../utils/config-utils.typ": colors, font-family, font-size, font-weight
#import "../../utils/utils.typ": faux-smallcaps

// The looks of the statblock styles: 2014, "2014-modern" and 2024. They are not in the config: the
// statblock starts from the style chosen by `theme.monster.style` (or
// `dnd-monster(style: ..)`), then merges `theme.monster` and the call's
// `config:` over it, so overrides apply to whichever style is used.

// 2014 statblock: Monster Manual (2014) look.
#let monster-2014 = (
  // the creature's name
  name: (
    text: (
      fill: colors.titlered,
      font: font-family.main,
      weight: font-weight.bold,
      size: font-size.Large,
    ),
    text-style: none,
  ),
  // "Actions", "Reactions", ... with a rule under
  section: (
    text: (
      fill: colors.titlered,
      size: font-size.large,
    ),
    text-style: smallcaps,
    line: line(stroke: 0.7pt + colors.titlered, length: 100%),
  ),
  // "Armor Class", ...
  label: (
    text: (
      fill: colors.titlered,
      weight: font-weight.bold,
      size: font-size.small,
    ),
    text-style: none,
  ),
  // "Scimitar.", "Nimble Escape."
  entry-name: (
    text: (
      fill: colors.titlered,
      weight: font-weight.bold,
      style: "italic",
      size: font-size.small,
    ),
    text-style: none,
  ),
  // list items inside entries
  item-name: (
    text: (
      fill: colors.darkest,
      weight: font-weight.bold,
      size: font-size.small,
    ),
    text-style: none,
  ),

  // 2014 only: the tapered red rule between blocks and the gold top/bottom ribbons
  bar: (fill: colors.rulered),
  ribbon: (fill: colors.statblockribbon),
  background: (
    fill: colors.statblockbg.transparentize(40%),
  ),
  text: (
    font: font-family.secondary,
    size: font-size.small,
  ),
)

// "2014-modern" statblock: the 2024 layout (AC and Initiative, the MOD/SAVE
// table, the 2024 wording) in 2014 colors: a cream panel framed by thin
// red-brown rules, bold serif name, red section headings with a rule, and the
// ability table on shaded cells. It was the 2024 look before 1.0; pick it with
// `theme.monster.style: "2014-modern"` or `dnd-monster(m, style: "2014-modern")`.
// Same keys as the 2024 look (`type-line`, `abilities`, `rule`, `name-rule`,
// `gap`, `stat-indent`, `ac-split` are only in these two).
#let monster-2014-modern = (
  background: (
    fill: rgb("f6efdf"),
    stroke: (top: 1.2pt + rgb("8a2a18"), bottom: 1.2pt + rgb("8a2a18")),
  ),
  text: (
    font: font-family.secondary,
    size: font-size.small,
    fill: colors.darkest,
  ),
  name: (
    text: (font: font-family.main, size: font-size.LARGE, weight: font-weight.bold, fill: rgb("7a1f12")),
    text-style: none,
  ),
  type-line: (text: (style: "italic")), // 2024 only
  // "AC", "HP", "Skills", ...
  label: (text: (weight: font-weight.bold, fill: rgb("7a1f12")), text-style: none),
  // "Traits", "Actions", ...
  section: (
    text: (font: font-family.main, size: font-size.Large, weight: font-weight.normal, fill: rgb("7a1f12")),
    text-style: smallcaps,
    line: line(stroke: 0.8pt + rgb("7a1f12"), length: 100%),
  ),
  // "Scimitar.", "Nimble Escape."
  entry-name: (text: (weight: font-weight.bold, style: "italic"), text-style: none),
  // list items inside entries
  item-name: (text: (weight: font-weight.bold, style: "italic"), text-style: none),
  abilities: (
    header: (text: (size: 0.75em, weight: font-weight.bold, fill: rgb("7a1f12"))),
    name: (text: (weight: font-weight.bold, fill: rgb("7a1f12")), text-style: none),
    score-fill: rgb("e9dfc8"),
    mod-fill: rgb("ddcfb0"),
    gutter: 3pt,
    // of each ability: name, score, MOD, SAVE
    columns: (auto, auto, 1fr, 1fr),
    row-gutter: 1pt,
    // between MOD and SAVE
    mod-gutter: 2pt,
    inset: (x: 3pt, y: 1.5pt),
    // three abilities a row from this width, when they fit (two below it)
    three-from: 8cm,
    score-align: center,
    // above and below the table
    spacing: 0.6em,
  ),
  // between the blocks of the statblock (none: `gap` of space)
  rule: line(stroke: 0.6pt + rgb("8a2a18"), length: 100%),
  gap: 0.2em,
  // under the name, or none
  name-rule: none,
  // indent of the later lines of a stat line ("Immunities ..."); none: the
  // lines of a block run in one paragraph
  stat-indent: none,
  // with `stat-indent`: the space around each stat line
  stat-spacing: 0.45em,
  // between traits, actions, ...
  entry-sep: linebreak(),
  // between paragraphs (and entries, with `entry-sep: parbreak()`)
  paragraph-spacing: 0.45em,
  // above "Traits", "Actions", ... (auto: the paragraph spacing)
  section-spacing: auto,
  // "Legendary Action Uses: 3. ..."
  legendary-intro: (text: (:)),
  // the line spacing of a section title on two lines, or none (as the text)
  section-leading: none,
  // from the section title to its rule (pulls the rule up under the text)
  section-line-offset: -0.65em,
  // before the names of list items (and of named blocks) inside entries
  item-indent: 1em,
  // lair, regional and variant sections: list items one a line, their first
  // `list-lead-words` words in `list-lead`; none: the entries as they come
  list-lead-words: none,
  list-lead: (text: (weight: font-weight.bold)),
  // multiplies `dnd-monster(correction-factor:)`: two-column statblocks are
  // balanced by an estimate of their height (Typst can't balance columns)
  correction-factor: 1,
  // where "Initiative" starts on the AC line (a fraction of the width), or none: after AC
  ac-split: none,
)

// 2024 statblock: the 2024 Monster Manual. A light panel in a thin gray
// rounded frame, the name in maroon small caps over a maroon rule, black
// bold labels, maroon small-caps section headings over a rule, the ability
// table on two tints (the score lighter than MOD / SAVE), sans text.
#let maroon-2024 = rgb("7d2a1c")
#let monster-2024 = (
  background: (
    fill: rgb("efebe7"),
    stroke: 0.9pt + rgb("8e8a86"),
    radius: 7pt,
    inset: (x: -0.20em, y: -0.20em),
  ),
  text: (
    font: font-family.secondary,
    size: font-size.small,
    fill: colors.ink2024,
  ),
  name: (
    text: (font: font-family.secondary, size: 16pt, weight: font-weight.bold, fill: maroon-2024, tracking: 0.02em),
    text-style: faux-smallcaps,
  ),
  type-line: (text: (style: "italic")),
  label: (text: (weight: font-weight.bold, fill: colors.ink2024), text-style: none),
  section: (
    text: (
      font: font-family.secondary,
      size: font-size.Large,
      weight: font-weight.normal,
      fill: maroon-2024,
      tracking: 0.02em,
    ),
    text-style: faux-smallcaps,
    line: line(stroke: 0.7pt + maroon-2024, length: 100%),
  ),
  entry-name: (text: (weight: font-weight.bold, style: "italic"), text-style: none),
  item-name: (text: (weight: font-weight.bold, style: "italic"), text-style: none),
  abilities: (
    header: (text: (size: 0.65em, weight: font-weight.normal, fill: rgb("5a5550"))),
    name: (text: (weight: font-weight.bold, fill: maroon-2024), text-style: faux-smallcaps),
    score-fill: rgb("e2dbd8"),
    mod-fill: rgb("cfc5c5"),
    gutter: 4pt,
    columns: (auto, 1fr, 1fr, 1fr),
    row-gutter: 3pt,
    mod-gutter: 0pt,
    inset: (x: 2.5pt, y: 3pt),
    three-from: 6.5cm,
    score-align: center,
    spacing: 0.7em,
  ),
  rule: none,
  gap: 0em,
  name-rule: line(stroke: 0.8pt + maroon-2024, length: 100%),
  stat-indent: 1em,
  stat-spacing: 0.6em,
  entry-sep: parbreak(),
  paragraph-spacing: 0.6em,
  section-spacing: 0.5em,
  legendary-intro: (text: (style: "italic")),
  section-leading: 0.35em,
  section-line-offset: -1em,
  item-indent: 0em,
  list-lead-words: 2,
  list-lead: (text: (weight: font-weight.bold)),
  correction-factor: 1.1,
  ac-split: 48%,
)

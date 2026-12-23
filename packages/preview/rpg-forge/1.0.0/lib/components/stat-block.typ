// Stat blocks for creatures, vehicles, NPCs… with no game system imposed:
// statistics are free label/value pairs and the rest is free content.
#import "themed.typ": themed
#import "../utils.typ": font-args
#import "../frames/frame.typ": frame
#import "../i18n/i18n.typ": translate
#import "../checks/tools.typ": check-type
#import "../frames/backdrop.typ": check-backdrop

// Maximum number of statistics on one row of the grid.
#let max-stats-per-row = 6

#let _rule(theme) = line(length: 100%, stroke: 0.5pt + theme.colors.secondary)

// Statistics are either one row of label/value pairs, `(STR: 8, DEX: 12)`, or
// several titled rows, `(Attributes: (STR: 8, DEX: 12), Combat: (HP: 24))`.
// Returns an array of (title, pairs) with title `none` for the untitled row.
#let _stat-groups(prefix, stats) = {
  check-type(prefix + ".stats", stats, (dictionary,))
  let nested = stats.values().filter(v => type(v) == dictionary).len()
  if nested == 0 { return if stats.len() > 0 { ((none, stats),) } else { () } }
  assert(nested == stats.len(), message: "Invalid parameter `" + prefix + ".stats`.\n" +
    "  Use either label/value pairs, e.g. (STR: 8, DEX: 12),\n" +
    "  or titled groups of pairs, e.g. (Attributes: (STR: 8), Combat: (HP: 24)), not both.")
  stats.pairs()
}

// The shared rendering of `stat-block` and `npc`.
// `frame-name` lets themes style NPCs apart from other stat blocks.
// `groups` comes from `_stat-groups`; `sections` is an array of content,
// each one drawn below a rule.
#let render-stat-block(theme, frame-name, name, subtitle, tag, groups, sections) = {
  let colors = theme.colors
  frame(theme, frame-name, {
    set par(justify: false)
    // Header: name and subtitle, with an optional tag on the right ("NPC").
    grid(
      columns: (1fr, auto),
      align: (start + bottom, end + bottom),
      {
        text(..font-args(theme, "heading"), size: 1.2em, weight: "bold", fill: colors.primary, name)
        if subtitle != none {
          linebreak()
          text(style: "italic", fill: colors.muted, subtitle)
        }
      },
      if tag != none { text(size: 0.8em, weight: "bold", fill: colors.secondary, upper(tag)) },
    )

    if groups.len() > 0 { _rule(theme) }
    // All rows share the same columns, so that titled rows line up.
    let n = calc.max(1, calc.min(calc.max(..groups.map(((_, pairs)) => pairs.len()), 0), max-stats-per-row))
    for (i, (title, pairs)) in groups.enumerate() {
      if title != none {
        block(above: if i == 0 { 0.6em } else { 0.9em }, below: 0.4em, sticky: true,
          text(..font-args(theme, "heading"), size: 0.75em, weight: "bold", tracking: 0.06em,
            fill: colors.secondary, upper(title)))
      }
      block(above: if title == none { 0.6em } else { 0.4em }, below: 0.6em, grid(
        columns: (1fr,) * n,
        row-gutter: 0.6em,
        align: center,
        ..pairs.pairs().map(((label, value)) => {
          text(size: 0.8em, weight: "bold", fill: colors.primary, label)
          linebreak()
          [#value]
        }),
      ))
    }

    for section in sections {
      _rule(theme)
      block(above: 0.6em, below: 0.6em, section)
    }
  })
}

// Free sections: `#npc(...)`, `#npc(...)[notes]` or `#npc(...)[traits][notes]`.
#let _sections(name, args) = {
  assert(args.named().len() == 0,
    message: "`" + name + "` got unexpected arguments: " + args.named().keys().join(", "))
  let sections = args.pos()
  for (i, section) in sections.enumerate() {
    assert(type(section) in (str, content),
      message: "`" + name + "`: section " + str(i + 1) + " must be content, got " + str(type(section)))
  }
  sections
}

#let _stat-block(theme, name: none, subtitle: none, stats: (:), ..sections) = render-stat-block(
  theme, "stat-block", name, subtitle, none, _stat-groups("stat-block", stats), sections.pos(),
)

// A generic stat block: a name, an optional subtitle, statistics (one row, or
// several titled rows) and any number of free sections.
//   #stat-block(
//     name: "Giant rat", subtitle: "Small beast",
//     stats: (HP: 7, AC: 12, Speed: "30 ft"),
//   )[/ Attack: Bite, 1d4 + disease][Rats always flee when wounded.]
#let stat-block(name: none, subtitle: none, stats: (:), backdrop: auto, ..sections) = {
  let sections = _sections("stat-block", sections)
  check-type("stat-block.name", name, (str, content))
  check-type("stat-block.subtitle", subtitle, (str, content), with-none: true)
  let _ = _stat-groups("stat-block", stats)  // validates early
  check-backdrop("stat-block.backdrop", backdrop)
  themed("stat-block", _stat-block,
    arguments(name: name, subtitle: subtitle, stats: stats, ..sections), backdrop: backdrop)
}

#let _npc(theme, name: none, subtitle: none, stats: (:), ..sections) = render-stat-block(
  theme, ("npc", "stat-block"), name, subtitle, translate("npc"), _stat-groups("npc", stats), sections.pos(),
)

// A non-player character: the same as `stat-block`, tagged "NPC" and with its
// own frame.
//   #npc(
//     name: "Velka the Grey", subtitle: "Necromancer",
//     stats: (Attributes: (STR: 8, INT: 17), Combat: (HP: 24)),
//   )[
//     / Traits: Cunning, Cowardly
//   ][She never fights in melee.]
#let npc(name: none, subtitle: none, stats: (:), backdrop: auto, ..sections) = {
  let sections = _sections("npc", sections)
  check-type("npc.name", name, (str, content))
  check-type("npc.subtitle", subtitle, (str, content), with-none: true)
  let _ = _stat-groups("npc", stats)  // validates early
  check-backdrop("npc.backdrop", backdrop)
  themed("npc", _npc, arguments(name: name, subtitle: subtitle, stats: stats, ..sections), backdrop: backdrop)
}

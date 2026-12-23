// Scenario components: numbered locations, clues and handouts, scenes and timelines.
//
// Locations, clues and handouts are numbered automatically and accept a `label`,
// so the text can refer to them: `#location(name: "Ossuary", label: <ossuary>)`,
// then `see @ossuary` gives "see Location 3" (translated).
#import "themed.typ": themed
#import "../utils.typ": font-args
#import "../frames/frame.typ": frame
#import "../i18n/i18n.typ": translate
#import "../checks/tools.typ": check-type
#import "../frames/backdrop.typ": check-backdrop

// Figure kinds used for automatic numbering and references.
#let location-kind = "rpg-forge-location"
#let clue-kind = "rpg-forge-clue"
#let handout-kind = "rpg-forge-handout"

// A numbered marker that `@label` can refer to, drawn as `body` only.
// `number`: auto continues the count, an integer restarts it from there.
#let _numbered(kind, supplement, number, label, body) = {
  if number != auto { counter(figure.where(kind: kind)).update(number - 1) }
  show figure.where(kind: kind): it => align(start, it.body)
  let fig = figure(kind: kind, supplement: supplement, numbering: "1", outlined: false, body)
  if label != none { [#fig#label] } else { fig }
}

// The current number of a numbered marker, inside its body.
#let _current(kind) = context counter(figure.where(kind: kind)).display("1")

#let _check-label(name, label) = check-type(name, label, (std.label,), with-none: true)

// --- Location -----------------------------------------------------------------

#let _location(theme, name: none, number: auto, map: none, label: none, body) = {
  let colors = theme.colors
  let header = block(width: 100%, above: 1.4em, below: 0.7em, sticky: true,
    stroke: (bottom: 0.6pt + colors.primary), inset: (bottom: 3pt),
    grid(columns: (auto, 1fr, auto), column-gutter: 0.5em, align: (center + horizon, start + horizon, end + horizon),
      box(fill: colors.primary, inset: (x: 0.45em, y: 0.3em), radius: 2pt,
        text(..font-args(theme, "heading"), weight: "bold", fill: colors.on-primary, _current(location-kind))),
      text(..font-args(theme, "heading"), size: theme.sizes.h3, weight: "bold", fill: colors.primary, name),
      if map != none { text(size: 0.85em, fill: colors.muted, [#translate("map") #map]) },
    ))
  _numbered(location-kind, translate("location"), number, label, header)
  body
}

// A numbered location (room, building, district…), with an optional map reference.
//   #location(name: "The ossuary", map: "B3", label: <ossuary>)[Bones everywhere…]
#let location(name: none, number: auto, map: none, label: none, backdrop: auto, body) = {
  check-type("location.name", name, (str, content))
  if number != auto { check-type("location.number", number, (int,)) }
  check-type("location.map", map, (str, content), with-none: true)
  _check-label("location.label", label)
  check-backdrop("location.backdrop", backdrop)
  themed("location", _location, arguments(name: name, number: number, map: map, label: label, body),
    backdrop: backdrop, framed: false)
}

// --- Clue and handout ---------------------------------------------------------

#let _clue(theme, title: none, label: none, body) = {
  let heading = [#translate("clue") #_current(clue-kind)#if title != none [ — #title]]
  _numbered(clue-kind, translate("clue"), auto, label,
    frame(theme, ("clue", "callout"), title: heading, accent: theme.colors.accent, body))
}

// A clue the players can discover, numbered automatically.
//   #clue(title: "Bloody footprints", label: <footprints>)[They lead to the crypt.]
#let clue(title: none, label: none, backdrop: auto, body) = {
  check-type("clue.title", title, (str, content), with-none: true)
  _check-label("clue.label", label)
  check-backdrop("clue.backdrop", backdrop)
  themed("clue", _clue, arguments(title: title, label: label, body), backdrop: backdrop)
}

#let _handout(theme, title: none, label: none, body) = {
  let tag = text(size: 0.8em, weight: "bold", fill: theme.colors.muted,
    upper[#translate("handout") #_current(handout-kind)])
  // A handout is cut out: never split it across columns or pages.
  _numbered(handout-kind, translate("handout"), auto, label, block(breakable: false, width: 100%, {
    block(below: 0.3em, sticky: true, tag)
    frame(theme, ("handout", "sidebar"), title: title, body)
  }))
}

// A document handed to the players (letter, poster, map…), numbered
// automatically. The plain theme draws a dashed border to cut along.
//   #handout(title: "The baron's letter")[My dear friend…]
#let handout(title: none, label: none, backdrop: auto, body) = {
  check-type("handout.title", title, (str, content), with-none: true)
  _check-label("handout.label", label)
  check-backdrop("handout.backdrop", backdrop)
  themed("handout", _handout, arguments(title: title, label: label, body), backdrop: backdrop)
}

// --- Scene --------------------------------------------------------------------

#let scene-kind = "rpg-forge-scene"

#let _scene(theme, title: none, level: 2, fields: (:), label: none) = {
  // An invisible numbered marker carries the number and the label, so that
  // `@label` gives "Scene 3"; the heading shows the same number.
  _numbered(scene-kind, translate("scene"), auto, label, none)
  // The number is written into the heading, so it stays right in the table of contents.
  context {
    let n = counter(figure.where(kind: scene-kind)).get().first()
    heading(level: level, [#translate("scene") #n#if title != none [ · #title]])
  }
  if fields.len() > 0 {
    block(above: 0.4em, below: 0.9em, sticky: false, {
      set par(justify: false)
      set text(size: 0.9em)
      fields.pairs().map(((key, value)) =>
        [#text(weight: "bold", fill: theme.colors.secondary, key) #value]).join(h(0.6em) + text(fill: theme.colors.muted, "•") + h(0.6em))
    })
  }
}

// A numbered scene heading ("Scene 3 · The ambush"), listed in the table of
// contents, with optional summary fields shown below.
//   #scene(title: "The ambush", fields: (Where: [The old bridge], Goal: [Survive]))
#let scene(title: none, level: 2, fields: (:), label: none) = {
  check-type("scene.title", title, (str, content), with-none: true)
  check-type("scene.level", level, (int,))
  check-type("scene.fields", fields, (dictionary,))
  _check-label("scene.label", label)
  themed("scene", _scene, arguments(title: title, level: level, fields: fields, label: label))
}

// --- Timeline -----------------------------------------------------------------

#let _timeline(theme, title: none, events) = {
  let colors = theme.colors
  // The dots are filled with the page colour.
  let paper = if colors.paper == none { white } else { colors.paper }
  let dot = 6pt
  block(width: 100%, above: 1em, below: 1em, breakable: true, {
    if title != none {
      block(below: 0.6em, sticky: true,
        text(..font-args(theme, "heading"), weight: "bold", fill: colors.primary, title))
    }
    set par(justify: false)
    grid(
      columns: (auto, 1fr),
      column-gutter: 0pt,
      ..events.map(((when, what)) => (
        pad(right: 0.8em, y: 0.3em, align(end, text(weight: "bold", fill: colors.primary, when))),
        block(width: 100%, stroke: (left: 1.2pt + colors.accent), inset: (left: 0.9em, y: 0.3em), {
          place(top + left, dx: -0.9em - dot / 2 - 0.6pt, dy: 0.35em,
            circle(radius: dot / 2, fill: paper, stroke: 1.2pt + colors.accent))
          what
        }),
      )).flatten(),
    )
  })
}

// A chronology of events, given as (when, what) pairs.
//   #timeline(title: "Before the adventure",
//     ("−300 years", [The lich king is buried.]),
//     ("Last week", [Graves are found open.]))
#let timeline(title: none, backdrop: auto, ..events) = {
  check-type("timeline.title", title, (str, content), with-none: true)
  let events = events.pos()
  for e in events {
    assert(type(e) == array and e.len() == 2,
      message: "each timeline event must be a (when, what) pair, received: " + repr(e))
  }
  check-backdrop("timeline.backdrop", backdrop)
  themed("timeline", _timeline, arguments(title: title, events), backdrop: backdrop, framed: false)
}

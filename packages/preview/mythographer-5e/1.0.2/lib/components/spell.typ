#import "../config.typ"
#import "../utils/lang.typ"
#import "../utils/core.typ"
#import "../utils/style.typ" as edition
#import "../utils/utils.typ"

#import "../external.typ"
#import "data/spell.typ": spell-fields
#import "monster/data/tags.typ": flatten-tags-in, process-5etool-tags

/// Format spells.
///
/// === Usage:
/// ```typst
/// #dnd-spell[Beautiful Typesetting][4th level illusion][1 action][5 feet][S, M][Until dispelled][Spell description]
/// ```
///
/// === Config structure:
/// ```
/// (
///   title: (
///     text: (text-fn-arguments): title text style,
///     text-style: (text-fn-arguments): title text style,
///   ),
///   level: (text: (text-fn-arguments)): level text style,
///   text: (text-fn-arguments): main body text style,
/// )
/// ```
/// - config ():
/// - title ():
/// - level ():
/// - time ():
/// - range ():
/// - components ():
/// - duration ():
/// - body ():
/// -> formatted spell
#let dnd-spell(
  config: (:),
  data: none,
  style: auto,
  classes: none,
  ..args,
) = core.fn-wrapper(self => {
  // the chosen style's preset, the user's `theme.spell`, then `config:`
  self = edition.group(self, "spell", style: style, config: config)
  let style = self.style
  assert(style in (2014, 2024), message: "dnd-spell: style must be 2014 or 2024, got " + repr(style))

  // a 5etools spell (`data:`) replaces the arguments
  let (title, level, time, range, components, duration, body) = if data != none {
    spell-fields(flatten-tags-in(data), style, classes: classes)
  } else {
    assert(
      args.pos().len() == 7,
      message: "dnd-spell: expected title, level, time, range, components, duration and body (or `data:`), got " + str(args.pos().len()) + " arguments",
    )
    let (title, level, time, range, components, duration, body) = args.pos()
    (title: title, level: level, time: time, range: range, components: components, duration: duration, body: body)
  }
  show: it => if data != none { process-5etool-tags(it) } else { it }

  set text(..self.text)

  // A block: consecutive components never run into one paragraph.
  block(width: 100%, {
    text(..self.title.text)[
      #utils.call-if-fn(self.title.text-style, [#title])
      #linebreak()
    ]

    text(..self.level.text)[
      #level
      #linebreak()
    ]

    let sing-or-plur = "sing"
    // `components` may be a str, a text node or a sequence (`[V, S, M (_x_)]`).
    if utils.to-string(components).split(",").len() > 1 {
      sing-or-plur = "plur"
    }

    text[*#lang.tr("casting-time")*: #time]
    linebreak()
    text[*#lang.tr("range")*: #range]
    linebreak()
    text[*#lang.tr("component", t: sing-or-plur)*: #components]
    linebreak()
    text[*#lang.tr("duration")*: #duration]
    // set par(justify:true, spacing: 0.65em)
    linebreak()
    // TODO: fix this spacing
    // https://staging.typst.app/docs/reference/model/par/#parameters-justification-limits
    body
  })
})

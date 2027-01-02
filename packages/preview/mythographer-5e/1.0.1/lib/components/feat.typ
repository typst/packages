#import "../utils/core.typ"
#import "../utils/style.typ" as edition
#import "../utils/lang.typ"
#import "../utils/utils.typ"

#import "../external.typ"
#import "data/feat.typ": feat-fields
#import "monster/data/tags.typ": flatten-tags-in, process-5etool-tags

// WARNING: removed `context`

/// Formats features.
/// Usually you would use `=` once for the prerequsites and `==` for the item name. Then the rest of the text is the description of the feat. No limit on the number of `=` or `==` you can use, but it is recommended to use only one of each for clarity.
///
/// 🔤 (translation): ACTIVE
///
/// === Usage:
/// ```typst
/// #dnd-feat[
///   = Typesetting Savant
///   == Typst
///   You have acquired a package that aids in typesetting source material for one of your favorite games. You have advantage on Intelligence checks to typeset new content. On a failed check, you can seek assistance online at the package's website.
/// ]
/// ```
///
/// === Config structure:
/// ```
/// (
///   heading: (
///     level-1: (
///       text: (text-fn-arguments),
///       text-style: (text-fn-arguments),
///     ),
///    level-2: (
///       text: (text-fn-arguments),
///       text-style: (text-fn-arguments),
///     ),
///   ),
///   text: (text-fn-arguments): main body text style,
///   decorative-line: (block-fn-arguments): decorative line style,
/// )
/// ```
/// - config (dict):
/// - body (content):
/// -> formatted feature
///
#let dnd-feat(config: (:), data: none, style: auto, ..args) = core.fn-wrapper(self => {
  // the chosen style's preset, the user's `theme.feat`, then `config:`
  self = edition.group(self, "feat", style: style, config: config)
  let style = self.style
  assert(style in (2014, 2024), message: "dnd-feat: style must be 2014 or 2024, got " + repr(style))
  if data == none {
    assert(args.pos().len() == 1, message: "dnd-feat: expected a body (or `data:`)")
  }

  set heading(outlined: false, numbering: none)

  show heading.where(level: 1): it => {
    set text(..self.heading.level-1.text)

    stack(
      spacing: 3pt,
      utils.call-if-fn(self.heading.level-1.text-style, [#it.body]),
      self.decorative-line,
    )
  }

  show heading.where(level: 2): it => {
    set text(..self.heading.level-2.text)
    utils.call-if-fn(
      self.heading.level-2.text-style,
      [#lang.tr("prerequisite"): #it.body],
    )
    linebreak()
  }

  set text(..self.text)

  // A block: consecutive components never run into one paragraph. (No
  // `return`: the show rules above wouldn't apply to a returned value.)
  if data == none {
    block(width: 100%, args.pos().first())
  } else {
    // a 5etools feat: the header line is generated (no "Prerequisite:" prefix
    // added: the line has its own, and 2024 starts with the category)
    let (name, line, body) = feat-fields(flatten-tags-in(data), style)
    show: process-5etool-tags
    block(width: 100%)[
      = #name
      #if line != none {
        set text(..self.heading.level-2.text)
        utils.call-if-fn(self.heading.level-2.text-style, [#line])
        linebreak()
      }
      #body
    ]
  }
})

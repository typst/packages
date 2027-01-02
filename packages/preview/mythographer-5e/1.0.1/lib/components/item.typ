#import "../utils/core.typ"
#import "../utils/style.typ" as edition
#import "../utils/utils.typ"
#import "data/item.typ": item-fields, prepare
#import "monster/data/copy.typ": entities-of, resolve-copy
#import "monster/data/tags.typ": flatten-tags-in, process-5etool-tags

// WARING: removed `context`

/// Formats items.
/// `=` for the item name, `==` for the item type, and the rest of the text is the description of the item. No limit on the number of `=` or `==` you can use.
///
/// === Usage:
/// ```typst
///  #dnd-item[
///    = Foo's Quill
///    == Wondrous item, rare
///    The quill has 3 charges.
///  ]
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
/// )
/// ```
/// - config (dict):
/// - body (content):
/// -> formatted item
///

#let dnd-item(config: (:), data: none, style: auto, items: none, base: none, ..args) = core.fn-wrapper(self => {
  // the chosen style's preset, the user's `theme.item`, then `config:`
  self = edition.group(self, "item", style: style, config: config)
  let style = self.style
  assert(style in (2014, 2024), message: "dnd-item: style must be 2014 or 2024, got " + repr(style))
  if data == none {
    assert(args.pos().len() == 1, message: "dnd-item: expected a body (or `data:`)")
  }

  set heading(outlined: false, numbering: none)

  show heading.where(level: 1): it => {
    set text(..self.heading.level-1.text)
    utils.call-if-fn(self.heading.level-1.text-style, [#it.body])
    linebreak()
  }

  show heading.where(level: 2): it => {
    set text(..self.heading.level-2.text)
    utils.call-if-fn(self.heading.level-2.text-style, [#it.body])
    linebreak()
  }

  set text(..self.text)

  // A block: consecutive components never run into one paragraph. (No
  // `return`: the show rules above wouldn't apply to a returned value.)
  if data == none {
    block(width: 100%, args.pos().first())
  } else {
    // a 5etools item: name, generated type line, text
    // `_copy`: the base is looked up in `items:`; a generic variant ("+1
    // Weapon") is applied to `base:`, or shown on its own
    let item = resolve-copy(data, entities-of(items, prop: "item"), missing: "the files passed with `items:`. Pass the 5etools file that contains it, e.g. `dnd-item(i, items: json(\"items.json\"))`.")
    // nested tags are flattened after the variant's "{=..}" values are filled
    // in: "{@note .. {@damage 2d6} {=dmgType} ..}"
    let (name, line, body) = item-fields(flatten-tags-in(prepare(item, base)), style)
    show: process-5etool-tags
    block(width: 100%)[
      = #name
      #if line != none [== #line]
      #body
    ]
  }
})

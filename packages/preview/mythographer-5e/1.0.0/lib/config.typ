// use keys like text, layout (align, inset, etc,) style (font, size, fill), align, pure inset, etc.
#import "utils/config-utils.typ": colors, font-family, font-size, font-weight
#import "utils/utils.typ": merge-dicts
#import "styles/2014.typ" as p14
#import "styles/2024.typ" as p24
#import "components/ornament.typ": default-ornaments

// Theme groups that follow the document's style instead of having their own
// `style` key (`text` is spread into `set text(..)`, which has a `style` too).
#let ungrouped = ("text",)

/// The full config of an edition: every key a user can set, with the values
/// of that edition's preset (lib/styles/). Each theme group has `style: auto`
/// (follow the top-level `style`) and can be switched alone, e.g.
/// `(theme: (sidebar: (style: 2014)))` in a 2024 document.
#let full-config(preset) = (
  // 2014 or 2024: the edition of the whole document
  style: preset.style,
  title: none,
  subtitle: none,
  author: none,
  date: none,
  lang: "en",
  show-part: true,
  show-chapter: true,
  use-part: true,
  // named art for `ornament(name)`, used by the 2024 look: replace one, or
  // add your own, e.g. `(ornaments: (chapter: image("flourish.png")))`
  ornaments: default-ornaments,
  page: preset.page,
  theme: {
    let t = (:)
    for (k, v) in preset.theme {
      t.insert(k, if type(v) == dictionary and k not in ungrouped { (style: auto, ..v) } else { v })
    }
    t
  },
)

#let default-config-14 = full-config(p14)
#let default-config-24 = full-config(p24)

// Is kind of broken, it needs quite a bit of debugging.
// The thing is that it isn't that useful as users most probably will want to customize the entire config and this won't be used much.
#let easy-colors(
  // the edition the colors are laid over: auto (the document's), 2014 or 2024
  default: auto,
  primary: red,
  secondary: red,
  tertiary: red,
  text-fill: black,
  readaloud-background: colors.bgtan,
  monster-ribbon: colors.statblockribbon,
  // auto: keep each statblock style's own background
  monster-background: auto,
  monster-bar: colors.rulered,
) = {
  return {
    assert(
      default in (auto, 2014, 2024),
      message: "easy-colors: `default` must be auto, 2014 or 2024, got " + repr(default),
    )
    let dc = if default == 2024 { default-config-24 } else { default-config-14 }
    // auto: a copy of a default config whose `style` is left to the document
    if default == auto { dc.style = auto }

    merge-dicts(
      dc,
      (
        theme: (
          text: (fill: text-fill),
          heading: (
            level-1: (text: (fill: primary)),
            level-2: (text: (fill: primary)),
            level-3: (text: (fill: primary)),
            level-4: (
              text: (fill: primary),
              decorative-line: line(stroke: (paint: tertiary, thickness: 1.2pt), length: 100%),
            ),
            level-5: (text: (fill: primary)),
          ),
          outline: (
            decorative-spacer: box(width: 1fr, line(stroke: (paint: tertiary, thickness: 1.2pt), length: 100%)),
            heading: (
              level-1: (text: (fill: primary)),
              level-2: (text: (fill: primary)),
              level-3: (text: (fill: primary)),
            ),
          ),
          feat: (
            heading: (
              level-1: (text: (fill: primary)),
              level-2: (text: (fill: primary)),
            ),
            decorative-line: line(stroke: (paint: tertiary, thickness: 1.2pt), length: 100%),
          ),
          item: (
            heading: (
              level-1: (text: (fill: primary)),
            ),
          ),
          area: (
            heading: (
              level-1: (text: (fill: primary)),
              level-2: (text: (fill: primary)),
            ),
            decorative-line: line(stroke: (paint: tertiary, thickness: 1.2pt), length: 100%),
          ),
          readaloud: (
            block: (stroke: (left: 1.2pt + primary, right: 1.2pt + primary), fill: readaloud-background),
            // only the color: the style decides whether there are corners
            corner: (fill: primary),
          ),
          spell: (
            title: (text: (fill: primary)),
          ),
          // `name` and `section` are shared by both statblock styles; `bar`
          // and `ribbon` exist in the 2014 one only
          monster: (
            bar: (fill: monster-bar),
            ribbon: (fill: monster-ribbon),
            name: (text: (fill: primary)),
            section: (text: (fill: primary)),
            ..if monster-background != auto { (background: (fill: monster-background)) },
          ),
          table: (
            cell: (primary: (fill: secondary)),
          ),
          sidebar: (
            background: (fill: secondary),
          ),
          footer: (number: (text: (fill: tertiary)), chapter: (text: (fill: tertiary))),
          commentbox: (
            background: (fill: secondary, inset: 3pt, outset: 5pt, width: 100%),
          ),
        ),
      ),
    )
  }
}

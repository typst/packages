// The edition presets, by style.
#import "2014.typ" as p14
#import "2024.typ" as p24
#import "../components/monster/styles.typ": monster-2014-modern
#import "../utils/utils.typ": merge-dicts

#let styles = (2014, 2024)

/// Styles that only some theme groups have, besides 2014 and 2024:
/// "2014-modern", the 2024 statblock layout in 2014 colors.
#let group-styles = (monster: ("2014-modern",))

/// The preset module of a style (2014 or 2024).
#let preset(style) = {
  assert(style in styles, message: "style must be 2014 or 2024, got " + repr(style))
  if style == 2024 { p24 } else { p14 }
}

/// The preset of the theme group `name` in `style` (a group style included).
#let group-preset(style, name) = {
  if style == "2014-modern" and name == "monster" {
    return merge-dicts(monster-2014-modern, p14.theme-base.monster)
  }
  preset(style).theme.at(name)
}

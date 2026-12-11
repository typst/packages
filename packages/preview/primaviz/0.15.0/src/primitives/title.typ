// title.typ - Title rendering primitive

/// Font size of a subtitle: the theme's `subtitle-size`, or its axis title size.
///
/// - theme (dictionary): Resolved theme
/// -> length
#let subtitle-size(theme) = theme.at("subtitle-size", default: theme.axis-title-size)

/// The subtitle line, centred, in the theme's light text colour.
///
/// - subtitle (content, str): Subtitle
/// - theme (dictionary): Resolved theme
/// -> content
#let draw-subtitle(subtitle, theme) = align(center, text(size: subtitle-size(theme), fill: theme.text-color-light)[#subtitle])

#let draw-title(title, theme, subtitle: none) = {
  if title == none and subtitle == none { return }
  v(2pt)
  if title != none {
    align(center, text(size: theme.title-size, weight: theme.title-weight, fill: theme.text-color)[#title])
  }
  if subtitle != none {
    if title != none { v(1pt) }
    draw-subtitle(subtitle, theme)
  }
  v(theme.title-gap)
}

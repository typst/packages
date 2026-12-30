// src/theme-helpers.typ
// theme resolution, user adjustments, and visual checker colour swapping

#import "themes.typ": themes

// swap light and dark checker colours and borders visually without altering game state
#let invert-checker-colours(palette) = {
  palette + (
    light-checker: palette.dark-checker,
    light-border: palette.dark-border,
    dark-checker: palette.light-checker,
    dark-border: palette.light-border,
  )
}

// resolve active theme palette from name or dictionary, apply adjustments, and optionally swap colours
#let resolve-theme(
  theme: "default-green",
  adjust-theme: (:),
  swap-colours: false,
  font: none,
  font-colour: none,
  show-bg: true,
) = {
  let base = if type(theme) == str {
    assert(theme in themes, message: "unknown theme: " + theme)
    themes.at(theme)
  } else if type(theme) == dictionary {
    themes.at("default-green") + theme
  } else {
    panic("theme must be a theme name string or a colour dictionary")
  }

  let resolved = base + adjust-theme

  // ensure outer point labels and match scores remain legible on light pages when show-bg is false
  if not show-bg {
    if not ("point-label-colour" in adjust-theme) {
      resolved.point-label-colour = rgb("#222222")
    }
    if not ("match-score-colour" in adjust-theme) {
      resolved.match-score-colour = rgb("#222222")
    }
  }

  if font != none {
    resolved.font = font
    if not ("point-label-font" in adjust-theme) {
      resolved.point-label-font = font
    }
    if not ("match-score-font" in adjust-theme) {
      resolved.match-score-font = font
    }
  }

  if font-colour != none {
    if not ("text" in adjust-theme) {
      resolved.text = font-colour
    }
    if not ("point-label-colour" in adjust-theme) {
      resolved.point-label-colour = font-colour
    }
    if not ("match-score-colour" in adjust-theme) {
      resolved.match-score-colour = font-colour
    }
  }

  if swap-colours {
    resolved = invert-checker-colours(resolved)
  }

  resolved
}

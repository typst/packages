#import "../utils.typ": deep-merge
#import "../checks/check-theme.typ": check-theme

// Returns a copy of `theme` with `overrides` merged in, key by key.
// Only the given values change; everything else comes from `theme`.
//
//   customize(themes.plain, (colors: (primary: rgb("#2a4d14"))))
#let customize(theme, overrides) = {
  check-theme(theme)
  check-theme(overrides, name: "overrides", complete: false)
  deep-merge(theme, overrides)
}

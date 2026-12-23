#import "tools.typ": check-type, check-required-keys, check-allowed-keys
#import "../theme/schema.typ": theme-keys, required-theme-keys, font-keys, optional-font-keys, size-keys, color-keys

// Checks the parts of a theme that are present. Used for complete themes and,
// with `complete: false`, for the partial overrides given to `customize`.
#let check-theme(theme, name: "theme", complete: true) = {
  check-type(name, theme, (dictionary,))
  check-allowed-keys(name, theme, theme-keys)
  if complete { check-required-keys(name, theme, required-theme-keys) }

  for (key, allowed) in (fonts: font-keys, sizes: size-keys, colors: color-keys) {
    if key in theme { check-allowed-keys(name + "." + key, theme.at(key), allowed) }
  }
  if complete {
    check-required-keys(name + ".fonts", theme.fonts, font-keys.keys().filter(k => k not in optional-font-keys))
    check-required-keys(name + ".sizes", theme.sizes, size-keys.keys())
    check-required-keys(name + ".colors", theme.colors, color-keys.keys())
  }
}

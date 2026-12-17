// Color variants of the theme, chosen with `--input faculty=FK07` and
// `--input dark=true`.
#import "@preview/clearly-hm:0.2.0": *

#show: clearly-hm-theme.with(
  faculty: sys.inputs.at("faculty", default: none),
  dark: sys.inputs.at("dark", default: "false") == "true",
  section-style: "outline",
  config-info(
    title: [Color Variants],
    author: [Tobias Wölfel],
  ),
)

#title-slide()

= Faculty colors

== Faculty colors

- `faculty: "FK07"` takes the color of the faculty
  - Markers, lines and #alert[highlights] follow it
- `dark: true` turns the background dark

= Dark variant

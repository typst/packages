// The keys a theme may contain, with their accepted types.
// Used by `check-theme` and to validate the overrides given to `customize`.
#let theme-keys = (
  name: (str,),
  fonts: (dictionary,),
  sizes: (dictionary,),
  colors: (dictionary,),
  page: (dictionary,),
  frames: (dictionary,),
  ornaments: (dictionary,),
  components: (dictionary,),
  // Default backdrop of every component: none, a bool, a ratio or a colour
  // (see frames/backdrop.typ).
  backdrop: (bool, ratio, color, type(none)),
)

// Keys every complete theme must define.
#let required-theme-keys = ("name", "fonts", "sizes", "colors", "page")

#let font-keys = (
  body: (str, array), heading: (str, array), display: (str, array), mono: (str, array),
  // Optional: top edge of the text box per font role, for fonts whose metrics
  // are wrong, e.g. (heading: "bounds", display: "bounds"). Default: "cap-height".
  top-edge: (dictionary,),
)
#let optional-font-keys = ("top-edge",)

#let size-keys = (
  body: (length,), title: (length,), subtitle: (length,),
  h1: (length,), h2: (length,), h3: (length,),
)

#let color-keys = (
  ink: (color,), paper: (color, type(none)), primary: (color,), on-primary: (color,), secondary: (color,),
  accent: (color,), muted: (color,), table-stripe: (color, type(none)),
)

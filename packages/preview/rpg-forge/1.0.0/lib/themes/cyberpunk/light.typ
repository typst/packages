// "cyberpunk-light": the cyberpunk theme on white paper, for printing.
//
// Same fonts, frames and ornaments as "cyberpunk"; only the colours change.
// Neon colours are unreadable on white, so titles use deep cyan and magenta
// and the warning yellow becomes amber.
#import "theme.typ": cyberpunk
#import "../../theme/customize.typ": customize

#let cyberpunk-light = customize(cyberpunk, (
  name: "cyberpunk-light",
  colors: (
    ink: rgb("#1b2030"),
    paper: white,
    primary: rgb("#00708c"),     // deep cyan
    on-primary: white,
    secondary: rgb("#c2009a"),   // deep magenta
    accent: rgb("#b86e00"),      // amber
    muted: rgb("#5f6884"),
    table-stripe: rgb("#eaf1f6"),
  ),
))

// Shared helpers for theme ornaments.

// Turns the text of an SVG file into an image, recoloured on the fly.
// The SVG uses "#COLOR" (main colour) and "#PAPER" (background colour) as
// placeholders, so ornaments follow the colours changed with `customize`.
// Read the file in the theme folder (paths are relative to the calling file):
//   recolor-svg(read("assets/corner.svg"), theme.colors.accent, width: 100%)
// "#SECOND" is an optional second colour (e.g. the lead tip of a cartridge).
#let recolor-svg(svg, color, paper: white, second: none, ..args) = image(
  bytes(svg.replace("#COLOR", color.to-hex()).replace("#PAPER", paper.to-hex())
    .replace("#SECOND", (if second == none { color } else { second }).to-hex())),
  format: "svg",
  ..args,
)

// Wraps an image so that it sits like a text bullet: `height` relative to the
// text size, raised from the baseline by `raise`.
//   list-markers: theme => (bullet(ornament("bullet", theme.colors.accent, height: 100%)),)
#let bullet(img, height: 0.62em, raise: 0.02em) = box(height: height, baseline: -raise, img)

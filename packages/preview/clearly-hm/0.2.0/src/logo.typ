// The HM logo in any color, from the official SVG files in `/img`.

#import "colors.typ": colors, luminance, text-on

// The files keep the logo's protection zone around it: this many units on each
// side, a quarter of the letter height.
#let protection-zone = 10.629921

/// The HM logo in `fill`, cropped to the letters and the square, so it lines up
/// with text. The guidelines allow HM red, a faculty color, black or white.
///
/// - fill (color): The logo color.
/// - wordmark (bool): Whether "Hochschule München University of Applied
///   Sciences" follows the logo.
/// - args (arguments): Passed to `image`, e.g. `height: 1cm`.
#let hm-logo(fill: colors.red, wordmark: false, ..args) = {
  let (path, width) = if wordmark {
    ("/img/HM_Logo_Text.svg", 233.858261)
  } else {
    ("/img/HM_Logo.svg", 138.188995)
  }
  let view = (
    protection-zone,
    protection-zone,
    width - 2 * protection-zone,
    63.779526 - 2 * protection-zone,
  )
  let svg = (
    read(path)
      .replace("#FC5555", fill.to-hex())
      .replace(
        regex("viewBox=\"[^\"]*\""),
        "viewBox=\"" + view.map(str).join(" ") + "\"",
      )
  )
  image(bytes(svg), format: "svg", ..args)
}

/// The logo color on `background`: `primary` on white, otherwise black or white,
/// whichever stands out more. The guidelines keep colored logos off gray and
/// colored surfaces.
#let logo-fill(primary, background) = if luminance(background) > .9 {
  primary
} else {
  text-on(background)
}

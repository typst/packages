#import "@preview/touying:0.7.4": *
#import themes.metropolis as metropolis
#import "../scale.typ": sizes as default-sizes

// The original vibrant frame: full-width title bars and a progress footer.
#let theme(pal, font: "DejaVu Sans", lang: "en", footer: none,
  footer-progress: true, sizes: default-sizes, ..args, body) = {
  set text(font: font, size: sizes.normal, fill: pal.text, lang: lang)
  show math.equation: set text(font: "New Computer Modern Math")
  show: metropolis.metropolis-theme.with(
    header: self => text(size: sizes.large, utils.display-current-heading(
      setting: utils.fit-to-width.with(grow: false, 100%), depth: self.slide-level)),
    footer: self => text(size: sizes.chrome, utils.call-or-display(self, footer)),
    footer-right: context text(size: sizes.chrome,
      utils.slide-counter.display() + " / " + utils.last-slide-number),
    footer-progress: footer-progress,
    config-colors(primary: pal.primary, primary-light: pal.primary_light,
      secondary: pal.secondary, neutral-lightest: pal.paper,
      neutral-dark: pal.text_soft, neutral-darkest: pal.text),
    config-store(palette: pal, sizes: sizes, frame: "metropolis"),
    ..args,
  )
  // Metropolis sets a 20 pt default; respect the package's per-deck scale.
  set text(size: sizes.normal)
  body
}

// Building blocks of the slides. Each takes `self`, the current touying
// configuration, so it follows `config-info`, `config-colors` and `config-store`.

#import "@preview/touying:0.8.1": *
#import "colors.typ": luminance, readable, text-on
#import "logo.typ": hm-logo, logo-fill

/// The primary color, adjusted to stand out on the background with at least
/// `ratio` contrast: 3 for graphics, 4.5 for text.
#let accent(self, ratio: 3) = readable(
  self.colors.primary,
  self.colors.neutral-lightest,
  ratio: ratio,
)

/// Text, headings and lists in the theme's colors, for content on
/// `self.colors.neutral-lightest`.
#let content-style(self, body) = {
  set text(fill: self.colors.neutral-darkest)
  // Headings within a slide, below its title.
  show heading: set text(
    size: 22pt,
    weight: "bold",
    fill: self.colors.neutral-dark,
  )
  // Each nesting level moves the marker closer to the text color.
  set list(
    marker: (0%, 20%, 40%, 50%, 60%).map(amount => text(
      fill: color.mix(
        (accent(self), 100% - amount),
        (self.colors.neutral-darkest, amount),
      ),
      sym.triangle.filled.r,
    )),
    indent: .25em,
  )
  set enum(indent: 1em)
  body
}

/// `body` styled for a background of `fill` instead of the page: text,
/// headings, markers and alerts take colors that read well on it. A `text-fill`
/// color replaces them for text, headings and markers.
#let on-fill(self, fill, text-fill: auto, body) = {
  let on = self
  on.colors.neutral-lightest = fill
  if text-fill == auto {
    on.colors.neutral-darkest = text-on(fill)
    on.colors.neutral-dark = readable(self.colors.neutral-dark, fill)
  } else {
    on.colors.neutral-darkest = text-fill
    on.colors.neutral-dark = text-fill
    on.colors.primary = text-fill
  }
  // `alert` colors its text for the page, so it is recolored here.
  show text.where(fill: accent(self, ratio: 4.5)): set text(
    fill: accent(on, ratio: 4.5),
  )
  show: content-style.with(on)
  body
}

// The page's margin on `side` as an absolute length. Typst gives one value when
// all sides are equal, and `auto` is its default of 2.5/21 of the shorter side;
// a ratio is of the page's width or height along the side's axis. Needs context.
#let page-margin(side) = {
  let margin = page.margin
  if type(margin) == dictionary {
    margin = margin.at(side)
  }
  if margin == auto {
    return 2.5 / 21 * calc.min(page.width, page.height)
  }
  let size = if side in ("left", "right") { page.width } else { page.height }
  let margin = 0% + margin
  margin.ratio * size + margin.length.to-absolute()
}

/// Width and height of the page's content area, inside its margins. With notes
/// on a second screen, the page is doubled into the margin, so this is still
/// the slide's. Needs context.
#let content-size() = (
  page.width - page-margin("left") - page-margin("right"),
  page.height - page-margin("top") - page-margin("bottom"),
)

/// `body` on a panel of `fill` that reaches to the left edge of the page, styled
/// as by `on-fill`.
#let panel(self, fill, text-fill: auto, body) = context block(
  fill: fill,
  width: 100%,
  height: 100%,
  outset: (left: page-margin("left")),
  inset: (right: 1em, y: 1em),
  on-fill(self, fill, text-fill: text-fill, body),
)

/// `body`, usually an image, filling its column and the page margin to its left.
/// Images are cropped to cover it.
#let picture(body) = context pad(left: -page-margin("left"), block(
  width: 100%,
  height: 100%,
  clip: true,
  {
    set image(width: 100%, height: 100%, fit: "cover")
    body
  },
))

// Joins two pieces of information with a dash, skipping either if missing.
#let dash-join(first, second) = if second in (none, []) {
  first
} else if first in (none, []) {
  second
} else {
  first + [ -- ] + second
}

// The short form of a piece of information, if set.
#let short-info(info, key) = {
  let short = info.at("short-" + key, default: auto)
  if short == auto { info.at(key) } else { short }
}

/// Footer with the HM logo in the primary color, title and author, and the slide number. Shows
/// nothing when `self.store.footer` is `false`.
#let footer(self) = {
  if not self.store.footer { return }
  set text(size: 10pt, fill: self.colors.neutral-darkest)
  let info = self.info
  grid(
    columns: (1fr, 6fr, 1fr),
    hm-logo(
      fill: logo-fill(self.colors.primary, self.colors.neutral-lightest),
      height: 20pt,
    ),
    {
      text(weight: "bold", dash-join(short-info(info, "title"), short-info(
        info,
        "subtitle",
      )))
      linebreak()
      dash-join(info.author, info.institution)
    },
    align(right, context {
      utils.slide-counter.display()
      if self.store.footer-total [/#utils.last-slide-number]
    }),
  )
}

/// Thin bar showing how far the presentation has progressed.
#let progress-line(self) = components.progress-bar(
  height: 2pt,
  accent(self),
  self.colors.neutral-light,
)

/// The sections of the presentation: its first-level headings that appear in
/// the outline. Needs `context`.
#let sections() = query(touying-select-real(heading.where(level: 1))).filter(
  it => it.outlined,
)

/// The sections of the presentation, one per line: the current one in bold, the
/// others faded. Needs `context`.
#let section-overview(self) = {
  // Touying's lookup, as the section heading follows the slide's start.
  let current = utils.current-heading(level: 1)
  // Fixed edges, as the bold face has other metrics and would shift its line.
  set text(top-edge: .8em, bottom-edge: -.25em)
  for section in sections() {
    let is-current = (
      current != none and section.location() == current.location()
    )
    block(spacing: .5em, if is-current {
      text(weight: "bold", section.body)
    } else {
      text(fill: self.colors.neutral-dark, section.body)
    })
  }
}

/// Funding note with the BMFTR logo, placed at the bottom right of the slide.
/// On a dark page it sits on a white card.
///
/// - lang (auto, str): `"de"` or `"en"`; `auto` follows the document language.
/// - dx (length): Horizontal offset from the bottom right corner.
/// - dy (length): Vertical offset from the bottom right corner.
#let bmftr-note(lang: auto, dx: 0pt, dy: 0pt) = context {
  let lang = if lang == auto { text.lang } else { lang }
  let (note, logo) = if lang == "de" {
    ([Gefördert durch], "/img/BMFTR_Logo_DE.svg")
  } else {
    ([Funded by], "/img/BMFTR_Logo_EN.svg")
  }
  // The logo is black, so a dark page gets a white card behind it.
  let dark = type(page.fill) == color and luminance(page.fill) < .5
  let card = if dark { block.with(fill: white, inset: .5em) } else { it => it }
  place(bottom + right, dx: dx, dy: dy, card(stack(
    align(left, text(size: 8pt, fill: black, note)),
    image(logo, width: 6cm),
  )))
}

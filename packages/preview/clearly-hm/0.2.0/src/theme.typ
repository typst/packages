// The theme function: page, text and color defaults, wired into touying.

#import "@preview/touying:0.8.1": *
#import "colors.typ": colors, neutrals
#import "faculties.typ": faculty-info, faculty-name
#import "components.typ" as hm
#import "slides.typ": new-section-slide, notes, slide

/// HM presentation theme.
///
/// ```typst
/// #show: clearly-hm-theme.with(config-info(title: [Title], author: [Name]))
/// ```
///
/// - aspect-ratio (string): Slide format, `"16-9"` or `"4-3"`.
/// - font (str, array): Font family; the first one installed is used.
///   Typst warns about each one that is missing.
/// - size (length): Base text size.
/// - faculty (none, str): Faculty code such as `"FK07"` or `"MUC.DAI"`. Its
///   color replaces the HM red as primary color, and its name, in German or
///   English after `text.lang`, is the `institution` unless `config-info` sets
///   one.
/// - dark (bool): Whether to use light text on a dark background.
/// - align (alignment): Where content sits on a slide, e.g. `horizon` to
///   center it vertically. A single slide can set its own `align`.
/// - footer (bool): Whether content slides show the footer. A single slide can
///   change it with `config: config-store(footer: false)`.
/// - footer-total (bool): Whether the footer shows the number of slides.
/// - section-style (str): Look of the section slides: `"progress"` for the
///   section name above a progress line, `"outline"` for a list of all sections.
/// - args (arguments): Further touying configuration, e.g. `config-info(..)`,
///   `config-colors(primary: colors.blue)` or `config-common(..)`.
#let clearly-hm-theme(
  aspect-ratio: "16-9",
  font: ("Helvetica Neue", "Nimbus Sans"),
  size: 16pt,
  faculty: none,
  dark: false,
  align: top,
  footer: true,
  footer-total: true,
  section-style: "progress",
  ..args,
  body,
) = {
  set text(font: font, size: size)

  show: touying-slides.with(
    config-page(
      ..utils.page-args-from-aspect-ratio(aspect-ratio),
      margin: (x: 3em, top: 3em, bottom: 4em),
    ),
    config-common(
      slide-fn: slide,
      new-section-slide-fn: new-section-slide,
      notes-fn: notes,
      // The footer keeps to the page margins, aligned with the content.
      zero-margin-footer: false,
    ),
    config-methods(
      // Each slide applies it too, with its own colors.
      init: (self: none, body) => {
        show: hm.content-style.with(self)
        body
      },
      alert: (self: none, it) => text(fill: hm.accent(self, ratio: 4.5), it),
    ),
    config-colors(
      primary: if faculty == none {
        colors.red
      } else {
        faculty-info(faculty).color
      },
      ..neutrals(dark: dark),
    ),
    config-store(
      align: align,
      footer: footer,
      footer-total: footer-total,
      section-style: section-style,
    ),
    // Before `args`, so a `config-info(institution: ..)` there wins.
    if faculty == none {
      (:)
    } else {
      config-info(institution: faculty-name(faculty))
    },
    ..args,
  )

  body
}

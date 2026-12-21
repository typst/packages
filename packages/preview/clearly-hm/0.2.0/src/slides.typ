// Slide functions of the theme. Each one builds on `touying-slide-wrapper`, so it
// reads the current configuration from `self` and accepts a per-slide `config`.
// That `config` is merged into `self` first, so its colors reach the content.

#import "@preview/touying:0.8.1": *
#import "colors.typ": text-on
#import "logo.typ": hm-logo, logo-fill
#import "components.typ" as hm

/// Content slide with the slide title at the top.
///
/// ```typst
/// #slide(align: horizon, composer: (1fr, 2fr))[Left][Right]
/// ```
///
/// - title (auto, none, content): The slide title. `auto` shows the current heading.
/// - align (auto, alignment): Where the content sits below the title; `auto`
///   takes the theme's `align`.
/// - config (dictionary): Per-slide configuration, e.g. `config-page(fill: gray)`.
/// - composer (auto, array, function): How several bodies are laid out; column
///   widths such as `(1fr, 2fr)` set them side by side, each as tall as the slide.
/// - panel (none, color, content): A panel in the first column, reaching to the
///   left edge of the page. A color, e.g. `colors.light-gray`, fills it behind the
///   first body; content such as `image("lab.jpg")` covers it, before the bodies.
/// - panel-text (auto, color): Text color on a color panel; `auto` is black or
///   white, whichever reads better.
/// - bodies (content): The slide content. Several bodies are set side by side.
#let slide(
  title: auto,
  align: auto,
  panel: none,
  panel-text: auto,
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config)
  if align != auto {
    self.store.align = align
  }
  let self = utils.merge-dicts(
    self,
    config-page(fill: self.colors.neutral-lightest, footer: hm.footer),
  )
  // The title sits in the content, so a long one pushes the body down.
  let setting-with-title(body) = {
    let title = if title == auto {
      utils.display-current-heading(depth: self.slide-level)
    } else {
      title
    }
    let body = {
      show: hm.content-style.with(self)
      show: std.align.with(self.store.align)
      show: setting
      body
    }
    if title == none {
      return body
    }
    let title = text(
      size: 28pt,
      weight: "bold",
      fill: self.colors.neutral-darkest,
      title,
    )
    let gutter = 1.25em
    // A body that fits takes the rest of the slide, so it aligns and relative
    // heights fill it. A taller one could not break there, so it continues on
    // further pages instead, below the title again.
    context {
      let (width, height) = hm.content-size()
      let room = (
        height - measure(title, width: width).height - gutter.to-absolute()
      )
      if measure(body, width: width).height <= room {
        grid(
          columns: 1fr,
          rows: (auto, 1fr),
          row-gutter: gutter,
          title,
          body,
        )
      } else {
        grid(columns: 1fr, row-gutter: gutter, grid.header(title), body)
      }
    }
  }
  // Columns fill the slide height and align on their own, so `horizon` centers
  // each one. A function composer is used as given.
  let composer = if composer == auto {
    self.at("default-composer", default: auto)
  } else {
    composer
  }
  let composer = if type(composer) == function {
    composer
  } else {
    components.cols.with(
      columns: composer,
      rows: 1fr,
      align: self.store.align,
    )
  }
  let composer = if panel == none {
    composer
  } else if type(panel) != color {
    (..bodies) => composer(hm.picture(panel), ..bodies)
  } else {
    // The other columns get the panel's inset, so their content lines up.
    (first, ..rest) => composer(
      hm.panel(self, panel, text-fill: panel-text, first),
      ..rest.pos().map(pad.with(y: 1em)),
    )
  }
  touying-slide(
    self: self,
    config: config,
    repeat: repeat,
    setting: setting-with-title,
    composer: composer,
    ..bodies,
  )
})

// One line of a cover slide; `none` leaves it out.
#let cover-line(size: 16pt, ..style, it) = if it != none {
  block(spacing: .4em, text(size: size, ..style, it))
}

// A slide in the layout of the title slide, which does not count as a slide, after
// the design guidelines: the HM name in four lines at the top left with the
// institution beside it, `lines(self)` below them, indented by a quarter, and a
// large HM logo at the bottom left. `info` overrides `config-info`; `extra`
// content is added on top.
#let cover-slide(
  config: (:),
  info: (:),
  lines,
  ..extra,
) = touying-slide-wrapper(
  self => {
    self = utils.merge-dicts(self, config)
    self = utils.merge-dicts(
      self,
      config-common(freeze-slide-counter: true),
      // No slide title or footer, so the margins are even.
      config-page(fill: self.colors.neutral-lightest, margin: (y: 3em)),
      config,
    )
    self.info += info
    let body = {
      {
        set text(size: 14pt)
        set par(leading: .45em)
        grid(
          // A quarter each, so a long institution wraps like the name and starts
          // where the title does.
          columns: (25%, 25%),
          [Hochschule\ München\ University of\ Applied Sciences],
          self.info.institution,
        )
      }
      place(left + horizon, dx: 25%, block(width: 75%, lines(self)))
      place(bottom + left, hm-logo(
        fill: logo-fill(self.colors.primary, self.colors.neutral-lightest),
        height: 3cm,
      ))
      extra.pos().join()
    }
    touying-slide(self: self, setting: hm.content-style.with(self), body)
  },
)

/// Title slide with the HM name and logo, filled from `config-info`. It does not count as
/// a slide.
///
/// ```typst
/// #title-slide(subtitle: [Overridden], date: none)[#bmftr-note()]
/// ```
///
/// - config (dictionary): Per-slide configuration.
/// - uppercase (bool): Whether to set the title in capitals.
/// - args (arguments): Named values override `config-info` for this slide;
///   positional content is added on top, e.g. a placed logo.
#let title-slide(config: (:), uppercase: false, ..args) = cover-slide(
  config: config,
  info: args.named(),
  self => {
    let info = self.info
    cover-line(size: 28pt, weight: "bold", if uppercase {
      upper(info.title)
    } else {
      info.title
    })
    v(.4em)
    cover-line(size: 20pt, info.subtitle)
    v(1em)
    cover-line(info.author)
    cover-line(size: 14pt, utils.display-info-date(self))
  },
  ..args.pos(),
)

/// Closing slide in the layout of the title slide: a thank-you line, then the
/// author and contact from `config-info`. It does not count as a
/// slide.
///
/// ```typst
/// #ending-slide(contact: "name@hm.edu")
/// ```
///
/// - config (dictionary): Per-slide configuration.
/// - title (auto, content): The first line; `auto` is "Vielen Dank" in German
///   documents and "Thank you" otherwise.
/// - args (arguments): Named values override `config-info` for this slide;
///   positional content is added on top.
#let ending-slide(config: (:), title: auto, ..args) = cover-slide(
  config: config,
  info: args.named(),
  self => {
    let info = self.info
    cover-line(size: 28pt, weight: "bold", if title == auto {
      context if text.lang == "de" [Vielen Dank] else [Thank you]
    } else {
      title
    })
    v(1em)
    cover-line(info.author)
    cover-line(size: 14pt, info.contact)
  },
  ..args.pos(),
)

/// Section slide, shown for each first-level heading. Its look follows the
/// `section-style` store value: `"progress"` shows the section name above a
/// progress line, `"outline"` lists all sections with the current one in bold.
///
/// - config (dictionary): Per-slide configuration.
/// - body (none, content): Passed by touying.
#let new-section-slide(config: (:), body) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config)
  self = utils.merge-dicts(
    self,
    config-page(fill: self.colors.neutral-lightest),
    config,
  )
  let style = self.store.section-style
  assert(
    style in ("progress", "outline"),
    message: "section-style must be \"progress\" or \"outline\", not "
      + repr(style),
  )
  let section(body) = if style == "progress" {
    show: block.with(height: 100%, inset: (x: 10%, y: 25%))
    block(
      below: 1em,
      text(size: 22pt, weight: "bold", utils.display-current-heading(level: 1)),
    )
    hm.progress-line(self)
    body
  } else {
    show: block.with(height: 100%, inset: (x: 10%, y: 5%))
    set text(size: 22pt)
    context hm.section-overview(self)
    body
    v(1fr)
    hm.progress-line(self)
  }
  let setting(body) = {
    show: hm.content-style.with(self)
    section(body)
  }
  touying-slide(self: self, setting: setting, body)
})

/// Slide listing the sections of the presentation, without a footer.
///
/// - config (dictionary): Per-slide configuration.
/// - title (auto, content): The slide title; `auto` is "Inhalt" in German
///   documents and "Content" otherwise.
#let outline-slide(config: (:), title: auto) = slide(
  title: if title == auto {
    context if text.lang == "de" [Inhalt] else [Content]
  } else {
    title
  },
  config: utils.merge-dicts(config-store(footer: false), config),
  {
    set text(size: 22pt)
    // Sections sit a little above the middle, indented by a tenth.
    grid(
      columns: (1fr, 9fr),
      rows: (5fr, 1fr),
      [], align(horizon, context list(..hm.sections().map(it => it.body))),
    )
  },
)

/// A single statement on a full page in the primary color, without title or
/// footer. It does not count as a slide.
///
/// ```typst
/// #focus-slide[Questions?]
/// ```
///
/// - config (dictionary): Per-slide configuration.
/// - align (alignment): Where the statement sits on the page.
/// - fill (auto, color): The page color; `auto` is the primary color.
/// - text (auto, color): The text color; `auto` is black or white, whichever
///   reads better on `fill`.
/// - body (content): The statement.
#let focus-slide(
  config: (:),
  align: center + horizon,
  fill: auto,
  text: auto,
  body,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config)
  let fill = if fill == auto { self.colors.primary } else { fill }
  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(fill: fill, margin: 3em, header: none, footer: none),
    config,
  )
  let setting(body) = {
    show: std.align.with(align)
    set std.text(size: 32pt, weight: "bold")
    hm.on-fill(self, fill, text-fill: text, body)
  }
  touying-slide(self: self, setting: setting, body)
})

/// Speaker-note panel: the slide title on a band of the primary color above the
/// notes. Touying does the layout.
#let notes(self: none, ..args) = touying-notes(
  self: self,
  header: self => pad(x: 2em, y: 1em, text(
    size: 22pt,
    weight: "bold",
    fill: text-on(self.colors.primary),
    utils.display-current-heading(depth: self.slide-level),
  )),
  header-fill: self.colors.primary,
  fill: self.colors.neutral-lightest,
  ..args,
)

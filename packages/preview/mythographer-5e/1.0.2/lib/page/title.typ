#import "../utils/core.typ"
#import "../utils/style.typ" as edition
#import "../utils/utils.typ"

/// The cover: a page of its own, without footer, with the title, subtitle,
/// authors and date, over cover art when `image` is given (full bleed).
/// Looks in `theme.title-page` (2014: the title at the top; 2024: as a part
/// opener, at the bottom over art).
///
/// - image (content, none): the cover art, e.g. `image("cover.jpg")`; it fills the page.
/// - label (content, none): a line over the title, e.g. "An adventure for levels 1–4".
/// - publisher (content, none): a logo or a name, in a corner.
/// - style (auto, int): 2014 or 2024, for this cover only.
#let title-page(
  config: (:),
  style: auto,
  title: [],
  subtitle: [],
  authors: (),
  date: [],
  label: none,
  image: none,
  publisher: none,
) = core.fn-wrapper(self => {
  let cfg = edition.group(self, "title-page", style: style, config: config)
  let art = image != none
  let key = if art { "image" } else { "plain" }
  let position = cfg.position.at(key)
  let dy = cfg.dy.at(key)
  assert(
    position in (top, horizon, bottom),
    message: "title-page: position must be top, horizon or bottom, got " + repr(position),
  )

  // A single author may be given directly as a dictionary.
  let authors = if type(authors) == dictionary {
    if authors == (:) { () } else { (authors,) }
  } else { authors }

  // Over art: the texts take `on-image.fill`, the label `on-image.label-fill`.
  let styled(part, body, extra: (:)) = {
    let c = cfg.at(part)
    let fill = if not art { (:) } else if part != "label" { (fill: cfg.on-image.fill) } else if cfg.on-image.label-fill != none {
      (fill: cfg.on-image.label-fill)
    } else { (:) }
    text(..c.text, ..fill, ..extra, utils.maybe-apply-style(c.at("text-style", default: none), body))
  }
  let is-empty(it) = it == none or it == [] or it == ""

  let heading-block = align(center, block(width: 100%, {
    set par(justify: false, leading: 0.45em)
    set text(hyphenate: false)
    if not is-empty(label) { block(below: 0.6em, styled("label", label)) }
    let stroke = if art and cfg.on-image.title-stroke != none { (stroke: cfg.on-image.title-stroke) } else { (:) }
    block(below: 0.5em, styled("title", title, extra: stroke))
    if cfg.decoration != none { block(above: 0.7em, below: 1em, cfg.decoration) }
    if not is-empty(subtitle) { block(styled("subtitle", subtitle)) }
  }))

  let people-block = align(center, block(width: 100%, {
    for i in range(calc.ceil(authors.len() / 3)) {
      let end = calc.min((i + 1) * 3, authors.len())
      let slice = authors.slice(i * 3, end)
      grid(
        columns: slice.len() * (1fr,),
        gutter: 12pt,
        ..slice.map(author => align(center, {
          styled("author", author.name)
          let fill = if art { (fill: cfg.on-image.fill) } else { (:) }
          set text(..cfg.date.text, ..fill)
          if "organization" in author [
            \ #emph(author.organization)
          ]
          if "location" in author [
            \ #author.location
          ]
          if "email" in author [
            \ #link("mailto:" + author.email)
          ]
        })),
      )
      if end < authors.len() { v(16pt, weak: true) }
    }
    if not is-empty(date) {
      v(1.2em, weak: true)
      styled("date", date)
    }
  }))

  // the art, then a scrim from the title's side, behind the texts
  let background = if art {
    set std.image(width: 100%, height: 100%, fit: "cover")
    image
    let scrim = cfg.on-image.scrim
    if scrim != none {
      let clear = scrim.transparentize(100%)
      if position == horizon {
        place(top + left, rect(width: 100%, height: 100%, fill: scrim))
      } else {
        let h = cfg.on-image.scrim-height
        let stops = if position == top { (scrim, clear) } else { (clear, scrim) }
        place(position + left, rect(width: 100%, height: h, fill: gradient.linear(..stops, angle: 90deg)))
      }
    }
  } else { auto }

  let pub-box = if publisher != none {
    box({
      // the width of a logo (text keeps its own)
      set std.image(width: cfg.publisher.width)
      set text(fill: cfg.on-image.fill) if art
      publisher
    })
  }
  // keep the texts clear of a mark at the bottom
  let pub-space = if publisher != none and cfg.publisher.align.y == bottom {
    v(measure(pub-box).height + 1.5em)
  }

  page(
    footer: none,
    header: none,
    ..if art { (background: background) },
  )[
    #if publisher != none {
      place(cfg.publisher.align, pub-box)
    }
    #if position == top {
      v(dy)
      heading-block
      v(1fr)
      people-block
      pub-space
    } else if position == bottom {
      v(1fr)
      heading-block
      v(2.5em, weak: true)
      people-block
      v(dy)
      pub-space
    } else {
      v(1fr)
      heading-block
      v(2.5em, weak: true)
      people-block
      v(1fr)
      v(dy)
      pub-space
    }
  ]
})

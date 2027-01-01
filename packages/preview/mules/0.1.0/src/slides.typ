// The deck and its slides.

#import "core.typ": *
#import "elements.typ": caption-text, plate
#import "script.typ": cue, minutes, record, unbroken

// Applies the theme: `#show: deck.with(...)`. Every argument may be left out.
#let deck(
  // The first colour: the title slide, #hl, #claim, and the slides outside every part.
  accent: indigo,
  // The colour of #hl; auto is the accent. `ink` (or any colour) for a deck whose
  // colours carry a meaning of their own.
  emphasis: auto,
  // The parts' colours in turn; auto is the accent and then the rest of the palette.
  palette: auto,
  // The page's colours: one of `schemes`, or a dictionary with any of the keys ground,
  // ink, muted, track, shade, plate, which replace those of the parchment scheme.
  scheme: schemes.parchment,
  // true: the slide number as "3 / 12".
  total: false,
  // A line at the foot of every slide, on the left: a short title, a name, a venue.
  footer: none,
  font: "New Computer Modern",
  math-font: "New Computer Modern Math",
  // The size of the body's type; every other size on a slide follows it.
  size: 21pt,
  paper: "presentation-16-9",
  flipped: false,
  // Any of x, top, bottom. The head of a slide lies in the top margin: a deck of
  // titles of two lines wants a larger `top`.
  margin: (:),
  // The slides' PDF, for the script to show each slide beside its words:
  // `path("talk.pdf")`, or its bytes.
  preview: none,
  // The script's paper and the size of its type.
  script-paper: "a4",
  script-size: 12.5pt,
  body,
) = {
  let palette = if palette == auto {
    (accent,) + default-palette.filter(c => c != accent)
  } else if type(palette) == color { (palette,) } else { palette }
  assert(palette.len() > 0, message: "the palette has at least one colour")
  // The script is a document on white paper, whatever the slides are on.
  let scheme = if scripting { schemes.paper } else { schemes.parchment + scheme }
  let margin = default-margin + margin
  config.update((
    accent: accent,
    emphasis: if emphasis == auto { accent } else { emphasis },
    palette: palette,
    total: total,
    footer: footer,
    scheme: scheme,
    size: if scripting { script-size * 0.84 / 0.6 } else { size },
    margin: margin,
    preview: preview,
  ))
  show math.equation: set text(font: math-font)
  if scripting {
    set page(paper: script-paper, margin: (x: 2.2cm, y: 2.2cm), numbering: "1")
    set text(font: font, size: script-size, fill: scheme.ink)
    set par(leading: 0.75em, spacing: 1.1em)
    body
  } else {
    set page(
      paper: paper,
      flipped: flipped,
      fill: scheme.ground,
      margin: margin,
      footer: none,
    )
    set text(font: font, size: size, fill: scheme.ink)
    set list(
      marker: ([•], [–]).map(mark => context text(fill: section-color(), mark)),
      spacing: 0.75em,
    )
    set enum(
      numbering: n => context text(weight: "bold", fill: deep-here(section-color()))[#n.],
      spacing: 0.75em,
    )
    // A #figure is a panel: its image on a plate, and its caption the words alone, with
    // no "Figure 1:" before them.
    set figure(gap: caption-gap)
    show figure.caption: it => caption-text(it.body)
    show figure: it => {
      show image: plate
      it
    }
    set table(stroke: 0.5pt + scheme.track)
    show link: it => if type(it.dest) == str { underline(offset: 0.15em, stroke: 0.5pt + scheme.muted, it) } else { it }
    set par(leading: 0.55em)
    body
  }
}

// Ends the talk; makes no slide. The slides after it are numbered A1, A2, ... and are
// not counted among the talk's.
#let appendix() = context appendix-start.update(slide-number.get().first())

// Names the part of the talk for the slides that follow; makes no slide. `none` ends
// the part: the slides after it have no name above the title and take the accent.
#let part(name) = {
  current-part.update(name)
  if name != none {
    part-number.step()
    part-names.update(names => names + (name,))
  }
}

// The thin line that fills as the talk advances, in the colour of the part. In a
// context.
#let progress-line() = block(
  width: 100%,
  height: progress-weight,
  fill: scheme().track,
  rect(
    width: 100% * calc.min(1, slide-number.get().first() / calc.max(talk-slides(), 1)),
    height: 100%,
    fill: section-color(),
  ),
)

// One small square a part, the part the talk is in in full colour and the others
// pale; none in a talk of one part. In a context.
#let part-marks() = {
  let now = part-number.get().first()
  let parts = part-number.final().first()
  stack(dir: ltr, spacing: 0.12cm, ..range(1, if parts > 1 { parts + 1 } else { 1 }).map(n => square(
    size: 0.2cm,
    fill: if n == now { part-color(n) } else { wash-here(part-color(n), strength: 32%) },
  )))
}

// A layer as large as the page under the content of a slide whose margins are `side`,
// `above` and `below`. It is placed from the slide rather than given to the page as its
// background, which would read the part of the slide before. `draw` is given the unit
// of the ornaments: a centimetre on a page 16:9, more or less with the page's height.
#let layer(side, above, below, draw) = place(top + left, dx: -side, dy: -above, block(
  width: 100% + 2 * side,
  height: 100% + above + below,
  clip: true,
  layout(page => block(width: 100%, height: 100%, draw(page.height / 16.7))),
))
// A circle about a corner of the layer.
#let corner(at, radius, ..style) = place(
  at,
  dx: if at.x == right { radius } else { -radius },
  dy: if at.y == bottom { radius } else { -radius },
  circle(radius: radius, ..style),
)

// `body` in bold at the largest of `sizes` at which no line of it is broken but where
// its author broke it; at the smallest, if it fits at none.
#let fitted(sizes, body) = layout(space => {
  let size = sizes.last()
  for s in sizes {
    if measure(text(size: s, weight: "bold", body)).width <= space.width {
      size = s
      break
    }
  }
  text(size: size, weight: "bold", body)
})

// A slide. Its head, the part's name over the title over the progress line, and its
// number at the foot are placed from here rather than by a header and a footer of the
// page, which would show the slide before; a slide without a title has no head. The
// body is centred in the height between them; `align: top` starts it at the top.
// `big` sets a slide of a few lines larger.
#let slide(title: none, big: false, align: horizon, body) = {
  if scripting { return record(title) }
  pagebreak(weak: true)
  slide-number.step()
  context {
    let margin = config.get().margin
    if title != none {
      place(top + left, dy: -margin.top, block(
        width: 100%,
        height: margin.top - head-gap,
        std.align(bottom + left, stack(
          ..if current-part.get() != none {
            (
              grid(
                columns: (1fr, auto),
                align: (left + bottom, right + bottom),
                text(
                  size: sized(0.5),
                  weight: "bold",
                  tracking: 0.14em,
                  fill: deep-here(section-color()),
                  upper(current-part.get()),
                ),
                part-marks(),
              ),
              0.32cm,
            )
          },
          // A long title is set smaller before it is broken.
          {
            set par(leading: 0.4em)
            fitted((1.333, 1.24, 1.14, 1.05).map(sized), title)
          },
          0.42cm,
          progress-line(),
        )),
      ))
    }
    let foot = margin.bottom - 0.55cm
    if config.get().footer != none {
      place(bottom + left, dy: foot, text(
        size: sized(0.5),
        fill: scheme().muted,
        config.get().footer,
      ))
    }
    // The number, a tick in the part's colour before it.
    place(bottom + right, dy: foot, grid(
      columns: 2,
      column-gutter: 0.26cm,
      align: horizon,
      rect(width: 0.7cm, height: progress-weight, fill: section-color()),
      text(size: sized(0.524), {
        text(weight: "bold", slide-label-at(here()))
        if appendix-start.get() == none and config.get().total {
          text(fill: scheme().muted, " / " + str(talk-slides()))
        }
      }),
    ))
  }
  // The body lies in the middle of the height the head and the number leave it, as
  // much room above it as below.
  if align != top { v(1fr) }
  if big {
    set text(size: 1.14em)
    set list(spacing: 1em)
    body
  } else { body }
  if align != bottom { v(1fr) }
}

// The first slide. A quarter-disc in a wash of the accent in the corner at the top
// right, arcs in the other colours of the palette about it; the logos opposite; and low
// on the left, under a short rule in the palette's colours, the title, large, then the
// authors, where they are from, and the date. `logos` is an array of images.
#let title-slide(
  title: none,
  subtitle: none,
  authors: none,
  affiliations: none,
  date: none,
  logos: (),
) = {
  // In the script: its heading, and under it how long the talk is.
  if scripting {
    return {
      align(center, text(size: 1.36em, weight: "bold")[#unbroken(title): script])
      align(center, cue(context {
        let opening = openers.final().first()
        [#talk-slides() slides]
        if opening > 0 [ and #opening that open a part]
        [, #minutes(clock.final()) minutes.]
      }))
      record[Title]
    }
  }
  let logos = if type(logos) == array { logos } else { (logos,) }
  let (side, above, below) = (2.2cm, 1.5cm, 1.6cm)
  set page(margin: (x: side, top: above, bottom: below))
  set block(spacing: 0pt)
  slide-number.step()
  context layer(side, above, below, u => {
    let (accent, palette) = config.get()
    let others = palette.filter(c => c != accent)
    corner(top + right, 7.4 * u, fill: wash-here(accent, strength: 17%))
    let rings = if others.len() > 0 { others } else { (accent, accent) }
    for (i, c) in rings.slice(0, calc.min(3, rings.len())).enumerate() {
      corner(top + right, (8.4 + i * 0.9) * u, stroke: 1.5pt + c)
    }
  })
  if logos.len() > 0 {
    grid(
      columns: logos.len(),
      column-gutter: 1.3cm,
      align: horizon,
      ..logos,
    )
  }
  v(1fr)
  context stack(dir: ltr, spacing: 0.1cm, ..config.get().palette.map(c => rect(
    width: 0.95cm,
    height: rule-weight,
    fill: c,
  )))
  v(0.8cm)
  block({
    set par(leading: 0.42em)
    context fitted(range(42, 28, step: -2).map(s => sized(s / 21)), title)
  })
  if subtitle != none {
    v(0.75cm)
    block(context text(size: sized(1.05), fill: deep-here(config.get().accent), subtitle))
  }
  if authors != none {
    v(1.1cm)
    block(context text(size: sized(0.9), authors))
  }
  if affiliations != none {
    v(0.42cm)
    block(context text(
      size: sized(0.667),
      style: "italic",
      fill: scheme().muted,
      affiliations,
    ))
  }
  if date != none {
    v(0.5cm)
    block(context text(size: sized(0.667), fill: scheme().muted, date))
  }
  v(0.2fr)
}

// A slide that opens a part of the talk: the part's name, large, with the progress
// line under it, and in the corner at the bottom right a quarter-disc in a wash of the
// part's colour with the part's number on it. It has no number and is not counted.
#let part-slide(name) = {
  // In the script: a line where the slide is clicked through.
  if scripting {
    return {
      part(name)
      page-number.step()
      openers.step()
      block(width: 100%, sticky: true, align(center, cue[— the slide that opens the part
        "#name": click through —]))
    }
  }
  part(name)
  pagebreak(weak: true)
  context {
    let margin = config.get().margin
    layer(margin.x, margin.top, margin.bottom, u => {
      let color = section-color()
      let n = part-number.get().first()
      corner(bottom + right, 9.2 * u, fill: wash-here(color, strength: 17%))
      corner(bottom + right, 10.2 * u, stroke: 1.5pt + color)
      place(bottom + right, dx: -1.4 * u, dy: -1.2 * u, text(
        size: sized(7.14),
        weight: "bold",
        fill: wash-here(color, strength: 48%),
        if n < 10 { "0" } + str(n),
      ))
    })
  }
  v(1fr)
  block(width: 58%, context stack(
    text(size: sized(2.19), weight: "bold", name),
    0.7cm,
    progress-line(),
  ))
  v(1.25fr)
}

// A slide of one statement: the page in a wash of the part's colour, arcs about two
// of its corners, and the statement large in the middle under a short rule.
#let standout(body) = {
  if scripting { return record(body) }
  pagebreak(weak: true)
  slide-number.step()
  context {
    let margin = config.get().margin
    layer(margin.x, margin.top, margin.bottom, u => {
      let color = section-color()
      place(rect(width: 100%, height: 100%, fill: wash-here(color, strength: 11%)))
      corner(top + left, 3.4 * u, fill: wash-here(color, strength: 24%))
      corner(top + left, 4.2 * u, stroke: 1.5pt + color)
      corner(bottom + right, 5.6 * u, stroke: 1.5pt + color)
      corner(bottom + right, 6.4 * u, stroke: 1.5pt + wash-here(color, strength: 45%))
    })
  }
  align(center + horizon, block(width: 84%, {
    context rect(width: 1.8cm, height: rule-weight, fill: section-color())
    v(0.9cm)
    set par(leading: 0.5em)
    text(size: 1.7em, weight: "bold", body)
  }))
}

// A slide that lists the parts of the talk, each with its number in its colour.
#let outline-slide(title: [Outline]) = slide(title: title, big: true, context {
  let names = part-names.final()
  grid(
    columns: (auto, 1fr),
    column-gutter: 0.8em,
    row-gutter: 1em,
    align: (right + horizon, left + horizon),
    ..names
      .enumerate(start: 1)
      .map(((n, name)) => (
        text(weight: "bold", fill: deep-here(part-color(n)), if n < 10 { "0" } + str(n)),
        name,
      ))
      .flatten(),
  )
})

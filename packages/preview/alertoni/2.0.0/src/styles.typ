#import "utility.typ"

#let minimal(title, icon, content, paint, kind, supplement, numbering, ..args) = {
  let radius = 0.2em
  let inset = (top: 1em, rest: 0.6em)

  let width = args.named().at("width", default: 100%)
  let height = args.named().at("height", default: auto)

  utility.default-figure(kind, supplement, numbering, block(
    above: 1.5em,
    below: 1.5em,
    width: width,
    height: height,
    stroke: paint + 0.05em,
    inset: inset,
    radius: radius,
    {
      set align(left)
      // title block

      if icon != none or title != none {
        place(top + left, dy: -inset.top - 0.5em, dx: -0.1em, box(
          fill: white,
          inset: if icon == none {
            (x: 0.1em)
          } else if title == none {
            (x: 0.075em)
          } else {
            (left: 0.075em, right: 0.1em)
          },
          outset: (y: 0.05em),
          grid(
            align: center + horizon,
            ..if icon != none and title != none { (column-gutter: 0.2em) },
            columns: if icon == none or title == none {
              auto
            } else {
              (auto, auto)
            }, rows: 1em,
            ..(
              if icon != none {
                (text(paint, utility.call-or-value(icon, paint)),)
              }
                + if title != none {
                  (text(weight: "bold", paint, utility.default-title-format(kind, supplement, numbering, title)),)
                }
            )
          ),
        ))
      }
      content
    },
  ))
}

#let compact(title, icon, content, paint, _, _, _, ..args) = {
  let inset = args.named().at("inset", default: 0.3em)

  (
    box(
      fill: paint.lighten(85%),
      outset: inset,
      radius: inset,
      baseline: inset / 2,
      grid(
        rows: 1em,
        columns: (1em,) * int(icon != none) + (auto,) * int(title != none), align: horizon, gutter: inset,
        ..if icon != none {
          (text(paint, utility.call-or-value(icon, paint)),)
        },
        ..if title != none {
          (text(strong(title), rgb("#343a40")),)
        }
      ),
    )
      + h(2 * inset)
      + content
  )
}


// TODO: implement correct title formating

// the callout styling from the extended Markdown format "Quarto" (https://quarto.org/docs/authoring/callouts.html)
#let quarto(title, icon, content, paint, kind, supplement, numbering, ..args) = {
  let width = args.named().at("width", default: 100%)
  let height = args.named().at("height", default: auto)

  // returns a function, that is a modified `figure` function
  utility.default-figure(kind, supplement, numbering, block(
    width: width,
    height: height,
    stroke: (left: paint + 0.2em, rest: paint + 0.05em),
    inset: (left: 0.1em),
    clip: true,
    radius: 0.15em,
    stack(
      if icon != none or title != none {
        block(
          fill: paint.lighten(85%),
          grid(
            ..if title != none and icon != none {
              (
                columns: (1.3em, 1fr),
                align: (center + horizon, left + horizon),
                inset: (0.2em, 0pt),
              )
            } else {
              // if only either title or icon is enabled
              (
                columns: 1fr,
                align: (left + horizon),
                inset: if title == none { 0.2em } else { (x: 0.3em) },
              )
            },
            rows: (1.3em,),
            ..if icon != none {
              (text(paint, utility.call-or-value(icon, paint)),)
            },
            ..if title != none {
              (strong(utility.default-title-format(kind, supplement, numbering, title)),)
            },
          ),
        )
      },
      block(
        width: 100%,
        inset: (x: 0.4em, y: 0.4em),
        align(left, text(0.9em, content)),
      ),
    ),
  ))
}

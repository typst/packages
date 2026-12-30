#import "metrics.typ": typography
#import "style.typ": mixed-font

#let listing(
  config,
  fonts,
  body,
  caption: none,
  label: none,
  numbers: true,
  size: auto,
) = {
  let unit = typography(config).unit
  let size = if size == auto { 10.5 * unit } else { size }
  let baseline = size / 10.5 * 12.6 * 1.391
  show figure.where(kind: raw): set block(breakable: true)
  show raw.where(block: true): set block(
    inset: 0pt,
    fill: none,
    above: 0pt,
    below: 0pt,
  )
  show figure.where(kind: raw): item => {
    show raw.where(block: true): it => {
      set align(left)
      set text(
        font: mixed-font(fonts, latin: "mono"),
        size: size,
        top-edge: baseline - 0.2 * size,
        bottom-edge: -0.2 * size,
      )
      set par(
        first-line-indent: 0pt,
        leading: 0pt,
        spacing: 0pt,
        justify: false,
      )
      let rows = it
        .lines
        .enumerate()
        .map(((i, line)) => block(
          width: 100%,
          above: 0pt,
          below: 0pt,
          breakable: false,
          stroke: (
            left: 0.4 * unit,
            right: 0.4 * unit,
            top: if i == 0 { 0.4 * unit } else { none },
            bottom: if i == it.lines.len() - 1 { 0.4 * unit } else { none },
          ),
          inset: (
            x: 3 * unit,
            top: if i == 0 { 3 * unit } else { 0pt },
            bottom: if i == it.lines.len() - 1 { 3 * unit } else { 0pt },
          ),
          [
            #if numbers {
              place(
                left,
                dx: -24 * unit,
                box(
                  width: 16 * unit,
                  align(
                    right,
                    text(
                      size: size * (9 / 10.5),
                      fill: luma(40%),
                      str(line.number),
                    ),
                  ),
                ),
              )
            }
            #if line.text == "" { box(height: baseline) } else { line.body }
          ],
        ))
      if item.caption != none {
        // Keep the caption with the final two source lines.
        let split = calc.max(rows.len() - 2, 0)
        let tail = rows.slice(split)
        rows = rows.slice(0, split)
        rows.push(
          block(width: 100%, breakable: false)[
            #grid(columns: (1fr,), row-gutter: 0pt, ..tail)
            #v(item.gap)
            #set text(font: mixed-font(fonts))
            #item.caption
          ],
        )
      }
      grid(columns: (1fr,), row-gutter: 0pt, ..rows)
    }
    block(width: 100%, item.body)
  }
  // Flush pending floats before the listing.
  place.flush()
  let result = figure(
    body,
    kind: raw,
    placement: none,
    supplement: [代码],
    caption: caption,
  )
  if label == none { result } else { [#result#label] }
}

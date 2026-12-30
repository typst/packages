#let bounds(nodes, frames) = {
  if nodes.len() == 0 and frames.len() == 0 {
    (x0: 0, y0: 0, x1: 100, y1: 100)
  } else {
    let x0 = 1e99
    let y0 = 1e99
    let x1 = -1e99
    let y1 = -1e99

    for item in nodes + frames {
      x0 = calc.min(x0, item.at("x"))
      y0 = calc.min(y0, item.at("y"))
      x1 = calc.max(x1, item.at("x") + item.at("w"))
      y1 = calc.max(y1, item.at("y") + item.at("h"))
    }

    (x0: x0, y0: y0, x1: x1, y1: y1)
  }
}

#let page-fit(b) = {
  let bw = calc.max(1, b.x1 - b.x0)
  let bh = calc.max(1, b.y1 - b.y0)
  let landscape = bw > bh
  let width = if landscape { 841.89pt } else { 595.28pt }
  let height = if landscape { 595.28pt } else { 841.89pt }
  let available-width = (width - 56pt) / 1pt
  let available-height = (height - 56pt) / 1pt
  let scale = calc.min(1.0, available-width / bw, available-height / bh)

  (width: width, height: height, scale: scale, landscape: landscape)
}

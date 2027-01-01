#let sub(p, q) = p.zip(q).map(((a, b)) => a - b)

#let bezier-arc(
  origin: (0, 0),
  angle: 0deg,
  arc: 45deg,
  rotate: 0deg,
  radius: 10,
  width: auto,
  height: auto,
) = {
  if arc == 0deg {
    return ()
  }
  if width == auto {
    width = 2 * radius
  }
  if height == auto {
    height = 2 * radius
  }
  if calc.abs(arc) > 360deg {
    arc = 360deg
  }
  let num-segments = int(calc.ceil(calc.abs(arc / 90deg))) * 5
  let segment-angle = arc / num-segments

  let y0 = calc.sin(segment-angle / 2)
  let x0 = calc.cos(segment-angle / 2)
  let tx = (1 - x0) * 4 / 3
  let ty = y0 - tx * x0 / (y0 + 0.000001)

  let sn = calc.sin(angle + segment-angle / 2)
  let cs = calc.cos(angle + segment-angle / 2)
  let points = (
    (
      0.5 * width * (x0 * cs + y0 * sn),
      0.5 * height * (x0 * sn - y0 * cs),
    ),
  )

  // for each segment, we compute the two control points and the endpoint at the
  // "east" position of the ellipse, and then rotate the segment into place.
  for i in range(num-segments) {
    let segment-start-angle = angle + segment-angle * (i + 0.5)
    let sn = calc.sin(segment-start-angle)
    let cs = calc.cos(segment-start-angle)
    for (x, y) in (x0 + tx, x0 + tx, x0).zip((-ty, ty, y0)) {
      points.push(
        (
          0.5 * width * (x * cs - y * sn),
          0.5 * height * (x * sn + y * cs),
        ),
      )
    }
  }
  // finally, rotate the entire ellipse and move it to the origin
  let sn = calc.sin(rotate)
  let cs = calc.cos(rotate)
  points = points.map(p => {
    (
      origin.at(0) + cs * p.at(0) - sn * p.at(1),
      origin.at(1) + sn * p.at(0) + cs * p.at(1),
    )
  })

  let coords = (
    (points.at(0), (0, 0), sub(points.at(1), points.at(0))),
    ..points
      .slice(1)
      .chunks(3)
      .map(
        ((control1, control2, end)) => {
          (end, sub(control2, end))
        },
      ),
  )
  coords.last().push((0, 0))
  coords
}

// The 2014 statblock's bars: the tapered red rule between blocks and the
// gold ribbons at the top and bottom.

///////////////////////////////////////////////////
/// RED TRIANGLE
#let triangle-bar(self) = {
  let triangle-bar = polygon(
    fill: self.bar.fill,
    (0pt, 0pt),
    (100%, 1.5pt),
    (0pt, 3pt),
  )

  let placed-bar = [
    // #v(-0.5em)
    #triangle-bar
    // #v(-0.5em)
  ]

  return box(placed-bar)
}

/// RIBBON (top and bottom of the statblock)
#let ribbon(self, alignment, dx-mod: 1, dy-mod: 1) = place(
  alignment,
  dx: dx-mod * (1em + 2pt),
  dy: dy-mod * (1em + 2pt),
  rect(
    fill: self.theme.monster.ribbon.fill,
    stroke: (top: 0.5pt + black, bottom: 0.5pt + black),
    height: 4pt,
    width: 100% + 2em,
  ),
)

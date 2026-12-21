// fretloom/src/chord.typ — chord diagram (fretboard grid) using Cetz

#import "@preview/cetz:0.5.2"

/// Draw a single chord diagram (vertical fretboard grid).
///
/// - `name` (str): Chord name displayed above.
/// - `fingers` (array): 6-element array (6th → 1st string). Fret number, `0` = open, `x` = muted.
/// - `frets` (int): How many frets to show (default 5).
/// - `base-fret` (int): The fret the diagram starts at (for chords above 1st fret).
/// - `size` (length): Width of the diagram.
#let chord-diagram(
  name: "",
  fingers: (),
  frets: 5,
  base-fret: 1,
  size: 6em,
) = {
  assert(fingers == () or fingers.len() == 6, message: "fingers must have six entries")
  assert(type(frets) == int and frets > 0 and type(base-fret) == int and base-fret > 0,
    message: "frets and base-fret must be positive integers")
  cetz.canvas(length: size / 7, {
    import cetz.draw: *

    let cell = 1.0
    let strings = 6

    // Draw horizontal fret lines (fret wires)
    for f in range(frets + 1) {
      let y = -f * cell
      let thickness = if f == 0 { 1pt } else { 0.3pt }
      line(
        (0, y),
        ((strings - 1) * cell, y),
        stroke: thickness + black,
      )
    }

    // Draw vertical string lines
    for s in range(strings) {
      let x = s * cell
      line(
        (x, 0),
        (x, -frets * cell),
        stroke: 0.3pt + black,
      )
    }

    // Place markers
    for (i, f) in fingers.enumerate() {
      let x = i * cell

      if f == "x" {
        // Muted string marker
        content(
          (x, 0.6),
          text(size: 7pt)[×],
          anchor: "center",
        )
      } else if f == 0 {
        // Open string marker
        circle((x, 0.6), radius: 0.18, stroke: 0.5pt + black)
      } else if type(f) == int and f >= base-fret and f < base-fret + frets {
        let fret-y = -(f - base-fret) - 0.5
        circle((x, fret-y), radius: 0.22, fill: black)
      } else if type(f) == int and f > 0 {
        // Fret is outside the visible range — show just the number
        content(
          (x, -0.3),
          text(size: 6pt)[#str(f)],
          anchor: "north",
        )
      }
    }

    // Base fret number on the left
    if base-fret > 1 {
      content(
        (-0.6, -0.5),
        text(size: 7pt)[#str(base-fret)],
        anchor: "east",
      )
    }

    // Chord name
    if name != "" {
      content(
        ((strings - 1) * cell * 0.5, 1.3),
        text(size: 10pt, weight: "bold")[#name],
        anchor: "south",
      )
    }
  })
}

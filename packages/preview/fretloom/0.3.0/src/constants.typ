// fretloom/src/constants.typ — tuning definitions and default style values

/// Standard guitar tunings as arrays of note names (6th → 1st string, low → high).
#let tunings = (
  standard: ("E", "A", "D", "G", "B", "E"),
  drop-d:   ("D", "A", "D", "G", "B", "E"),
  eb:       ("Eb", "Ab", "Db", "Gb", "Bb", "Eb"),
  open-g:   ("D", "G", "D", "G", "B", "D"),
  open-d:   ("D", "A", "D", "F#", "A", "D"),
  dadgad:   ("D", "A", "D", "G", "A", "D"),
)

/// Predefined tunings as a dictionary for quick lookup.
#let get-tuning(name) = {
  if type(name) == array { name }
  else { tunings.at(name, default: tunings.standard) }
}

/// Color palette for the package.
#let palette = (
  // Primary ink
  ink: rgb("#1a1a2e"),
  // String lines
  string: rgb("#c0b8a8"),
  // Fret wire
  fret: rgb("#8a8070"),
  // Bar lines
  bar: rgb("#4a4a5a"),
  // Nut / top fret
  nut: rgb("#2a2a3a"),
  // Hammer-on
  hammer: rgb("#2563eb"),
  // Pull-off
  pull: rgb("#dc2626"),
  // Slide
  slide: rgb("#7c3aed"),
  // Bend
  bend: rgb("#ea580c"),
  // Vibrato
  vibrato: rgb("#0891b2"),
  // Measure background (alternating)
  measure-bg: rgb("#f8f6f2"),
  // Tuning label
  tuning-label: rgb("#9a9080"),
  // Chord name
  chord-name: rgb("#1a1a2e"),
  // Finger dot
  finger-dot: rgb("#1a1a2e"),
  // Muted mark
  muted: rgb("#888888"),
  // Chord background
  chord-bg: rgb("#fafaf8"),
  // Chord border
  chord-border: rgb("#e0dcd4"),
)

/// Default rendering style.
#let defaults = (
  // Canvas
  canvas-length: 0.38cm,
  // String spacing (vertical, in canvas units)
  string-spacing: 0.6,
  // Width per beat column (horizontal)
  beat-width: 0.7,
  // Minimum measure width
  min-measure-width: 2.0,
  // Padding inside measure before first beat
  measure-padding: 0.25,
  // Padding after bar line
  bar-padding: 0.3,
  // Extra vertical space between staff lines
  line-separation: 2.5,
  // Font size for fret numbers
  fret-font-size: 9pt,
  // Line strokes
  string-stroke: 0.35pt + palette.string,
  bar-stroke: 0.6pt + palette.bar,
  thin-bar-stroke: 0.35pt + palette.bar,
)

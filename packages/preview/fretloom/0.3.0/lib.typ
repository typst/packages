// fretloom — Guitar tablature typesetting for Typst
// (c) 2026 Sereinme. MIT License.
//
// Usage:
//   #import "@preview/fretloom:0.3.0": *
//   #tab-score(measures: (...), tuning: "standard")

#import "src/constants.typ"
#import "src/types.typ"
#import "src/staff.typ"
#import "src/chord.typ"
#import "src/song.typ": song

// Re-export public API
#let tunings = constants.tunings
#let get-tuning = constants.get-tuning
#let defaults = constants.defaults
#let palette = constants.palette

#let tab-score = staff.tab-score
#let tab-line = staff.tab-line

#let chord-diagram = chord.chord-diagram

#let duration-to-beats = types.duration-to-beats
#let validate-note = types.validate-note
#let validate-beat = types.validate-beat
#let validate-measure = types.validate-measure
#import "src/gp.typ": gp-score
#import "src/book.typ": gp-book

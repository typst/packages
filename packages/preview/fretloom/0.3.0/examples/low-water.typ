// An original study in E minor, for one guitar.
#import "@preview/fretloom:0.3.0": *
#set document(title: "Low Water", author: "fretloom")
#set page(paper: "a4", margin: (x: 19mm, y: 18mm), header: context {
  if counter(page).get().first() > 1 {
    text(8pt, tracking: 1pt, smallcaps[Low Water])
    h(1fr)
    text(8pt, style: "italic")[Solo guitar]
  }
}, footer: context {
  set text(8pt, fill: rgb("#676775"))
  [fretloom   /   0.3.0]
  h(1fr)
  counter(page).display("1 / 1", both: true)
})
#set text(font: "Libertinus Serif")

#let n(s, f, ..opts) = (string: s, fret: f) + opts.named()
#let e(s, f, ..opts) = (notes: (n(s, f),), duration: "8") + opts.named()
#let q(s, f, ..opts) = e(s, f, duration: "4") + opts.named()
#let hnote(s, f, ..opts) = e(s, f, duration: "2") + opts.named()
#let bass(s, f, t, g, name) = (notes: (n(s, f), n(t, g)), duration: "4", chord: name)
#let rest(d) = (notes: (), duration: d)
#let arp(name, s, f, a, b, c) = (
  e(s, f, chord: name), e(4, a), e(3, b), e(2, c), e(1, 0), e(2, c), e(3, b), e(4, a),
)
#let cm = arp("C", 5, 3, 2, 0, 1)
#let am = arp("Am", 5, 0, 2, 2, 1)
#let gm = arp("G", 6, 3, 0, 0, 0)
#let theme = (
  (marker: "A   Still", repeat-start: true, beats: (
    bass(6, 0, 1, 0, "Em") + (dynamic: "mp",), e(2, 0), e(3, 0), q(4, 2), q(2, 0))),
  (beats: cm),
  (beats: (bass(5, 0, 2, 1, "Am"), q(3, 2), q(2, 1, dots: 1), e(2, 0))),
  (beats: (bass(6, 3, 1, 3, "G"), e(1, 2), e(1, 0), q(2, 3), q(2, 0))),
  (beats: am),
  (beats: (q(5, 3, chord: "C"), e(3, 0), e(2, 1), q(1, 0), q(1, 3))),
  (ending: 1, beats: (q(6, 0, chord: "Em"), q(3, 0), (
    notes: (n(2, 0, tie: true),), duration: "2"))),
  (ending: 1, repeat-end: true, beats: (q(2, 0), e(3, 0), e(4, 2), q(5, 2), rest("4"))),
  (ending: 2, beats: (hnote(6, 0, chord: "Em"), hnote(1, 0))),
)
#let variation = (
  (marker: "B   In motion", time: (6, 8), beats: (
    e(6, 0, chord: "Em", dynamic: "mf"), e(4, 2), e(3, 0), e(1, 0, grace: n(2, 3)), e(2, 0), e(3, 0))),
  (beats: cm.slice(0, 6)),
  (beats: (e(5, 0, chord: "Am"), e(3, 2), e(2, 1), q(1, 0, dots: 1))),
  (time: (4, 4), beats: (
    q(6, 0, chord: "Em"), e(3, 0, tuplet: (3, 2)), e(3, 2), e(3, 4), q(2, 3), q(2, 0))),
  (beats: gm),
  (beats: (bass(5, 3, 1, 0, "C"), e(2, 1), e(3, 0), q(4, 2), q(2, 3))),
)
#let coda = (
  (marker: "C   Return", beats: (
    bass(6, 0, 1, 0, "Em") + (dynamic: "p",), e(2, 0), e(3, 0), q(4, 2), q(2, 0))),
  (beats: cm),
  (beats: (bass(5, 0, 2, 1, "Am"), e(3, 2), e(2, 0), q(2, 1), q(1, 0))),
  (beats: (q(6, 3, chord: "G"), q(1, 3), e(1, 2), e(1, 0), q(2, 3))),
  (beats: (q(5, 0, chord: "Am"), q(2, 1), q(3, 2), q(2, 0))),
  (beats: ((notes: (n(6, 0), n(5, 2), n(4, 2), n(3, 0), n(2, 0), n(1, 0)),
    duration: "1", chord: "Em", dynamic: "pp", techniques: (let-ring: true)),)),
)
#song([Low Water], music: [fretloom], tempo: 84, mode: "both", strict: true,
  measures-per-line: 3, measures: theme + variation + coda, chords: (
    (name: "Em", fingers: (0, 2, 2, 0, 0, 0)), (name: "C", fingers: ("x", 3, 2, 0, 1, 0)),
    (name: "Am", fingers: ("x", 0, 2, 2, 1, 0)), (name: "G", fingers: (3, 2, 0, 0, 0, 3)),
  ))

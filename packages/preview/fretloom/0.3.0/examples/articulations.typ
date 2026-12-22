// Original technique studies. Each group fits one line at the GP5 page width.
#import "@preview/fretloom:0.3.0": gp-book
#set document(title: "Articulation studies")
#let play(f, s: 3, d: "4", tie: false, ..marks) = (
  notes: ((string: s, fret: f, techniques: marks.named(), tie: tie),), duration: d,
)
#let bar(..args) = (beats: args.pos()) + args.named()
#let eighth(f, ..args) = play(f, d: "8", ..args)
#let release = ((0, 1), (2, 1), (9, 0), (12, 0))
#let twice = ((0, 0), (2, 1), (4, 1), (6, 0), (9, 1), (12, 1))
#let nh(f, s: 3) = play(f, s: s, harmonic: "natural")
#let ah(f, s: 3) = play(f, s: s, harmonic: "artificial")
#gp-book((
  title: "Articulation studies", artist: "Electric guitar", tempo: 92,
  subtitle: "Six exercises in touch and phrasing", tempo-name: "Moderato",
  measures: (
  bar(marker: "Slides", text: "Pick the destination, then repeat under a slur.",
    play(4, slide-in-up: true), play(5, slide-up: true), play(9, slide-down: true), play(7, slide-out-down: true)),
  bar(play(4, slide-in-down: true), play(5, slide-up: true, legato: true),
    play(9, slide-down: true, legato: true), play(7, slide-out-up: true)),
  bar(play(7, s: 2) + (grace: (string: 2, fret: 5, transition: "slide"),),
    eighth(5, s: 2), eighth(7), play(5), play(7, vibrato: true)),

  bar(marker: "Hammer-on and pull-off", text: "Pick once at the start of each slur.",
    eighth(5, hammer-on: true), eighth(7), eighth(9, pull-off: true), eighth(7),
    eighth(5, hammer-on: true), eighth(7, pull-off: true), play(5)),
  bar(..(eighth(5, hammer-on: true) + (tuplet: (3, 2)), eighth(7, pull-off: true), eighth(5))*3,
    play(7, s: 4)),
  bar(play(7, s: 4, hammer-on: true), play(9, s: 4), play(7, vibrato: true, d: "2")),

  bar(marker: "Muting and accents", text: "Rest the palm near the bridge. Lift for the ringing notes.",
    ..(eighth(0, s: 6, palm-mute: true),)*4, eighth("x", s: 6), eighth("x", s: 6), play(3, s: 6, accent: true)),
  bar(play(5, s: 5, staccato: true), play(7, s: 5, accent: true),
    eighth("x", s: 5), eighth("x", s: 5), play(5, s: 5, staccato: true)),
  bar(eighth(0, s: 6, let-ring: true), eighth(2, s: 5, let-ring: true),
    eighth(2, s: 4, let-ring: true), eighth(0, s: 3, let-ring: true), play(0, s: 2, d: "2", let-ring: true)),

  bar(marker: "Bends", text: "Half step, whole step, pre-bend, release and repeated bend.",
    play(7, bend: "1/2"), play(8), play(7, bend: "full"), play(9)),
  bar(play(7, bend: release), play(5), play(7, d: "2", tie: true, bend: twice)),
  bar(play(7), play(7, bend: release), play(5), play(7, vibrato: true)),

  bar(marker: "Natural harmonics", text: "Touch the indicated node lightly.",
    nh(12, s: 6), nh(12, s: 5), nh(12, s: 4), nh(12)),
  bar(nh(7, s: 5), nh(7, s: 4), nh(7), nh(7, s: 2)),
  bar(nh(5, s: 4), nh(5), nh(19), nh(24)),

  bar(marker: "Artificial harmonics", text: "Fret the first number and touch the bracketed fret.",
    ah(3), ah(5), ah(7), ah(9)),
  bar(ah(5, s: 2), ah(7, s: 2), ah(8, s: 2), ah(10, s: 2)),
  bar(ah(7, s: 1), ah(5, s: 1), ah(7, s: 2), ah(5, s: 2)),
)), pages: ((1, 4, 7, 10, 13, 16),))

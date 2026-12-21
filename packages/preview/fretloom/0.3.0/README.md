# fretloom

Typeset six-string guitar music in [Typst](https://typst.app/). Write a phrase once and print tablature alone or add a synchronized treble staff. The same input works for short exercises and multi-page scores.

[Articulation studies · TAB](https://github.com/Sereinme/fretloom/releases/download/v0.3.0/Articulation-Studies.pdf) · [Study source](examples/articulations.typ) · [Low Water · linked staves](https://github.com/Sereinme/fretloom/releases/download/v0.3.0/Low-Water.pdf) · [Score source](examples/low-water.typ)

## A first phrase

Each event occupies one place in time. Notes in the same event sound together. Strings run from 1 (highest) to 6 (lowest). Fret 0 means the open string, relative to the capo.

```typst
#import "@preview/fretloom:0.3.0": *

#let phrase = (
  (notes: ((string: 5, fret: 0), (string: 4, fret: 2))),
  (notes: ((string: 3, fret: 2),), duration: "8"),
  (notes: ((string: 2, fret: 1),), duration: "8"),
  (notes: ((string: 1, fret: 0),), duration: "2"),
)
#tab-line(notes: phrase, tempo: 92)
#tab-score(measures: ((beats: phrase), (beats: phrase)),
  mode: "both", capo: 2, strict: true)
```

## Rhythm and articulation

```typst
#import "@preview/fretloom:0.3.0": *

#let eighth(f) = (notes: ((string: 3, fret: f),), duration: "8")
#tab-score(strict: true, measures-per-line: 1, measures: (
  (marker: "A", repeat-start: true, beats: (
    (notes: ((string: 3, fret: 5, techniques: (hammer-on: true)),),
     duration: "8", chord: "C", dynamic: "mp"),
    eighth(7),
    eighth(4) + (tuplet: (3, 2)), eighth(5), eighth(7),
    (notes: ((string: 3, fret: 5, tie: true),), duration: "2"),
  )),
  (repeat-end: true, beats: (
    (notes: ((string: 3, fret: 5),), dots: 1),
    (notes: (), duration: "8"),
    (notes: ((string: 3, fret: 7, techniques: (vibrato: true)),),
     duration: "2", grace: (string: 3, fret: 5)),
  )),
))
```

### Entry points

| Function | Layout |
| --- | --- |
| `tab-line(notes: …)` | One measure at natural width, compressed to fit when possible. The argument is an array of events. |
| `tab-score(measures: …)` | An array of measure dictionaries. Fills the available width, wrapping at bar lines and allowing page breaks between systems. |
| `gp-book(score)` | Print a complete part with vector fret figures, 7.4 pt string spacing, lettered sections and automatic or manual page turns. |
| `gp-score(measures: …)` | Compact Guitar Pro 5 style TAB with 6.8 pt string spacing and monospaced figures. |
| `song(title, measures: …)` | Adds optional `music` and `lyrics` credits, tuning, tempo, capo and a row of `chords` dictionaries for `chord-diagram`. |
| `chord-diagram(name: …, fingers: …)` | Six fret values **from string 6 to 1**. Use `"x"` for a muted string, 0 for an open string. Options include `frets: 5`, `base-fret: 1` and `size: 6em`. |

`tab-line`, `tab-score` and `song` accept `tuning: "standard"`, `capo: 0`, `tempo: none` (BPM), `time: (4, 4)`, `font-size: 9pt` (fret numbers), `mode: "tab"` or `"both"`, and `strict: false`. For scores and songs, `measures-per-line: 4` is an upper bound. A single bar that cannot fit reports the required width. Use a wider container or split the music at a suitable boundary.

### Event reference

| Level | Field | Meaning |
| --- | --- | --- |
| Measure | `beats` | Required array of events. A measure-level `time` takes effect at its start and persists until changed. |
| Measure | `partial` | With `strict: true`, allow a short measure. Overfull measures still fail. A short line accepts `partial: true` directly. |
| Measure | `marker`, `ending` | Section label and ending number. Repeat the number across consecutive bars of the same ending. |
| Measure | `repeat-start`, `repeat-end`, `double-bar` | Boolean bar-line marks. They do not duplicate events. |
| Event | `notes` | Required array. Use `notes: ()` for an explicit rest. All notes share a duration. |
| Event | `duration`, `dots` | Strings `"1"`, `"2"`, `"4"` (default), `"8"`, `"16"` and `"32"`. Zero, one or two dots. |
| Event | `tuplet: (3, 2)` | Place on the first of three equal values in one bar. Their combined length is two of those values. |
| Event | `grace`, `dynamic`, `chord` | A single grace-note dictionary, a marking such as `"mp"`, or a chord label. They add no time. |
| Note | `string`, `fret` | One entry per string per event. Use a nonnegative integer fret or `"x"` for a rhythmic dead note. |
| Note | `tie: true` | Connect this pitch to the next event on the same string, including across a bar or system break. |
| Note | `techniques` | A dictionary of marks. Set `hammer-on`, `pull-off`, `slide-up` or `slide-down` to true on the **starting note**. The next event must have a note on that string. |
| Note | Other techniques | Use `bend: "full"` or `bend: "1/2"`, `vibrato: true`, `palm-mute: true` and `let-ring: true`. Consecutive palm mutes and ringing events share a bracket. |

### Pitch and tuning

The presets are `standard`, `drop-d`, `eb`, `open-g`, `open-d` and `dadgad`. A custom tuning is a six-item array from low to high. For linked staves, include the octave on each note. The written pitch is one octave above the sounding pitch, including the capo. In the absence of key signatures, open strings retain their spelling and other chromatic notes use sharps. Accidentals reset at each bar.

```typst
#import "@preview/fretloom:0.3.0": *

#song([Open strings], music: [A. Player], tempo: 80,
  mode: "both", tuning: ("D2", "A2", "D3", "G3", "B3", "E4"),
  chords: ((name: "D", fingers: (0, 0, 0, 2, 3, 2)),),
  measures: ((beats: (
    (notes: ((string: 6, fret: 0),), chord: "D"),
    (notes: ((string: 5, fret: 0),)),
    (notes: ((string: 4, fret: 0),), duration: "2"),
  )),))
```

The Typst package supports one rhythmic voice and simultaneous chords. It does not derive chord names or play audio. The source repository includes a separate Python converter for selected GP5 files.

### Helpers

- `validate-note(note)`, `validate-beat(beat)` and `validate-measure(measure)` return normalized dictionaries. Each accepts an optional `at` label for diagnostics.
- `duration-to-beats("8")` returns `0.5` quarter-note beats before dots and tuplets.
- `tunings` maps preset names to six open strings. `get-tuning(name)` looks up a preset, falls back to standard tuning for an unknown name and passes an array through unchanged.
- `defaults` and `palette` expose layout values and colors for custom drawings.

## Lead guitar

### Compact tablature

[`gp-score`](src/gp.typ) uses the event format above and prints a monochrome,
tab-only part modeled on Guitar Pro 5 exports. It draws rests on the strings,
stems beneath them and triplet brackets under the beams. A plain tied note
continues under an arc without repeating the fret. Bend labels use `1/2` and
`full`. Consecutive hammer-ons and pull-offs share a slur, with the fret
direction indicating the technique. The annotated `tab-score` retains H/P letters.

The `gp-score` preset accepts `title`, `subtitle`, `artist`, `album`, `words`,
`music`, `tempo-name`, `tempo`, `time`, `tuning`, `capo`, `strict` and
`measures-per-line`. The last option caps the number of measures at eight by
default. For the reference geometry use a 595 × 842 pt page with 28.5 pt left
and 28 pt right margins. String spacing is 6.8 pt. The renderer uses Typst's
bundled fonts and original vector marks. Exact glyphs, bend shapes and line
breaks can differ from Guitar Pro.

### Print edition

[`gp-book(score)`](src/book.typ) sets a complete part on 595 × 842 pt pages.
The print edition uses 7.4 pt between strings, with 5.6 pt tall figures,
lighter rules, lettered rehearsal marks, running titles and measure ranges.
The [vector fret figures](src/frets.typ) use an open zero, a narrow one
and measured spacing for double digits, harmonics and grace notes.
They also appear in `tab-line` and `tab-score` at the selected font size.
The compact `gp-score` preset retains the original GP5 geometry.
The score dictionary needs `title` and `measures`. The heading uses `artist`,
`album` (or `subtitle`), `music`, `tempo-name` and `tempo` when present.
Set `part` to change the instrument label and `strict: false` to allow
incomplete bars. See the [18-bar technique study](examples/articulations.typ).

```typst
#import "@preview/fretloom:0.3.0": gp-book

#let pick(f, ..marks) = (notes: ((string: 3, fret: f, techniques: marks.named()),))
#gp-book((
  title: "Legato study", tempo: 92,
  measures: (
    (marker: "Slides", beats: (pick(5, slide-up: true), pick(7), pick(9), pick(7))),
    (beats: (pick(5, hammer-on: true), pick(7, pull-off: true), pick(5), pick(7, vibrato: true))),
  ),
))
```

The default `pages: auto` balances systems across pages. To place page turns
by hand, supply a group of system starts for each page. For example,
`gp-book(score, pages: ((1, 5), (9, 13)))` starts the second page at bar 9.
Starts count from 1 in the input sequence, independent of printed numbers.
All connections are resolved before the part is divided into systems.
Manually planned systems use proportional spacing for fast runs when the
whole row fits. Wider markings and dense rhythms keep their minimum gaps.

### Techniques

- Note-level `hammer-on`, `pull-off`, `slide-up` and `slide-down` validate the
  direction to the next note on the same string. Add `legato: true` for a
  slurred slide. Standalone slides use `slide-in-up`, `slide-in-down`,
  `slide-out-up` or `slide-out-down`. A grace note accepts `transition: "slide"`.
- Use `bend: "1/4"`, `"1/2"`, `"full"` or `"1 1/2"`. Custom points such as
  `bend: ((0, 0), (3, 1), (7, 1), (12, 0))` describe a rise, hold and release.
  Positions increase from 0 through 12 within the event. Heights are in
  whole tones from 0 through 3. A nonzero starting height is a pre-bend.
  The tab curve carries the pitch change. The linked staff shows the base pitch.
- `harmonic: "natural"` supports nodes at frets 5, 7, 12, 19 and 24.
  `harmonic: "artificial"` models a touch twelve frets above the fretted note.
  Linked notation uses diamond heads. `accent` and `staccato` take booleans.
- `tab-score` also accepts `system-gap` and the optional measure fields
  `number`, `harmony`, `text` and `target`. A target labels its printed number.

## License

[MIT license](LICENSE)

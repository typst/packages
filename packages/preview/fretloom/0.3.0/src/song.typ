// Optional score heading. Keep the title, credits and diagrams with the music.
#import "staff.typ": tab-score
#import "chord.typ": chord-diagram
#import "constants.typ": palette, defaults
#import "types.typ": normalize-tuning

#let song(title, measures: (), music: none, lyrics: none, chords: (), tuning: "standard",
  capo: 0, tempo: none, time: (4, 4), measures-per-line: 4, font-size: defaults.fret-font-size,
  mode: "tab", strict: false) = {
  let credits = ()
  if music != none { credits.push([Music by #music]) }
  if lyrics != none { credits.push([Words by #lyrics]) }
  let details = ()
  if tempo != none { details.push(str(tempo) + " BPM") }
  details.push(if tuning == "standard" { "Standard tuning" } else { normalize-tuning(tuning).join(" ") })
  if capo > 0 { details.push("Capo " + str(capo)) }
  set text(fill: palette.ink)
  block(sticky: true, above: 0pt, below: 8pt, width: 100%, {
    align(center, stack(dir: ttb, spacing: 8pt,
      text(size: 26pt, weight: "bold", title),
      ..if credits.len() > 0 { (text(size: 10pt, style: "italic", credits.join([  ·  ])),) } else { () },
      text(size: 9pt, details.join("    ·    ")),
    ))
  })
  if chords != () {
    block(sticky: true, width: 100%, below: 14pt, {
      align(center, {
        for c in chords {
          let opts = (size: 44pt) + c
          box(width: opts.size + 10pt, align(center, chord-diagram(..opts)))
          [ ]
        }
      })
    })
  }
  tab-score(measures: measures, tuning: tuning, capo: capo, time: time, measures-per-line: measures-per-line,
    font-size: font-size, mode: mode, strict: strict)
}

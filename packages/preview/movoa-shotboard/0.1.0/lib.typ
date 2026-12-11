// movoa-shotboard — Multi-shot storyboard cards and native audio cue sheets for Typst.

/// Render a compact audio cue pill showing timing, track type, and sound direction.
#let audio-cue(
  timecode: "00:00-00:05",
  track: "Dialogue",
  note: "",
  accent: rgb("#1d4ed8"),
) = {
  block(
    width: 100%,
    inset: (x: 8pt, y: 5pt),
    radius: 4pt,
    fill: luma(248),
    stroke: (left: 2.5pt + accent, rest: 0.5pt + luma(220)),
    breakable: false,
  )[
    #grid(
      columns: (auto, auto, 1fr),
      gutter: 8pt,
      align: horizon,
      text(size: 8pt, fill: luma(80))[#raw(timecode)],
      rect(
        inset: (x: 5pt, y: 1.5pt),
        radius: 3pt,
        fill: accent,
      )[#text(size: 7.5pt, weight: "bold", fill: white)[#track]],
      text(size: 9pt)[#note],
    )
  ]
}

/// Render a single storyboard shot card with visual framing, camera movement, and sound cue.
#let shot-card(
  number: 1,
  title: "Untitled Shot",
  duration: "5s",
  camera: "Medium shot, steady push-in",
  visual: "",
  audio: "",
  transition: "Cut",
  accent: rgb("#1d4ed8"),
) = {
  block(
    width: 100%,
    inset: 10pt,
    radius: 6pt,
    fill: white,
    stroke: 0.6pt + luma(205),
    breakable: false,
  )[
    #grid(
      columns: (auto, 1fr, auto),
      gutter: 8pt,
      align: horizon,
      rect(
        inset: (x: 6pt, y: 2.5pt),
        radius: 3pt,
        fill: accent,
      )[#text(size: 8.5pt, weight: "bold", fill: white)[Shot #number]],
      text(size: 10.5pt, weight: "bold")[#title],
      text(size: 8.5pt, fill: luma(90))[#duration · #transition],
    )
    #v(6pt)
    #line(length: 100%, stroke: 0.4pt + luma(225))
    #v(6pt)
    #grid(
      columns: (1fr, 1fr),
      gutter: 12pt,
      [
        #text(size: 8pt, weight: "bold", fill: luma(95))[VISUAL & CAMERA]
        #v(2pt)
        #text(size: 9pt)[#visual]
        #v(4pt)
        #text(size: 8.5pt, fill: luma(80))[_Camera:_ #camera]
      ],
      [
        #text(size: 8pt, weight: "bold", fill: luma(95))[AUDIO & SOUND CUE]
        #v(2pt)
        #text(size: 9pt)[#audio]
      ],
    )
  ]
}

/// Render a full production shot sheet table from an array of shot dictionaries.
/// Each dictionary supports: title, duration, camera, visual, audio, transition.
#let shot-sheet(
  project: "Explainer Video Production Sheet",
  aspect: "16:9",
  shots: (),
  accent: rgb("#1d4ed8"),
) = {
  block(
    width: 100%,
    inset: (bottom: 6pt),
    breakable: false,
  )[
    #grid(
      columns: (1fr, auto),
      align: bottom,
      text(size: 13pt, weight: "bold", fill: accent)[#project],
      text(size: 8.5pt, fill: luma(90))[Aspect #aspect · #shots.len() shots],
    )
  ]

  let cells = ()
  for (idx, shot) in shots.enumerate() {
    let title = shot.at("title", default: "Shot")
    let duration = shot.at("duration", default: "5s")
    let camera = shot.at("camera", default: "Medium shot")
    let visual = shot.at("visual", default: "")
    let audio = shot.at("audio", default: "")
    cells.push(align(center)[*#(idx + 1)*])
    cells.push([
      *#title* \
      #text(size: 8.5pt)[#visual] \
      #text(size: 8pt, fill: luma(95), style: "italic")[#camera]
    ])
    cells.push([#text(size: 8.5pt)[#audio]])
    cells.push(align(center)[#text(size: 8.5pt)[#duration]])
  }

  table(
    columns: (auto, 1.4fr, 1.3fr, auto),
    inset: 7pt,
    stroke: 0.5pt + luma(210),
    fill: (_, y) => if y == 0 { luma(242) } else { white },
    table.header(
      [*\#*],
      [*Visual Direction & Framing*],
      [*Audio & Sound Cue*],
      [*Length*],
    ),
    ..cells,
  )
}

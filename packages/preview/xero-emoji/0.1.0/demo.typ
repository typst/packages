#import "@preview/xero-emoji:0.1.0": emoji, lookup, catalog, xe

#set page(width: 8.5in, height: 11in, margin: (x: 0.7in, y: 0.65in))
#set text(font: "Libertinus Serif", size: 11pt)
#set par(leading: 0.7em)

#align(center)[
  #text(size: 22pt, weight: "bold")[Xero Emoji in Typst]
  #v(0.15em)
  #text(size: 11pt)[A curated package of 173 emoji — `xero-emoji` 0.1.0]
  #v(0.35em)
  #emoji("grinning-face", width: 1.4em)
  #h(0.25em)
  #emoji("face-with-tears-of-joy", width: 1.4em)
  #h(0.25em)
  #emoji("thumbs-up", width: 1.4em)
  #h(0.25em)
  #emoji("red-heart", width: 1.4em)
  #h(0.25em)
  #emoji("fire", width: 1.4em)
  #h(0.25em)
  #emoji("rocket", width: 1.4em)
]

#v(0.6em)

#text(size: 13pt, weight: "bold")[Usage]

#block(width: 100%, inset: 10pt, fill: luma(96%), radius: 4pt)[
  #set text(font: "DejaVu Sans Mono", size: 8.4pt)
  ```typ
  #import "@preview/xero-emoji:0.1.0": emoji

  The reaction was #emoji("joy") and then #emoji("thumbs-up").
  Characters work too: #emoji("🚀")
  ```
]

#v(0.25em)
Rendered: The reaction was #emoji("joy") and then #emoji("thumbs-up").
Characters work too: #emoji("🚀")
Lookup: `lookup("joy").name` is #raw(lookup("joy").name).

#v(0.7em)
#text(size: 13pt, weight: "bold")[Sample]

#let sample = ("grinning-face", "face-with-tears-of-joy", "rolling-on-the-floor-laughing", "smiling-face-with-heart-eyes", "face-blowing-a-kiss", "winking-face", "smiling-face-with-sunglasses", "thinking-face", "partying-face", "crying-face", "loudly-crying-face", "enraged-face", "pile-of-poo", "ghost", "robot", "alien", "thumbs-up", "thumbs-down", "clapping-hands", "folded-hands", "waving-hand", "victory-hand", "flexed-biceps", "heart-hands", "red-heart", "sparkling-heart", "broken-heart", "hundred-points", "fire", "sparkles", "star", "high-voltage", "dog-face", "cat-face", "panda", "unicorn", "rose", "cherry-blossom", "four-leaf-clover", "red-apple", "pizza", "hamburger", "birthday-cake", "hot-beverage", "beer-mug", "rocket", "airplane", "automobile", "house", "soccer-ball", "trophy", "party-popper", "wrapped-gift", "books", "light-bulb", "mobile-phone", "laptop", "camera", "envelope", "check-mark-button", "cross-mark", "warning", "recycling-symbol", "see-no-evil-monkey", "hear-no-evil-monkey", "speak-no-evil-monkey", "skull", "smiling-face-with-horns", "nerd-face", "sun", "crescent-moon", "rainbow", "snowflake", "handshake", "glowing-star", "crown", "teddy-bear")
#let cols = 12
#let cell = 0.52in
#align(center)[
  #grid(
    columns: (cell,) * cols,
    rows: cell,
    row-gutter: 4pt,
    column-gutter: 4pt,
    ..sample.map(n => align(center + horizon, emoji(n, width: 0.4in))),
  )
]

#v(1fr)
#align(center)[
  #set text(size: 9pt, fill: luma(30%))
  Xero Emoji by Max Infeld, CC BY 4.0 \
  #link("https://xeroemoji.grok.me")[xeroemoji.grok.me]
  · #link("https://xeroemoji.grok.me/book")[Xero Emoji Specimen Guide]
  · 173 emoji in this package
]

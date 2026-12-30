#import "@preview/pocket8zines:0.1.0": panel-size, zine

#set document(
  title: [Direct zine creation example],
)

// Set up page.
#set page(margin: 10mm, flipped: true)

#let panel(content, span: 1) = context {
  let size = panel-size()
  box(
    width: span * size.width,
    height: size.height,
    content,
  )
}

#zine(
  freeform: true,
  start-at: -1,
  stroke-back: true,

  panel(span: 2)[
    #set align(center + horizon)

    #set text(size: 6em)
    #rotate(10deg)[`$COVER_ART`]
  ],
  panel[
    #set align(center + horizon)

    = 1
    #lorem(20)
  ],
  panel[
    #set align(center + horizon)

    = 2
    #lorem(20)
  ],
  panel[
    #set align(center + horizon)

    = 3
    #lorem(20)
  ],
  panel[
    #set align(center + horizon)

    = 4
    #lorem(20)
  ],
  panel[
    #set align(center + horizon)

    = 5
    #lorem(20)
  ],
  panel[
    #set align(center + horizon)

    = 6
    #lorem(20)
  ],
)

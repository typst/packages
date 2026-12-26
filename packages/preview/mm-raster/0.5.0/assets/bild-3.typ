#set page(width: auto, height: auto, margin: 8pt, fill: white)
#set text(size: 11pt)
#import "@preview/mm-raster:0.5.0": kariert, liniert

#block(width: 8cm)[
  #liniert(
    items: ([Name:], [Datum:], [Klasse:]),
  )
  #v(6pt)
  Notizen:
  #liniert(2, line-height: 1.2cm)
]

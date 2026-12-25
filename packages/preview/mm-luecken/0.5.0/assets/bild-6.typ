#set page(width: 13.5cm, height: auto, margin: 8pt, fill: white)
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#let satz = [Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].]
#let name(t) = text(0.8em, gray.darken(30%), raw(t))

#name("theme: \"mono\"")
#insert-a-word(theme: "mono")[#satz]

#v(0.8em)
#name("theme: \"gray\"")
#insert-a-word(theme: "gray")[#satz]

#v(0.8em)
#name("theme: \"outline\"")
#insert-a-word(theme: "outline")[#satz]

#v(0.8em)
#name("theme: \"outline\", accent: red")
#insert-a-word(theme: "outline", accent: red)[#satz]

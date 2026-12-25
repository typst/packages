#set page(width: 13.5cm, height: auto, margin: 8pt, fill: white)
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#let satz = [Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].]
#let name(t) = text(0.8em, gray.darken(30%), raw(t))

#name("blank-style: \"dotted\"")
#insert-a-word(blank-style: "dotted", word-bank: false)[#satz]

#v(0.8em)
#name("blank-style: \"box\"")
#insert-a-word(blank-style: "box", word-bank: false)[#satz]

#v(0.8em)
#name("blank-style: \"letters\"")
#insert-a-word(blank-style: "letters", word-bank: false)[#satz]

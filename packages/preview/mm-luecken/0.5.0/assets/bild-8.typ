#set page(width: 13.5cm, height: auto, margin: 8pt, fill: white)
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#let satz = [Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].]

#insert-a-word(numbered: true)[#satz]

#v(0.6em)
#reset-iaword()

#insert-a-word(numbered: true, solutions: true)[#satz]

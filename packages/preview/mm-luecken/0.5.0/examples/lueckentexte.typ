#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

= Erster Lückentext

#insert-a-word[
  "Der #iaword[Hund] bellt.
  Die #iaword[Katze] miaut.
  Ein #iaword[Auto] fährt."
  "Die #iaword[Banane] ist gelb.
  Ein #iaword[Apfel] ist meist rot oder grün.
  Das #iaword[Wasser] ist transparent."
]

= Größerer Zeilenabstand

#insert-a-word(leading: 2em)[
  Die zugeführte Energie ist #iaword[proportional] zur Zeit. Das erkennt man
  daran, dass der Quotient #iaword[$E slash t$] konstant ist und die Messwerte
  jeweils auf einer #iaword[Geraden] liegen. Die Steigung entspricht dabei
  #iaword[dem Energiestrom].
]

= Weite Wortbank, gleich breite Lücken

#insert-a-word(spacing: 4em, uniform-blanks: true)[
  Der #iaword[Widerstand] eines Leiters ist #iaword[proportional] zu seiner
  #iaword[Länge].
]

= Ohne Wortbank

#insert-a-word(word-bank: false)[
  Die Geschwindigkeit ist der Quotient aus #iaword[Weg] und #iaword[Zeit].
  Sie hat die Einheit #iaword[m/s].
]

= Mit Lösung

#insert-a-word(solutions: true)[
  Licht breitet sich geradlinig aus und wird an glatten Flächen
  #iaword[reflektiert]. An rauen Flächen tritt #iaword[Streuung] auf.
]

= Zweite Fassung

// Ab hier mischt das Paket wieder wie am Anfang des Dokuments.
#reset-iaword()

#insert-a-word[
  "Der #iaword[Hund] bellt.
  Die #iaword[Katze] miaut.
  Ein #iaword[Auto] fährt."
  "Die #iaword[Banane] ist gelb.
  Ein #iaword[Apfel] ist meist rot oder grün.
  Das #iaword[Wasser] ist transparent."
]

= Ablenkwörter und Hinweise

#insert-a-word(distractors: ([Fläche], [Kraft]))[
  Die #iaword(hint: "first")[Dichte] ist der Quotient aus #iaword[Masse] und
  #iaword(hint: "length")[Volumen].
]

= Schwarzweißdruck, Buchstabenkästchen, nummeriert

#insert-a-word(
  blank-style: "letters", theme: "gray", numbered: true,
  uniform-blanks: true, bank-position: "bottom",
)[
  Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].
]

= Wortbank links, Rahmenlücken

#insert-a-word(blank-style: "box", theme: "outline", bank-position: "left")[
  Licht breitet sich #iaword[geradlinig] aus und wird an glatten Flächen
  #iaword[reflektiert].
]

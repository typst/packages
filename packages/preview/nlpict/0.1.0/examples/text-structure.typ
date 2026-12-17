#import "@preview/nlpict:0.1.0": *
#set page(width: auto, height: auto, margin: 0.8cm)
#set text(font: "Helvetica", size: 11pt)

= Source characters and token boundaries
Contractions and punctuation need not follow whitespace boundaries. Offsets are half-open.

#tokenization("We can't wait.", ("We", "ca", "n't", "wait", "."), highlight: "token/2")

#pagebreak()
= Normalized token labels with explicit source offsets
The continuation marker belongs to the displayed token, not to the original text.

#tokenization("unhappy", ("un", "##happy"), offsets: ((0, 2), (2, 7)), highlight: "token/1")

#pagebreak()
= Words and subword pieces
An illustrative WordPiece-style segmentation; the pieces are supplied explicitly.

#subword-tokenization(("unhappiness", "helps", "readers"),
  (("un", "##happi", "##ness"), ("help", "##s"), ("reader", "##s")), highlight: "word/0", dim: true)

#let tokens = ("Ada", "Lovelace", "worked", "in", "London", ".")
#let entities = (span(0, 2, "PER", id: "person"), span(4, 5, "LOC", id: "place"))

#pagebreak()
= Entity spans and strict BIO tags
Spans use token indices. Adjacent entities keep separate B-tags, even with the same label.

#span-annotations(tokens, entities, highlight: "spans/person")

#pagebreak()
= BIO tagging exercise
Fill in the BIO row. Its cell positions match the solution.

#span-annotations(tokens, entities, blank: "bio", highlight: "spans/person")

#pagebreak()
= Nested annotations need more than one BIO row
The city is inside the organization name. Nested spans get separate bracket lanes.

#span-annotations(("New", "York", "University", "welcomes", "students", "."),
  (span(0, 3, "ORG", id: "university"), span(0, 2, "LOC", id: "city")), highlight: "spans/city")

#let sentence = ("She", "enjoys", "natural", "language", "processing", ".")
#let heads = (1, none, 3, 4, 1, 1)
#let relations = ("nsubj", "root", "amod", "compound", "obj", "punct")
#let pos = ("PRON", "VERB", "ADJ", "NOUN", "NOUN", "PUNCT")

#pagebreak()
= Dependency arcs: head → dependent
Heads are zero-based token indices; none marks the single root.

#dependencies(sentence, heads, relations, pos: pos, highlight: "arc/4")

#pagebreak()
= Dependency relation exercise
The arc directions and POS tags remain visible while relation labels are hidden.

#dependencies(sentence, heads, relations, pos: pos, blank: "relations", highlight: "arc/4")

#pagebreak()
= Non-projective dependency structure
A synthetic tree with crossing arcs. The drawing preserves these crossings.

#dependencies(("A", "B", "C", "D"), (2, 3, none, 2), ("dep", "dep", "root", "dep"), highlight: ("arc/0", "arc/1"))

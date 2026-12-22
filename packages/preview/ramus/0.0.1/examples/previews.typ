#import "@preview/ramus:0.0.1": closed, open, tableau

#set page(width: auto, height: auto, margin: 4pt, fill: none)
#set text(size: 16pt)

#let basic = tableau[
  - $p or q \ not p$
    - $ p \ closed $
    - $ q \ open $
]

#let numbered = tableau[
  - 1. $p or q$ <disj>
    2. $not p$ <neg>
    - 3. $p$ <pos> @disj #closed @neg @pos
    - 4. $q$ @disj #open
]

#let modal = tableau[
  - 1. $not (square (p -> q) -> (square p -> square q))$ (w)
    2. $square (p -> q)$ (w) (1)
    3. $not (square p -> square q)$ (w) (1)
    4. $square p$ (w) (3)
    5. $not square q$ (w) (3)
    6. $w R v$ (5)
    7. $not q$ (v) (5)
    8. $p$ (v) (4,6)
    9. $p -> q$ (v) (2,6)
    - 10. $not p$ (v) (9) #closed (8,10)
    - 11. $q$ (v) (9) #closed (7,11)
]

#let previews = (basic: basic, numbered: numbered, modal: modal)
#metadata(previews.keys()) <previews>
#previews.at(sys.inputs.at("preview", default: "basic"))

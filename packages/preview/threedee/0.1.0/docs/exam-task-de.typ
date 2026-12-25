// Übungsaufgabe im Abiturstil: Analytische Geometrie (Leistungsfach)
// Alle Zahlen der Lösung werden mit threedee berechnet.

#import "@preview/cetz:0.5.2": canvas, draw
#import "@preview/threedee:0.1.0" as td

// Auf false setzen, um nur die Aufgabe auszugeben
#let mit-loesung = true
// Auf false setzen, um die Lösung ohne die Code-Boxen auszugeben
#let mit-code = true

#set document(title: "Sonnensegel", author: "drei")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2cm), numbering: "1")
#set text(lang: "de", size: 11pt)
#set par(justify: true)

// ---------- Daten der Aufgabe ----------

#let P = (6, 0, 6)
#let Q = (6, 4, 2)
#let R = (0, 4, 5)
#let H = (3, 0, 3)    // Heizstrahler
#let T = (2, 5, 0)    // Markierung auf dem Boden
#let sonne = (-1, 1, -2)
#let E = ((1, 2, 2), 18) // Ebene (n, d), Ergebnis aus a)

// ---------- Hilfsfunktionen ----------

// Zahl mit Dezimalkomma
#let zahl(x, stellen: 2) = {
  let text = str(calc.round(x, digits: stellen)).replace(".", ",")
  $#text$
}
#let grad(winkel) = $#(str(calc.round(winkel.deg(), digits: 1)).replace(".", ",") + "°")$
#let punkt(p) = $(#p.map(x => zahl(x)).join($thin | thin$))$

#let teil(buchstabe, punkte, inhalt) = block(
  breakable: false, above: 1.3em,
  grid(
    columns: (1.6em, 1fr, 3.2em), gutter: .4em,
    [#buchstabe)], inhalt, align(right + bottom)[(#punkte BE)],
  ),
)
#let loesung(buchstabe, inhalt) = block(above: 1.5em, grid(
  columns: (1.6em, 1fr), gutter: .4em, [*#buchstabe)*], inhalt,
))

// Box mit Code (links) und seiner Ausgabe (rechts). Der Code wird so
// ausgeführt, wie er dasteht. Er kennt alle Daten der Aufgabe.
// Mit "immer: true" bleibt die Ausgabe auch ohne Code-Boxen sichtbar.
#let umsetzung(code, immer: false) = {
  let ausgabe = eval(code.text, mode: "markup", scope: (
    td: td, draw: draw, canvas: canvas, zahl: zahl, grad: grad, punkt: punkt,
    P: P, Q: Q, R: R, H: H, T: T, sonne: sonne, E: E,
  ))
  if mit-code {
    block(
      breakable: false, width: 100%, inset: 8pt, radius: 3pt,
      above: 1.1em, below: 1.1em, fill: rgb("#eef4fb"),
      grid(
        columns: (1.45fr, 1fr), gutter: 1em, align: (left, left + horizon),
        raw(code.text, lang: "typ", block: true),
        {
          set text(size: 10pt)
          set par(justify: false)
          ausgabe
        },
      ),
    )
  } else if immer {
    align(center, ausgabe)
  }
}

// Zeichnung des Segels für die Aufgabe
#let bild = canvas(length: .72cm, {
  td.coord-system(size: (8, 6, 7), angle: -28deg, depth: .45, grid: ("xy",))
  for (x, y, z) in (P, Q, R) {
    draw.line((x, y, 0), (x, y, z), stroke: gray.darken(40%) + 1.8pt)
  }
  draw.line(P, Q, R, close: true,
    fill: orange.transparentize(55%), stroke: orange.darken(30%) + 1pt)
  td.point(P, label: $P$)
  td.point(Q, label: $Q$, label-anchor: "north-west")
  td.point(R, label: $R$)
})

// ---------- Aufgabe ----------

#align(center)[
  #text(15pt)[*Sonnensegel*]

  Analytische Geometrie #sym.dot.c Übungsaufgabe im Abiturstil #sym.dot.c 25 BE

  #text(.9em)[Autor: drei]
]

Über der Terrasse eines Cafés ist ein dreieckiges Sonnensegel gespannt. Seine
Eckpunkte $P#punkt(P)$, $Q#punkt(Q)$ und $R#punkt(R)$ sind an den Spitzen von drei
senkrechten Masten befestigt. Das Segel wird als ebene Fläche betrachtet, es liegt
in der Ebene $E$. Der Boden liegt in der $x_1 x_2$-Ebene. Eine Längeneinheit
entspricht einem Meter.

#align(center, bild)

#teil("a", 4)[
  Bestimmen Sie eine Koordinatengleichung der Ebene $E$. \
  #text(.9em)[(Zur Kontrolle: $E: x_1 + 2 x_2 + 2 x_3 = 18$)]
]
#teil("b", 5)[
  Berechnen Sie die Größe des Innenwinkels des Segels am Eckpunkt $Q$. Zeigen Sie,
  dass das Segel einen Flächeninhalt von $18 thin "m"^2$ hat.
]
#teil("c", 3)[
  Damit Regenwasser gut abfließt, soll das Segel gegenüber dem Boden um mindestens
  $20 degree$ geneigt sein. Prüfen Sie, ob diese Bedingung erfüllt ist.
]
#teil("d", 3)[
  Im Punkt $H#punkt(H)$ befindet sich ein Heizstrahler. Er muss vom Segel mindestens
  $2","5 thin "m"$ entfernt sein. Untersuchen Sie, ob dieser Abstand eingehalten wird.
]
#teil("e", 5)[
  Zu einem bestimmten Zeitpunkt fällt Sonnenlicht in Richtung des Vektors
  $arrow(v) = #td.col(sonne)$ ein. Auf dem Boden ist im Punkt $T#punkt(T)$ eine
  Markierung angebracht.

  Weisen Sie nach, dass die Markierung zu diesem Zeitpunkt im Schatten des Segels
  liegt.
]
#teil("f", 5)[
  Der Befestigungspunkt $R$ lässt sich am Mast verschieben. Seine möglichen Lagen
  werden durch $R_a (0 thin|thin 4 thin|thin a)$ mit $0 <= a <= 5$ beschrieben.

  Bestimmen Sie den Wert von $a$, für den der Flächeninhalt des Dreiecks $P Q R_a$
  minimal ist. Geben Sie diesen Flächeninhalt an und begründen Sie, dass das Dreieck
  in diesem Fall rechtwinklig ist.
]

// ---------- Lösung ----------

#if mit-loesung [
  #pagebreak()
  #align(center, text(15pt)[*Lösung*])
  #show math.frac: math.display

  #let PQ = td.vec-sub(Q, P)
  #let PR = td.vec-sub(R, P)
  #let QP = td.vec-sub(P, Q)
  #let QR = td.vec-sub(R, Q)
  #let kreuz = td.cross-product(PQ, PR)
  #let n = td.vec-scale(kreuz, 1 / 12)

  #if mit-code [
    In den blauen Boxen steht, wie der Schritt mit `threedee` umgesetzt ist: links der
    Code, rechts seine Ausgabe. Alle Boxen verwenden diese Daten:

    #block(width: 100%, inset: 8pt, radius: 3pt, fill: rgb("#eef4fb"), raw(
      block: true, lang: "typ",
      "#let P = (6, 0, 6)
#let Q = (6, 4, 2)
#let R = (0, 4, 5)
#let H = (3, 0, 3)        // Heizstrahler
#let T = (2, 5, 0)        // Markierung auf dem Boden
#let sonne = (-1, 1, -2)  // Richtung des Sonnenlichts
#let E = ((1, 2, 2), 18)  // Ebene (n, d), Ergebnis aus a)",
    ))

    Die Funktionen `zahl` und `grad` runden und setzen das Dezimalkomma. Sie stehen am
    Anfang dieser Datei.
  ]

  #loesung("a")[
    $arrow(P Q) times arrow(P R) = #td.col(PQ) times #td.col(PR) = #td.col(kreuz)
      = 12 dot #td.col(n)$

    Mit dem Normalenvektor $arrow(n) = #td.col(n)$ und dem Punkt $P$ ergibt sich
    $d = 6 + 2 dot 0 + 2 dot 6 = #zahl(E.at(1))$, also
    $ E: x_1 + 2 x_2 + 2 x_3 = 18. $

    #umsetzung(`#let PQ = td.vec-sub(Q, P)
#let PR = td.vec-sub(R, P)
#let kreuz = td.cross-product(PQ, PR)
#let n = td.vec-scale(kreuz, 1 / 12)
#let (n, d) = td.plane-from-point(P, n)

$arrow(P Q) times arrow(P R) = #td.col(kreuz)$

$arrow(n) = #td.col(n), quad d = #zahl(d)$`)
  ]

  #loesung("b")[
    #let cos-beta = td.dot-product(QP, QR) / (td.norm(QP) * td.norm(QR))
    $cos beta = (arrow(Q P) dot arrow(Q R)) / (|arrow(Q P)| dot |arrow(Q R)|)
      = #zahl(td.dot-product(QP, QR)) / (sqrt(32) dot sqrt(45))
      = 1 / sqrt(10)$, also $beta approx #grad(calc.acos(cos-beta))$.

    #umsetzung(`#let QP = td.vec-sub(P, Q)
#let QR = td.vec-sub(R, Q)
#let cos-beta = (td.dot-product(QP, QR)
  / (td.norm(QP) * td.norm(QR)))

$arrow(Q P) dot arrow(Q R)
  = #zahl(td.dot-product(QP, QR))$

$beta = #grad(calc.acos(cos-beta))$`)

    $A = 1/2 dot |arrow(P Q) times arrow(P R)|
      = 1/2 dot sqrt(12^2 + 24^2 + 24^2) = 1/2 dot #zahl(td.norm(kreuz))
      = #zahl(td.norm(kreuz) / 2)$

    Das Segel hat einen Flächeninhalt von $18 thin "m"^2$.

    #umsetzung(`#let kreuz = td.cross-product(
  td.vec-sub(Q, P), td.vec-sub(R, P))

$A = #zahl(td.norm(kreuz) / 2)$`)
  ]

  #loesung("c")[
    Der Neigungswinkel ist der Winkel zwischen $E$ und der $x_1 x_2$-Ebene. Deren
    Normalenvektor ist $arrow(n)_0 = #td.col((0, 0, 1))$.

    #let cos-phi = td.dot-product(n, (0, 0, 1)) / td.norm(n)
    $cos phi = (|arrow(n) dot arrow(n)_0|) / (|arrow(n)| dot |arrow(n)_0|)
      = 2 / 3$, also $phi approx #grad(calc.acos(cos-phi))$.

    Das Segel ist um mehr als $20 degree$ geneigt, die Bedingung ist erfüllt.

    #umsetzung(`#let (n, d) = E
#let n0 = (0, 0, 1)
#let cos-phi = (calc.abs(td.dot-product(n, n0))
  / (td.norm(n) * td.norm(n0)))

$phi = #grad(calc.acos(cos-phi))$`)
  ]

  #loesung("d")[
    #let abstand = calc.abs(td.dot-product(n, H) - E.at(1)) / td.norm(n)
    Abstand von $H$ zur Ebene $E$ mit der hesseschen Normalenform:

    $d(H; E) = (|3 + 2 dot 0 + 2 dot 3 - 18|) / sqrt(1^2 + 2^2 + 2^2)
      = 9 / 3 = #zahl(abstand)$

    Schon die Ebene $E$ ist $3 thin "m"$ vom Heizstrahler entfernt. Das Segel ist ein
    Teil von $E$, also ist sein Abstand mindestens so groß. Der Mindestabstand von
    $2","5 thin "m"$ wird eingehalten.

    #umsetzung(`#let (n, d) = E
#let abstand = (calc.abs(
  td.dot-product(n, H) - d) / td.norm(n))

$d(H; E) = #zahl(abstand)$

#if abstand >= 2.5 [Abstand eingehalten] else [
  Abstand zu klein]`)
  ]

  #loesung("e")[
    #let r = td.intersect-line-plane((T, sonne), E)
    Man verfolgt den Lichtstrahl durch $T$ zurück:
    $g: arrow(x) = #td.col(T) + t dot #td.col(sonne)$.

    Einsetzen in $E$: $(2 - t) + 2 (5 + t) + 2 (-2 t) = 18$, also $12 - 3 t = 18$ und
    $t = #zahl(r.t)$. Der Schnittpunkt ist $X#punkt(r.point)$. Wegen $t < 0$ trifft das
    Licht zuerst $X$ und danach $T$.

    #umsetzung(`#let schnitt = td.intersect-line-plane(
  (T, sonne), E)

$t = #zahl(schnitt.t)$

$X#punkt(schnitt.point)$`)

    Nun ist zu prüfen, ob $X$ im Dreieck $P Q R$ liegt. Ansatz:
    $arrow(O X) = arrow(O P) + r dot arrow(P Q) + s dot arrow(P R)$

    $#td.col(r.point) = #td.col(P) + r dot #td.col(PQ) + s dot #td.col(PR)$

    Die erste Zeile liefert $s = 1/3$, die zweite damit $r = 5/12$. Die dritte Zeile ist
    erfüllt: $6 - 4 dot 5/12 - 1/3 = 4$.

    Wegen $r >= 0$, $s >= 0$ und $r + s = 3/4 <= 1$ liegt $X$ im Dreieck $P Q R$. Die
    Markierung liegt also im Schatten des Segels.

    #umsetzung(`#let X = (4, 3, 4)
#let PQ = td.vec-sub(Q, P)
#let PR = td.vec-sub(R, P)
#let PX = td.vec-sub(X, P)
// PQ hat die x1-Koordinate 0, daher zuerst s
#let s = PX.at(0) / PR.at(0)
#let r = (PX.at(1) - s * PR.at(1)) / PQ.at(1)

$s approx #zahl(s), quad r approx #zahl(r)$

$r + s = #zahl(r + s)$`)

    Die Zeichnung zeigt das Segel, seinen Schatten und den Lichtstrahl durch $T$:

    #umsetzung(`// Schatten: Lichtstrahl trifft Boden
#let boden = ((0, 0, 1), 0)
#let schatten(p) = td.intersect-line-plane(
  (p, sonne), boden).point
#let X = (4, 3, 4)

#canvas(length: .37cm, {
  td.coord-system(
    size: ((-3, 8), 8, 7), angle: -28deg,
    depth: .45, grid: ("xy",))
  // Schatten und Masten
  draw.line(..(P, Q, R).map(schatten),
    close: true, stroke: gray,
    fill: gray.transparentize(50%))
  for (x, y, z) in (P, Q, R) {
    draw.line((x, y, 0), (x, y, z),
      stroke: gray + 1.5pt)
  }
  // Segel
  draw.line(P, Q, R, close: true,
    stroke: orange,
    fill: orange.transparentize(55%))
  td.point(P, label: $P$)
  td.point(Q, label: $Q$,
    label-anchor: "north-west")
  td.point(R, label: $R$)
  // Lichtstrahl
  draw.line(X, T, stroke: red + 1pt)
  td.point(X, fill: red, label: $X$)
  td.point(T, fill: red, label: $T$,
    label-anchor: "north")
})`, immer: true)
  ]

  #loesung("f")[
    $arrow(P Q) times arrow(P R_a) = #td.col(PQ) times #td.col((-6, 4, $a - 6$))
      = #td.col(($4 a - 8$, 24, 24))$

    $A(a) = 1/2 dot sqrt((4 a - 8)^2 + 24^2 + 24^2)$

    Der Term unter der Wurzel ist minimal, wenn $(4 a - 8)^2 = 0$ ist, also für $a = 2$.
    Dieser Wert liegt im zulässigen Bereich.

    #let R2 = (0, 4, 2)
    #let A2 = td.norm(td.cross-product(PQ, td.vec-sub(R2, P))) / 2
    $A(2) = 1/2 dot sqrt(2 dot 24^2) = 12 sqrt(2) approx #zahl(A2)$

    Der minimale Flächeninhalt beträgt etwa $#zahl(A2) thin "m"^2$.

    Für $a = 2$ gilt
    $arrow(Q P) dot arrow(Q R_2) = #td.col(QP) dot #td.col(td.vec-sub(R2, Q))
      = #zahl(td.dot-product(QP, td.vec-sub(R2, Q)))$.
    Das Dreieck hat also bei $Q$ einen rechten Winkel.

    #if mit-code [Mit einer Wertetabelle lässt sich das Minimum kontrollieren:]

    #umsetzung(`#let flaeche(a) = {
  let PQ = td.vec-sub(Q, P)
  let PR = td.vec-sub((0, 4, a), P)
  td.norm(td.cross-product(PQ, PR)) / 2
}

#table(
  columns: 2, inset: 4pt,
  [$a$], [$A(a)$],
  ..range(6).map(a =>
    (zahl(a), zahl(flaeche(a)))).flatten(),
)

#let QP = td.vec-sub(P, Q)
#let QR2 = td.vec-sub((0, 4, 2), Q)
$arrow(Q P) dot arrow(Q R_2)
  = #td.dot-product(QP, QR2)$`)
  ]
]

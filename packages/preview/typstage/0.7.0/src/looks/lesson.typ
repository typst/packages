// Das allgemeine Theme `lesson`: Farbe trägt Bedeutung, wie in einem Lehrwerk.
//
// Die Fachfarbe steht für das, was gilt (Merksatz, Tabellenkopf, Register),
// Ocker für das, was zu tun ist, Rot für Achtung, Sand für Beispiele, Grün für
// Hilfen. Jeder Kastentitel sitzt als Marke in der Ecke: voll gefärbt, wenn der
// Kasten etwas Bestimmtes will, sonst farbig auf hellem Ton. Nummern folgen dem
// Ort: Ocker auf einer Aufgabenfolie, im Kasten dessen Farbe, sonst Fachfarbe.
//
// Das wiederkehrende Zeichen ist das Griffregister: eine Farbfläche, die von
// der Außenkante hereinragt. Sie steht vor dem Titel, trägt die Seitenzahl und
// auf der Abschnittsfolie die Kapitelnummer. Heißt die Folie „Aufgabe“ oder
// „Beispiel“, nimmt das Register vor dem Titel deren Farbe an.
//
// `looks.typ` liest hier `thema`. Der Kopf nennt sein Maß mit `title-inset`.

#import "../config.typ": margins
#import "../themes.typ": (datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, stapel,
                          theme, titel-fuss)
#import "../richtung.typ": am-anfang, am-ende
#import "helfer.typ": *

// ── Farben ───────────────────────────────────────────────────────────────────

#let lesson-tinte = rgb("#28241f")
#let lesson-ocker = rgb("#9a5b00")
#let lesson-rot = rgb("#b3261e")
#let lesson-sand = rgb("#6d5c45")
#let lesson-gruen = rgb("#3f6b35")
#let lesson-petrol = rgb("#0c6f72")

/// Was nicht dasteht, nimmt die Fachfarbe.
#let lesson-farben = (
  memo: auto, info: auto, abstract: auto, conclusion: auto, goal: auto, notify: auto,
  task: lesson-ocker, question: lesson-ocker,
  example: lesson-sand,
  tip: lesson-gruen, idea: lesson-gruen, success: lesson-gruen,
  experiment: lesson-petrol,
  warning: lesson-rot, danger: lesson-rot, error: lesson-rot,
)

/// Arten, die nur Auskunft geben: ihre Marke bleibt hell, damit der Merksatz in
/// derselben Fachfarbe der stärkste Kasten ist.
#let lesson-leise = ("info", "abstract", "conclusion", "goal", "notify")

/// Die Farben der Arten im Deck. Neben einer roten oder orangen Fachfarbe höbe
/// sich das Rot von Achtung nicht vom Merksatz ab; dort ist es Warngelb.
#let lesson-arten(t) = if nahe-rot(t.accent) {
  lesson-farben + (warning: warngelb, danger: warngelb, error: warngelb)
} else { lesson-farben }

/// Die Töne einer Farbe, dazu `auf`, die Schrift auf der vollen Fläche.
///
/// Voll heißt so tief, dass Weiß lesbar ist. Nur eine sehr helle Farbe (Gelb)
/// bleibt, wie das Deck sie nannte, und trägt dunkle Schrift: abgedunkelt wäre
/// sie Schlamm.
#let lesson-ton(farbe, papier, anteil: 12%) = {
  let ton = toene(farbe, papier, anteil: anteil)
  if contrast(farbe, white) < 2.6 { ton + (voll: farbe, auf: lesson-tinte) } else { ton + (auf: white) }
}

/// Die Fachfarbe. Aus dem Akzent und nicht aus `strong`: den setzt eine
/// Palette selbst, und auf dunklem Grund wäre er kaum zu sehen.
#let lesson-fach(t, anteil: 12%) = lesson-ton(t.accent, t.paper, anteil: anteil)

/// Der Ton zu einem Folientitel: „Aufgabe 3“ ist Ocker, „Beispiel“ Sand.
#let lesson-titel-ton(t, titel, anteil: 12%) = {
  let f = lesson-arten(t).at(repr(bedeutung(titel)).trim("\""), default: auto)
  lesson-ton(if f == auto { t.accent } else { f }, t.paper, anteil: anteil)
}

// ── Der Inhalt ───────────────────────────────────────────────────────────────

/// Woran die Nummernliste merkt, dass sie in einer Punktliste steht: an diesem
/// Einzug, den eine `set`-Regel vererbt. Eine `show`-Regel in der Punktliste
/// läge innerhalb der eines Kastens und nähme ihr dessen Farbe.
#let lesson-innen = 0.51em

/// Nummern als Kacheln in den Farben von `ton`. Die Unterebene ist heller und
/// kleiner: sie darf nicht schwerer sein als der Punkt über ihr. In einer
/// Nummernliste zählt sie a, b, c, in einer Punktliste weiter 1, 2, 3.
#let lesson-nummern(it, ton) = {
  let erste = z => nummern-kachel(z, fill: ton.voll, schrift: ton.auf)
  let zweite = z => nummern-kachel(z, fill: ton.zweit, schrift: ton.zweit-schrift, seite: 1.14em)
  if it.body-indent == lesson-innen {
    nummern-liste(it, zweite, einzug: 1.65em, luft: 0pt)
  } else { nummern-liste(it, erste, zweite: zweite, luft: 0pt) }
}

/// Dazu die beiden Farben der Unterebene, eine Stufe kräftiger als `flaeche`.
#let lesson-zweit(farbe, papier) = {
  let hell = toene(farbe, papier, anteil: 24%)
  (zweit: hell.flaeche, zweit-schrift: hell.schrift)
}

/// Listenzeichen: Quadrat, Strich, Strich. Der Einzug zeigt die Tiefe, das
/// Zeichen der ersten Ebene kehrt nicht wieder.
#let lesson-punkte(ton) = {
  let zeichen(form) = box(height: 0.66em, width: 0.4em, align(horizon, form))
  let quadrat = zeichen(square(size: 0.38em, fill: ton.voll, stroke: none, inset: 0pt))
  let strich = zeichen(rect(width: 0.4em, height: 0.1em, fill: ton.schrift, stroke: none, inset: 0pt))
  n => if n == 0 { quadrat } else { strich }
}

/// Tabelle: Kopf in der Fachfarbe, jede zweite Zeile getönt, keine Gitter. Was
/// das Deck selbst sagt, `fill` oder `stroke`, bleibt.
#let lesson-tabelle(t, it) = {
  if it.at("label", default: none) == <typstage-table> { return it }
  let ton = lesson-fach(t, anteil: 9%)
  let felder = it.fields()
  let kinder = felder.remove("children")
  let _ = felder.remove("label", default: none)
  let spalten = if type(it.columns) == array { calc.max(1, it.columns.len()) } else { 1 }
  // Wie viele Zeilen der Kopf hat. Ohne `table.header` keine.
  let kopf = kinder.filter(c => c.func() == table.header).map(h =>
    calc.ceil(h.children.map(c => c.at("colspan", default: 1) * c.at("rowspan", default: 1))
      .sum(default: 0) / spalten)).sum(default: 0)
  let faerben = it.fill == none
  if faerben {
    felder.fill = (x, y) => if y < kopf { ton.voll } else if calc.odd(y - kopf) { ton.flaeche }
  }
  // Über `repr`: die Vorgabe ist von keinem hingeschriebenen Strich gleich.
  if repr(it.stroke) == "1pt + black" {
    // Gleichfarbige Linien zwischen den Zellen einer Zeile: im Browser schiene
    // das Papier sonst als feine Fuge durch die aneinanderstoßenden Flächen.
    let fuge(x, y) = if not faerben or x == 0 { (:) }
      else if y < kopf { (left: 0.8pt + ton.voll) }
      else if calc.odd(y - kopf) { (left: 0.8pt + ton.flaeche) } else { (:) }
    felder.stroke = (x, y) => fuge(x, y) + if y < kopf {
      (top: 0.8pt + ton.voll, bottom: 0.8pt + ton.voll)
    } else if kopf == 0 and y == 0 {
      (top: 1.5pt + ton.voll, bottom: 0.6pt + t.border)
    } else { (bottom: 0.6pt + t.border) }
  }
  show table.cell: z => if z.y < kopf and faerben {
    set text(fill: ton.auf, weight: 600)
    show strong: set text(fill: ton.auf, weight: 600)
    z
  } else { z }
  [#table(..felder, ..kinder) <typstage-table>]
}

/// Nichts als Text und Listen? Solche Spalten beginnen nebeneinander oben; neben
/// einem Bild oder Kasten bleibt es bei der Mitte.
#let lesson-nur-text(c) = {
  let art = repr(c.func())
  if art == "sequence" { c.children.all(lesson-nur-text) }
  else if art == "styled" { lesson-nur-text(c.child) }
  else if art == "cell" { lesson-nur-text(c.body) }
  else { art in ("text", "space", "parbreak", "linebreak", "strong", "emph", "smartquote", "link",
                 "sub", "super", "symbol", "equation", "item") }
}

/// Formeln in fettem Text und in Titeln: Fira Math gibt es nur normal, fett
/// verlangt spränge Typst auf eine Serifenschrift um.
#let lesson-formeln(t, body) = {
  show math.equation: set text(..font-args(t.math-font), weight: 400)
  body
}

#let lesson-rumpf(t, body) = context {
  let ton = lesson-fach(t)
  let code = toene(lesson-sand, t.paper, anteil: 9%).flaeche
  let hell(f) = kontrastfest(f, code)
  // Was das Deck vor `presentation` selbst gesetzt hat, bleibt.
  let eigene-zeichen = list.marker != ([•], [‣], [–])
  let eigener-einzug = table.inset != 0% + 5pt
  set par(leading: 0.68em, spacing: 0.98em)
  show strong: set text(fill: ton.schrift)
  // Farbe allein hieße „Fachwort“ wie bei Fettem; ein Link ist unterstrichen.
  // Ein Eintrag von `contents()` ist auch einer und bleibt schlicht.
  show link: it => if type(it.dest) != str { it } else {
    underline(offset: 0.16em, stroke: 0.045em + ton.schrift, text(fill: ton.schrift, it))
  }
  show: mit-einheiten
  show: it => lesson-formeln(t, it)
  set list(indent: 0pt, body-indent: 0.62em, spacing: 0.95em)
  set list(marker: lesson-punkte(ton)) if not eigene-zeichen
  set enum(spacing: 1.2em)
  show list: set enum(body-indent: lesson-innen, spacing: 0.95em)
  show enum: it => context {
    let hier = deck-info.get()
    let titel = if hier != none { hier.at("titel", default: none) }
    let f = lesson-arten(t).at(repr(bedeutung(titel)).trim("\""), default: auto)
    // Ein einzeln gesetztes Stück aus einem Kasten (`stagger`) kennt den Kasten
    // nur noch an seinem Listenzeichen. Daran hängt auch die Farbe der Nummern.
    let zeichen = list.marker
    let kasten = if type(zeichen) == function {
      lesson-arten(t).values().filter(a => a != auto)
        .find(a => zeichen(0) == lesson-punkte(lesson-ton(a, t.paper))(0))
    }
    if kasten != none { f = kasten }
    let farbe = if f == auto { t.accent } else { f }
    lesson-nummern(it, lesson-ton(farbe, t.paper) + lesson-zweit(farbe, t.paper))
  }
  show <ts-side-by-side>: it => {
    if it.align == horizon and it.children.all(lesson-nur-text) { spalten-oben(it) } else { it }
  }
  set table(inset: (x: 0.6em, y: 0.56em)) if not eigener-einzug
  show table: it => lesson-tabelle(t, it)
  show math.equation.where(block: true): set text(size: 1.12em)
  set raw(theme: code-schema(t.ink,
    ("keyword, storage, support.type, constant.language", hell(t.accent), "bold"),
    ("entity.name.function, support.function, variable.function", hell(t.accent)),
    ("string, constant.character", hell(lesson-ocker)),
    ("constant.numeric, constant.other.placeholder, storage.type.format", hell(lesson-rot)),
    ("comment", hell(t.muted), "italic"))) if raw.theme == auto
  // Ohne die Ligaturen der Codeschrift: `==` und `=>` sind zwei Zeichen, und wer
  // abschreibt, muss sie so sehen.
  show raw: set text(font: ("Fira Code", "DejaVu Sans Mono"), features: (calt: 0))
  show raw.where(block: true): set text(size: 1.08em)
  show raw.where(block: true): it => block(width: 100%, fill: code, radius: 5pt,
    inset: (x: 1em, y: 0.95em), { set par(leading: 0.72em); it })
  show figure.caption: set text(size: 0.74em, fill: t.muted)
  show std.heading: set text(size: 1.05em, weight: 700, fill: ton.schrift)
  show std.heading: set block(above: 1.35em, below: 0.75em)
  body
}

/// Der Kasten unter `card` und `callout`: getönte Fläche, kein Rahmen, der
/// Titel als Marke in der Ecke. Alle Titel einer Reihe stehen so auf einer Höhe.
#let lesson-kasten(t, k) = {
  let art = if "kind" in k { "callout" } else { "card" }
  let farbe = kasten-farbe(t, k, farben: lesson-arten(t))
  let flaeche = sonst(k.fill, lesson-ton(farbe, t.paper).flaeche)
  let ton = lesson-ton(farbe, t.paper)
  let schrift = if type(flaeche) == color { kontrastfest(farbe, flaeche) } else { ton.schrift }
  let hell = toene(farbe, t.paper, anteil: 24%)
  let voll = k.meaning not in lesson-leise and (k.meaning != none or art == "callout")
  let auf = if voll { ton.auf } else { hell.schrift }
  let radius = sonst(k.radius, 5pt)
  kasten(art, width: k.width, fill: flaeche, stroke: sonst(k.stroke, none), radius: radius, inset: 0pt, {
    show strong: set text(fill: schrift)
    if k.title != none {
      // Der Umriss der Marke folgt der Ecke des Kastens.
      let ecke = if type(radius) == dictionary { 0pt } else { radius }
      let nummer = if k.at("number", default: none) != none {
        [#[#k.number] <ts-card-number>]
        h(0.6em)
      }
      let titel = { show strong: set text(fill: auf); nummer + k.title }
      // Farbe allein genügt nicht: neben einer roten Fachfarbe und für
      // Farbenblinde sagt es das Zeichen.
      let satz = if k.meaning != none and k.meaning in callout-colors {
        marken-zeile(callout-symbol(k.meaning, auf, size: 1.12em), titel, abstand: 0.45em)
      } else { titel }
      block(above: 0pt, below: 0pt, sticky: true, fill: if voll { ton.voll } else { hell.flaeche },
        inset: (x: 0.9em, y: 0.48em),
        radius: if von-rechts() { (top-right: ecke, bottom-left: ecke) }
                else { (top-left: ecke, bottom-right: ecke) },
        text(size: 0.8em, weight: 700, fill: auf, top-edge: "cap-height", bottom-edge: "baseline", satz))
    }
    // Ein knappes `inset` des Decks lässt unter der Marke trotzdem Luft.
    let innen = sonst(k.inset, (x: 0.72em, y: 0.64em))
    let oben = if type(innen) == dictionary {
      innen.at("top", default: innen.at("y", default: innen.at("rest", default: 0pt)))
    } else { innen }
    let luft = if k.title != none and type(oben) == length {
      calc.max(0pt, 0.4em.to-absolute() - oben.to-absolute())
    } else { 0pt }
    block(above: luft, below: 0pt, width: 100%, inset: innen, {
      // Nummern und Punkte im Kasten tragen seine Farbe. Eigene Listenzeichen
      // des Decks bleiben: getauscht werden nur die des Themes.
      let bisher = list.marker
      set list(marker: lesson-punkte(ton)) if (type(bisher) == function
        and bisher(0) == lesson-punkte(lesson-fach(t))(0))
      show enum: it => lesson-nummern(it, ton + lesson-zweit(farbe, t.paper))
      if art == "card" and k.number != none and k.title == none {
        mit-marke(nummern-kachel([#[#k.number] <ts-card-number>], fill: ton.voll, schrift: ton.auf),
          1.8em, k.body)
      } else { k.body }
    })
  })
}

// ── Kopf und Fuß ─────────────────────────────────────────────────────────────

#let lesson-oben = 30pt

#let lesson-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  let ton = lesson-titel-ton(t, s.title)
  let titel = lesson-formeln(t, titel)
  context {
    let breite = innen(geo) - 40pt * k
    let hoch = measure(block(width: breite, titel)).height
    am-anfang(top, none, dy: (lesson-oben - 7pt) * k, {
      set rect(fill: ton.voll, stroke: none)
      [#rect(width: m.left - 11pt * k, height: hoch + 14pt * k) <ts-slide-header-band>]
    })
    am-anfang(top, m, dy: lesson-oben * k, block(width: breite, titel))
  }
}

/// Die Seitenzahl als Register an der Außenkante, daneben das Kapitel.
#let lesson-fuss(t, d, geo) = {
  let k = geo.scale
  let ton = lesson-fach(t)
  let hoch = 25pt * k
  am-ende(bottom, none, dy: -13pt * k, {
    set rect(fill: ton.voll, stroke: none)
    set text(size: 15pt * k, weight: 700, fill: ton.auf, top-edge: "bounds", bottom-edge: "bounds")
    rect(width: 46pt * k, height: hoch, inset: 0pt, align(center + horizon,
      [#str(d.slide.number) <ts-slide-number>]))
  })
  if d.section.title != none {
    // Eine Zeile, auch bei einem langen Kapitelnamen.
    context {
      let satz = text(size: 14pt * k, fill: t.muted, top-edge: "cap-height", bottom-edge: "baseline",
        d.section.title)
      let platz = geo.width - 57pt * k - margins(geo).left
      let b = measure(satz).width
      if b > platz { satz = scale(platz / b * 100%, reflow: true, satz) }
      am-ende(bottom, none, dx: 57pt * k, dy: -13pt * k, block(height: hoch, align(horizon, satz)))
    }
  }
}

// ── Titel und Abschnitt ──────────────────────────────────────────────────────

/// Zwei Drittel Fachfarbe mit dem Titel, darunter Papier mit dem Rest.
#let lesson-titel(t, s, geo) = {
  let k = geo.scale
  let ton = lesson-fach(t)
  let rand = 56pt * k
  let feld = geo.height * 0.66
  let breite = geo.width - 2 * rand
  grund(t.paper, "title")
  place(top + left, {
    set rect(fill: ton.voll, stroke: none)
    [#rect(width: 100%, height: feld) <ts-title-slide-band>]
  })
  let zeile = subject-line(kuerzel(t))
  if zeile != none {
    am-anfang(top, none, dx: rand, dy: 46pt * k,
      text(size: 20pt * k, weight: 600, fill: ton.auf, zeile))
  }
  am-anfang(top, none, dx: rand, block(width: breite, height: feld - 40pt * k,
    align(bottom, eingepasst(feld - 125pt * k, breite, f => {
      set par(leading: 0.42em)
      ausgewogen(breite, text(..font-args(t.title-font), size: 66pt * k * f, weight: 700,
        fill: ton.auf, tracking: -0.6pt * k, [#s.title <ts-title-slide-title>]))
    }))))
  am-anfang(top, none, dx: rand, dy: feld + 34pt * k, eingepasst(
    geo.height - feld - (34pt + 36pt + 34pt) * k, breite, f =>
    block(width: breite, text(size: 27pt * k * f, fill: t.ink, untertitel(s)))))
  am-anfang(bottom, none, dx: rand, dy: -36pt * k, block(width: breite - 100pt * k,
    text(size: 18pt * k, fill: t.muted, unterzeile(s))))
  if kuerzel(t) != none {
    am-ende(bottom, none, dy: -28pt * k, {
      set rect(fill: ton.voll, stroke: none)
      rect(height: 34pt * k, inset: (x: 20pt * k, y: 0pt), align(horizon,
        text(size: 19pt * k, weight: 700, fill: ton.auf, top-edge: "cap-height",
             bottom-edge: "baseline", kuerzel(t))))
    })
  }
}

/// Getönter Grund, die Kapitelnummer als großes Register von der Kante.
#let lesson-abschnitt(t, s, geo) = {
  let k = geo.scale
  let ton = lesson-fach(t, anteil: 14%)
  let n = abschnitt-nr(s)
  let seite = (if n == none { 40pt } else { 190pt }) * k
  let dx = seite + 40pt * k
  let breite = geo.width - dx - 40pt * k
  grund(ton.flaeche, "section")
  am-anfang(horizon, none, {
    set rect(fill: ton.voll, stroke: none)
    set text(size: 112pt * k, weight: 700, fill: ton.auf, top-edge: "bounds", bottom-edge: "bounds")
    [#rect(width: seite, height: 190pt * k, inset: 0pt, align(center + horizon,
      if n != none { str(n) })) <ts-section-slide-bar>]
  })
  am-anfang(horizon, none, dx: dx, block(width: breite,
    eingepasst(geo.height - 110pt * k, breite, f => {
      let eltern = s.at("parents", default: ())
      set par(leading: 0.46em)
      if eltern.len() > 0 {
        block(below: 16pt * k, text(size: 18pt * k, weight: 600, fill: ton.schrift,
          [#eltern.map(x => [#x]).join([ · ]) <ts-section-slide-parent>]))
      }
      ausgewogen(breite, text(..font-args(t.title-font),
        size: ebenen-groesse(54pt, s.at("depth", default: 1), k) * f, weight: 700,
        tracking: -0.4pt * k, fill: t.ink, [#s.title <ts-section-slide-title>]))
    })))
}

#let thema = theme(
  paper: rgb("#fffdf9"), ink: lesson-tinte, muted: rgb("#6b6358"),
  accent: subject-accents.MA, surface: rgb("#f6f1e8"), border: rgb("#ddd5c8"),
  subject-accent: true,
  derive: p => (strong: lesson-ton(p.accent, p.paper).voll),
  font: ("Source Sans 3", "Source Sans Pro", "Fira Sans", "Libertinus Serif"),
  math-font: ("Fira Math", "New Computer Modern Math"),
  size: 24pt, title-size: 34pt, weight: 700, tracking: -0.2pt,
  title-fill: p => p.ink,
  header: lesson-kopf, title-inset: 40pt, band-height: lesson-oben + 23pt + 22pt,
  head-gap: 0pt, foot-gap: 42pt,
  footer: lesson-fuss, foot-cover: true, progress: "none",
  title-slide: lesson-titel, section: lesson-abschnitt,
  back-fill: p => toene(p.accent, p.paper, anteil: 14%).schrift,
  setup: lesson-rumpf, card: lesson-kasten, callout: lesson-kasten,
  body-position: 36pt, roomy: 116%,
  // Ein einzelner Satz ist auf einer Folie die Aussage und darf so aussehen.
  lead: (t, body) => { set par(leading: 0.55em); text(size: 1.6em, body) },
)

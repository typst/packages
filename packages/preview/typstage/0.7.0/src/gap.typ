// Lücke: eine Stelle im Satz, in der Formel oder in der Tabelle, die erst leer
// ist und im Vortrag aufgedeckt, beschrieben oder ausgefüllt wird.

#import "config.typ": doc-word
#import "internal.typ": (deck-info, ergaenzung-stand, ist-html, nackt,
                         papier-modus, papier-schritt, plain-text,
                         schritt-vorruecken, step-cursor, szene-pruefen, track)
#import "notes.typ": audience, loesung-merken, privat-pruefen
#import "palettes.typ": contrast
#import "surface.typ": (flaechen-eintragen, flaechen-hier, flaechen-marke,
                        flaechen-name, luecken-nr, striche-in)
#import "zustand.typ": theme-state

/// Steht im Handzettel der Lehrkraft jede Lösung in ihrer Lücke? Nur dort: Ein
/// PDF ohne Ergänzungen ist sonst ein leeres Arbeitsblatt.
#let luecken-loesen = state("typstage-luecken-loesen", false)

// Was getippt wurde, einzeilig: verkleinert bis auf 60 %, danach gekürzt. Wie
// es die Laufzeit tut.
#let getippt(t, breite) = {
  let t = t.replace(regex("\s+"), " ").trim()
  let w = measure(text(t)).width
  if w <= breite or w == 0pt { return text(t) }
  let f = calc.max(0.6, breite / w)
  let klein = text.with(size: 1em * f)
  if w * f <= breite * 1.001 { return klein(t) }
  let z = t.clusters()
  while z.len() > 0 and measure(klein(z.join() + "…")).width > breite { z = z.slice(0, -1) }
  klein(z.join(default: "") + "…")
}

/// A gap to fill in during the talk: in a sentence, a formula, a list or a table.
///
/// ```typ
/// The slope is #gap[2]. We have $x^2 + 6x + #gap("n", $9$) = (x + 3)^2$.
/// #gap("idea", width: 8em)
/// ```
///
/// One argument that is content is the answer; a string or a label is the name.
/// With both, the name comes first. A tap on the gap reveals the answer and
/// hides it again; the pen of the speaker view writes into it. Without an answer
/// the gap needs a `width`, and a tap opens it for typing.
///
/// Name a gap if you will edit the slide between two lessons: without a name it
/// is the first, second, … of its slide, and a gap put in front of it moves what
/// a class has written. Two gaps of one name show the same state.
///
/// - `width` and `height` are those of the gap; `auto` follows the answer and
///   leaves room for handwriting. An answer wider than the slide wraps. Next to
///   other things there is less room than that: in a narrow column or a table
///   cell give a `width` such as `6em`, and the answer wraps inside it.
/// - `frame` is `"line"` or `"box"`; `auto` draws a line and, around something
///   tall, a box. In an exponent or a numerator the box is easier to read.
/// - `reveal` set to `auto` gives the answer a step of its own, a number names the step
///   from which on it stands. Tapping still works.
/// - `tap` is `"reveal"` or `"type"`; `auto` is the first with an answer and the
///   second without.
/// - `color` is that of the answer, `auto` the accent of the theme.
/// - `solution` is what the speaker view shows for this gap and nobody else
///   sees; without it that is the answer itself.
///
/// The answer stands in the source of the HTML, or it could not be revealed. On
/// paper the gap is empty, unless a class filled it (`annotations`) or it is the
/// teacher's handout.
#let gap(
  ..args,
  width: auto,
  height: auto,
  frame: auto,
  reveal: none,
  tap: auto,
  color: auto,
  solution: none,
  at: "1-",
) = {
  assert(args.named().len() == 0, message:
    "typstage: gap() does not know " + args.named().keys().join(", ")
    + ". It takes a name, the answer, width, height, frame, reveal, tap, color, solution and at.")
  let p = args.pos()
  assert(p.len() in (1, 2), message:
    "typstage: gap() takes the answer, a name, or a name and the answer: gap[9], "
    + "gap(\"n\", width: 5em) or gap(\"n\", [9]).")
  let (name, answer) = if p.len() == 2 { p } else if type(p.first()) == content {
    (none, p.first())
  } else { (p.first(), none) }
  assert(answer == none or type(answer) == content, message:
    "typstage: the answer of a gap is content, not " + str(type(answer))
    + ". Write gap(" + (if type(name) in (str, label) { repr(str(name)) } else { "\"name\"" })
    + ")[" + str(repr(answer)).trim("\"") + "].")
  assert(name == none or type(name) in (str, label), message:
    "typstage: a gap takes its answer as content, not as " + str(type(name))
    + ": gap[" + repr(name) + "].")
  assert(answer != none or width != auto, message:
    "typstage: a gap without an answer needs a width; for an answer write gap["
    + (if type(name) == str { name } else { "9" }) + "].")
  let name = if name != none { flaechen-name(name, "gap") }
  for (k, v) in (width: width, height: height) {
    assert(v == auto or type(v) in (length, ratio, relative), message:
      "typstage: gap(" + k + ": …) is a length or auto, not " + repr(v))
  }
  assert(frame in (auto, "line", "box"), message:
    "typstage: gap(frame: …) is \"line\", \"box\" or auto, not " + repr(frame))
  assert(reveal in (none, auto) or type(reveal) == int and reveal >= 1, message:
    "typstage: gap(reveal: …) is none, auto for a step of its own, or the number "
    + "of a step. Not " + repr(reveal))
  assert(reveal == none or answer != none, message:
    "typstage: gap(reveal: …) has nothing to reveal here, the gap has no answer.")
  assert(color == auto or type(color) in (std.color, gradient, tiling), message:
    "typstage: gap(color: …) is a colour or auto, not " + repr(color))
  assert(tap in (auto, "reveal", "type"), message:
    "typstage: gap(tap: …) is \"reveal\", \"type\" or auto, not " + repr(tap))
  assert(tap != "reveal" or answer != none, message:
    "typstage: gap(tap: \"reveal\") has nothing to reveal, the gap has no answer.")
  let tap = if tap != auto { tap } else if answer != none { "reveal" } else { "type" }
  // Die Lösung einer Lücke geht auch an das Pult und unterliegt denselben
  // Regeln: keine Fußnote, sie stünde vor der Klasse am Fuß der Folie.
  if answer != none { privat-pruefen(answer, "a gap") }
  if solution != none { privat-pruefen(solution, "gap(solution: …)") }

  if reveal == auto { schritt-vorruecken() }
  else if reveal != none { step-cursor.update(c => calc.max(c, reveal)) }
  luecken-nr.step()
  if name != none { flaechen-eintragen(name, "gap") }

  context {
    szene-pruefen("gap()")
    let em = text.size.to-absolute()
    let t = theme-state.get()
    // Auf einer umgedrehten Folie ist der Akzent mancher Themes nicht zu lesen.
    let schrift = text.fill
    // Dasselbe auf einer dunklen Karte: Dort ist die Schrift so hell wie die Folie.
    let blass = ((t.accent, t.paper, schrift).all(c => type(c) == std.color)
      and (contrast(t.accent, t.paper) < 3 or contrast(schrift, t.paper) < 2))
    let farbe = if color != auto { color } else if blass { schrift } else { t.accent }

    // Wie tief die Lösung unter die Grundlinie reicht: `measure` gibt nur die
    // ganze Höhe her. Ein Kasten von bekannter Tiefe daneben zieht die Zeile
    // auf dieses Maß; was über ihm noch steht, ist der Teil über der
    // Grundlinie. Ohne das liefe die Linie bei einem Bruch durch den Nenner.
    // Bei mehreren Zeilen gilt der Abstand des Decks, sonst lägen sie aufeinander.
    // Bei einer nicht: Typst rechnet ihn von der Höhe einer Formel ab, und die
    // Linie rückte an den Nenner.
    let abstand = par.leading
    let satz(c) = { set par(leading: 0pt); c }
    let weit(c) = { set par(leading: abstand); c }
    let tiefe = 20 * em
    let mass(c) = if answer == none { (width: 0pt, height: 0pt) } else { measure(satz(box(..nackt, c))) }
    let m = mass(answer)
    let folie = deck-info.get()
    let folie = if folie != none { folie.at("breite", default: none) }
    // Ein Kasten steht auf der Zeile: In einer Hochzahl hinge er sonst tief.
    let eng = frame == "box"
    // Die Maße der Lösung, wenn die Lücke höchstens `platz` breit wird. Was
    // darüber hinausgeht, bricht um, und die Höhe rechnet damit.
    let satzmass(platz) = {
      let bricht = platz != none and answer != none and m.width > platz
      let kasten = if bricht { box.with(..nackt, width: platz) } else { box.with(..nackt) }
      // Getrennt wird erst, wo umbrochen wird: In einer Tabellenzelle ist oft
      // schon ein einzelnes Wort zu breit.
      let innen = if bricht { c => { set text(hyphenate: true); weit(c) } }
        else if mass(weit(answer)).height > m.height + 0.1pt { weit } else { c => c }
      let m = if answer == none { m } else { measure(satz(kasten(innen(answer)))) }
      let ueber = if answer == none { 0pt } else {
        measure(satz([#kasten(innen(answer))#box(..nackt, width: 0pt, height: tiefe,
                                               baseline: tiefe)])).height - tiefe
      }
      // Mehrere Zeilen und Hohes halten Abstand zum Kasten.
      (m: m, ueber: ueber, tief: calc.max(0pt, m.height - ueber), innen: innen,
       luft: if eng { 2pt } else if m.height > 1.8 * em { 0.3 * em } else { 0pt })
    }
    let hoechstens = if type(width) == length { width.to-absolute() }
      else if folie == none { none }
      else if width == auto { folie }
      else if type(width) == ratio { width * folie }
      else { width.ratio * folie + width.length.to-absolute() }
    let grund = satzmass(hoechstens)
    // Wie weit die Lücke unter die Zeile reicht, muss schon außen feststehen: Den
    // Platz in ihrer Spalte kennt erst das `layout` darin, und durch das hindurch
    // reicht Typst keine Grundlinie weiter.
    let d = calc.max(if eng { 0.1 * em } else { 0.35 * em }, grund.tief + calc.max(2pt, grund.luft))
    let mittig = height != auto and (if frame != auto { frame == "box" } else {
      (if type(height) == length { height.to-absolute() } else { 100pt }) > 2.2 * em })

    // `spalte` ist der Platz, den der Absatz, die Spalte oder die Zelle hat.
    let bauen(spalte) = {
      let folie = if spalte == none { folie } else if folie == none { spalte } else { calc.min(folie, spalte) }
      let (m, ueber, tief, innen, luft) = if spalte == none or m.width <= folie { grund } else {
        // In der Spalte umgebrochen wächst die Lücke nach oben, denn `d` steht
        // fest: Die letzte Zeile steht auf der Zeile des Satzes.
        let schmal = satzmass(folie)
        let tief = calc.min(grund.tief, schmal.m.height)
        schmal + (tief: tief, ueber: schmal.m.height - tief)
      }
      let h = if height != auto { height } else {
        calc.max(if eng { 0.7 * em } else { 0.95 * em }, ueber + calc.max(1pt, luft)) + d
      }
      let w = if width != auto { width } else {
        // Die Breite verrät die Länge der Lösung nur grob.
        let w = calc.max(m.width * 1.35 + 0.6 * em, if eng { 1.6 * em } else { 2.4 * em })
        if folie != none { calc.min(w, folie) } else { w }
      }
      // Hoher Inhalt -- eine Rechnung, ein Bild -- bekommt einen Kasten statt einer
      // Linie.
      let hoch = if frame != auto { frame == "box" } else { (if type(h) == length { h.to-absolute() } else { 100pt }) > 2.2 * em }
      let rahmen = if hoch {
        place(top + left, rect(width: 100%, height: 100%, inset: 0pt, outset: 0pt,
          radius: 3pt, fill: none,
          stroke: (paint: schrift, thickness: 0.9pt, dash: "dashed")))
      } else {
        place(bottom + left, line(length: 100%, stroke: (paint: schrift, thickness: 0.9pt)))
      }
      let setzen(c, tief) = if mittig { place(center + horizon, satz(box(..nackt, innen(c)))) } else {
        place(bottom + center, dy: -(d - tief), satz(box(..nackt, innen(c))))
      }
      let loesung = if answer != none { setzen(text(fill: farbe, answer), tief) }

      let auf-papier() = {
        let hier = flaechen-hier(name, luecken-nr, "l")
        flaechen-marke(hier.name)
        if solution != none and hier.name != none {
          loesung-merken(solution, zu: hier.name, wer: "gap(solution: …)",
            titel: if name == none { doc-word("gap") + [ ] + str(hier.nr) })
        }
        let stand = ergaenzung-stand.get()
        let e = if stand != none { stand.luecken.at(hier.name, default: (:)) } else { (:) }
        if e.at("weg", default: false) == true { e = (:) }
        let k = papier-schritt.get()
        let auf = if luecken-loesen.get() { true }
          else if type(e.at("auf", default: none)) == bool { e.auf }
          // Ein leeres Blatt für die Klasse bleibt leer, auch wo der Vortrag die
          // Lösung auf einem eigenen Schritt aufdeckt.
          else if reveal == none or audience == "students" and stand == none { false }
          else if papier-modus.get() == "step" and k != none { k >= step-cursor.get().first() }
          // Eine Seite je Folie zeigt den letzten Schritt. Mit Ergänzungen ist sie
          // das Tafelbild, ohne ein Arbeitsblatt.
          else { stand != none }
        if auf and loesung != none { loesung } else {
          let getipptes = e.at("t", default: none)
          // Der Block, weil ein `layout` seinem Inhalt kein eigenes Maß gibt und
          // „unten, mittig“ sonst an einem leeren Kasten hinge.
          layout(r => block(..nackt, width: r.width, height: r.height, {
            if type(getipptes) == str and getipptes.trim() != "" {
              setzen(context getippt(getipptes, r.width), 0pt)
            }
            striche-in(hier.name, t.paper)
          }))
        }
      }
      let leib = box(..nackt, width: w, height: h, {
        set align(top + left)
        rahmen
        context if not ist-html() { auf-papier() }
      })
      track("gap", leib, inline: true, at: at, wer: "gap()", extra: (
        "fl-name": name,
        "gap-auf": if reveal == none { none } else if reveal == auto {
          _ => str(step-cursor.get().first()) + "-"
        } else { str(reveal) + "-" },
        "gap-tap": tap,
        "gap-text": if answer != none {
          let t = plain-text(answer).trim()
          if t != "" { t }
        },
        "gap-size": calc.round(em.pt(), digits: 2),
        "gap-color": if type(schrift) == std.color { rgb(schrift).to-hex() },
        "gap-base": if not mittig { calc.round(d.pt(), digits: 2) },
        enter: "fade",
        loesung: loesung,
        musterloesung: if solution != none { solution } else { answer },
      ))
    }
    // Nur eine Lücke, deren Breite sich nach der Lösung richtet, fragt nach dem
    // Platz: Ohne das liefe sie in einer schmalen Spalte in den Nachbarn.
    box(..nackt, baseline: if mittig { 35% } else { d },
      if width != auto or answer == none { bauen(none) } else {
        layout(r => context bauen(if r.width == float.inf * 1pt { none } else { r.width }))
      })
  }
}

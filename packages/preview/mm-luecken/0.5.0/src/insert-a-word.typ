#import "zufall.typ": shuffle
#import "internal/check.typ": fail, check-named, check-type, check-value, check-positional, fold-name
#import "internal.typ": has-solutions, solutions-override, words, block-counter, blank-no, look, uniform, start, blank-padding
#import "blanks.typ": plain-text, letter-count, look-of, chip-look


/// Beginnt die Zählung der Lückentexte neu, zum Beispiel zu Beginn jeder
/// Fassung eines Bündels. Die Wortlisten bleiben getrennt, gemischt wird wie
/// in einem einzelnen Dokument. `arbeitsblatt` ruft das selbst auf.
///
/// ```typ
/// #reset-iaword()
/// ```
///
/// -> content
#let reset-iaword() = context start.update(block-counter.get().at(0))

/// Markiert ein Wort für den Lückentext.
///
/// Ersetzt das Wort durch eine Lücke und meldet es für die Wortbank an.
/// Gehört in den Rumpf von `insert-a-word`. Sind im Dokument Lösungen
/// eingeschaltet (`set-options(solutions: …)` aus mm-aufgaben oder
/// mm-arbeitsblatt), steht das Wort in der Lücke. Mit `hint` lässt sich den
/// Lernenden ein Anfang vorgeben.
///
/// ```typ
/// Der #iaword[Hund] bellt. Die #iaword(hint: "first")[Katze] miaut.
/// ```
///
/// - hint (none, str): Hilfe in der Lücke: `"first"` zeigt den
///   Anfangsbuchstaben, `"length"` die Buchstabenzahl als kleine Zahl, `none`
///   nichts. Bei Formeln und anderem Inhalt ohne reinen Text ohne Wirkung; in
///   der Lösungsfassung steht ohnehin das ganze Wort
/// - body (content): das einzusetzende Wort (beliebiger Inhalt, auch eine Formel)
/// -> content
#let iaword(hint: none, body) = {
  check-value("mm-luecken", "iaword", "hint", hint, (none, "first", "length"),
    renamed: ("anfang": "first", "laenge": "length", "länge": "length"))
  blank-no.step()
  context {
    let position = block-counter.get() // Nummer des laufenden Blocks
    let number = blank-no.get().first() // Nummer der Lücke im Block
    words.update(entries => {
      entries.push((position.at(0), body, number)) // (Blocknummer, Wort, Lückennummer) anhängen
      entries
    })

    let style = look.get()
    let solved = has-solutions()
    let text-of = plain-text(body)
    let kind = if style.style == "letters" and text-of == none { "line" } else { style.style }
    let block-entries = words.final().filter(entry => entry.at(0) == position.at(0))

    // Lückenbreite: nach dem eigenen Wort oder nach dem längsten des Blocks
    let width = if uniform.get() {
      if block-entries.len() > 0 {
        calc.max(..block-entries.map(entry => measure(entry.at(1)).width)) + blank-padding
      } else {
        measure(body).width + blank-padding
      }
    } else {
      measure(body).width + blank-padding
    }

    let stroke = style.stroke
    let shown(content) = if style.solution-bold {
      text(style.solution, weight: "bold", content)
    } else {
      text(style.solution, content)
    }
    // Anfangsbuchstabe als Hilfe, nur in der Aufgabenfassung
    let first = if hint == "first" and text-of != none and not solved and text-of.clusters().len() > 0 {
      text-of.clusters().first()
    }

    // Rahmen auf der Zeile; leerer Inhalt wird unsichtbar gefüllt, damit alle
    // Rahmen gleich hoch sitzen
    let framed(width, stroke, radius, inset, alignment, content) = box(move(dy: 0.3em,
      box(width: width, height: 1.3em, stroke: stroke, radius: radius, inset: inset,
        align(alignment, if content == none { hide[x] } else { content }))))

    let blank = if kind == "line" or kind == "dotted" {
      let rule = if kind == "dotted" {
        line(length: width, stroke: (paint: stroke.paint, thickness: 0.9pt, dash: "dotted", cap: "round"))
      } else {
        line(length: width, stroke: stroke)
      }
      if solved [
        // Mit Lösungen steht das Wort auf der Linie
        #move(dy: 4pt)[
          #place(bottom, dy: -4pt, box(height: 0cm, width: width, align(center, shown(body))))
          #rule
        ]
      ] else if first != none {
        move(dy: 4pt, {
          place(bottom + left, dy: -4pt, box(height: 0cm, first))
          rule
        })
      } else [
        #move(dy: 4pt)[
          #rule
        ]
      ]
    } else if kind == "box" {
      framed(
        width, stroke, 2pt, (x: 4pt),
        if solved { center + horizon } else { left + horizon },
        if solved { shown(body) } else { first },
      )
    } else {
      // Ein Kästchen je Buchstabe; bei gleich breiten Lücken so viele wie das
      // längste Wort des Blocks.
      let counts = block-entries.map(entry => plain-text(entry.at(1))).filter(t => t != none).map(letter-count)
      let count = if uniform.get() and counts.len() > 0 { calc.max(..counts) } else { letter-count(text-of) }
      box({
        let used = 0
        for ch in text-of.clusters() {
          if ch == " " {
            h(0.6em)
            continue
          }
          used += 1
          framed(1.15em, stroke, 0pt, 0pt, center + horizon,
            if solved { shown(ch) } else if used == 1 and hint == "first" { ch })
        }
        for _ in range(count - used) {
          framed(1.15em, stroke, 0pt, 0pt, center + horizon, none)
        }
      })
    }

    let small(content) = super(typographic: false, size: 0.7em, text(style.number, weight: "bold", content))
    box({
      if style.numbered { small(str(number)); h(1pt) }
      box(blank)
      if hint == "length" and text-of != none and not solved and kind != "letters" {
        h(1pt)
        small(str(letter-count(text-of)))
      }
    })
  }
}

/// Setzt einen Lückentext mit Wortbank.
///
/// Über dem Text erscheinen die mit `iaword` markierten Wörter als farbige
/// Wortkästen in gemischter Reihenfolge; im Text steht an ihrer Stelle eine
/// Linie. Ob die Lösung in den Lücken steht, folgt standardmäßig der
/// Lösungsoption des Dokuments (`set-options(solutions: …)` aus mm-aufgaben);
/// mit `solutions: true` lässt sie sich im Block erzwingen.
///
/// ```typ
/// #insert-a-word[
///   Der #iaword[Hund] bellt. Die #iaword[Katze] miaut.
/// ]
/// ```
///
/// - word-bank (bool): Wortkästen zeigen; `false` hat Vorrang vor
///   `distractors` und `bank-position`
/// - leading (length): Zeilenabstand im Text (geht an `par(leading:)`)
/// - spacing (length, relative, ratio, fraction): Abstand zwischen den Wortkästen
/// - uniform-blanks (bool): alle Lücken so breit wie das längste Wort
/// - solutions (auto, bool): `auto` folgt der Lösungsoption des Dokuments
///   (ohne mm-aufgaben: Lösungen aus); `true` setzt die Wörter in die Lücken,
///   `false` lässt sie leer
/// - distractors (array): Ablenkwörter (Inhalte), die zusätzlich in der
///   Wortbank stehen. In der Lösungsfassung erscheinen sie grau und
///   durchgestrichen
/// - blank-style (str): Form der Lücken: `"line"`, `"dotted"`, `"box"` oder
///   `"letters"` (ein Kästchen je Buchstabe; bei Formeln und anderem Inhalt
///   ohne reinen Text eine Linie)
/// - theme (str): Farben: `"colorful"`, `"mono"` (eine Farbe), `"gray"`
///   (Graustufen für den Schwarzweißdruck) oder `"outline"` (Wortkästen nur
///   mit Rahmen)
/// - accent (color, auto): Farbe für `"mono"` und `"outline"`; `auto` nimmt
///   Blau bzw. Dunkelgrau
/// - bank-position (str): `"top"` (über dem Text), `"bottom"` oder `"left"`
///   (senkrechte Spalte links neben dem Text)
/// - numbered (bool): Lücken mit kleinen Ziffern nummerieren; in der
///   Lösungsfassung trägt die Wortbank die Nummer der passenden Lücke
/// - ..deprecated (arguments): fängt alte Namen ab, nimmt nichts an
/// - body (content): der Lückentext mit `iaword`-Markierungen
/// -> content
#let insert-a-word(
  word-bank: true,
  leading: 1.5em,
  spacing: 1em,
  uniform-blanks: false,
  solutions: auto,
  distractors: (),
  blank-style: "line",
  theme: "colorful",
  accent: auto,
  bank-position: "top",
  numbered: false,
  ..deprecated,
  body,
) = {
  check-positional("mm-luecken", "insert-a-word", deprecated,
    hint: "der Lückentext ist das einzige Positionsargument – `insert-a-word(…)[Text mit #iaword[Wort]]` schreiben")
  // Alt und neu zugleich: Der neue Name ist ein deklarierter Parameter und
  // landet nie im Sink. Erkennbar ist die doppelte Angabe deshalb nur, wenn der
  // neue Wert von der Vorgabe abweicht.
  let given = (
    "hide-words": ("word-bank", word-bank != true),
    "line-spacing": ("leading", leading != 1.5em),
    "item-spacing": ("spacing", spacing != 1em),
    "uniform-gaps": ("uniform-blanks", uniform-blanks != false),
  )
  for (key, value) in deprecated.named() {
    let old = fold-name(key)
    if old in given and given.at(old).at(1) {
      let new = given.at(old).at(0)
      fail("mm-luecken", "insert-a-word",
        "`" + key + "` (alt) und `" + new + "` (neu) zugleich – nur `" + new + "` schreiben")
    }
    // `hide-words` wurde gewendet: Die Meldung nennt den neuen Wert mit.
    if old == "hide-words" and value == true {
      fail("mm-luecken", "insert-a-word", "`" + key + ": true` heißt jetzt `word-bank: false`")
    }
    if old == "hide-words" and value == false {
      fail("mm-luecken", "insert-a-word",
        "`" + key + ": false` heißt jetzt `word-bank: true` – das ist die Vorgabe, weglassen genügt")
    }
    // `show-solution` ist entfallen: Die Abhilfe hängt vom Wert ab.
    if old == "show-solution" and value == false {
      fail("mm-luecken", "insert-a-word",
        "`" + key + ": false` gibt es nicht mehr – weglassen (die Lücken folgen der Lösungsoption des Dokuments)")
    }
  }
  check-named("mm-luecken", "insert-a-word", deprecated,
    renamed: (
      "hide-words": "word-bank",
      "line-spacing": "leading",
      "item-spacing": "spacing",
      "uniform-gaps": "uniform-blanks",
    ),
    removed: (
      "show-solution": "die Lücken folgen der Lösungsoption des Dokuments – weglassen und im Dokument `set-options(solutions: \"in-place\")` schreiben oder `solutions: true` setzen",
    ),
    allowed: ("word-bank", "leading", "spacing", "uniform-blanks", "solutions", "distractors",
      "blank-style", "theme", "accent", "bank-position", "numbered"))
  check-type("mm-luecken", "insert-a-word", "word-bank", word-bank, bool)
  check-type("mm-luecken", "insert-a-word", "leading", leading, length)
  // Eigene Meldung: `h` nimmt Länge, Anteil und Bruchteil; die Typliste von
  // check-type läse sich hier holprig.
  if type(spacing) not in (length, relative, ratio, fraction) {
    fail("mm-luecken", "insert-a-word",
      "`spacing` erwartet eine Länge, einen Anteil (`%`) oder einen Bruchteil (`fr`), bekam `"
        + repr(spacing) + "` (" + repr(type(spacing)) + ") – zum Beispiel `1em`")
  }
  check-type("mm-luecken", "insert-a-word", "uniform-blanks", uniform-blanks, bool)
  check-type("mm-luecken", "insert-a-word", "solutions", solutions, (bool, auto))
  check-type("mm-luecken", "insert-a-word", "distractors", distractors, array, example: "([Maus], [Igel])")
  for item in distractors {
    if type(item) not in (content, str) {
      fail("mm-luecken", "insert-a-word",
        "`distractors` erwartet eine Liste aus Inhalten, enthält aber `" + repr(item) + "` ("
          + repr(type(item)) + ") – zum Beispiel `([Maus], [Igel])`")
    }
  }
  check-value("mm-luecken", "insert-a-word", "blank-style", blank-style,
    ("line", "dotted", "box", "letters"),
    renamed: ("linie": "line", "gepunktet": "dotted", "kasten": "box", "rahmen": "box", "buchstaben": "letters"))
  check-value("mm-luecken", "insert-a-word", "theme", theme,
    ("colorful", "mono", "gray", "outline"),
    renamed: ("bunt": "colorful", "grau": "gray", "grey": "gray", "einfarbig": "mono", "rahmen": "outline"))
  check-type("mm-luecken", "insert-a-word", "accent", accent, (color, auto))
  if accent != auto and theme not in ("mono", "outline") {
    fail("mm-luecken", "insert-a-word",
      "`accent` wirkt nur bei `theme: \"mono\"` oder `theme: \"outline\"`, nicht bei `theme: \"" + theme + "\"`")
  }
  check-value("mm-luecken", "insert-a-word", "bank-position", bank-position,
    ("top", "bottom", "left"),
    renamed: ("oben": "top", "unten": "bottom", "links": "left"))
  check-type("mm-luecken", "insert-a-word", "numbered", numbered, bool)

  // Aussehen und Lückenbreite für die `iaword` dieses Blocks merken
  uniform.update(uniform-blanks)
  look.update(look-of(blank-style, theme, accent, numbered))
  solutions-override.update(solutions)
  blank-no.update(0)
  block-counter.step() // ab hier läuft der Rumpf unter der neuen Nummer

  let bank = context {
    let number = block-counter.get().at(0) // Nummer dieses Blocks
    let seed = number - 1 - start.get()
    let entries = words.final().filter(entry => entry.at(0) == number)
    let solved = has-solutions()
    if entries.len() == 0 { return none }

    // Wörter dieses Blocks, danach die Ablenkwörter
    let used-items = entries.map(entry => (body: entry.at(1), number: entry.at(2, default: none), used: true))
    let spare-items = distractors.map(word => (body: [#word], number: none, used: false))
    let items = used-items + spare-items
    let shuffled = shuffle(items, seed) // gemischte Wörter
    let looks = chip-look(theme, accent)
    let fills = shuffle(looks.fills, seed) // gemischte Farben

    let chip(item, index, width: auto) = {
      let fill = fills.at(calc.rem(index, fills.len()))
      let content = if item.used {
        if numbered and solved and item.number != none {
          [#item.body #text(0.75em, luma(90), weight: "bold")[(#item.number)]]
        } else { [#item.body] }
      } else if solved {
        text(luma(120), strike(item.body))
      } else { [#item.body] }
      box(
        fill: if item.used or not solved { fill } else if theme == "outline" { none } else { luma(240) },
        stroke: if not item.used and solved {
          (paint: luma(150), thickness: 1pt, dash: "dashed")
        } else { looks.stroke },
        inset: 8pt,
        radius: 4pt,
        width: width,
        if width == auto { content } else { align(center, content) },
      )
    }

    if bank-position == "left" {
      let widest = calc.max(..shuffled.map(item => measure(chip(item, 0)).width))
      stack(
        dir: ttb,
        spacing: spacing / 2,
        ..shuffled.enumerate().map(((index, item)) => chip(item, index, width: widest)),
      )
    } else {
      align(
        center,
        for (index, item) in shuffled.enumerate() {
          h(spacing / 2)
          chip(item, index)
          h(spacing / 2)
        },
      )
    }
  }

  let text-body = {
    set par(leading: leading)
    body
    solutions-override.update(auto)
  }

  if not word-bank {
    text-body
  } else if bank-position == "top" {
    bank
    text-body
  } else if bank-position == "bottom" {
    text-body
    v(0.5em)
    bank
  } else {
    grid(columns: (auto, 1fr), column-gutter: 1.5em, align(top, bank), text-body)
  }
}

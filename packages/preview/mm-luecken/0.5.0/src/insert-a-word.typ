#import "shuffle.typ": shuffle
#import "internal/check.typ": fail, check-named, check-type, check-value, check-positional
#import "internal.typ": blocks, has-solutions, blank-padding
#import "blanks.typ": plain-text, letter-count, look-of, chip-look

/// Aussehen einer Lücke außerhalb von `insert-a-word`.
#let default-look = look-of("line", "colorful", auto, false)

/// Beginnt die Zählung der Lückentexte neu, zum Beispiel zu Beginn jeder
/// Fassung. Die Wortlisten bleiben getrennt, gemischt wird wie in einem
/// einzelnen Dokument. mm-arbeitsblatt ruft das selbst auf.
///
/// ```typ
/// #reset-iaword()
/// ```
///
/// -> content
#let reset-iaword() = blocks.update(all => (..all, start: all.count))

/// Markiert ein Wort für den Lückentext.
///
/// Ersetzt das Wort durch eine Lücke und meldet es für die Wortbank an.
/// Gehört in den Rumpf von `insert-a-word`; außerhalb steht eine schlichte
/// Lücke, die in keiner Wortbank vorkommt. Sind im Dokument Lösungen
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
  check-value("mm-luecken", "iaword", "hint", hint, (none, "first", "length"))
  // Lücke im innersten offenen Lückentext zählen und das Wort dort anmelden
  blocks.update(all => {
    if all.open.len() > 0 {
      all.open.last().blanks += 1
      let block = all.open.last()
      all.words.push((block: block.number, body: body, number: block.blanks))
    }
    all
  })
  context {
    let block = blocks.get().open.at(-1, default: none)
    let style = if block == none { default-look } else { block.look }
    let is-uniform = block != none and block.uniform
    let solved = has-solutions(if block == none { auto } else { block.solutions })
    let text-of = plain-text(body)
    let kind = if style.style == "letters" and text-of == none { "line" } else { style.style }
    let block-words = if is-uniform {
      blocks.final().words.filter(entry => entry.block == block.number).map(entry => entry.body)
    } else { () }

    // Lückenbreite: nach dem eigenen Wort oder nach dem längsten des Blocks
    let width = calc.max(..(body, ..block-words).map(word => measure(word).width)) + blank-padding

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

    // Rahmen auf der Zeile: Er ragt unter und über den Großbuchstaben gleich
    // weit hinaus, der Text darin steht auf derselben Grundlinie wie die Zeile.
    // Inhalt ohne reinen Text (Formel, Bild) steht senkrecht mittig.
    let framed(width, stroke, radius, inset, alignment, content) = {
      let depth = 0.26em
      box(width: width, height: 1.2em, baseline: depth, stroke: stroke, radius: radius, inset: inset,
        if content == none { none } else if text-of == none {
          place(alignment + horizon, content)
        } else {
          set text(top-edge: "cap-height", bottom-edge: "baseline")
          place(bottom + alignment, dy: -depth, content)
        })
    }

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
        if solved { center } else { left },
        if solved { shown(body) } else { first },
      )
    } else {
      // Ein Kästchen je Buchstabe; bei gleich breiten Lücken so viele wie das
      // längste Wort des Blocks.
      let texts = (body, ..block-words).map(plain-text).filter(entry => entry != none)
      let count = calc.max(..texts.map(letter-count))
      box({
        let used = 0
        for ch in text-of.clusters() {
          if ch == " " {
            h(0.6em)
            continue
          }
          used += 1
          framed(1.15em, stroke, 0pt, 0pt, center,
            if solved { shown(ch) } else if used == 1 and hint == "first" { ch })
        }
        for _ in range(count - used) {
          framed(1.15em, stroke, 0pt, 0pt, center, none)
        }
      })
    }

    let small(content) = super(typographic: false, size: 0.7em, text(style.number, weight: "bold", content))
    box({
      if style.numbered { small(str(block.blanks)); h(1pt) }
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
/// - ..unknown (arguments): fängt unbekannte Namen ab, nimmt nichts an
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
  ..unknown,
  body,
) = {
  check-positional("mm-luecken", "insert-a-word", unknown,
    hint: "der Lückentext ist das einzige Positionsargument – `insert-a-word(…)[Text mit #iaword[Wort]]` schreiben")
  check-named("mm-luecken", "insert-a-word", unknown,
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
    ("line", "dotted", "box", "letters"))
  check-value("mm-luecken", "insert-a-word", "theme", theme,
    ("colorful", "mono", "gray", "outline"))
  check-type("mm-luecken", "insert-a-word", "accent", accent, (color, auto))
  if accent != auto and theme not in ("mono", "outline") {
    fail("mm-luecken", "insert-a-word",
      "`accent` wirkt nur bei `theme: \"mono\"` oder `theme: \"outline\"`, nicht bei `theme: \"" + theme + "\"`")
  }
  check-value("mm-luecken", "insert-a-word", "bank-position", bank-position,
    ("top", "bottom", "left"))
  check-type("mm-luecken", "insert-a-word", "numbered", numbered, bool)

  // Lückentext öffnen; `iaword` und die Wortbank lesen den innersten offenen
  let opening = blocks.update(all => {
    all.count += 1
    all.open.push((
      number: all.count,
      blanks: 0,
      uniform: uniform-blanks,
      solutions: solutions,
      look: look-of(blank-style, theme, accent, numbered),
    ))
    all
  })
  let closing = blocks.update(all => {
    if all.open.len() > 0 { all.open = all.open.slice(0, -1) }
    all
  })

  let bank = context {
    let current = blocks.get()
    if current.open.len() == 0 { return none }
    let number = current.open.last().number
    let seed = number - 1 - current.start
    let entries = blocks.final().words.filter(entry => entry.block == number)
    let solved = has-solutions(solutions)

    // Wörter dieses Blocks, danach die Ablenkwörter
    let used-items = entries.map(entry => (body: entry.body, number: entry.number, used: true))
    let spare-items = distractors.map(word => (body: [#word], number: none, used: false))
    let items = used-items + spare-items
    if items.len() == 0 { return none }
    let shuffled = shuffle(items, seed) // gemischte Wörter
    let looks = chip-look(theme, accent)
    let fills = shuffle(looks.fills, seed) // gemischte Farben

    let chip(item, index, width: auto) = {
      let fill = fills.at(calc.rem(index, fills.len()))
      let content = if item.used {
        if numbered and solved {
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
    // Folgt keine Wortbank mehr, endet der Lückentext hier
    if not word-bank or bank-position == "top" { closing }
  }

  opening

  if not word-bank {
    text-body
  } else if bank-position == "top" {
    bank
    text-body
  } else if bank-position == "bottom" {
    text-body
    v(0.5em)
    bank
    closing
  } else {
    grid(columns: (auto, 1fr), column-gutter: 1.5em, align(top, bank), text-body)
    closing
  }
}

// Ein Textfeld, in das während des Vortrags geschrieben wird.
//
// Typst setzt den Kasten: Maß, Grund, Rand und den Vorgabetext. In der HTML-
// Ausgabe liegt darüber eine Schreibfläche, die die Laufzeit bedient; auf
// Papier steht der Vorgabetext im Kasten. Der Aufruf trägt alles, was ein
// PDF-Formularfeld später bräuchte (Name, Vorgabe, Maß, Schrift): kann Typst
// einmal Formulare, wandert das Feld in den Papierzweig, und kein Deck ändert
// sich.
//
// Das Markdown ist absichtlich winzig und steht zweimal: hier für Papier, in
// der Laufzeit (`tbMarkdown`) für den Browser. Wer eine Regel ändert, ändert
// beide. Nichts davon geht durch `eval`.

#import "internal.typ": (ergaenzung-stand, ganze-schriften, ist-html, name-of, nackt, track,
                        umgebungs-block)
#import "notes.typ": loesung-merken
#import "surface.typ": flaechen-eintragen
#import "zustand.typ": theme-state

// ── Markdown für Papier ─────────────────────────────────────────────────────

// Fett und kursiv, einzeln oder zusammen. Sterne gelten überall, Unterstriche
// nur an Wortgrenzen: `dateiname_mit_strich` bleibt, wie er dasteht.
#let md-muster = regex(
  "\\*\\*\\*(\\S|\\S.*?\\S)\\*\\*\\*"
  + "|\\*\\*(\\S|\\S.*?\\S)\\*\\*"
  + "|\\*(\\S|\\S.*?\\S)\\*"
  + "|\\b__(\\S|\\S.*?\\S)__\\b"
  + "|\\b_(\\S|\\S.*?\\S)_\\b")

// Ein `\*` meint den Stern selbst. Vor der Suche gegen ein Zeichen aus dem
// privaten Bereich getauscht, danach zurück.
#let md-flucht = (("\\*", "\u{E000}", "*"), ("\\_", "\u{E001}", "_"))

// Die Zeile entlang in einer Schleife, nur nach innen eine Stufe tiefer: ein
// Text aus einem Stück mit gut siebzig Hervorhebungen brach sonst an Typsts
// Grenze für verschachtelte Aufrufe ab, und mit ihm das ganze PDF.
#let md-zeile(s) = {
  let glatt(s) = {
    for (_, platz, zeichen) in md-flucht { s = s.replace(platz, zeichen) }
    // Ein Umbruch vor einem zu langen Wort (`woerter-brechen`).
    text(s.replace("\u{E002}", "\n"))
  }
  let raus = ()
  while true {
    let m = s.match(md-muster)
    if m == none { break }
    if m.start > 0 { raus.push(glatt(s.slice(0, m.start))) }
    let i = m.captures.position(c => c != none)
    let innen = md-zeile(m.captures.at(i))
    raus.push(if i == 0 { strong(emph(innen)) }
      else if i == 1 or i == 3 { strong(innen) }
      else { emph(innen) })
    s = s.slice(m.end)
  }
  raus.push(glatt(s))
  raus.join()
}

#let md-inline(s) = {
  for (folge, platz, _) in md-flucht { s = s.replace(folge, platz) }
  md-zeile(s)
}

/// Ein Wort, das breiter ist als die Zeile, bricht der Browser, wo sie endet
/// (`overflow-wrap`). Typst ließe es hinauslaufen, und der Kasten schnitte es
/// ab: eine lange Adresse fehlte im PDF zur Hälfte.
///
/// Wie dort beginnt so ein Wort eine neue Zeile, und wo es an einem Bindestrich
/// ohnehin bricht, zählt jedes Stück für sich. `groesse` und `fett` sind die der
/// Zeile, in der es steht: eine Überschrift ist breiter als der Text darunter.
///
/// Muss in einem `context` stehen.
#let woerter-brechen(zeile, breite, groesse, fett: false) = {
  if breite == none { return zeile }
  let fett = fett or zeile.contains("**") or zeile.contains("__")
  let kern(s) = s.trim(regex("[*_]+"))
  let zu-breit(s) = {
    // Kein Zeichen ist breiter als 1.3em; fast jedes Wort ist damit erledigt.
    if s.len() * 1.3 * groesse <= breite { return false }
    let probe = text(size: groesse, kern(s))
    measure(if fett { strong(probe) } else { probe }).width > breite
  }
  let raus = ""
  for m in zeile.matches(regex("\\s+|\\S+")) {
    let wort = m.text
    if wort.trim() == "" or not zu-breit(wort) { raus += wort; continue }
    let neu = ""
    for stueck in wort.matches(regex("[^-]*-+|[^-]+")) {
      let s = stueck.text
      if not zu-breit(s) { neu += s; continue }
      if neu != "" { neu += "\u{E002}" } else if raus.trim() != "" { raus += "\u{E002}" }
      // Sterne und Unterstriche bleiben beisammen, sie gehören dem Markdown. Ein
      // Unterstrich mitten im Wort ist keines und darf brechen wie jedes Zeichen.
      let zeichen = s.replace(regex("([\\p{L}\\p{N}])_([\\p{L}\\p{N}])"),
        m => m.captures.join("\u{E001}")).clusters()
      for (i, c) in zeichen.enumerate() {
        if i > 0 and c not in "*_" and zeichen.at(i - 1) not in "*_\\" { neu += "\u{200B}" }
        neu += c
      }
    }
    raus += neu
  }
  raus
}

/// Überschriften, Listen, Absätze. Jede Zeile bleibt eine Zeile: wer
/// mitschreibt, meint mit der Eingabetaste einen Umbruch.
///
/// Keine `heading`-Elemente: die landeten im Verzeichnis des Decks und
/// bekämen die Überschriftenregeln der Vorlage.
///
/// `wie-browser: true` setzt jede Zeile so hoch wie der Browser, mit dessen
/// Abständen: Wo Striche auf dem Text liegen, muss das eingekreiste Wort unter
/// seinem Kreis stehen. Ohne Striche ist der Satz luftiger und bleibt, wie er
/// immer war.
///
/// Mit `breite` und `groesse`, dem Maß der Zeile und dem der Schrift, brechen
/// auch zu lange Wörter, und die Spalte der Zahlen wächst mit („10.“). Das misst
/// und braucht einen `context`; ohne die beiden bleibt es beim alten Satz.
#let md-satz(quelle, wie-browser: false, breite: none, groesse: none) = {
  let zeilen = quelle.replace("\r", "").replace("\t", "    ").split("\n")
  let inline(s, ab: 0pt, mal: 1, fett: false) = md-inline(
    if breite == none { s } else { woerter-brechen(s, breite - ab, groesse * mal, fett: fett) })
  // Die Marke eines Listenpunkts, die Breite ihrer Spalte und der Rest.
  let punktzeile(punkt) = {
    let tiefe = calc.min(3, calc.quo(punkt.captures.at(0).len(), 2))
    let marke = if punkt.captures.at(1).len() > 1 { punkt.captures.at(1) } else { "•" }
    let spalte = if breite == none { 1.3em } else {
      calc.max(1.3 * groesse, measure(text(size: groesse, marke)).width + 0.25 * groesse)
    }
    (tiefe, marke, spalte, inline(punkt.captures.at(2),
      ab: if breite == none { 0pt } else { tiefe * 1.2 * groesse + spalte }))
  }
  if wie-browser {
    // Die Zahlen stehen im Stilblatt: Zeilenhöhe 1.35, Überschriften mit 0.4em
    // darüber und 0.2em darunter in *ihrer* Größe, Leerzeile 0.5em. Die beiden
    // Kanten teilen 1.35em um die Grundlinie. Fest und nicht aus den Maßen der
    // Schrift: über 13 Themes gemessen höchstens 2,0pt neben dem Browser, aus
    // den Maßen gerechnet bis 3,0pt.
    set text(top-edge: 0.992em, bottom-edge: -0.358em, hyphenate: false)
    set par(leading: 0em, spacing: 0em, justify: false,
            first-line-indent: 0pt, hanging-indent: 0pt)
    let zeilenblock = block.with(..nackt, above: 0pt, below: 0pt, width: 100%)
    for (i, zeile) in zeilen.enumerate() {
      let kopf = zeile.match(regex("^(#{1,3})\\s+(.*)$"))
      let punkt = zeile.match(regex("^( *)([-*+]|[0-9]{1,3}[.)])\\s+(.*)$"))
      if zeile.trim() == "" {
        zeilenblock(height: 0.5em)
      } else if kopf != none {
        let g = (1.4, 1.2, 1.05).at(kopf.captures.at(0).len() - 1)
        // Als Abstand und nicht als Einzug: zwischen zwei Überschriften gilt
        // auch im Browser nur der größere.
        zeilenblock(above: if i == 0 { 0pt } else { g * 0.4em }, below: g * 0.2em,
          text(size: g * 1em, weight: "bold",
               inline(kopf.captures.at(1), mal: g, fett: true)))
      } else if punkt != none {
        let (tiefe, marke, spalte, rest) = punktzeile(punkt)
        zeilenblock(inset: (left: tiefe * 1.2em),
          grid(columns: (spalte, 1fr), column-gutter: 0pt, row-gutter: 0pt,
            inset: 0pt, stroke: none, fill: none, marke, rest))
      } else {
        zeilenblock(inline(zeile.trim(at: start)))
      }
    }
    return
  }
  set par(leading: 0.5em, spacing: 0.5em, justify: false)
  set block(spacing: 0.6em)
  for zeile in zeilen {
    let kopf = zeile.match(regex("^(#{1,3})\\s+(.*)$"))
    let punkt = zeile.match(regex("^( *)([-*+]|[0-9]{1,3}[.)])\\s+(.*)$"))
    if zeile.trim() == "" {
      block(..nackt, height: 0.45em)
    } else if kopf != none {
      let g = (1.4, 1.2, 1.05).at(kopf.captures.at(0).len() - 1)
      block(..nackt, above: 0.85em, below: 0.6em,
        text(size: g * 1em, weight: "bold",
             inline(kopf.captures.at(1), mal: g, fett: true)))
    } else if punkt != none {
      let (tiefe, marke, spalte, rest) = punktzeile(punkt)
      block(..nackt, width: 100%, inset: (left: tiefe * 1.2em),
        grid(columns: (spalte, 1fr), column-gutter: 0pt, inset: 0pt, stroke: none,
          marke, rest))
    } else {
      block(..nackt, width: 100%, inline(zeile.trim(at: start)))
    }
  }
}

// So weit verkleinert Papier einen Text, der nicht in seinen Kasten passt, in
// denselben Stufen wie der Knopf im Vortrag. Der Browser rollt dort.
#let tb-stufen = 6

/// Der Text der Klasse in seinem Kasten.
///
/// `groesse` ist die Größe, in der er im Vortrag stand. Passt er so nicht,
/// wird er in Stufen kleiner; passt er auch dann nicht, endet er mit „…“, und
/// die Marke sagt den Restseiten, dass der ganze Text dorthin gehört.
///
/// Muss in einem `context` stehen, gemessen wird im `layout` darin.
#let tb-eingepasst(name, quelle, groesse, rand) = layout(raum => {
  let satz(q, stufe) = {
    let g = groesse * calc.pow(1.1, -stufe)
    set text(size: g)
    md-satz(q, wie-browser: true, breite: raum.width, groesse: g)
  }
  // Bis in den unteren Einzug hinein: dort zeigt auch der Browser den Text
  // noch, ohne dass jemand rollen muss.
  let passt(q, stufe) = (measure(block(..nackt, width: raum.width, satz(q, stufe)))
    .height <= raum.height + rand)
  let stufe = range(tb-stufen + 1).find(i => passt(quelle, i))
  [#metadata((name: name, lang: stufe == none)) <typstage-textfeld>]
  if stufe != none { satz(quelle, stufe) } else {
    let zeichen = quelle.clusters()
    let kurz(n) = zeichen.slice(0, n).join(default: "").trim(at: end) + " …"
    let von = 0
    let bis = zeichen.len()
    while bis - von > 1 {
      let mitte = calc.quo(von + bis, 2)
      if passt(kurz(mitte), tb-stufen) { von = mitte } else { bis = mitte }
    }
    satz(kurz(von), tb-stufen)
  }
})

// ── Schrift und Farbe für den Browser ───────────────────────────────────────

// `text.font` ist mal eine Zeichenkette, mal eine Liste, und ein Eintrag der
// Liste mal ein Wörterbuch (`(name: .., covers: ..)`), siehe
// `ganze-schriften`. Der Browser bekommt die Namen als Stapel; gemalt wird mit
// dem, was auf dem Rechner installiert ist.
#let schriftstapel(f) = {
  let namen = ganze-schriften(f)
  // Typsts eingebaute Schriften sind selten installiert. Dann soll wenigstens
  // die Art stimmen.
  let erste = lower(namen.first(default: ""))
  let art = if "mono" in erste or "courier" in erste { "monospace" }
    else if (("serif" in erste and "sans" not in erste)
             or "computer modern" in erste) { "serif" }
    else { "sans-serif" }
  (namen.map(n => "\"" + n.replace("\"", "") + "\"") + (art,)).join(",")
}

/// Die Schriftstärke für den Browser als Zahl, oder `none` bei der gewöhnlichen.
/// Ein Theme darf seinen Rumpf kräftiger setzen (`klar` nimmt 500); ohne die
/// Angabe stünde das Feld im Browser dünner und schmaler als auf Papier.
#let gewicht-zahl(w) = {
  let zahl = if type(w) == int { w } else {
    (thin: 100, extralight: 200, light: 300, regular: 400, medium: 500,
     semibold: 600, bold: 700, extrabold: 800, black: 900).at(w)
  }
  if zahl == 400 { none } else { zahl }
}

// ── Das Feld ────────────────────────────────────────────────────────────────

/// A text box to write into during the talk, with simple Markdown.
///
/// In the browser a click on the box (or Enter once it has the focus) opens it
/// for writing; Esc, Cmd/Ctrl+Enter, the "done" button or a click outside leave
/// it again and show the text set. While it is open, no key reaches the
/// presentation. The text is kept in the browser's `localStorage` under the
/// file's path and `name`, travels to the speaker view and back, and survives
/// slide changes and reloads.
///
/// The Markdown understood: `#`, `##`, `###` headings, `**bold**`,
/// `*italic*`, `-` and `1.` lists (two spaces per level). Everything else stays
/// the text it is; nothing typed is ever read as HTML.
///
/// On paper the box carries `default`, set with the same rules. With the
/// `annotations` of a class it carries what the class wrote; text that is too
/// long for the box is set smaller, and what still does not fit stands in full
/// behind the last slide.
///
/// - `name` identifies the text. Two boxes with the same name show the same
///   text. A string or a label.
/// - `default` is the text to start from: a string, or a raw block for several
///   lines. "Clear" in the box returns to it.
/// - `solution` is what the speaker view shows for this box and nobody else
///   sees, content such as `[- vertex \ - $S(-3|-4)$]`. See `solution()`.
/// - `height` may also be a fraction such as `1fr`, for the rest of the slide.
/// - `size` is the text size, `auto` the running one.
/// - `font` is the face, `auto` the running one. `alt-font` names a second
///   one; the box then offers a button to switch between the two. The browser
///   uses the fonts installed on the computer that shows the talk.
///
/// Labelled `<ts-textbox>`; `show <ts-textbox>: set block(..)` reaches the
/// surface.
#let textbox(
  name,
  default: "",
  solution: none,
  width: 100%,
  height: 160pt,
  size: auto,
  font: auto,
  alt-font: none,
  color: auto,
  fill: auto,
  stroke: auto,
  radius: 6pt,
  inset: 10pt,
  at: "1-",
  enter: "fade",
) = {
  let name = name-of(name)
  assert(name != "", message: "typstage: textbox() needs a name that is not empty.")
  let default = if type(default) == content and default.func() == raw {
    default.text
  } else { default }
  assert(type(default) == str, message:
    "typstage: textbox(default: …) is a string or a raw block, not "
    + str(type(default)) + ". Markdown is text: write \"- one\\n- two\" or "
    + "```md …```.")
  assert(size == auto or type(size) == length, message:
    "typstage: textbox(size: …) is a length or auto.")
  assert(type(inset) == length, message:
    "typstage: textbox(inset: …) is one length for all four sides.")
  assert(alt-font == none or type(alt-font) in (str, array, dictionary), message:
    "typstage: textbox(alt-font: …) is a font name or none.")

  let loesung = loesung-merken(solution, zu: name, wer: "textbox(solution: …)")

  let feld(hoehe, breite) = context {
    // Im `context` und nicht davor: So bleibt das Feld ein einziges Element,
    // und eine Rasterzelle oder ein `1fr` rechnet wie ohne Lösung.
    loesung
    flaechen-eintragen(name, "textbox")
    let t = theme-state.get()
    let groesse = (if size == auto { text.size } else { size }).to-absolute()
    let rand = inset.to-absolute()
    let schrift = if font == auto { text.font } else { font }
    let farbe = if color == auto { text.fill } else { color }
    let grund = if fill == auto { t.surface } else { fill }
    let linie = if stroke == auto { 0.7pt + t.border } else { stroke }
    // Wie bei `card`: Grund, Rand und Rundung reisen durch eine `set`-Regel,
    // damit `show <ts-textbox>: set block(..)` sie erreicht, und innen steht
    // wieder, was das Dokument gesetzt hatte -- sonst zöge sich der Rand des
    // Kastens um jede Zeile darin.
    let aussen = umgebungs-block()
    let kasten(innen) = {
      set block(fill: grund, stroke: linie, radius: radius)
      [#block(width: breite, height: hoehe, inset: 0pt, clip: true, {
        set block(fill: aussen.fill, stroke: aussen.stroke,
                  radius: aussen.radius)
        innen
      }) <ts-textbox>]
    }
    let rumpf = context if ist-html() {
      kasten([])
    } else {
      kasten(block(..nackt, width: 100%, height: 100%, inset: rand, {
        set align(top + start)
        let stand = ergaenzung-stand.get()
        let texte = if stand != none { stand.texte }
        if texte == none {
          set text(size: groesse, font: schrift)
          set text(fill: farbe)
          md-satz(default)
        } else {
          // Auch ein Feld, in das niemand geschrieben hat, steht jetzt wie im
          // Browser: gezeichnet wurde womöglich auf den Vorgabetext.
          let e = texte.at(name, default: (:))
          if e.at("weg", default: false) == true { e = (:) }
          let t = e.at("t", default: none)
          let zweite = alt-font != none and e.at("f", default: 0) in (1, true)
          let stufe = e.at("z", default: 0)
          let stufe = if type(stufe) == int { calc.clamp(stufe, -6, 10) } else { 0 }
          set text(font: ganze-schriften(if zweite { alt-font } else { schrift }), fill: farbe)
          tb-eingepasst(name, if t == none { default } else { t },
                        groesse * calc.pow(1.1, stufe), rand)
        }
      }))
    }
    let hex = if type(farbe) == std.color { farbe.to-hex() } else { none }
    track("textbox", rumpf, at: at, extra: (
      "tb-name": name,
      "tb-default": default,
      "tb-size": calc.round(groesse.pt(), digits: 2),
      "tb-inset": calc.round(rand.pt(), digits: 2),
      "tb-font": schriftstapel(schrift),
      "tb-alt": if alt-font == none { none } else { schriftstapel(alt-font) },
      "tb-weight": gewicht-zahl(text.weight),
      "tb-color": hex,
      "tb-radius": calc.round(radius.to-absolute().pt(), digits: 2),
      enter: enter,
    ))
  }

  if type(height) == fraction {
    // Der Anteil wird erst vom Elternblock verteilt; `layout` darin liest ab,
    // was daraus geworden ist, und der Kasten bekommt eine feste Höhe.
    // Die Breite trägt schon der Block; ein Prozentwert zählte sonst zweimal.
    block(width: width, height: height, layout(r => feld(r.height, 100%)))
  } else {
    feld(height, width)
  }
}

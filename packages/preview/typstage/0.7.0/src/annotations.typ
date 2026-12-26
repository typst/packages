// Was während des Vortrags dazukam, auf Papier: Striche und Texte einer Klasse.
//
// Dazu die Folienschlüssel. An ihnen hängt jeder Strich, und sie müssen den
// nächsten Bau des Decks überstehen: eine eingefügte Folie darf nicht alles
// dahinter um eins verschieben. Gerechnet werden sie nur hier; der Browser
// liest sie aus `data-schluessel` und rechnet nie selbst.

#import "internal.typ": (im-dokument, nackt, papier-schritt, papier-zahlen,
                         plain-text, step-cursor)
#import "config.typ": doc-word
#import "themes.typ": font-args
#import "palettes.typ": contrast

// ── Folienschlüssel ─────────────────────────────────────────────────────────

// Alle Zeichen einer Formel hintereinander, ohne Rücksicht auf ihren Satz:
// `x^2` gibt "x2". Für den Schlüssel genügt das, gelesen wird er von niemandem.
// Bewusst nicht `plain-text`: das macht daraus "x²" und wird für die Notizen
// weiter verfeinert, und jede solche Verfeinerung änderte hier Schlüssel, an
// denen schon Striche hängen.
#let blaetter(c) = {
  if type(c) == str { c }
  else if type(c) == symbol { str(c) }
  else if type(c) == array { c.map(blaetter).sum(default: "") }
  else if type(c) == content {
    c.fields().pairs()
      .filter(((k, _)) => k not in ("label", "lang", "numbering", "supplement",
                                    "alt", "number-align"))
      .map(((_, v)) => blaetter(v)).sum(default: "")
  } else { "" }
}

/// Der Text eines Titels samt seinen Formeln, nur für den Schlüssel.
#let titeltext(c) = {
  if c == none { "" }
  else if type(c) != content { plain-text(c) }
  else if c.func() == math.equation { blaetter(c.body) }
  else if c.has("children") { c.children.map(titeltext).sum(default: "") }
  else if c.func() not in (text, raw) and c.has("body") { titeltext(c.body) }
  else if c.has("child") { titeltext(c.child) }
  else { plain-text(c) }
}

// Höchstens 80 Grapheme, und höchstens 180 Einheiten in UTF-16: die Laufzeit
// nimmt Schlüssel bis 200 an, und ein Emoji aus sieben Zeichen zählt hier als
// eins.
#let schluessel-kuerzen(s) = {
  let raus = ""
  let einheiten = 0
  for (i, g) in s.clusters().enumerate() {
    einheiten += g.codepoints().map(c => if c.to-unicode() > 0xFFFF { 2 } else { 1 }).sum()
    if i >= 80 or einheiten > 180 { break }
    raus += g
  }
  raus
}

// Was `key:` nehmen darf. Ein Label geht wie überall, wo das Paket einen Namen
// nimmt; danach ist es eine Zeichenkette. Der *Typ* sagt später die Herkunft:
// ein `label` stammt von der Überschrift, eine Zeichenkette aus `key:`.
#let key-pruefen(key, wo) = {
  if key == none { return none }
  let key = if type(key) == label { str(key) } else { key }
  assert(type(key) == str, message:
    "typstage: " + wo + "(key: ..) is a name for the slide, a string or a label, "
    + "not " + str(type(key)) + ".")
  let key = key.normalize(form: "nfc")
  assert(key.trim() == key and key != "" and key.codepoints().len() <= 90
         and key.match(regex("\p{Cc}")) == none, message:
    "typstage: " + wo + "(key: ..) wants 1 to 90 characters on one line, without "
    + "spaces around them. Not " + repr(key))
  key
}

/// Ein Schlüssel je Eintrag in `all`, in dessen Reihenfolge.
///
/// `t:` die Titelfolie, `a:<Titel>` ein Abschnitt, `f:<Titel>` eine Folie,
/// `#<Name>` wo die Überschrift ein Label oder die Folie ein `key:` trägt. Was
/// schon vergeben ist, bekommt `~2`, `~3` und so fort. Die Titelfolie trägt
/// ihren Text nicht: es gibt eine, und ein Tippfehler im Titel des Decks soll
/// ihre Striche nicht verwaisen lassen.
///
/// Eine reine Rechnung, ohne eine Lesung: sie steht vor jedem Layout fest.
#let folien-schluessel(all) = {
  // Die ausdrücklichen zuerst, damit keine Zählung ihnen einen wegnimmt.
  let belegt = (:)
  for s in all {
    let key = s.at("key", default: none)
    if type(key) != str { continue }
    assert("#" + key not in belegt, message:
      "typstage: two slides carry key: " + repr(key)
      + ". A key names one slide.")
    belegt.insert("#" + key, true)
  }
  let raus = ()
  for s in all {
    let key = s.at("key", default: none)
    if type(key) == str { raus.push("#" + key); continue }
    let grund = if key != none { "#" + str(key) } else if s.kind == "title" { "t:" } else {
      (if s.kind == "section" { "a:" } else { "f:" }) + schluessel-kuerzen(
        titeltext(s.at("title", default: none)).normalize(form: "nfc")
          .replace(regex("[\s\p{Cc}]+"), " ").trim())
    }
    let n = 1
    let k = grund
    while k in belegt { n += 1; k = grund + "~" + str(n) }
    belegt.insert(k, true)
    raus.push(k)
  }
  raus
}

// ── Lesen ───────────────────────────────────────────────────────────────────

/// Prüft das Argument `annotations:` und die Eingabe `typstage-annotations-until`
/// und gibt deren Wert zurück. Läuft in jeder Ausgabe, auch in der HTML, die
/// Ergänzungen sonst nicht ansieht: ein falscher Typ soll sich beim Schreiben
/// des Decks melden und nicht erst nach der Stunde.
#let annotations-pruefen(annotations) = {
  assert(type(annotations) in (type(none), dictionary, bytes, path, function), message:
    "typstage: annotations takes the class document as a dictionary, as bytes, "
    + "as path(\"7a.json\") or as a function p => json(p), which reads the file "
    + "named by --input typstage-annotations=. Not "
    + (if type(annotations) == str {
         "a string: a package cannot open a file by its name"
       } else { str(type(annotations)) }) + ".")
  let bis-wohin = sys.inputs.at("typstage-annotations-until", default: "shown")
  assert(bis-wohin in ("shown", "all"), message:
    "typstage: --input typstage-annotations-until= is \"shown\", up to the last "
    + "slide the class saw, or \"all\", not " + repr(bis-wohin))
  bis-wohin
}

// Was im Dokument steht, muss gelesen werden können. Ein kaputter Strich wird
// nicht übergangen: er fehlte im PDF, ohne dass es jemand merkt.
#let ergaenzungen-pruefen(erg) = {
  let faul(was) = panic("typstage: the annotations cannot be read: " + was + ".")
  if type(erg) != dictionary or erg.at("art", default: none) != "typstage-klasse" {
    faul("this is not a class document written by typstage (\"art\" is missing or different)")
  }
  // `null` heißt: nicht da.
  let erg = erg.pairs().filter(((_, wert)) => wert != none).to-dict()
  let v = erg.at("v", default: none)
  if type(v) == int and v > 1 {
    faul("they were written by a newer typstage, format " + str(v)
         + ". This version reads format 1")
  }
  if v != 1 { faul("\"v\" has to be 1, not " + repr(v)) }
  for (feld, typ) in (striche: array, texte: dictionary, folien: dictionary,
                      luecken: dictionary, tafeln: dictionary, sammlungen: dictionary,
                      geloescht: array, verdraengt: array, format: array) {
    if feld in erg and type(erg.at(feld)) != typ {
      faul("\"" + feld + "\" is not " + (if typ == array { "a list" } else { "an object" }))
    }
  }
  // Eine Million Punkte ist hundertmal eine Folie; weit darüber bricht Typst
  // beim Setzen ab und sagt nicht, woran.
  let zahl(x) = type(x) in (int, float) and calc.abs(x) <= 1e6
  if "format" in erg and not (erg.format.len() == 2
      and erg.format.all(x => zahl(x) and x > 0)) {
    faul("\"format\" has to be a width and a height in points")
  }
  for s in erg.at("striche", default: ()) {
    let gut = (type(s) == dictionary
      and type(s.at("i", default: "")) == str
      and type(s.at("an", default: none)) == str and ":" in s.an
      and type(s.at("p", default: none)) == array
      and s.p.len() >= 2 and calc.even(s.p.len()) and s.p.all(zahl)
      and type(s.at("f", default: none)) == str
      and s.f.match(regex("^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$")) != none
      and zahl(s.at("w", default: 1)) and s.at("w", default: 1) > 0)
    let k = if gut { s.at("k", default: (0, 0, 1, 1)) }
    let ab = if gut { s.at("ab", default: ()) }
    if (not gut or type(k) != array or k.len() != 4 or not k.all(zahl)
        or k.at(2) <= 0 or k.at(3) <= 0
        or type(ab) != array or not ab.all(n => type(n) == int and n > 0 and 2 * n < s.p.len())
        or not zahl(s.at("m", default: 0)) or not zahl(s.at("r", default: 0))) {
      faul("the stroke " + repr(if type(s) == dictionary { s.at("i", default: none) })
           + " is broken")
    }
  }
  for (name, e) in erg.at("texte", default: (:)) {
    if type(e) != dictionary or type(e.at("t", default: none)) not in (type(none), str) {
      faul("the text " + repr(name) + " is broken")
    }
  }
  for (name, e) in erg.at("luecken", default: (:)) {
    if (type(e) != dictionary or type(e.at("t", default: none)) not in (type(none), str)
        or type(e.at("auf", default: none)) not in (type(none), bool)) {
      faul("the gap " + repr(name) + " is broken")
    }
  }
  for (name, e) in erg.at("tafeln", default: (:)) {
    if (type(e) != dictionary or type(e.at("nach", default: none)) not in (type(none), str)
        or type(e.at("nr", default: 0)) not in (int, float)
        or type(e.at("grund", default: "leer")) != str) {
      faul("the board " + repr(name) + " is broken")
    }
  }
  for (name, s) in erg.at("sammlungen", default: (:)) {
    let oder-nichts(d, feld, ..arten) = type(d.at(feld, default: none)) in (type(none), ..arten.pos())
    let gut = (type(s) == dictionary and oder-nichts(s, "eintraege", dictionary)
      and oder-nichts(s, "ansicht", dictionary) and oder-nichts(s, "gezeigt", bool)
      and oder-nichts(s, "heute", int))
    if gut and s.at("ansicht", default: none) != none {
      let a = s.ansicht
      gut = oder-nichts(a, "bis", int) and oder-nichts(a, "prozent", bool) and oder-nichts(a, "gerade", bool)
    }
    if gut and s.at("eintraege", default: none) != none {
      gut = s.eintraege.values().all(e => type(e) == dictionary
        and oder-nichts(e, "roh", dictionary) and oder-nichts(e, "nr", int, float)
        and oder-nichts(e, "g", str) and oder-nichts(e, "st", str) and oder-nichts(e, "weg", bool)
        and (e.at("roh", default: none) == none
             or e.roh.values().all(v => type(v) in (type(none), str))))
    }
    if not gut { faul("the values of the collection " + repr(name) + " are broken") }
  }
  for e in erg.at("verdraengt", default: ()) {
    if (type(e) != dictionary or type(e.at("name", default: "")) != str
        or type(e.at("zeit", default: "")) != str) {
      faul("a text in \"verdraengt\" is broken")
    }
  }
  erg
}

/// Das Dokument der Klasse, oder `none`. Die Eingabe geht vor dem Argument.
///
/// Nur auf Papier gerufen: im Browser stehen Striche und Texte in seiner
/// eigenen Ablage, und eine zweite Quelle machte jede Klasse zur letzten.
#let ergaenzungen-lesen(annotations) = {
  let roh = sys.inputs.at("typstage-annotations", default: none)
  let erg = if roh != none {
    assert(roh.trim() != "", message:
      "typstage: --input typstage-annotations= is empty. It takes the class "
      + "document itself or the name of its file.")
    if roh.trim(regex("[\s\u{FEFF}]")).starts-with("{") {
      json(bytes(roh.trim(regex("[\s\u{FEFF}]"))))
    } else {
      assert(type(annotations) == function, message:
        "typstage: --input typstage-annotations=" + roh + " names a file, and only "
        + "the deck can open one. Give presentation() the line "
        + "annotations: p => json(p), or hand over the contents instead: "
        + "--input typstage-annotations=\"$(cat " + roh + ")\"")
      annotations(roh)
    }
  } else if type(annotations) == function { none } else { annotations }
  if erg == none { return none }
  ergaenzungen-pruefen(if type(erg) in (bytes, path) { json(erg) } else { erg })
}

/// Wie viele Einträge von `all` gesetzt werden: bis zur letzten gezeigten
/// Folie. Fehlt die Angabe, oder gibt es die Folie nicht mehr, alle.
#let bis-folie(erg, schluessel, bis-wohin) = {
  let i = if erg != none and bis-wohin != "all" {
    schluessel.position(k => k == erg.at("bis", default: none))
  }
  if i == none { schluessel.len() } else { i + 1 }
}

// ── Striche ─────────────────────────────────────────────────────────────────

// Alle Striche, die noch gelten, in Zeichenreihenfolge.
#let gueltige-striche(erg) = {
  let weg = (:)
  for i in erg.at("geloescht", default: ()) { if type(i) == str { weg.insert(i, true) } }
  erg.at("striche", default: ()).filter(s => str(s.at("i", default: "")) not in weg)
}

// Der Träger eines Strichs: die Art vor dem ersten Doppelpunkt, der Name
// dahinter. Im Namen darf wieder einer stehen, `folie:f:Aufgabe` hat zwei.
#let traeger(an) = {
  let i = an.position(":")
  (art: an.slice(0, i), name: an.slice(i + 1))
}

/// Der Stand für `ergaenzung-stand`: was Textfelder, Lücken und Flächen auf
/// Papier an ihrem Ort nachschlagen.
#let ergaenzung-stand-von(erg) = {
  let striche = (:)
  for s in gueltige-striche(erg) {
    let wo = traeger(s.an)
    if wo.art == "flaeche" {
      striche.insert(wo.name, striche.at(wo.name, default: ()) + (s,))
    }
  }
  (texte: erg.at("texte", default: (:)), luecken: erg.at("luecken", default: (:)),
   striche: striche, sammlungen: erg.at("sammlungen", default: (:)))
}

/// Striche auf einer Fläche von der Größe der Folie, linke obere Ecke im
/// Ursprung.
///
/// Gezeichnet wurde in `format`, der Bühne von damals. Hat das Deck heute ein
/// anderes Maß, werden die Striche eingepasst und nicht verzerrt.
///
/// Der Textmarker (`m: 1`) liegt unter den Stiften und mischt sich mit der Folie:
/// auf hellem `grund` malnehmend, auf dunklem aufhellend mit abgedunkelter Farbe,
/// nach derselben Rechnung wie im Browser. Typst mischt nicht selbst, übernimmt
/// es aber aus einem SVG. Alle Marker stehen in einer Gruppe, sonst dunkelten sie
/// einander nach.
#let striche-satz(striche, format, geo, grund: white) = pdf.artifact(context {
  let breit = geo.width.to-absolute()
  let hoch = geo.height.to-absolute()
  let (w0, h0) = if format == none { (breit, hoch) } else { format.map(x => x * 1pt) }
  let f = calc.min(breit / w0, hoch / h0)
  let dx = (breit - w0 * f) / 2
  let dy = (hoch - h0 * f) / 2
  let hell = contrast(grund, rgb("#1c1d20")) >= contrast(grund, white)
  let marker = ()
  let stifte = for s in striche {
    // `k` ist der Ausschnitt, den die Kamera beim Zeichnen zeigte, in
    // Bruchteilen der Bühne. Auf Papier steht die ganze Folie, also zurück.
    let (kx, ky, kb, kh) = s.at("k", default: (0, 0, 1, 1))
    let x = 0
    let y = 0
    // Vor jedem Punkt aus `ab` ging der Radierer hindurch.
    let ab = s.at("ab", default: ())
    let stuecke = ((),)
    for i in range(0, s.p.len(), step: 2) {
      x += s.p.at(i)
      y += s.p.at(i + 1)
      if calc.quo(i, 2) in ab { stuecke.push(()) }
      stuecke.last().push((dx + (kx * w0 + x * 0.1pt * kb) * f,
                           dy + (ky * h0 + y * 0.1pt * kh) * f))
    }
    let dick = s.at("w", default: 3.2) * 1pt * kb * f
    let farbe = rgb(s.f)
    if s.at("m", default: 0) == 1 { marker.push((farbe, dick, stuecke)); continue }
    // Nur der Strich, ohne Saum darunter: Zu sehen ist er durch seine Farbe,
    // auf Papier wie auf der Bühne.
    for punkte in stuecke { place(top + left, if punkte.len() == 1 {
      // Ein Tupfer: ein i-Punkt, ein Malpunkt.
      move(dx: punkte.first().first() - dick / 2, dy: punkte.first().last() - dick / 2,
           circle(radius: dick / 2, inset: 0pt, outset: 0pt, fill: farbe, stroke: none))
    } else {
      curve(fill: none, stroke: (paint: farbe, thickness: dick, cap: "round",
                                 join: "round", dash: none),
            curve.move(punkte.first()), ..punkte.slice(1).map(q => curve.line(q)))
    }) }
  }
  if marker.len() > 0 {
    // Das Bild ist genau so groß wie die Marker und zählt ab seiner Ecke: `str`
    // schreibt vor negative Zahlen „−“ (U+2212), das liest kein SVG.
    let rand = calc.max(..marker.map(m => m.at(1))) / 2 + 0.5pt
    let alle = marker.map(m => m.at(2).join()).join()
    let (xs, ys) = (alle.map(p => p.at(0)), alle.map(p => p.at(1)))
    let (x0, y0) = (calc.min(..xs) - rand, calc.min(..ys) - rand)
    let (b, h) = (calc.max(..xs) + rand - x0, calc.max(..ys) + rand - y0)
    let z(l) = str(calc.round(l.pt(), digits: 2))
    let wege = marker.map(((farbe, dick, stuecke)) => {
      let farbe = if hell { farbe } else {
        rgb(..farbe.components(alpha: false).map(x => x * 34%))
      }
      ("<path stroke='" + farbe.to-hex() + "' stroke-width='" + z(dick) + "' d='"
        + stuecke.map(t => "M" + (if t.len() == 1 { t + t } else { t })
            .map(p => z(p.at(0) - x0) + "," + z(p.at(1) - y0)).join(" L")).join(" ")
        + "'/>")
    })
    place(top + left, dx: x0, dy: y0, image(bytes(
      "<svg xmlns='http://www.w3.org/2000/svg' width='" + z(b) + "' height='" + z(h)
      + "' viewBox='0 0 " + z(b) + " " + z(h) + "'><g style='mix-blend-mode:"
      + (if hell { "multiply" } else { "screen" })
      + "' fill='none' stroke-linecap='round' stroke-linejoin='round'>" + wege.join()
      + "</g></svg>"), format: "svg", width: b, height: h))
  }
  stifte
})

/// Wie weit Striche von der Ecke ihres Trägers nach rechts und unten reichen.
#let striche-ausmass(striche) = {
  let (w, h) = (1, 1)
  for s in striche {
    let rand = s.at("w", default: 3.2) / 2
    let (x, y) = (0, 0)
    for i in range(0, s.p.len(), step: 2) {
      x += s.p.at(i) * 0.1
      y += s.p.at(i + 1) * 0.1
      w = calc.max(w, x + rand)
      h = calc.max(h, y + rand)
    }
  }
  (w * 1pt, h * 1pt)
}

/// Was auf der Folie mit diesem Schlüssel gezeichnet wurde, oder `none`.
#let striche-auf(erg, schluessel, geo, grund: white) = {
  if erg == none { return none }
  let hier = gueltige-striche(erg).filter(s => s.an == "folie:" + schluessel)
  if hier.len() > 0 { striche-satz(hier, erg.at("format", default: none), geo, grund: grund) }
}

// ── Was keinen Platz mehr hat ───────────────────────────────────────────────

/// Die Folien hinter der letzten gezeigten, verborgen gesetzt.
///
/// Sie kommen nicht aufs Papier, aber das Deck braucht sie: ein `@gl` auf einer
/// gezeigten Folie darf auf eine Gleichung zeigen, die erst danach kommt, ein
/// Eintrag von `contents()` sucht dort sein Ziel, und ein Textfeld auf ihnen
/// ist nicht verwaist, nur noch nicht dran. `hide` nimmt Tinte und Text; im
/// PDF steht von ihnen nichts.
///
/// `vorweg(i)` stellt die Zähler und den Stand des Decks auf die Folie `i`.
#let folien-dahinter(all, bis, geo, style, thema, vorweg) = {
  for i in range(bis, all.len()) {
    let s = all.at(i)
    place(top + left, block(..nackt, width: geo.width, height: geo.height, {
      vorweg(i)
      [#metadata(i + 1) <typstage-slide-target-dahinter>]
      papier-schritt.update(none)
      let t = thema(s)
      set text(..font-args(t.font), size: t.size * geo.scale, fill: t.ink)
      set heading(bookmarked: false, outlined: false)
      set figure(outlined: false)
      for teil in ("bleed", "body") {
        let inhalt = s.at(teil, default: none)
        if inhalt != none {
          hide(block(..nackt, width: geo.width, height: geo.height, style(inhalt)))
        }
      }
      // Die Schrittzahl, wie `slide-body` sie auf Papier ablegt: eine Folie, die
      // mit `info().step.total` rechnet, bekommt auch hier die richtige.
      context {
        let n = calc.max(1, step-cursor.get().first())
        papier-zahlen.update(d => d + ((str(i + 1)): n))
      }
    }))
  }
}

// Die Namen aller Flächen und Lücken des Decks, auch der Folien hinter `bis`.
#let flaechen-da() = {
  let da = (:)
  for m in query(im-dokument(<typstage-flaeche-hier>)) { da.insert(m.value, true) }
  da
}

// Titel und Nummer einer Folie, die es nicht mehr gibt, aus dem Dokument. Ohne
// Eintrag dort bleibt der Name im Schlüssel. Eine Fläche oder Lücke ohne eigenen
// Namen heißt nach ihrer Folie: `f:Aufgabe/l2` gibt „Aufgabe, Lücke 2“.
#let frueher(erg, t) = {
  let m = t.name.match(regex("^([taf]:.*|#.+)/([la])([0-9]+)$"))
  if t.art == "flaeche" and m != none {
    let (folie, art, nr) = m.captures
    let f = frueher(erg, (art: "folie", name: folie))
    f.titel = [#f.titel, #doc-word(if art == "l" { "gap" } else { "ink-area" }) #nr]
    return f
  }
  let e = erg.at("folien", default: (:)).at(t.name, default: none)
  let titel = if type(e) == dictionary { e.at("titel", default: "") } else { "" }
  if type(titel) != str or titel == "" {
    titel = t.name.replace(regex("^([taf]:|#)"), "")
  }
  let nr = if type(e) == dictionary { e.at("nr", default: none) }
  (titel: titel, nr: if type(nr) == int { nr })
}

/// Eine Seite je Träger, den es im Deck nicht mehr gibt: seine Striche auf
/// leerem Grund, mit einer Zeile darüber, woher sie kommen.
///
/// Jede so groß wie eine Folie, damit sie im Handzettel als Kachel steht wie
/// eine. Striche auf einer Folie hinter `bis` sind nicht verwaist, ihre Folie
/// ist nur nicht dabei; sie fehlen hier. Dasselbe gilt für eine Fläche dort und
/// für eine Tafel, die zu einer solchen Folie gehört.
///
/// `tafel(kennung, eintrag)` setzt das Raster einer Tafel und kommt aus
/// `surface.typ`. Muss in einem `context` hinter allen Folien stehen.
#let rest-bilder(erg, schluessel, geo, t, tafel: (..) => none) = {
  let verwaist = (:)
  let da = flaechen-da()
  let tafeln = erg.at("tafeln", default: (:))
  for s in gueltige-striche(erg) {
    let wo = traeger(s.an)
    if wo.art == "folie" and wo.name in schluessel { continue }
    if wo.art == "flaeche" and wo.name in da { continue }
    if wo.art == "tafel" {
      let e = tafeln.at(wo.name, default: (:))
      if e.at("weg", default: false) == true or e.at("nach", default: none) in schluessel { continue }
    }
    verwaist.insert(s.an, verwaist.at(s.an, default: ()) + (s,))
  }
  let k = geo.scale
  let kopf = 38pt * k
  let f = 1 - 46pt * k / geo.height.to-absolute()
  verwaist.pairs().map(((an, striche)) => {
    let wo = traeger(an)
    let eintrag = tafeln.at(wo.name, default: (:))
    let alt = if wo.art != "tafel" { frueher(erg, wo) } else {
      let nach = eintrag.at("nach", default: none)
      let f = if nach != none { frueher(erg, (art: "folie", name: nach)) }
              else { (titel: "", nr: none) }
      f.titel = if f.titel == "" { doc-word("board") } else { [#f.titel, #doc-word("board")] }
      f
    }
    block(..nackt, width: geo.width, height: geo.height, {
      set text(..font-args(t.font), size: 13pt * k, fill: t.muted)
      place(top + left, rect(width: 100%, height: 100%, inset: 0pt, outset: 0pt,
                             fill: t.paper, stroke: none))
      place(top + left, block(..nackt, width: 100%, height: kopf, inset: (x: 24pt * k),
        align(start + horizon, [
          #doc-word("annotations-orphans")#if alt.titel != "" [ · #text(fill: t.ink, alt.titel)]#if (
            alt.nr != none) [ (#doc-word("annotations-was")(alt.nr))]
        ])))
      // Eine Fläche hat ihr eigenes Maß, und das steht nicht im Dokument: Ihre
      // Zeichnung steht oben links, so groß wie sie war, und nur wenn sie nicht
      // hinpasst, kleiner.
      if wo.art == "flaeche" {
        let (w, h) = striche-ausmass(striche)
        let g = calc.min(1, (geo.width.to-absolute() - 48pt * k) / w,
                         (geo.height.to-absolute() - kopf - 12pt * k) / h)
        place(top + left, dx: 24pt * k, dy: kopf, striche-satz(
          striche.map(s => s + (k: (0, 0, 1, 1))), (w / 1pt, h / 1pt),
          (width: w * g, height: h * g), grund: t.paper))
      } else {
      // Der Rand sagt, wo die alte Folie aufhörte: ohne ihn wäre ein Strich
      // unten rechts nicht zuzuordnen.
      place(top + left, dx: geo.width * (1 - f) / 2, dy: kopf,
        scale(f * 100%, origin: top + left,
          block(..nackt, width: geo.width, height: geo.height,
                stroke: 0.6pt + t.border,
                if wo.art == "tafel" { tafel(wo.name, eintrag) } +
                striche-satz(striche, erg.at("format", default: none), geo, grund: t.paper))))
      }
    })
  })
}

/// Die Texte ohne Feld, die beim Vereinigen verdrängten und die, die nicht in
/// ihren Kasten passten, untereinander. `none`, wenn es keine gibt.
///
/// Muss in einem `context` hinter allen Folien stehen: welche Felder es gibt,
/// sagen erst sie. `satz(quelle, breite)` setzt das Markdown eines Feldes und
/// kommt aus `textbox.typ`, `tabellen` ist die Liste aus `rest-sammlungen`.
#let rest-texte(erg, geo, t, satz, tabellen: ()) = {
  // Je Name, ob der Text in keinem Kasten Platz fand. Die Felder auf den Folien
  // hinter `bis` stehen verborgen dahinter: ihr Text ist nicht verwaist, aber
  // die Klasse hat ihn nicht gesehen, und er gehört auf keine Seite.
  let namen = (:)
  let lang = (:)
  let gezeigt = (:)
  let ab = query(im-dokument(<typstage-slide-target-dahinter>))
  let felder = std.selector(<typstage-textfeld>)
  let vorn = if ab.len() == 0 { felder } else { felder.before(ab.first().location()) }
  for m in query(im-dokument(felder)) { namen.insert(m.value.name, true) }
  for m in query(im-dokument(vorn)) {
    gezeigt.insert(m.value.name, true)
    if m.value.lang { lang.insert(m.value.name, true) }
  }
  let k = geo.scale
  let stueck(titel, quelle) = block(..nackt, width: 100%, above: 1.6em, below: 0pt, {
    block(..nackt, above: 0pt, below: 0.7em, text(fill: t.muted, titel))
    layout(raum => satz(quelle, raum.width))
  })
  let voll(q) = type(q) == str and q.trim() != ""
  let ohne = erg.at("texte", default: (:)).pairs().filter(((name, e)) =>
    name not in namen and e.at("weg", default: false) != true
    and voll(e.at("t", default: none)))
  let alte = erg.at("verdraengt", default: ()).filter(e =>
    type(e) == dictionary and voll(e.at("t", default: none))
    // Verdrängte Werte zeigt nur das Pult: Dem Text sieht niemand mehr an, ob die
    // Klasse sie sehen durfte.
    and e.at("art", default: "") != "werte"
    and (e.at("name", default: "") in gezeigt or e.at("name", default: "") not in namen))
  let ganze = erg.at("texte", default: (:)).pairs()
    .filter(((name, e)) => name in lang and voll(e.at("t", default: none)))
  let da = flaechen-da()
  let luecken = erg.at("luecken", default: (:)).pairs().filter(((name, e)) =>
    name not in da and e.at("weg", default: false) != true
    and voll(e.at("t", default: none)))
  if ohne.len() + alte.len() + ganze.len() + luecken.len() + tabellen.len() == 0 { return none }
  {
    set text(..font-args(t.font), size: 13pt * k, fill: t.ink)
    set align(top + start)
    for (name, e) in ganze {
      stueck([#text(fill: t.ink, name) · #doc-word("annotations-full")], e.t)
    }
    for (name, e) in ohne {
      stueck([#doc-word("annotations-orphans") · #text(fill: t.ink, name)], e.t)
    }
    for (name, e) in luecken {
      let titel = frueher(erg, (art: "flaeche", name: name)).titel
      stueck([#doc-word("annotations-orphans") · #text(fill: t.ink, titel)], e.t)
    }
    for (name, tabelle) in tabellen {
      block(..nackt, width: 100%, above: 1.6em, below: 0pt, {
        block(..nackt, above: 0pt, below: 0.7em, text(fill: t.muted,
          [#doc-word("annotations-orphans") · #text(fill: t.ink, name)]))
        tabelle
      })
    }
    for e in alte {
      let zeit = str(e.at("zeit", default: "")).match(
        regex("^([0-9]{4}-[0-9]{2}-[0-9]{2})T([0-9]{2}:[0-9]{2})"))
      stueck([#doc-word("annotations-orphans") · #text(fill: t.ink,
                str(e.at("name", default: ""))) · #doc-word("annotations-replaced")#if (
                zeit != none) [, #zeit.captures.join(" ")]], e.t)
    }
  }
}

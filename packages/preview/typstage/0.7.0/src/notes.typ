// Notiz und Lösung: was nur die Lehrkraft sieht.
//
// Beides ist Inhalt wie jeder andere und reist als HTML neben der Folie, in
// einem `<template>`, das kein Browser zeichnet. Das Format ist die Absprache
// mit der Laufzeit; wer hier ein Attribut umbenennt, ändert beide Seiten:
//
//   <template class="ts-note">…</template>
//   <template class="ts-solution" data-for="slide|<Feldname>">…</template>
//
// Darin steht `/ 3: …` als `<div class="ts-nz" data-at="3">` und
// `/ Wort: …` als `<div class="ts-nz" data-wort="Wort">`. Was HTML nicht setzen
// kann, kommt als Bild in `<div class="ts-bild">`.

#import "config.typ": doc-word
#import "internal.typ": (bleed-tief, bridge-jobs, hat-pause, im-dokument,
                         im-fit, kamera-liste, leerer-titel, max-step, offenes-ende,
                         plain-text, privat-ab, privat-meldung, sprites,
                         step-cursor)

// ── Für wen gebaut wird ─────────────────────────────────────────────────────

#let audience-eingabe = sys.inputs.at("typstage-audience", default: none)

/// `none`, `"students"` oder `"teacher"`.
///
/// `true` gilt als `students`: Wer nur „ohne meine Notizen“ meint, soll nicht
/// an einem Wort scheitern, und die vorsichtige Lesart ist die, die weglässt.
#let audience = if audience-eingabe == "true" { "students" } else { audience-eingabe }

/// Ein vertippter Wert darf nicht still „alles drin“ heißen: Die Datei ginge
/// mit Notizen und Lösungen an die Klasse.
#let audience-pruefen() = assert(audience in (none, "students", "teacher"), message:
  "typstage: --input typstage-audience= is \"students\" (no notes, no "
  + "solutions) or \"teacher\" (the handout with solutions), not "
  + repr(audience-eingabe) + ". Without it the HTML carries both for the "
  + "speaker view, and the handout the notes.")

/// Stehen Notizen und Lösungen überhaupt in dieser Ausgabe?
#let mit-privatem = audience != "students"

// ── Was hineindarf ──────────────────────────────────────────────────────────

/// Kommt irgendwo in `c` etwas vor, auf das `trifft` zutrifft? Der tiefe Gang
/// von `bleed-tief`, auch durch Zellen und Begriffe.
#let tief(c, trifft) = {
  if type(c) == array { return c.any(e => tief(e, trifft)) }
  if type(c) != content { return false }
  trifft(c) or c.fields().values().any(v => tief(v, trifft))
}

/// Steckt in einem Inhalt etwas, das erst beim Setzen entsteht?
///
/// Karten und Kästen sind selbst ein `context`, lesen aber nur das Theme. Sie
/// tragen die Marke `typstage-kasten-still`, wenn auch in ihnen nichts liest,
/// und zählen dann nicht.
#let undurchsichtig(c) = tief(c, x => (repr(x.func()) in ("context", "layout")
  and x.at("label", default: none) != <typstage-kasten-still>))

#let fussnoten-meldung(wer) = (
  "typstage: a footnote cannot stand in " + wer + ". The slide collects the "
  + "footnotes that belong to it and prints them at its foot, so the text "
  + "would appear in front of the class. Write it into the text instead.")

/// Prüft den Inhalt beim Aufruf, solange die Meldung noch auf die Zeile im
/// Deck zeigt. Was ein `context` verbirgt, meldet `privat` beim Setzen.
#let privat-pruefen(body, wer) = {
  assert(type(body) in (content, str), message:
    "typstage: " + wer + " takes content, not " + str(type(body)) + ".")
  assert(not leerer-titel(body), message:
    "typstage: " + wer + " is empty. Write something into it, or leave it out.")
  assert(not tief(body, c => c.func() == footnote), message: fussnoten-meldung(wer))
  assert(not bleed-tief(body), message: privat-meldung("bleed()"))
  assert(not tief(body, hat-pause), message: privat-meldung("pause"))
  assert(not tief(body, c => repr(c.func()) == "state-update"
                             and c.at("key", default: none) == "typstage-solution"),
    message: privat-meldung("solution()"))
  // Eine Lücke meldete sich sonst erst beim Bau der HTML: Im PDF der Folien
  // stehen Notiz und Lösung nirgends.
  assert(not tief(body, c => repr(c.func()) == "counter-update"
                             and c.at("key", default: none) == "typstage-luecke"),
    message: privat-meldung("gap()"))
}

/// Setzt `body` und danach jeden eigenen Zähler, den er weitergestellt hat, auf
/// den Stand davor. Die Aufgabe nach einer Lösung mit `#aufgabe[…]` hieße sonst
/// 3 statt 2, und die Lücke verriete der Klasse, dass da etwas war.
///
/// Welche es sind, sagt der Unterschied zweier Abfragen vom Anfang her. Eine mit
/// `after(davor)` griffe in den ersten Läufen, in denen der Ort noch nicht
/// feststeht, über das halbe Deck und stellte fremde Zähler zurück; `tour` kam
/// damit in fünf Läufen nicht mehr zur Ruhe.
#let zaehler-zurueck(body) = context {
  let davor = here()
  body
  context {
    let schritt = selector(counter("typstage").step().func())
    let alle = query(schritt.before(here()))
    let vorher = query(schritt.before(davor)).len()
    for k in alle.slice(calc.min(vorher, alle.len())).map(s => s.key).filter(k => k != page).dedup() {
      let (alt, neu) = (counter(k).at(davor), counter(k).get())
      // Um den Unterschied zurück und nicht auf den alten Stand: Der hinge an
      // jeder Notiz davor, und ein Deck mit sechs solchen bräuchte sechs Läufe.
      if alt.len() == neu.len() {
        let mehr = neu.zip(alt).map(((n, a)) => n - a)
        counter(k).update((..n) => n.pos().enumerate().map(((i, z)) => calc.max(0, z - mehr.at(i, default: 0))))
      } else { counter(k).update(alt) }
    }
  }
}

/// Setzt privaten Inhalt so, dass nichts davon auf die Folie zurückwirkt.
///
/// `im-fit` trägt dafür einen hohen Stand: Jeder Baustein, der einen Schritt
/// oder einen Platz auf der Folie braucht, liest ihn ohnehin und meldet sich
/// (`fit-pruefen`). Fußnoten fängt die `show`-Regel, auch aus einem `context`;
/// die Abfrage in `folien-notizen` fände sie sonst und stellte sie in den Fuß
/// der Folie. Und gezählt wird hier nichts, sonst hieße Gleichung 2 der Folie
/// im Browser 3; eigene Zähler stellt `zaehler-zurueck` wieder her.
///
/// Eine Quelle steht mit ihrem Schlüssel in Klammern: Als `cite` käme sie in das
/// Literaturverzeichnis, und das ist eine Folie. Ein Verweis auf eine Fußnote
/// der Folie nennt ihre Nummer; Typst machte sonst eine zweite Fußnote daraus.
#let privat(body, wer) = {
  im-fit.update(d => d + privat-ab)
  zaehler-zurueck({
    show cite: it => [\[#str(it.key)\]]
    show ref: it => if it.element != none and it.element.func() == footnote {
      super(numbering(it.element.numbering, ..counter(footnote).at(it.element.location())))
    } else { it }
    show footnote: it => panic(fussnoten-meldung(wer))
    set math.equation(numbering: none)
    set figure(numbering: none, outlined: false)
    set heading(numbering: none, outlined: false, bookmarked: false)
    body
  })
  im-fit.update(d => d - privat-ab)
}

// ── Lösungen einer Folie ────────────────────────────────────────────────────

#let solution-state = state("typstage-solution", ())

/// Legt eine Lösung für das Pult ab. Der eine Weg für alles, was `solution:`
/// nimmt: `textbox`, und ebenso Zeichenfläche, Lücke und Tabelle.
///
/// `zu` ist der Name des Feldes oder `none` für die ganze Folie, `wer` der
/// Aufruf für die Meldung. Der Rückgabewert muss gesetzt werden; er zeichnet
/// nichts. `titel` steht im Handzettel statt des Namens, wo das Deck keinen
/// vergeben hat. Dasselbe Paar zählt nur einmal: Ein `build` setzt seinen Inhalt je
/// Stufe, und die Lösung stünde sonst so oft da, wie er Stufen hat.
#let loesung-merken(body, zu: none, wer: "solution()", titel: none) = {
  if body == none { return none }
  privat-pruefen(body, wer)
  assert(zu != "slide", message:
    "typstage: " + wer + " needs another name than \"slide\": that is how the "
    + "speaker view calls the solution of the whole slide.")
  if not mit-privatem { return none }
  let neu = (zu: if zu == none { "slide" } else { zu }, body: body)
  if titel != none { neu.titel = titel }
  solution-state.update(l => if neu in l { l } else { l + (neu,) })
}

// ── Schrittangaben ──────────────────────────────────────────────────────────

/// Die Zahl vor dem Doppelpunkt in `/ 3: …`, sonst `none`.
#let schritt-von(term) = {
  let t = plain-text(term).trim()
  if t.match(regex("^[0-9]{1,4}$")) != none { int(t) }
}

/// Alle Schrittangaben in einem Inhalt.
#let schritte-in(c) = {
  if type(c) == array { return c.map(schritte-in).flatten() }
  if type(c) != content { return () }
  let hier = if c.func() == terms.item {
    let n = schritt-von(c.term)
    if n != none { (n,) } else { () }
  } else { () }
  hier + c.fields().values().map(schritte-in).flatten()
}

/// Meldet eine Schrittangabe, die es auf der Folie nicht gibt.
///
/// Sonst stünde die Zeile im Pult, würde aber nie hervorgehoben, und das fällt
/// erst im Unterricht auf. `gesamt` ist die Schrittzahl der Folie.
#let schritte-pruefen(inhalte, gesamt, wo) = for (body, wer) in inhalte {
  for n in schritte-in(body) {
    assert(n >= 1 and n <= gesamt, message:
      "typstage: " + wer + " names step " + str(n) + " (`/ " + str(n) + ": …`), "
      + "but " + wo + " has " + (if gesamt == 1 { "only one step" }
      else { str(gesamt) + " steps" })
      + ". Count again, or write a word instead of the number.")
  }
}

/// Die Aufträge der Folie, wie sie in die HTML-Ausgabe gehen.
///
/// `ggb-tween` und `dsm-tween` setzen ihren Endwert ab dem Schritt danach noch
/// einmal (`nachher`). Der Auftrag folgt der Bewegung und bringt keinen Schritt
/// mit: Gibt es den Schritt danach nicht, fällt er weg, sonst käme am Ende der
/// Folie ein Klick, bei dem nichts geschieht. Gezählt wird wie in der Laufzeit
/// (`STEPS`). Muss in einem `context` hinter der Folie stehen.
#let bruecken-auftraege() = {
  let alle = bridge-jobs.get()
  if not alle.any(j => "nachher" in j) { return alle }
  let elemente = sprites.get().map(sp => calc.max(
    max-step(sp.at),
    if sp.extra.at("stops", default: none) != none { sp.extra.from + sp.extra.stops - 1 } else { 1 },
    max-step(sp.extra.at("gap-auf", default: none) + "")))
  let fahrten = kamera-liste.get().map(k =>
    max-step(k.at) + if offenes-ende(k.at) { 0 } else { 1 })
  let letzter = calc.max(1, ..elemente, ..fahrten,
    ..alle.filter(j => "nachher" not in j).map(j => max-step(j.at)))
  alle.filter(j => "nachher" not in j or max-step(j.at) <= letzter)
    .map(j => { let _ = j.remove("nachher", default: none); j })
}

/// Die Schrittzahl der Folie `nr` in der HTML-Ausgabe: der Zeiger an ihrem
/// Ende und was darüber hinaus einen Schritt nennt. Muss in einem `context`
/// hinter der Folie stehen.
#let folien-schritte(nr) = {
  let ende = query(im-dokument(<typstage-slide-end>)).find(e => e.value == nr)
  let zeiger = if ende == none { 1 } else { step-cursor.at(ende.location()).first() }
  let genannt = (sprites.get() + bruecken-auftraege() + kamera-liste.get())
    .map(e => e.at("at", default: none)).filter(a => type(a) == str).map(max-step)
  calc.max(1, zeiger, ..genannt)
}

// ── Ausgabe als HTML ────────────────────────────────────────────────────────

// So breit darf ein Bild in Notiz oder Lösung werden, das sich nach seinem
// Platz richtet (`width: 100%`, `1fr`). Rund ein Drittel der Folie; das Pult
// skaliert es.
#let bild-breite = 270pt

/// Privater Inhalt als HTML.
///
/// Was HTML setzen kann, bleibt Text, den das Pult umbrechen und vergrößern
/// kann. Was Typst dort nur mit einer Warnung wegließe, wird ein Bild oder gibt
/// seinen Inhalt her. Im `html.frame` darunter gelten die Regeln auch, dort
/// meldet `target()` aber „paged“, und das Element bleibt, wie es ist.
#let als-html(body, wer) = {
  let im-html(neu) = it => context if target() == "html" { neu(it) } else { it }
  let bild(it) = html.elem("div", attrs: (class: "ts-bild"), html.frame(it))
  // Nur so breit wie nötig: `width: 100%` und `1fr` brauchen ein Maß, ein
  // Raster aus zwei Zahlen soll nicht als leere Fläche ankommen.
  let breit(it) = {
    let b = measure(width: bild-breite, it).width
    bild(box(width: if b > 0pt { b } else { bild-breite }, it))
  }
  let inhalt(it) = it.body

  let zeile(e) = {
    let n = schritt-von(e.term)
    let kopf = if n != none { ("data-at": str(n)) } else {
      ("data-wort": plain-text(e.term).trim())
    }
    html.elem("div", attrs: (class: "ts-nz") + kopf, {
      if n == none { html.elem("strong", attrs: (class: "ts-nw"), e.term + [:]); [ ] }
      e.description
    })
  }

  // Bilder stehen auf weißem Grund, auch wenn das Deck weiß auf dunkel setzt.
  set text(fill: black)
  set raw(theme: none)

  show terms: im-html(it => it.children.map(zeile).join())
  show heading: im-html(it => html.elem("p", strong(it.body)))
  show grid: im-html(breit)
  show stack: im-html(breit)
  show rect: im-html(breit)
  show square: im-html(breit)
  show circle: im-html(breit)
  show ellipse: im-html(breit)
  show line: im-html(breit)
  show curve: im-html(bild)
  show polygon: im-html(bild)
  show rotate: im-html(bild)
  show scale: im-html(bild)
  show skew: im-html(bild)
  show layout(_ => none).func(): im-html(breit)
  show align: im-html(inhalt)
  show pad: im-html(inhalt)
  show move: im-html(inhalt)
  show place: im-html(inhalt)
  show columns: im-html(inhalt)
  show hide: im-html(_ => none)
  show repeat: im-html(_ => none)
  show h: im-html(_ => [ ])
  show v: im-html(_ => none)
  show colbreak: im-html(_ => [ ])
  show block: im-html(it => {
    let gefasst = it.fill != none or it.stroke not in (none, (:))
    let breite = it.width
    let anteil = type(breite) == ratio or type(breite) == relative and breite.ratio != 0%
    // Eine feste Höhe und Breite heißt: Darin wird gezeichnet. So kommt eine
    // Zeichnung aus CeTZ an.
    if gefasst { breit(it) }
    else if not anteil and breite != auto and it.height != auto { bild(it) }
    else { it }
  })
  // In der Zeile, also kein Material für die eigene Kachel: ein farbiges
  // Kästchen, ein Zeichen mit fester Größe.
  show box: im-html(it => {
    if it.fill != none or it.stroke not in (none, (:)) or it.height != auto {
      html.elem("span", attrs: (class: "ts-zeichen"), html.frame(it))
    } else { it }
  })
  privat(body, wer)
}

/// Die Vorlagen einer Folie, für die Stelle hinter `.ts-ov`. Muss in einem
/// `context` stehen.
#let vorlagen(note, loesungen) = if mit-privatem {
  if note != none and not leerer-titel(note) {
    html.elem("template", attrs: (class: "ts-note"), als-html(note, "a speaker note"))
  }
  for l in loesungen {
    html.elem("template", attrs: (class: "ts-solution", "data-for": l.zu),
              als-html(l.body, "a solution"))
  }
}

// ── Ausgabe auf Papier ──────────────────────────────────────────────────────

/// Eine Lösung im Handzettel der Lehrkraft, mit einer Zeile, die sagt, wozu
/// sie gehört.
#let loesung-papier(l) = [#block(width: 100%, above: 8pt, inset: (left: 6pt),
    stroke: (left: 1pt + luma(60%)), {
  strong(doc-word("solution") + if l.zu != "slide" { [ · ] + l.at("titel", default: l.zu) })
  parbreak()
  privat(l.body, "a solution")
}) <ts-handout-solution>]

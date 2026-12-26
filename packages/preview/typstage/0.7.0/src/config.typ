// Sizes, colours and the runtime files.
//
// Everything here is data: nothing in this file produces output.

/// Version of the runtime. It goes into the asset file names so a CDN can hold
/// several releases side by side and no browser serves a stale one from cache.
#let runtime-version = "0.7.0"

/// Default slide geometry. 16:9 on an A4-width canvas, so a slide and a
/// handout page carry text at the same physical size. `presentation` takes
/// `width`, `height` and `margin` to override them.
#let slide-width = 841.89pt
#let slide-height = slide-width * 9 / 16
#let slide-margin = 32pt

/// Work out the canvas from what the deck asked for.
///
/// `scale` is the heart of it: everything the theme draws, header height,
/// type sizes and rules, is given in points of the default canvas and multiplied
/// by this. A deck at half the width then looks the same, only smaller,
/// instead of carrying a header built for a canvas twice its size.
///
/// Only the *ratio* really changes the layout, and that is the point: 4:3 is
/// `height: width * 3 / 4`.
///
/// `eigen` ist der Rand, den das Theme mitbringt (`theme(margin: ..)`), oder
/// `none`. Er tritt an die Stelle der Vorgabe und wächst mit `scale`; nennt das
/// Deck selbst einen Rand, gilt allein der.
#let canvas(width: auto, height: auto, margin: auto, eigen: none) = {
  let w = if width == auto { slide-width } else { width }
  let k = w / slide-width
  let margin = if margin != auto or eigen == none { margin } else if type(eigen) != dictionary {
    eigen * k
  } else {
    // Eine Seite, die das Theme nicht nennt, behält die Vorgabe.
    ((rest: slide-margin) + eigen).pairs().map(((s, l)) => (s, l * k)).to-dict()
  }
  (
    width: w,
    height: if height == auto { w * 9 / 16 } else { height },
    margin: if margin == auto { slide-margin * k } else { margin },
    scale: k,
  )
}

/// The four margins of the canvas, individually.
///
/// `margin` may be a length or a dictionary; a theme wants the four values
/// individually and should not have to take it apart every time. The keys are
/// those of `page`: a side, else its axis `x` or `y`, else `rest`.
#let margins(geo) = {
  let m = geo.margin
  if type(m) != dictionary { return (left: m, right: m, top: m, bottom: m) }
  for k in m.keys() {
    assert(k in ("left", "right", "top", "bottom", "x", "y", "rest"), message:
      "typstage: margin has no side \"" + k + "\". It takes left, right, top, "
      + "bottom, x, y and rest.")
  }
  let seite(name, achse) = m.at(name, default: m.at(achse, default: m.at("rest", default: 0pt)))
  (
    left: seite("left", "x"), right: seite("right", "x"),
    top: seite("top", "y"), bottom: seite("bottom", "y"),
  )
}

/// The default palette. Override it by wrapping the presentation in your own
/// document template. See `style` on `presentation`.
#let dark = rgb("#23303f")
#let accent = rgb("#eb5e28")
#let paper = rgb("#fafafa")
#let muted = luma(45%)

/// The two runtime files, read at compile time so there is a single source of
/// truth: whether they are inlined, linked next to the HTML or fetched from a
/// CDN, it is always this text.
///
/// Without its comments and its indentation. Together they make up half of the
/// source, and every deck carries the whole file; the readable version stays in
/// `assets/`.
//
// Nur ganze Kommentarzeilen: `// …` und, im Stilblatt, `/* … */`, das am
// Zeilenanfang beginnt und am Zeilenende aufhört. Was hinter Code steht, bleibt,
// denn ob dort ein Kommentar steht oder ein Stück einer Zeichenkette, sagt erst
// ein Parser. Ein regulärer Ausdruck kennt auch keine Template-Literale: Eine
// Zeile darin, die mit `//` beginnt, fiele mit heraus. `pruefe-kommentare.js`
// zerlegt Quelle und Ausgabe mit einem Parser und wird dann rot.
//
// Mit den Kommentaren geht die Einrückung (rund 60 KB). Für sie gilt dasselbe:
// In einer Zeichenkette oder Vorlage über mehrere Zeilen gehörte sie zum Inhalt.
// Solche gibt es in den Laufzeitdateien nicht, und dieselbe Prüfung hält das fest.
//
// Der Ausdruck für das Stilblatt endet am *ersten* `*/`. Mit `.*?` liefe er
// hinter `/* a */ p{}` bis zum nächsten Kommentarende und nähme die Regel mit.
//
// Die Zeile geht mitsamt ihrem Umbruch, der davor bleibt stehen. Am Einsetzen
// der Semikola ändert das nichts.
#let ohne-kommentare(quelle) = quelle.replace(regex("(?m)^(?:[ \t]*//.*\n|[ \t]+)"), "")
#let ohne-kommentare-css(quelle) = quelle.replace(
  regex("(?m)^(?:[ \t]*/\*[^*]*\*+(?:[^/*][^*]*\*+)*/[ \t]*\n|[ \t]+)"), "")
#let laufzeit-kopf = ("/*! typstage " + runtime-version
  + ", MIT. Commented source: https://github.com/Loewe1000/typstage */")
#let runtime-css = laufzeit-kopf + ohne-kommentare-css(
  read("../assets/typstage-" + runtime-version + ".css"))
#let runtime-js = laufzeit-kopf + ohne-kommentare(
  read("../assets/typstage-" + runtime-version + ".js"))

/// The words that the runtime itself displays: the hint at `s` without
/// a note, the key help at `?`, and the labels of the speaker view.
///
/// They follow `text.lang`, so a German deck shows German words and an
/// English deck shows English ones. Anyone missing a language passes it
/// in via `words:` to `presentation`; English is the fallback.
///
/// `sp` stands for the speaker view. The keys inside it go unchanged
/// into the JSON and are read that way in the runtime code, so they carry
/// no hyphens there.
/// Defaults that become visible on the slide, in the language of the document.
///
/// The runtime has `runtime-words` for that; this here is the counterpart
/// for the Typst side, where `callout` and `embed` each carry a label. They
/// used to be fixed in English, while everything next to them followed
/// `text.lang`.
///
/// `canvas-note` ist die einzige, die etwas mitbekommt: die zwei Maße des
/// Blatts, in Folien gerechnet. Deshalb steht dort eine Funktion und kein
/// fertiger Satz -- die Zahlen stehen in jeder Sprache woanders. Für die drei
/// Sprachen, die von rechts lesen, gibt es sie nicht; dort greift der
/// englische Rückfall, wie bei jedem fehlenden Schlüssel.
#let doc-words = (
  de: (note: [Merke], solution: [Lösung], teacher-copy: [Lehrkraft], embedded: [Eingebetteter Inhalt],
       back-to-contents: [Zurück zum Verzeichnis],
       canvas-note: (b, h) => [Blatt #b × #h Folien, im Vortrag geschwenkt],
       annotations-orphans: [Nicht zugeordnet],
       annotations-was: nr => [war Folie #nr],
       annotations-full: [vollständiger Text],
       annotations-replaced: [ältere Fassung],
       board: [Tafel], gap: [Lücke], ink-area: [Schreibfläche],
       group-n: "Gruppe {}", older-n: "+ {} ältere", n-of: "{} von {}", value-one: "1 Wert", entered: "eingetragen",
       values-n: "{} Werte", hidden-n: "{} ausgeblendet", sum: [Summe], axis-in: [in]),
  en: (note: [Note], solution: [Solution], teacher-copy: [Teacher], embedded: [Embedded content],
       back-to-contents: [Back to contents],
       canvas-note: (b, h) => [canvas #b × #h slides, panned in the talk],
       annotations-orphans: [Unassigned],
       annotations-was: nr => [was slide #nr],
       annotations-full: [full text],
       annotations-replaced: [earlier version],
       board: [Board], gap: [Gap], ink-area: [Drawing area],
       group-n: "Group {}", older-n: "+ {} earlier", n-of: "{} of {}", value-one: "1 value", entered: "entered",
       values-n: "{} values", hidden-n: "{} left out", sum: [Sum], axis-in: [in]),
  fr: (note: [À retenir], solution: [Solution], teacher-copy: [Enseignant], embedded: [Contenu intégré],
       back-to-contents: [Retour au sommaire],
       canvas-note: (b, h) => [toile #b × #h diapositives, parcourue pendant l'exposé],
       annotations-orphans: [Non attribué],
       annotations-was: nr => [était la diapo #nr],
       annotations-full: [texte intégral],
       annotations-replaced: [version antérieure],
       board: [Tableau], gap: [Trou], ink-area: [Zone de dessin],
       group-n: "Groupe {}", older-n: "+ {} plus anciennes", n-of: "{} sur {}", value-one: "1 valeur", entered: "saisi",
       values-n: "{} valeurs", hidden-n: "{} écarté(s)", sum: [Somme], axis-in: [en]),
  // Three languages that read from the right, so a deck in one of them does
  // not carry an English tab on its callout while everything else mirrors.
  ar: (note: [ملاحظة], embedded: [محتوى مضمّن],
       back-to-contents: [العودة إلى المحتويات]),
  fa: (note: [توجه], embedded: [محتوای جاسازی‌شده],
       back-to-contents: [بازگشت به فهرست]),
  he: (note: [הערה], embedded: [תוכן מוטבע],
       back-to-contents: [חזרה לתוכן העניינים]),
)

/// Fetch one such default. Only callable in context, because `text.lang` is
/// only settled there.
#let doc-word(key) = {
  let l = doc-words.at(text.lang, default: doc-words.en)
  l.at(key, default: doc-words.en.at(key))
}

#let runtime-words(lang) = {
  let listen = (
    de: (no-note: "keine Notiz",
         help: "← → blättern · 1–9 Uhr · 0 Uhr aus · o Übersicht · f Vollbild · n Sprecheransicht",
         help-speaker: "Blättern: ← →|Folie · ↑ ↓|Notizzeile · Pos1|zum Anfang · Ende|zum Schluss · o|alle Folien § Beamer: b .|schwarz · ⇧B|Tafel · e|einfrieren · n|Vortrag nach vorn § Zeit: 1–9|Minuten als Uhr (oder Lücke) · 0|Uhr aus · t|Klassenuhr · ⇧T|Uhr auf der Folie · ⇧← ⇧→|eine Minute · d|Vortragszeiten · r|Stundenzähler zurück § Zeichnen: m|Stift/Zeiger · ⇧M|Textmarker · c|Farbe · z|Rückgängig · x|Zeichnung leeren § Ansicht: ,|Mehr · ⇧L|hell/dunkel · k|Medienpause · j/l|−/+ 10 s · + −|Notizgröße · ⇧S|Lösung · f|Vollbild · ?|alle Tasten · Esc|schließt",
         textbox: (label: "Textfeld", hint: "Zum Schreiben anklicken", smaller: "Schrift kleiner", bigger: "Schrift größer", font: "Schriftart wechseln", clear: "Leeren", confirm: "Wirklich leeren?", done: "Fertig"),
         sp: (// Das Werteblatt zu Tabelle und Diagramm. `{}` füllt die Laufzeit.
              values: (result: "Ergebnis", end: "Beenden", empty: "Leeren", clearGo: "Leeren, sammeln",
                       askShow: "Es fehlen noch {} Gruppen. Sammeln beenden und Ergebnis zeigen?",
                       askShowOne: "Es fehlt noch eine Gruppe. Sammeln beenden und Ergebnis zeigen?",
                       askEnd: "Sammeln beenden? Wer noch nicht abgegeben hat, muss danach neu scannen.",
                       askAgain: "Alle Gruppen haben schon Werte. Alle leeren und neu sammeln?",
                       askClear: "Alle Werte dieser Sammlung leeren?",
                       askCode: "Neuer Code? Der alte gilt dann nicht mehr.",
                       askFewer: "{} hat schon Werte. Heute ausblenden?", title: "Werte", reveal: "Zeigen", ok: "OK",
                       group: "Gruppe", groupsToday: "Gruppen heute", upTo: "zeige bis Gruppe", exclude: "ausblenden",
                       percent: "Prozent", count: "Anzahl", line: "Gerade", covered: "verdeckt", del: "Löschen",
                       lost: "keine Verbindung", refused: "{} nicht übernommen: {}", notToday: "heute nicht dabei: {}",
                       csv: "Als CSV sichern", clear: "Alle Werte leeren", bringBack: "Zurückholen", of: "{} von {}",
                       missing: "es fehlen {}", tooMany: "{} zu viel", incomplete: "unvollständig",
                       outside: "außerhalb der Achse", notInDeck: "nicht im Deck", atLeast: "mindestens {}",
                       atMost: "höchstens {}", whole: "nur ganze Zahlen", notNumber: "keine Zahl", saved: "Gesichert: {}",
                       full: "höchstens {} Einträge", nr: "Nr", state: "Status", valid: "gültig",
                       excluded: "zählt nicht mit", modValues: "Werte der Klasse", collect: "iPads sammeln",
                       collectOver: "Sammeln ist beendet.", newCode: "Neuer Code",
                       passOn: "Mehr als zwei Gruppen je iPad", otherAddress: "Andere Adresse", ipad: "iPad",
                       ipadOne: "1 iPad da.", ipadMany: "{} iPads da.", nValues: "{} Werte.", release: "iPad freigeben",
                       newExcluded: "neu, zählt nicht mit", wanted: "iPad meldet", take: "Übernehmen",
                       nobody: "Noch kein iPad da. Werte auf Zuruf eintippen?",
                       noNet: "Kein Netz. Werte von Hand eintippen.",
                       moved: "Die Adresse ist neu. QR-Code noch einmal zeigen.",
                       black: "Der Beamer ist schwarz, der QR-Code verdeckt.",
                       frozen: "Der Beamer ist eingefroren. Der QR-Code kommt beim Lösen.",
                       scan: "Scannen und Zahlen eintragen", browser: "oder im Browser:", code: "Code",
                       typeIn: "Eintippen", qrCode: "QR-Code", details: "Details", counts: "zählt mit",
                       stillOpen: "noch offen",
                       sEmpty: "Feld antippen, „iPads sammeln“ oder unter „Details“ eine CSV-Datei lesen.",
                       sNoApp: "Ein Feld antippen und eintippen. iPads gehen nur mit der Typstage-App am Mac.",
                       sQr: "Der QR-Code steht vorn.", sNone: "Noch kein iPad da.",
                       missGroups: "Es fehlen die Gruppen {}.", missOne: "Es fehlt Gruppe {}.",
                       missMany: "{} Gruppen fehlen noch.", sHidden: "Die Klasse sieht noch nichts.",
                       sAll: "Alle Gruppen sind da. „Ergebnis“ zeigt es der Klasse.",
                       sShown: "Die Klasse sieht das Ergebnis.", sAgain: "„iPads sammeln“ verdeckt es wieder.",
                       sVotes: "{} Stimmen.", sVoteOne: "1 Stimme.", groupsIn: "{} von {} Gruppen da",
                       csvRead: "CSV-Datei lesen", csvMore: "Weiter lesen", csvMoreOf: "Weiter lesen: {}", csvEvery: "alle {} s",
                       csvApp: "braucht die Typstage-App am Mac", csvMac: "Datei am Mac wählen",
                       csvRows: "{}: {} Zeilen, zuletzt {}.", csvRow: "{}: 1 Zeile, zuletzt {}.", csvWait: "{}: Wird gelesen.",
                       csvGone: "{}: Die Datei ist gerade nicht da. Die Werte bleiben.",
                       csvLocked: "{}: Die Datei lässt sich nicht lesen. Die Werte bleiben.",
                       csvEmpty: "{}: Die Datei ist leer. Die Werte bleiben.", csvBig: "{}: Größer als 2 MB, nichts Neues gelesen.",
                       csvComma: "{}: Zu viele Spalten. Bei Dezimalkomma mit Semikolon trennen.",
                       csvNone: "{}: Keine Spalte passt. Gesucht: {}.", csvFail: "Die Datei ließ sich nicht öffnen.",
                       csvCleared: "Geleert. Die Datei wird nicht mehr gelesen.",
                       csvAsk: "Die CSV-Datei wird noch gelesen. Beenden und iPads sammeln?", csvUnit: "Achtung: „{}“, nicht in {}.",
                       csvLack: "Es fehlt: {}.", csvBad: "Nicht lesbar: {}, zuerst in Zeile {}.",
                       csvGroup: "Zeile {}: Gruppe „{}“ gibt es nicht.", csvRest: "Es gibt nur {} Gruppen.",
                       csvWide: "Zeile {} hat zu viele Spalten.", csvTwice: "{} steht doppelt da, die letzte gilt.",
                       csvHand: "Von Hand, bleibt: {}.", csvLast: "Die letzten {} von {}.", csvOrder: "Spalten der Reihe nach.",
                       csvByUnit: "Spalten nach der Einheit.", csvCase: "„{}“ gilt als „{}“.", csvBy: "Gruppen nach „{}“.",
                       csvOut: "Passt nicht: {}, zuerst in Zeile {}: {}.", csvUnitLost: "„{}“, nicht in {}. Es fehlen: {}.",
                       csvFull: "Kein Platz mehr, höchstens {} Werte.", csvDay: "am {}", csvNow: "Liest: {}",
                       csvDone: "{}: Wird nicht mehr gelesen. Die Werte bleiben.",
                       csvOther: "Für „{}“ wird noch eine CSV-Datei gelesen. Beenden?",
                       csvKeep: "Die {} Werte aus der vorigen Datei behalten?", csvKeepOne: "Den Wert aus der vorigen Datei behalten?",
                       csvStay: "Behalten", csvReplace: "Ersetzen"),
              // Leiste, Bildzeile und Blätter am Pult. `{}` füllt die Laufzeit.
              pult: (allSlides: "Alle Folien", media: "Medien", film: "Film", sound: "Ton", play: "Abspielen", pause: "Anhalten",
                    field: "Feld", boardPrev: "Vorige Tafel", boardNext: "Nächste Tafel",
                    paper: "Papier", new: "Neu", pen: "Stift", board: "Tafel", black: "Schwarz", more: "Mehr",
                    marker: "Textmarker", eraser: "Radierer", wFine: "fein", wMedium: "mittel", wBroad: "breit",
                    eraseStroke: "Ganzer Strich", eraseSpot: "Nur die Stelle", undo: "Rückgängig", drawSet: "Zeichnen einstellen",
                    gap: "Lücke", clock: "Uhr", slide: "Folie", step: "Schritt", boardOf: "Tafel {} von {}",
                    boardTo: "zu Folie {}", next: "Als Nächstes", draw: "Zeichnen", boards: "Tafeln",
                    gaps: "Lücken einzeln", keys: "Alle Tasten", close: "Schließen", cancel: "Abbrechen",
                    freeze: "Einfrieren", light: "Hell / dunkel", own: "Eigene Farbe …", finger: "Finger malt",
                    wipe: "Zeichnung leeren", showAll: "Alle zeigen", hideAll: "Alle zudecken", boardDrop: "Tafel löschen",
                    askDrop: "Diese Tafel mit allen Strichen löschen?", drop: "Löschen", stop: "Beenden",
                    plusOne: "+1 min", start: "Starten", running: "Stunde läuft seit", goal: "Ziel",
                    reset: "Stunde zurücksetzen oder zurückholen", times: "Vortragszeiten anzeigen", since: "seit {} min",
                    left: "noch {} min", over: "{} min drüber", projector: "Beamer: {}", bmSlide: "diese Folie",
                    bmBoard: "Tafel {}", bmQr: "QR-Code", bmResult: "Ergebnis", bmBlack: "schwarz",
                    bmFrozen: "eingefroren", bmGone: "nicht verbunden", bmMirror: "wird gespiegelt",
                    askText: "Text in diesem Feld leeren?"),
              klasse: (
                       label: "Klasse", ask: "Welche Klasse?", ask-short: "Klasse?", goon: "Blättern geht auch ohne",
                       last: "zuletzt", no-class: "Ohne Klasse", other: "Andere …",
                       new: "Neue Klasse", create: "Anlegen", still: "noch #?", saved: "gesichert",
                       unsaved: "nicht gesichert", conflict: "zwei Stände", noted: "Verstanden",
                       draft: "Zuletzt ohne Klasse", stroke: "1 Strich", strokes: "# Striche", text: "1 Text",
                       texts: "# Texte", to-class: "Zu #", drop: "Verwerfen", confirm: "Wirklich?",
                       new-work: "Seit der Wahl von # kam etwas dazu.", there: "Hier steht schon etwas ohne Klasse.",
                       take: "Neues nach # mitnehmen", take-along: "Neues mitnehmen", only-switch: "Nur wechseln",
                       keep: "Mit dem, was dasteht", empty: "Leer beginnen", cancel: "Abbrechen",
                       aside: "Beim Neubeginn bleibt sie daneben liegen.", fresh: "Neu beginnen",
                       lasting: "Dauerhaft nur mit „Datei sichern“.",
                       elsewhere: "Gesichert in #, weil der Ordner des Decks gesperrt ist.",
                       late: "Etwas gehörte zu einer anderen Klasse und wurde nicht übernommen.",
                       gone: "#: das Vorige ist weggelegt.", undo: "Zurückholen", pdf: "Stunde als PDF",
                       pdf-for: "Stunde als PDF: für welche Klasse?", all: "alle Folien", until: "bis Folie #",
                       until-here: "nur bis hier (#)", working: "PDF …", ready: "PDF fertig", failed: "PDF fehlt", make: "PDF erstellen",
                       setting: "PDF wird gesetzt …", done: "Fertig: #", details: "Einzelheiten",
                       print: "Drucken / als PDF sichern", command: "Datei sichern und Befehl kopieren",
                       copied: "Gesichert und kopiert. Im Terminal einfügen.", onmac: "Bitte am Mac drücken.",
                       reveal: "Im Finder zeigen", reveal-file: "Datei im Finder zeigen", share: "Teilen …",
                       save: "Datei sichern", load: "Datei laden", files-mac: "Sichern und Laden am Mac.",
                       written: "Gesichert: #", loaded: "Geladen.",
                       loaded-draft: "Geladen, ohne Klasse. Es steht oben bereit.", foreign: "Diese Datei gehört zu „#“.",
                       anyway: "Trotzdem laden", has: "# hat hier schon etwas:", replace: "Ersetzen",
                       orphans: "Nicht zugeordnet", was: "Folie „#“", earlier: "Ältere Fassung",
                       assign: "Zur aktuellen Folie", count: "Folie „#“ gibt es jetzt #-mal.",
                       recount: "Liegt das Geschriebene richtig?", look: "Ansehen", yes: "Ja", clear: "# leeren", clear-sure: "# wirklich leeren?",
                       clear-all: "Alles leeren", f-voll: "Speicher voll. Neues ist noch zu sehen, aber nicht gesichert.",
                       f-voll-app: "Kein Platz auf dem Mac. Neues ist noch zu sehen, aber nicht gesichert. Sobald Platz ist, wird gesichert.",
                       f-gesperrt: "Der Browser speichert hier nichts.",
                       f-rechte: "Auf dem Mac lässt sich hier nichts sichern. Neues ist noch zu sehen.",
                       f-konflikt: "Auf einem anderen Gerät geändert. Beide Stände sind gesichert.",
                       f-kaputt: "Die Datei von # lässt sich nicht lesen.",
                       f-neuer: "Die Datei von # stammt aus einer neueren Fassung.",
                       f-name: "Nur Buchstaben, Ziffern, Leerzeichen, . _ -",
                       f-allein: "Keine Verbindung zum Vortragsfenster.", f-zeit: "Das Vortragsfenster antwortet nicht.",
                       f-veraltet: "Inzwischen wurde anderswo gewechselt. Bitte noch einmal.",
                       f-laedt: "Einen Moment, die Klasse wird geladen.",
                       f-druck: "Dieses Fenster kann nicht drucken. Bitte am Mac drücken.",
                       f-gross: "Die Datei ist zu groß.", f-feld: "Auf dieser Folie ist kein Textfeld.",
                       f-pdf: "Das PDF ist nicht entstanden.", f-befehl: "Zu viel für einen Befehl. Bitte drucken.",
                       f-kopie: "Gesichert, aber der Browser lässt nicht kopieren.", f-sonst: "Das ging nicht."),
              clock: "Uhrzeit",
              youtubeLoading: "YouTube wird geladen…",
              youtubeLoad: "YouTube konnte nicht geladen werden (Netzwerk / Einbettungsrechte).",
              youtubeOrigin: "Deck über HTTP(S) öffnen; YouTube benötigt einen Referer.",
              youtubeUnavailable: "Video nicht verfügbar oder Einbettung nicht erlaubt.",
              youtubeBlocked: "Play auf der Bühne anklicken, um die Wiedergabe zu erlauben.",
              note: "Notiz", current: "laufende Folie",
              end: "Ende des Vortrags",
              ahead: "vor Plan", behind: "hinter Plan", onplan: "im Plan",
              penRemove: "Eigene Farbe entfernen", penFaint: "auf dieser Folie kaum zu sehen",
              cOrange: "Orange", cBrown: "Braun", cYellow: "Gelb", cTeal: "Türkis",
              cViolet: "Violett", cPink: "Pink", cGrey: "Grau",
              full: "Vollbild", pinned: "auf der Folie",
              over: "Überzeit",
              sound: "Klang",
              light: "hell", dark: "dunkel",
              split: "Aufteilung Folie und Notiz",
              splitTip: "ziehen: mehr Notiz · Doppelklick setzt zurück",
              pointerNone: "auf dieser Folie gibt es nichts zu zeigen",
              viewTitle: "Ansicht",
              viewClose: "schließen", viewPresets: "Voreinstellungen",
              presetFull: "Voll", presetLesson: "Unterricht",
              presetMinimal: "Schlank",
              modNext: "nächster Schritt",
              modNotes: "Notiz", modElapsed: "verstrichene Zeit",
              modProgress: "Folie und Schritt", modTarget: "Zieldauer",
              modClock: "Klassenuhr", modTools: "Zeichenwerkzeuge",
              modMedia: "Mediensteuerung",
              viewOff: "im Deck abgeschaltet", viewNoNotes: "Deck ohne Notizen",
              viewNotStored: "Einstellungen werden nicht gespeichert",
              viewReset: "Alles zurücksetzen",
              viewResetDone: "Ansicht zurückgesetzt",
              solution: "Lösung",
              onlyHere: "nur hier sichtbar",
              coverAll: "Notiz und Lösung zudecken",
              covered: "Zugedeckt",
              showAgain: "Wieder zeigen",
              noteLarge: "Notiz vergrößern",
              matOpen: "Tabelle und Abbildung vergrößern",
              matClose: "Tippen schließt",
              modSolution: "Lösungsknopf",
              viewNotesAt: "Notiz",
              notesSide: "rechts",
              notesBelow: "unten",
              board: "Tafel", boardNew: "Neu",
              boardCount: "Tafel {} von {}", boardOf: "zu Folie {}",
              boardsMore: "+ {} Tafeln", boardMore: "+ 1 Tafel",
              squares: "Karo", lines: "Linien", dots: "Punkte",
              axes: "Achsen", blank: "Leer", area: "Schreibfläche",
              gap: "Lücke",
              gapCovered: "verdeckt", gapOpen: "aufgedeckt",
              back: "Zurück", forward: "Weiter",
              more: "Mehr",
              bringBack: "Zurückholen",
              beamerLost: "Kein Vortragsfenster · tippen zum Öffnen",
              beamerCut: "Keine Verbindung zum Beamer",
              beamerBlack: "Beamer ist schwarz · tippen zum Zeigen", beamerFrozen: "Beamer eingefroren · tippen zum Lösen")),
    en: (no-note: "no note",
         help: "← → page · 1–9 clock · 0 clock off · o overview · f full screen · n speaker view",
         help-speaker: "Paging: ← →|slide · ↑ ↓|note line · Home|to start · End|to finish · o|all slides § Projector: b .|black · ⇧B|board · e|freeze · n|raise talk § Time: 1–9|minutes as a clock (or gap) · 0|clock off · t|class clock · ⇧T|clock on the slide · ⇧← ⇧→|one minute · d|talk times · r|reset elapsed § Drawing: m|pen/pointer · ⇧M|highlighter · c|colour · z|Undo · x|Clear drawing § View: ,|More · ⇧L|light/dark · k|pause media · j/l|−/+ 10 s · + −|note size · ⇧S|solution · f|full screen · ?|all keys · Esc|closes",
         textbox: (label: "Text box", hint: "Click to write", smaller: "smaller text", bigger: "larger text", font: "change font", clear: "Clear", confirm: "Really clear?", done: "Done"),
         sp: (values: (result: "Result", end: "End", empty: "Clear", clearGo: "Clear, collect",
                       askShow: "{} groups are still missing. Stop collecting and show the result?",
                       askShowOne: "One group is still missing. Stop collecting and show the result?",
                       askEnd: "End collecting? Groups not in yet must scan again.",
                       askAgain: "All groups have values already. Clear them all and collect again?",
                       askClear: "Clear all values of this collection?", askCode: "New code? The old one stops working.",
                       askFewer: "{} already has values. Leave it out today?", title: "Values", reveal: "Show", ok: "OK",
                       group: "Group", groupsToday: "Groups today", upTo: "show up to group", exclude: "leave out",
                       percent: "Percent", count: "Count", line: "Line", covered: "covered", del: "Delete",
                       lost: "no connection", refused: "{} not taken: {}", notToday: "not here today: {}",
                       csv: "Save as CSV", clear: "Clear all values", bringBack: "Bring back", of: "{} of {}",
                       missing: "{} missing", tooMany: "{} too many", incomplete: "incomplete",
                       outside: "outside the axis", notInDeck: "not in the deck", atLeast: "at least {}",
                       atMost: "at most {}", whole: "whole numbers only", notNumber: "not a number", saved: "Saved: {}",
                       full: "at most {} entries", nr: "No.", state: "Status", valid: "valid", excluded: "does not count",
                       modValues: "values of the class", collect: "From iPads", collectOver: "Collecting has ended.",
                       newCode: "New code", passOn: "More than two groups per iPad", otherAddress: "Other address",
                       ipad: "iPad", ipadOne: "1 iPad here.", ipadMany: "{} iPads here.", nValues: "{} values.",
                       release: "Release iPad", newExcluded: "new, does not count", wanted: "iPad reports", take: "Accept",
                       nobody: "No iPad here yet. Type in the values as they are called out?",
                       noNet: "No network. Type in the values by hand.",
                       moved: "The address is new. Show the QR code again.",
                       black: "The projector is black and hides the QR code.",
                       frozen: "The projector is frozen. The QR code appears on release.",
                       scan: "Scan and enter the numbers", browser: "or in the browser:", code: "Code", typeIn: "Type in",
                       qrCode: "QR code", details: "Details", counts: "counts", stillOpen: "still open",
                       sEmpty: "No values yet. Tap a box, use “From iPads” or read a CSV file under “Details”.",
                       sNoApp: "Collecting from iPads needs the Typstage app on the Mac. Tap a box to type.",
                       sQr: "The QR code is up.", sNone: "No iPad here yet.", missGroups: "Groups {} missing.",
                       missOne: "Group {} missing.", missMany: "{} groups missing.",
                       sHidden: "The class sees nothing yet.", sAll: "All groups are in. “Result” shows it to the class.",
                       sShown: "The class sees the result.", sAgain: "“From iPads” covers it again.", sVotes: "{} votes.",
                       sVoteOne: "1 vote.", groupsIn: "{} of {} groups in",
                       csvRead: "Read CSV file", csvMore: "Continue reading", csvMoreOf: "Continue: {}", csvEvery: "every {} s",
                       csvApp: "needs the Typstage app on the Mac", csvMac: "choose the file on the Mac",
                       csvRows: "{}: {} rows, last {}.", csvRow: "{}: 1 row, last {}.", csvWait: "{}: Reading.",
                       csvGone: "{}: The file is not there right now. The values stay.",
                       csvLocked: "{}: The file cannot be read. The values stay.",
                       csvEmpty: "{}: The file is empty. The values stay.", csvBig: "{}: Over 2 MB, nothing new read.",
                       csvComma: "{}: Too many columns. With decimal commas, separate by semicolons.",
                       csvNone: "{}: No column fits. Wanted: {}.", csvFail: "The file could not be opened.",
                       csvCleared: "Cleared. The file is no longer read.",
                       csvAsk: "The CSV file is still being read. Stop and collect from iPads?", csvUnit: "Note: “{}”, not in {}.",
                       csvLack: "Missing: {}.", csvBad: "Not readable: {}, first in row {}.",
                       csvGroup: "Row {}: there is no group “{}”.", csvRest: "There are only {} groups.",
                       csvWide: "Row {} has too many columns.", csvTwice: "{} appears twice, the last one counts.",
                       csvHand: "By hand, stays: {}.", csvLast: "The last {} of {}.", csvOrder: "Columns taken in order.",
                       csvByUnit: "Columns taken by unit.", csvCase: "“{}” is taken as “{}”.", csvBy: "Groups from “{}”.",
                       csvOut: "Does not fit: {}, first in row {}: {}.", csvUnitLost: "“{}”, not in {}. Missing: {}.",
                       csvFull: "No room left, at most {} values.", csvDay: "on {}", csvNow: "Reading: {}",
                       csvDone: "{}: No longer read. The values stay.",
                       csvOther: "A CSV file is still being read for “{}”. Stop?",
                       csvKeep: "Keep the {} values from the previous file?", csvKeepOne: "Keep the value from the previous file?",
                       csvStay: "Keep", csvReplace: "Replace"),
              pult: (allSlides: "All slides", media: "Media", film: "Video", sound: "Sound", play: "Play", pause: "Pause",
                    field: "Box", boardPrev: "Previous board", boardNext: "Next board",
                    paper: "Paper", new: "New", pen: "Pen", board: "Board", black: "Black", more: "More",
                    marker: "Highlighter", eraser: "Eraser", wFine: "fine", wMedium: "medium", wBroad: "broad",
                    eraseStroke: "Whole stroke", eraseSpot: "Only that spot", undo: "Undo", drawSet: "Drawing settings", gap: "Gap",
                    clock: "Clock", slide: "Slide", step: "Step", boardOf: "Board {} of {}", boardTo: "for slide {}",
                    next: "Up next", draw: "Drawing", boards: "Boards", gaps: "Single gaps", keys: "All keys",
                    close: "Close", cancel: "Cancel", freeze: "Freeze", light: "Light / dark", own: "Custom colour …",
                    finger: "Finger draws", wipe: "Clear drawing", showAll: "Reveal all", hideAll: "Cover all",
                    boardDrop: "Delete board", askDrop: "Delete this board with everything on it?", drop: "Delete",
                    stop: "Stop", plusOne: "+1 min", start: "Start", running: "Lesson running for", goal: "Target",
                    reset: "Reset or restore the lesson time", times: "Show timings", since: "{} min in",
                    left: "{} min left", over: "{} min over", projector: "Projector: {}", bmSlide: "this slide",
                    bmBoard: "board {}", bmQr: "QR code", bmResult: "result", bmBlack: "black", bmFrozen: "frozen",
                    bmGone: "not connected", bmMirror: "mirrored", askText: "Clear the text in this box?"),
              klasse: (
                       label: "Class", ask: "Which class?", ask-short: "Class?", goon: "Paging works without",
                       last: "last", no-class: "No class", other: "Other …", new: "New class",
                       create: "Create", still: "still #?", saved: "saved", unsaved: "not saved", conflict: "two versions",
                       noted: "Understood", draft: "Last time without a class", stroke: "1 stroke", strokes: "# strokes",
                       text: "1 text", texts: "# texts", to-class: "To #", drop: "Discard", confirm: "Really?",
                       new-work: "Something was added since you chose #.", there: "There is already work without a class.",
                       take: "Take new work to #", take-along: "Take new work along", only-switch: "Just switch",
                       keep: "Keep what is there", empty: "Start empty", cancel: "Cancel",
                       aside: "Starting anew keeps it alongside.", fresh: "Start anew",
                       lasting: "Permanent only with “Save file”.",
                       elsewhere: "Saved in # because the deck's folder is locked.",
                       late: "Something belonged to another class and was not taken over.",
                       gone: "#: the previous work is set aside.", undo: "Bring back", pdf: "Lesson as PDF",
                       pdf-for: "Lesson as PDF: for which class?", all: "all slides", until: "up to slide #",
                       until-here: "only up to here (#)", working: "PDF …", ready: "PDF ready", failed: "no PDF", make: "Create PDF",
                       setting: "Setting the PDF …", done: "Done: #", details: "Details", print: "Print / save as PDF",
                       command: "Save file and copy command", copied: "Saved and copied. Paste it into the terminal.",
                       onmac: "Please press on the Mac.", reveal: "Show in Finder", reveal-file: "Show file in Finder",
                       share: "Share …", save: "Save file", load: "Load file", files-mac: "Save and load on the Mac.",
                       written: "Saved: #", loaded: "Loaded.",
                       loaded-draft: "Loaded, without a class. It is waiting above.", foreign: "This file belongs to “#”.",
                       anyway: "Load anyway", has: "# already has something here:", replace: "Replace",
                       orphans: "Unassigned", was: "Slide “#”", earlier: "Earlier version", assign: "To current slide",
                       count: "Slide “#” now exists # times.", recount: "Is what was written in the right place?", look: "Look",
                       yes: "Yes", clear: "Clear #", clear-sure: "Really clear #?", clear-all: "Clear everything",
                       f-voll: "Storage full. New work is still visible but not saved.",
                       f-voll-app: "The Mac is full. New work is still visible but not saved. It is saved once there is room.",
                       f-gesperrt: "The browser stores nothing here.",
                       f-rechte: "The Mac cannot save here. New work is still visible.",
                       f-konflikt: "Changed on another device. Both versions are saved.",
                       f-kaputt: "The file of # cannot be read.", f-neuer: "The file of # comes from a newer version.",
                       f-name: "Letters, digits, spaces, . _ - only", f-allein: "No connection to the talk window.",
                       f-zeit: "The talk window does not answer.",
                       f-veraltet: "The class was changed elsewhere. Please try again.",
                       f-laedt: "One moment, the class is loading.",
                       f-druck: "This window cannot print. Please press on the Mac.", f-gross: "The file is too large.",
                       f-feld: "There is no text box on this slide.", f-pdf: "The PDF was not made.",
                       f-befehl: "Too much for a command. Please print.",
                       f-kopie: "Saved, but the browser does not allow copying.", f-sonst: "That did not work."),
              clock: "clock",
              youtubeLoading: "Loading YouTube…",
              youtubeLoad: "YouTube could not load (network / embedding permissions).",
              youtubeOrigin: "Open the deck over HTTP(S); YouTube requires a Referer.",
              youtubeUnavailable: "Video unavailable or embedding not allowed.",
              youtubeBlocked: "Click Play on the stage to allow playback.",
              note: "note", current: "current slide",
              end: "end of talk",
              ahead: "ahead", behind: "behind", onplan: "on plan",
              penRemove: "Remove own colour", penFaint: "hard to see on this slide",
              cOrange: "orange", cBrown: "brown", cYellow: "yellow", cTeal: "turquoise",
              cViolet: "violet", cPink: "pink", cGrey: "grey",
              full: "full", pinned: "pinned",
              over: "over",
              sound: "sound",
              light: "light", dark: "dark",
              split: "slide / note split",
              splitTip: "drag for more note · double-click resets",
              pointerNone: "nothing to point at on this slide",
              viewTitle: "View",
              viewClose: "close", viewPresets: "presets",
              presetFull: "Full", presetLesson: "Lesson",
              presetMinimal: "Minimal",
              modNext: "next step",
              modNotes: "note", modElapsed: "elapsed time",
              modProgress: "slide and step", modTarget: "target duration",
              modClock: "class clock", modTools: "drawing tools",
              modMedia: "media controls",
              viewOff: "switched off in this deck", viewNoNotes: "deck has no notes",
              viewNotStored: "settings are not saved",
              viewReset: "Reset everything",
              viewResetDone: "view reset",
              solution: "Solution",
              onlyHere: "visible only here",
              coverAll: "cover note and solution",
              covered: "Covered",
              showAgain: "Show again",
              noteLarge: "enlarge note",
              matOpen: "enlarge table and figure",
              matClose: "tap to close",
              modSolution: "solution button",
              viewNotesAt: "note",
              notesSide: "right",
              notesBelow: "below",
              board: "Board", boardNew: "New",
              boardCount: "Board {} of {}", boardOf: "for slide {}",
              boardsMore: "+ {} boards", boardMore: "+ 1 board",
              squares: "Squares", lines: "Lines", dots: "Dots",
              axes: "Axes", blank: "Blank", area: "Drawing area",
              gap: "Gap",
              gapCovered: "covered", gapOpen: "revealed",
              back: "Back", forward: "Next",
              more: "More",
              bringBack: "Bring back",
              beamerLost: "No talk window · tap to open",
              beamerCut: "No connection to the projector",
              beamerBlack: "Projector is black · tap to show", beamerFrozen: "Projector frozen · tap to release")),
    fr: (no-note: "aucune note",
         help: "← → naviguer · 1–9 minuterie · 0 arrêter · o aperçu · f plein écran · n vue présentateur",
         help-speaker: "Naviguer: ← →|diapo · ↑ ↓|ligne de note · Origine|au début · Fin|à la fin · o|toutes les diapos § Projecteur: b .|noir · ⇧B|tableau · e|figer · n|ramener l'exposé § Temps: 1–9|minutes en minuterie (ou trou) · 0|arrêter · t|minuterie · ⇧T|minuterie sur la diapo · ⇧← ⇧→|une minute · d|temps de l'exposé · r|remettre à zéro § Dessin: m|stylo/pointeur · ⇧M|surligneur · c|couleur · z|Annuler · x|Effacer le dessin § Vue: ,|Plus · ⇧L|clair/sombre · k|pause média · j/l|−/+ 10 s · + −|taille de la note · ⇧S|corrigé · f|plein écran · ?|toutes les touches · Échap|ferme",
         textbox: (label: "Zone de texte", hint: "Cliquer pour écrire", smaller: "texte plus petit", bigger: "texte plus grand", font: "changer de police", clear: "Effacer", confirm: "Vraiment effacer ?", done: "Terminé"),
         sp: (values: (result: "Résultat", end: "Arrêter", empty: "Effacer", clearGo: "Effacer, collecter",
                       askShow: "Il manque encore {} groupes. Terminer la collecte et montrer le résultat ?",
                       askShowOne: "Il manque encore un groupe. Terminer la collecte et montrer le résultat ?",
                       askEnd: "Arrêter la collecte ? Les groupes manquants devront scanner à nouveau.",
                       askAgain: "Tous les groupes ont déjà des valeurs. Tout effacer et recommencer ?",
                       askClear: "Effacer toutes les valeurs de cette collecte ?",
                       askCode: "Nouveau code ? L’ancien ne marchera plus.",
                       askFewer: "{} a déjà des valeurs. L’écarter pour aujourd’hui ?", title: "Valeurs",
                       reveal: "Montrer", ok: "OK", group: "Groupe", groupsToday: "Groupes aujourd'hui",
                       upTo: "montrer jusqu’au groupe", exclude: "écarter", percent: "Pourcentage", count: "Effectif",
                       line: "Droite", covered: "masqué", del: "Effacer", lost: "pas de connexion",
                       refused: "{} non repris : {}", notToday: "absent aujourd'hui : {}", csv: "Enregistrer en CSV",
                       clear: "Effacer toutes les valeurs", bringBack: "Récupérer", of: "{} sur {}",
                       missing: "il manque {}", tooMany: "{} de trop", incomplete: "incomplet", outside: "hors de l'axe",
                       notInDeck: "absent de la présentation", atLeast: "au moins {}", atMost: "au plus {}",
                       whole: "nombres entiers seulement", notNumber: "pas un nombre", saved: "Enregistré : {}",
                       full: "au plus {} entrées", nr: "N°", state: "État", valid: "valide", excluded: "ne compte pas",
                       modValues: "valeurs de la classe", collect: "Par iPad", collectOver: "La collecte est terminée.",
                       newCode: "Nouveau code", passOn: "Plus de deux groupes par iPad", otherAddress: "Autre adresse",
                       ipad: "iPad", ipadOne: "1 iPad présent.", ipadMany: "{} iPad présents.", nValues: "{} valeurs.",
                       release: "Libérer l’iPad", newExcluded: "nouveau, ne compte pas", wanted: "l’iPad indique", take: "Accepter",
                       nobody: "Pas encore d’iPad. Saisir les valeurs à voix haute ?",
                       noNet: "Pas de réseau. Saisissez les valeurs à la main.",
                       moved: "L’adresse a changé. Affichez encore le code QR.",
                       black: "Le projecteur est noir et cache le code QR.",
                       frozen: "Le projecteur est figé. Le code QR viendra au dégel.",
                       scan: "Scanner et saisir les nombres", browser: "ou dans le navigateur :", code: "Code",
                       typeIn: "Saisir", qrCode: "Code QR", details: "Détails", counts: "compte", stillOpen: "à remplir",
                       sEmpty: "Pas encore de valeurs. Touchez une case, « Par iPad », ou un fichier CSV sous « Détails ».",
                       sNoApp: "La collecte par iPad nécessite l’app Typstage sur le Mac. Touchez une case.",
                       sQr: "Le code QR est affiché.", sNone: "Pas encore d’iPad.",
                       missGroups: "Il manque les groupes {}.", missOne: "Il manque le groupe {}.",
                       missMany: "Il manque {} groupes.", sHidden: "La classe ne voit rien encore.",
                       sAll: "Tous les groupes y sont. « Résultat » le montre à la classe.",
                       sShown: "La classe voit le résultat.", sAgain: "« Par iPad » le cache à nouveau.",
                       sVotes: "{} voix.", sVoteOne: "1 voix.", groupsIn: "{} groupes sur {}",
                       csvRead: "Lire un fichier CSV", csvMore: "Reprendre la lecture", csvMoreOf: "Reprendre : {}", csvEvery: "{}\u{a0}s",
                       csvApp: "nécessite l’app Typstage sur le Mac", csvMac: "choisir le fichier sur le Mac",
                       csvRows: "{} : {} lignes, dernière {}.", csvRow: "{} : 1 ligne, {}.", csvWait: "{} : lecture en cours.",
                       csvGone: "{} : fichier introuvable pour l’instant. Les valeurs restent.",
                       csvLocked: "{} : fichier illisible. Les valeurs restent.",
                       csvEmpty: "{} : le fichier est vide. Les valeurs restent.",
                       csvBig: "{} : plus de 2 Mo, rien de nouveau n’est lu.",
                       csvComma: "{} : trop de colonnes. Virgule décimale ? Séparez par « ; ».",
                       csvNone: "{} : aucune colonne ne convient. Attendu : {}.", csvFail: "Le fichier n’a pas pu être ouvert.",
                       csvCleared: "Effacé. Le fichier n’est plus lu.",
                       csvAsk: "Le fichier CSV est encore lu. Arrêter et collecter par iPad ?",
                       csvUnit: "Attention : « {} », pas en {}.", csvLack: "Il manque : {}.",
                       csvBad: "Illisible : {}, d’abord ligne {}.", csvGroup: "Ligne {} : le groupe « {} » n’existe pas.",
                       csvRest: "Il n’y a que {} groupes.", csvWide: "La ligne {} a trop de colonnes.",
                       csvTwice: "{} est en double, la dernière compte.", csvHand: "À la main, reste : {}.",
                       csvLast: "Les {} dernières sur {}.", csvOrder: "Colonnes prises dans l’ordre.",
                       csvByUnit: "Colonnes prises selon l’unité.", csvCase: "« {} » compte comme « {} ».", csvBy: "Groupes selon « {} ».",
                       csvOut: "Refusé : {}, d’abord ligne {} : {}.", csvUnitLost: "« {} », pas en {}. Manquent : {}.",
                       csvFull: "Plus de place, {} valeurs au plus.", csvDay: "le {}", csvNow: "Lecture : {}",
                       csvDone: "{} : n’est plus lu. Les valeurs restent.",
                       csvOther: "Un fichier CSV est encore lu pour « {} ». Arrêter ?",
                       csvKeep: "Garder les {} valeurs du fichier précédent ?", csvKeepOne: "Garder la valeur du fichier précédent ?",
                       csvStay: "Garder", csvReplace: "Remplacer"),
              pult: (allSlides: "Toutes les diapos", media: "Médias", film: "Vidéo", sound: "Son", play: "Lire", pause: "Pause",
                    field: "Zone", boardPrev: "Tableau précédent",
                    boardNext: "Tableau suivant", paper: "Papier", new: "Ajouter", pen: "Stylo", board: "Tableau",
                    black: "Noir", more: "Plus", marker: "Surligneur", eraser: "Gomme", wFine: "fin",
                    wMedium: "moyen", wBroad: "large", eraseStroke: "Trait entier", eraseSpot: "Seulement l’endroit", undo: "Annuler",
                    drawSet: "Régler le dessin", gap: "Trou", clock: "Minuteur", slide: "Diapo", step: "Étape",
                    boardOf: "Tableau {} sur {}", boardTo: "pour diapo {}", next: "Ensuite", draw: "Dessin",
                    boards: "Tableaux", gaps: "Trous un par un", keys: "Toutes les touches", close: "Fermer",
                    cancel: "Annuler", freeze: "Figer", light: "Clair / sombre", own: "Autre couleur …",
                    finger: "Le doigt dessine", wipe: "Effacer le dessin", showAll: "Tout montrer", hideAll: "Tout cacher",
                    boardDrop: "Supprimer le tableau", askDrop: "Supprimer ce tableau et tous ses traits ?",
                    drop: "Supprimer", stop: "Arrêter", plusOne: "+1 min", start: "Démarrer",
                    running: "Cours commencé il y a", goal: "But", reset: "Remettre la durée à zéro ou la reprendre",
                    times: "Afficher les durées", since: "depuis {} min", left: "reste {} min", over: "{} min de trop",
                    projector: "Projecteur : {}", bmSlide: "cette diapo", bmBoard: "tableau {}", bmQr: "code QR",
                    bmResult: "résultat", bmBlack: "noir", bmFrozen: "figé", bmGone: "non connecté", bmMirror: "recopié",
                    askText: "Vider le texte de ce champ ?"),
              klasse: (
                       label: "Classe", ask: "Quelle classe ?", ask-short: "Classe ?", goon: "On peut avancer sans",
                       last: "dernière", no-class: "Sans classe", other: "Autre …",
                       new: "Nouvelle classe", create: "Créer", still: "toujours # ?", saved: "enregistré",
                       unsaved: "non enregistré", conflict: "deux versions", noted: "Compris",
                       draft: "Dernière fois sans classe", stroke: "1 tracé", strokes: "# tracés", text: "1 texte",
                       texts: "# textes", to-class: "Vers #", drop: "Supprimer", confirm: "Vraiment ?",
                       new-work: "Du nouveau s'est ajouté depuis le choix de #.",
                       there: "Il y a déjà du contenu sans classe.", take: "Emporter le nouveau vers #",
                       take-along: "Emporter le nouveau", only-switch: "Changer seulement", keep: "Garder le contenu",
                       empty: "Commencer à vide", cancel: "Annuler", aside: "Un nouveau départ la conserve à côté.",
                       fresh: "Recommencer", lasting: "Durable seulement avec « Enregistrer le fichier ».",
                       elsewhere: "Enregistré dans #, car le dossier du deck est verrouillé.",
                       late: "Quelque chose appartenait à une autre classe et n'a pas été repris.",
                       gone: "# : le contenu précédent est mis de côté.", undo: "Rétablir", pdf: "Séance en PDF",
                       pdf-for: "Séance en PDF : pour quelle classe ?", all: "toutes les diapos",
                       until: "jusqu'à la diapo #", until-here: "seulement jusqu'ici (#)", working: "PDF …",
                       ready: "PDF prêt", failed: "pas de PDF", make: "Créer le PDF", setting: "Le PDF se compose …", done: "Terminé : #",
                       details: "Détails", print: "Imprimer / enregistrer en PDF",
                       command: "Enregistrer et copier la commande",
                       copied: "Enregistré et copié. À coller dans le terminal.", onmac: "À faire sur le Mac.",
                       reveal: "Afficher dans le Finder", reveal-file: "Afficher le fichier dans le Finder",
                       share: "Partager …", save: "Enregistrer le fichier", load: "Charger un fichier",
                       files-mac: "Enregistrer et charger sur le Mac.", written: "Enregistré : #", loaded: "Chargé.",
                       loaded-draft: "Chargé, sans classe. C'est prêt ci-dessus.",
                       foreign: "Ce fichier appartient à « # ».", anyway: "Charger quand même", has: "# contient déjà :",
                       replace: "Remplacer", orphans: "Non attribué", was: "Diapo « # »",
                       earlier: "Version antérieure", assign: "Vers cette diapo",
                       count: "La diapo « # » existe maintenant # fois.", recount: "Ce qui est écrit est-il au bon endroit ?",
                       look: "Voir", yes: "Oui", clear: "Effacer #", clear-sure: "Vraiment effacer # ?", clear-all: "Tout effacer",
                       f-voll: "Mémoire pleine. Le nouveau reste visible, mais n'est pas enregistré.",
                       f-voll-app: "Le Mac est plein. Le nouveau reste visible, mais n'est pas enregistré. Il le sera dès qu'il y aura de la place.",
                       f-gesperrt: "Le navigateur n'enregistre rien ici.",
                       f-rechte: "Le Mac ne peut rien enregistrer ici. Le nouveau reste visible.",
                       f-konflikt: "Modifié sur un autre appareil. Les deux versions sont enregistrées.",
                       f-kaputt: "Le fichier de # est illisible.",
                       f-neuer: "Le fichier de # vient d'une version plus récente.",
                       f-name: "Lettres, chiffres, espaces, . _ - seulement",
                       f-allein: "Pas de liaison avec la fenêtre de l'exposé.",
                       f-zeit: "La fenêtre de l'exposé ne répond pas.",
                       f-veraltet: "La classe a changé entre-temps. Veuillez réessayer.",
                       f-laedt: "Un instant, la classe se charge.",
                       f-druck: "Cette fenêtre ne peut pas imprimer. À faire sur le Mac.",
                       f-gross: "Le fichier est trop volumineux.",
                       f-feld: "Il n'y a pas de zone de texte sur cette diapo.", f-pdf: "Le PDF n'a pas été créé.",
                       f-befehl: "Trop pour une commande. Veuillez imprimer.",
                       f-kopie: "Enregistré, mais le navigateur refuse la copie.", f-sonst: "Cela n'a pas marché."),
              clock: "heure",
              youtubeLoading: "Chargement de YouTube…",
              youtubeLoad: "Impossible de charger YouTube (réseau / autorisation).",
              youtubeOrigin: "Ouvrir le diaporama en HTTP(S) ; YouTube exige un Referer.",
              youtubeUnavailable: "Vidéo indisponible ou intégration interdite.",
              youtubeBlocked: "Cliquer sur Play sur la scène pour autoriser la lecture.",
              note: "note", current: "diapo en cours",
              end: "fin de l'exposé",
              ahead: "en avance", behind: "en retard", onplan: "dans les temps",
              penRemove: "Retirer cette couleur", penFaint: "à peine visible sur cette diapositive",
              cOrange: "orange", cBrown: "brun", cYellow: "jaune", cTeal: "turquoise",
              cViolet: "violet", cPink: "rose", cGrey: "gris",
              full: "plein écran", pinned: "sur la diapo",
              over: "dépassé",
              sound: "son",
              light: "clair", dark: "sombre",
              split: "partage diapo / note",
              splitTip: "tirer : plus de note · double-clic pour rétablir",
              pointerNone: "rien à pointer sur cette diapo",
              viewTitle: "Vue",
              viewClose: "fermer", viewPresets: "préréglages",
              presetFull: "Complète", presetLesson: "Cours",
              presetMinimal: "Épurée",
              modNext: "étape suivante",
              modNotes: "note", modElapsed: "temps écoulé",
              modProgress: "diapo et étape", modTarget: "durée visée",
              modClock: "minuterie", modTools: "outils de dessin",
              modMedia: "commandes média",
              viewOff: "désactivé dans ce deck", viewNoNotes: "deck sans notes",
              viewNotStored: "les réglages ne sont pas enregistrés",
              viewReset: "Tout réinitialiser",
              viewResetDone: "vue réinitialisée",
              solution: "Corrigé",
              onlyHere: "visible ici seulement",
              coverAll: "masquer note et corrigé",
              covered: "Masqué",
              showAgain: "Réafficher",
              noteLarge: "agrandir la note",
              matOpen: "agrandir tableau et figure",
              matClose: "toucher pour fermer",
              modSolution: "bouton corrigé",
              viewNotesAt: "note",
              notesSide: "à droite",
              notesBelow: "en dessous",
              board: "Tableau", boardNew: "Nouveau",
              boardCount: "Tableau {} sur {}", boardOf: "pour la diapo {}",
              boardsMore: "+ {} tableaux", boardMore: "+ 1 tableau",
              squares: "Carreaux", lines: "Lignes", dots: "Points",
              axes: "Axes", blank: "Vide", area: "Zone de dessin",
              gap: "Trou",
              gapCovered: "masqué", gapOpen: "dévoilé",
              back: "Retour", forward: "Suivant",
              more: "Plus",
              bringBack: "Rétablir",
              beamerLost: "Pas de fenêtre d'exposé · toucher pour ouvrir",
              beamerCut: "Pas de liaison avec le projecteur",
              beamerBlack: "Projecteur noir · toucher pour afficher", beamerFrozen: "Projecteur figé · toucher pour libérer")),
  )
  listen.at(lang, default: listen.en)
}

/// File name of an asset, carrying the version.
#let asset-name(extension) = "typstage-" + runtime-version + "." + extension

/// The runtime files, ready to be written next to the HTML.
///
/// Typst cannot create files. Whoever uses `assets: "split"` or a CDN writes
/// them out once. The content comes from here so the copies cannot drift.
#let runtime-files = (
  (name: asset-name("css"), content: runtime-css),
  (name: asset-name("js"), content: runtime-js),
)

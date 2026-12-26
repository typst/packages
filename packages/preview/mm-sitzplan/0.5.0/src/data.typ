// ═══════════════════════════════════════════════════════════════════
//  Daten: Wunschliste einlesen und prüfen
// ═══════════════════════════════════════════════════════════════════
//
//  Spaltenformat (Trennzeichen `|`):
//
//     Name | Position | Wunsch | Wunsch | !Ablehnung | ...
//
//  - Spalte 1: Name des Schülers (Pflicht)
//  - Spalte 2: Sitzwunsch im Raum, darf leer bleiben. Zwei unabhängige
//    Achsen, beliebig kombinierbar:
//        Tiefe: vorne | mitte | hinten   (v | m | h)
//        Seite: links | rechts           (l | r), Quermitte: mitte-quer
//    Verneinbar mit `!` oder „nicht": `!m`, `nicht mitte`, `!links`.
//    Beispiele: `v`, `v, l`, `!m`, `hinten rechts`, `nicht vorne`
//  - ab Spalte 3: beliebig viele Einträge; ein führendes `!` bedeutet
//    „möchte *nicht* neben dieser Person sitzen"
//
//  Beispiel:
//
//     Anna Meier|v|Ben Fischer|Clara Weiß|!Max Klein
//     Clara Weiß|!m|Anna Meier
//     Ben Fischer||Anna Meier
//     David Kern|h|

#import "internal/check.typ": fail, check-named, check-value, check-type, check-positional

#let _positionen = (
  // Tiefe: Abstand zur Tafel
  "v": (axis: "depth", value: "front"),
  "vorne": (axis: "depth", value: "front"),
  "vorn": (axis: "depth", value: "front"),
  "m": (axis: "depth", value: "middle"),
  "mitte": (axis: "depth", value: "middle"),
  "mittig": (axis: "depth", value: "middle"),
  "h": (axis: "depth", value: "back"),
  "hinten": (axis: "depth", value: "back"),
  "hinter": (axis: "depth", value: "back"),
  // Seite: quer zur Blickrichtung, aus Schülersicht
  "l": (axis: "side", value: "left"),
  "links": (axis: "side", value: "left"),
  "r": (axis: "side", value: "right"),
  "rechts": (axis: "side", value: "right"),
  "mitte-quer": (axis: "side", value: "middle"),
  "quermitte": (axis: "side", value: "middle"),
  "seitenmitte": (axis: "side", value: "middle"),
)

#let _leere-position = (depth: none, side: none)
#let _leeres-meidet = (depth: (), side: ())

#let _verneinung = ("nicht", "kein", "keine", "nie", "bloß", "blos", "auf keinen fall")

#let _norm(s) = str(s).trim().replace(regex("\s+"), " ")
#let _key(s) = lower(_norm(s))

// ── Einlesen ───────────────────────────────────────────────────────

/// Rät das Spaltentrennzeichen. Tabellenprogramme exportieren je nach
/// Sprache und Einstellung mit `,`, `;` oder Tabulator; das Paket selbst
/// dokumentiert `|`. Gewählt wird das Zeichen, das in den meisten Zeilen
/// vorkommt, bei Gleichstand in der Reihenfolge | ; Tab , – so gewinnt ein
/// ausdrückliches `|` gegen Kommas, die in Namen stehen.
#let _trenner-erkennen(rows) = {
  let beste = "|"
  let bestwert = 0
  for kandidat in ("|", ";", "\t", ",") {
    let treffer = rows.filter(z => kandidat in z).len()
    if treffer > bestwert {
      bestwert = treffer
      beste = kandidat
    }
  }
  beste
}

/// Zerlegt eine Zeile in Felder. Felder in Anführungszeichen, wie sie
/// Tabellenprogramme schreiben (`"Weiß, Clara"`), bleiben ganz.
#let _felder(row, delimiter) = {
  if "\"" not in row or delimiter.clusters().len() != 1 { return row.split(delimiter) }
  let felder = ()
  let feld = ""
  let offen = false
  let zeichen = row.clusters()
  let i = 0
  while i < zeichen.len() {
    let c = zeichen.at(i)
    if offen {
      if c != "\"" { feld += c } else if zeichen.at(i + 1, default: none) == "\"" {
        feld += c
        i += 1
      } else { offen = false }
    } else if c == "\"" and feld.trim() == "" {
      feld = ""
      offen = true
    } else if c == delimiter {
      felder.push(feld)
      feld = ""
    } else { feld += c }
    i += 1
  }
  // Nicht geschlossen: kein CSV-Feld, das Zeichen gehört zum Text
  if offen { row.split(delimiter) } else { felder + (feld,) }
}

/// Liest eine Wunschliste ein, ohne die Namen zu prüfen.
///
/// - source (str, array): Entweder ein mehrzeiliger String oder das
///   Ergebnis von `csv("wuensche.csv", delimiter: "|")`. Da Pakete keine
///   fremden Dateien lesen dürfen, muss `csv()` im Dokument aufgerufen
///   werden.
/// - delimiter (auto, str): Spaltentrenner beim String-Format. `auto` erkennt
///   `|`, `;`, Tabulator oder `,` selbst.
/// - header-row (auto, bool): Erste Zeile überspringen. `auto` erkennt
///   eine Kopfzeile daran, dass sie mit „Name" beginnt.
/// - caller (str): Name der öffentlichen Funktion für Fehlermeldungen.
/// -> dictionary
#let parse-students(source, delimiter: auto, header-row: auto, caller: "wunschliste") = {
  let rohzeilen = if type(source) == str {
    let rows = source
      .replace("\u{feff}", "") // Byte-Order-Mark aus Excel-Exporten
      .split("\n")
      .map(z => z.trim())
      .filter(z => z != "" and not z.starts-with("//") and not z.starts-with("#"))
    let character = if delimiter == auto { _trenner-erkennen(rows) } else { delimiter }
    rows.map(z => _felder(z, character))
  } else if type(source) == array {
    source.map(z => {
      if type(z) == array { z } else if type(z) == dictionary { z.values() } else { (str(z),) }
    })
  } else {
    fail(
      "mm-sitzplan",
      caller,
      "die Wunschliste muss ein Text (`str`) oder ein Array sein, bekam `" + str(type(source)) + "` – zum Beispiel `read(\"wuensche.csv\")` oder `csv(\"wuensche.csv\", delimiter: \"|\")`",
    )
  }

  // Leerzeilen aus Tabellenprogrammen bestehen nur aus Trennzeichen
  let rohzeilen = rohzeilen.filter(z => z.len() > 0 and z.any(f => _norm(f) != ""))
  let ohne-namen = rohzeilen.filter(z => _norm(z.at(0)) == "")
  if ohne-namen.len() > 0 {
    fail(
      "mm-sitzplan",
      caller,
      str(ohne-namen.len())
        + " Zeile(n) haben keinen Namen in der ersten Spalte, tragen aber Wünsche: "
        + ohne-namen.map(z => z.map(_norm).filter(f => f != "").join("/")).join("; ")
        + " – den Namen in die erste Spalte schreiben",
    )
  }
  if rohzeilen.len() == 0 {
    fail("mm-sitzplan", caller, "die Wunschliste ist leer – je Schüler eine Zeile `Name|Position|Wunsch|…` angeben")
  }

  let hat-kopf = if header-row == auto {
    let erste = _key(rohzeilen.at(0).at(0))
    erste in ("name", "schüler", "schueler", "schülerin", "nachname", "vorname")
  } else { header-row }
  let rows = if hat-kopf { rohzeilen.slice(1) } else { rohzeilen }

  let students = ()
  let notes = ()

  for z in rows {
    let name = _norm(z.at(0))
    let position = _leere-position
    let meidet = _leeres-meidet
    let rest = ()

    if z.len() > 1 and _norm(z.at(1)) != "" {
      let roh = _norm(z.at(1))
      // „mitte quer" ist eine Angabe, kein Paar aus Tiefe und Unbekanntem
      let teile = roh.replace(regex("(?i)mitte\\s+quer"), "mitte-quer").split(regex("[,;/]|\\s+")).filter(t => t != "")

      // Bindestrich-Schreibweisen wie „vorne-rechts" oder „v-r" auftrennen.
      // Der Bindestrich ist kein allgemeiner Trenner, weil `mitte-quer` und
      // `nicht-mitte` als Einheit gelesen werden müssen – deshalb wird erst
      // der ganze Ausdruck nachgeschlagen und nur ein unbekannter zerlegt.
      teile = {
        let aus = ()
        for t in teile {
          let kern = _key(t)
          let vorsatz = ""
          for v in ("!", "nicht-", "kein-", "keine-") {
            if kern.starts-with(v) {
              vorsatz = v
              kern = kern.slice(v.len())
            }
          }
          if kern in _positionen or not kern.contains("-") {
            aus.push(t)
          } else {
            for (i, stueck) in kern.split("-").filter(x => x != "").enumerate() {
              aus.push(if i == 0 { vorsatz + stueck } else { stueck })
            }
          }
        }
        aus
      }

      let erkannt = true
      let verneint = false
      let positiv = _leere-position
      let negativ = _leeres-meidet

      for t in teile {
        let k = _key(t)
        if k in _verneinung {
          verneint = true
          continue
        }
        for vorsatz in ("!", "nicht-", "kein-", "keine-") {
          if k.starts-with(vorsatz) {
            verneint = true
            k = k.slice(vorsatz.len())
          }
        }
        if k not in _positionen {
          erkannt = false
          break
        }
        let eintrag = _positionen.at(k)
        if verneint {
          negativ.insert(eintrag.axis, (negativ.at(eintrag.axis) + (eintrag.value,)).dedup())
        } else {
          positiv.insert(eintrag.axis, eintrag.value)
        }
        verneint = false
      }

      if erkannt {
        position = positiv
        meidet = negativ
      } else {
        // Positionsspalte fehlt offenbar: Feld als Wunsch werten
        rest.push(roh)
        notes.push(
          "Zeile „" + name + "“: „" + roh + "“ ist keine Positionsangabe (vorne/mitte/hinten/links/rechts, auch verneint) und wurde als Wunsch gewertet.",
        )
      }
    }
    if z.len() > 2 { rest += z.slice(2).map(_norm) }

    let wishes = ()
    let rejections = ()
    for eintrag in rest.filter(e => e != "") {
      if eintrag.starts-with("!") {
        let n = _norm(eintrag.slice(1))
        if n != "" { rejections.push(n) }
      } else {
        wishes.push(eintrag)
      }
    }

    students.push((
      name: name,
      position: position,
      position-avoided: meidet,
      wishes: wishes,
      rejections: rejections,
    ))
  }

  (students: students, notes: notes)
}

// ── Prüfen und Namen auflösen ──────────────────────────────────────

/// Passen ein geschriebener Namensteil und ein Teil aus der Klassenliste
/// zusammen? Gleich oder abgekürzt: `W.` und der einzelne Buchstabe `W`
/// stehen für jeden Teil, der so beginnt.
#let _teil-passt(a, b) = {
  let kurz(t) = t.ends-with(".") or t.clusters().len() == 1
  let stamm(t) = t.trim(".", at: end)
  if a == b { return true }
  if kurz(a) and stamm(a) != "" and b.starts-with(stamm(a)) { return true }
  kurz(b) and stamm(b) != "" and a.starts-with(stamm(b))
}

#let _teile(name) = _key(name).replace(",", " ").split(" ").filter(t => t != "")

/// Sucht zu einem geschriebenen Namen die passenden Einträge der
/// Klassenliste: genau einer = gefunden, keiner = unbekannt, mehrere =
/// mehrdeutig. Es zählt nur, was wirklich passt: der ganze Name (unabhängig
/// von Groß-/Kleinschreibung), sonst jeder geschriebene Teil in derselben
/// Reihenfolge, beginnend beim ersten. „Anna" findet also „Anna Meier",
/// „Clara W." findet „Clara Weiß"; „Ben Müller" findet nie „Ben Fischer".
#let _aufloesen(geschrieben, names) = {
  let k = _key(geschrieben)
  let exakt = names.filter(n => _key(n) == k)
  if exakt.len() > 0 { return exakt }

  let teile = _teile(geschrieben)
  if teile.len() == 0 { return () }
  names.filter(n => {
    let t = _teile(n)
    if t.len() == 0 or not _teil-passt(teile.first(), t.first()) { return false }
    let i = 1
    for x in teile.slice(1) {
      while i < t.len() and not _teil-passt(x, t.at(i)) { i += 1 }
      if i >= t.len() { return false }
      i += 1
    }
    true
  })
}

/// Hinweis auf ähnliche Namen für die Meldung „steht nicht in der Liste".
#let _aehnlich(geschrieben, names) = {
  let k = _key(geschrieben)
  let teile = _teile(geschrieben)
  if teile.len() == 0 { return "" }
  let nah = names.filter(n => {
    let a = _key(n)
    a.starts-with(k) or k.starts-with(a) or teile.first() in _teile(n)
  })
  if nah.len() == 0 { "" } else { ", ähnlich: " + nah.slice(0, calc.min(3, nah.len())).join(", ") }
}

/// Prüft Aufbau und Namen einer Wunschliste, ohne sie zu verändern: die
/// Schlüssel des Dictionaries (`students`, `notes`), die Schlüssel jedes
/// Eintrags und die Zonenwerte. Tippfehler würden sonst still übergangen.
///
/// Liefert `(students:, notes:)` mit genau den übergebenen Einträgen.
///
/// - data (dictionary, array): Ergebnis von `parse-students` oder von
///   `wunschliste`, oder direkt ein Array von Schüler-Dictionaries.
/// - caller (str): Name der öffentlichen Funktion für Fehlermeldungen.
/// -> dictionary
#let check-entries(data, caller: "wunschliste") = {
  if type(data) == dictionary {
    check-named(
      "mm-sitzplan",
      caller,
      data,
      what: "Schlüssel",
      allowed: ("students", "notes"),
    )
    if "students" not in data {
      fail("mm-sitzplan", caller, "der Wunschliste fehlt der Schlüssel `students` – das Ergebnis von `wunschliste(...)` übergeben")
    }
  }
  let eingang = if type(data) == dictionary { data.students } else { data }
  let notes = if type(data) == dictionary { data.at("notes", default: ()) } else { () }
  check-type("mm-sitzplan", caller, "students", eingang, array, example: "((name: \"Anna\", wishes: (\"Ben\",)),)")
  check-type("mm-sitzplan", caller, "notes", notes, array, example: "()")

  for s in eingang {
    check-type("mm-sitzplan", caller, "students", s, dictionary, example: "(name: \"Anna\", wishes: (\"Ben\",))")
    check-named(
      "mm-sitzplan",
      caller,
      s,
      what: "Schlüssel",
      allowed: ("name", "position", "position-avoided", "wishes", "rejections"),
    )
    if "name" not in s {
      fail("mm-sitzplan", caller, "einem Eintrag der Wunschliste fehlt der Schlüssel `name` – `(name: \"Anna\", …)` schreiben")
    }
    for schluessel in ("wishes", "rejections") {
      check-type("mm-sitzplan", caller, schluessel, s.at(schluessel, default: ()), array, example: "(\"Ben\",)")
    }
    for schluessel in ("position", "position-avoided") {
      let zonen = s.at(schluessel, default: (:))
      check-type("mm-sitzplan", caller, schluessel, zonen, dictionary, example: if schluessel == "position" {
        "(depth: \"front\", side: \"left\")"
      } else { "(depth: (\"middle\",), side: ())" })
      check-named(
        "mm-sitzplan",
        caller,
        zonen,
        what: "Schlüssel",
        allowed: ("depth", "side"),
      )
      for (achse, erlaubt) in (
        ("depth", ("front", "middle", "back")),
        ("side", ("left", "middle", "right")),
      ) {
        let eintrag = zonen.at(achse, default: none)
        let werte = if schluessel == "position" { (eintrag,) } else if eintrag == none { () } else { eintrag }
        for w in werte {
          check-value("mm-sitzplan", caller, achse, w, if schluessel == "position" { (none,) } else { () } + erlaubt)
        }
      }
    }
  }

  (students: eingang, notes: notes)
}

/// Prüft eine fertige Liste (Dictionary mit `students`), deren Namen schon
/// aufgelöst sind: keine doppelten Namen, jeder genannte Name steht in der
/// Liste, genug Sitzplätze. Verändert nichts.
#let check-resolved(data, seat-count: none, caller: "sitzordnung") = {
  let geprueft = check-entries(data, caller: caller)
  let names = geprueft.students.map(s => s.name)
  let doppelt = names.filter(n => names.filter(m => m == n).len() > 1).dedup()
  if doppelt.len() > 0 {
    fail(
      "mm-sitzplan",
      caller,
      "doppelte Namen in der Wunschliste: " + doppelt.join(", ") + " – durch Nachnamen oder Anfangsbuchstaben eindeutig machen",
    )
  }
  for s in geprueft.students {
    for w in s.at("wishes", default: ()) + s.at("rejections", default: ()) {
      if w not in names {
        fail(
          "mm-sitzplan",
          caller,
          "der Eintrag von " + s.name + " nennt „" + str(w) + "“, der Name steht nicht in der Liste – die Wunschliste mit `wunschliste(...)` einlesen oder den Namen genau wie in der Liste schreiben",
        )
      }
    }
  }
  if seat-count != none and names.len() > seat-count {
    fail(
      "mm-sitzplan",
      caller,
      str(names.len()) + " Schüler, aber nur " + str(seat-count) + " Sitzplätze im Layout – Plätze im Layout ergänzen oder die Wunschliste kürzen",
    )
  }
  geprueft
}

/// Prüft die eingelesenen Schülerdaten und löst alle Wunsch- und
/// Ablehnungsnamen gegen die Klassenliste auf.
///
/// - data (dictionary, array): Ergebnis von `parse-students` oder direkt
///   ein Array von Schüler-Dictionaries mit den Schlüsseln `name`,
///   `position`, `position-avoided`, `wishes` und `rejections`.
/// - seat-count (int, none): Anzahl verfügbarer Sitzplätze zur Gegenprüfung.
/// - max-wishes (int): Wünsche je Schüler; überzählige werden verworfen.
/// - strict (bool): Bei unbekannten Namen abbrechen statt nur zu warnen.
/// - caller (str): Name der öffentlichen Funktion für Fehlermeldungen.
/// -> dictionary
#let check-students(data, seat-count: none, max-wishes: 3, strict: true, caller: "wunschliste") = {
  let geprueft = check-entries(data, caller: caller)
  let eingang = geprueft.students
  let notes = geprueft.notes

  let names = eingang.map(s => s.name)

  // Doppelte Namen sind fatal: Wünsche wären nicht mehr zuzuordnen.
  let gesehen = (:)
  let doppelt = ()
  for n in names {
    let k = _key(n)
    if k in gesehen { doppelt.push(n) } else { gesehen.insert(k, true) }
  }
  if doppelt.len() > 0 {
    fail(
      "mm-sitzplan",
      caller,
      "doppelte Namen in der Wunschliste: "
        + doppelt.dedup().join(", ")
        + " – durch Nachnamen oder Anfangsbuchstaben eindeutig machen",
    )
  }

  if seat-count != none and eingang.len() > seat-count {
    fail(
      "mm-sitzplan",
      caller,
      str(eingang.len())
        + " Schüler, aber nur "
        + str(seat-count)
        + " Sitzplätze im Layout – Plätze im Layout ergänzen oder die Wunschliste kürzen",
    )
  }

  let unbekannt = ()
  let mehrdeutig = ()
  let students = ()

  // Closures dürfen in Typst keine äußeren Variablen ändern, deshalb gibt
  // `loese` Meldungen zurück, statt sie selbst zu sammeln.
  let loese(liste, kind, eigener-name) = {
    let ergebnis = ()
    let fehlt = ()
    let mehrdeutig = ()
    let meldungen = ()
    for w in liste {
      let passend = _aufloesen(w, names)
      if passend.len() > 1 {
        mehrdeutig.push("„" + w + "“ (" + kind + " von " + eigener-name + ") passt auf " + passend.join(" und "))
        continue
      }
      let treffer = passend.at(0, default: none)
      if treffer == none {
        fehlt.push("„" + w + "“ (" + kind + " von " + eigener-name + _aehnlich(w, names.filter(n => n != eigener-name)) + ")")
      } else if _key(treffer) == _key(eigener-name) {
        meldungen.push(eigener-name + ": Selbstnennung „" + w + "“ wurde entfernt.")
      } else if treffer not in ergebnis {
        ergebnis.push(treffer)
      }
    }
    (liste: ergebnis, unbekannt: fehlt, mehrdeutig: mehrdeutig, notes: meldungen)
  }

  for s in eingang {
    let w-roh = loese(s.at("wishes", default: ()), "Wunsch", s.name)
    let a-roh = loese(s.at("rejections", default: ()), "Ablehnung", s.name)
    unbekannt += w-roh.unbekannt + a-roh.unbekannt
    mehrdeutig += w-roh.mehrdeutig + a-roh.mehrdeutig
    notes += w-roh.notes + a-roh.notes

    let wishes = w-roh.liste
    let rejections = a-roh.liste

    if wishes.len() > max-wishes {
      notes.push(
        s.name + ": " + str(wishes.len()) + " Wünsche angegeben, nur die ersten " + str(max-wishes) + " zählen.",
      )
      wishes = wishes.slice(0, max-wishes)
    }
    // Wer abgelehnt wird, kann nicht gleichzeitig gewünscht sein.
    let konflikt = wishes.filter(w => w in rejections)
    if konflikt.len() > 0 {
      notes.push(s.name + ": " + konflikt.join(", ") + " gleichzeitig gewünscht und abgelehnt – Ablehnung gilt.")
      wishes = wishes.filter(w => w not in rejections)
    }

    students.push((
      name: s.name,
      position: _leere-position + s.at("position", default: (:)),
      position-avoided: _leeres-meidet + s.at("position-avoided", default: (:)),
      wishes: wishes,
      rejections: rejections,
    ))
  }

  // Unbekannte und mehrdeutige Namen nie raten, sondern melden
  let maengel = ()
  if unbekannt.len() > 0 { maengel.push("diese Namen stehen nicht in der Klassenliste: " + unbekannt.join("; ")) }
  if mehrdeutig.len() > 0 { maengel.push("diese Namen sind nicht eindeutig: " + mehrdeutig.join("; ")) }
  if strict and maengel.len() > 0 {
    fail(
      "mm-sitzplan",
      caller,
      maengel.join("; ")
        + " – "
        + if mehrdeutig.len() > 0 { "Namen ausschreiben" } else { "Schreibweise angleichen" }
        + " oder `strict: false` setzen",
    )
  }
  for m in maengel { notes.push("mm-sitzplan: " + upper(m.first()) + m.slice(1) + ". Sie wurden ignoriert.") }


  (students: students, notes: notes)
}

/// Liest eine Wunschliste ein und prüft sie: Die Namen in den Wünschen und
/// Ablehnungen werden gegen die Klassenliste (erste Spalte) aufgelöst.
///
/// Das Ergebnis ist ein Dictionary mit den Schlüsseln `students` (je Schüler
/// `name`, `position`, `position-avoided`, `wishes`, `rejections`) und
/// `notes` (Hinweise zur Liste). Es geht unverändert an `sitzordnung`.
///
/// Spaltenformat (Trennzeichen `|`): `Name|Position|Wunsch|Wunsch|!Ablehnung`.
/// Die Positionsangaben in der Liste sind Daten und bleiben deutsch
/// (`vorne`, `mitte`, `hinten`, `links`, `rechts`, kurz `v`, `m`, `h`, `l`, `r`).
///
/// - source (str, array): Entweder ein mehrzeiliger String (etwa aus
///   `read("wuensche.csv")`) oder das Ergebnis von
///   `csv("wuensche.csv", delimiter: "|")`. Da Pakete keine fremden Dateien
///   lesen dürfen, muss die Datei im Dokument gelesen werden.
/// - delimiter (auto, str): Spaltentrenner beim String-Format. `auto` erkennt
///   `|`, `;`, Tabulator oder `,` selbst.
/// - header-row (auto, bool): Erste Zeile überspringen. `auto` erkennt
///   eine Kopfzeile daran, dass sie mit „Name" beginnt.
/// - seat-count (int, none): Anzahl verfügbarer Sitzplätze zur Gegenprüfung.
/// - max-wishes (int): Wünsche je Schüler; überzählige werden verworfen.
/// - strict (bool): Bei unbekannten Namen abbrechen statt nur zu warnen.
/// - ..rest (arguments): fängt unbekannte Namen ab, nimmt nichts an
/// -> dictionary
#let wunschliste(
  source,
  delimiter: auto,
  header-row: auto,
  seat-count: none,
  max-wishes: 3,
  strict: true,
  ..rest,
) = {
  check-positional(
    "mm-sitzplan",
    "wunschliste",
    rest,
    hint: "nur die Wunschliste steht vorn – alles andere benannt schreiben (`delimiter: \";\"`)",
  )
  check-named(
    "mm-sitzplan",
    "wunschliste",
    rest,
    allowed: ("delimiter", "header-row", "seat-count", "max-wishes", "strict"),
  )
  check-type("mm-sitzplan", "wunschliste", "source", source, (str, array), example: "read(\"wuensche.csv\")")
  check-type("mm-sitzplan", "wunschliste", "delimiter", delimiter, (str, auto), example: "\";\"")
  check-type("mm-sitzplan", "wunschliste", "header-row", header-row, (bool, auto))
  check-type("mm-sitzplan", "wunschliste", "seat-count", seat-count, (int, none), example: "30")
  check-type("mm-sitzplan", "wunschliste", "max-wishes", max-wishes, int, example: "3")
  check-type("mm-sitzplan", "wunschliste", "strict", strict, bool)
  if max-wishes < 0 {
    fail("mm-sitzplan", "wunschliste", "`max-wishes: " + str(max-wishes) + "` ist negativ – `0` oder mehr angeben")
  }
  check-students(
    parse-students(source, delimiter: delimiter, header-row: header-row),
    seat-count: seat-count,
    max-wishes: max-wishes,
    strict: strict,
  )
}

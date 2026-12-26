// ═══════════════════════════════════════════════════════════════════
//  Bericht: nachvollziehbar machen, wie gut der Plan passt
// ═══════════════════════════════════════════════════════════════════

#import "internal/check.typ": check-named, check-type, check-positional

// Zonen heißen in den Daten englisch, im Bericht deutsch.
#let _zonen-namen = (front: "vorne", middle: "mitte", back: "hinten", left: "links", right: "rechts")

/// Legt das Ergebnis eines Plans unsichtbar ins Dokument, damit der
/// nächste Plan es lesen kann. Herausholen mit
///   typst eval 'query(<seating-result>).first().value' --in Plan-12.typ > Plan-12.json
/// und einlesen mit `sitzordnung(..., previous: (json("Plan-12.json"),))`.
/// `seating-report` ruft das selbst auf.
///
/// - plan (dictionary): Ergebnis von `sitzordnung()`.
/// -> content
#let seating-result(plan) = {
  check-type("mm-sitzplan", "seating-result", "plan", plan, dictionary, example: "sitzordnung(layout, wishes)")
  let k = plan.problem
  let students = (:)
  for (i, d) in plan.details.enumerate() {
    students.insert(k.students.at(i).name, (fulfilled: d.fulfilled.len(), named: k.wishes.at(i).len()))
  }
  [#metadata((seed: plan.seed, students: students, names: plan.names)) <seating-result>]
}

/// Kurze Kennzahlenzeile zu einer Sitzordnung: erfüllte Wünsche,
/// Positionswünsche und Punktzahl.
///
/// - plan (dictionary): Ergebnis von `sitzordnung()`.
/// -> content
#let seating-summary(plan) = {
  check-type("mm-sitzplan", "seating-summary", "plan", plan, dictionary, example: "sitzordnung(layout, wishes)")
  let s = plan.statistics
  let prozent = calc.round(s.rate * 100)
  [
    *#s.wishes-fulfilled von #s.wishes-total Wünschen erfüllt (#prozent %)* ·
    #s.all-fulfilled.len() Schüler mit allen Wünschen ·
    #s.unfulfilled.len() ohne jeden Wunsch ·
    Positionswünsche #s.position-fulfilled von #s.position-total ·
    #str(plan.points-rounded).replace(".", ",") Punkte
  ]
}

/// Kreuztabelle: wie viele Schüler haben von ihren genannten Wünschen wie
/// viele bekommen? Eine Reihe je Anzahl genannter Wünsche, damit sich
/// „drei von drei“ und „einer von einem“ nicht vermischen.
///
/// Hervorgehoben sind die beiden Ränder: fett, wer alles bekommen hat, rot,
/// wer leer ausging.
/// -> content
#let _verteilungstabelle(distribution) = {
  if distribution.len() == 0 { return none }

  let reihen = distribution.pairs().map(p => (int(p.at(0)), p.at(1))).sorted(key: x => x.at(0))
  let breite = calc.max(..reihen.map(x => x.at(0)))

  let zelle(genannt, fulfilled, anzahl) = {
    if fulfilled > genannt {
      []
    } else if anzahl == 0 {
      text(fill: luma(75%))[·]
    } else if fulfilled == genannt {
      strong[#anzahl]
    } else if fulfilled == 0 {
      text(fill: rgb("#a03020"))[#anzahl]
    } else {
      [#anzahl]
    }
  }

  let leer-ausgegangen = reihen.any(r => r.at(1).at(0, default: 0) > 0)

  table(
    columns: (auto,) + (1.6em,) * (breite + 1),
    stroke: none,
    inset: 3pt,
    align: (right,) + (center,) * (breite + 1),
    text(size: 0.85em, fill: luma(40%))[davon erfüllt:],
    ..range(breite + 1).map(e => text(size: 0.85em, fill: luma(40%))[#e]),
    ..reihen
      .map(r => {
        let genannt = r.at(0)
        let zahlen = r.at(1)
        let kopf = ([#genannt #if genannt == 1 [Wunsch] else [Wünsche] genannt],)
        kopf + range(breite + 1).map(e => zelle(genannt, e, zahlen.at(e, default: 0)))
      })
      .flatten()
  )
}

/// Ausführlicher Bericht zu einer Sitzordnung: je Schüler, welche Wünsche
/// erfüllt sind und welche nicht, dazu alle Auffälligkeiten.
///
/// - plan (dictionary): Ergebnis von `sitzordnung()`.
/// - details (bool): Tabelle je Schüler ausgeben.
/// - ..rest (arguments): fängt unbekannte Namen ab, nimmt nichts an
/// -> content
#let seating-report(plan, details: true, ..rest) = {
  check-positional("mm-sitzplan", "seating-report", rest, hint: "nur der Plan steht vorn – `details: false` benannt schreiben")
  check-named("mm-sitzplan", "seating-report", rest, allowed: ("details",))
  check-type("mm-sitzplan", "seating-report", "plan", plan, dictionary, example: "sitzordnung(layout, wishes)")
  check-type("mm-sitzplan", "seating-report", "details", details, bool)
  let k = plan.problem
  let s = plan.statistics
  let name-von(i) = k.students.at(i).name
  let prozent = calc.round(s.rate * 100)

  seating-result(plan)

  block(
    width: 100%,
    inset: 8pt,
    radius: 5pt,
    fill: luma(96%),
    [
      *Auswertung der Sitzordnung* (#plan.attempts Versuche,
      #plan.steps Verbesserungen aus #plan.checked geprüften Tauschen#if "duration" in plan and plan.duration != none [, #plan.duration])

      #table(
        columns: 2,
        stroke: none,
        inset: 3pt,
        [Erfüllte Wünsche], [#s.wishes-fulfilled von #s.wishes-total (#prozent %)],
        [Schüler mit allen Wünschen], [#s.all-fulfilled.len()],
        [Schüler ohne jeden Wunsch],
        [#if s.unfulfilled.len() == 0 { [keiner] } else { s.unfulfilled.join(", ") }],

        [Positionswünsche], [#s.position-fulfilled von #s.position-total erfüllt],

        ..if plan.details.map(d => d.at("near", default: ()).len()).sum(default: 0) > 0 {
          ([Über eine Person hinweg], [#plan.details.map(d => d.at("near", default: ()).len()).sum() offene Wünsche sitzen einen Platz weiter (zählen nicht als erfüllt)])
        } else { () },

        ..if s.priority-fulfilled.len() + s.priority-open.len() > 0 {
          (
            [Vorrang (alle Wünsche)],
            [#s.priority-fulfilled.len() von #(s.priority-fulfilled.len() + s.priority-open.len()) bekommen alle#if s.priority-open.len() > 0 and s.priority-fulfilled.len() <= 8 [ – bekommen: #s.priority-fulfilled.join(", ")]],
          )
        } else { () },
        ..if plan.at("previous", default: 0) > 0 {
          ([Vorpläne gelesen], [#plan.previous – Vorrang für alle, die dort nie alle Wünsche hatten])
        } else { () },
        ..if plan.at("nobody-empty", default: false) and plan.attempts > plan.at("attempts-block", default: plan.attempts) {
          ([Suche verlängert], [auf #plan.attempts Startpläne, damit niemand leer ausgeht])
        } else { () },

        ..if s.rejections-violated.len() > 0 {
          (
            [Abgelehnte Nachbarn],
            [#s.rejections-violated.map(paar => paar.at(0) + " neben " + paar.at(1)).join("; ")],
          )
        } else { () },
        ..if s.position-impossible.len() > 0 {
          (
            [Im Raum nicht möglich],
            [#s.position-impossible.map(u => u.name + " wünscht „" + _zonen-namen.at(u.zone, default: u.zone) + "“").join("; ")],
          )
        } else { () }
      )

      #v(0.3em)
      #_verteilungstabelle(s.distribution)
    ],
  )

  if plan.notes.len() > 0 {
    block(
      width: 100%,
      inset: 8pt,
      radius: 5pt,
      fill: rgb("#fff6e0"),
      [*Hinweise zur Wunschliste* #list(..plan.notes.map(h => [#h]))],
    )
  }

  if not details { return }

  let rows = ()
  for (i, d) in plan.details.enumerate() {
    let wishes = k.wishes.at(i)
    if wishes.len() == 0 and k.rejections.at(i).len() == 0 { continue }
    let fulfilled = d.fulfilled.map(e => e.student)
    let offen = wishes.filter(w => w not in fulfilled)
    let near = d.at("near", default: ()).map(e => e.student)
    rows.push((
      name-von(i),
      str(d.fulfilled.len()) + " / " + str(wishes.len()),
      if fulfilled.len() == 0 { "–" } else { fulfilled.map(name-von).join(", ") },
      if offen.len() == 0 { "–" } else { offen.map(w => name-von(w) + if w in near { " (nah)" } else { "" }).join(", ") },
    ))
  }

  table(
    columns: (auto, auto, 1fr, 1fr),
    inset: (x: 5pt, y: 4.5pt),
    align: (left, center, left, left),
    stroke: (_, y) => (bottom: if y == 0 { 0.8pt + luma(30%) } else { 0.4pt + luma(80%) }),
    table.header([*Schüler*], [*erfüllt*], [*sitzt bei*], [*offen*]),
    ..rows.flatten().map(x => [#x])
  )
}

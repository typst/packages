// Das Unterrichts-Theme `labor`.
//
// Gehört zum gleichnamigen Theme des Pakets `arbeitsblatt`; dessen Blatt ist
// der Maßstab. `looks.typ` liest hier zwei Namen: `thema` und `kopf-satz`.
// Gemeinsame Bausteine stehen in `gemein.typ`.

#import "../config.typ": margins
#import "../themes.typ": (contrast, datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, stapel,
                       theme, titel-fuss)
#import "../richtung.typ": am-anfang, am-ende
#import "gemein.typ": *

// ═══════════════════════════════════════════════════════════════════════════
//  labor: umrandete Leiste mit Messskala, Monospace-Marken, Datenblätter
// ═══════════════════════════════════════════════════════════════════════════

#let labor-mono = "Fira Code"
#let labor-nacht = rgb("#1c2230")

/// Der dunkle Strich der Leisten; auf dunklem Grund die gedämpfte Schriftfarbe.
#let labor-strich(t) = if t.inverted { t.muted } else { labor-nacht }

/// Eine Farbe als gefüllte Marke mit weißer Schrift; Helles bleibt hell und
/// bekommt über `auf` dunkle Schrift.
#let labor-satt(farbe) = if contrast(farbe, white) < 3 { farbe } else { ton(farbe, white, ziel: 4.6) }

/// Die Monospace-Marke („MA-05“, „A1“, „MERKE“): so breit wie ihr Text, die
/// Zeichen nach Versalhöhe in der Mitte. `size` ist die Schriftgröße.
#let labor-tag(body, farbe, size: 0.8em) = {
  let c = labor-satt(farbe)
  text(size, box(fill: c, radius: 0.16em, inset: (x: 0.48em, y: 0.42em),
    text(font: labor-mono, weight: 600, fill: auf(c), tracking: 0pt,
         top-edge: "cap-height", bottom-edge: "baseline", body)))
}

/// Zweistellig, wie auf der Abschnittsfolie: 01, 02, …, 10. So zählen auch die
/// Listen: ein `+` ist oft ein Rechenweg und keine Aufgabe. „A1“ ist, wie auf
/// dem Blatt, der Aufgabe vorbehalten: `card(number: 1)`.
#let labor-zahl(n) = (if n < 10 { "0" } else { "" }) + str(n)

/// Die Messskala: kurze Striche, jeder fünfte länger.
#let skala(breite, k, farbe: luma(150), abstand: 8.5pt, hoehe: 8pt) = box(width: breite, height: hoehe * k, {
  let a = abstand * k
  for i in range(0, int(breite / a) + 1) {
    place(left + top, dx: i * a, line(start: (0pt, 0pt),
      end: (0pt, if calc.rem(i, 5) == 0 { hoehe * k } else { hoehe * k / 2 }),
      stroke: 0.8pt * k + farbe))
  }
})

/// Die zwei Schrägstriche und der Titel daneben; ein Umbruch hängt hinter
/// ihnen ein.
#let labor-zeile(t, titel, k) = text(..font-args(t.title-font), t.title-size * k,
  marken-zeile(text(font: labor-mono, 0.9em, weight: 500, fill: lesefarbe(t, t.accent, t.paper),
                    top-edge: "bounds", bottom-edge: "bounds", "//"), titel, abstand: 0.42em))

#let labor-hoehe = 50pt

#let labor-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  let b = innen(geo)
  am-anfang(top, m, dy: 14pt * k, {
    block(width: b, height: labor-hoehe * k + s.at("title-extra", default: 0pt),
          above: 0pt, below: 7pt * k, stroke: 1.5pt * k + labor-strich(t),
          radius: 4pt * k, inset: (x: 18pt * k),
      align(start + horizon, labor-zeile(t, titel, k)))
    skala(b, k, farbe: if t.inverted { t.muted.transparentize(35%) } else { luma(150) })
  })
}

#let labor-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -13pt * k,
    [#labor-tag([#d.slide.number/#d.slide.total], t.accent, size: 16pt * k) <ts-slide-number>])
}

#let labor-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let b = innen(geo)
  grund(t.paper, "title")
  let zeile = subject-line(kuerzel(t))
  let farbe = lesefarbe(t, t.accent, t.paper)
  am-anfang(top, m, dy: geo.height * 0.2, block(width: b, eingepasst(
    geo.height - geo.height * 0.2 - titel-fuss(geo) - 12pt * k, b, f => {
    block(width: b, stroke: 2pt * k + labor-strich(t), radius: 5pt * k, below: 9pt * k,
          inset: (x: 28pt * k, y: 32pt * k), grid(
      columns: (1fr, auto), column-gutter: 24pt * k,
      align: (start + horizon, end + horizon),
      // Ohne Fach fällt der Platz der Zeile weg, sonst säße der Titel zu tief.
      stack(spacing: if zeile != none { 20pt * k } else { 0pt },
        if zeile != none {
          text(font: labor-mono, 17pt * k, weight: 500, tracking: 0.04em,
               fill: farbe, upper(zeile.replace(" · ", " / ")))
        },
        text(..font-args(t.title-font), 48pt * k * f, weight: 600, fill: t.ink,
             [#s.title <ts-title-slide-title>]),
      ),
      if kuerzel(t) != none { labor-tag(kuerzel(t), t.accent, size: 25pt * k) },
    ))
    skala(b, k, hoehe: 11pt, farbe: if t.inverted { t.muted.transparentize(35%) } else { luma(150) })
    if not leer(s.subtitle) {
      v(24pt * k)
      text(25pt * k, fill: t.muted, {
        text(font: labor-mono, fill: farbe, "// ")
        untertitel(s)
      })
    }
  })))
  am-anfang(bottom, m, dy: -m.bottom,
    text(font: labor-mono, 16pt * k, fill: t.muted, unterzeile(s)))
}

/// Die Fachfarbe als Schrift auf dem dunklen Grund der Abschnittsfolie.
#let labor-hell(t) = ton(t.accent.lighten(35%), labor-nacht)

#let labor-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(labor-nacht, "section")
  let n = abschnitt-nr(s)
  // Das Raster eines Datenblatts, ganz leise.
  place(top + left, rect(width: 100%, height: 100%, stroke: none,
    fill: tiling(size: (24pt * k, 24pt * k),
      place(dx: 11.4pt * k, dy: 11.4pt * k, circle(radius: 1.1pt * k, fill: white.transparentize(66%))))))
  am-anfang(horizon, m, block(width: innen(geo), stack(spacing: 24pt * k,
    text(font: labor-mono, 28pt * k, weight: 500, fill: labor-hell(t),
         if n != none { "// " + labor-zahl(n) } else { "//" }),
    text(..font-args(t.title-font), ebenen-groesse(48pt, s.at("depth", default: 1), k),
         weight: 600, fill: white, [#s.title <ts-section-slide-title>]),
  )))
  am-anfang(bottom, m, dy: -m.bottom - 16pt * k,
    skala(innen(geo), k, hoehe: 12pt, farbe: white.transparentize(45%)))
}

// ── Der Inhalt ───────────────────────────────────────────────────────────────

/// Die gepunktete Linie hinter dem Titel einer Aufgabe: sie füllt, was die
/// Zeile übrig lässt.
#let labor-leiter(t) = h(0.6em) + box(width: 1fr, baseline: -0.32em,
  line(length: 100%, stroke: (paint: t.muted.transparentize(35%), thickness: 1.2pt, dash: "dotted")))

/// Winkel als Listenzeichen, Zahlen als Monospace-Marken, Tabellen im grauen
/// Raster mit Monospace-Kopf, Code mit Rahmen und Zeilennummern.
#let labor-rumpf(t, body) = {
  let farbe = lesefarbe(t, t.accent, t.paper)
  let kopfgrund = hauch(t, t.accent, anteil: 8%)
  let mono(..a) = text(font: labor-mono, ..a)
  // Ohne die Ligaturen der Codeschrift: `==` und `=>` sind zwei Zeichen, und wer
  // abschreibt, muss sie so sehen.
  show raw: set text(font: labor-mono, features: (calt: 0))
  rumpf-regeln(t, body,
    marker: (mono(weight: 700, fill: farbe, "›"), mono(fill: t.muted, "–"), mono(fill: t.muted, "·")),
    nummer: n => in-zeile(labor-tag(labor-zahl(n), t.accent)),
    buchstabe: n => mono(0.92em, weight: 600, fill: farbe, tracking: -0.08em, numbering("a)", n)),
    table-stroke: (x, y) => (
      rest: 0.9pt + color.mix((t.border, 65%), (t.muted, 35%)),
      ..if y == 0 { (bottom: 2pt + labor-strich(t)) },
      ..if y == 1 { (top: 2pt + labor-strich(t)) },
    ),
    // Fester Einzug: in em stünde der kleinere Kopf neben seiner Spalte.
    table-inset: (x: 16pt, y: 0.62em),
    table-fill: (x, y) => if y == 0 { kopfgrund },
    table-head: it => { set text(font: labor-mono, size: 0.86em, weight: 600,
                                fill: lesefarbe(t, t.accent, kopfgrund, ziel: if t.inverted { 7 } else { 4.5 })); set strong(delta: 0); it },
    code: it => {
      // Die Nummern stehen im Rand, außerhalb des Satzes der Zeile.
      show raw.line: l => {
        h(-44pt)
        box(width: 24pt, align(end, text(0.8em, fill: t.muted, str(l.number))))
        h(20pt)
        l.body
      }
      block(width: 100%, stroke: (left: 6pt + labor-strich(t), rest: 1.5pt + labor-strich(t)), radius: 4pt,
            inset: (left: 62pt, right: 18pt, y: 20pt), text(1.12em, it))
    },
    heading: it => block(above: 1.3em, below: 0.85em, sticky: true, {
      mono(weight: 600, fill: farbe, "// ")
      text(1.12em, weight: 600, fill: t.ink, it.body)
    }),
  )
}

/// Ein Datenblatt: feiner Rahmen, die Art als Monospace-Marke. Merke hat den
/// kräftigen Rahmen und eine leichte Fläche.
#let labor-callout(t, k) = {
  // Die Art nennt `kind:` oder der Titel. Neben einer roten oder orangen
  // Fachfarbe sind Achtung, Gefahr und Fehler gelb.
  let art = kasten-art(k)
  let farbe = kasten-farbe(t, k, farben: warn-farben(t))
  let memo = art in (none, "memo")
  kasten("callout", width: k.width, radius: sonst(k.radius, 3pt),
    // Ein feiner gelber Rahmen auf Weiß ginge unter: er wird kräftiger und
    // bekommt eine Fläche.
    fill: sonst(k.fill, if memo { hauch(t, farbe, anteil: 7%) }
                        else if farbe == warngelb { hauch(t, farbe, anteil: 12%) }),
    stroke: sonst(k.stroke, if memo { 2.8pt } else if farbe == warngelb { 2pt } else { 1.3pt } + farbe),
    // In em: bei kleiner Schrift, also vielen Kästen, wird auch der Rand kleiner.
    inset: sonst(k.inset, (x: 0.783em, top: 0.652em, bottom: 0.696em)),
    {
      if k.title != none {
        block(above: 0pt, below: 0.72em, sticky: true, labor-tag(upper(k.title), farbe, size: 0.78em))
      }
      k.body
    })
}

/// Eine Karte: dunkler Rahmen wie die Titelleiste, der Titel hinter „//“ und
/// vor einer gepunkteten Linie; mit Nummer die Aufgabe A1 des Blatts.
#let labor-card(t, k) = {
  let flaeche = sonst(k.fill, t.surface)
  let grund = if type(flaeche) == color { flaeche } else { t.paper }
  let zeichen = if k.number != none { labor-tag("A" + str(k.number), k.color, size: 0.86em) }
  kasten("card", width: k.width, radius: sonst(k.radius, 4pt), fill: flaeche,
    // Feiner und grauer als der Rahmen des Kopfs, der über allem steht.
    stroke: sonst(k.stroke, 1.1pt + if k.own-color { k.color } else { color.mix((labor-strich(t), 45%), (t.paper, 55%)) }),
    inset: sonst(k.inset, (x: 0.783em, top: 0.826em, bottom: 0.739em)),
    if k.title == none {
      if zeichen == none { k.body } else { marken-rumpf(zeichen, k.body) }
    } else {
      let davor = if zeichen != none { zeichen } else {
        text(font: labor-mono, weight: 600, fill: lesefarbe(t, k.color, grund),
             top-edge: "bounds", bottom-edge: "bounds", "//")
      }
      block(width: 100%, above: 0pt, below: 1em, text(weight: 600, fill: t.ink, layout(platz => {
        // Für einen Stummel ist die gepunktete Linie nicht da: sie weicht, bevor
        // der Titel umbricht.
        let g = measure(marken-zeile(davor, k.title)).width
        if g <= platz.width and g + 1.6em.to-absolute() > platz.width { marken-zeile(davor, k.title) }
        else if g > platz.width and g * 0.875 <= platz.width { knapp(marken-zeile(davor, k.title)) }
        else { marken-zeile(davor, k.title + labor-leiter(t)) }
      })))
      k.body
    })
}

/// Die Titelzeile des Kopfs in der Breite `b`, messbar (siehe `kopf-satz` in
/// `looks.typ`).
#let kopf-satz(t, titel, k, b) = block(width: b - 36pt * k, labor-zeile(t, titel, k))

// Technisch für MINT und Informatik: Leiste mit Messskala, Monospace-Marken.
#let thema = schul-theme(
  paper: white, ink: luma(25), strong: labor-nacht, muted: luma(100),
  border: luma(200),
  font: ("Fira Sans",), size: 23pt, title-size: 31pt, weight: 600,
  foot-gap: 42pt, foot-cover: true,
  header: labor-kopf, band-height: 14pt + labor-hoehe + 15pt + 14pt,
  title-fill: p => p.ink, footer: labor-fuss, box: "label",
  title-slide: labor-titel, section: labor-abschnitt, back-fill: labor-hell,
  setup: labor-rumpf, card: labor-card, callout: labor-callout, body-position: 38%,
)

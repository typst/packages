// Gemeinsame Bausteine der neun Unterrichts-Themes in diesem Ordner.

#import "../config.typ": margins
#import "../themes.typ": (contrast, datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, stapel,
                       theme, titel-fuss)
#import "../richtung.typ": am-anfang, am-ende, von-rechts
#import "../internal.typ": im-dokument, umgebungs-block
#import "../callouts.typ": *

// ═══════════════════════════════════════════════════════════════════════════
//  Fächer
// ═══════════════════════════════════════════════════════════════════════════

/// Fachfarben nach Kürzel. Ein unbekanntes Fach bekommt das Blau der
/// Mathematik.
#let subject-accents = (
  MA: rgb("#2f6fb5"),
  PH: rgb("#d4572a"),
  IF: rgb("#13866f"),
  CH: rgb("#8b3fa3"),
  BI: rgb("#3f8a2c"),
  NW: rgb("#0e7f8c"),
  DE: rgb("#c0392b"),
  EN: rgb("#b5176d"),
  KLS: rgb("#5b6b7f"),
)

/// Fachnamen nach Kürzel, für die Zeile über dem Titel.
#let subject-names = (
  MA: "Mathematik",
  PH: "Physik",
  IF: "Informatik",
  CH: "Chemie",
  BI: "Biologie",
  NW: "Naturwissenschaften",
  DE: "Deutsch",
  EN: "Englisch",
  KLS: "Klassenleitung",
)

/// Der Klartext eines Inhalts, oder `none`.
#let klartext(v) = {
  if v == none { return none }
  if type(v) == str { return v }
  if type(v) != content { return str(v) }
  if v.func() == [ ].func() { return " " }
  if v.has("text") { return v.text }
  if v.has("children") { return v.children.map(klartext).join(default: "") }
  if v.has("body") { return klartext(v.body) }
  none
}

/// Zerlegt ein Klassenkürzel wie `"MA-07"`, `"PH-7"` oder `"IF-11"`.
#let parse-class(class) = {
  let t = klartext(class)
  let f = if t == none { none } else { t.match(regex("^([A-Z]{2,3})-?0*(\d+)")) }
  if f == none { (subject: none, name: none, year: none) } else {
    let fach = f.captures.at(0)
    (subject: fach, name: subject-names.at(fach, default: none),
     year: int(f.captures.at(1)))
  }
}

/// „Mathematik · Klasse 7“, „Physik · Jahrgang 12“, oder `none`.
#let subject-line(class) = {
  let p = parse-class(class)
  if p.name == none { return none }
  if p.year < 5 or p.year > 13 { return p.name }
  p.name + " · " + (if p.year >= 11 { "Jahrgang " } else { "Klasse " }) + str(p.year)
}

/// Die Fachfarbe zum Klassenkürzel.
#let class-accent(class) = {
  let fach = parse-class(class).subject
  subject-accents.at(if fach == none { "MA" } else { fach }, default: subject-accents.MA)
}

// ═══════════════════════════════════════════════════════════════════════════
//  Bausteine
// ═══════════════════════════════════════════════════════════════════════════

/// Eine gefüllte Marke mit Beschriftung: Nummer, Kürzel, Seitenzahl.
#let marke(body, fill: black, size: 12pt, radius: 1.5pt, font: none,
           weight: 700, width: auto, inset: (x: 0.5em, y: 0.4em), stroke: none,
           text-fill: white) = text(size, box(
  fill: fill, stroke: stroke, radius: radius, inset: inset, width: width,
  align(center, text(fill: text-fill, weight: weight, ..font-args(font),
                     top-edge: "bounds", bottom-edge: "bounds", body))))

/// Harter, versetzter Schatten hinter einem Element natürlicher Größe.
#let schatten(body, abstand: 3pt, fill: black) = context {
  let g = measure(body)
  box(width: g.width + abstand, height: g.height + abstand, {
    place(top + left, dx: abstand, dy: abstand,
          rect(width: g.width, height: g.height, fill: fill, stroke: none))
    place(top + left, body)
  })
}

/// Die Nummer eines Abschnitts als Zahl, oder `none`.
#let abschnitt-nr(s) = {
  let n = s.at("number", default: none)
  if type(n) == array { if n.len() == 0 { none } else { n.last() } } else { n }
}

/// Steht in `v` nichts, was man sähe?
#let leer(v) = v in (none, "", [], [ ])

/// Autor und Datum, wie es unter dem Titel steht.
#let unterzeile(s) = [#{
  s.author
  if s.date != none [ · #datum(s.date) ]
} <ts-title-slide-byline>]

/// Der Untertitel mit seiner Marke, oder nichts.
#let untertitel(s) = [#s.subtitle <ts-title-slide-subtitle>]

/// Das Kürzel des Decks, oder `none`.
#let kuerzel(t) = t.at("class", default: none)

/// Wo der Titel einer Inhaltsfolie beginnt. Bewusst näher an der Kante als
/// der Rand: der Kopf soll das Theme zeigen, nicht den Rumpf verdrängen.
#let kopf-oben = 20pt

/// Breite des Satzspiegels.
#let innen(geo) = { let m = margins(geo); geo.width - m.left - m.right }

// ═══════════════════════════════════════════════════════════════════════════
//  Farben, die sich lesen lassen
// ═══════════════════════════════════════════════════════════════════════════

/// `farbe` als Textfarbe auf `grund`: schrittweise dunkler (auf hellem Grund)
/// oder heller (auf dunklem), bis der Kontrast `ziel` erreicht ist. Was schon
/// reicht, bleibt unverändert.
#let ton(farbe, grund, ziel: 4.5) = {
  let dunkler = contrast(black, grund) > contrast(white, grund)
  let c = farbe
  let i = 0
  while i < 50 and contrast(c, grund) < ziel {
    i += 1
    c = if dunkler { farbe.darken(i * 2%) } else { farbe.lighten(i * 2%) }
  }
  c
}

/// Schriftfarbe auf einer gefüllten Marke: Weiß, wo es lesbar ist, sonst Tinte.
#let auf(farbe) = lesbar(farbe, white, luma(20))

/// Ein Hauch von `farbe` auf dem Papier des Themes; folgt damit auch einer
/// dunklen Palette. `anteil` 6 bis 14 Prozent.
#let hauch(t, farbe, anteil: 7%) = color.mix((t.paper, 100% - anteil), (farbe, anteil), space: rgb)

/// Die Fachfarbe, falls nötig um ein Weniges dunkler, damit weiße Ziffern auf
/// ihr und sie selbst als Text 4,5:1 erreichen. Ein helles `accent:` des Decks
/// (unter 3:1, etwa Gelb) bleibt, wie es ist: dort nehmen `auf` und `ton` die
/// Schrift zurück.
#let fachton(p) = if p.inverted or contrast(p.accent, white) < 3 { p.accent } else {
  ton(p.accent, if contrast(white, p.paper) > 1.5 { white } else { p.paper }, ziel: 4.6)
}

/// Die Farbe eines Kastens in einem `card`- oder `callout`-Zeichner: was das
/// Deck mit `color:` nannte, sonst die Farbe seiner Bedeutung, sonst der Akzent.
///
/// `farben` ordnet Bedeutungen eigene Farben zu, etwa
/// `(warning: callout-colors.danger)`; was fehlt, nimmt `callout-colors`.
#let kasten-farbe(t, k, farben: (:)) = {
  if k.own-color { return k.color }
  let f = if k.meaning == none { auto } else {
    farben.at(k.meaning, default: callout-colors.at(k.meaning, default: auto))
  }
  if f == auto { t.accent } else { f }
}

/// Liegt eine Farbe so nahe am Rot von „Achtung“, dass sich ein roter Kasten
/// neben ihr nicht abhebt? Gemessen wird der Farbton, nicht die Helligkeit.
#let nahe-rot(farbe) = {
  let (_, a, b, _) = oklab(farbe).components()
  let (_, x, y, _) = oklab(callout-colors.danger).components()
  calc.sqrt(calc.pow(a - x, 2) + calc.pow(b - y, 2)) < 0.1
}

/// Das Warngelb, das „Achtung“, „Gefahr“ und „Fehler“ neben einer roten oder
/// orangen Grundfarbe nehmen (`nahe-rot`). Die Schrift darauf ist dunkel.
#let warngelb = rgb("#ffc21a")

/// Farben für die Warnungen, für `kasten-farbe(farben: ..)`: neben einer roten
/// oder orangen Fachfarbe Warngelb, sonst nichts Eigenes.
#let warn-farben(t) = if nahe-rot(t.accent) {
  (warning: warngelb, danger: warngelb, error: warngelb)
} else { (:) }

/// Die Art eines Kastens aus `callout-kinds`, oder `none`. Es zählt, was
/// `kind:` nennt, sonst der Titel: `title: [Achtung]` ist eine Warnung.
#let kasten-art(k) = if k.icon != none { k.icon } else if k.meaning != none and k.meaning in callout-colors { k.meaning }

/// `farbe` als Schrift auf `grund`. Eine, die auf hellem Grund kaum zu sehen
/// ist (unter `grenze`, etwa Gelb), würde beim Abdunkeln oliv; dort steht die
/// Schrift in Tinte, und die Farbe bleibt in Marken, Linien und Flächen.
#let lesefarbe(t, farbe, grund, ziel: 4.5, grenze: 2.2) = {
  let hell = contrast(black, grund) > contrast(white, grund)
  if hell and contrast(farbe, grund) < grenze { t.ink } else { ton(farbe, grund, ziel: ziel) }
}

/// Trägt diese Abschnittsfolie den Verweis zurück zum Verzeichnis? Nur im
/// Kontext.
#let mit-rueckverweis(s) = (s.at("section-back", default: auto) != none
  and query(im-dokument(<typstage-contents>)).len() > 0)

// ═══════════════════════════════════════════════════════════════════════════
//  Marken in der Textzeile
// ═══════════════════════════════════════════════════════════════════════════

/// Die Höhe der Versalien, auf deren Mitte eine Marke sitzt.
///
/// Es gilt die Angabe der Schrift, außer sie liegt weit neben dem Buchstaben:
/// Iowan nennt 1,04 der Schriftgröße, ihr H misst 0,70, und eine Marke säße
/// zu hoch. `schrift` sind Angaben für `text`, falls die Zeile neben der Marke
/// in einer anderen Schrift oder Größe steht als der Ort, an dem gemessen wird;
/// dann zählt immer der Buchstabe.
#let versalhoehe(schrift: (:)) = {
  let hoch(kante, ..a) = measure(text(top-edge: kante, bottom-edge: "baseline", ..a, "H")).height
  let echt = hoch("bounds", ..schrift)
  if schrift.len() > 0 { return echt }
  let genannt = hoch("cap-height")
  if calc.abs((genannt - echt).pt()) > 0.05 * echt.pt() { echt } else { genannt }
}

/// Setzt `zeichen` (Kachel, Kreis, Symbol) in die Textzeile, ohne ihr Höhe zu
/// geben: die Mitte liegt auf halber Versalhöhe der laufenden Schrift, die
/// Zeile bleibt so hoch wie ihr Text. `width` ist der Platz in der Zeile,
/// `auto` die Breite des Zeichens, `schrift` wie bei `versalhoehe`.
#let in-zeile(zeichen, width: auto, schrift: (:)) = context {
  let g = measure(zeichen)
  let versal = versalhoehe(schrift: schrift)
  box(width: if width == auto { g.width } else { width },
      // `start`: in einer Schrift von rechts steht das Zeichen rechts, und der
      // Abstand liegt zum Text hin.
      place(top + start, dy: -(g.height + versal) / 2, zeichen))
}

/// Eine Zeile mit Marke davor; bricht der Text um, hängt er hinter ihr ein.
/// Trägt `body` eine eigene Schrift, nennt `schrift` sie (siehe `versalhoehe`).
#let marken-zeile(zeichen, body, abstand: 0.5em, schrift: (:)) = context {
  let b = measure(zeichen).width + abstand.to-absolute()
  block(above: 0pt, below: 0pt, {
    // `par` ausgeschrieben: ein bloßer Satz in einem Block ist für Typst kein
    // Absatz, und eine `set par`-Regel hinge ihn nicht ein.
    par(hanging-indent: b, first-line-indent: 0pt, justify: false,
        in-zeile(zeichen, width: b, schrift: schrift) + body)
  })
}

/// Ein ganzer Rumpf (auch mit Listen) neben einer Marke: eingerückt um ihre
/// Breite, die Marke auf der Versalhöhe der ersten Zeile.
#let marken-rumpf(zeichen, body, abstand: 0.5em) = context {
  let g = measure(zeichen)
  // Die erste Zeile beginnt an der Oberkante, die ihre Schrift nennt.
  let genannt = measure(text(top-edge: "cap-height", bottom-edge: "baseline", "H")).height
  let b = g.width + abstand.to-absolute()
  let r = von-rechts()
  block(above: 0pt, below: 0pt, width: 100%, inset: if r { (right: b) } else { (left: b) }, {
    place(top + start, dx: if r { b } else { -b }, dy: genannt - (versalhoehe() + g.height) / 2, zeichen)
    body
  })
}

/// Eine Titelzeile, die nur knapp zu lang ist, etwas kleiner statt über zwei
/// Zeilen: neben Karten mit kurzem Titel begänne ihr Text sonst tiefer.
/// Höchstens um ein Achtel; ein längerer Titel bricht um wie sonst.
#let knapp(zeile) = layout(platz => {
  let g = measure(zeile).width
  let f = if g > platz.width and g * 0.875 <= platz.width { platz.width / g * 99.5% } else { 100% }
  if f == 100% { zeile } else { text(size: f / 100% * 1em, zeile) }
})

/// Eine quadratische Kachel mit Ziffer, `size` ist ihre Kantenlänge. `form`
/// zeichnet statt des Quadrats etwas anderes: `form(kante, farbe)`.
#let kachel(body, farbe, size: 1.3em, radius: 0.1em, font: none, schrift: 0.62, weight: 700,
            text-fill: auto, form: none) = context {
  let kante = size.to-absolute()
  box(width: kante, height: kante, {
    if form == none { place(top + left, rect(width: kante, height: kante, fill: farbe, stroke: none, radius: radius)) }
    else { place(top + left, form(kante, farbe)) }
    place(center + horizon, text(size: kante * schrift, weight: weight, ..font-args(font),
      fill: if text-fill == auto { auf(farbe) } else { text-fill }, tracking: 0pt,
      top-edge: "cap-height", bottom-edge: "baseline", body))
  })
}

// ═══════════════════════════════════════════════════════════════════════════
//  Der Kasten unter card und callout
// ═══════════════════════════════════════════════════════════════════════════

/// Wie dick `strich`, ein Wert für `block(stroke: ..)`, an einer Seite ist.
#let strichstaerke(strich, seite) = {
  let achse = if seite in ("left", "right") { "x" } else { "y" }
  if type(strich) == dictionary and strich.keys().any(
      k => k in ("top", "right", "bottom", "left", "x", "y", "rest")) {
    strich = strich.at(seite, default: strich.at(achse, default: strich.at("rest", default: none)))
  }
  if strich == none { return 0pt }
  let dicke = std.stroke(strich).thickness
  if dicke == auto { 1pt } else { dicke }
}

/// Der äußere Kasten einer Karte (`marke: "card"`) oder eines `callout`.
///
/// Jede eigene Darstellung baut ihren Kasten hiermit: die Marke `<ts-card>`
/// bzw. `<ts-callout>` sitzt richtig, eine Regel darauf erreicht Fläche, Rand
/// und Rundung, `side-by-side(equal: true)` stellt die Höhe, und die
/// Blockregeln des Decks gelten innen weiter.
///
/// - `rand`: Platz um die gezeichnete Fläche herum, der zum Kasten zählt
///   (`(top: .., right: .., bottom: .., left: ..)`), für einen Reiter darüber
///   oder einen Schatten. Die Fläche wird um ihn kleiner, der Inhalt auch.
/// - `schatten`: `(abstand, farbe)`, ein harter Schatten nach rechts unten.
///   Den Platz dafür nimmt er sich selbst, dazu die halbe Strichstärke des
///   Rahmens, die er sonst andeckte; `rand` bleibt dafür leer.
/// - `zier`: Inhalt, der ohne Einzug auf der ganzen Kastengröße liegt, mit
///   `place` gesetzt, unter dem Text (Ecke, Klebeband, Reiter).
#let kasten(marke, body, fill: none, stroke: none, radius: 0pt, inset: 14pt,
            width: 100%, rand: (:), schatten: none, zier: none) = {
  let aussen = umgebungs-block()
  let seite(d, n, achse) = d.at(n, default: d.at(achse, default: d.at("rest", default: 0pt)))
  let voll(d) = if type(d) != dictionary { (top: d, right: d, bottom: d, left: d) } else {
    (top: seite(d, "top", "y"), right: seite(d, "right", "x"),
     bottom: seite(d, "bottom", "y"), left: seite(d, "left", "x"))
  }
  let rand = voll(rand)
  let d = if schatten == none { 0pt } else { schatten.at(0) }
  if schatten != none {
    for s in ("right", "bottom") { rand.insert(s, rand.at(s) + d + strichstaerke(stroke, s) / 2) }
  }
  let inset = voll(inset)
  let innen = (:)
  for (s, w) in inset { innen.insert(s, w + rand.at(s)) }
  let stueck = {
    set block(fill: aussen.fill, stroke: aussen.stroke, radius: aussen.radius, height: auto)
    show kasten-marken: set block(height: auto)
    set align(top)
    // Der Inhalt behält die Absatzabstände des Rumpfs; nur zwischen den
    // Bauteilen des Kastens zählt, was hingeschrieben ist.
    block(width: 100%, above: 0pt, below: 0pt, inset: innen, body)
  }
  {
    // Ein negativer `outset` zieht die gezeichnete Fläche nach innen, der
    // Kasten selbst behält seine Größe. So stimmt die Höhe auch mit Schatten.
    set block(fill: fill, stroke: stroke, radius: radius,
              outset: (top: -rand.top, right: -rand.right, bottom: -rand.bottom, left: -rand.left))
    let inhalt = if schatten == none { zier + stueck } else {
      // Der Schatten braucht die Höhe des Kastens: entweder ist sie gesetzt
      // (`equal: true`), dann nennt sie `layout`, oder sie ist die des Texts.
      layout(platz => context {
        let h = if block.height == auto { measure(width: platz.width, stueck).height } else { platz.height }
        let (_, farbe) = schatten
        set rect(fill: farbe, stroke: none, radius: 0pt)
        place(top + left, dx: rand.left + d, dy: h - d, rect(width: platz.width - rand.left - d, height: d))
        place(top + left, dx: platz.width - d, dy: rand.top + d, rect(width: d, height: h - rand.top - d))
        zier
        stueck
      })
    }
    // Fläche und Rand gelten nur diesem Block. Auch `layout` ist für Typst
    // einer: ohne das Zurücknehmen zeichnete er alles ein zweites Mal.
    let innenteil = { set block(fill: none, stroke: none, radius: 0pt, outset: 0pt); inhalt }
    if marke == "card" { [#block(width: width, innenteil) <ts-card>] }
    else { [#block(width: width, innenteil) <ts-callout>] }
  }
}

/// `wert`, oder `vorgabe`, wo das Deck nichts gesagt hat.
#let sonst(wert, vorgabe) = if wert == auto { vorgabe } else { wert }

// ═══════════════════════════════════════════════════════════════════════════
//  Der Rumpf: Listen, Nummern, Tabellen, Code
// ═══════════════════════════════════════════════════════════════════════════

/// Karten nebeneinander in einem gewöhnlichen `grid` werden so hoch wie die
/// höchste: eine Karte mit einer Zeile weniger sieht sonst nach Versehen aus.
///
/// Nur wo jede Zelle allein aus einer Karte oder einem Kasten besteht (Marke
/// `typstage-kasten`), in einer einzigen Zeile, und wo das Raster keine Höhe
/// und keine senkrechte Ausrichtung nennt. `side-by-side` nennt eine; dort
/// entscheidet weiter `equal`. Das neu gebaute Raster hat eine Zeilenhöhe und
/// kommt darum kein zweites Mal hier an.
#let gleich-hoch(it) = {
  let rumpf(c) = if c.has("body") { c.body } else { c }
  let nur-kasten(c) = {
    if c.func() not in (grid.cell, [a b].func(), [].func()) { return false }
    if c.func() == grid.cell and (c.at("rowspan", default: 1) != 1 or c.at("colspan", default: 1) != 1) { return false }
    let teile = (rumpf(c),)
    while teile.len() == 1 and repr(teile.first().func()) == "sequence" {
      teile = teile.first().children.filter(k => repr(k.func()) not in ("space", "parbreak"))
    }
    teile.len() == 2 and teile.first().func() == metadata and teile.first().value == "typstage-kasten"
  }
  let spalten = if type(it.columns) == array { it.columns.len() } else if type(it.columns) == int { it.columns } else { 1 }
  let frei = it.align == auto or (type(it.align) == alignment and it.align.y in (none, top))
  if (it.rows != () or not frei or spalten < 2 or it.children.len() < 2 or it.children.len() > spalten
      or not it.children.all(nur-kasten)) { return it }
  layout(platz => {
    let h = measure(it, width: platz.width).height
    let felder = it.fields()
    let _ = felder.remove("children")
    let _ = felder.remove("rows")
    let _ = felder.remove("label", default: none)
    show kasten-marken: set block(height: h)
    grid(..felder, rows: (h,), ..it.children)
  })
}

/// Zahl und Einheit, dazu „in“ und Einheit im Tabellenkopf („Preis in €“).
#let einheiten = regex("(\\d|\\bin) ([%‰€$]|°C?|(?:km/h|m/s|kWh?|Mio\\.|Mrd\\.|Uhr|Euro|Liter|min|mol|bar|kcal|ha|[kcdmµMGhT]?(?:g|m|l|L|s|A|V|W|J|N|Pa|Hz|B|Ω|eV)|h|t|K)[²³]?(?:[^\\p{L}]|$))")

/// Hält Zahl und Einheit auf einer Zeile. Als `show`-Regel oder um einen
/// Inhalt; Code bleibt, wie er dasteht.
#let mit-einheiten(inhalt) = {
  show einheiten: it => it.text.replace(regex("^(\\d|in) "), m => m.captures.first() + "\u{a0}")
  show raw: it => { show einheiten: it => it; it }
  inhalt
}

/// Der Innenabstand einer Tabelle ausgeschrieben, wie `table` ihn zurückgibt.
#let zellen-abstand(inset) = {
  let (x, y) = (0% + inset.x, 0% + inset.y)
  (left: x, top: y, right: x, bottom: y)
}

/// Hat die Tabelle so viele Spalten, dass ihre Zellen enger werden? Nur solange
/// der Abstand der des Themes ist; eine eigene Angabe des Decks bleibt.
#let enge-tabelle(it, inset) = it.columns.len() >= 6 and it.inset == zellen-abstand(inset)

/// Eine Tabelle mit vielen Spalten bekommt weniger Luft in den Zellen: sonst
/// ragten längere Wörter über ihre Linie.
#let breite-tabelle(it, inset) = {
  if not enge-tabelle(it, inset) { return it }
  let f = it.fields()
  let zellen = f.remove("children")
  let _ = f.remove("label", default: none)
  // Ein fester Abstand bleibt fest: der Kopf mancher Themes ist kleiner gesetzt
  // und stünde mit `em` neben seiner Spalte.
  let x = if inset.x.em == 0 { 6.5pt } else { 0.28em }
  table(..f, inset: (x: x, y: inset.y), ..zellen)
}

/// Die Syntaxfarben für Code, siehe die Datei.
#let code-farben = bytes(read("code.tmTheme"))

/// Die Regeln, die alle neun Themes für den Rumpf brauchen, mit den Formen des
/// einzelnen Themes. Für `setup: (t, body) => rumpf-regeln(t, body, ..)`.
///
/// Was das Deck vor `presentation` selbst gesetzt hat (Listenzeichen,
/// Nummerierung, Tabellenlinien), bleibt; was es im Rumpf setzt, gewinnt
/// ohnehin, weil es weiter innen steht.
///
/// - `marker`: Listenzeichen je Ebene, als Inhalt oder Liste davon.
/// - `nummer`: `n => Inhalt`, das Zeichen einer Aufzählung erster Ebene; steht
///   ohne eigene Höhe in der Zeile. Zweite Ebene: `buchstabe`, `n => Inhalt`.
/// - `table-stroke`, `table-inset`, `table-fill`: wie bei `table`.
/// - `table-head`: Funktion um den Inhalt der ersten Zeile.
/// - `leading`, `abstand`, `list-spacing`, `enum-spacing`: Zeilen, Absätze,
///   Punkte und nummerierte Punkte.
/// - `code`: Funktion um einen Codeblock.
/// - `heading`: Funktion um eine Zwischenüberschrift im Rumpf.
#let rumpf-regeln(t, body, marker: auto, nummer: none, buchstabe: auto,
                  leading: 0.72em, abstand: 1.05em, list-spacing: 0.95em,
                  table-stroke: auto, table-inset: (x: 0.7em, y: 0.62em),
                  table-fill: none, enum-spacing: 1.3em,
                  table-head: it => { set text(weight: 700); set strong(delta: 0); it },
                  code: it => it, heading: it => it) = context {
  let farbe = ton(t.accent, t.paper)
  let eigene-nummer = enum.numbering != "1."
  let eigene-zeichen = list.marker != ([•], [‣], [–])
  // Über `repr`: die Vorgabe ist von keinem hingeschriebenen Strich gleich.
  let eigene-linien = repr(table.stroke) != "1pt + black"
  let eigener-einzug = table.inset != 0% + 5pt
  let bst = if buchstabe == auto {
    n => text(weight: 700, fill: farbe, numbering("a)", n))
  } else { buchstabe }
  let linie = if table-stroke == auto { 0.8pt + t.border } else { table-stroke }
  show: mit-einheiten
  show table: it => breite-tabelle(it, table-inset)
  set par(leading: leading, spacing: abstand)
  set list(spacing: list-spacing, body-indent: 0.6em)
  set enum(spacing: enum-spacing, body-indent: 0.6em)
  set list(marker: marker) if marker != auto and not eigene-zeichen
  // `full: true` nur, um die Ebene zu erkennen: gesetzt wird die letzte Zahl.
  set enum(full: true, numbering: (..n) => {
    let p = n.pos()
    if p.len() == 1 { nummer(p.last()) }
    else if p.len() == 2 { bst(p.last()) }
    else { text(fill: farbe, numbering("i.", p.last())) }
  }) if nummer != none and not eigene-nummer
  set table(stroke: linie) if not eigene-linien
  set table(inset: table-inset) if not eigener-einzug
  set table(fill: table-fill) if table-fill != none and table.fill == none
  show table.cell.where(y: 0): table-head
  // Die Farben der Syntax sind für hellen Grund gemacht. Ein eigenes
  // Farbschema des Decks bleibt.
  set raw(theme: if t.inverted { none } else { code-farben }) if raw.theme == auto
  show grid: gleich-hoch
  show raw.where(block: true): code
  show std.heading: heading
  body
}

/// Ein Theme dieser Familie: Vorgaben, die alle neun teilen.
#let schul-theme(..args) = theme(
  accent: subject-accents.MA,
  surface: white,
  progress: "none",
  // Der Kopf bringt seinen Abstand zum Rumpf schon in `band-height` mit.
  head-gap: 6pt,
  subject-accent: true,
  // Ein einzelner kurzer Satz ist die Aussage der Folie und steht größer.
  short-body: 140%,
  math-font: ("Fira Math",),
  // Der farbige Reiter einer Karte steht in der Fachfarbe, nicht in Schwarz.
  derive: p => { let c = fachton(p); (accent: c, strong: c) },
  ..args,
)

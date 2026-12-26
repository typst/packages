// Die vierzehn Themes, wie sie bis 0.6.0 aussahen. Veraltet.
//
// Erreichbar als `themes.legacy.<name>` oder `theme: "legacy.<name>"`, damit ein
// Deck von früher sein Bild behalten kann. Hier wird nichts mehr weiterentwickelt:
// neue Schlüssel, neue Kästen und Korrekturen am Bild gehören in `looks/`.
//
// Die Datei steht für sich. Ihre Bausteine sind Kopien und keine Importe aus
// `looks/gemein.typ`, damit eine Änderung dort diese Bilder nicht mitnimmt.
// Gemeinsam sind nur die Fächer, denn deren Farbe kommt ohnehin von
// `presentation(class: ..)`.

#import "config.typ": margins
#import "themes.typ": (datum, ebenen-groesse, ebenen-pfad, eingepasst, font-args, grund, lesbar,
                       stapel, theme, titel-fuss, zierlinie, by-line)
#import "richtung.typ": am-anfang, am-ende
#import "looks/gemein.typ": klartext, parse-class, subject-accents, subject-line

// ═══════════════════════════════════════════════════════════════════════════
//  Die fünf allgemeinen: Titel- und Abschnittsfolien
// ═══════════════════════════════════════════════════════════════════════════
//
// `default` braucht keine eigenen: seine stehen in `themes.typ` und sind die
// Vorgabe von `theme()`.

// ── lesson ─────────────────────────────────────────────────────────────────

/// Centered and large, with an accent band across the full width.
#let lesson-title-slide(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  place(top + left, {
    set rect(fill: t.accent, stroke: none)
    [#rect(width: 100%, height: 12pt * k) <ts-title-slide-band>]
  })
  place(center + horizon, dy: -10pt * k, block(width: geo.width - 2 * m.left, eingepasst(
    geo.height - 2 * titel-fuss(geo), geo.width - 2 * m.left, f => {
    set align(center)
    stapel(
      text(..font-args(t.title-font), size: 38pt * k * f, weight: "bold",
           fill: lesbar(t.paper, t.strong, t.ink),
           [#s.title <ts-title-slide-title>]),
      14pt * k,
      zierlinie(130pt * k, 3pt * k, t.accent, "title"),
      14pt * k,
      text(size: 18pt * k, fill: t.muted, [#s.subtitle <ts-title-slide-subtitle>]),
    )
  })))
  place(bottom + center, dy: -m.bottom, by-line(t, s, k))
}

/// Tinted background, wide accent bar along the start edge.
#let lesson-section(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let balken = 16pt * k
  // The tinted ground of the section slide. Lightened on a light palette,
  // darkened on a dark one, the same switch `card` and `callout` make: an
  // accent lightened by 88 percent is nearly white, and a full-bleed white
  // section slide in the middle of a dark deck is a flash, not a pause.
  grund(if t.inverted { t.accent.darken(72%) } else { t.accent.lighten(88%) },
        "section")
  am-anfang(top, none, {
    set rect(fill: t.accent, stroke: none)
    [#rect(width: balken, height: 100%) <ts-section-slide-bar>]
  })
  let d = s.at("depth", default: 1)
  let eltern = s.at("parents", default: ())
  let boden = if t.inverted { t.accent.darken(72%) } else { t.accent.lighten(88%) }
  am-anfang(horizon, m, dx: balken,
    block(width: geo.width - 2 * m.left - balken, {
      let titel = text(..font-args(t.title-font),
           size: ebenen-groesse(32pt, d, k), weight: "bold",
           fill: lesbar(boden, t.strong, t.ink),
           [#s.title <ts-section-slide-title>])
      // At depth 1 the title stands as bare as before. No `block` around it:
      // in the PDF that changes nothing, but in the HTML it adds a group and
      // fourteen bytes, and the deck of yesterday is then no longer the deck
      // of today.
      if eltern.len() == 0 { titel } else {
        stapel(ebenen-pfad(eltern, boden, t, k, t.strong, t.ink), 8pt * k, titel)
      }
    }))
}

// ── night ──────────────────────────────────────────────────────────────────

/// Everything in the middle, nothing at the edge: in a dark room you only
/// see the bright spots anyway.
#let night-title-slide(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  place(center + horizon, block(width: geo.width * 0.74, eingepasst(
    geo.height - 2 * titel-fuss(geo), geo.width * 0.74, f => {
    set align(center)
    stapel(
      text(..font-args(t.title-font), size: 40pt * k * f, weight: "bold",
           fill: t.ink, [#s.title <ts-title-slide-title>]),
      16pt * k,
      zierlinie(90pt * k, 2pt * k, t.accent, "title"),
      16pt * k,
      text(size: 17pt * k, fill: t.muted, [#s.subtitle <ts-title-slide-subtitle>]),
    )
  })))
  place(bottom + center, dy: -m.bottom, by-line(t, s, k))
}

/// Two accent lines, with the title in the accent color between them.
#let night-section(t, s, geo) = {
  let k = geo.scale
  let d = s.at("depth", default: 1)
  let eltern = s.at("parents", default: ())
  grund(t.paper, "section")
  place(center + horizon, block(width: geo.width * 0.56, {
    set align(center)
    let teile = (
      zierlinie(100%, 1pt * k, t.accent, "section"),
      18pt * k,
      text(..font-args(t.title-font), size: ebenen-groesse(30pt, d, k),
           weight: "bold", fill: t.accent, [#s.title <ts-section-slide-title>]),
      18pt * k,
      zierlinie(100%, 1pt * k, t.accent, "section"),
    )
    if eltern.len() > 0 {
      teile = (ebenen-pfad(eltern, t.paper, t, k, t.accent, t.ink), 14pt * k) + teile
    }
    stapel(..teile)
  }))
}

// ── plain ──────────────────────────────────────────────────────────────────

/// Only text, at the start edge, far down. No stroke, no surface, no color.
#let plain-title-slide(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  am-anfang(top, m, dy: geo.height * 0.42, block(width: geo.width * 0.7, eingepasst(
    geo.height - geo.height * 0.42 - titel-fuss(geo), geo.width * 0.7, f => {
    stapel(
      text(..font-args(t.title-font), size: 30pt * k * f,
           fill: lesbar(t.paper, t.strong, t.ink),
           tracking: 0.3pt * k, [#s.title <ts-title-slide-title>]),
      12pt * k,
      text(size: 15pt * k, fill: t.muted, [#s.subtitle <ts-title-slide-subtitle>]),
    )
  })))
  am-anfang(bottom, m, dy: -m.bottom,
    text(size: 10pt * k, fill: t.muted, [#{
      s.author
      if s.date != none [ · #datum(s.date) ]
    } <ts-title-slide-byline>]))
}

/// The title sits where the slide title would otherwise stand, just at
/// half height.
#let plain-section(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let d = s.at("depth", default: 1)
  let eltern = s.at("parents", default: ())
  grund(t.paper, "section")
  am-anfang(horizon, m, block(width: geo.width * 0.7, {
    let teile = (
      text(..font-args(t.title-font), size: ebenen-groesse(26pt, d, k),
           fill: lesbar(t.paper, t.strong, t.ink),
           tracking: 0.3pt * k, [#s.title <ts-section-slide-title>]),
      11pt * k,
      zierlinie(40pt * k, 0.8pt * k, t.muted, "section"),
    )
    if eltern.len() > 0 {
      teile = (ebenen-pfad(eltern, t.paper, t, k, t.strong, t.ink), 9pt * k) + teile
    }
    stapel(..teile)
  }))
}

// ── editorial ──────────────────────────────────────────────────────────────

/// A title page: two hairlines, the title between them, the subtitle in
/// italics below.
#let editorial-title-slide(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  place(center + horizon, dy: -8pt * k, block(width: geo.width * 0.68, eingepasst(
    geo.height - 2 * titel-fuss(geo), geo.width * 0.68, f => {
    set align(center)
    stapel(
      zierlinie(64pt * k, 0.9pt * k, t.accent, "title"),
      18pt * k,
      text(..font-args(t.title-font), size: 34pt * k * f,
           fill: lesbar(t.paper, t.strong, t.ink),
           tracking: 0.5pt * k, [#s.title <ts-title-slide-title>]),
      12pt * k,
      text(size: 16pt * k, style: "italic", fill: t.muted,
           [#s.subtitle <ts-title-slide-subtitle>]),
      20pt * k,
      zierlinie(64pt * k, 0.9pt * k, t.accent, "title"),
    )
  })))
  place(bottom + center, dy: -m.bottom,
    text(size: 11pt * k, fill: t.muted, tracking: 1.4pt * k, [#upper({
      s.author
      if s.date != none [ · #datum(s.date) ]
    }) <ts-title-slide-byline>]))
}

/// Full-bleed surface in the primary color, title in paper color on top.
#let editorial-section(t, s, geo) = {
  let k = geo.scale
  let d = s.at("depth", default: 1)
  let eltern = s.at("parents", default: ())
  grund(t.strong, "section")
  place(center + horizon, block(width: geo.width * 0.7, {
    set align(center)
    let teile = (
      zierlinie(44pt * k, 0.9pt * k, t.accent, "section"),
      20pt * k,
      text(..font-args(t.title-font), size: ebenen-groesse(30pt, d, k),
           fill: lesbar(t.strong, t.paper, t.ink, white),
           tracking: 0.5pt * k, [#s.title <ts-section-slide-title>]),
    )
    if eltern.len() > 0 {
      teile = (ebenen-pfad(eltern, t.strong, t, k, t.paper, t.ink, white),
               16pt * k) + teile
    }
    stapel(..teile)
  }))
}

// ═══════════════════════════════════════════════════════════════════════════
//  Die fünf allgemeinen
// ═══════════════════════════════════════════════════════════════════════════

/// Die fünf allgemeinen Themes der Fassungen bis 0.6.0.
#let grund-themes = (
  // The talk in a bright hall. The look typstage has always had, and the
  // default: dark title bar, orange progress.
  default: theme(),

  // The classroom. Larger text, no bar: the title sits on the paper and
  // is underlined by a bold stroke; below, a marker travels along its
  // track, so the class can see how far into the lesson they are.
  // Modeled on German maths textbooks. The colors were not chosen but
  // measured from a sample page of "Fundamente der Mathematik" (Cornelsen,
  // 10th grade): the vermilion of the headings and the note boxes, the
  // cyan blue of the examples and the header line, plus the two tints.
  // What carries meaning there is neither size nor boldness, but *color
  // as meaning*: warm for "this you must know", cool for "this is what it
  // looks like". That is why the heading here is smaller than before and
  // the line beneath it a hairline instead of a bar.
  lesson: theme(
    paper: white,
    ink: rgb("#16181c"),
    // Slightly deeper than the measured #d8391a: on a screen a vermilion
    // glows stronger than on paper.
    strong: rgb("#c1361c"),
    accent: rgb("#2b7fb8"),
    muted: rgb("#767b84"),
    // The tint of the note box. Measured it was #fdf0df; on a slide such
    // a box covers many times the area it has in the book, and the same
    // saturation quickly looks garish there. Hence lighter.
    surface: rgb("#fdf6ee"),
    border: rgb("#f0e2d2"),
    font: ("Source Sans 3", "Source Sans Pro", "Open Sans", "DejaVu Sans"),
    size: 20pt,
    title-size: 24pt,
    // Semibold instead of bold. The heading already stands in its own
    // color and its own size; boldness would be a third signal for the
    // same thing.
    weight: 600,
    // Written as the palette's `strong` rather than as the color itself. The
    // value is the same one; said this way the heading follows into any
    // palette instead of staying vermilion on a dark ground.
    title-fill: p => lesbar(p.paper, p.strong, p.ink),
    // No line under the title. In the book, the colored line belongs to
    // the page's running header, not to the heading; placed underneath it
    // turns two things into one in two colors. The heading carries its
    // hierarchy in its color; it needs nothing more.
    rule-size: 0pt,
    head-gap: 26pt,
    // Header instead of footer: slide number on the left, section on the
    // right, a hairline underneath, exactly like the running header of a
    // textbook page. That drops both at the bottom. The number already
    // stands at the top, and the traveling progress stroke never
    // explained anything the header does not say better: it names the
    // chapter you are in, not merely the fraction.
    header: "run",
    // The hairline under the running header. Same value as the default, said
    // out loud so it follows a palette.
    rule-fill: p => p.accent,
    footer: "none",
    progress: "none",
    box: "label",
    title-slide: lesson-title-slide,
    section: lesson-section,
  ),

  // The dimmed room. Deep background, light text, cool accent; the
  // progress sits as a thin line along the top edge, where it does not
  // dazzle.
  night: theme(
    paper: rgb("#0f1319"),
    ink: rgb("#e6ebf2"),
    strong: rgb("#2c3644"),
    accent: rgb("#5ec8f2"),
    muted: rgb("#8f9bab"),
    surface: rgb("#1a212b"),
    border: rgb("#2e3947"),
    inverted: true,
    font: ("Inter", "Helvetica Neue", "DejaVu Sans"),
    size: 19pt,
    title-size: 24pt,
    header: "plain",
    // The cyan carries the title on the deck's own dark ground, 9.77 to 1.
    // On an inverted slide the ground becomes this palette's ink, and there
    // the same cyan measures 1.59 to 1 -- the pairing the contrast report
    // lists as night's failing one. So it is asked for rather than named, and
    // on the dark ground the answer is still the cyan, byte for byte.
    title-fill: p => lesbar(p.paper, p.accent, p.ink),
    head-gap: 16pt,
    footer: "number",
    progress: "top",
    title-slide: night-title-slide,
    section: night-section,
  ),

  // As little as possible. White, black, one gray: no color, no surface,
  // no progress. The title is small and leaves the body plenty of room;
  // what you see is the content.
  plain: theme(
    paper: white,
    ink: black,
    strong: luma(12%),
    accent: luma(12%),
    muted: luma(55%),
    surface: white,
    border: luma(86%),
    font: ("Helvetica Neue", "Arial", "DejaVu Sans"),
    size: 18pt,
    title-size: 17pt,
    weight: "medium",
    tracking: 0.8pt,
    header: "plain",
    // luma(30%) written as a step off the ink, because `black.lighten(30%)`
    // *is* luma(30%) to the byte. On a dark palette the same expression walks
    // the other way and lifts the title off the ground instead of sinking it.
    title-fill: p => p.ink.lighten(30%),
    head-gap: 34pt,
    foot-gap: 20pt,
    footer: "number",
    progress: "none",
    title-slide: plain-title-slide,
    section: plain-section,
  ),

  // With character: laid paper, an old-style serif, hairlines. The title
  // sits above a fine line, the page number centered under a second one:
  // a book, not a slide.
  editorial: theme(
    paper: rgb("#f7f2e6"),
    ink: rgb("#2a2622"),
    strong: rgb("#7b2d26"),
    accent: rgb("#b4894a"),
    muted: rgb("#8a7f70"),
    surface: rgb("#fffdf7"),
    border: rgb("#ded2ba"),
    font: ("Iowan Old Style", "Charter", "Libertinus Serif"),
    title-font: ("Optima", "Palatino", "Libertinus Serif"),
    // 20pt, not 18pt. Nominally, editorial was tied with plain as the
    // smallest theme, but in reality it was the smallest by far: Iowan
    // sets its x-height at 0.48 of the font size, Inter at 0.55. Measured
    // on a rendered "x", that was 8.64pt against 10.44pt in night and
    // 11.64pt in default, so a quarter smaller than the largest theme,
    // even though the number next to it differed by only six points. At
    // 20pt it is 9.60pt, the same as in lesson (9.72pt). The title grows
    // along with it, otherwise its ratio to the body would fall from 1.33
    // to 1.2.
    size: 20pt,
    title-size: 26pt,
    weight: "regular",
    tracking: 0.5pt,
    header: "plain",
    title-fill: p => lesbar(p.paper, p.strong, p.ink),
    rule-size: 0.9pt,
    rule-fill: p => p.border,
    head-gap: 22pt,
    foot-gap: 30pt,
    footer: "center",
    footer-rule: 0.7pt,
    progress: "none",
    title-slide: editorial-title-slide,
    section: editorial-section,
  ),
)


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

/// Ein Theme dieser Familie: Vorgaben, die alle neun teilen.
#let schul-theme(..args) = theme(
  accent: subject-accents.MA,
  surface: white,
  progress: "none",
  // Der Kopf bringt seinen Abstand zum Rumpf schon in `band-height` mit.
  head-gap: 6pt,
  subject-accent: true,
  math-font: ("Fira Math",),
  // Der farbige Reiter einer Karte steht in der Fachfarbe, nicht in Schwarz.
  derive: p => (strong: p.accent),
  ..args,
)

// ═══════════════════════════════════════════════════════════════════════════
//  klar: Linien statt Flächen, quadratische Marken, viel Weißraum
// ═══════════════════════════════════════════════════════════════════════════

#let klar-kachel(body, t, size: 12pt) = marke(body, fill: t.accent, size: size,
  width: 1.65em, inset: (x: 0.3em, y: 0.42em))

#let klar-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: kopf-oben * k, block(width: innen(geo), {
    block(below: 8pt * k, titel)
    line(length: 100%, stroke: 0.9pt * k + t.border)
  }))
}

#let klar-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -14pt * k,
    [#klar-kachel(str(d.slide.number), t, size: 15pt * k) <ts-slide-number>])
}

#let klar-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  let zeile = subject-line(kuerzel(t))
  am-anfang(top, m, dy: geo.height * 0.27, block(width: innen(geo), eingepasst(
    geo.height - geo.height * 0.27 - titel-fuss(geo), innen(geo), f => {
    grid(columns: (1fr, auto), column-gutter: 24pt * k,
      align: (left + bottom, right + bottom),
      stack(spacing: 14pt * k,
        if zeile != none {
          text(14pt * k, weight: 600, tracking: 0.14em, fill: t.accent, upper(zeile))
        },
        text(..font-args(t.title-font), 46pt * k * f, weight: 700, fill: t.ink,
             [#s.title <ts-title-slide-title>]),
      ),
      if kuerzel(t) != none {
        marke(kuerzel(t), fill: t.accent, size: 20pt * k, inset: (x: 0.6em, y: 0.45em))
      },
    )
    v(16pt * k)
    line(length: 100%, stroke: 1pt * k + t.border)
    v(16pt * k)
    text(21pt * k, fill: t.muted, untertitel(s))
  })))
  am-anfang(bottom, m, dy: -m.bottom, text(13pt * k, fill: t.muted, unterzeile(s)))
}

#let klar-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "section")
  let n = abschnitt-nr(s)
  am-anfang(horizon, m, block(width: innen(geo), {
    grid(columns: (auto, 1fr), column-gutter: 22pt * k, align: horizon,
      if n != none { klar-kachel(str(n), t, size: 30pt * k) }
      else { box(width: 30pt * k, height: 30pt * k, fill: t.accent) },
      text(..font-args(t.title-font), ebenen-groesse(38pt, s.at("depth", default: 1), k),
           weight: 700, fill: t.ink, [#s.title <ts-section-slide-title>]),
    )
    v(18pt * k)
    line(length: 100%, stroke: 1pt * k + t.border)
  }))
}

// ═══════════════════════════════════════════════════════════════════════════
//  atlas: Titelkarte in der Fachfarbe, runde Ecken, wie ein Schulbuch
// ═══════════════════════════════════════════════════════════════════════════

#let atlas-kachel(body, t, size: 12pt) = marke(body, fill: t.accent, size: size,
  radius: 0.35em, width: 1.75em, inset: (x: 0.3em, y: 0.45em))

/// Die Fläche in der Fachfarbe mit den beiden hellen Kreisen.
#let atlas-karte(t, breite, hoehe, k, radius: 12pt, gross: 1) = block(
  width: breite, height: hoehe, fill: t.accent, radius: radius * k, clip: true, {
    place(top + right, dx: 40pt * k * gross, dy: -60pt * k * gross,
          circle(radius: 80pt * k * gross, fill: white.transparentize(88%)))
    place(bottom + right, dx: -120pt * k * gross, dy: 30pt * k * gross,
          circle(radius: 40pt * k * gross, fill: white.transparentize(90%)))
  })

#let atlas-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  // Ein Titel über mehrere Zeilen macht die Karte höher (`titel-mehr`).
  let h = 46pt * k + s.at("title-extra", default: 0pt)
  am-anfang(top, m, dy: 14pt * k, {
    atlas-karte(t, innen(geo), h, k, radius: 9pt)
    place(top + left, block(width: innen(geo), height: h, inset: (x: 20pt * k),
                            align(left + horizon, titel)))
  })
}

#let atlas-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -14pt * k,
    [#atlas-kachel(str(d.slide.number), t, size: 15pt * k) <ts-slide-number>])
}

#let atlas-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  let h = geo.height * 0.56
  let zeile = subject-line(kuerzel(t))
  am-anfang(top, m, dy: m.top, {
    atlas-karte(t, innen(geo), h, k, radius: 14pt, gross: 1.8)
    place(top + left, block(width: innen(geo), height: h,
                            inset: (x: 30pt * k, y: 28pt * k),
      // Unten bündig über `align`, nicht über `rows: 100%`: das Raster soll
      // seine eigene Höhe haben, sonst gäbe es nichts zu messen.
      align(bottom, eingepasst(h - 56pt * k, innen(geo) - 60pt * k, f => grid(columns: (1fr, auto), column-gutter: 20pt * k,
        align: (left + bottom, right + bottom),
        stack(spacing: 14pt * k,
          if zeile != none {
            text(14pt * k, weight: 600, tracking: 0.1em,
                 fill: white.transparentize(15%), upper(zeile))
          },
          text(..font-args(t.title-font), 46pt * k * f, weight: 700, fill: white,
               [#s.title <ts-title-slide-title>]),
        ),
        if kuerzel(t) != none {
          box(fill: white, radius: 0.35em, inset: (x: 0.65em, y: 0.45em),
              text(19pt * k, weight: 700, fill: t.accent, top-edge: "cap-height",
                   bottom-edge: "baseline", kuerzel(t)))
        },
      )))))
  })
  am-anfang(top, m, dy: m.top + h + 26pt * k, dx: 30pt * k,
    text(22pt * k, weight: 600, fill: t.accent, untertitel(s)))
  am-anfang(bottom, m, dy: -m.bottom, dx: 30pt * k,
    text(13pt * k, fill: t.muted, unterzeile(s)))
}

#let atlas-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.accent, "section")
  place(top + right, dx: 60pt * k, dy: -90pt * k,
        circle(radius: 170pt * k, fill: white.transparentize(88%)))
  place(bottom + left, dx: 260pt * k, dy: 60pt * k,
        circle(radius: 90pt * k, fill: white.transparentize(90%)))
  let n = abschnitt-nr(s)
  am-anfang(horizon, m, dx: 30pt * k, block(width: innen(geo) - 60pt * k, stack(
    spacing: 18pt * k,
    if n != none {
      box(fill: white, radius: 0.35em, inset: (x: 0.55em, y: 0.45em),
          text(20pt * k, weight: 700, fill: t.accent, top-edge: "cap-height",
               bottom-edge: "baseline", str(n)))
    },
    text(..font-args(t.title-font), ebenen-groesse(40pt, s.at("depth", default: 1), k),
         weight: 700, fill: white, [#s.title <ts-section-slide-title>]),
    box(width: 46pt * k, height: 4pt * k, fill: white, radius: 2pt * k),
  )))
}

// ═══════════════════════════════════════════════════════════════════════════
//  skizze: Handschrift, Titel auf Klebeband, Kürzel als schräger Zettel
// ═══════════════════════════════════════════════════════════════════════════

// Bewusst ohne Ersatzschrift: fehlt Playpen Sans oder SF Pro Rounded, meldet
// Typst das als Warnung ("unknown font family"), statt eine andere Schrift
// unterzuschieben, die niemand ausgesucht hat.
#let skizze-schrift = "Playpen Sans"
#let zettel-gelb = rgb("#ffe27a")

/// Klebeband mit gezackten Enden, `z` Zacken hoch.
#let klebeband(breite, hoehe, fill, zacke: 3pt, z: 6) = {
  let dy = hoehe / z
  let links = range(z + 1).map(i => (if calc.even(i) { 0pt } else { zacke }, i * dy))
  let rechts = range(z + 1).rev().map(i => (breite - (if calc.even(i) { 0pt } else { zacke }), i * dy))
  polygon(fill: fill, stroke: none, ..links, ..rechts)
}

/// Die Nummer als handgezeichnet wirkender Klecks.
#let klecks(body, t, size: 12pt) = text(size, box(width: 2em, height: 2em,
  rotate(-6deg, box(width: 100%, height: 100%, fill: t.accent,
    radius: (top-left: 55%, top-right: 45%, bottom-right: 60%, bottom-left: 40%),
    align(center + horizon, rotate(6deg, text(font: skizze-schrift, 0.85em,
                                              top-edge: "bounds", bottom-edge: "bounds", weight: 700, fill: white, body)))))))

/// Ein Titel auf Klebeband, leicht schräg. `breite` ist der Platz, den er hat:
/// ohne sie misst `measure` den ungebrochenen Titel, und das Band wurde so
/// lang wie eine einzige Zeile und nur eine hoch.
///
/// Über mehrere Zeilen bekommt der Titel genau diese Breite: das Drehen reicht
/// ihm sonst ein paar Punkte mehr, er bricht anders um als gemessen, und das
/// Band passt wieder nicht.
#let auf-band(inhalt, fill, k, breite) = context {
  let g = measure(inhalt, width: breite)
  let zeilen = calc.max(1, int(calc.round(g.height / measure(inhalt).height)))
  box(rotate(-1deg, reflow: true, box({
    place(top + left, dx: -0.5em, dy: 0.3em,
          klebeband(g.width + 1em, g.height + 0.1em, fill, zacke: 4pt * k,
                    z: 6 * zeilen))
    if g.height > measure(inhalt).height + 0.5pt { box(width: breite, inhalt) } else { inhalt }
  })))
}

/// Wie viel der Titel auf Klebeband von der Satzbreite abgibt.
#let skizze-abzug = 4pt

#let skizze-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  let b = innen(geo) - skizze-abzug * k
  am-anfang(top, m, dy: kopf-oben * k, dx: 8pt * k,
    block(width: b, auf-band(titel, t.accent.lighten(80%), k, b)))
}

#let skizze-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -10pt * k,
    [#klecks(str(d.slide.number), t, size: 15pt * k) <ts-slide-number>])
}

#let skizze-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  let zeile = subject-line(kuerzel(t))
  if kuerzel(t) != none {
    am-ende(top, m, dy: m.top + 6pt * k, rotate(4deg, reflow: true, box(
      fill: t.accent, inset: (x: 0.8em, top: 0.75em, bottom: 0.65em),
      text(font: skizze-schrift, 22pt * k, weight: 700, fill: white, kuerzel(t)))))
  }
  am-anfang(top, m, dy: geo.height * 0.28, dx: 10pt * k, block(width: innen(geo) * 0.8, eingepasst(
    geo.height - geo.height * 0.28 - titel-fuss(geo), innen(geo) * 0.8, f => {
    if zeile != none {
      text(font: skizze-schrift, 16pt * k, weight: 500, fill: t.accent, zeile)
      v(18pt * k)
    }
    auf-band(text(font: skizze-schrift, 44pt * k * f, weight: 700, fill: t.ink,
                  [#s.title <ts-title-slide-title>]), t.accent.lighten(80%), k,
             innen(geo) * 0.8 + 12pt * k)
    v(26pt * k)
    text(21pt * k, fill: t.muted, untertitel(s))
  })))
  am-anfang(bottom, m, dy: -m.bottom, dx: 10pt * k,
    text(font: skizze-schrift, 13pt * k, fill: t.muted, unterzeile(s)))
}

#let skizze-abschnitt(t, s, geo) = {
  let k = geo.scale
  grund(t.paper, "section")
  let n = abschnitt-nr(s)
  place(center + horizon, rotate(-2deg, box(width: geo.width * 0.6, {
    block(width: 100%, fill: zettel-gelb.lighten(45%),
          stroke: 1pt * k + zettel-gelb.darken(25%), radius: 2pt * k,
          inset: (x: 34pt * k, top: 40pt * k, bottom: 36pt * k), {
      let titel = text(font: skizze-schrift,
        ebenen-groesse(36pt, s.at("depth", default: 1), k), weight: 700,
        fill: t.ink, [#s.title <ts-section-slide-title>])
      // Klecks und Titel in einer Zeile, auf die Mitte der Versalhöhe
      // gestellt: der Titel misst von Versalhöhe bis Grundlinie (Vorgabe von
      // `text`), der Klecks ist ein Kasten, und `horizon` legt beider Mitten
      // aufeinander.
      align(center, if n == none { titel } else {
        grid(columns: 2, column-gutter: 16pt * k, align: horizon,
             klecks(str(n), t, size: 20pt * k), titel)
      })
    })
    place(top + center, dy: -12pt * k,
          klebeband(110pt * k, 24pt * k, t.accent.lighten(70%).transparentize(15%),
                    zacke: 4pt * k))
  })))
}

// ═══════════════════════════════════════════════════════════════════════════
//  labor: umrandete Leiste mit Messskala, Monospace-Marken
// ═══════════════════════════════════════════════════════════════════════════

#let labor-mono = "Fira Code"
#let labor-nacht = rgb("#1c2230")

#let labor-tag(body, t, fill: auto, size: 12pt) = marke(body,
  fill: if fill == auto { t.accent } else { fill }, size: size, font: labor-mono,
  weight: 600, inset: (x: 0.45em, y: 0.38em))

/// Die Messskala: kurze Striche, jeder fünfte länger.
#let skala(breite, k, farbe: luma(160), abstand: 8.5pt) = box(width: breite, height: 7pt * k, {
  let a = abstand * k
  for i in range(0, int(breite / a) + 1) {
    place(left + top, dx: i * a, line(start: (0pt, 0pt),
      end: (0pt, if calc.rem(i, 5) == 0 { 7pt * k } else { 3.5pt * k }),
      stroke: 0.6pt * k + farbe))
  }
})

/// Die zwei Schrägstriche und der Titel daneben.
#let labor-zeile(t, titel, k) = grid(columns: (auto, 1fr), column-gutter: 0.4em,
  align: horizon,
  text(font: labor-mono, t.title-size * 0.85 * k, weight: 500, fill: t.accent, "//"),
  titel)

#let labor-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  let b = innen(geo)
  am-anfang(top, m, dy: 14pt * k, {
    block(width: b, height: 44pt * k + s.at("title-extra", default: 0pt),
          stroke: 1.2pt * k + labor-nacht,
          radius: 3pt * k, inset: (x: 16pt * k),
      align(left + horizon, labor-zeile(t, titel, k)))
  })
}

#let labor-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -14pt * k,
    [#labor-tag([#d.slide.number/#d.slide.total], t, size: 15pt * k) <ts-slide-number>])
}

#let labor-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let b = innen(geo)
  grund(t.paper, "title")
  let zeile = subject-line(kuerzel(t))
  am-anfang(top, m, dy: geo.height * 0.2, block(width: b, eingepasst(
    geo.height - geo.height * 0.2 - titel-fuss(geo), b, f => {
    block(width: b, stroke: 1.4pt * k + labor-nacht, radius: 4pt * k,
          inset: (x: 26pt * k, y: 24pt * k), grid(
      columns: (1fr, auto), column-gutter: 20pt * k,
      align: (left + horizon, right + horizon),
      stack(spacing: 16pt * k,
        if zeile != none {
          text(font: labor-mono, 14pt * k, weight: 500, tracking: 0.04em,
               fill: t.accent, upper(zeile.replace(" · ", " / ")))
        },
        text(..font-args(t.title-font), 42pt * k * f, weight: 600, fill: t.ink,
             [#s.title <ts-title-slide-title>]),
      ),
      if kuerzel(t) != none { labor-tag(kuerzel(t), t, size: 20pt * k) },
    ))
    v(-1pt * k)
    skala(b, k)
    v(24pt * k)
    text(21pt * k, fill: t.muted, {
      text(font: labor-mono, fill: t.accent, "// ")
      untertitel(s)
    })
  })))
  am-anfang(bottom, m, dy: -m.bottom,
    text(font: labor-mono, 12pt * k, fill: t.muted, unterzeile(s)))
}

#let labor-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(labor-nacht, "section")
  let n = abschnitt-nr(s)
  // Das Raster eines Datenblatts, ganz leise.
  place(top + left, rect(width: 100%, height: 100%, stroke: none,
    fill: tiling(size: (24pt * k, 24pt * k),
      place(dx: 11.4pt * k, dy: 11.4pt * k, circle(radius: 0.6pt * k, fill: white.transparentize(82%))))))
  let hell = t.accent.lighten(35%)
  am-anfang(horizon, m, block(width: innen(geo), stack(spacing: 16pt * k,
    text(font: labor-mono, 18pt * k, weight: 500, fill: hell,
         if n != none { "// " + (if n < 10 { "0" } else { "" }) + str(n) } else { "//" }),
    text(..font-args(t.title-font), ebenen-groesse(40pt, s.at("depth", default: 1), k),
         weight: 600, fill: white, [#s.title <ts-section-slide-title>]),
  )))
  am-anfang(bottom, m, dy: -m.bottom - 24pt * k,
    skala(innen(geo), k, farbe: white.transparentize(55%)))
}

// ═══════════════════════════════════════════════════════════════════════════
//  kontur: dicke Rahmen, harte Schatten, fette Versalien
// ═══════════════════════════════════════════════════════════════════════════

#let kontur-tinte = luma(15)

/// Versalien mit echtem ẞ.
///
/// Am Inhalt und nicht an seinem Klartext: der kennt keine Formel, kein
/// Anführungszeichen und keinen Umbruch, und was er nicht kennt, fiel ohne ein
/// Wort aus dem Titel heraus.
#let versal(body) = {
  show "ß": "ẞ"
  upper(body)
}

#let kontur-kachel(body, t, size: 12pt) = schatten(
  marke(body, fill: t.accent, size: size, radius: 0pt, font: t.title-font,
        stroke: 1.4pt * (size / 12pt) + kontur-tinte, width: 1.75em,
        inset: (x: 0.3em, y: 0.42em)),
  abstand: 3pt * (size / 12pt), fill: kontur-tinte)

#let kontur-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: kopf-oben * k, block(width: innen(geo), {
    block(below: 7pt * k, upper(titel))
    line(length: 100%, stroke: 3.5pt * k + kontur-tinte)
  }))
}

#let kontur-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -14pt * k,
    [#kontur-kachel(str(d.slide.number), t, size: 15pt * k) <ts-slide-number>])
}

#let kontur-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  let zeile = subject-line(kuerzel(t))
  am-anfang(top, m, dy: geo.height * 0.22, block(width: innen(geo), eingepasst(
    geo.height - geo.height * 0.22 - titel-fuss(geo), innen(geo), f => {
    grid(columns: (1fr, auto), column-gutter: 20pt * k,
      align: (left + bottom, right + bottom),
      stack(spacing: 18pt * k,
        if zeile != none {
          box(fill: kontur-tinte, inset: (x: 0.55em, y: 0.45em),
              text(13pt * k, weight: 700, tracking: 0.12em, fill: white,
                   top-edge: "cap-height", bottom-edge: "baseline", upper(zeile)))
        },
        {
          set par(leading: 0.3em)
          text(..font-args(t.title-font), 52pt * k * f, weight: 700, fill: kontur-tinte,
               [#versal(s.title) <ts-title-slide-title>])
        },
      ),
      if kuerzel(t) != none {
        schatten(marke(kuerzel(t), fill: t.accent, size: 20pt * k, radius: 0pt,
                       font: t.title-font, stroke: 2pt * k + kontur-tinte,
                       inset: (x: 0.6em, y: 0.5em)),
                 abstand: 5pt * k, fill: kontur-tinte)
      },
    )
    v(14pt * k)
    line(length: 100%, stroke: 5pt * k + kontur-tinte)
    v(20pt * k)
    text(22pt * k, weight: 700, fill: kontur-tinte, untertitel(s))
  })))
  am-anfang(bottom, m, dy: -m.bottom,
    text(13pt * k, weight: 700, tracking: 0.08em, fill: t.muted, upper(unterzeile(s))))
}

#let kontur-abschnitt(t, s, geo) = {
  let k = geo.scale
  grund(t.paper, "section")
  let n = abschnitt-nr(s)
  place(center + horizon, dx: -4pt * k, dy: -4pt * k, schatten(
    block(width: geo.width * 0.66, fill: t.accent, stroke: 3pt * k + kontur-tinte,
          inset: (x: 34pt * k, y: 34pt * k), {
      if n != none {
        place(top + left, dx: -34pt * k - 16pt * k, dy: -34pt * k - 18pt * k,
          schatten(marke(str(n), fill: white, text-fill: kontur-tinte, size: 24pt * k,
                         radius: 0pt, font: t.title-font, stroke: 3pt * k + kontur-tinte,
                         width: 1.8em, inset: (x: 0.3em, y: 0.42em)),
                   abstand: 5pt * k, fill: kontur-tinte))
      }
      set par(leading: 0.3em)
      text(..font-args(t.title-font), ebenen-groesse(40pt, s.at("depth", default: 1), k),
           weight: 700, fill: white, [#versal(s.title) <ts-section-slide-title>])
    }),
    abstand: 10pt * k, fill: kontur-tinte))
}

// ═══════════════════════════════════════════════════════════════════════════
//  leiste: eine Leiste an der Außenkante trägt Kürzel und Nummer
// ═══════════════════════════════════════════════════════════════════════════

#let leiste-schrift = "Montserrat"

#let rund(body, t, size: 12pt, fill: auto) = text(size, box(width: 1.85em,
  height: 1.85em, fill: if fill == auto { t.accent } else { fill }, radius: 50%,
  align(center + horizon, text(font: leiste-schrift, 0.92em, weight: 700,
                               top-edge: "bounds", bottom-edge: "bounds", fill: white, body))))

/// Die Leiste an der rechten Kante, mit Kürzel oben und Nummer unten.
#let randleiste(t, geo, nummer: none, breite: 20pt) = {
  let k = geo.scale
  place(top + right, dx: -8pt * k, dy: 10pt * k, block(width: breite * k,
    height: geo.height - 20pt * k, fill: t.accent.lighten(80%), radius: 3pt * k, {
    if kuerzel(t) != none {
      place(top + center, dy: 8pt * k, box(fill: t.accent, radius: 2pt * k,
        inset: (x: 0.3em, y: 0.5em), rotate(-90deg, reflow: true,
          text(font: leiste-schrift, 11pt * k, weight: 700, fill: white,
               top-edge: "cap-height", bottom-edge: "baseline", kuerzel(t)))))
    }
    if nummer != none {
      place(bottom + center, dy: -6pt * k, nummer)
    }
  }))
}

#let leiste-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: kopf-oben * k, block(width: innen(geo) - 16pt * k, {
    block(below: 8pt * k, titel)
    box(width: 74pt * k, height: 4pt * k, fill: t.accent, radius: 2pt * k)
  }))
}

#let leiste-fuss(t, d, geo) = randleiste(t, geo,
  nummer: [#rund(str(d.slide.number), t, size: 12pt * geo.scale) <ts-slide-number>])

#let leiste-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  randleiste(t, geo, breite: 34pt)
  let zeile = subject-line(kuerzel(t))
  am-anfang(top, m, dy: geo.height * 0.27, block(width: innen(geo) - 40pt * k, eingepasst(
    geo.height * 0.73 - titel-fuss(geo), innen(geo) - 40pt * k, f => stack(
    spacing: 18pt * k,
    if zeile != none {
      text(font: leiste-schrift, 13pt * k, weight: 700, tracking: 0.16em,
           fill: t.accent, upper(zeile))
    },
    {
      set par(leading: 0.4em)
      text(..font-args(t.title-font), 46pt * k * f, weight: 700, fill: t.ink,
           [#s.title <ts-title-slide-title>])
    },
    box(width: 110pt * k, height: 5pt * k, fill: t.accent, radius: 2.5pt * k),
    text(21pt * k, fill: t.muted, untertitel(s)),
  ))))
  am-anfang(bottom, m, dy: -m.bottom, text(13pt * k, fill: t.muted, unterzeile(s)))
}

#let leiste-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.accent.lighten(92%), "section")
  randleiste(t, geo)
  let n = abschnitt-nr(s)
  am-anfang(horizon, m, block(width: innen(geo) - 40pt * k, grid(
    columns: (auto, 1fr), column-gutter: 22pt * k, align: horizon,
    if n != none { rund(str(n), t, size: 26pt * k) }
    else { box(width: 22pt * k, height: 22pt * k, fill: t.accent, radius: 50%) },
    text(..font-args(t.title-font), ebenen-groesse(38pt, s.at("depth", default: 1), k),
         weight: 700, fill: t.ink, [#s.title <ts-section-slide-title>]),
  )))
}

// ═══════════════════════════════════════════════════════════════════════════
//  riso: Zweifarbdruck, Fachfarbe plus Pink, Rasterpunkte
// ═══════════════════════════════════════════════════════════════════════════

#let riso-pink = rgb("#ff4f9a")

#let raster(fill, abstand: 6pt, radius: 1.15pt) = tiling(size: (abstand, abstand),
  place(dx: abstand / 2 - radius, dy: abstand / 2 - radius, circle(radius: radius, fill: fill)))

/// Zwei Druckfarben übereinander, die zweite leicht verrutscht. `zeichne`
/// bekommt eine Farbe und gibt den Inhalt in ihr zurück; die obere Lage ist
/// `oben` (mit der Marke), die untere entsteht aus `zeichne`.
#let doppelt(oben, zeichne, k) = box({
  place(top + left, dx: 2.6pt * k, dy: 2.2pt * k, zeichne(riso-pink.transparentize(45%)))
  oben
})

#let riso-marke(body, t, size: 12pt) = text(size, box(
  width: 1.75em + 4.5pt * (size / 12pt), height: 1.75em + 4.5pt * (size / 12pt), {
    let d = 4.5pt * (size / 12pt)
    place(top + left, dx: d, dy: d, rect(width: 1.75em, height: 1.75em, radius: 0.3em,
      fill: raster(riso-pink, abstand: 3pt * (size / 12pt), radius: 0.9pt * (size / 12pt))))
    place(top + left, box(width: 1.75em, height: 1.75em, fill: t.accent, radius: 0.3em,
      align(center + horizon, text(font: t.title-font, 0.9em, weight: 700,
                                   top-edge: "bounds", bottom-edge: "bounds", fill: white, body))))
  }))

#let riso-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  let unten(c) = text(..font-args(t.title-font), size: t.title-size * k,
                      weight: t.weight, fill: c, s.title)
  am-anfang(top, m, dy: kopf-oben * k, block(width: innen(geo), doppelt(titel, unten, k)))
}

#let riso-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -10pt * k,
    [#riso-marke(str(d.slide.number), t, size: 15pt * k) <ts-slide-number>])
}

#let riso-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  // Ein Rasterkreis in Pink, ein voller in der Fachfarbe, leicht verrutscht.
  place(top + right, dx: -40pt * k, dy: 30pt * k, {
    circle(radius: 95pt * k, fill: raster(riso-pink, abstand: 7pt * k, radius: 1.6pt * k))
    place(top + left, dx: 50pt * k, dy: 46pt * k,
          circle(radius: 70pt * k, fill: t.accent.transparentize(20%)))
  })
  let zeile = subject-line(kuerzel(t))
  let gross(c, f, body) = text(..font-args(t.title-font), 50pt * k * f, weight: 700, fill: c, body)
  am-anfang(top, m, dy: geo.height * 0.3, block(width: innen(geo) * 0.72, eingepasst(
    geo.height - geo.height * 0.3 - titel-fuss(geo), innen(geo) * 0.72, f => {
    if zeile != none {
      text(14pt * k, weight: 700, tracking: 0.14em, fill: riso-pink.darken(25%), upper(zeile))
      v(16pt * k)
    }
    set par(leading: 0.35em)
    doppelt(gross(t.accent.darken(8%), f, [#s.title <ts-title-slide-title>]),
            c => gross(c, f, s.title), k)
    v(14pt * k)
    rect(width: 100%, height: 12pt * k, stroke: none,
         fill: raster(riso-pink.transparentize(30%), abstand: 6pt * k, radius: 1.15pt * k))
    v(16pt * k)
    text(22pt * k, fill: t.ink, untertitel(s))
  })))
  if kuerzel(t) != none {
    let d = 5pt * k
    let form(fill, tf) = marke(kuerzel(t), fill: fill, text-fill: tf, size: 19pt * k,
      radius: 0.3em, font: t.title-font, inset: (x: 0.6em, y: 0.5em))
    am-ende(bottom, m, dy: -m.bottom - d, box({
      place(top + left, dx: d, dy: d, form(raster(riso-pink, abstand: 3.4pt * k,
                                                   radius: 1pt * k), rgb(0, 0, 0, 0)))
      form(t.accent, white)
    }))
  }
  am-anfang(bottom, m, dy: -m.bottom, text(13pt * k, fill: t.muted, unterzeile(s)))
}

#let riso-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "section")
  place(top + left, rect(width: 100%, height: 100%, stroke: none,
    fill: raster(riso-pink.transparentize(65%), abstand: 9pt * k, radius: 1.6pt * k)))
  let n = abschnitt-nr(s)
  let gross(c, body) = text(..font-args(t.title-font),
    ebenen-groesse(42pt, s.at("depth", default: 1), k), weight: 700, fill: c, body)
  // Der Block gibt nur die Grenze, an der ein langer Titel umbricht; die
  // Fläche bleibt so breit wie er.
  am-anfang(horizon, m, dx: 20pt * k, block(width: innen(geo) - 40pt * k, box(fill: t.paper, inset: (x: 26pt * k, y: 22pt * k), {
    if n != none {
      riso-marke(str(n), t, size: 18pt * k)
      v(2pt * k)
    }
    doppelt(gross(t.accent.darken(8%), [#s.title <ts-section-slide-title>]),
            c => gross(c, s.title), k)
  })))
}

// ═══════════════════════════════════════════════════════════════════════════
//  bauhaus: Kreis, Quadrat, Dreieck
// ═══════════════════════════════════════════════════════════════════════════

#let bauhaus-grau = luma(70)

/// Die Form wechselt mit der Nummer: 1 Kreis, 2 Quadrat, 3 Dreieck, 4 Kreis …
/// Die Ziffern stehen in Futura: die Eins der Gill Sans ist von einem I kaum
/// zu unterscheiden.
#let form(n, body, t, size: 12pt) = text(size, box(width: 1.9em, height: 1.9em, {
  let f = calc.rem(n - 1, 3)
  if f == 0 { place(circle(radius: 0.95em, fill: t.accent)) }
  else if f == 1 { place(dx: 0.1em, dy: 0.1em, rect(width: 1.7em, height: 1.7em, fill: t.accent)) }
  else { place(polygon(fill: t.accent, (0.95em, -0.35em), (2.25em, 1.95em), (-0.35em, 1.95em))) }
  place(center + horizon, dy: if f == 2 { 0.38em } else { 0em },
        text(font: "Futura", 0.9em, weight: 700, top-edge: "bounds", bottom-edge: "bounds", fill: white, body))
}))

/// Das Signet: Kreis, Quadrat, Dreieck.
#let signet(t, g) = box(width: g, height: g, {
  place(top + left, circle(radius: g * 0.32, fill: t.accent))
  place(bottom + left, dx: g * 0.07, rect(width: g * 0.4, height: g * 0.4, fill: bauhaus-grau))
  place(bottom + right, polygon(fill: t.accent.lighten(45%),
    (g * 0.23, 0pt), (g * 0.47, g * 0.41), (0pt, g * 0.41)))
})

#let bauhaus-linie(k) = (t) => grid(columns: (35%, 1fr), align: horizon,
  line(length: 100%, stroke: 5pt * k + t.accent),
  line(length: 100%, stroke: 1.2pt * k + bauhaus-grau))

/// Das Signet und der Titel daneben.
#let bauhaus-zeile(t, titel, k) = grid(columns: (auto, 1fr), column-gutter: 12pt * k,
  align: left + bottom, signet(t, 28pt * k), titel)

#let bauhaus-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: 16pt * k, block(width: innen(geo), {
    block(below: 8pt * k, bauhaus-zeile(t, titel, k))
    bauhaus-linie(k)(t)
  }))
}

#let bauhaus-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -12pt * k,
    [#form(d.slide.number, str(d.slide.number), t, size: 14pt * k) <ts-slide-number>])
}

#let bauhaus-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  // Die Komposition rechts: ein großer Kreis, ein Quadrat, ein Dreieck.
  place(top + right, dx: -m.right, dy: 54pt * k, box(width: 250pt * k, height: 300pt * k, {
    place(top + right, circle(radius: 105pt * k, fill: t.accent))
    place(bottom + left, dx: 10pt * k, rect(width: 120pt * k, height: 120pt * k, fill: bauhaus-grau))
    place(bottom + right, dx: -6pt * k, polygon(fill: t.accent.lighten(45%),
      (60pt * k, 0pt), (120pt * k, 104pt * k), (0pt, 104pt * k)))
  }))
  let zeile = subject-line(kuerzel(t))
  am-anfang(top, m, dy: geo.height * 0.17, block(width: innen(geo) * 0.62, eingepasst(
    geo.height - geo.height * 0.17 - titel-fuss(geo), innen(geo) * 0.62, f => {
    if zeile != none {
      text(14pt * k, weight: 600, tracking: 0.16em, fill: t.accent, upper(zeile))
      v(16pt * k)
    }
    set par(leading: 0.35em)
    text(..font-args(t.title-font), 48pt * k * f, weight: 700, fill: t.ink,
         [#s.title <ts-title-slide-title>])
    v(16pt * k)
    bauhaus-linie(k)(t)
    v(16pt * k)
    text(22pt * k, fill: t.muted, untertitel(s))
  })))
  if kuerzel(t) != none {
    am-ende(bottom, m, dy: -m.bottom, marke(kuerzel(t), fill: t.accent,
      size: 15pt * k, radius: 0pt, inset: (x: 0.6em, y: 0.5em)))
  }
  am-anfang(bottom, m, dy: -m.bottom, text(13pt * k, fill: t.muted, unterzeile(s)))
}

#let bauhaus-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "section")
  let r = 210pt * k
  place(top + left, box(width: r, height: r, clip: true,
    place(dx: -r, dy: -r, circle(radius: r, fill: t.accent))))
  place(bottom + right, dx: -50pt * k, dy: -46pt * k,
        rect(width: 70pt * k, height: 70pt * k, fill: bauhaus-grau))
  place(bottom + right, dx: -140pt * k, dy: -46pt * k,
        polygon(fill: t.accent.lighten(45%), (30pt * k, 0pt), (60pt * k, 52pt * k), (0pt, 52pt * k)))
  let n = abschnitt-nr(s)
  am-anfang(horizon, m, dx: 220pt * k, block(width: innen(geo) - 230pt * k, stack(
    spacing: 18pt * k,
    if n != none { form(n, str(n), t, size: 22pt * k) },
    text(..font-args(t.title-font), ebenen-groesse(40pt, s.at("depth", default: 1), k),
         weight: 700, fill: t.ink, [#s.title <ts-section-slide-title>]),
  )))
}

// ═══════════════════════════════════════════════════════════════════════════
//  siegel: Pergament, Siegelrot, Chiffrierscheibe, Wachssiegel als Marken
// ═══════════════════════════════════════════════════════════════════════════

// Das Rot gehört zum Bild wie das Pergament: `siegel` nimmt die Fachfarbe aus
// `class` darum nicht. Ein ausdrückliches `accent:` färbt Siegel und Linien um.
#let siegel-rot = rgb("#8f1d1d")
#let siegel-tinte = rgb("#2b2017")
#let siegel-pergament = rgb("#f4ecd9")
#let siegel-schrift = "Big Caslon"
#let siegel-maschine = "American Typewriter"
#let siegel-abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

/// Ein Text in Caesar-Verschlüsselung: Großbuchstaben, um `n` verschoben.
/// Was kein Buchstabe von A bis Z ist (Umlaute, Ziffern, Zeichen), bleibt.
#let caesar(s, n: 3) = if s == none { none } else {
  upper(s).clusters().map(c => {
    let i = siegel-abc.position(c)
    if i == none { c } else { siegel-abc.at(calc.rem(i + n, 26)) }
  }).join()
}

/// Ein Wachssiegel: unregelmäßiger Rand, eingeprägter Ring, die Beschriftung
/// in Pergament. Die Form ist fest (kein Zufall), damit jede Nummer gleich
/// aussieht und der Bau gleich bleibt.
/// Die Ziffern stehen in der Schreibmaschine: die Eins der Big Caslon ist
/// eine Mediävalziffer und von einem I kaum zu unterscheiden.
#let wachssiegel(body, t, size: 12pt, font: siegel-maschine) = text(size, box(
  width: 2.3em, height: 2.3em, {
    let r = 1.04em
    let c = 1.15em
    place(top + left, polygon(fill: t.accent, stroke: none, ..range(40).map(i => {
      let w = i / 40 * 360deg
      let f = 1 + 0.05 * calc.sin(i * 2.7) + 0.03 * calc.sin(i * 5.3 + 1.2)
      (c + r * f * calc.cos(w), c + r * f * calc.sin(w))
    })))
    place(center + horizon, circle(radius: 0.8em, fill: t.accent.darken(10%),
                                   stroke: 0.07em + t.accent.lighten(22%)))
    place(center + horizon, text(font: font, 0.9em, fill: siegel-pergament,
      top-edge: "bounds", bottom-edge: "bounds", body))
  }))

/// Eine Chiffrierscheibe nach Alberti: außen das Klartextalphabet, innen das
/// Geheimalphabet, um `v` Stellen gedreht (Caesar). `farbe` zeichnet Ringe
/// und äußere Buchstaben, `innen` die inneren.
#let chiffrierscheibe(r, k, farbe, innen, v: 3) = box(width: 2 * r, height: 2 * r, {
  let abc = siegel-abc.clusters()
  let ring(q, st) = place(center + horizon, circle(radius: r * q, stroke: st))
  ring(1, 1.1pt * k + farbe)
  ring(0.83, 0.6pt * k + farbe)
  ring(0.66, 1.1pt * k + farbe)
  ring(0.5, 0.6pt * k + farbe)
  let punkt(q, w) = (r + r * q * calc.cos(w), r + r * q * calc.sin(w))
  for (i, b) in abc.enumerate() {
    let w = i / 26 * 360deg - 90deg
    let g = w + 180deg / 26
    place(top + left, line(start: punkt(0.66, g), end: punkt(1, g), stroke: 0.5pt * k + farbe))
    for (q, z, f, s) in ((0.915, b, farbe, 0.115), (0.745, abc.at(calc.rem(i + v, 26)), innen, 0.1)) {
      let (x, y) = punkt(q, w)
      place(center + horizon, dx: x - r, dy: y - r, rotate(w + 90deg,
        text(font: siegel-maschine, r * s, fill: f, top-edge: "bounds", bottom-edge: "bounds", z)))
    }
  }
})

/// Die Linie unter dem Titel: eine Raute in Siegelrot, darauf eine kräftige
/// und eine feine Linie wie im alten Buchdruck.
#let siegel-linie(t, k, farbe: auto) = grid(columns: (auto, 1fr), column-gutter: 6pt * k,
  align: horizon,
  rotate(45deg, rect(width: 5.5pt * k, height: 5.5pt * k, fill: t.accent)),
  stack(spacing: 2.2pt * k,
    line(length: 100%, stroke: 1.1pt * k + if farbe == auto { t.ink } else { farbe }),
    line(length: 100%, stroke: 0.4pt * k + if farbe == auto { t.ink } else { farbe })))

#let siegel-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: kopf-oben * k, block(width: innen(geo), {
    block(below: 10pt * k, titel)
    siegel-linie(t, k)
  }))
}

#let siegel-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -8pt * k,
    [#wachssiegel(str(d.slide.number), t, size: 14pt * k) <ts-slide-number>])
}

#let siegel-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  // Rechts die Scheibe, in ihrer Mitte das Kürzel als Siegel.
  let r = 140pt * k
  place(right + horizon, dx: -m.right + 10pt * k, {
    chiffrierscheibe(r, k, t.ink.transparentize(62%), t.accent.transparentize(35%))
    // Ins Siegel passt nur das Fach; die Klasse steht in der Zeile über dem Titel.
    let fach = parse-class(kuerzel(t)).subject
    let marke = if fach != none { fach } else { kuerzel(t) }
    if marke != none {
      place(center + horizon, wachssiegel(marke, t, size: 27pt * k, font: siegel-schrift))
    }
  })
  let zeile = subject-line(kuerzel(t))
  let geheim = caesar(klartext(s.title))
  let teile(f) = {
  let teile = ()
  if zeile != none {
    teile += (text(font: siegel-maschine, 13pt * k, tracking: 0.12em, fill: t.accent,
                   upper(zeile)), 16pt * k)
  }
  teile += (
    { set par(leading: 0.4em)
      text(..font-args(t.title-font), 44pt * k * f, weight: 700, fill: t.ink,
           [#s.title <ts-title-slide-title>]) }, 18pt * k,
    siegel-linie(t, k), 18pt * k,
    text(21pt * k, style: "italic", fill: t.muted, untertitel(s)),
  )
  if geheim != none {
    teile += (16pt * k, text(font: siegel-maschine, 12pt * k, tracking: 0.3em,
                             fill: t.muted.transparentize(25%), geheim))
  }
  teile
  }
  let b = innen(geo) - 2 * r - 20pt * k
  am-anfang(horizon, m, dy: -14pt * k, block(width: b, eingepasst(
    geo.height - 2 * titel-fuss(geo), b, f => stapel(..teile(f)))))
  am-anfang(bottom, m, dy: -m.bottom,
    text(font: siegel-maschine, 12pt * k, fill: t.muted, unterzeile(s)))
}

#let siegel-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(siegel-tinte, "section")
  let hell = siegel-pergament
  // Die Scheibe ganz leise, zum Teil über den Rand hinaus.
  let r = 210pt * k
  place(right + horizon, dx: r * 0.4,
    chiffrierscheibe(r, k, hell.transparentize(80%), t.accent.lighten(30%).transparentize(45%)))
  let n = abschnitt-nr(s)
  let geheim = caesar(klartext(s.title))
  am-anfang(horizon, m, block(width: innen(geo) - 150pt * k, grid(
    columns: (auto, 1fr), column-gutter: 24pt * k, row-gutter: 14pt * k, align: horizon,
    if n != none { wachssiegel(str(n), t, size: 30pt * k) }
    else { wachssiegel(rotate(45deg, rect(width: 0.42em, height: 0.42em,
                                           fill: siegel-pergament)), t, size: 30pt * k) },
    text(..font-args(t.title-font), ebenen-groesse(40pt, s.at("depth", default: 1), k),
         weight: 700, fill: hell, [#s.title <ts-section-slide-title>]),
    [], if geheim != none {
      text(font: siegel-maschine, 13pt * k, tracking: 0.3em, fill: t.accent.lighten(45%), geheim)
    },
  )))
}

/// Die Titelzeile eines Kopfs in der Breite `b` des Satzspiegels, so gesetzt,
/// dass sie sich messen lässt -- oder `none` für einen Kopf, den das Deck selbst
/// zeichnet.
///
/// Gebraucht von `titel-mehr` in `theme.typ`. Die Köpfe selbst stehen in
/// `place` und messen null. Gefragt wird nach der Funktion und nicht nach dem
/// Namen des Themes: `themes.klar + (header: eigener)` hat einen eigenen Kopf,
/// und wie hoch der baut, sagt allein sein `band-height`.
#let kopf-satz(t, titel, k, b) = {
  let h = t.header
  if h in (klar-kopf, riso-kopf, siegel-kopf) { block(width: b, titel) }
  else if h == atlas-kopf { block(width: b - 40pt * k, titel) }
  else if h == skizze-kopf { block(width: b - skizze-abzug * k, titel) }
  else if h == labor-kopf { block(width: b - 32pt * k, labor-zeile(t, titel, k)) }
  else if h == kontur-kopf { block(width: b, upper(titel)) }
  else if h == leiste-kopf { block(width: b - 16pt * k, titel) }
  else if h == bauhaus-kopf { block(width: b, bauhaus-zeile(t, titel, k)) }
}

// ═══════════════════════════════════════════════════════════════════════════
//  Die neun
// ═══════════════════════════════════════════════════════════════════════════

/// Die neun Unterrichts-Themes. Jedes nimmt seine Akzentfarbe aus dem
/// Klassenkürzel, das `presentation(class: ..)` bekommt, oder aus
/// `presentation(accent: ..)`. Ausnahme ist `siegel`: sein Siegelrot gehört
/// zum Bild, nur `accent:` ändert es.
#let schul-themes = (
  // Sparsam und modern: Linien statt Flächen, viel Weißraum, quadratische Marken.
  klar: schul-theme(
    paper: white, ink: luma(30), strong: luma(30), muted: luma(105),
    border: luma(212),
    font: ("Avenir Next",), size: 21pt, title-size: 29pt, weight: 700,
    header: klar-kopf, band-height: 20pt + 29pt * 1.1 + 8pt + 1pt + 18pt,
    title-fill: p => p.ink, footer: klar-fuss, box: "bar",
    title-slide: klar-titel, section: klar-abschnitt,
  ),
  // Farbig wie ein modernes Schulbuch: Titelkarte in der Fachfarbe, runde Ecken.
  atlas: schul-theme(
    paper: white, ink: luma(30), strong: luma(30), muted: luma(105),
    surface: luma(247), border: luma(222),
    font: ("Myriad Pro",), size: 22pt, title-size: 28pt, weight: 700,
    header: atlas-kopf, band-height: 14pt + 46pt + 18pt,
    title-fill: p => lesbar(p.accent, white, p.paper, p.ink), footer: atlas-fuss,
    title-slide: atlas-titel, section: atlas-abschnitt,
  ),
  // Verspielt für die Unterstufe: Handschrift, Klebeband, Zettel.
  skizze: schul-theme(
    paper: rgb("#fffdf8"), ink: luma(35), strong: luma(35), muted: luma(100),
    surface: rgb("#fffdf8"), border: luma(215),
    font: ("SF Pro Rounded",), title-font: (skizze-schrift,), size: 21pt,
    title-size: 29pt, weight: 700,
    header: skizze-kopf, band-height: 20pt + 29pt * 1.2 + 18pt,
    title-fill: p => p.ink, footer: skizze-fuss, box: "label",
    title-slide: skizze-titel, section: skizze-abschnitt,
  ),
  // Technisch für MINT und Informatik: Leiste mit Messskala, Monospace-Marken.
  labor: schul-theme(
    paper: white, ink: luma(25), strong: labor-nacht, muted: luma(105),
    border: luma(200),
    font: ("Fira Sans",), size: 20pt, title-size: 26pt, weight: 600,
    header: labor-kopf, band-height: 14pt + 44pt + 18pt,
    title-fill: p => p.ink, footer: labor-fuss, box: "label",
    title-slide: labor-titel, section: labor-abschnitt,
  ),
  // Plakativ: dicke Rahmen, harte Schatten, fette Futura in Versalien.
  kontur: schul-theme(
    paper: white, ink: kontur-tinte, strong: kontur-tinte, muted: luma(90),
    border: kontur-tinte,
    font: ("Helvetica Neue",), title-font: ("Futura",), size: 21pt,
    title-size: 30pt, weight: 700, tracking: 0.3pt,
    header: kontur-kopf, band-height: 20pt + 30pt * 1.0 + 7pt + 4pt + 18pt,
    title-fill: p => p.ink, footer: kontur-fuss, derive: none,
    title-slide: kontur-titel, section: kontur-abschnitt,
  ),
  // Kennung am Rand: eine Leiste an der Außenkante trägt Kürzel und Nummer.
  leiste: schul-theme(
    paper: white, ink: luma(30), strong: luma(30), muted: luma(105),
    border: luma(215),
    font: ("Lato",), title-font: (leiste-schrift,), size: 21pt, title-size: 28pt,
    weight: 700,
    header: leiste-kopf, band-height: 20pt + 28pt * 1.1 + 8pt + 4pt + 18pt,
    title-fill: p => p.ink, footer: leiste-fuss,
    title-slide: leiste-titel, section: leiste-abschnitt,
  ),
  // Wie im Zweifarbdruck: Fachfarbe plus Pink, Rasterpunkte, Slab-Schrift.
  riso: schul-theme(
    paper: rgb("#fdfaf4"), ink: luma(25), strong: luma(25), muted: luma(100),
    surface: rgb("#fdfaf4"), border: luma(215),
    font: ("PT Sans",), title-font: ("Rockwell",), size: 22pt, title-size: 30pt,
    weight: 700,
    header: riso-kopf, band-height: 20pt + 30pt * 1.1 + 18pt,
    title-fill: p => p.accent.darken(8%), footer: riso-fuss,
    title-slide: riso-titel, section: riso-abschnitt,
  ),
  // Geometrisch: Kreis, Quadrat und Dreieck als Signet und Nummern.
  bauhaus: schul-theme(
    paper: white, ink: luma(25), strong: luma(25), muted: luma(100),
    border: luma(210),
    font: ("Gill Sans",), size: 23pt, title-size: 30pt, weight: 700,
    header: bauhaus-kopf, band-height: 16pt + 28pt + 8pt + 5pt + 18pt,
    title-fill: p => p.ink, footer: bauhaus-fuss,
    title-slide: bauhaus-titel, section: bauhaus-abschnitt,
  ),
  // Geheimnisvoll: Pergament, Siegelrot, Chiffrierscheibe, Wachssiegel als Nummern.
  siegel: schul-theme(
    paper: siegel-pergament, ink: siegel-tinte, strong: siegel-tinte,
    muted: rgb("#6e5d48"), surface: rgb("#fbf6ea"), border: rgb("#cbb68f"),
    accent: siegel-rot, subject-accent: false,
    font: ("Iowan Old Style",), title-font: (siegel-schrift,), size: 21pt,
    title-size: 29pt, weight: 700,
    header: siegel-kopf, band-height: 20pt + 29pt * 1.15 + 10pt + 4pt + 18pt,
    title-fill: p => p.ink, footer: siegel-fuss, box: "label",
    title-slide: siegel-titel, section: siegel-abschnitt,
  ),
)

/// The fourteen themes as they looked up to 0.6.0. Deprecated.
///
/// `themes.legacy.default`, `.lesson`, `.night`, `.plain`, `.editorial` and the
/// nine classroom themes, for a deck that has to keep its old look. They are
/// not developed any further; a new deck takes one from `themes` itself.
// `math-font` galt bis 0.6.0 nur im Rumpf, siehe `mit-formelschrift` in `theme.typ`,
// und neben einer verkleinerten Folie stand weißer Rand (`auf-leinwand`).
#let legacy = (grund-themes + schul-themes).pairs().map(((n, t)) => (
  n, t + (math-font-titles: false, paper-beside: false))).to-dict()

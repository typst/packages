// The visible chrome of a slide.
//
// Not a Touying theme: header, footer, section slide and title slide are built
// by hand here. The default theme resembles Metropolis but is not the same
// thing.
//
// What is written here is only *how* things are drawn: *what* is drawn is
// said by the theme (see `themes.typ`). Every number below is either a
// measure from the theme or a point value on the default canvas, scaled
// along with `k`.
//
// Every shape drawn here carries a label, so a deck can restyle it with an
// ordinary `show` rule instead of forking the theme. One rule of thumb keeps
// those labels usable, and it was learned the hard way from Typst's
// precedence: a label goes *inside* the `text(..)` or the `set rect(..)` that
// gives the shape its default look, never around it. An explicit constructor
// argument beats a `set` rule, so `[#text(fill: x)[..] <l>]` could never be
// recolored, while `text(fill: x, [#.. <l>])` can. Measured on four minimal
// cases, and it holds for `rect` and `block` the same way.
//
// Nesting two labels is fine. `[#gruppe <aussen>]` around a group that
// already carries a label attaches to the enclosing group, not to the same
// element, so both rules run and the inner one wins wherever they set the
// same property. Only two labels on the *same* element collide, and Typst
// says so: "content labelled multiple times", and the last one is used.

#import "config.typ": *
#import "internal.typ": (cue-basis, deck-info, folien-notizen, ist-html,
                        hat-marke, in-fussnote, leerer-titel, titel-hat-text, leinwand,
                        platzierungen,
                        marker, nackt, note-state, notiz-marke-ab,
                        papier-modus, papier-schritt, papier-verborgen,
                        papier-zahlen, im-dokument,
                        plain-text, slide-counter, sprite-number, step-cursor,
                        stagger-gruppen, step-here, szene-gruppen,
                        ueberlauf-pruefen,
                        umgebungs-block)
#import "slides.typ": info
#import "notes.typ": (audience, loesung-papier, mit-privatem, privat,
                      schritte-pruefen, solution-state, tief, undurchsichtig)
#import "themes.typ": font-args, lesbar, sichtbar
#import "zustand.typ": theme-state
#import "looks.typ": kopf-satz
#import "richtung.typ": am-anfang, am-ende, von-rechts
#import "surface.typ": flaechen-zuruecksetzen

/// Setzt die Formelschrift des Themes um etwas, das der Kopf, die Titelfolie
/// oder eine Abschnittsfolie zeichnet. Um den Rumpf legt `presentation` sie.
///
/// Die Themes unter `legacy` nahmen sie nur für den Rumpf und tragen dafür
/// `math-font-titles: false`; ihre Titel bleiben, wie sie bis 0.6.0 waren.
#let mit-formelschrift(t, inhalt) = {
  let schrift = t.at("math-font", default: none)
  if schrift == none or not t.at("math-font-titles", default: true) { return inhalt }
  show math.equation: set text(font: schrift)
  inhalt
}

/// The body of one slide, background included.
///
/// The same block serves both outputs: in HTML it becomes the background layer
/// under the overlay, on paper it is the page.
///
/// `t` is the theme: all colors, fonts and measures come from there, and
/// it draws the title slide and the section slide itself.
/// Footer and progress: everything that looks the same on every slide and
/// differs only in the counter reading.
///
/// Deliberately stands on its own: in the browser it is *not* drawn into
/// the slide, but laid over it as its own layer. Otherwise the bar would
/// travel out along with the slide on a transition, while the next one
/// comes in: you would see two bars cross instead of one grow. In the PDF
/// there is no transition, so there both belong on the page.
/// How tall the header builds in the book style. Needed in two places:
/// `slide-chrome` draws it, `slide-body` has to place the title below it.
#let lauf-hoehe(t, k) = if t.header == "run" { 27pt * k } else { 0pt }

/// Eine Anmerkungszeile: die Nummer, ein Zwischenraum, der Text.
///
/// Steht hier, weil sie zweimal gesetzt wird und beide Male gleich hoch
/// ausfallen muss: einmal als Schlitz im Hintergrund der Folie, wo sie den
/// Platz hält, und einmal als Sprite in der Überlagerung, wo sie die Tinte
/// trägt. Der Sprite steht in seinem eigenen Rahmen und kennt die `set`-Regeln
/// der Folie nicht -- derselbe Grund, aus dem `with-style` existiert --, also
/// steht die ganze Typografie hier ausdrücklich da.
///
/// Der `style`-Haken des Decks wird ausdrücklich *nicht* angewandt: der
/// Anmerkungsblock im Hintergrund wendet ihn heute auch nicht an, er umschließt
/// nur `s.body`. Täte ihn nur eine der beiden Seiten, liefen Schlitz und Sprite
/// in der Höhe auseinander und das SVG würde verzerrt.
#let notiz-zeile(t, k, zahl, koerper) = {
  set text(..font-args(t.font), size: t.size * 0.62 * k, fill: t.muted)
  set par(leading: 0.5em, spacing: 0.35em)
  // Bekannte Grenze, hier notiert, weil sie an dieser Zeile hängt: Blockinhalt
  // mit eigener Ausrichtung im Rumpf einer Fußnote -- eine abgesetzte Formel,
  // eine `figure`, ein `align(center)` -- steht im Browser mittig und auf
  // Papier am Anfang der Zeile. Gemessen an `#footnote[#align(center)[MITTIG]]`
  // in einem Deck: im PDF bei x = 32 von 841, im Browser in der Folienmitte.
  //
  // Woran das Papier sich festhält, habe ich nicht auflösen können: dieselbe
  // Verschachtelung für sich nachgebaut -- `place(bottom + left, dx, dy,
  // block(width: inner, block(width: 100%, …)))` -- zentriert auch auf Papier,
  // und weder `set align(start)` noch ein `box` um den Rumpf bringt beide
  // Seiten zusammen (das `box` nimmt einer langen Anmerkung den Umbruch).
  // Eine Fußnote trägt Text; wer eine Formel in eine Anmerkung setzt, bekommt
  // sie in beiden Ausgaben zu sehen, nur nicht an derselben Stelle.
  // Nur wo etwas darin steckt, was sich erst beim Setzen zeigt: Eine Fußnote aus
  // Text bekommt keinen Zustand dazu.
  let koerper = if tief(koerper, c => repr(c.func()) == "context") {
    in-fussnote.update(true) + koerper + in-fussnote.update(false)
  } else { koerper }
  let regeln = t.at("setup-notes", default: none)
  let zeile = [#super[#zahl]#h(0.35em)#koerper]
  if regeln == none { zeile } else { regeln(zeile) }
}

/// Farbe, Höhe und Lage der Fortschrittsleiste -- oder `none`, wenn das Theme
/// keine zeichnet.
///
/// Gebraucht von `present.typ`: im Browser zeichnet nicht mehr das Theme die
/// Leiste, sondern die Laufzeit, damit sie beim Folienwechsel *wächst* statt
/// überzublenden. Das Theme behält die Entscheidung, ob und wie sie aussieht;
/// hier steht nur, was die Laufzeit dafür wissen muss.
#let fortschritt-stil(geo, t) = {
  if t.progress != "bar" and t.progress != "top" { return none }
  (
    farbe: sichtbar(t.paper, t.accent, t.strong, t.ink),
    hoehe: 2.5pt * geo.scale,
    oben: t.progress == "top",
  )
}

/// `fortschritt: false` lässt die Leiste weg -- für die HTML-Ausgabe, wo die
/// Laufzeit sie selbst zieht. Auf Papier und in der Druckansicht bleibt sie,
/// wo sie war.
///
/// `laufzeile: false` lässt die Laufzeile weg, und nur sie: eine Folie ohne
/// Titel hat keine. Fußzeile und Fortschritt bleiben.
#let slide-chrome(geo, t, fortschritt: true, laufzeile: true) = context {
  // Every number below comes out of `info()`, and that is the point of the
  // detour: the deck may call the same function, so a hand-built footer and
  // this one read the same dictionary and cannot disagree.
  let d = info()
  let n = d.slide.number
  let total = d.slide.total
  let sect = if d.section.title != none { mit-formelschrift(t, d.section.title) }
  let k = geo.scale
  let m = margins(geo)
  let inner = geo.width - m.left - m.right
  // `nackt`, aus demselben Grund wie die Schrift darunter: auf Papier liegt
  // dieser Block in `slide-body`, im Browser ist er die Wurzel eines eigenen
  // Rahmens, und eine `set block`-Regel des Decks erreichte beide verschieden.
  // Ein `#set block(inset: 10pt)` vor `presentation` rückte die Zahl nur im
  // HTML um 10pt nach links oben (auf Papier hob der Block von `slide-body` es
  // auf), und ein `#set block(fill: …)` legte diesen Block als Fläche über
  // die Folie: auf Papier über Grund und Titelband, im Browser über alles,
  // den Rumpf eingeschlossen.
  block(..nackt, width: geo.width, height: geo.height, {
    // Schrift, Größe und Farbe des Themes, wie `slide-body` sie für den Rumpf
    // setzt. Auf dem Papier liegt die Zier in der Seite und erbt sie von
    // dort; im Browser ist sie eine eigene Ebene über der Bühne und damit
    // außerhalb jenes Geltungsbereichs.
    //
    // Die Schrift fehlte dort einmal ganz: laufender Kopf und Foliennummer
    // fielen im HTML auf Typsts Vorgabeserife zurück -- in jedem Deck mit
    // einer Grotesk, also fast allen. Nachgemessen an `unterrichten`.
    //
    // Die Größe fehlte bis zu Issue #16, und sie trägt jede Länge in `em`,
    // die hier aufgelöst wird: der Rand aus `presentation(margin: 1em)`,
    // `foot-gap` und der Versatz eines `am-ende`. Auf Papier galt dafür
    // `t.size * k` (24pt im Standardthema), im Browser die Schrift des
    // Dokuments (11pt) -- mit `margin: 1em` stand die Zahl im HTML 13pt weiter
    // rechts, bei 1600 px Bühnenbreite 25 px, und mit einem eigenen Versatz
    // zur Kante verschwand ihre letzte Ziffer unter dem Rand der Bühne,
    // während das PDF sie ganz zeigte. `themes.lesson` verrutschte den
    // Laufkopf ebenso nach links oben, eine Fußlinie mit `foot-gap: 2em`
    // um 26pt nach unten.
    //
    // Größe und Farbe aber nur im Browser. Auf Papier stehen sie schon da,
    // gesetzt von `slide-body` um diese Zier herum, und ein zweites `set`
    // zählte eine Themengröße in `em` doppelt: mit `themes.default + (size:
    // 2em)` und `margin: 1em` rückte die Nummer im PDF sonst um 22pt nach
    // links, die Laufzeile von `themes.lesson` mit `size: 1.8em` um 24pt ein.
    set text(..font-args(t.font))
    set text(size: t.size * k, fill: t.ink) if ist-html()
    // Und alles darin `nackt`. Ein `rect` nimmt in Typst 0.15 Einzug, Fläche
    // und Rand einer `set block`-Regel an: unter `#set block(inset: 8pt)` kam
    // die Leiste auf Papier als Block von 8pt Höhe heraus, um den Einzug vom
    // Rand abgerückt, während die Laufzeit im Browser ihre eigene zieht,
    // 2,5 Folienpunkte hoch und von der Kante an. Eine Label-Regel des Decks
    // steht näher an ihrer Form und sticht diese Zeile weiterhin aus.
    //
    // Nackt sind aber nur die Rahmen des Pakets. Was das Deck selbst in die
    // Zier legt -- einen `block` aus einer Regel auf `ts-slide-footer` oder
    // `ts-slide-header-text` --, bekommt die Regel des Decks zurück, wie der
    // Rumpf in `track` und die Zeile einer Anmerkung. Ohne das verlor unter
    // `#set block(inset: 6pt)` ein Kasten, den eine solche Regel um die
    // Nummer legt, seinen Einzug, auf Papier und im Browser. Gelesen hier, wo
    // noch die Regel des Decks gilt.
    let deck-block = (inset: block.inset, outset: block.outset, fill: block.fill,
                      stroke: block.stroke, radius: block.radius, clip: block.clip,
                      width: block.width, height: block.height)
    let des-decks(it) = { set block(..deck-block); it }
    set block(..nackt)
    // The textbook's running header: page number on the left, chapter on
    // the right, a hairline underneath. It belongs to the layer above the
    // stage, not to the slide. It stays in place while paging, as does
    // the footer, otherwise the orientation it is meant to give would
    // travel out with the slide.
    if t.header == "run" and laufzeile {
      let zeile = text(size: 11.5pt * k, fill: t.muted, des-decks[#{
        str(n)
        if sect != none [ #h(1fr) #sect ]
      } <ts-slide-header-text>])
      am-anfang(top, m, dy: m.top * 0.62, block(width: inner, zeile))
      place(top + left, dx: m.left, dy: m.top * 0.62 + 17pt * k, {
        set rect(fill: t.rule-fill, stroke: none)
        [#rect(width: inner, height: 0.9pt * k) <ts-slide-header-rule>]
      })
    }
    // Footer: the number, optionally with the total, and a hairline above
    // it.
    if t.footer-rule > 0pt {
      place(bottom + left, dx: m.left, dy: -(t.foot-gap + 6pt) * k, {
        set rect(fill: t.border, stroke: none)
        [#rect(width: inner, height: t.footer-rule * k) <ts-slide-footer-rule>]
      })
    }
    // Two labels, one inside the other: the footer line is what a deck
    // restyles as a whole, the number is the part it may want smaller or in
    // another color on its own. Both attach, because the outer one lands on
    // the enclosing group rather than on the same element.
    let zahl = des-decks[#[#{
      if t.footer == "fraction" { str(n) + " / " + str(total) } else { str(n) }
    } <ts-slide-number>] <ts-slide-footer>]
    if type(t.footer) == function {
      // Ein Theme, das seine Nummer selbst zeichnet: Es bekommt, was `info()`
      // weiss, und die ganze Fläche der Zier. Der Rahmen um seine Zeichnung
      // trägt dieselbe Marke wie die Fußzeile der übrigen Themes.
      [#mit-formelschrift(t, (t.footer)(t, d, geo)) <ts-slide-footer>]
    } else if t.footer == "center" {
      place(bottom + center, dy: -13pt * k, text(size: 12pt * k, fill: t.muted, zahl))
    } else if t.footer != "none" {
      am-ende(bottom, m, dy: -13pt * k,
              text(size: 12pt * k, fill: t.muted, zahl))
    }
    // Progress: a growing bar at the bottom or top, or a marker that
    // travels along its track: even at seventy slides that still shows
    // where you are, while the bar there only grows longer very slowly.
    // The accent unless the ground has swallowed it. On the five bundled
    // themes' own grounds this is the accent, byte for byte; it is the ground
    // an inverted slide lays underneath that this answers.
    let balken = sichtbar(t.paper, t.accent, t.strong, t.ink)
    if not fortschritt and (t.progress == "bar" or t.progress == "top") {
      // Nichts: die Laufzeit zieht sie. `tick` bleibt hier, der Reiter wandert
      // ohnehin und würde als wachsender Balken falsch gelesen.
    } else if t.progress == "bar" {
      // From the edge the writing starts at, like everything else placed
      // by hand here: in a deck that reads from the right the bar grows
      // from the right.
      am-anfang(bottom, none, {
        set rect(fill: balken, stroke: none)
        [#rect(width: 100% * n / total, height: 2.5pt * k) <ts-slide-progress>]
      })
    } else if t.progress == "top" {
      am-anfang(top, none, {
        set rect(fill: balken, stroke: none)
        [#rect(width: 100% * n / total, height: 2.5pt * k) <ts-slide-progress>]
      })
    } else if t.progress == "tick" {
      // The marker must be at least as wide as its own step, otherwise it
      // jumps over gaps instead of traveling. At nine slides the step was
      // 90 points and the marker 34: between two positions there was thus
      // a gap of 56 points with nothing in it. With the factor 1.35, two
      // consecutive positions overlap, and the motion reads as traveling.
      let breite = calc.max(34pt * k, geo.width * 1.35 / total)
      // From 0 to all the way right over `total - 1` steps: the first
      // slide stands at the start of the track, the last at the end.
      // Previously the calculation ran over `n / total`, which meant the
      // marker was already advanced a bit on slide one and never reached
      // the end.
      let schritte = calc.max(1, total - 1)
      place(bottom + left, {
        // The track the marker travels on. Lightened on a light palette,
        // darkened on a dark one, as in `card` and `callout`: a track
        // lightened by 78 percent is a bright band across a dark slide.
        set rect(fill: if t.inverted { balken.darken(70%) }
                       else { balken.lighten(78%) }, stroke: none)
        [#rect(width: 100%, height: 3pt * k) <ts-slide-progress-track>]
      })
      am-anfang(bottom, none, dx: (geo.width - breite) * (n - 1) / schritte, {
        set rect(fill: balken, stroke: none)
        [#rect(width: breite, height: 3pt * k) <ts-slide-progress>]
      })
    }
  })
}

/// `schritt` ist der Schritt, der gerade gesetzt wird, oder `none` für alles
/// auf einmal. Er wird hier gesetzt und nicht von außen: gäbe man ihn nur über
/// den Zustand mit, bekämen alle Seiten einer Folie denselben Aufruf mit
/// denselben Argumenten -- und Typst gibt für gleichen Inhalt das gemerkte
/// Layout zurück, also viermal dieselbe Seite.
// Ist diese Seite die ERSTE ihrer Folie? Daran haengen zwei Dinge -- das
// Sprungziel, auf das `contents()` verweist, und das Lesezeichen des PDF --,
// und beide wollen genau eines je Folie und nicht eines je Schrittseite.
//
// Nur `schritt != 1` zu fragen war falsch, und zwar im Regelfall: ohne
// `pages: "step"` setzt `present.typ` eine einzige Seite je Folie und gibt ihr
// die LETZTE Schrittzahl. Jede Folie mit einem Aufdecker verlor damit ihr
// Sprungziel -- gemessen an einem Deck aus vier Folien, von denen eine ein
// `#pause` trug: drei Ziele statt vier, und `contents()` verwies auf eine
// Folie, auf der keines stand. Unter `pages: "step"` stimmte es, weil dort
// jede Seite ihre eigene Nummer traegt; deshalb fiel es lange nicht auf.
//
// Steht hier und nicht zweimal im Rumpf: die beiden Regeln waren schon einmal
// auseinandergelaufen, und das ist der Fehler, den diese Zeile behebt.
#let erste-seite(schritt) = (
  schritt == none or schritt == 1 or papier-modus.get() != "step"
)

/// `buchtiefe` ist die Ebene, auf der diese Folie im Lesezeichenverzeichnis
/// des PDF steht. Sie kommt als Argument und wird nicht hier aus `deck-info`
/// gelesen: eine Lesung an dieser Stelle kostete ein Deck mit vielen
/// Schritten die Konvergenz -- eine Zahl, die aus der laufenden Folie stammt
/// und in deren eigenen Satz zurueckfliesst, ist genau der Kreis, den dieses
/// Paket an mehreren Stellen schon einmal gebaut und wieder ausgebaut hat.
///
/// Der Block ist `nackt`: er ist die Seite, und eine `set block`-Regel des
/// Decks gilt dessen eigenen Blöcken, nicht ihr. Ein `#set block(inset:
/// 10pt)` vor `presentation` rückte sonst auf Papier alles darin um 10pt ein,
/// den Grund der Folie und die Zier eingeschlossen -- die Zier dort, aber nicht
/// im Browser (siehe `slide-chrome`).

/// Der Titel einer Folie, wie der Kopf ihn setzt.
///
/// Mit `title-size-long` im Theme nimmt ein Titel, der in `breite` nicht auf
/// eine Zeile passt, diese kleinere Größe; das braucht einen Kontext. Ohne den
/// Schlüssel oder mit `breite: none` bleibt es bei `title-size`.
#let titel-satz(s, t, k, breite: none) = {
  let satz(g) = text(
    ..font-args(t.title-font), size: g * k, weight: t.weight,
    fill: t.title-fill, tracking: t.tracking * k,
    mit-formelschrift(t, [#s.title <ts-slide-title>]),
  )
  let lang = t.at("title-size-long", default: none)
  if lang == none or breite == none or measure(satz(t.title-size)).width <= breite {
    satz(t.title-size)
  } else { satz(lang) }
}

/// Wie breit der Kopf den Titel setzt, für `title-size-long`. In der Spalte
/// eines Themes mit `side` gibt es keine lange Fassung.
#let titel-breite(t, geo) = {
  if "titelspalte" in geo { return none }
  let m = margins(geo)
  let schmaler = t.at("title-inset", default: none)
  geo.width - m.left - m.right - if schmaler == none { 0pt } else { schmaler * geo.scale }
}

/// Die Leinwand einer Folie, wie ihr Rumpf sie sieht.
///
/// Bei einem Theme mit Titelspalte (`side`) ist der Rand auf der Seite, an der
/// die Schrift beginnt, um die Spalte breiter, und `titelspalte` sagt es dem
/// Kopf. Alles, was am Satzspiegel hängt -- Rumpf, Leinwand, Anmerkungen --,
/// rechnet dadurch mit `margins(geo)` wie immer; `ganz` ist die Leinwand ohne
/// Spalte, für Kopf und Zier.
///
/// Ohne `side` kommt `geo` unverändert zurück. Ebenso, wenn die Folie die ganze
/// Breite braucht: `#title-above` steht in ihr; der Titel hat ein zu langes Wort
/// oder mehr als drei Zeilen (kleiner gesetzt wird er nie, sonst schwankte seine
/// Größe von Folie zu Folie); der Rumpf ist für die schmalere Fläche zu hoch;
/// eine Tabelle bräche darin öfter um; oder ein Stück der obersten Ebene mit
/// fester Breite (Bild, Zeichnung) ragt hinaus. Ein solches Stück ist daran zu
/// erkennen, dass es in beiden Breiten gleich hoch und in der großen zwischen
/// beiden breit ist. In einem Raster zählt jede Zelle für sich, gemessen an
/// ihrer Spalte.
///
/// Auch eine Folie mit einem `cue` nimmt die ganze Breite.
///
/// Braucht einen Kontext.
#let seiten-lage(s, style, geo, t) = {
  let spalte = t.at("side", default: none)
  // Die Spalte füllt nur ein Kopf, der sie kennt; ein eingebauter
  // (`header: "plain"`) setzt den Titel über den Inhalt.
  if (spalte == none or type(t.header) != function or "ganz" in geo or s.at("kind", default: "slide") != "slide"
      or s.at("body", default: none) == none or leerer-titel(s.title)
      or s.at("bleed", default: none) != none
      or hat-marke(s.body, "typstage-title-above")) { return geo }
  let breite = spalte.width
  let spalte = spalte.width + spalte.gap
  let k = geo.scale
  let m = margins(geo)
  let weit = geo.width - m.left - m.right
  let eng = weit - spalte * k
  let raum = geo.height - m.top - (t.head-gap + t.foot-gap) * k
  let satz(c) = {
    set text(..font-args(t.font), size: t.size * k, fill: t.ink)
    style(c)
  }
  // Der Titel. Der Zeilenabstand ist hier überall derselbe, also sagt die
  // Höhe, wie viele Zeilen es sind.
  let zeile(c, b) = measure(text(..font-args(t.title-font), size: t.title-size * k,
    weight: t.weight, tracking: t.tracking * k, hyphenate: false, c), width: b).height
  let schritt = zeile([x \ x], auto) - zeile([x], auto)
  if zeile(mit-formelschrift(t, s.title), breite * k) > zeile([x], auto) + 2.5 * schritt { return geo }
  let wort(w) = measure(text(..font-args(t.title-font), size: t.title-size * k,
    weight: t.weight, tracking: t.tracking * k, w)).width
  if plain-text(s.title).split(regex("[\\s\u{00AD}-]+")).any(w => wort(w) > breite * k) { return geo }
  // Schichten eines `cue` lesen beim Setzen, was die Gruppe davor geschrieben
  // hat. Ein Maß mehr davon kostete `examples/vortragen.typ` die Konvergenz;
  // ohne Maß bekommt die Folie den Platz, der sicher reicht.
  if tief(s.body, c => c.at("label", default: none) == <typstage-cue>) { return geo }
  if measure(satz(s.body), width: eng).height > raum { return geo }
  let stuecke(c) = {
    let art = repr(c.func())
    if art == "sequence" { c.children.map(stuecke).join(default: ()) }
    else if art == "styled" { stuecke(c.child) }
    else if art in ("align", "figure") { stuecke(c.body) }
    else if art in ("space", "parbreak", "linebreak", "text", "v", "h", "place",
                    "state-update", "counter-update", "metadata") { () }
    else { (c,) }
  }
  // Fest breit: in beiden Breiten gleich hoch, in der großen aber breiter als
  // die kleine. `measure` schneidet auf die verlangte Breite ab und sagt darum
  // nicht selbst, dass etwas hinausragt.
  let fest(c, eng, weit) = {
    let a = measure(satz(c), width: eng)
    let b = measure(satz(c), width: weit)
    b.width > eng + 1pt and b.width < weit - 1pt and calc.abs((a.height - b.height).pt()) < 0.5
  }
  // Ein Raster (`side-by-side` ist eines) füllt die Breite und verrät sich so
  // nicht: Eine Zeichnung, breiter als ihre Spalte, läuft in die nächste. Darum
  // jede Zelle in der Spalte, die sie in beiden Flächen bekäme. Bei einer
  // Spalte mit `auto` richtet sich die Breite nach dem Inhalt; da ragt nichts.
  let zelle-ragt(c) = {
    let sp = if type(c.columns) == array { c.columns } else { (auto,) * c.columns }
    let n = sp.len()
    let zellen = c.children.filter(z => z.func() not in (grid.hline, grid.vline))
    if (n < 2 or sp.contains(auto) or zellen.any(z => z.func() in (grid.header, grid.footer)
        or (z.func() == grid.cell and (z.at("colspan", default: 1) > 1
            or z.at("rowspan", default: 1) > 1 or z.at("x", default: auto) != auto)))) { return false }
    let luecken = c.at("column-gutter", default: ())
    let luecken = if type(luecken) == array { luecken } else { (luecken,) }
    let breiten(flaeche) = {
      let absolut(w) = if type(w) in (length, ratio, relative) {
        let r = 0% + 0pt + w
        r.ratio * flaeche + r.length.to-absolute()
      } else { 0pt }
      let fr(w) = if type(w) == fraction { w / 1fr } else { 0 }
      let summe = sp.map(fr).sum()
      let luft = if luecken.len() == 0 { 0pt } else {
        range(n - 1).map(i => absolut(luecken.at(calc.min(i, luecken.len() - 1)))).sum()
      }
      let rest = calc.max(0pt, flaeche - sp.map(absolut).sum() - luft)
      sp.map(w => if fr(w) > 0 { rest * fr(w) / summe } else { absolut(w) })
    }
    let (schmal, breit) = (breiten(eng), breiten(weit))
    zellen.enumerate().any(((i, z)) => {
      let j = calc.rem(i, n)
      stuecke(if z.func() == grid.cell { z.body } else { z }).any(k => fest(k, schmal.at(j), breit.at(j)))
    })
  }
  let starr(c) = {
    if c.func() == grid and zelle-ragt(c) { return true }
    if c.func() == table {
      // Höher heißt: sie bräche öfter um. Und eine Tabelle, die von sich aus
      // breiter wäre als die Fläche, stünde darin zumindest gedrängt.
      return (measure(satz(c), width: eng).height > measure(satz(c), width: weit).height + 0.5pt
        or measure(satz(c)).width > eng)
    }
    fest(c, eng, weit)
  }
  if stuecke(s.body).any(starr) { return geo }
  let r = von-rechts()
  geo + (
    margin: m + if r { (right: m.right + spalte * k) } else { (left: m.left + spalte * k) },
    titelspalte: true, ganz: geo,
  )
}

/// Besteht ein Rumpf aus nichts als Fließtext? Für `lead`.
///
/// Was sich erst beim Setzen auflöst (`anim`, `gap`), zählt nicht dazu: Es wird
/// im Browser für sich gesetzt.
#let nur-text(c) = {
  if type(c) != content { return type(c) == str }
  let art = repr(c.func())
  if art == "sequence" { c.children.all(nur-text) }
  else if art == "styled" { nur-text(c.child) }
  // `at` und kein Feldzugriff: `raw("x")` als Aufruf hat vor dem Setzen kein
  // `block`, und der Bau bräche ab.
  else if art in ("raw", "equation") { not c.at("block", default: false) }
  else { art in ("text", "space", "parbreak", "linebreak", "strong", "emph",
                 "smartquote", "link", "sub", "super", "symbol", "highlight",
                 "underline", "h", "state-update", "counter-update", "metadata") }
}

/// Ist der Rumpf ein einzelner kurzer Satz und sonst nichts?
///
/// Gezählt wird, was offen dasteht: Text, Auszeichnung, Formeln in der Zeile.
/// Zwei Absätze, eine Liste, ein Kasten oder etwas, das erst aufgedeckt wird,
/// sind kein einzelner Satz. Nach Zeichen und nicht nach Höhe: so bleibt der
/// Umbruch aus der Entscheidung heraus.
#let kurzer-satz(body, hoechstens: 140) = {
  // Die Zahl der Zeichen, oder `none` für etwas anderes als einen Satz.
  let laenge(c) = {
    let art = repr(c.func())
    if art == "sequence" {
      let n = 0
      // Leerraum am Rand der Folie trennt keine Absätze.
      let teile = c.children
      let leer(x) = repr(x.func()) in ("space", "parbreak")
      while teile.len() > 0 and leer(teile.first()) { teile = teile.slice(1) }
      while teile.len() > 0 and leer(teile.last()) { teile = teile.slice(0, -1) }
      for k in teile {
        let m = laenge(k)
        if m == none { return none }
        n += m
      }
      return n
    }
    if art == "styled" { return laenge(c.child) }
    if c.func() == text { return c.text.clusters().len() }
    if c.func() in (strong, emph, underline, highlight, link) { return laenge(c.body) }
    if art in ("space", "smartquote", "linebreak", "symbol") { return 1 }
    if c.func() == math.equation { return if c.at("block", default: false) { none } else { 8 } }
    if c.func() == raw { return if c.at("block", default: false) { none } else { c.text.len() } }
    // Notizen für die Sprecheransicht zeichnen nichts.
    if art in ("metadata", "state-update", "counter-update") { return 0 }
    none
  }
  if type(body) != content { return false }
  let n = laenge(body)
  n != none and n > 0 and n <= hoechstens
}

/// Steht im Fluss des Rumpfs ein `v(1fr)`?
#let fluss-fr(c) = {
  if type(c) != content { return false }
  let art = repr(c.func())
  if art == "sequence" { c.children.any(fluss-fr) }
  else if art == "styled" { fluss-fr(c.child) }
  else { c.func() == v and type(c.amount) == fraction }
}

/// Der Rumpf einer Folie an seinem Platz: `short-body`, `lead`,
/// `roomy` und `body-position`.
///
/// Steht in dem Kasten, den `slide-body` ihm gibt, `breite` breit und `raum`
/// hoch. Ohne diese Schlüssel ist das hier genau `style(s.body)`, ohne
/// Kontext und ohne Messung. `oben` sagt, dass ein Theme mit Titelspalte den
/// Titel über den Inhalt gesetzt hat; dann bestimmt allein `band-height`, wo der
/// Rumpf beginnt.
#let rumpf-satz(s, style, t, k, breite, raum, oben: false) = {
  let lage = t.at("body-position", default: 0%)
  let vorspann = t.at("lead", default: none)
  let weit = t.at("roomy", default: 100%)
  // `short-body` zählt Zeichen und misst nicht; `lead` geht ihm vor.
  let kurz = t.at("short-body", default: 100%)
  let satz = if kurz != 100% and vorspann == none and kurzer-satz(s.body) {
    style(text(size: 1em * (kurz / 100%), s.body))
  } else { style(s.body) }

  // Ein Anteil verteilt, was frei ist. Zuerst frei gemessen: ein Kasten darf
  // umbrechen und stauchte sich sonst in den Platz, statt zu sagen, dass er
  // nicht reicht. Dann im wirklichen Kasten: ein `1fr` darin füllt ihn, und
  // nichts rückt. Der Abstand steht beim Messen mit davor, weil Typst zwischen
  // ihm und dem ersten Block noch seinen eigenen legt.
  let verteilt(satz) = {
    let rumpf = v(1pt) + satz
    let hoehe = raum.to-absolute()
    if measure(rumpf, width: breite).height < hoehe {
      let frei = hoehe - measure(rumpf, width: breite, height: raum).height + 1pt
      if frei > 1.5pt { v(frei * lage) }
      // Ein `v(1fr)` im Fluss nimmt den Platz selbst. Dann nur etwas Luft,
      // damit die erste Zeile nicht am Kopf klebt.
      else if fluss-fr(s.body) {
        let rest = hoehe - measure(rumpf, width: breite).height
        v(calc.min(rest * 0.2, 26pt * k))
      }
    }
  }

  if vorspann == none and weit == 100% and type(lage) == ratio {
    // Ein `context` und kein `layout`: das wäre ein eigener Block mit
    // Absatzabstand darunter, auch wenn gar nichts rückt.
    return if lage > 0% { (context verteilt(satz)) + satz } else { satz }
  }

  context {
    let hoehe = raum.to-absolute()
    let hoch(c) = measure(c, width: breite).height
    let satz = satz
    // Ein, zwei Zeilen Text dürfen größer. Gemessen wird nur, wo das Theme es
    // will und wo nur Text steht.
    let gross = vorspann != none and nur-text(s.body) and {
      let h = hoch(satz)
      h > 0pt and h < 0.24 * hoehe
    }
    if gross { satz = style(vorspann(t, s.body)) }
    else if (weit != 100% and platzierungen(s.body).len() == 0
             and not undurchsichtig(s.body)) {
      // `roomy`: wenig Inhalt, also größere Schrift. Gemessen wird mit ihr, der
      // Rumpf kann dadurch nie über die Folie wachsen. Nicht, wo sich etwas
      // aufdeckt oder sonst beim Setzen liest: die zusätzliche Messung kostete
      // `examples/vortragen.typ` (drei Karten als `cue-layer`) die Konvergenz.
      let groesser = { set text(size: weit * 1em); satz }
      if hoch(groesser) < 0.62 * hoehe { satz = groesser }
    }
    if type(lage) == ratio {
      return if lage > 0% { verteilt(satz) + satz } else { satz }
    }

    // Eine Länge: feste Luft unter dem Titel, solange sie da ist. Gefragt wird
    // die Höhe ohne Kasten, ein `1fr` zählt darin null: so beginnt auch eine
    // Folie mit `v(1fr)` auf der Zeile der anderen. Von dem, was frei ist,
    // nimmt sie höchstens drei Fünftel, sonst säße ein Rumpf, der fast füllt,
    // auf der Fußzeile.
    //
    // Ein `place`, das von der oberen Kante zählt, rückt neben Text im Fluss mit
    // ihm, solange es dann noch auf die Folie passt. Steht nichts im Fluss oder
    // zählt es von der Mitte, hat das Deck die Fläche selbst eingeteilt; dann
    // rückt nichts.
    let platz = platzierungen(s.body)
    let leer = platz.len() > 0 and hoch(satz) < 1pt
    let von-der-ecke = leer or platz.any(p => {
      if p.ausrichtung != auto and p.ausrichtung.y == bottom { return false }
      if p.ausrichtung != auto and p.ausrichtung.y == horizon { return true }
      let dy = 0% + 0pt + p.dy
      let unten = (dy.ratio * hoehe + dy.length.to-absolute()
        + measure(style(p.body), width: breite).height)
      unten + (lage * k).to-absolute() > hoehe
    })
    let ab = if oben or von-der-ecke { 0pt } else {
      calc.max(0pt, calc.min((lage * k).to-absolute(), 0.6 * (hoehe - hoch(satz))))
    }
    // Ein Rumpf, der den niedrigeren Kasten nicht verträgt, behält seinen.
    if ab > 0pt and measure(satz, width: breite, height: hoehe - ab).height > hoehe - ab + 0.5pt {
      ab = 0pt
    }
    if ab == 0pt { return satz }
    // Ein eigener Kasten, um die Luft niedriger: So füllt ein `1fr` oder
    // `height: 100%` genau, was darunter bleibt, und ein `place(bottom, ..)`
    // trifft weiter den Fuß.
    v(ab)
    block(..nackt, width: 100%, height: hoehe - ab, above: 0pt, below: 0pt, satz)
  }
}


/// Um wie viel ein Titel über mehrere Zeilen höher baut als derselbe Titel in
/// einer. Null bei einem einzeiligen, sodass sich an ihm nichts verschiebt.
///
/// Die Maße der Themes (`band-height`, `title-size * 1.35`) rechnen mit einer
/// Zeile. Der Rest wird gemessen und aufgeschlagen: gemessen an 14 Themes lag
/// die zweite Zeile sonst unter dem Rumpf oder außerhalb des Bandes, und
/// `overflow` sah es nicht, weil es nur den Rumpf misst.
///
/// Verglichen wird mit demselben Titel ohne Umbruch und nicht mit einer festen
/// Zeilenhöhe: eine Formel mit Bruch macht auch eine einzelne Zeile höher, und
/// der Kopf hat ihr dafür noch nie Platz gegeben.
///
/// Braucht einen Kontext. `measure` nimmt dessen Stil und nicht den der Folie
/// (`slide-body` setzt seine Schrift darin), also steht die Schrift hier dabei.
#let titel-mehr(s, t, geo) = {
  if leerer-titel(s.title) or "titelspalte" in geo { return 0pt }
  let k = geo.scale
  let m = margins(geo)
  let hoehe(b, einzeilig) = {
    let titel = titel-satz(s, t, k,
      breite: if einzeilig { none } else { titel-breite(t, geo) })
    let satz = if type(t.header) == function { kopf-satz(t, titel, k, b) }
               else { block(width: b, titel) }
    if satz == none { return 0pt }
    measure({
      set text(..font-args(t.font), size: t.size * k)
      show linebreak: it => if einzeilig { [ ] } else { it }
      satz
    }).height
  }
  let mehr = hoehe(geo.width - m.left - m.right, false) - hoehe(100 * geo.width, true)
  // Unter einem halben Punkt ist es Rundung.
  if mehr > 0.5pt { mehr } else { 0pt }
}

/// Wie hoch der Kopf einer Folie baut: Band, Titelzeile oder nur der Rand.
///
/// Steht hier und nicht mitten in `slide-body`, weil die Leinwand dieselbe
/// Rechnung braucht: Sie muss wissen, wo der Rumpf beginnt, um zu sagen, wie
/// weit er nach unten reicht.
#let kopf-hoehe(s, t, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let titel = not leerer-titel(s.title)
  let randlos = s.at("bleed", default: none)
  // In der Titelspalte (`side`) steht der Titel neben dem Rumpf.
  if not titel or "titelspalte" in geo { return m.top }
  let mehr = titel-mehr(s, t, geo)
  if t.header == "band" or type(t.header) == function { return t.band-height * k + mehr }
  let strich = if t.rule-size > 0pt {
    t.rule-size * k + t.title-size * 0.34 * k
  } else { 0pt }
  let lauf = if randlos == none { lauf-hoehe(t, k) } else { 0pt }
  m.top + lauf + t.title-size * 1.35 * k + strich + mehr
}

/// Was der Kopf einer Folie zeichnet: Band und Titel, oder Titelzeile und
/// Strich. `none`, wenn die Folie keinen Titel trägt.
///
/// Steht für sich, weil ihn zwei setzen: `slide-body` mitten in der Folie --
/// und, sobald die Folie auf einer Leinwand steht, `kopf-ebene` als eigene
/// Schicht über ihr. Die schwenkt nicht mit: Eine Rechnung, die nach unten
/// weiterläuft, nähme den Titel sonst mit hinaus, und gerade er soll stehen
/// bleiben.
#let kopf-teile(s, t, geo) = {
  if leerer-titel(s.title) { return none }
  let k = geo.scale
  let m = margins(geo)
  let inner = geo.width - m.left - m.right
  let mehr = titel-mehr(s, t, geo)
  let bar = t.band-height * k + mehr
  let randlos = s.at("bleed", default: none)
  let lauf = if randlos == none { lauf-hoehe(t, k) } else { 0pt }
  // Die neuen Themes setzen den Titel in Tinte. Bittet ein Deck eines davon um
  // das Band, stünde Tinte auf Tinte; dann nimmt der Titel, was darauf lesbar
  // ist. Themes ohne `setup`, also auch `legacy`, bleiben, wie sie waren.
  let t = if t.header == "band" and t.at("setup", default: none) != none {
    t + (title-fill: lesbar(t.strong, t.title-fill, white, t.paper, t.ink))
  } else { t }
  let titel-text = titel-satz(s, t, k, breite: titel-breite(t, geo))
  if type(t.header) == function {
    // Der Kopf als ganzes Bild: das Theme setzt den fertig gestalteten Titel
    // selbst, auf die volle Folie. Wie tief der Rumpf beginnt, sagt
    // `band-height`, wie beim Band. `title-extra` ist die Mehrhöhe eines
    // Titels über mehrere Zeilen, für einen Kopf mit fester Höhe.
    // `side` sagt, ob der Titel in seiner Spalte steht (`seiten-lage`).
    (t.header)(t, titel-text, geo.at("ganz", default: geo),
               s + (title-extra: mehr, side: "titelspalte" in geo))
  } else if t.header == "band" {
    place(top + left, {
      set rect(fill: t.strong, stroke: none)
      [#rect(width: 100%, height: bar) <ts-slide-header-band>]
    })
    am-anfang(top, m,
      block(width: inner, height: bar, align(start + horizon, titel-text)))
  } else {
    // The same trap as in the callout: without `above`/`below` set, the
    // paragraph spacing would additionally sit between the title and
    // the line, and the line would slide towards the content instead
    // of the title.
    am-anfang(top, m, dy: m.top + lauf, block(width: inner, {
      block(above: 0pt, below: 0pt, titel-text)
      if t.rule-size > 0pt {
        block(above: t.title-size * 0.34 * k, below: 0pt, {
          set rect(fill: t.rule-fill, stroke: none)
          [#rect(width: 100%, height: t.rule-size * k) <ts-slide-title-rule>]
        })
      }
    }))
  }
}

#let slide-body(s, style, geo, t, chrome: true, overflow: "none",
                schritt: none, nr: none, buchtiefe: 1, rumpf-hoehe: auto,
                kopf-oben: true) = block(
  ..nackt, width: geo.width, height: geo.height,
{
  // Ueberschriften, die ein Deck selbst in einen Folienrumpf schreibt, tragen
  // KEIN eigenes Lesezeichen. Sie bekaemen sonst eines neben dem der Folie,
  // und unter `pages: "step"` je Schrittseite noch eines: gemessen stand
  // derselbe Name viermal im Verzeichnis und zeigte auf Seiten, auf denen er
  // gar nicht steht. Genau das hat ein Melder als "deviate from normal Typst"
  // beschrieben. Das Lesezeichen der Folie unten setzt `bookmarked` als
  // Argument und sticht diese Regel damit aus.
  set heading(bookmarked: false)
  papier-schritt.update(schritt)
  // A mark at the end of the slide, so that a footer inside it can ask the
  // step cursor how far it got. The mark carries the slide's running number,
  // which is what `info()` matches on.
  //
  // The reading is taken off the *counter* at this mark rather than filed into
  // a state here and read back from there, and that is not a matter of taste.
  // A cursor-reading group such as `stagger` or `tiles` builds its step
  // numbers out of what it read, so the cursor already sits at the end of a
  // chain several layout runs long; writing that value into a state puts one
  // more run on top, and Typst allows five. Measured on a slide with two such
  // groups: with the state, "did not converge" in both outputs; reading the
  // counter at this mark, the same slide behaves exactly as it did before
  // `info()` existed.
  //
  // `place`, so it takes no room in the flow. The block is exactly slide-high
  // and already full; anything joined into it after the ground rect would sit
  // in a flow that has nothing left to give.
  //
  // Machinery, not a shape, so it is named like the bridge's marker and not
  // like the `ts-` labels a deck restyles.
  // Diese Marke nur einmal je Folie: ihre Zahl darf nicht mit der Seitenzahl
  // wachsen, sonst konvergiert das Dokument nicht.
  let schritt-summe = place(top + left, context {
    // Nur einmal je Folie: `info()` fragt diese Marke ab, und ihre Zahl darf
    // nicht mit der Seitenzahl wachsen.
    // Nur im Browser. Auf Papier setzt jede Folie mehrere Seiten, und die
    // Marke käme je Seite noch einmal -- ihre Zahl wüchse mit der Seitenzahl,
    // die Seitenzahl hängt an ihr, und daran gibt Typst auf. Dort sagt
    // `papier-zahlen` dasselbe, ohne zu wachsen.
    if ist-html() {
      [#metadata(deck-info.get().nr) <typstage-slide-end>]
    }
    // Die Halte dieser Folie und ihre Schrittzahl unter ihre Nummer schreiben.
    // Hier und nicht im Element selbst: dort kostete die Folienlesung die
    // Konvergenz.
    //
    // Gelesen wird das nur noch von `info()`. Wie viele Seiten eine Folie
    // unter `pages: "step"` bekommt, liest `presentation` an einer eigenen
    // Marke hinter der ersten Seite ab, einen Layoutlauf früher, als dieser
    // Zustand es sagen kann: geschrieben aus einer Lesung, steht er erst im
    // Lauf danach da.
    let nr = str(deck-info.get().nr)
    let n = calc.max(1, step-cursor.get().first())
    papier-zahlen.update(d => if d.at(nr, default: none) == n { d }
                              else { d + ((nr): n) })
  })
  // Nur auf der ersten Seite einer Folie. `contents()` fragt diese Marke ab;
  // käme sie je Seite noch einmal, wüchse ihre Zahl mit der Seitenzahl, und
  // die Seitenzahl hängt an dem, was die Folie an Schritten hat -- eine
  // Rückkopplung, die Typst nach fünf Läufen aufgibt. Gemessen an einem Deck
  // mit `contents()` und `pages: "step"`: "query for elements labelled
  // `typstage-slide-target` did not stabilize".
  //
  // Geprüft wird das Argument und nicht der Zustand: ein Vergleich, keine
  // Lesung. Der Verweis führt damit auf die erste Seite der Folie, und das ist
  // die richtige -- dort schlägt sie auf.
  // Die Nummer kommt als Argument und nicht aus `deck-info`: der Fund steht in
  // einem `place`, und platzierter Inhalt löst seinen `context` unzuverlässig
  // auf, sobald eine Folie mehrere Seiten setzt. Gemessen bei `pages: "step"`
  // fehlten dadurch Marken und andere kamen dreifach -- `contents()` fand sein
  // Ziel nicht mehr und brach ab.
  let navigations-ziel = context if erste-seite(schritt) {
    place(center + horizon, [#metadata(nr) <typstage-slide-target>])
  }
  // Everything below is measured on the default canvas and scaled with it, so
  // a smaller or wider slide keeps its proportions.
  let geo = seiten-lage(s, style, geo, t)
  let k = geo.scale
  let m = margins(geo)
  let inner = geo.width - m.left - m.right
  // Font size: on an 841pt wide canvas, Typst's default of 11pt is fine
  // print; a theme here sets around 19pt.
  //
  // Font, size and text color are set *here*, not in the `style` hook:
  // that sits further inside, and whatever is set there overrides the
  // theme.
  set text(..font-args(t.font), size: t.size * k, fill: t.ink)
  // No label around these two: their parts carry their own, and a collective
  // `ts-title-slide` would have read like `ts-slide-title` with the words
  // swapped. A theme bringing its own title slide function draws none of
  // them, and nothing warns about that.
  if s.kind == "title" {
    mit-formelschrift(t, (t.title-slide)(t, s, geo))
  } else if s.kind == "section" {
    let title = if s.section-numbering == none { s.title } else {
      let prefix = if type(s.section-numbering) == function {
        (s.section-numbering)(s.number)
      } else {
        numbering(s.section-numbering, s.number)
      }
      [#prefix #s.title]
    }
    mit-formelschrift(t, (t.section)(t, s + (title: title), geo))
    // Der Rückverweis auf das Verzeichnis.
    //
    // Das Wort kommt aus `doc-words` und folgt damit `text.lang`, wie der
    // Reiter eines `callout` und die Ersatzzeile eines `embed`. Es stand hier
    // als einziges sichtbare Stück des Themas fest auf Englisch, und ein
    // deutsches Deck trug es unverändert.
    //
    // Die Marke `ts-section-slide-back` steht *in* dem `text`, nicht darum:
    // ein Argument sticht eine `set`-Regel aus, und außerhalb wäre der
    // Verweis nicht umfärbbar. Er ist damit das einzige Stück der
    // Abschnittsseite, das auch dann gezeichnet wird, wenn das Thema eine
    // eigene `section`-Funktion mitbringt -- die anderen `ts-section-slide-*`
    // zeichnet diese Funktion, dieses hier nicht.
    //
    // Welches Verzeichnis: das letzte VOR dieser Folie, und gibt es davor
    // keines, das erste danach. Bisher war es schlicht das erste im Dokument.
    // Ein Deck, das sein Verzeichnis als Trenner vor jeden Abschnitt setzt,
    // schickte damit jeden Rückverweis an den Anfang statt an die Agenda, die
    // eben noch zu sehen war. Und ein Deck, das sein Verzeichnis über den
    // Themenschlüssel `section` auf die Abschnittsseiten selbst legt, bekam
    // einen Verweis auf die Seite, auf der er steht -- gemessen an drei
    // Abschnitten: einer zeigte auf sich selbst, zwei sprangen rückwärts in
    // einen fremden Abschnitt. Liegt ein Verzeichnis auf dieser Folie,
    // unterbleibt der Verweis ganz: es steht schon da, wohin er führen würde.
    // Gibt es überhaupt keines, unterbleibt er ebenfalls -- das war schon so.
    //
    // Gefragt wird im eigenen Dokument: in einem Bündel ist das letzte
    // Verzeichnis vor dieser Folie sonst das des Handzettels, und der Verweis
    // führte aus der HTML und dem Foliensatz dorthin (siehe `im-dokument`).
    //
    // Das Wort, der Körper und das Ob kommen aus `section-back` am Deck; der
    // Ort bleibt hier. Derselbe Zuschnitt wie `section-numbering`: der Wert
    // reist auf dem Abschnittssatz und nicht in einem Themenschlüssel, denn
    // ein Themenschlüssel nähme jeden Tippfehler wortlos an (Wörterbuch-
    // addition) -- und dieses eine Stück malt das Thema ohnehin selbst.
    // Der Satzweg trägt ihn außerdem ohne weitere Zeile in Handzettel,
    // Schrittfassung und `bundle()`.
    let rueck = s.at("section-back", default: auto)
    if rueck != none {
      context {
        // Nur die Marken, die `contents()` selbst gesetzt hat. Seit sie ein
        // Wörterbuch tragen, wäre eine von Hand gesetzte nackte Zahl
        // (`#metadata(5) <typstage-contents>`) ein "cannot access fields on
        // type integer" aus dieser Zeile; gemessen bleibt mit dem Filter der
        // echte Rückverweis richtig, 1 Verweis statt Abbruch. Die Marke ist
        // nirgends dokumentiert -- damit ist sie jetzt wirklich privat.
        let marken = query(im-dokument(<typstage-contents>))
          .filter(mark => type(mark.value) == dictionary)
        let hier = marken.any(mark => mark.value.nr == nr)
        let davor = marken.filter(mark => mark.value.nr < nr)
        let ziel = if davor.len() > 0 { davor.last() }
                   else { marken.find(mark => mark.value.nr > nr) }
        if not hier and ziel != none {
          let wort = doc-word("back-to-contents")
          let koerper = if rueck == auto { wort }
            else if type(rueck) == function {
              rueck((
                location: ziel.location(),
                word: wort,
                contents: (number: ziel.value.number),
                section: (number: s.number, title: title,
                          depth: s.depth, parents: s.parents),
              ))
            } else { rueck }
          if koerper != none {
            // `am-ende` statt `place(bottom + right)`: in LTR Byte für Byte
            // dasselbe, in RTL wandert der Verweis mit der Leserichtung -- an
            // einem arabischen `themes.lesson`-Deck von x 716,2..809,9 auf
            // x 32,0..125,7, Breite unverändert 93,7. Damit steht er nicht
            // mehr auf dem Akzentbalken, den `lesson-section` in RTL auf
            // dieselbe Kante legt.
            //
            // Gebaut wurden für das „Byte für Byte" alle 17 Beispiele; der
            // Umbau hier berührt davon zwei, weil nur sie überhaupt einen
            // Rückverweis tragen: `anziehen` mit 6 und `tour` mit 5, in
            // beiden Ständen dieselben 11 (gezählt vor den neuen Folien des
            // Rundgangs; seitdem trägt er 6). Bei allen 17 ist das Markup ohne
            // die `<script>`- und `<style>`-Blöcke byteweise gleich; die 17
            // rohen HTML wachsen um denselben Betrag, und der steckt
            // vollständig in Laufzeit, Stilblatt und der einen Zeile
            // `"pointer": true` des Zeigepunkts.
            // `back-paper` spart die Fläche unter ihm aus einem Muster aus. Als
            // `outset`: die Schrift bleibt, wo sie ohne es steht.
            let papier = t.at("back-paper", default: none)
            let unterlegt(c) = if papier == none { c } else {
              box(fill: papier, outset: (x: 7pt * k, y: 6pt * k), c)
            }
            am-ende(bottom, m, dy: -m.bottom,
              link(ziel.location(),
                unterlegt(text(size: 11pt * k, fill: {
                       let f = t.at("back-fill", default: none)
                       if f == none { t.accent } else { f }
                     },
                     [#koerper <ts-section-slide-back>]))))
          }
        }
      }
    }
  } else {
    // A slide without a title gets no bar: `slide(none)[…]` or a bare
    // `==`. The body then moves up and gets the height the bar would
    // otherwise have occupied, since otherwise a titleless slide would be
    // smaller than one with a title.
    //
    // Und keine Laufzeile, samt ihrer Höhe. Die blieb bis dahin stehen:
    // Foliennummer, Abschnitt und Haarlinie über einer Folie, die sonst
    // nichts oben trägt, und darunter 27pt Luft (bei `themes.lesson`), die der
    // Rumpf nicht bekam. Leer ist ein Titel, der nichts zeichnet, siehe
    // `leerer-titel`.
    let titel = not leerer-titel(s.title)
    // Der Inhalt eines `bleed`, oder `none`. `presentation` hat ihn schon aus
    // dem Rumpf gezogen; ob eine Folie randlos ist, steht damit vor jedem
    // Layout fest.
    let randlos = s.at("bleed", default: none)
    // How tall the head builds. With the bar, that is set in the theme;
    // without a bar, the title line's height is computed, and only what a
    // title of several lines needs on top is measured.
    // Eine Folie mit `bleed` trägt kein Chrome, also auch keine Laufzeile, und
    // ihr Titel rückt um deren Höhe hinauf.
    let kopf = kopf-hoehe(s, t, geo)
    {
      set rect(fill: t.paper, stroke: none)
      [#rect(width: 100%, height: 100%) <ts-slide-ground>]
    }
    // ── bleed: die Leinwand, direkt über dem Grund ─────────────────────────
    //
    // Vor dem Band, dem Titel und dem Rumpf gesetzt, also unter ihnen; im
    // Browser stehen seine Sprites in der Überlagerung vor denen des Rumpfs,
    // aus demselben Grund, und liegen damit unter ihnen. Der Block ist genau
    // so groß wie die Leinwand und der Rahmen von `.ts-bg` damit, was er war:
    // gegen ihn rechnet die Laufzeit jeden Sprite.
    //
    // `am-anfang` statt `place(top + left, …)`, aus dem Grund, der bei `raum`
    // unten steht: in einem Deck, das von rechts liest, gäbe ein `left` jedem
    // Absatz darin die falsche Seite.
    //
    // `set place(top + start)`: ein `place` ohne Anker setzt Typst an die
    // Stelle im Fluss, und hinter einem Bild in voller Höhe ist die unter der
    // Leinwand. Gemessen stand ein `morph` mit `dy: 60pt` hinter dem Bild bei
    // y = 533.56pt statt 60pt -- außerhalb der Folie. Mit der Regel zählt jedes
    // `place` von der Ecke, wie das Handbuch es sagt. Das Paket setzt seine
    // eigenen `place` alle mit Anker, und `track` reicht beim Hochziehen
    // eines `place` einen nicht genannten nicht weiter; die Regel erreicht
    // also auch `anim(place(dx: …, dy: …, …))`. Ein unverankertes `place` in
    // einem verschachtelten Block im `bleed` geht damit an dessen Oberkante.
    //
    // Durch den `style`-Haken wie der Rumpf: Hintergrund und Sprite werden
    // getrennt gesetzt und bekommen nur so dieselbe Typografie. Der Haken
    // läuft auf einer Folie mit `bleed` deshalb zweimal, und einer, der ein
    // `pad` um alles legt, rückt auch das Bild ein.
    //
    // Die Marke dahinter liest nur die Überlaufprüfung: bis zu ihr stehen die
    // Sprites des `bleed`.
    if randlos != none {
      am-anfang(top, none, block(width: geo.width, height: geo.height, {
        set place(top + start)
        style(randlos)
        [#metadata(none) <typstage-bleed-ende>]
      }))
    }
    // Der Kopf -- es sei denn, er steht schon als eigene Schicht über der
    // Folie (`kopf-ebene`). Dann bliebe er hier auf der Leinwand liegen und
    // schwenkte unter der Schicht hindurch.
    if kopf-oben { kopf-teile(s, t, geo) }
    // `slide-chrome` draws the footer and the progress indicator. In the
    // PDF they belong on the page and are drawn along with it here; in
    // the browser they sit as their own layer above the stage, so that
    // they do not travel along on a slide transition.
    // `place`, not into the flow: `slide-chrome` returns a block at the
    // full slide height. In the flow it would push everything below it
    // away, and its `bottom` anchors would refer to itself instead of to
    // the slide.
    //
    // Eine Folie mit `bleed` gar keins: das Bild reicht bis an die Kante, und
    // eine Nummer, eine Haarlinie oder die Leiste lägen mitten darin.
    //
    // `dx` und `dy` ausdrücklich null: ein `place` ohne sie nimmt, was eine
    // `set place`-Regel des Decks sagt. Im Browser steht die Zier in keinem
    // `place`, sondern als eigener Rahmen über der Bühne; ein
    // `#set place(dx: 10pt, dy: 10pt)` vor `presentation` verschob sie also
    // nur auf Papier, gemessen um 10pt nach rechts unten.
    //
    // Gesetzt wird sie nach dem Rumpf, siehe unten.
    let zier = if chrome and randlos == none {
      place(top + left, dx: 0pt, dy: 0pt,
            slide-chrome(geo.at("ganz", default: geo), t, laufzeile: titel))
    }

    // The room the deck's content gets, and the one measure the overflow
    // check asks against. Everything else the slide shows, the band, the
    // title, the footer, the progress, is drawn beside this block with
    // `place` and takes nothing away from it.
    //
    // Not `place(top + left, …)`, though the block fills the width and the
    // anchor makes no difference to where it lands. `place` hands its
    // alignment down into the body, and a fixed `left` there beat the
    // `start` every paragraph resolves for itself: in a deck that reads from
    // the right, every line sat on the left while the lists and columns
    // around it were already mirrored. `am-anfang` hands down `start`.
    let raum = geo.height - kopf - (t.head-gap + t.foot-gap) * k
    // Der Kasten des Rumpfs. Sonst so hoch wie der Platz zwischen Kopf und
    // Fuß; höher, wenn `mit-leinwand` gemessen hat, dass der Fluss weiter
    // reicht. Das muss so sein: Ein Kasten mit fester Höhe stapelt, was nicht
    // hineinpasst, an seiner Unterkante übereinander, statt es weiterlaufen
    // zu lassen -- eine Rechnung, die über die Folie hinausgeht, käme als
    // Haufen überlappender Blöcke an statt als das, wohin die Ansicht
    // fahren soll.
    //
    // Auf einer Leinwand und auf einer Folie mit `bleed` bleibt der Rumpf, wie
    // und wo er ist; sonst entscheidet `rumpf-satz`.
    am-anfang(top, m, dy: kopf + t.head-gap * k,
      block(width: inner, height: if rumpf-hoehe == auto { raum } else { rumpf-hoehe },
            if rumpf-hoehe == auto and randlos == none {
              rumpf-satz(s, style, t, k, inner, raum,
                         oben: (t.at("side", default: none) != none and titel
                                and "titelspalte" not in geo))
            } else { style(s.body) }))
    // Über dem Rumpf, wie auf der Bühne: Eine gefüllte Schreibfläche bis an den
    // Fuß deckte die Seitenzahl sonst zu.
    zier
    // Die Anmerkungen der Folie, unter dem Rumpf und über der Fußzeile.
    //
    // Gefragt wird die Abfrage und nicht der Rumpf. Ein Gang durch den Inhalt
    // *vor* dem Setzen findet eine Fußnote nur dort, wo sie geschrieben steht:
    // `stagger` und die anderen Aufdeckketten geben ein `context` zurück, und
    // in einen Verschluss sieht kein Gang hinein. Gemessen an einem `stagger`
    // mit zwei Fußnoten fand er null davon, während beide Marken im Satz
    // standen -- ein Verweis ohne Anmerkung, also schlimmer als nichts.
    //
    // Zugeordnet wird über `deck-info` am Ort der Fußnote und nicht über die
    // Seitenzahl: im Handout stehen mehrere Folien auf einer Seite, und nach
    // Seiten gefiltert trüge jede die Anmerkungen aller.
    //
    // Die Nummer kommt aus dem Zähler am Ort der Fußnote und nicht aus der
    // Reihenfolge. Beides ergäbe hier dasselbe, aber nur das eine bleibt
    // richtig, wenn ein Deck `set footnote(numbering: ...)` sagt.
    //
    // `place` wie alles andere, was die Folie neben ihrem Rumpf zeigt: Band,
    // Titel, Fußzeile, Fortschritt. Ein Streifen, der dem Rumpf Höhe abzöge,
    // müsste gemessen werden, und eine gemessene Länge, die in die Höhe des
    // Blocks zurückläuft, ist genau die Rückkopplung, an der dieses Dokument
    // schon zweimal seine Konvergenz verloren hat. So kostet eine Anmerkung
    // den Rumpf nichts, und der Überlaufmelder misst gegen dieselbe Fläche
    // wie zuvor.
    context {
      // Nach Folie *und* Seite. Die Folie allein genügt nicht: `pages: "step"`
      // setzt dieselbe Folie mehrfach, und jede ihrer Seiten trägt dieselben
      // Fußnoten -- gemessen standen die Anmerkungen dreifach untereinander.
      // Die Seite allein genügt auch nicht, siehe das Handout oben.
      // Und nicht aus einem Sprite. Der Rumpf eines verfolgten Elements wird
      // in der Überlagerung ein zweites Mal gesetzt, und seine Fußnoten kämen
      // damit doppelt: gemessen fünf Anmerkungen für drei Fußnoten, die beiden
      // aus einem `stagger` zweimal. Auf Papier gibt es keinen Sprite, dort
      // fiel es nicht auf. Alle drei Lesungen stehen jetzt in
      // `folien-notizen`, weil die Überlagerung dieselbe Liste braucht.
      let fn = folien-notizen(nr, seite: here().page())
      // Im Browser trägt dieser Block keine Tinte mehr, nur noch Luft und
      // Marken: für jede Anmerkung einen Schlitz in Zeilengröße, den die
      // Überlagerung mit einem Sprite füllt. Der Platz steht dabei ab Schritt
      // eins, auch für eine Anmerkung, die erst auf Schritt drei sichtbar wird
      // -- der Schlitz ist `hide`, nicht Weglassen; dieselbe Entscheidung, die
      // `track` für den Rumpf trifft. So springt nichts, wenn die dritte
      // Anmerkung erscheint, und der Fuß der Folie sieht auf Papier aus wie im
      // Browser.
      //
      // Gestapelt wird dabei gar nichts von Hand: Reihenfolge, Zeilenabstand,
      // der Umbruch einer langen Anmerkung über zwei Zeilen und das Wachsen
      // des Stapels nach oben vom `bottom`-Anker aus bleiben unverändert, weil
      // es derselbe Block ist wie zuvor. Zwei Sprites können sich damit nicht
      // überlagern: ihre Marken liegen untereinander, und ein Sprite ist so
      // groß wie seine Marke.
      let im-browser = ist-html()
      // Unter `pages: "step"` blättert der Fuß der Seite wie ihr Rumpf: eine
      // Anmerkung steht erst auf der Seite, auf der auch ihre Marke steht.
      // Verborgen ist die Fußnote, wenn eines der verfolgten Elemente um sie
      // herum auf diesem Schritt verborgen ist -- gefragt mit denselben
      // Funktionen und an denselben Orten wie `track`, siehe `papier-kette`.
      //
      // Der Schritt wird hier gelesen, wie `track` ihn liest, und nur unter
      // `pages: "step"`. Eine Seite je Folie und der Handzettel lesen keinen:
      // dort fragt `papier-verborgen` mit `none` nur, ob eine Kette um die
      // Fußnote *ersetzt* wird, und das ist die Papierregel dieser beiden
      // Fassungen -- eine Fassung, eine Stufe, ein Halt steht dort nicht, und
      // seine Anmerkung auch nicht. Der Handzettel (`none`) fragt so auch dann,
      // wenn ein `bundle` ihm `pages: "step"` mitgibt.
      //
      // Bis dahin zeigten beide die Anmerkungen aller Schritte. Gemessen an
      // `alternatives([Fassung eins#footnote[note-eins]], [Fassung
      // zwei#footnote[note-zwei]])`: oben nur „Fassung zwei", unten „1 note-eins"
      // und „2 note-zwei"; ebenso bei `build` (drei Anmerkungen zu zwei
      // sichtbaren Marken) und `scene`. Die Zeile bleibt als `hide` stehen,
      // damit die Nummern die des Browsers bleiben, wie unter `pages: "step"`.
      //
      // Für die Seite je Folie ist `none` dieselbe Antwort, die `papier-zeigt`
      // mit ihrem Schritt gäbe, und kostet keine Lesung. Sie setzt den letzten
      // Schritt, und dort steht keine ersetzte Fassung mehr: die nächste rückt
      // den Zeiger über sie hinaus. Was nicht ersetzt wird, steht dort ohnehin.
      // Gelesen würde dagegen `papier-schritt`, und das hängt auf dieser
      // Fassung an der Schrittzahl, die `presentation` am Zeiger abliest
      // (vorher an `papier-zahlen.final()`) -- genau die Lesung, vor der der
      // nächste Absatz warnt. Nachgemessen mit dieser Lesung: vier Decks mit
      // Fußnoten in Fassungen, Stufen, Halten, verschachtelten und gedimmten
      // Ketten Bild für Bild dieselben Seiten, vier weitere dieselbe Zahl der
      // Läufe. Sie brächte also nichts als ihr Risiko.
      //
      // Nicht das Argument `schritt`: schon ein Name davon in diesem `context`
      // trägt ihn mit, und auf einer Seite je Folie ist er der letzte Schritt,
      // abgelesen am Zeiger an der Marke `typstage-papier-ende` (siehe
      // `presentation`, vorher aus `papier-zahlen.final()`) -- eine Lesung, die
      // sich zwischen zwei Läufen noch ändert. Der `context` bekam dann jedes
      // Mal eine neue Identität, und was in ihm steht, las erst einen Lauf
      // später. Gemessen an zwei Folien, `== Eins` mit `A` und `== Zwei` mit
      // `#anim[Wb03#footnote[Nb03 #anim[inner]]]`, unter `pages: "slide"`: mit
      // dem Argument hier 3 Meldungen ("did not converge") und keine Anmerkung
      // auf der Seite, ebenso mit nichts als `let _mit = schritt` an dieser
      // Stelle im Stand davor; mit der Lesung 0 Meldungen, und die Anmerkung
      // steht wie vorher. Mit der Marke gilt das weiter: `let _mit = schritt`
      // gibt an demselben Deck 4 Meldungen, ohne die Zeile keine, in vier
      // Läufen.
      let k-seite = if not im-browser and papier-modus.get() == "step" {
        papier-schritt.get()
      }
      let marken = if not im-browser and fn.len() > 0 {
        query(<typstage-papier-kette>)
      } else { () }
      let verborgen(f) = not im-browser and papier-verborgen(f, marken, k-seite)
      if fn.len() > 0 {
        // `nackt`, dieser Block und alles darin, wie die Zier: im Browser
        // steht jede Anmerkung als Sprite von der vollen Breite `inner` in
        // ihrem Schlitz, und eine `set block`-Regel des Decks machte die
        // Schlitze um ihre Einzüge schmaler und höher -- die Laufzeit
        // stauchte den Sprite hinein. Gemessen unter `#set block(inset: 8pt)`
        // an einer langen Anmerkung: ohne die Regel darin stand sie im Browser
        // 8pt höher als auf Papier und endete 27pt früher, ohne das Argument
        // am Block endete sie 13pt früher.
        //
        // Nackt sind aber nur die Rahmen des Pakets. Die Zeile der Anmerkung
        // bekommt die Regel des Decks zurück, wie der Rumpf in `track`: der
        // Sprite (`notiz-sprites` in render.typ) setzt sie mit ihr, und der
        // Schlitz muss so hoch sein wie sie dort. Gelesen hier, vor dem
        // Zurücksetzen. Ohne das verlor unter `#set block(inset: 8pt)` ein
        // eigener Block in einer Anmerkung auf Papier seinen Einzug, und im
        // Browser stauchte die Laufzeit den höheren Sprite in den zu
        // niedrigen Schlitz: bei 1600 px Bühnenbreite stand die Anmerkung
        // 223 px neben ihrem Ort, auf gut zwei Drittel verkleinert.
        let deck-block = (inset: block.inset, outset: block.outset,
                          fill: block.fill, stroke: block.stroke,
                          radius: block.radius, clip: block.clip,
                          width: block.width, height: block.height)
        place(bottom + left, dx: m.left, dy: -(t.foot-gap + 12pt) * k,
          block(..nackt, width: inner, {
            set block(..nackt)
            set text(size: t.size * 0.62 * k, fill: t.muted)
            set par(leading: 0.5em, spacing: 0.35em)
            block(above: 0pt, below: 0.45em, {
              set rect(fill: t.muted, stroke: none)
              [#rect(width: 26%, height: 0.5pt * k) <ts-slide-notes-rule>]
            })
            [#block(width: 100%, {
              for (i, f) in fn.enumerate() {
                // `marker(n)` fasst 16 Bit. Eine Folie mit 32768 Anmerkungen
                // gibt es nicht, aber die Grenze soll reden statt zu
                // vertauschen.
                assert(i < notiz-marke-ab, message:
                  "typstage: a slide cannot carry more than "
                  + str(notiz-marke-ab) + " footnotes.")
                let zahl = counter(footnote).at(f.location()).first()
                let zeile = { set block(..deck-block); notiz-zeile(t, k, zahl, f.body) }
                block(above: if i == 0 { 0pt } else { 0.35em }, below: 0pt,
                      if im-browser {
                        block(width: 100%, fill: marker(notiz-marke-ab + i),
                              hide(zeile))
                      } else if verborgen(f) {
                        // `hide` und nicht Weglassen, aus dem Grund oben: der
                        // Schlitz steht wie im Browser ab Schritt eins, und
                        // keine Anmerkung rückt von Seite zu Seite. Die Nummer
                        // bleibt die des Browsers, weil die verborgene Fußnote
                        // weiter zählt.
                        hide(zeile)
                      } else { zeile })
              }
            }) <ts-slide-notes>]
          }))
      }
    }
    // `place`, like the mark above: the block is already slide-high and full,
    // and the check must not take a single point from the body it measures.
    // Only for slides. A title or a section slide is drawn by the theme with
    // `place` and has no body block to overrun.
    if overflow != "none" {
      place(top + left, context ueberlauf-pruefen(
        deck-info.get().data.slide.number, style(s.body), inner,
        // Gegen den Ausschnitt und nicht gegen die gewachsene Leinwand.
        // Gemessen ist der Melder sonst tot: Er fragt nur nach der Höhe, und
        // auf einer Leinwand ist die Höhe des Rumpfs immer die des Rumpfs.
        // `overflow` steht per Vorgabe auf `"none"` -- wer ihn anschaltet,
        // will wissen, wo der Inhalt über die Folie hinausgeht, und das ist
        // auch dann eine Auskunft, wenn die Ansicht im Vortrag hinterherfährt.
        raum,
        // The step is read off the slide's own reveals, and on paper there
        // are none: every step stands on the page at once.
        //
        // Gemessen wird nur der Rumpf; ein `bleed` läuft nie über. Seine
        // Sprites stehen aber mit in der Liste, aus der der Schritt kommt.
        schritte: ist-html(), randlos: randlos != none))
    }
  }
  // ── Das Lesezeichen dieser Folie ──────────────────────────────────────
  //
  // Ein Foliensatz ohne Lesezeichen ist im Reader ein Stapel ohne Griff. Ein
  // gewoehnliches Typst-Dokument bekommt eines umsonst, weil seine
  // Ueberschriften im Dokument stehen; hier stehen sie nicht mehr, denn sie
  // schneiden das Deck in Folien und werden dabei zu Woerterbuechern
  // (present.typ, `split-body`). Der Folientitel ist danach `text` und keine
  // Ueberschrift mehr -- gemessen: `query(heading).len()` ist in jedem Deck 0,
  // und ein PDF von hier trug ueberhaupt kein /Outlines.
  //
  // Also eine echte Ueberschrift, die nichts setzt: `hide` nimmt ihr die
  // Tinte, `place` den Platz im Fluss. `outlined: false` haelt sie aus einem
  // `outline()`, das ein Deck selbst setzt; `bookmarked: true` ist der einzige
  // Zweck. Gemessen an fuenf Beispieldecks: 75 Seiten Bild fuer Bild
  // unveraendert, und das HTML von drei Decks bytegleich.
  //
  // Nur auf der ERSTEN Seite einer Folie. Ohne `pages: "step"` traegt die
  // einzige Seite die *letzte* Schrittzahl, darum die Frage nach dem Modus und
  // nicht bloss `schritt == 1`.
  //
  // Und nichts im Browser: dort fuehrt die Laufzeit durch das Deck, und ein
  // Lesezeichen gibt es nicht.
  let lesezeichen = place(top + start, context {
    let erste = erste-seite(schritt)
    let titel = s.at("title", default: none)
    // Eine Folie ohne Titel hat nichts zu benennen; ein leerer Eintrag im
    // Verzeichnis ist schlechter als keiner.
    // Und nichts zu benennen hat auch ein Titel, der zwar zeichnet, aber kein
    // Zeichen trägt: ein Kasten, ein Bild, ein `context`. Der zieht sein Band,
    // aber Typst holt aus ihm keine Zeile für das Verzeichnis.
    let leer = leerer-titel(titel) or not titel-hat-text(titel)
    if ist-html() or not erste or leer { [] } else {
      hide(heading(level: buchtiefe, outlined: false, bookmarked: true, titel))
    }
  })
  // Last, because only here has the cursor seen every reveal of the slide.
  navigations-ziel + schritt-summe + lesezeichen
})

/// Die Folie auf ihrer Leinwand.
///
/// Zwei Rechtecke (siehe `leinwand`): Der Ausschnitt ist die Folie, und er
/// schneidet ab; die Leinwand ist, worauf der Rumpf steht. Gewöhnlich sind
/// beide gleich groß, und dann ist das hier genau `slide-body` und sonst
/// nichts -- kein zusätzlicher Block, kein Kontext, keine Messung. Erst wenn
/// der Inhalt über den Ausschnitt hinausgeht, entsteht eine Leinwand.
///
/// Sie entsteht aus dem Inhalt und nicht aus einer Angabe: gemessen wird der
/// Fluss des Rumpfs -- eine Rechnung, die untereinander weiterläuft, macht die
/// Leinwand nach unten größer -- und jedes `place` der obersten Ebene. Der
/// Weg ist von `animo` übernommen, das dieselben zwei Rechtecke kennt; dort
/// steht auch die Messung, warum der Rumpfkasten mitwachsen MUSS statt fest zu
/// bleiben (`slide-body`, `rumpf-hoehe`).
///
/// `fuer-papier` sagt, wohin es geht: Auf Papier gibt es nichts zu schwenken,
/// also wird die ganze Leinwand auf die Seite eingepasst und trägt eine Zeile,
/// die es sagt. Im Browser bleibt sie in voller Größe, und die Bühne zeigt den
/// Ausschnitt.
#let leinwand-mass(s, style, geo, t) = {
  // Titel- und Abschnittsfolien haben keinen Rumpf, der wachsen könnte.
  if s.at("kind", default: "slide") != "slide" or s.at("body", default: none) == none {
    return none
  }
  {
    let geo = seiten-lage(s, style, geo, t)
    let k = geo.scale
    // Alles in Punkten, bevor gerechnet wird. Ein Theme darf seine Maße in
    // `em` angeben -- `themes.lesson` tut es --, und zwei Längen mit `em`
    // darin lassen sich nicht vergleichen: „cannot compare 13.2pt with
    // 388.16pt + -3em", gemessen an drei Aufbauten von `pruefe-zier.js`.
    // `slide-body` kommt ohne diese Auflösung aus, weil es seine Längen nur
    // weiterreicht und nie zwei davon gegeneinander hält.
    //
    // Aufgelöst wird wie im Satz: die Größe des Themas gegen die des
    // Dokuments (`set text(size: t.size * k)` in `slide-body` tut genau das),
    // und jedes weitere `em` des Themas gegen die Größe des Themas.
    let doc-groesse = text.size
    let thema-groesse = (t.size * k).abs + (t.size * k).em * doc-groesse
    //
    // `gegen` ist der Bezug für einen Prozentanteil: `place(dx: 50%)` und ein
    // `margin: 5%` rechnen gegen die Seite, auf der sie stehen. Ein `place`
    // gibt seinen Versatz ohnehin als relative Länge her, auch wenn nur
    // `20pt` dasteht.
    let pt(l, gegen: 0pt) = {
      let r = if type(l) == length { l + 0% } else { l }
      r.length.abs + r.length.em * thema-groesse + gegen * (r.ratio / 100%)
    }
    // Die Folienmaße gegen die Größe des Dokuments: Der Kasten der Folie
    // steht in `slide-body` vor dessen `set text` und rechnet so.
    let folie = (width: geo.width.abs + geo.width.em * doc-groesse,
                 height: geo.height.abs + geo.height.em * doc-groesse)
    let m = margins(geo)
    let m = (left: pt(m.left), right: pt(m.right),
             top: pt(m.top), bottom: pt(m.bottom))
    let inner = folie.width - m.left - m.right
    let kopf = pt(kopf-hoehe(s, t, geo))
    let raum = folie.height - kopf - pt((t.head-gap + t.foot-gap) * k)
    // Der Fluss, an der Breite des Rumpfs gemessen und ohne Höhe begrenzt.
    //
    // Gemessen wird MIT der Schrift des Themas. Ohne diese Zeile misst Typst
    // in der Schrift des Dokuments -- gemessen an einer Rechnung, die über die
    // Folie hinausläuft: 228pt statt der wahren Höhe, und die Leinwand wäre
    // nie gewachsen.
    let fluss = measure(block(width: inner, {
      set text(..font-args(t.font), size: t.size * k, fill: t.ink)
      style(s.body)
    }))
    let hoch = calc.max(raum, fluss.height)
    // Und die platzierten Stücke, in denselben Koordinaten wie der Rumpf.
    //
    // Der Anker zählt mit: `place(bottom + right, dx: 20pt)` steht nicht 20pt
    // von der linken oberen Ecke, sondern 20pt hinter der rechten unteren des
    // Rumpfkastens. Ohne diese Rechnung bekäme eine Folie mit einem solchen
    // `place` eine Leinwand, die es gar nicht braucht -- gemessen an
    // `pruefe-zier.js`, wo genau dieser Aufruf steht.
    //
    // `auto` (ein `place` ohne Anker) steht an seiner Stelle im Fluss, und die
    // ist von hier aus nicht zu erfahren; es zählt wie `top + left`.
    let anker(a, feld) = {
      if a == auto { return none }
      let teil = if feld == "x" { a.x } else { a.y }
      if teil == auto { none } else { teil }
    }
    let versatz(teil, platz) = {
      if teil == center or teil == horizon { platz / 2 }
      else if teil == right or teil == end or teil == bottom { platz }
      else { 0pt }
    }
    let rumpf-oben = kopf + pt(t.head-gap * k)
    let stuecke = platzierungen(s.body).map(pl => {
      let mp = measure(pl.body)
      (x: m.left + versatz(anker(pl.ausrichtung, "x"), inner - mp.width)
          + pt(pl.dx, gegen: inner),
       y: rumpf-oben + versatz(anker(pl.ausrichtung, "y"), hoch - mp.height)
          + pt(pl.dy, gegen: hoch),
       width: mp.width, height: mp.height)
    })
    // Unter dem Fluss bleibt derselbe Fuß wie auf einer gewöhnlichen Folie:
    // Sonst endete die Leinwand an der letzten Zeile, und die Leiste läge auf
    // ihr.
    let lw = leinwand(folie, (x: m.left, y: rumpf-oben,
                              width: inner,
                              height: hoch + pt(t.foot-gap * k)), stuecke)
    if not lw.gewachsen { return none }
    // `folie` reist mit: die Maße des Ausschnitts in Punkten. Das Einpassen
    // auf Papier teilt durch sie, und eine Division mit `em` darin ginge
    // ebensowenig auf wie der Vergleich oben.
    //
    // `fuss` ist, was die Kopfschicht unten zudeckt (`foot-cover`), oder null.
    // `knapp`: Der Inhalt reicht nur in den Streifen der Fußzeile und nicht
    // über die Folie hinaus. Dann entscheidet die Laufzeit (`folgeFahrt`): Steht
    // etwas Aufgedecktes in dem Streifen, schwenkt die Folie, und er wird
    // zugedeckt. Sonst schwenkt sie nie, und die letzte Zeile wäre nirgends zu
    // sehen; dann bleibt er offen.
    let fuss = pt(t.foot-gap * k)
    let deckt = t.at("foot-cover", default: false) and s.at("bleed", default: none) == none
    lw + (rumpf-hoehe: hoch, folie: folie, kopf: kopf, fuss: if deckt { fuss } else { 0pt },
          knapp: lw.height - folie.height <= fuss)
  }
}

/// Die Folie auf ihrer Leinwand, mit dem Maß aus `leinwand-mass`.
///
/// Zwei Stücke statt einem, weil das Maß zweimal gebraucht wird: Im Browser
/// hängt auch die Kopfschicht daran, und eine zweite Messung je Folie kostete
/// einen Layoutdurchgang, den das Paket nicht hat (siehe CONTRIBUTING,
/// „Konvergenz").
///
/// `darauf` ist, was über der Folie liegt und mit ihr skaliert: die Striche
/// der Klasse, in den Koordinaten der Folie und nicht der Leinwand.
#let auf-leinwand(s, style, geo, t, lw, fuer-papier: false, darauf: none,
                  ..args) = {
  {
    let k = geo.scale
    let hoch = lw.rumpf-hoehe
    // Der Grund über die ganze Leinwand, und darauf das Titelband, so breit
    // wie sie: Der Grund von `slide-body` deckt nur den Ausschnitt, und das
    // Band zieht es mit `width: 100%` -- also auch nur bis zur Folienkante.
    // Ohne diese Unterlage stünde alles daneben auf dem Weiß der Seite, und
    // der Schwenk liefe aus dem Band heraus.
    let bar = if not leerer-titel(s.title) and t.header == "band" {
      kopf-hoehe(s, t, geo)
    } else { 0pt }
    let unterlage = {
      place(top + left, {
        set rect(fill: t.paper, stroke: none)
        rect(width: lw.width, height: lw.height)
      })
      if bar > 0pt {
        place(top + left, dy: -lw.oben, {
          set rect(fill: t.strong, stroke: none)
          rect(width: lw.width, height: bar)
        })
      }
    }
    let inhalt = block(..nackt, width: lw.width, height: lw.height, {
      unterlage
      place(top + left, dx: -lw.links, dy: -lw.oben,
            slide-body(s, style, geo, t, rumpf-hoehe: hoch,
                       // Auf Papier zeichnet die Zier unten die ganze
                       // Leinwand ein und nicht die Folie: Die Seite ist ein
                       // Bild, und eine Leiste quer durch seine Mitte läse
                       // sich wie ein Strich durch die Rechnung.
                       chrome: if fuer-papier { false } else { true },
                       ..args))
    })
    if not fuer-papier { return inhalt }
    // Die Zier auf Papier, an der Leinwand ausgerichtet.
    let geo-lw = geo
    geo-lw.width = lw.width
    geo-lw.height = lw.height
    let inhalt = block(..nackt, width: lw.width, height: lw.height, {
      place(top + left, inhalt)
      place(top + left, slide-chrome(geo-lw, t))
      if darauf != none { place(top + left, dx: -lw.links, dy: -lw.oben, darauf) }
    })
    // Einpassen: die ganze Leinwand auf die Seite, mittig, und in dem Rand,
    // der dabei frei bleibt, die Zeile, die sagt, was im Vortrag geschieht.
    // Eingepasst wird in die Seite MINUS einem Streifen für die Zeile unten:
    // Passte die Leinwand in die ganze Seite, stünde die Zeile auf dem Bild.
    let seite = lw.folie
    let streifen = 11pt * k
    let f = calc.min(seite.width / lw.width, (seite.height - streifen) / lw.height)
    block(..nackt, width: seite.width, height: seite.height, {
      // Das Papier der Folie auch neben der verkleinerten Leinwand. Die
      // veralteten Themes lassen den Rand weiß, wie bis 0.6.0.
      if t.at("paper-beside", default: true) {
        place(top + left, {
          set rect(fill: t.paper, stroke: none)
          rect(width: 100%, height: 100%)
        })
      }
      place(top + center, dy: (seite.height - streifen - lw.height * f) / 2,
            scale(inhalt, x: f * 100%, y: f * 100%, reflow: false,
                  origin: top + center))
      // Die Marke macht die Zeile auffindbar: Die Papierprobe fragt mit
      // `typst query` nach ihr, statt den Text aus dem PDF zu klauben.
      //
      // Der Satz kommt aus dem Wörterbuch und nicht von hier: Ein deutsches
      // Deck trug sonst eine englische Zeile unter seiner Folie, während
      // alles andere daneben seiner Sprache folgt.
      place(bottom + center, dy: -2pt,
            [#text(size: 8pt * k, fill: t.muted,
                 doc-word("canvas-note")(
                   str(calc.round(lw.width / seite.width, digits: 2)),
                   str(calc.round(lw.height / seite.height, digits: 2))))
              <ts-canvas-note>])
    })
  }
}

/// Die Folie, gewachsen oder nicht -- für alles außer dem Browser.
///
/// Auf Papier gibt es keine Kopfschicht: Die ganze Leinwand steht auf der
/// Seite, und der Kopf steht da, wo er hingehört. Deshalb reicht hier die eine
/// Funktion, und nur `present.typ` nimmt für HTML die zwei Stücke auseinander.
#let mit-leinwand(s, style, geo, t, fuer-papier: false, darauf: none, ..args) = context {
  let lw = leinwand-mass(s, style, geo, t)
  if lw == none {
    let folie = slide-body(s, style, geo, t, ..args)
    if darauf == none { folie } else {
      block(..nackt, width: geo.width, height: geo.height,
            folie + place(top + left, darauf))
    }
  } else {
    auf-leinwand(s, style, geo, t, lw, fuer-papier: fuer-papier,
                 darauf: darauf, ..args)
  }
}

/// Der Kopf als eigene Schicht über der Leinwand.
///
/// Nur für den Browser, und nur für eine Folie, deren Leinwand gewachsen ist:
/// Die Bühne schwenkt über die Leinwand, und ohne diese Schicht führe der
/// Titel mit hinaus. Sie liegt über allem, was schwenkt, und deckt den Kopf
/// ab -- eine Rechnung, die nach oben aus dem Bild fährt, verschwindet unter
/// ihr statt durch den Titel hindurch.
///
/// `lw` ist das Maß aus `leinwand-mass`. Sagt es, dass der Fuß zugedeckt wird
/// (`foot-cover`), hält die Laufzeit das Aufgedeckte darüber (`folgeFahrt`).
///
/// `none`, wenn die Folie keinen Titel trägt und kein Fuß zuzudecken ist: Dann
/// gibt es nichts anzuheften, und `present.typ` setzt die Schicht gar nicht erst.
#let kopf-ebene(s, geo, t, lw) = {
  let teile = kopf-teile(s, t, geo)
  let randlos = s.at("bleed", default: none) != none
  // Mit `foot-cover` reicht die Schicht über die ganze Folie und legt auch
  // unter die Fußzeile Papier. Die Zier selbst liegt noch darüber.
  let fuss = lw.fuss > 0pt
  if teile == none and not fuss { return none }
  let hoch = if teile == none { 0pt } else { kopf-hoehe(s, t, geo) }
  block(..nackt, width: geo.width, height: if fuss { geo.height } else { hoch }, {
    if fuss {
      place(bottom + left, {
        set rect(fill: t.paper, stroke: none)
        // Ein wenig unter der Kante des Rumpfs: Unterlängen und Rahmen der
        // letzten Zeile hängen über sie hinaus.
        // Im Block, damit die Marke im SVG ankommt: die Laufzeit blendet ihn aus.
        [#block(..nackt, width: 100%, height: lw.fuss - 6pt * geo.scale,
          rect(width: 100%, height: 100%)) <typstage-foot-cover>]
      })
    }
    // Der Grund unter dem Kopf, damit nichts durch ihn hindurchfährt. Nicht
    // auf einer Folie mit `bleed`: Dort reicht das Bild bis an die Kante, und
    // ein Streifen in Papierfarbe läge mitten darin.
    if teile != none and not randlos {
      place(top + left, {
        set rect(fill: t.paper, stroke: none)
        // Solche Themes setzen den Rumpf weit unter den Titel. Das Papier
        // reicht fast bis zu ihm, sonst führe der Inhalt an die Titelschrift.
        rect(width: 100%, height: hoch
          + if t.at("foot-cover", default: false) { calc.max(0pt, t.head-gap - 8pt) * geo.scale } else { 0pt })
      })
    }
    teile
  })
}

/// A hook that wraps a document template around every body and every sprite.
/// Both have to receive the same typography: they are laid out separately.
#let with-style(s, body) = {
  set text(size: s.style.size, fill: s.style.fill, font: s.style.font,
           weight: s.style.weight, style: s.style.style, lang: s.style.lang,
           dir: s.style.at("dir", default: auto),
           tracking: s.style.at("tracking", default: 0pt),
           spacing: s.style.at("spacing", default: 100% + 0pt))
  set par(leading: s.style.at("leading", default: 0.65em),
          spacing: s.style.at("par-spacing", default: 1.2em),
          justify: s.style.at("justify", default: false),
          first-line-indent: s.style.at("first-line-indent", default: 0pt),
          hanging-indent: s.style.at("hanging-indent", default: 0pt))
  // Die Nummerierung, wie sie am Ort des Elements galt -- siehe `numbering`
  // im Stil, den `track` mitgibt.
  let nummern = s.style.at("numbering", default: none)
  set figure(numbering: nummern.figure) if nummern != none
  set math.equation(numbering: nummern.equation) if nummern != none
  set heading(numbering: nummern.heading) if nummern != none
  // Die Listenzeichen vom Ort des Elements: In einem gefärbten Kasten tragen
  // sie seine Farbe, und den Kasten kennt das einzeln gesetzte Stück nicht.
  let zeichen = s.style.at("list-marker", default: none)
  set list(marker: zeichen) if zeichen != none
  // Die Blockregel vom Ort des Elements (siehe `block` im Stil, den `track`
  // mitgibt).
  set block(..s.style.at("block", default: (:)))
  body
}

/// Slides shrunk onto paper, with room beside or below each one.
///
/// The `slide-body` above is reused unchanged and merely scaled: a handout
/// that redrew the slides could drift away from them.
///
/// Where a slide has a speaker note it stands in that room; where it has none,
/// ruled lines take its place. Both are the same thing really: the space is
/// for whatever is not on the slide itself.
///
/// `darauf(i)` is what lies on top of slide `i`: the strokes of a class.
/// `rest` is a function called in a context behind the last slide; it returns
/// `(bilder: .., texte: ..)`, pages of the size of a slide that become tiles
/// like one, and text that runs over the paper. `dahinter` is set hidden behind
/// the last slide.
#let handout-body(all, facts, style, geo, t, per-page, thema: none,
                  overflow: "none", darauf: i => none, dahinter: none,
                  rest: none, loesungen: false, notizen: true,
                  tafeln: i => ()) = {
  // Which theme a single slide is set in. A slide carrying `invert` is set in
  // the turned palette on paper too, or the handout would show a different
  // slide than the talk did. `presentation` hands the function in only for a
  // deck that inverts somewhere; without it nothing per slide is written into
  // the theme state, and a deck that never inverts builds exactly as it did.
  let wechselt = thema != none
  let thema = if thema == none { s => t } else { thema }
  set page(paper: "a4", margin: (x: 1.5cm, y: 1.4cm))
  // Das Blatt sagt selbst, dass es nicht ausgeteilt werden soll.
  set page(header: context align(right, text(size: 8pt, fill: luma(35%),
    doc-word("teacher-copy")))) if audience == "teacher"
  set text(size: 10pt, fill: t.strong)
  let gap = 14pt
  let column-gap = 10pt
  // A 16:9 slide beside a note column is wide and low. Up to two per upright
  // A4 that wastes most of the page, so there the notes go underneath and the
  // slide takes the full width. From three on, beside is the better use.
  let beside = per-page >= 3
  // One ruled line per pitch. Underneath a slide at least four of them stay,
  // whatever the slide's shape.
  let pitch = 17pt
  let least-room = 4 * pitch

  let lines(height) = {
    let count = calc.max(2, int(height / pitch))
    set line(stroke: 0.4pt + luma(84%))
    [#stack(dir: ttb, spacing: pitch,
            ..range(count).map(_ => line(length: 100%))) <ts-handout-lines>]
  }
  // Die Fassung für die Klasse hat hier nur Linien, die der Lehrkraft unter der
  // Notiz die Lösungen. Leer ist, was nichts zeichnet, nicht was keinen Text
  // hat: eine Notiz nur aus `/ 1:` oder nur aus einem Bild fehlte sonst.
  let room-for-notes(height) = context {
    let note = if mit-privatem and notizen { note-state.get() }
    let note = if not leerer-titel(note) {
      text(size: 9pt, fill: luma(35%), privat([#note <ts-handout-note>], "a speaker note"))
    }
    let dazu = if loesungen {
      solution-state.get().map(l => text(size: 9pt, fill: luma(20%), loesung-papier(l)))
    } else { () }
    if note == none and dazu.len() == 0 { lines(height) } else { note + dazu.join() }
  }

  // Each slide with what the deck knows about it, so the count keeps running
  // across the page breaks. The counting itself happened once, in
  // `presentation`; here the entries are only paired up with their slides.
  let numbered = all.enumerate().map(((i, s)) => (slide: s, fakten: facts.at(i),
                                                   darauf: darauf(i)))

  // One `layout` per sheet, not per row: asked again further down the page it
  // would report the *remaining* height, and every slide would come out a
  // different size.
  let boegen(items) = items.chunks(per-page).map(sheet => layout(room => {
    let share = (room.height - (per-page - 1) * gap) / per-page
    let note-column = calc.max(4.2cm, room.width * 0.26)
    let w = if beside {
      calc.min(room.width - note-column - column-gap,
               share * (geo.width / geo.height))
    } else {
      // The full width, unless that leaves nothing underneath: a 4:3 slide at
      // two per page is nearly as tall as its share, and the notes came out
      // with a negative height. Then the slide gives way, not the room.
      calc.min(room.width, (share - least-room - 8pt) * (geo.width / geo.height))
    }
    let h = w * (geo.height / geo.width)
    // The frame's own look travels through a `set` rule, so a label rule can
    // reach it; the shrunk slide inside gets the surrounding style put back,
    // or it would inherit the frame's stroke and radius and draw a second
    // border around itself.
    let framed(item) = context {
      let aussen = umgebungs-block()
      set block(radius: 2pt, stroke: 0.5pt + luma(72%))
      [#block(width: w, height: h, clip: true, breakable: false, {
        set block(fill: aussen.fill, stroke: aussen.stroke, radius: aussen.radius)
        // Anchored at the left by name. The slide keeps its full width under
        // the scaling and is wider than this frame, and a frame aligns what
        // overhangs it by `start`: in a deck that reads from the right that
        // is the right edge, the slide slid left by the overhang and the
        // frame showed nothing. The slide inside places its own parts with
        // `start` again, so nothing in it reads from the wrong side.
        // Über `mit-leinwand` und nicht direkt über `slide-body`: Eine Folie,
        // deren Inhalt über den Ausschnitt hinausgeht, kommt auf Papier
        // eingepasst und mit ihrer Randnotiz -- auf dem Handzettel genauso wie
        // auf der Folienseite. Ohne das stünde hier der Ausschnitt, und was
        // daneben liegt, hätte der Rahmen weggeschnitten.
        align(top + left, scale(w / geo.width * 100%, origin: top + left,
              if "bild" in item { item.bild } else {
              mit-leinwand(item.slide, style, geo, thema(item.slide),
                         fuer-papier: true, darauf: item.darauf,
                         overflow: overflow, nr: item.fakten.nr,
                         buchtiefe: if item.slide.kind == "section" {
                           item.slide.at("depth", default: 1)
                         } else if item.slide.kind == "title" { 1 } else {
                           item.fakten.data.at("levels", default: ()).len() + 1
                         }) }))
      }) <ts-handout-frame>]
    }

    let rows = sheet.map(item => {
      // Eine Kachel mit Resten ist keine Folie: sie zählt nicht und trägt
      // keine Notiz, auch nicht die der letzten Folie davor.
      if "bild" in item { note-state.update(none); solution-state.update(()) } else {
      // Counted here too, not only in the other two branches: a companion
      // package resolves its targets per slide, and without this every applet
      // in the deck would look as if it stood on the same one.
      slide-counter.step()
      // What the deck knows about this slide, before it is laid out: the
      // shrunk slide draws its own chrome and reads the numbers from here,
      // exactly as the full-size one does.
      deck-info.update(item.fakten)
      if wechselt { theme-state.update(thema(item.slide)) }
      step-cursor.update(0)
      // Und die Basen der cue-Gruppen. Dass eine Gruppe zu *einer* Folie
      // gehoert, haengt an dieser Zeile: geleert wird hier, gelesen in `cue`,
      // und damit zaehlt jede Folie ihre Punkte von 1. Der Weg ueber den
      // Folienzaehler waere ein Lesen von Introspektion in gemessenem Inhalt
      // und braechte das Dokument um seine Konvergenz -- ein reines
      // Schreiben an dieser Stelle nicht.
      cue-basis.update(_ => (:))
      szene-gruppen.update(_ => (:))
      stagger-gruppen.update(_ => (:))
      step-here.update(())
      sprite-number.update(none)
      counter(footnote).update(0)
      flaechen-zuruecksetzen(item.fakten)
      // The slide's own `speaker-note` may overwrite this while it is laid
      // out, which is why the note is only read afterwards.
      note-state.update(item.slide.note)
      solution-state.update(())
      }
      if beside {
        grid(columns: (w, 1fr), column-gutter: column-gap, align: top,
             framed(item), room-for-notes(h))
      } else {
        framed(item)
        v(8pt, weak: true)
        // Fixed height, so every row is exactly its share of the page and the
        // rows below do not creep upwards when a note runs short.
        //
        // Reicht der Platz nicht, wächst die Zeile und das Blatt bricht um.
        // Mit fester Höhe liefe eine Notiz mit Tabelle und Zeichnung in die
        // nächste Folie hinein.
        context {
          let platz = share - h - 8pt
          let inhalt = room-for-notes(platz)
          let mass = measure(block(width: w, inhalt)).height
          block(width: w, height: if mass <= platz { platz } else { auto }, inhalt)
        }
      }
    })
    // Weak, here and above: a block in a flow carries the paragraph spacing
    // on both sides, and a strong `v` does not take its place but stands
    // beside it. Measured, 8pt came out as 20pt and the gap as 26pt. The
    // arithmetic above has no slack for that -- with notes below the slide,
    // or beside a 4:3 slide, every sheet ran a hair over its page and left a
    // page behind that carried one ruled line. A weak spacing is what the
    // sum assumes: it replaces the paragraph spacing rather than adding to it.
    rows.join(v(gap, weak: true))
  })).join(pagebreak(weak: true))

  // Hinter jeder Folie ihre Tafeln, als Kachel ohne Nummer und Notiz.
  boegen(numbered.enumerate().map(((i, e)) => (e, ..tafeln(i).map(b => (bild: b)))).flatten())
  dahinter
  if rest != none {
    context {
      let (bilder, texte) = rest()
      if bilder.len() > 0 {
        pagebreak(weak: true)
        boegen(bilder.map(b => (bild: b)))
      }
      // Text läuft über das Blatt und steht nicht in einer Kachel: auf ein
      // Drittel verkleinert liest ihn niemand.
      if texte != none { pagebreak(weak: true); texte }
    }
  }
}

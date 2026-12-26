// Slides, sections and what belongs to a single slide.

#import "themes.typ": lesbar
#import "zustand.typ": theme-state
#import "annotations.typ": key-pruefen
#import "notes.typ": loesung-merken, privat-pruefen
#import "internal.typ": (clock-state, deck-info, ist-html, note-state,
                        im-dokument, papier-zahlen-hier,
                        uebergang-pruefen,
                        step-cursor, step-jetzt, transition-state)

/// A regular slide.
///
/// `title: none`, or a bare `==` in heading form, leaves out the title bar;
/// the body then gets the whole area.
///
/// `invert: true` sets this one slide in the palette turned around, for the
/// slide that carries a single number. The ground becomes the palette's text
/// color and the text becomes its ground; `muted`, `border` and `surface` are
/// mixed from those two; `strong` and `accent` carry over unchanged. The
/// chrome follows, so the running header, the footer and the progress bar are
/// set in the same colors as the slide under them.
///
/// Only a regular slide inverts. A title slide and a section slide are whole
/// pictures the theme draws itself, and three of the five bundled themes build
/// them from colors an inversion would not reach; neither takes the argument.
///
/// `key: "third"` names the slide for good. What is written or drawn on it
/// during a talk finds it by its title, or by this name where the title may
/// still change or stands on several slides. In the heading notation a label
/// does the same: `== Exercise <third>`.
#let slide(title: none, note: none, transition: none, invert: false, key: none,
           ..rest) = {
  // So that all three notations work: `slide[body]` (without a title),
  // `slide([title])[body]` and `slide(none)[body]`. A single piece is the
  // body, two are title and body.
  // `..rest` would otherwise swallow any named argument without a word: a
  // deck writing `slide(titel: [X])[…]` would get a slide without a title and
  // no hint why. The same check the palette makes on its keys.
  assert(rest.named().len() == 0,
         message: "typstage: slide() does not know "
                + rest.named().keys().join(", ")
                + ". It takes title, note, transition, invert and key.")
  let teile = rest.pos()
  // Ein drittes Stück fiel sonst ohne ein Wort weg.
  assert(teile.len() <= 2, message:
    "typstage: slide() takes at most two pieces, the title and the body, not "
    + str(teile.len()) + ". For columns put side-by-side() into the body.")
  let kopf = title
  let rumpf = []
  if teile.len() == 1 {
    rumpf = teile.at(0)
  } else if teile.len() >= 2 {
    kopf = teile.at(0)
    rumpf = teile.at(1)
  }
  // Same rule as for `speaker-note`, because this is the other way of writing
  // the same thing. `none` stays legal: that is a slide without a note.
  if note != none { privat-pruefen(note, "a speaker note") }
  (kind: "slide", title: kopf, note: note, transition: transition,
   invert: invert, key: key-pruefen(key, "slide"), body: rumpf)
}

/// The same thing in the heading notation, written into the slide body.
///
/// ```typ
/// == Reached in 2026
/// #invert
/// #statement[74 %]
/// ```
///
/// A marker, like `#pause`, because a heading carries no arguments. Unlike
/// `#pause` it is only looked for, never split on, so the walk goes all the
/// way down: it is found in a `block`, an `align`, a table cell, a grid,
/// however deeply nested, in the heading itself, and behind `#set` and
/// `#show`. It is not found where the content is handed to a closure -- in
/// `context`, `fit`, `anim`, `card` or `alternatives` -- and there nothing
/// happens and nothing is said. Measured, those five are the whole of it;
/// `slide(invert: true)` is the form that never depends on the walk.
///
/// It prints nothing, so it may stand anywhere in the body; it inverts the
/// whole slide either way, not the part after it.
#let invert = metadata("typstage-invert")

/// Sets the title of this slide above the body instead of beside it.
///
/// Only for a theme with a title column (`theme(side: ..)`, as in
/// `themes.editorial`); under any other theme it does nothing. A marker like
/// `#invert`, for a slide whose two or three columns want the full width. A body
/// that does not fit beside the title goes there by itself.
#let title-above = metadata("typstage-title-above")

/// Content laid over the whole canvas, edge to edge.
///
/// ```typ
/// ==
/// #bleed[
///   #image("harbour.jpg", width: 100%, height: 100%, fit: "cover")
///   #place(dx: 480pt, dy: 300pt, morph("k", card[Next stop]))
/// ]
/// ```
///
/// The body gets the canvas: its origin is the corner the text begins at, its
/// room the slide's full width and height, whatever the margins, the title
/// and the running header take. A `place` inside it counts from that corner,
/// with or without an anchor and behind a picture of full height too. It lies
/// right above the slide's ground and below everything else: the title and
/// the rest of the body are drawn on top.
///
/// In a deck that reads from the right that corner is the top right one, and a
/// positive `dx` leads off the slide -- the way Typst's own `place` counts,
/// here and in the slide body. Spell the anchor out to count from the left:
/// `#place(top + left, dx: 40pt, dy: 300pt, ..)` lands at (40, 300) in a
/// Persian deck too, and an `align(start)` around the content keeps the
/// paragraphs inside it on their own side.
///
/// The `style` hook of the deck wraps the bleed as it wraps the slide body: a
/// hook that indents the body with `pad` indents the picture as well, so it no
/// longer reaches the edges. And it runs twice on a slide with `bleed`, once
/// for the canvas and once for the body, so a hook that counts something on
/// the side counts it twice.
///
/// A slide with `bleed` draws no chrome: no running header, no slide number,
/// no footer line, no progress bar. It still counts. That holds for the
/// handout too, where the bleeding slide is then the one without a number;
/// put the number into the bleed yourself where it is wanted on paper.
///
/// `#bleed(none)` is the empty canvas, like `#bleed[]`: a slide without chrome
/// and without a picture. A deck that sets its picture conditionally --
/// `#bleed(if cover != none { image(cover, ..) })` -- needs that.
///
/// It stands at the top level of a regular slide's body, before any other
/// content -- `#set` and `#show` rules, `#invert`, `#transition`,
/// `#speaker-note` and `#class-clock` may come first -- and before the first
/// `#pause`. One per slide.
#let bleed(body) = {
  // Eine Marke, kein Element, das etwas setzt: `presentation` zieht sie aus
  // dem Rumpf, bevor die Pausen ihn schneiden, und `slide-body` legt ihren
  // Inhalt direkt über den Grund. Was davon abhängt -- keine Laufzeile, kein
  // Chrome, keine Kopfhöhe -- entscheidet damit der Schlüssel `bleed` der
  // Folie vor jedem Layout, und keine Lesung fließt in den Satz zurück.
  //
  // Der Wächter im `context` wird nur gesetzt, wo niemand die Marke
  // herausgezogen hat: in einem Block, einem `anim`, auf einer Titelfolie,
  // außerhalb des Decks. Dort stünde der Inhalt sonst still im Fluss, zwischen
  // den Rändern, statt bis an die Kante zu reichen. Das `box` hält Inhalt und
  // Wächter in *einem* Element, das das Etikett trägt (siehe `ist-bleed`).
  //
  // Dieser Kommentar steht im Rumpf und nicht über dem `#let`: zwischen den
  // `///`-Zeilen und der Funktion fand die API-Referenz der Handbücher sie
  // nicht mehr, gemessen fehlte `bleed` dort ganz.
  //
  // `none` wird zu leerem Inhalt. Der Fund reist als *Wert* der Marke, und
  // `presentation` liest ihn mit `funde.at(0, default: none)`: ein `none`
  // darin wäre von "kein bleed gefunden" nicht zu unterscheiden, die Folie
  // behielte ihren Rumpf samt Marke, und der Wächter unten meldete eine
  // Verschachtelung, die niemand geschrieben hat. Ein Deck, das sein Bild
  // bedingt setzt -- `#bleed(if bild != none { image(bild, ..) })` --, schreibt
  // genau das. Leerer Inhalt tut, was `#bleed[]` schon tat: kein Bild, aber
  // eine Folie ohne Chrome.
  let body = if body == none { [] } else { body }
  [#box(width: 0pt, height: 0pt, metadata(body) + context {
    let stand = deck-info.get()
    panic("typstage: bleed() was laid out as a part of the page"
      + (if stand == none or stand.at("nach-deck", default: false) {
           " outside the deck" }
         else if stand.data.slide.numbered { " on slide " + str(stand.data.slide.number) }
         else { " on a title or section slide" })
      + " instead of being taken out of it, so it cannot reach the edges. It "
      + "works only at the top level of a regular slide's body: not inside a "
      + "block, a grid, an align, a list, context, anim, fit, card or "
      + "alternatives, not below a `#show: it => ...` rule that wraps the rest "
      + "of the slide into one of those, not on a title or a section slide, and "
      + "not outside the deck. A label of your own on the call -- `#bleed(..) "
      + "<mine>` -- lands here too: it takes the place of the label bleed() "
      + "sets, and the slide finds the layer by that label.")
  })<typstage-bleed>]
}

/// A section slide.
///
/// `depth` is the level in the heading hierarchy the section stands on: `1`
/// for `=`, `2` for `==` and so on, up to one below the deck's `slide-level`.
/// In the heading notation it comes from the heading; here it is written out.
/// The five bundled themes draw a deeper section more quietly, and a theme of
/// your own reads it from `s.depth`.
///
/// `key` names the section slide for good, as in `slide`.
#let section(title, depth: 1, transition: none, key: none) = {
  assert(type(depth) == int and depth >= 1, message:
    "typstage: section(depth: ..) is the heading level, an integer from 1 "
    + "upwards, not " + repr(depth))
  (kind: "section", title: title, depth: depth, note: none,
   transition: transition, key: key-pruefen(key, "section"), body: none)
}

/// The title slide.
#let title-slide(title: [], subtitle: [], author: [], date: none) = (
  kind: "title", title: title, subtitle: subtitle, author: author,
  date: date, note: none, transition: none, body: none,
)

/// How this slide comes in, otherwise the presentation's setting applies.
///
/// - `"none"`: hard cut.
/// - `"fade"`: cross-fade, nothing moves.
/// - `"slide"`, `"push"`, `"cover"`, `"uncover"`: sliding; `from` says where
///   the new slide comes from: `"right"` (default), `"left"`, `"top"`,
///   `"bottom"`. `push` shoves the old one out, `cover` lies down on top,
///   `uncover` pulls the old one away.
/// - `"zoom"`: `direction: "in"` (default) grows the new one towards you,
///   `"out"` lets it step back from the front.
/// - `"blur"`: blurred across.
/// - `"iris"`, `"wipe"`: an aperture. `direction: "open"` (default) opens the
///   new slide out, `"close"` shuts the old one over it. For the wipe, `from`
///   additionally says which edge it starts at.
/// - `"flip"`, `"cube"`: rotation in space; `axis: "y"` (default) turns about
///   the vertical, `"x"` about the horizontal.
///
/// Backwards each one runs as a true reversal. If a morph meets the slide it
/// cross-fades regardless: the movement is then carried by the morph.
///
/// Under `prefers-reduced-motion: reduce` every kind but `"none"` becomes the
/// cross-fade, over the same duration. See the manual.
#let transition(kind, ..spec) = {
  // Positionsargumente wurden hier wortlos verworfen: `#transition("slide",
  // "links")` uebersetzte und tat nichts. Alle Geschwister sagen es.
  assert(spec.pos().len() == 0, message:
    "typstage: transition() takes the name and then named options, for "
    + "example `#transition(\"slide\", direction: \"left\")`.")
  uebergang-pruefen(kind, "transition")
  transition-state.update((kind: kind) + spec.named())
}

/// What the deck knows about itself, read from inside a slide.
///
/// ```typ
/// #context {
///   let deck = info()
///   [#deck.section.title #h(1fr) #deck.slide.number/#deck.slide.total]
/// }
/// ```
///
/// It is the same reading the built-in chrome does. Every number the package
/// prints on a slide, the footer, the fraction, the length of the progress bar
/// and the running header, comes out of this function and out of no second
/// count, so a hand-built footer and the built-in one cannot disagree.
///
/// What comes back, as a dictionary:
///
/// - `title`, `subtitle`, `author`, `date`: the deck's own particulars, as
///   `presentation` or a `title-slide` received them.
/// - `slide.number`, `slide.total`: this slide and how many there are.
///   Counted the way the footer counts, so title and section slides are not
///   in it.
/// - `slide.numbered`: whether this slide is one of the counted ones. It is
///   `false` on a title slide and on a section slide, and `number` then holds
///   the last slide counted before it, 0 on a cover that opens the deck. A
///   footer can therefore leave its counter slot clear instead of printing a
///   zero into it.
/// - `step.number`, `step.total`: this deck counts in steps as well as in
///   slides, which no footer can guess at. `number` is the step the calling
///   content itself stands on: 1 in the body of a slide, and inside an
///   `anim`, a `stagger` or an `alternatives` the step of that reveal, its
///   first one where it covers several. On paper a slide is one page in its
///   final state, so `number` is `total` there.
/// - `section.number`, `section.total`, `section.title`: which section the
///   slide belongs to, how many the deck has, and its title. The section is
///   always the level directly above the slide, so at the default
///   `slide-level: 2` this is the `=` heading and nothing about it has
///   changed. Before the first such heading, `number` is `0` and `title` is
///   `none`. A deck at `slide-level: 1` has no structure level at all, and
///   then all three read `0`, `0` and `none`.
/// - `levels`: one entry per structure level, from the outermost inwards, so
///   `levels.last()` is the same section as above and `levels.first()` the
///   outermost part. Empty at `slide-level: 1`. Each entry carries
///   `depth` (1 for `=`, 2 for `==`), `title` (`none` while no section of
///   that level is running), `number` and `total` (counted across the whole
///   deck, the way `section` counts), and `index` and `count` (counted among
///   the siblings under the same parent, which is what Beamer prints as
///   `1.2`). `number` never goes back, so it also reads as progress; `title`,
///   `index` and `count` clear when the level above them moves on.
/// - `outline`: the whole structure of the deck, one entry per section slide
///   in the order they come, each with `depth`, `title`, `number` (the same
///   count as in `levels`) and `here`, which is `true` only on that section
///   slide itself. Comparing an entry's `number` with
///   `levels.at(entry.depth - 1).number` says whether it is past, running or
///   still to come, and that is how a progressive agenda is built. An equal
///   number is running only while that level's `index` is not `0`: after a
///   new part, the last chapter of the part before keeps its number there
///   and is past.
///
/// Only in a context. *Before* any presentation has run there is nothing to
/// read and this stops with a message rather than handing out zeros. *After*
/// one it does not: whoever passes the slides as arguments and writes an
/// `info()` below the call still gets the last slide's numbers. Clearing the
/// deck's own record at the end would close that, and it was measured: a slide
/// carrying one reveal beside a `tiles` went from no layout warning to three
/// "did not converge" ones. A corner nobody stands in is not worth that, and in
/// the show-rule notation nothing comes after the deck anyway.
#let info() = {
  let stand = deck-info.get()
  assert(stand != none, message:
    "typstage: info() reads what the deck knows about itself and therefore "
    + "works only inside a presentation.")
  // A footer stands inside the slide whose step count it wants, and that count
  // is only settled once the slide has been laid out. So the count is fetched
  // from the far end: `slide-body` leaves a mark there carrying the slide's
  // number, and the cursor is read at that mark. The same forward reference as
  // "page 3 of 12", and read straight off the counter rather than passed
  // through a state, which would cost one layout run too many.
  let gesamt = if not ist-html() {
    // Auf Papier aus dem Zustand: dort gibt es die Marke nicht, weil eine
    // Folie mehrere Seiten setzen kann. Beides, Zustand und Marke, aus dem
    // eigenen Dokument: in einem Bündel trägt jedes dieselben Foliennummern.
    papier-zahlen-hier().at(str(stand.nr), default: 1)
  } else {
    let ende = query(im-dokument(<typstage-slide-end>)).find(e => e.value == stand.nr)
    if ende == none { 1 } else {
      calc.max(1, step-cursor.at(ende.location()).first())
    }
  }
  stand.data + (step: (
    // Paged output has no current step. Every page shows the slide in its
    // final state, everything at once, so the step shown is the last one.
    number: if ist-html() { step-jetzt() } else { gesamt },
    total: gesamt,
  ))
}

/// How the deck is cut, section by section.
///
/// `info()` says where you are; this says how the whole thing is divided. One
/// entry per section, in the order they come, each with the slides beneath it:
///
/// ```typ
/// #context for a in deck-outline() {
///   [#a.number. #a.title -- slides #a.first to #a.last (#a.count)]
/// }
/// ```
///
/// `first`, `last` and `count` are transitive: a depth-1 section counts the
/// slides of its sub-sections too. A section with no slides under it has
/// `none` for `first` and `last`, and 0 for `count`.
///
/// Read straight off the state every slide already carries. No `query`, no
/// second walk over the document, and the same answer in both outputs.
#let deck-outline() = {
  let stand = deck-info.get()
  assert(stand != none, message:
    "typstage: deck-outline() reads how the deck is cut and therefore works "
    + "only inside a presentation.")
  stand.data.at("structure", default: ())
}

/// A linked contents list for the deck.
///
/// The target is a location rather than a page dictionary, so PDF readers can
/// change pages without changing the reader's zoom. In HTML the runtime maps
/// the generated internal target to the containing slide.
/// `number` replaces the complete number cell and receives one outline entry.
/// `title` replaces the complete linked title cell and receives the entry and
/// its destination location. Both default to the built-in rendering.
/// Set `number: none` to hide the number cell completely.
/// Text styling is controlled by these two renderers as a whole.
/// `layout: "1x1"` keeps one directory item per row; `layout: "1x2"` places
/// directory items in two balanced columns; `layout: "1x2-fill"` fills the
/// first column by available space before flowing into the second.
/// `from` and `to` select an inclusive, one-based range of directory entries;
/// `to: auto` selects through the final entry.
/// `highlight: true` marks the section the talk is in and dims the rest. Where
/// no listed entry is running -- an opening agenda before the first section,
/// or a `from`/`to` range the running section falls outside of -- there is
/// nothing to mark, and the list is then set the way it is without
/// `highlight` rather than dimmed throughout. Every entry still carries
/// `when` (`"past"`, `"running"` or `"coming"`) into `number` and `title`, so
/// a renderer of your own can answer that case differently.
///
/// ```typ
/// #contents(
///   number: entry => [#strong[#entry.number.]],
///   title: (entry, destination) => link(destination)[#entry.title],
/// )
/// ```
#let contents(
  layout: "1x1",
  columns: (auto, 1fr),
  row-gutter: 20pt,
  column-gutter: 16pt,
  from: 1,
  to: auto,
  number: auto,
  title: auto,
  indent: auto,
  highlight: false,
) = context {
  assert(layout in ("1x1", "1x2", "1x2-fill"), message:
    "typstage: contents(layout: ...) expects \"1x1\", \"1x2\" or "
    + "\"1x2-fill\", not "
    + repr(layout))
  assert(type(from) == int and from >= 1, message:
    "typstage: contents(from: ...) expects a positive entry number, not "
    + repr(from))
  assert(to == auto or (type(to) == int and to >= from), message:
    "typstage: contents(to: ...) expects auto or an entry number >= from, not "
    + repr(to))
  assert(indent == auto or indent == none or type(indent) == length, message:
    "typstage: contents(indent: ...) is how far a deeper level steps in: a "
    + "length, `auto` for the default, or `none` to set every level flush. "
    + "Not " + repr(indent))
  assert(type(highlight) == bool, message:
    "typstage: contents(highlight: ...) is true or false -- whether the "
    + "entries say where the talk stands. Not " + repr(highlight))
  let all-entries = deck-outline()
  let last = if to == auto { all-entries.len() } else { to }
  let entries = all-entries.enumerate()
    .filter(((index, entry)) => index + 1 >= from and index + 1 <= last)
    .map(((index, entry)) => entry)
  // Die Farben kommen aus dem Theme, nicht aus `config.typ`. Dort stehen die
  // Konstanten der Vorgabe -- ein Verzeichnis, das sie liest, trägt auf
  // `themes.night` orangene Kreise, während der Akzent des Themes cyan ist,
  // und Titel in #23303f auf fast schwarzem Grund. Gemessen an einem Deck in
  // beiden Themes: unter `default` fiel es nicht auf, weil dessen Akzent
  // zufällig genau diese Konstante ist.
  //
  // `lesbar` wählt die Schrift auf dem Akzent so, wie es der Kontrastvertrag
  // von jedem anderen Baustein des Pakets verlangt.
  let t = theme-state.get()
  // ── Wo der Vortrag gerade steht ─────────────────────────────────────────
  //
  // `levels` nennt je Ebene den laufenden Abschnitt; die Nummer eines Eintrags
  // damit verglichen sagt, ob er vorbei ist, läuft oder noch kommt. So ist das
  // Datenmodell entworfen -- `contents()` hat es bisher nur nicht genutzt.
  // Jeder Eintrag bekommt das als `when` mit, auch die eigenen
  // Renderfunktionen: wer die Hervorhebung anders will, baut sie sich daraus.
  //
  // Die Nummer allein reicht dafür nicht. Sie geht nie zurück, auch nicht,
  // wenn die Ebene darüber weiterzieht: `present.typ` leert beim neuen Teil
  // `title`, `index` und `count` der tieferen Ebenen, `number` behält es als
  // Fortschritt. Gemessen an `= Teil A / == Kap A1 / === s1 / = Teil B /
  // === Mitte / == Kap B1`: auf "Mitte" lasen die Ebenen `number` 2 und 1,
  // "Kap A1" (Nummer 1) kam damit als "running" heraus, während "Teil A"
  // schon "past" war -- in allen vier Fassungen, und ebenso auf der
  // Abschnittsfolie "Teil B" selbst, wenn ein Thema dort ein Verzeichnis
  // setzt. `index` ist 0, solange auf dieser Ebene nichts läuft; bei
  // gleicher Nummer entscheidet es also zwischen laufend und vorbei. Keine
  // neue Lesung: es steht in demselben Eintrag, den `info()` schon liefert,
  // und die 17 Beispieldecks brauchten damit, als die Bedingung dazukam,
  // dieselben Layoutläufe wie vorher. Nachgemessen im Stand danach: Folien 3
  // bzw. 4, Schritte 4, Handzettel 3 bzw. 4, HTML 4 bzw. 5.
  let ebenen = info().levels
  let wann = eintrag => {
    if eintrag.depth > ebenen.len() { return "coming" }
    let ebene = ebenen.at(eintrag.depth - 1)
    if eintrag.number < ebene.number { "past" }
    else if eintrag.number > ebene.number { "coming" }
    else if ebene.index > 0 { "running" }
    else { "past" }
  }
  let schritt = if indent == auto { 1.4em } else if indent == none { 0pt }
                else { indent }
  // ── Eine Hervorhebung, die nichts hervorhebt ────────────────────────────
  //
  // `highlight` verspricht: ein Eintrag steht hell, der Rest tritt zurück.
  // Wo es diesen einen Eintrag nicht gibt, kann das Versprechen nicht
  // eingelöst werden -- und gedämpft wurde trotzdem alles. Gemessen auf einer
  // Eröffnungs-Agenda, also einem `contents()` vor der ersten
  // Abschnittsüberschrift: `levels.first().number` ist dort 0, kein Eintrag
  // ist damit "running", und der dunkelste Bildpunkt der ganzen Liste kam auf
  // 138 von 255 statt auf 1. Eine blasse Liste, die nichts meint. Dieselbe
  // Lage entsteht mit `from`/`to`, wenn der laufende Abschnitt gar nicht im
  // gezeigten Bereich liegt.
  //
  // Also nur dämpfen, wenn es etwas zu heben gibt. Die Bedingung ist genau
  // die Umkehrung des Versprechens und wird über die GEZEIGTEN Einträge
  // gestellt, nicht über die ganze Gliederung -- was nicht auf der Folie
  // steht, kann dort auch nichts hervorheben. Fällt sie, sieht das
  // Verzeichnis aus wie ohne `highlight`; das ist keine Notlösung, sondern
  // die richtige Auskunft: vor dem ersten Abschnitt ist die Agenda eine
  // Agenda und sonst nichts. Den ersten Eintrag hell zu setzen, weil er als
  // nächster kommt, wäre eine Behauptung über den Stand des Vortrags, die
  // nicht stimmt -- dieselbe Haltung, mit der eine Fußzeile auf einer
  // ungezählten Folie ihr Feld frei lässt, statt eine 0 hineinzuschreiben.
  //
  // `entry.when` bleibt davon unberührt: die eigenen Renderfunktionen
  // bekommen weiter die Wahrheit und entscheiden selbst.
  let hebt = highlight and entries.any(e => wann(e) == "running")
  // Gedämpft, was nicht läuft -- und nur wenn `highlight` an ist. Sonst sieht
  // ein Verzeichnis aus wie bisher.
  let blass = farbe => farbe.transparentize(55%)
  let number-render = if number == auto {
    // Kein Kreis. Eine Ziffer in einer gefüllten Ellipse ist eine Form, die
    // nichts sagt -- sie war zudem weiß auf Orange, was den Kontrastvertrag
    // des Pakets (4,5) mit rund 3,0 verfehlt. Die naheliegende Rettung, die
    // Ziffer dunkel zu setzen, liest sich auf Orange kaum besser.
    //
    // Also typografisch statt dekorativ: die Zahl in der ersten Farbe, die
    // auf dem Papier trägt, tabellarische Ziffern, damit zwei- und
    // einstellige Nummern untereinander stehen.
    entry => text(
      fill: {
        let f = lesbar(t.paper, t.accent, t.strong, t.ink)
        if hebt and entry.when != "running" { blass(f) } else { f }
      },
      weight: "medium",
      features: (tnum: 1),
    )[#entry.number.]
  } else if number == none { entry => [] }
  else { number }
  let titel-text(entry) = text(
    fill: if hebt and entry.when != "running" { blass(t.ink) } else { t.ink },
    weight: if hebt and entry.when == "running" { "medium" } else { "regular" },
  )[#entry.title]
  let title-render = if title == auto {
    (entry, destination) => link(destination)[
      #titel-text(entry)
    ]
  } else { title }
  let gesetzt = roh => {
    let entry = roh + (when: wann(roh))
    // Das Ziel im eigenen Dokument. In einem Bündel steht jede Folie in
    // jeder Ausgabe, und `find` nahm das erste Ziel im Bündel: die Einträge
    // im Foliensatz und im Handzettel zeigten in die HTML (siehe
    // `im-dokument`).
    let destination = query(im-dokument(<typstage-slide-target>))
      .find(slide => slide.value == entry.target + 1)
    // Ein PDF bis zur letzten gezeigten Folie: der Abschnitt gehört ins
    // Verzeichnis, seine Folie ist nicht dabei. Die eigene Zeile verzichtet auf
    // den Verweis, eine Funktion des Decks bekommt trotzdem einen Ort und kein
    // `none`, denn `link(none)` bräche ab.
    let title-render = title-render
    if destination == none {
      destination = query(im-dokument(<typstage-slide-target-dahinter>))
        .find(slide => slide.value == entry.target + 1)
      if destination != none and title == auto {
        title-render = (entry, _) => titel-text(entry)
      }
    }
    let destination = destination.location()
    if number == none {
      grid(
        columns: (1fr,),
        title-render(entry, destination),
      )
    } else {
      grid(
        columns: columns,
        column-gutter: column-gutter,
        number-render(entry),
        title-render(entry, destination),
      )
    }
  }
  let item = roh => {
    let einzug = schritt * (roh.depth - 1)
    if einzug == 0pt { gesetzt(roh) } else { pad(left: einzug, gesetzt(roh)) }
  }
  let column-major = {
    let rows = calc.div-euclid(entries.len() + 1, 2)
    let ordered = ()
    for i in range(rows) {
      ordered.push(entries.at(i))
      let second = i + rows
      if second < entries.len() { ordered.push(entries.at(second)) }
    }
    ordered
  }
  let flow = entries.map(entry => block(below: row-gutter, item(entry))).join()
  [
    // Die Marke trägt die Nummer der Folie, auf der dieses Verzeichnis
    // steht. Der Rückverweis der Abschnittsseite vergleicht sie mit seiner
    // eigenen und lässt den Verweis weg, wenn das Verzeichnis auf derselben
    // Folie liegt -- ein Deck, das sein Verzeichnis über den Themenschlüssel
    // `section` auf die Abschnittsseiten selbst legt, bekam sonst einen
    // Verweis auf die Seite, auf der er steht.
    //
    // Die Folienzahl und nicht die Seitenzahl: in der HTML-Ausgabe meldet
    // `location().page()` für jeden Fund 1, ein Vergleich über Seiten hätte
    // den Verweis dort auf jeder Abschnittsseite verschluckt.
    //
    // Zwei Zahlen, kein nacktes `nr` mehr: `number` ist die *gedruckte*
    // Foliennummer dieses Verzeichnisses, die, die auch in der Fußzeile
    // steht, und `section-back` reicht sie als `back.contents.number` an eine
    // eigene Funktion weiter. `info()` steht hier ohnehin schon (`levels`),
    // die zweite Zahl kostet also keine neue Lesung -- gemessen 0 zusätzliche
    // Layoutläufe über alle 17 Beispiele. Ein Wörterbuch und kein Paar, damit
    // ein drittes Feld später nichts umstellt. Wer die Marke von Hand setzt,
    // wird seit dem übergangen: der Rückverweis filtert auf Wörterbücher.
    #metadata((nr: deck-info.get().nr, number: info().slide.number)) <typstage-contents>
    #if layout == "1x2-fill" {
      std.columns(2, gutter: column-gutter)[#flow]
    } else if layout == "1x2" {
      grid(
        columns: (1fr, 1fr),
        row-gutter: row-gutter,
        column-gutter: column-gutter,
        ..column-major.map(item),
      )
    } else {
      grid(
        columns: (1fr,),
        row-gutter: row-gutter,
        ..entries.map(item),
      )
    }
  ]
}

/// A note for the presenter view, which `n` opens in a second window.
///
/// A note is content like any other: lists, formulas, tables, pictures and
/// drawings. `/ 3: …` marks what belongs to step 3, and the speaker view puts
/// it forward when that step is up; `/ Fast ones: …` sets the word in front.
///
/// ```typ
/// #speaker-note[
///   / 1: Question: "Which number is missing?"
///   / 3:
///     - Show: circle $+9$ and $-9$ in the same colour.
///     - Mistake: $x^2 + 6x + 9$ becomes $(x + 9)^2$.
///   #table(columns: 3, [$x$], [1], [2], [$y$], [3], [5])
/// ]
/// ```
///
/// What needs the slide has no place in it and stops with a message: footnotes,
/// `bleed`, `fit`, and everything that appears on a step. A second note on the
/// same slide replaces the first.
///
/// The HTML file carries the note as readable text in its source. To hand a
/// deck out, build it with `--input typstage-audience=students`.
#let speaker-note(body) = {
  privat-pruefen(body, "a speaker note")
  note-state.update(body)
}

/// The solution to a slide, for the speaker only.
///
/// The speaker view shows it at the press of a button. It never reaches the
/// stage, the overview or a PDF; the one exception is the handout built with
/// `--input typstage-audience=teacher`.
///
/// It takes what a `speaker-note` takes, `/ 3: …` for a step included. Several
/// on one slide stand below each other. The solution to a single field goes to
/// the field instead: `textbox("ideas", solution: [..])`.
///
/// The HTML file carries it as readable text in its source, and hiding it from
/// the class takes `--input typstage-audience=students`, which leaves notes
/// and solutions out altogether.
#let solution(body) = loesung-merken(body)

/// Plans a class clock for this slide: how many minutes the work on it is
/// meant to take.
///
/// It starts nothing. `Shift+T` in the presenter view offers the number, the
/// speaker confirms or changes it, and only then does the clock run -- the
/// deck knows how long the task was meant to take, the room decides how long
/// it actually gets. A slide carries at most one; a second call replaces the
/// first, like a second `speaker-note`.
#let class-clock(minutes) = {
  assert(type(minutes) == int or type(minutes) == float,
         message: "class-clock() wants a number of minutes, got "
                  + str(type(minutes)))
  assert(minutes >= 1,
         message: "class-clock() wants at least one minute, got "
                  + str(minutes))
  clock-state.update(calc.round(minutes))
}

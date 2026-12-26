// The look of a presentation: five themes and the blueprint behind them.
//
// A theme is a *dictionary*. Almost everything in it is a value: a color,
// a font, a measure, or a short word for one of the few construction
// kinds (`header`, `footer`, `progress`). Only two entries are functions:
// the title slide and the section slide. The two are whole pictures, not
// a variation of one another; they could only be described with a dozen
// more switches, and even then they would still all be built the same
// way.
//
//   #show: presentation.with(theme: themes.night)
//   #show: presentation.with(theme: themes.lesson + (accent: blue))
//
// The second line is the whole trick to varying a theme: a theme is a
// dictionary, and `+` overwrites individual entries.
//
// The eight color entries are also a *palette*, and `presentation` takes one
// separately (`palettes.typ`). The difference is what each is for: `+` on a
// theme reaches every entry, including the fonts and the measures, while a
// palette reaches the colors and nothing else, and therefore composes with
// any design. `mit-palette` at the bottom of this file is where the two meet.

#import "config.typ": margins
#import "palettes.typ": contrast, invert-palette, palette-keys
#import "richtung.typ": am-anfang

/// The first of the given colors that is readable on `grund`, measured.
///
/// `strong` is the one role a palette cannot settle on its own. In
/// `themes.default` and `themes.editorial` it is a *ground* that carries light
/// text; in `themes.lesson` and `themes.legacy.plain` it is the color of the heading
/// *on* the paper. No single color does both once the paper turns dark, so
/// every place that sets `strong`, or `paper`, as text asks here instead of
/// naming a color outright.
///
/// The pick is a measurement, not a lightness rule, and that distinction is
/// the whole point. A muted sage such as `rgb("#aebdb3")` reads as "light" to
/// a luminance rule, yet white on it measures 1.96 to 1. Here the candidates
/// are weighed by `contrast`, and the first one that reaches 4.5 to 1 wins, so
/// the color a theme names first is the one it keeps wherever that color
/// works. Where none reaches it, the strongest of them is taken rather than
/// nothing.
#let lesbar(grund, ..kandidaten) = {
  let ks = kandidaten.pos()
  let gut = ks.find(c => contrast(c, grund) >= 4.5)
  if gut != none { gut } else { ks.sorted(key: c => -contrast(c, grund)).first() }
}

/// The same for a shape rather than for text.
///
/// A bar, a rule, a marker carries no letterforms, so the contract asks 3.0 of
/// it and not the 4.5 body text wants -- the same two numbers the palette
/// report uses. Of the five bundled themes only `default` and `night` draw a
/// progress indicator at all, and on their own grounds their accent measures
/// 3.26 and 9.77, so both keep the accent and nothing moves. It is the ground
/// an inverted slide puts underneath that this answers: night's cyan measures
/// 1.59 against it.
#let sichtbar(grund, ..kandidaten) = {
  let ks = kandidaten.pos()
  let gut = ks.find(c => contrast(c, grund) >= 3.0)
  if gut != none { gut } else { ks.sorted(key: c => -contrast(c, grund)).first() }
}

/// The full-bleed ground of a title or section slide.
///
/// A `set` rule rather than an argument, so a `show label(..): set rect(..)`
/// in a deck reaches it. An explicit `fill:` on the rect could not be
/// overridden by any rule.
#let grund(farbe, marke) = {
  set rect(fill: farbe, stroke: none)
  if marke == "title" {
    [#rect(width: 100%, height: 100%) <ts-title-slide-ground>]
  } else {
    [#rect(width: 100%, height: 100%) <ts-section-slide-ground>]
  }
}

/// One of the short accent strokes a title or section slide is built from.
#let zierlinie(breite, hoehe, farbe, marke) = {
  set rect(fill: farbe, stroke: none)
  if marke == "title" {
    [#rect(width: breite, height: hoehe) <ts-title-slide-rule>]
  } else {
    [#rect(width: breite, height: hoehe) <ts-section-slide-rule>]
  }
}

/// Font arguments that simply leave out a `none`.
///
/// `text(font: none)` does not exist: anyone who does not want to
/// prescribe a font must not set the argument at all.
#let font-args(f) = if f == none { (:) } else { (font: f) }

/// Pieces stacked one below another, with exactly the given spacing.
///
/// The arguments alternate: content, spacing, content, spacing, content.
/// Necessary because Typst inserts `par.spacing` between two paragraphs
/// and `block.spacing` between two blocks: both add to an explicit
/// `v()`. On a title slide with 24pt base text, that was measured at
/// 29pt extra, which pulled the layout apart. Here only what is written
/// counts.
#let stapel(..teile) = {
  let xs = teile.pos()
  for (i, x) in xs.enumerate() {
    if calc.rem(i, 2) == 0 {
      block(above: if i == 0 { 0pt } else { xs.at(i - 1) }, below: 0pt, x)
    }
  }
}

/// How large the title of a section slide is at a given depth.
///
/// One rule for all five themes, so a deck keeps the same hierarchy when it
/// changes theme. `basis` is the size the theme sets for its outermost level.
///
/// Depth 1 is handed back untouched rather than multiplied by 1.0. Not out of
/// care about floating point but out of care about the output: a deck that
/// never names `slide-level` has only depth 1, and its section slides have to
/// come out of this byte for byte as they did before there were levels at
/// all. Below the third level nothing shrinks further; a fourth structure
/// level needs `slide-level: 5`, and by then size is no longer what is
/// missing.
#let ebenen-groesse(basis, d, k) = if d <= 1 { basis * k } else {
  basis * k * (0.8, 0.68).at(calc.min(d, 3) - 2)
}

/// The line above a section title that says what the section hangs under.
///
/// Only from the second structure level on. At the default `slide-level: 2` a
/// deck has exactly one level, `eltern` is always empty, and no theme ever
/// draws this.
///
/// The color is measured, not named: the five section slides stand on five
/// different grounds, three of them dark. `t.muted` is the deck's own subdued
/// color and comes first; where it does not reach 4.5 to 1 against the ground,
/// the candidates the theme's own title falls back to take over.
#let ebenen-pfad(eltern, grund, t, k, ..hell) = text(
  size: 13pt * k, tracking: 0.6pt * k, weight: "regular",
  fill: lesbar(grund, t.muted, ..hell.pos()),
  [#upper(eltern.map(x => [#x]).join([ · ])) <ts-section-slide-parent>])

// ═══════════════════════════════════════════════════════════════════════════
//  Title and section slides
// ═══════════════════════════════════════════════════════════════════════════
//
// Each of these functions receives `(t, s, geo)`: the theme, the slide
// (with `title`, `subtitle`, `author`, `date`, and on a section slide
// `depth` and `parents`) and the canvas.
// `geo.scale` is the factor by which all measures grow along: every
// number below is meant in points of the default canvas and gets
// multiplied by it.

/// The date, as it appears under a title.
///
/// `date` may be either. A `datetime` is set in the local notation;
/// anyone who wants a different one supplies content directly: `date:
/// [15 September 2026]`. Previously, three title slide functions called
/// `display` without asking. An English deck thereby inevitably got
/// "15.09.2026" under the title, and passing content broke the build,
/// because content does not know `display`. The first attempt only fixed
/// this one line here and overlooked the other two places; that is why
/// the conversion now lives in a single place.
///
/// Und ein Datum wie `[12. Januar 2027]` ist für Typst keine Zeile, sondern
/// ein Listenpunkt mit der Nummer 12: eine Zahl mit Punkt am Anfang eines
/// Inhalts beginnt eine Aufzählung. Als Block gesetzt, brach er hinter dem
/// Autor um und stand eingerückt. Hier wird er wieder zu dem, was dasteht.
#let datum(d) = if type(d) == datetime {
  d.display("[day].[month].[year]")
} else if type(d) != content { d } else if d.func() == enum.item {
  let n = d.at("number", default: auto)
  if type(n) == int [#n. #d.body] else { d.body }
} else if d.has("children") {
  // Auch mit Leerraum oder weiterem Text um den Punkt herum.
  d.children.map(datum).join()
} else { d }

/// The line with author and date, as it stands under every title slide.
#let by-line(t, s, k) = text(size: 12pt * k, fill: t.muted, [#{
  s.author
  if s.date != none [ · #datum(s.date) ]
} <ts-title-slide-byline>])

/// Der Titelblock einer Titelfolie, so groß er hineinpasst.
///
/// `bau(f)` setzt den ganzen Block, mit dem Titel in f-facher Größe; genommen
/// wird das größte f, bei dem er in `hoehe` passt. Verkleinert wird nur der
/// Titel. Ein Titel, der Platz hat, wird mit f = 1 gesetzt, wie immer. Unter
/// der Hälfte ist Schluss: dann ist der Titel zu lang, nicht die Schrift zu
/// groß.
#let eingepasst(hoehe, breite, bau) = context {
  let f = 1.0
  while f > 0.5 and measure(bau(f), width: breite).height > hoehe { f -= 0.04 }
  bau(f)
}

/// Was unter dem Titelblock frei bleibt: Rand, Zeile mit Autor und Datum und
/// etwas Luft darüber.
#let titel-fuss(geo) = margins(geo).bottom + 26pt * geo.scale

// ── default ────────────────────────────────────────────────────────────────

/// Title at the start edge at half height, with a short accent stroke below
/// it.
///
/// `am-anfang` and not `place(top + left, …)`, here and in every theme that
/// sets its title against an edge: in a deck that reads from the right the
/// same picture stands mirrored, and the lines inside it read from the right.
#let band-title-slide(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  // Mit Breitengrenze wie in den vier anderen Themes: ohne sie bekommt ein
  // langer Titel die volle Seitenbreite, um den Rand versetzt, und läuft über
  // die Kante.
  am-anfang(top, m, dy: geo.height * 0.32, block(width: geo.width - m.left - m.right, eingepasst(
    geo.height - geo.height * 0.32 - titel-fuss(geo), geo.width - m.left - m.right, f => {
    stapel(
      text(..font-args(t.title-font), size: 34pt * k * f, weight: "bold",
           fill: lesbar(t.paper, t.strong, t.ink),
           [#s.title <ts-title-slide-title>]),
      6pt * k,
      zierlinie(190pt * k, 2.5pt * k, t.accent, "title"),
      8pt * k,
      text(size: 17pt * k, fill: t.muted, [#s.subtitle <ts-title-slide-subtitle>]),
    )
  })))
  am-anfang(bottom, m, dy: -m.bottom, by-line(t, s, k))
}

/// Dark full-bleed surface, accent stroke above the title.
#let band-section(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let d = s.at("depth", default: 1)
  let eltern = s.at("parents", default: ())
  grund(t.strong, "section")
  // Eine Breitengrenze, wie sie die vier anderen Themes schon haben -- ohne
  // sie bekommt der Satz die volle Seitenbreite, um den linken Rand versetzt,
  // und ragt über die rechte Kante; gemessen lief die Elternzeile mitten im
  // Wort aus der Folie, und `overflow` sieht Abschnittsfolien nicht an.
  //
  // Auch ohne Eltern: ein langer Abschnittstitel lief genauso hinaus. Das legt
  // zwei Gruppen mehr ins SVG, das Bild eines kurzen Titels bleibt gleich.
  am-anfang(horizon, m, block(width: geo.width - m.left - m.right, {
    // Built as a list rather than written out, so that at depth 1 exactly the
    // three pieces of before go into `stapel` and the slide is unchanged.
    let teile = (
      zierlinie(62pt * k, 2.5pt * k, t.accent, "section"),
      10pt * k,
      text(..font-args(t.title-font), size: ebenen-groesse(30pt, d, k),
           weight: "bold", fill: lesbar(t.strong, white, t.paper, t.ink),
           [#s.title <ts-section-slide-title>]),
    )
    if eltern.len() > 0 {
      teile = (ebenen-pfad(eltern, t.strong, t, k, white, t.paper, t.ink),
               10pt * k) + teile
    }
    stapel(..teile)
  }))
}


// ═══════════════════════════════════════════════════════════════════════════
//  The blueprint
// ═══════════════════════════════════════════════════════════════════════════

/// Builds a theme. Without an argument it produces the default
/// appearance: `themes.default` is exactly that.
///
/// The entries in groups: colors (`paper ink strong accent muted
/// surface border inverted`), typography (`font title-font size
/// title-size weight tracking`), the ordinary slide (`header title-fill
/// rule-size rule-fill head-gap foot-gap band-height box footer
/// footer-rule progress`) and the two whole pictures (`title-slide`,
/// `section`).
///
/// The eight colors are also the entries a *palette* may carry, and that is
/// how a theme is recolored without touching the rest of it. Two of the
/// entries above are colors that are not palette entries, `title-fill` and
/// `rule-fill`, and each may be written either as a color or as a function
/// of the palette, `p => p.strong`. A color stays what it is under every
/// palette; a function is asked again whenever one is applied, and that is
/// what lets the title of a light theme follow into the dark. `rule-fill:
/// none` means the accent and follows it.
///
/// Font sizes: measured against Beamer and Metropolis, where the body
/// text takes up around 3.0% of the slide width and the title 3.9%. The
/// earlier 19pt/23pt were at 2.3% and 2.7%: noticeably smaller than what
/// you would want to read from the back row.
///
/// What the theme draws also carries labels, and those are the second way to
/// reach it. Names follow one scheme, place first and part second. On an
/// ordinary slide `ts-slide-ground`, `ts-slide-header-band`,
/// `ts-slide-header-text`, `ts-slide-header-rule`, `ts-slide-title`,
/// `ts-slide-title-rule`, `ts-slide-footer`, `ts-slide-number`,
/// `ts-slide-footer-rule`, `ts-slide-progress` and `ts-slide-progress-track`;
/// on the title slide `ts-title-slide-ground`, `ts-title-slide-band`,
/// `ts-title-slide-title`, `ts-title-slide-subtitle`, `ts-title-slide-rule`
/// and `ts-title-slide-byline`; on the section slide
/// `ts-section-slide-ground`, `ts-section-slide-bar`,
/// `ts-section-slide-title`, `ts-section-slide-rule`,
/// `ts-section-slide-parent` and `ts-section-slide-back`. A `show` rule on one
/// of them changes type or fill without a key having to exist for it; the keys
/// below stay what they are and keep the arrangement.
///
/// `ts-section-slide-back` is the link back to the contents. It is the one
/// label of the section slide that a custom `section` function does not draw
/// and does not take away: the theme places it after that function has run.
/// Its word follows `text.lang`. It appears only where there is a contents
/// slide elsewhere in the deck -- a deck with none, or one whose contents
/// stands on the section slide itself, gets no link.
///
/// The word and the body are the deck's, not the theme's: `section-back` on
/// `presentation` takes `auto`, `none`, content, a string or a function. The
/// place is still the theme's, at the end of the line along the bottom edge.
///
/// The last of those is the line naming the sections a deeper section hangs
/// under. It exists only from the second structure level on, so a deck at the
/// default `slide-level: 2` never draws it.
///
/// A theme that brings its own `title-slide` or `section` function draws none
/// of those labels, and nothing warns about it. Such a `section` function
/// receives the section record, and there `s.depth` is the heading level and
/// `s.parents` are the titles above it, outermost first. A function that reads
/// neither draws every level alike; nothing breaks, the hierarchy is simply
/// not shown.
///
/// Four optional keys shape what stands *inside* a slide. Left out, the body
/// looks exactly as it does without them.
///
/// - `setup`, a function `(t, body) => content`, wraps every slide body in the theme's own
///   `set` and `show` rules: list markers, numbering, tables, code. `t` is the
///   theme in the colors of that slide.
/// - `card` and `callout`, functions `(t, k) => content`, draw the two
///   boxes. `k` carries `body`, `title` (both already labelled, `title` may be
///   `none`), `color`, `own-color`, `fill`, `stroke`, `radius`, `inset`,
///   `width` as given (`auto` where the deck said nothing), and for a card
///   `number`, for a callout `kind` and `icon`. `color` is always resolved.
///   `meaning` is what the box means where the deck said so, by `kind` or by
///   the first word of its title: a kind from `callout-kinds`, `"task"` or
///   `none`. `callout(title: [Achtung])` arrives with `"warning"`.
/// - `body-position` says where a body stands that leaves room. A ratio shares
///   the room out: `0%` at the top, `50%` in the middle, and a body that fills
///   its room does not move; one that holds a `v(1fr)` only gets a little air
///   under the head. A length is air below the title,
///   the same on every slide and on one with a `v(1fr)` too, so all bodies begin
///   on one line; where it gets tight, this air gives way first. With a length,
///   a body with a `place` that is not anchored at the bottom stays at the top,
///   because such coordinates count from the corner.
///
/// Further optional keys, each without effect unless a theme sets it. Lengths
/// are measured on the default canvas and scale with the slide.
///
/// - `margin` is the margin of the slides, a length or a dictionary with the
///   sides `presentation(margin: ..)` takes, for a theme whose drawing needs
///   more room on one side: `(right: 44pt)`. A side it does not name keeps the
///   usual 32pt. A `margin:` of the deck replaces it as a whole.
/// - `lead`, a function `(t, body) => content`, sets a slide that holds nothing but one or two
///   lines of running text, usually larger. What appears step by step does not
///   count as running text.
/// - `short-body` is the text size of a body that is one short sentence and
///   nothing else, relative to `size`: the closing line of a talk. It counts
///   characters where `lead` measures lines; a theme with `lead` ignores it.
/// - `roomy` is a ratio of at least `100%`: the type size of a body that even
///   then fills no more than about half the slide. A slide with a `place`, or
///   with anything that resolves only during layout (a reveal, a gap), keeps its
///   size.
/// - `title-size-long` is the size of a title that does not fit on one line at
///   `title-size`.
/// - `title-inset` is for a theme whose `header` is a function: by how much
///   narrower than the text area it sets the title, `0pt` for the full width.
///   With it the package can measure a title of several lines, moves the body
///   down and hands the header the extra height as `slide.title-extra`.
/// - `side`, a dictionary `(width: .., gap: ..)`, sets the title in a column beside the body.
///   Only with a `header` function, which learns from `slide.side` whether the
///   title is in the column. Without it the header draws the title above, in
///   `band-height`. That happens by itself where the title has a word too long
///   for the column or more than three lines, where the body does not fit
///   beside it, where a table would break more often, and on a slide with a
///   `cue` group; `#title-above` does it
///   by hand.
/// - `back-fill` is the color of the link back to the contents on a section
///   slide, a color or `p => ..`. `none` means the accent. `back-paper`, likewise,
///   is a patch of color behind the link where the theme draws a pattern there.
/// - `setup-notes`, a function `body => content`, wraps the footnotes at the bottom of a
///   slide, which `setup` does not reach.
/// - `foot-cover` set to `true` puts paper under the footer of a slide that has grown
///   beyond its frame, so that in the browser the content disappears below the
///   footer instead of running through it.
/// - `derive-inverted` set to `true` asks `derive` once more on an inverted slide, with
///   the colors turned around, for a theme that measures its colors against the
///   paper.
///
/// Comments must NOT go into the parameter list: tidy splits it at the
/// commas and expects a colon in every piece; the API reference breaks
/// on that.
#let theme(
  paper: rgb("#fafafa"),
  ink: black,
  strong: rgb("#23303f"),
  accent: rgb("#eb5e28"),
  muted: luma(45%),
  surface: white,
  border: luma(84%),
  inverted: false,
  font: none,
  title-font: none,
  size: 24pt,
  title-size: 31pt,
  weight: "bold",
  tracking: 0pt,
  header: "band",
  title-fill: p => lesbar(p.strong, white, p.paper, p.ink),
  rule-size: 0pt,
  rule-fill: none,
  head-gap: 20pt,
  foot-gap: 24pt,
  band-height: 66pt,
  footer: "fraction",
  footer-rule: 0pt,
  progress: "bar",
  box: "bar",
  title-slide: band-title-slide,
  section: band-section,
  class: none,
  subject-accent: false,
  derive: none,
  math-font: none,
  setup: none,
  card: none,
  callout: none,
  body-position: 0%,
  lead: none,
  short-body: 100%,
  roomy: 100%,
  title-size-long: none,
  title-inset: none,
  side: none,
  back-fill: none,
  back-paper: none,
  setup-notes: none,
  foot-cover: false,
  derive-inverted: false,
  margin: none,
) = {
  // A typo in one of these three would otherwise simply do nothing: the
  // footer would stay missing, and nobody would know why.
  assert(type(header) == function or header in ("band", "plain", "run"),
         message: "typstage: theme(header: ..) is \"band\", \"plain\", \"run\" "
           + "or a function (t, title, geo, slide) => content")
  assert(type(footer) == function or footer in ("fraction", "number", "center", "none"),
         message: "typstage: theme(footer: ..) is \"fraction\", \"number\", "
           + "\"center\", \"none\" or a function (t, info, geo) => content")
  assert(progress in ("bar", "top", "tick", "none"),
         message: "typstage: theme(progress: ..) is \"bar\", \"top\", \"tick\" "
           + "or \"none\"")
  assert(box in ("bar", "label"),
         message: "typstage: theme(box: ..) is \"bar\" or \"label\"")
  for (name, wert, form) in (("setup", setup, "(t, body)"), ("card", card, "(t, k)"),
                             ("callout", callout, "(t, k)"), ("lead", lead, "(t, body)")) {
    assert(wert == none or type(wert) == function, message: "typstage: theme("
      + name + ": ..) is none or a function " + form + " => content")
  }
  assert((type(body-position) == ratio and body-position >= 0% and body-position <= 100%)
           or type(body-position) == length,
         message: "typstage: theme(body-position: ..) is a ratio from 0% (top, the "
           + "default) to 100% (bottom), or a length such as 30pt below the title")
  assert(type(roomy) == ratio and roomy >= 100%,
         message: "typstage: theme(roomy: ..) is a ratio of at least 100%")
  assert(type(short-body) == ratio and short-body > 0%,
         message: "typstage: theme(short-body: ..) is a ratio of the text size, "
           + "100% by default")
  for (name, wert) in (("title-size-long", title-size-long), ("title-inset", title-inset)) {
    assert(wert == none or type(wert) == length,
           message: "typstage: theme(" + name + ": ..) is none or a length such as 26pt")
  }
  assert(margin == none or type(margin) in (length, dictionary),
         message: "typstage: theme(margin: ..) is none, a length or a dictionary "
           + "such as (right: 44pt)")
  if type(margin) == dictionary {
    // Prüft die Namen der Seiten, wie beim Rand des Decks.
    let _ = margins((margin: margin))
    assert(margin.values().all(l => type(l) == length),
           message: "typstage: theme(margin: (..)) takes a length for every side")
  }
  assert(setup-notes == none or type(setup-notes) == function,
         message: "typstage: theme(setup-notes: ..) is none or a function body => content")
  assert(side == none or (type(side) == dictionary and side.keys().sorted() == ("gap", "width")),
         message: "typstage: theme(side: ..) is none or (width: .., gap: ..)")
  assert(side == none or type(header) == function,
         message: "typstage: theme(side: ..) needs a header function that draws the "
           + "title into the column")
  (
  paper: paper, ink: ink, strong: strong, accent: accent, muted: muted,
  surface: surface, border: border, inverted: inverted,
  font: font, title-font: if title-font == none { font } else { title-font },
  size: size, title-size: title-size, weight: weight, tracking: tracking,
  header: header, title-fill: title-fill,
  rule-size: rule-size, rule-fill: rule-fill,
  head-gap: head-gap, foot-gap: foot-gap, band-height: band-height,
  footer: footer, footer-rule: footer-rule, progress: progress, box: box,
  title-slide: title-slide, section: section,
  class: class, subject-accent: subject-accent,
  derive: derive, math-font: math-font,
  setup: setup, card: card, callout: callout, body-position: body-position,
  lead: lead, short-body: short-body, roomy: roomy, title-size-long: title-size-long,
  title-inset: title-inset, side: side, back-fill: back-fill,
  back-paper: back-paper, setup-notes: setup-notes,
  foot-cover: foot-cover, derive-inverted: derive-inverted, margin: margin,
  )
}


/// The theme with a palette laid over it, and optionally inverted.
///
/// The one place where a theme and a palette meet. `presentation` calls it for
/// every deck, with an empty palette when none was given, and once more per
/// slide that carries `invert: true`.
///
/// Three steps, in this order. The theme's own eight colors are read out as a
/// palette and the given one is written over it, entry by entry, so a palette
/// of `(accent: blue)` changes the accent and nothing else. If `invert` is
/// set, that palette is turned around by `invert-palette`. Only then are
/// `title-fill` and `rule-fill` resolved, so a theme that wrote them as
/// functions sees the colors the slide will actually be set in.
#let mit-palette(t, p, invert: false) = {
  let farben = (:)
  for k in palette-keys { farben.insert(k, t.at(k)) }
  farben = farben + p
  // Farben, die ein Theme aus anderen ableitet (`derive`), etwa die Karten in
  // der Fachfarbe. Abgeleitet wird aus den Farben, die wirklich gelten, damit
  // `accent:`, `class:` und eine Palette sie mitnehmen; was die Palette
  // selbst nennt, bleibt ihres.
  let ableiten = t.at("derive", default: none)
  let abgeleitet(farben) = {
    if type(ableiten) == function {
      for (name, wert) in ableiten(farben) {
        if name not in p { farben.insert(name, wert) }
      }
    }
    farben
  }
  farben = abgeleitet(farben)
  if invert {
    farben = invert-palette(farben)
    // Ein Theme, das seine Farben am Papier misst, muss sie am dunklen Grund
    // neu messen. Nur auf Wunsch: Wer in `derive` eine helle Karte festlegt,
    // bekäme sie sonst auf der dunklen Folie zurück.
    if t.at("derive-inverted", default: false) { farben = abgeleitet(farben) }
  }
  let aufloesen(v) = if type(v) == function { v(farben) } else { v }
  t + farben + (
    title-fill: aufloesen(t.title-fill),
    // `none` has meant "the accent" since the first version and keeps meaning
    // it. Resolved here rather than in `theme()` so that it follows a palette
    // instead of freezing the accent the theme was built with.
    rule-fill: if t.rule-fill == none { farben.accent } else { aufloesen(t.rule-fill) },
    // Bleibt `none` stehen, ist es beim Zeichnen der Akzent.
    back-fill: aufloesen(t.at("back-fill", default: none)),
    back-paper: aufloesen(t.at("back-paper", default: none)),
  )
}

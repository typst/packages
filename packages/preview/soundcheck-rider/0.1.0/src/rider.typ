#import "words.typ": dictionary, settings

/// Page setup, masthead and headings for the whole rider.
///
/// - title (str): act or event
/// - subtitle (content): one line below the title
/// - version (str): version of this rider
/// - date (datetime, none): date of issue, shown in the footer
/// - lang (str): "en" or "de"; for other languages pass your own `words`
/// - accent (color): the one colour of the document
/// - font (str, array): text font
/// - mono (str, array): font for times, numbers and labels
/// - paper (str): paper size
/// - words (dictionary): replaces single fixed words, see README
/// - body (content): the rider itself
#let rider(
  title: "Untitled",
  subtitle: none,
  version: "1.0",
  date: none,
  lang: "en",
  accent: rgb("#0A7A45"),
  font: "Libertinus Serif",
  mono: "DejaVu Sans Mono",
  paper: "a4",
  words: (:),
  body,
) = {
  let base = dictionary.at(lang, default: dictionary.en)
  let w = base + words
  let label(body) = text(font: mono, size: 7.5pt, body)
  let issued = if date == none { none } else if lang == "de" {
    date.display("[day].[month].[year]")
  } else { date.display("[day padding:none] [month repr:long] [year]") }

  set document(title: title + ", " + w.kind, date: date)
  set page(
    paper: paper,
    margin: (x: 20mm, top: 20mm, bottom: 24mm),
    footer: context {
      set text(font: mono, size: 7.5pt)
      line(length: 100%, stroke: 0.5pt)
      v(-4pt)
      grid(
        columns: (1fr, auto),
        [#title, #w.kind],
        [#w.version #version#if issued != none [, #issued] #h(1em) #w.page #counter(page).display() #w.of #counter(page).final().first()],
      )
    },
  )
  set text(font: font, size: 10.5pt, lang: lang)
  set par(leading: 0.62em)
  show heading.where(level: 1): it => block(above: 11mm, below: 4.5mm, sticky: true, {
    line(length: 100%, stroke: 1pt)
    v(-1mm)
    text(size: 17pt, weight: "bold", it.body)
  })
  show heading.where(level: 2): it => block(above: 6mm, below: 2.5mm, sticky: true, text(size: 12pt, weight: "bold", it.body))

  settings.update((words: w, accent: accent, mono: mono, lang: lang))

  block(below: 0mm, {
    grid(
      columns: (1fr, auto),
      label(w.kind), label[#w.version #version],
    )
    v(7mm)
    par(leading: 0.28em, text(size: 46pt, weight: "bold", tracking: -0.02em, title))
    if subtitle != none {
      v(1mm)
      text(size: 14pt, subtitle)
    }
  })
  body
}

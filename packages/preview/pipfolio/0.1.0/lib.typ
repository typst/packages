// Each exercise is a pair of content blocks. Keep both in the same list.
#let worksheet(items, lang: "en") = {
  let labels = (
    en: ("Backgammon practice", "Answer key"),
    de: ("Backgammon-Übungen", "Lösungen"),
    fr: ("Exercices de backgammon", "Corrigé"),
  ).at(lang)
  set text(lang: lang)
  for page in (0, 1) {
    if page == 1 { pagebreak() }
    heading(labels.at(page), level: 1)
    for (i, pair) in items.enumerate() {
      block(breakable: false, width: 100%)[
        #strong(str(i + 1) + ".") #pair.at(page)
        #if page == 0 {
          for _ in range(2) { v(7mm); line(length: 100%, stroke: 0.4pt + gray) }
        }
      ]
    }
  }
}

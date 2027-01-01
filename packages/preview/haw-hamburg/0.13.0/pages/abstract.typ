#let abstract_page(
  language: "en",
  author: "",
  title: "",
  keywords: (),
  abstract: "",
) = {
  let custom_title(title) = {
    text(title, weight: "bold")
  }

  set text(lang: language)
  set par(justify: true)

  let has-keywords = (
    keywords != none
      and (
        (type(keywords) == array and keywords.len() > 0)
          or (type(keywords) != array and keywords != "")
      )
  )

  stack(
    custom_title(author),

    v(9mm),

    if title != none and title != "" {
      stack(
        custom_title(if language == "en" { "Title of thesis" } else { "Thema der Arbeit" }),
        v(6mm),
        text(title),
        v(9mm),
      )
    },

    if has-keywords {
      stack(
        custom_title(if language == "en" { "Keywords" } else { "Stichworte" }),
        v(6mm),
        if type(keywords) == array {
          text(keywords.join(", "))
        } else {
          text(keywords)
        },

        v(9mm),
      )
    },

    custom_title(if language == "en" { "Abstract" } else { "Kurzzusammenfassung" }),
    v(6mm),
    text(abstract),
  )
}

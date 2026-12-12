#import "@preview/exzellenz-tum-article:0.1.0": *

#show: exzellenz-tum-article.with(
  lang: "en",         // document language: "en" or "de"
  font: "times",      // main text font: "times", "helvet", "palatino", "libertine"
  columns: 2,         // 1 = one column, 2 = two columns
  title: [Article title],
  subtitle: [Subtitle of the article],
  authors: (
    (name: "First Author", affil: 1, orcid: "1111-222-33333", email: "first.author@tum.de"),
    (name: "Second Author", affil: 2),
    (name: "Last Author", affil: 1),
  ),
  affiliations: (
    (mark: 1, name: [Department of Electrical and Computer Engineering, Technical University of Munich]),
    (mark: 2, name: [Another affiliation]),
  ),
  date: [April 1, 2021],
  // Names in the three-line headline next to the TUM logo:
  // chair: [Chair of ...],
  // department: [Department of ...],
)

#abstract[
  This is a short abstract summarizing the main points of your article.
]

= Introduction
#lorem(120)

== First subsection
#lorem(100)

== Second subsection
#lorem(80)

= Methods
#lorem(90)

#lorem(140)

= Outlook
#lorem(80)

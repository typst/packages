#import "@preview/touying-deck-fau:0.1.0": *
#import "@preview/touying:0.8.1": config-info

// Port of main.tex: demo deck of the fau-beamer template using the Typst
// (touying) `fau` theme.

#show: fau-theme.with(
  config-info(
    title: [The NEW fau-beamer Template],
    short-title: [fau-beamer],
    subtitle: [The Typst/touying port according to the 2021 FAU corporate guide],
    author: [Tim Roith],
    institution: [Friedrich-Alexander-Universität Erlangen-Nürnberg, Department Mathematik],
    date: datetime.today().display("[day] [month repr:long] [year]"),
  ),
  institute: "Nat",
  aspect-ratio: "16-9",
  total-foot: true,
)

// Title page (LaTeX: \begin{frame}[t,titleimage]{-}\titlepage\end{frame})
#title-slide()
// Introduction (LaTeX: \begin{frame}[t]{Introduction}{What is this?})
#slide(title: [Introduction], subtitle: [What is this?])[
  This file demonstrates the fau-beamer style, which is a style for the Typst
  `touying` package, which allows to create presentation slides in Typst. The
  design is based on the FAU corporate
  #link("https://www.intern.fau.de/kommunikation-marketing-und-corporate-identity/corporate-identity/")[style guide 2021].

  The code for the original LaTeX template was written by
  #link("https://timroith.github.io/")[Tim Roith]. If you have questions about
  the template or found a mistake you can send an email to
  tim#sym.dot roith#sym.at fau#sym.dot de or open an issue at the
  #link("https://github.com/KneeClass03/fau-beamer")[GitHub repository].
]
// Stylized outline (LaTeX: \begin{frame}[title]{-}\tableofcontents\end{frame})
#outline-slide(on-title: true)
// LaTeX: \begin{frame}[t,title]{-} ... \end{frame}
#title-frame[
  A frame using the `title` variant.
]
// LaTeX: \begin{frame}[t,titleimage]{-} ... \end{frame}
#titleimage-frame[
  A frame using the `titleimage` variant.
]
// Demo sections (LaTeX: \input{sections/01_Intro_Landscape})
#include "sections/01-intro-landscape.typ"

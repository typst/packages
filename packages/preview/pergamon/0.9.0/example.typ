// #import "@preview/layout-ltd:0.1.0": layout-limiter
// #show: layout-limiter.with(max-iterations: 3)


#import "@preview/pergamon:0.9.0": *

// In this example document, we are putting the whole bibliography source
// into one string to make the example self-contained. In practice, you would read
// this from a BibTeX file using Typst's `read` function.
#let bibliography = "
@book{knuth1990,
  author = {Knuth, Donald E.},
  year   = {1990},
  publisher = {Addison-Wesley Professional},
  title  = {The {\TeX} Book},
}


@InProceedings{bender20:_climb_nlu,
  author = 	 {Emily M. Bender and Alexander Koller},
  keywords = {highlighted, pi},
  title = 	 {Climbing towards {NLU}:
 On Meaning, Form, and Understanding in the Age of Data},
  award = {Best theme paper},
  booktitle = {Proceedings of the 58th Annual Meeting of the
                  Association for Computational Linguistics (ACL)},
  doi={10.18653/v1/2020.acl-main.463},
  year = 	 2020}


@article{modelizer-24,
  author = {Tural Mammadov and Dietrich Klakow and Alexander Koller and Andreas
 Zeller},
 title = {Learning Program Behavioral Models from Synthesized Input-Output Pairs},
 journal = {ACM Transactions on Software Engineering and Methodology (TOSEM)},
 url = {https://arxiv.org/abs/2407.08597},
 year = {2025}
}
"



// Here we're making the bibliography available to Pergamon.
#add-bib-resource(bibliography)

// Select numeric-style or alphabetic-style if you like.
#let style = authoryear-style(
  // Pick options for the reference style:
  reference: (
    print-date-after-authors: true,

    // Try out different name formats, e.g. "{family}, {given}" and "{g}. {family}":
    // name-format: "{family}, {given}",

    // Try rendering additional fields, either as strings or as functions:
    // additional-fields: ("award",)
    // additional-fields: ((reference, options) => ifdef(reference, "award", (:), award => [*#award*]),),

    // Try highlighting references, e.g. based on keywords:
    // highlight: (x, reference, index) => {
    //  if "highlight" in reference.fields.at("keywords", default: ()) {
    //     [#text(size: 8pt)[#emoji.star.box] #x]
    //  } else {
    //     x
    //  }
    // }
  ),

  citation: (
    missing-citation: "error",
  )
)

// These show rules typeset references to my own papers in green
// and all other links in blue.
#show link: set text(fill: blue) // for links that are not citations
#show link: it => if-citation(it, value => {
  if "Koller" in family-names(value.reference.parsed.author) {
    // links that are citations to my own papers
    set text(fill: green.darken(20%))
    it
  } else {
    // links to other citations
    set text(fill: blue)
    it
}})



#refsection(style: style)[
  = Pergamon example
  We can cite a paper like this: #cite("bender20:_climb_nlu").

  In the _authoryear_ citation style, we have some nice citation forms to play with:
  #citet("knuth1990") said that he really liked #citeg("modelizer-24") paper.
  (This is not actually true.)

  #print-bibliography()
]



// If you don't pass a "style" or "format-citation" argument, the refsection
// uses the same citation style as the previous refsection.
#refsection[
  #v(1em)
  = Second refsection

  Here is another refsection. If you cite different papers than in the first
  refsection, the bibliography will contain different papers: #cite("bender20:_climb_nlu").

  #print-bibliography()
]


#refsection(style: numeric-style())[
  #v(1em)
  = Third refsection

  Here is a third refsection. It uses a different citation style than the first two, and
  therefore both the citations and the bibliography look different
  #cite("knuth1990","modelizer-24").

  Here the references are automatically split across two
  bibliographies, and the numbering continues across bibliographies through the
  use of the `resume-after: auto` argument.

  #print-bibliography(
    filter: reference => reference.entry_type == "book",
    title: "References (only books)",
  )

  #print-bibliography(
    filter: reference => reference.entry_type != "book",
    title: "References (everything else)",
    resume-after: auto
  )

  Hey look, citations can come after the bibliography: #cite("bender20:_climb_nlu").
]

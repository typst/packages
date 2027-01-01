#import "@preview/meliora-rochester:0.1.0": *

#show: dissertation.with(
  title: [The Title of the Dissertation],
  author: "Your Name",
  supervisor: [Professor Advisor Name],
  department: [Department of Your Field \ School of Your Department],
  // Year in which the degree is expected to be conferred.
  year: 2027,
  dedication: [For the people who made this possible.],
  biographical-sketch: [
    Where you were born, the degrees you hold, and the research and
    professional positions you have held, written in the third person.
  ],
  acknowledgments: [Thank your advisor, committee, colleagues and family here.],
  abstract: [Summarize the problem, the approach and the main results.],
  contributors: [
    Name the members of the dissertation committee, say which parts of the
    work others contributed to, and list the funding sources.
  ],
)

= Introduction

Each level-one heading starts a chapter on a new page. Write the
dissertation here, or split it into one file per chapter and
`#include` them.

= Writing with this template

== Citations

Citations follow natbib's author--year style. Write `@key` for a
parenthetical citation such as @Knuth81, `#cite(<key>, form: "prose")`
when the author is part of the sentence, as in
#cite(<Madje22>, form: "prose"), and `#cite(<key>, form: "year")` for the
year alone (#cite(<Haug22>, form: "year")). The bibliography at the end
lists every cited entry of `references.bib`. Another style can be chosen
with `#set bibliography(style: ..)`.

== Figures and tables

#figure(
  table(
    columns: 2,
    table.hline(),
    [Level], [Markup],
    table.hline(),
    [Chapter], [`=`],
    [Section], [`==`],
    [Subsection], [`===`],
    table.hline(),
  ),
  caption: [Heading levels.],
) <headings>

Figures and tables are numbered within each chapter. Refer to them by
label, as in Table~#ref(<headings>, supplement: none). A figure stays where
it is written; `placement: top` or `bottom` floats it.

== Mathematics

Displayed equations are numbered within each chapter:
$ integral_0^infinity e^(-x^2) dif x = sqrt(pi) / 2 $ <gauss>
Continuing the sentence after Equation~#ref(<gauss>, supplement: none)
without a blank line keeps it in the same paragraph. Put names of more
than one letter in quotes, as in $"cost"(x)$.

== Spacing

Like TeX, the template puts a wider space after a sentence. After an
abbreviation such as "e.g." use a non-breaking space (`e.g.~this`). A
paragraph after a list, quotation or code block is not indented; start it
with `#indent` to indent it.

= Conclusion

Summarize the contributions and the open questions.

#bibliography("references.bib")

#show: appendix

= Supplementary material

Appendices are lettered A, B, and so on.

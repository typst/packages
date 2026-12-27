// An example document for a short assignment.
// Not a comprehensive example.

// Actual question text may be appropriate in a introductory calculus course.

#import "@preview/dh-sheets:0.1.1": *

// Uncomment to show solutions
// #show-solutions()

#show: dh-assignment.with(
  exam-name: "Basic Assignment",
  student-fields: [*Name* #hline(1fr) #h(1em) *Date* #hline(0.3fr)]
)

#mcq(
  ([3], [5], [7], [9]),
  3,
  label: [If $f(x) = 5x+2$ and $g(x)=1/(x^2+1)$, what is $f(g(2))$?],
  solution: A
)

#openended(
  15em,
  5,
  label: [Calculate $f'(x)$ for:
$ f(x) = 4x^4 + 7x^3 - 3x^2 + 5 $],
  solution: [
    Using the chain rule:
    $ f'(x) = 16x^3 + 21x^2 - 6x $
  ]
)

#openended-lines(
  10,
  7,
  label: [Explain why it makes sense that $(f(x)g(x))' = f'(x)g(x) + f(x)g'(x)$.],
  solution: [This is a fake solution that I do not actually want to write out for merely an example document. Instead, here's an equation and some lorem.
  $ integral_E partial omega = integral_(partial E) omega $
  #lorem(100)]
)

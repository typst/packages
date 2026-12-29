///! Title and subtitle directives.

#import "../utils/errors.typ": check-content

// The header sits above the column labels, as a level-1 native header, so it
// never repeats across a page break.
#let table-header(title: none, subtitle: none) = {
  check-content("table-header", "title", title)
  check-content("table-header", "subtitle", subtitle)
  (
    kind: "header",
    title: title,
    subtitle: subtitle,
  )
}

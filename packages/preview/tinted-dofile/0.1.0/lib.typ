// Color Stata code blocks: #import "lib.typ": stata, then #show: stata
#let stata(body) = {
  set raw(syntaxes: "stata.sublime-syntax")
  body
}

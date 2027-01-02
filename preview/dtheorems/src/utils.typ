#import "@preview/pinit:0.2.2": *

#let _numbering = numbering

#let filter-metadata(data, kind: "", f: v => v) = {
  if (type(data.value) == dictionary) {
    let data-kind = data.value.at("kind", default: none)
    if data-kind == kind {
      f(data.value)
    } else { data }
  } else { data }
}

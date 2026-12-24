#let tree(rows) = {
  set text(font: ("Menlo", "DejaVu Sans Mono", "Liberation Mono"), size: 0.9em)
  for (depth, name, comment, is-dir) in rows {
    let guides = for level in range(depth) {
      [#text(fill: luma(70%), weight: "light")[│]#h(7pt)]
    }
    block[
      #box(width: depth * 14pt)[#guides]
      #if is-dir { strong(name + "/") } else { name }
      #if comment != none [#h(1em)#text(fill: luma(45%))[#comment]]
    ]
  }
}

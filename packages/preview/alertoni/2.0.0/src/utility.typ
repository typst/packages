
#let copy-type(type, icon: auto, title: auto, color: auto, ref: auto) = {
  let ret = type

  if icon != auto {
    ret.icon = icon
  }
  if title != auto {
    ret.title = title
  }
  if color != auto {
    ret.color = color
  }
  if ref != auto and "ref" in type {
    ret.ref = ref
  }

  ret
}
 
#let default-figure(ref, supplement, numbering, ..args) = figure(
  kind: ref,
  supplement: supplement,
  ..if numbering != auto {
    (numbering: numbering)
  },
  ..args,
)


#let default-title-format(ref, supplement, numbering, title) = context {
  if numbering == none {
    title
  } else {
    stack(dir: ltr, spacing: 0.3em, supplement, context {
      let number-format = if numbering == auto { figure.numbering } else {
        numbering
      }

      if type(number-format) == function {
        number-format(counter(figure.where(kind: ref)).get().first())
      } else {
        std.numbering(
          number-format,
          ..counter(figure.where(kind: ref)).get(),
        )
      }
    })
  }
}

#let call-or-value(_in, ..args) = {
  if type(_in) == function {
    _in(..args)
  } else {
    _in
  }
}

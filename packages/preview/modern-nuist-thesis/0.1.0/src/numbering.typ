#let in-appendix = state("nuist-appendix", false)

#let chapter-started = state("nuist-chapter-started", false)

#let heading-numbering(style) = (..nums) => {
  let n = nums.pos()
  if style == "humanities" {
    let last = n.last()
    if n.len() == 1 { numbering("第一章", last) } else if n.len() == 2 {
      numbering("第一节", last)
    } else if n.len() == 3 { numbering("一、", last) } else if n.len() == 4 {
      numbering("（一）", last)
    } else { numbering("1.", last) }
  } else if style == "english" and n.len() == 1 {
    "Chapter " + str(n.first())
  } else {
    numbering("1.1", ..n)
  }
}

#let appendix-numbering(style) = (..nums) => {
  let n = nums.pos()
  let letter = numbering("A", n.first())
  let rest = n.slice(1).map(str).join(".")
  if style == "english" {
    if rest == none { "Appendix " + letter } else { letter + rest }
  } else {
    if rest == none { "附录" + letter } else { "附" + letter + rest }
  }
}

#let chapter-number(n, loc, sep) = {
  let chapter = counter(heading).at(loc).first()
  if in-appendix.at(loc) {
    numbering("A", chapter) + str(n)
  } else {
    str(chapter) + sep + str(n)
  }
}

#let figure-number(kind, n, loc) = chapter-number(
  n,
  loc,
  if kind == table { "-" } else { "." },
)

#let reset-counters() = {
  for kind in (image, table, raw) {
    counter(figure.where(kind: kind)).update(0)
  }
  counter(math.equation).update(0)
}

#let show-ref(style, it) = {
  let el = it.element
  if el == none { return it }
  let english = style == "english"
  let loc = el.location()
  let with-supplement(default, number) = {
    let sup = if it.supplement == auto { default } else { it.supplement }
    let gap = if english and sup not in (none, []) { sym.space.nobreak }
    link(loc, [#sup#gap#number])
  }
  if el.func() == figure and el.numbering != none {
    let n = el.counter.at(loc).first()
    with-supplement(el.supplement, figure-number(el.kind, n, loc))
  } else if el.func() == math.equation and el.numbering != none {
    let n = counter(math.equation).at(loc).first()
    with-supplement(
      if english { "Eq." } else { "式" },
      "(" + chapter-number(n, loc, "-") + ")",
    )
  } else if el.func() == heading and el.numbering != none {
    let nums = counter(heading).at(loc)
    let number = numbering(el.numbering, ..nums)
    if in-appendix.at(loc) or style == "humanities" {
      link(loc, number.trim("、"))
    } else if english {
      link(loc, if nums.len() == 1 { number } else { "Section " + number })
    } else {
      link(loc, "第" + number + if nums.len() == 1 { "章" } else { "节" })
    }
  } else { it }
}

// Adapted from https://github.com/sjtug/modern-sjtu-thesis/blob/main/utils/bilingual-bibliography.typ
// Original authors: csimide, OrangeX4 (MIT).
#import "metrics.typ": typography

// Load bytes here so the style path stays relative to the library.
#let bibliography-style(style) = if style == "uestc" {
  read("uestc.csl", encoding: none)
} else { style }

// Extract text for detection; preserve the rendered entry and links.
#let plain-text(body) = {
  if body.has("text") { body.text } else if body.has("children") {
    body.children.map(plain-text).join()
  } else if body.has("body") {
    plain-text(body.body)
  } else if body.has("child") { plain-text(body.child) } else { "" }
}

#let entry-links(body) = {
  if body.func() == link { (body,) } else if body.has("children") {
    body.children.map(entry-links).flatten()
  } else if body.has("body") {
    entry-links(body.body)
  } else if body.has("child") { entry-links(body.child) } else { () }
}

#let localize-entry(entry) = {
  // Keep type codes, access dates, and URL hosts intact when wrapping lines.
  show regex("\\[[A-Z]{1,2}(/[A-Z]{2})?\\]"): it => [#text("\u{2060}")#box(it)]
  show regex("\\[[0-9]{4}-[0-9]{2}-[0-9]{2}\\]"): box
  // CSL cannot compare edition values or detect a DOI already in the URL.
  show regex("\\. (第\\s*)?1(st)?\\s*版"): none
  let content-text = plain-text(entry)
  let links = entry-links(entry)
  let duplicate = if content-text.contains(". DOI:") {
    links.find(it => {
      let doi = plain-text(it.body)
      (
        it.dest == "https://doi.org/" + doi
          and links.any(other => {
            other != it and lower(plain-text(other.body)).contains(lower(doi))
          })
      )
    })
  }
  show regex("\\. DOI:\\s*"): it => if duplicate == none { it }
  show link: it => if it != duplicate {
    show regex("https?://[^/\\s]+"): host => context {
      if measure(host).width <= 16 * text.size { box(host) } else { host }
    }
    it
  }
  // Ignore CSL terms when detecting Chinese prose.
  let prose = content-text.replace(
    regex("[等卷册和版本章期页篇译间者不详]"),
    "",
  )
  if prose.contains(regex("\p{Han}{2,}")) { entry } else {
    show regex("等[.,]?\\s*译\\.?"): [et al., trans.]
    show regex("等\\.?"): [et al.]
    show regex("译\\.?"): [trans.]
    show regex("(第\\s*)?[0-9]+(st|nd|rd|th)?\\s*[版本]\\.?"): it => {
      let n = int(it.text.match(regex("[0-9]+")).text)
      let suffix = if calc.rem(n, 100) in range(11, 14) { "th" } else {
        ("1": "st", "2": "nd", "3": "rd").at(
          str(calc.rem(n, 10)),
          default: "th",
        )
      }
      [#n#suffix ed.]
    }
    show regex("[卷册]\\s*[0-9]+"): it => {
      let n = it.text.match(regex("[0-9]+")).text
      [#(if it.text.starts-with("卷") { "Vol." } else { "Bk." }) #n]
    }
    show regex("(第\\s*)?[0-9]+\\s*[卷册]"): it => {
      let n = it.text.match(regex("[0-9]+")).text
      [#(if it.text.ends-with("卷") { "Vol." } else { "Bk." }) #n]
    }
    entry
  }
}

#let references(config, body, baseline: auto) = {
  let metrics = typography(config)
  let baseline = if baseline == auto {
    if config.doctype == "bachelor" { metrics.caption } else { 20pt }
  } else { baseline }
  set text(
    size: 10.5 * metrics.unit,
    top-edge: baseline - metrics.bottom,
    bottom-edge: -metrics.bottom,
  )
  set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
  show bibliography: it => {
    let localize = it.style == bibliography-style("uestc")
    show grid.cell.where(x: 1): cell => block(
      breakable: false,
      above: 0pt,
      below: 0pt,
      if localize { localize-entry(cell) } else { cell },
    )
    it
  }
  body
}

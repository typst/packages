#import "../utils/header.typ": running-header, page-footer
#import "../utils/numbering.typ": appendix-number
#import "../utils/metrics.typ": typography

// Each front section ends on a recto/verso pair without counting blank versos.
#let front-break(config, end) = {
  pagebreak(to: if config.twoside { "odd" } else { none }, weak: true)
  if config.twoside {
    context {
      let last = query(end).first().location().page()
      let skipped = here().page() - last - 1
      counter(page).update(n => n - skipped)
    }
  }
}

#let frontmatter(config, body) = {
  pagebreak(to: if config.twoside { "odd" } else { none }, weak: true)
  // Native odd-page breaks settle before page-number corrections are evaluated.
  let visible(body) = context {
    let heads = query(heading.where(level: 1)).filter(h => (
      h.location().page() <= here().page()
    ))
    if heads.len() > 0 {
      let ends = query(
        selector(metadata.where(value: "uestc-front-end")).after(
          heads.last().location(),
        ),
      )
      if ends.len() == 0 or here().page() <= ends.first().location().page() {
        body
      }
    }
  }
  set page(
    numbering: "I",
    header: visible(running-header(config, front: true)),
    footer: visible(page-footer(config)),
  )
  counter(page).update(1)
  body
  pagebreak(weak: true)
}

#let mainmatter(config, body) = {
  pagebreak(to: if config.twoside { "odd" } else { none }, weak: true)
  set page(
    numbering: "1",
    header: running-header(config),
    footer: page-footer(config),
  )
  counter(page).update(1)
  counter(heading).update(0)
  body
  pagebreak(weak: true)
}

// Anchor the counter snapshot before heading-induced page breaks.
#let local-headings(body) = {
  metadata("uestc-heading-scope")
  context {
    let start = query(
      selector(metadata.where(value: "uestc-heading-scope")).before(here()),
    )
      .last()
      .location()
    let saved = counter(heading).at(start)
    counter(heading).update(0)
    body
    counter(heading).update(saved)
  }
}

#let appendix(config, body) = {
  set heading(numbering: appendix-number, supplement: [附录])
  set text(
    size: if config.doctype == "bachelor" {
      12 * typography(config).unit
    } else { 10.5pt },
  )
  local-headings(body)
}

#let achievements(config, body) = {
  heading(
    level: 1,
    numbering: none,
  )[攻读#(config.labels.name)学位期间取得的成果]
  set heading(
    numbering: (..nums) => nums.pos().slice(1).map(str).join("."),
    outlined: false,
  )
  set text(
    size: if config.doctype == "bachelor" {
      12 * typography(config).unit
    } else { 10.5pt },
  )
  set enum(numbering: "[1]", indent: 0pt, body-indent: 0.5em)
  local-headings(body)
}

#let translation(body, original: false) = {
  let title = if original { [外文资料原文] } else { [外文资料译文] }
  heading(
    level: 1,
    numbering: none,
    supplement: title,
    title,
  )
  if original {
    pagebreak()
    set page(margin: 0pt, header: none, footer: none)
    body
    pagebreak()
  } else {
    set heading(
      numbering: (..nums) => nums.pos().slice(1).map(str).join("."),
      outlined: false,
    )
    local-headings(body)
  }
}

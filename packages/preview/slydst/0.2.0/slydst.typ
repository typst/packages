#import "pause.typ": pause, reveal, insert, break-slides, page-number
#import "components.typ": *

#let layouts = (
  "small": ("height": 9cm, "space": 1.4cm),
  "medium": ("height": 10.5cm, "space": 1.6cm),
  "large": ("height": 12cm, "space": 1.8cm),
)

// A numbering pattern with two counting symbols also displays the total.
#let numbered(pattern, number, total) = {
  let symbols = pattern.clusters().filter(c => c in "1aAiIαΑ一壹あいアイא가ㄱ*①⓵").len()
  if symbols > 1 { numbering(pattern, number, total) } else { numbering(pattern, number) }
}

#let heading-title(it) = {
  if it.numbering == none {
    return it.body
  }
  context numbering(it.numbering, ..counter(heading).at(it.location())) + h(0.3em, weak: true) + it.body
}

// A slide or section starts on a new page, even when empty, except the first.
#let headings = counter("slydst-headings")
#let new-page = {
  headings.step()
  context pagebreak(weak: headings.get() == (1,))
}

#let slides(
  content,
  title: none,
  subtitle: none,
  date: none,
  authors: none,
  layout: "medium",
  ratio: 4/3,
  color: none,
  numbering: "1/1",
  subnumbering: none,
  outline: false,
  handout: false,
  hidden: hide,
  counters: (),
) = {
  // Parsing
  if layout not in layouts {
    panic("Unknown layout " + layout)
  }
  let (height, space) = layouts.at(layout)
  let width = ratio * height
  if color == none {
    color = default-color
  }
  config.update((space: space, color: color))
  let authors = if type(authors) == array { authors } else if authors != none { (authors,) } else { () }

  // Setup
  set document(title: title) if title != none
  set document(author: authors) if authors.all(author => type(author) == str)
  set page(
    width: width,
    height: height,
    margin: (x: 0.5 * space, top: 0.95 * space, bottom: 0.7 * space),
    header: context {
      let current = here().page()
      let slide = query(heading.where(level: 2)).rev().find(it => it.location().page() <= current)
      if slide != none {
        set align(top)
        set text(1.4em, weight: "bold", fill: color)
        v(0.4 * space)
        let number = if subnumbering != none {
          // The pages of the slide, from its title to the next slide
          let first = counter(page).at(slide.location()).first()
          let next = query(selector(heading.where(level: 1)).or(heading.where(level: 2), <slydst-slide-end>)).find(
            it => it.location().page() > current,
          )
          let last = if next == none { counter(page).final().first() } else { counter(page).at(next.location()).first() - 1 }
          if last > first [ #numbered(subnumbering, page-number() - first + 1, last - first + 1)]
        }
        block(heading-title(slide) + number)
      }
    },
    header-ascent: 0%,
    footer: context {
      set text(0.86em)
      // Also for a title or a section with its own color
      show text: set text(fill: gray)
      set align(right)
      if outline {
        let sections = query(heading.where(level: 1).before(here()))
        show linebreak: [ ]
        if sections.len() > 0 {
          sections.last().body
        } else if document.title != none {
          document.title
        }
        h(1fr)
      }
      if numbering != none {
        numbered(numbering, counter(page).get().first(), counter(page).final().first())
      }
    },
    footer-descent: 0.8em + 0.1 * space,
  )
  set std.outline(target: heading.where(level: 1), title: none)
  set bibliography(title: none)

  // Rules
  show std.outline.entry: it => {
    show linebreak: [ ]
    it
  }
  show heading.where(level: 1): it => {
    new-page
    set page(header: none, footer: none)
    set align(center + horizon)
    set text(1.2em, weight: "bold", fill: color)
    v(-space / 2)
    heading-title(it)
  }
  show heading.where(level: 2): new-page
  show heading: set text(1.1em, fill: color)
  show: show-boxes

  // The title slide, with the given content, or with the title, subtitle, date
  // and authors by default
  // (Typst sets the text of a title to 1.7em and bold)
  show std.title: set text(1em / 1.7, weight: "regular")
  show std.title: it => title-slide(if it.body != auto { it.body } else [
    #text(2.0em, weight: "bold", fill: color, if title != none { title } else { context document.title })
    #v(1.4em, weak: true)
    #if subtitle != none { text(1.1em, weight: "bold", subtitle) }
    #if subtitle != none and date != none { text(1.1em)[ \- ] }
    #if date != none { text(1.1em, date) }
    #v(1em, weak: true)
    #if subtitle != none or date != none {
      place(bottom, authors.join(", ", last: " and "))
    } else {
      align(left, authors.join(", ", last: " and "))
    }
  ])

  // Content
  break-slides(content, subslides: not handout, counters: counters, cover: hidden)
}

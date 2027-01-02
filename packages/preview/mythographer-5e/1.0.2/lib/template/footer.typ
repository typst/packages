#import "../external.typ"
#import "../utils/lang.typ"
#import "../utils/utils.typ"
#import "../utils/flex-heading.typ": short-title

/// Even pages are left-hand pages (number and label on the left, `image.left`),
/// odd pages right-hand pages (on the right, `image.right`), as in printed books.
/// 2024 footer: the page number and the label on the outer side of the
/// page, on one baseline, over the art's hairline. `dx` / `dy` shift each
/// piece (mirrored on left pages).
///
/// With `edge`, the pieces are placed from the paper's edges, out into the
/// margins: `edge.number` and `edge.label` are the distances of the number
/// and of the label from the paper's side, `edge.bottom` of their baseline
/// from its bottom, `edge.x` of the art from the sides (it spans the page
/// between them). The defaults put them where the 2014 footer has them, so
/// switching styles doesn't move the footer. With `edge: none`: one line,
/// the number then the label, over art `image.scale` of the footer's width.
/// Requires context (the footer's position on the page).
#let footer-template-2024(self, lr: str, chapter-name: str) = {
  let cfg = self.theme.footer
  let left-page = lr == "left"
  let sign = if left-page { -1 } else { 1 }
  let number = box(move(dx: sign * cfg.number.dx, dy: cfg.number.dy, text(..cfg.number.text, counter(page).display("1"))))
  let label = box(move(dx: sign * cfg.chapter.dx, dy: cfg.chapter.dy, text(..cfg.chapter.text, chapter-name)))
  let side = if left-page { left } else { right }
  let art = cfg.image.at(lr)
  let edge = cfg.at("edge", default: none)
  // the hairline of the art, as a fraction of its height
  let rule-at = cfg.at("rule-at", default: 50%)
  layout(size => {
    if edge == none {
      let line = box(if left-page { number + h(1.4em) + label } else { label + h(1.4em) + number })
      let x0 = size.width * ((100% - cfg.image.scale) / 200%)
      let width = size.width * (cfg.image.scale / 100%)
      let art-box = if art == none { none } else { box(width: width, { set image(width: 100%); art }) }
      let art-h = if art == none { 0pt } else { measure(art-box).height }
      let rule-y = art-h * (rule-at / 100%)
      let inset = if art == none { 0pt } else { 2.6em }
      return place(top + left, dx: x0, dy: size.height - art-h, block(width: width, height: art-h, {
        art-box
        place(top + side, dx: -sign * inset, dy: rule-y - measure(line).height - 1.5pt, line)
      }))
    }
    // positions on the paper, relative to the footer's origin
    let pos = here().position()
    let baseline = page.height - edge.bottom - pos.y
    // from the paper's outer side: x of a piece `w` wide whose outer end is `d` in
    let at-side(d, w) = if left-page { d - pos.x } else { page.width - d - w - pos.x }
    if art != none {
      let width = page.width - 2 * edge.x
      let art-box = box(width: width, { set image(width: 100%); art })
      let art-h = measure(art-box).height
      // the hairline just under the baseline
      place(top + left, dx: edge.x - pos.x, dy: baseline + 2.5pt - art-h * (rule-at / 100%), art-box)
    }
    let place-at(piece, d) = {
      let m = measure(piece)
      // boxes of text end at their baseline
      place(top + left, dx: at-side(d, m.width), dy: baseline - m.height, piece)
    }
    place-at(number, edge.number)
    place-at(label, edge.label)
  })
}

#let footer-template(self, lr: str, chapter-name: str) = {
  if self.theme.footer.style == 2024 { return footer-template-2024(self, lr: lr, chapter-name: chapter-name) }
  let chap-align = left
  let number-dx = self.theme.footer.number.dx
  let number-dy = self.theme.footer.number.dy
  let chapter-dx = self.theme.footer.chapter.dx
  let chapter-dy = self.theme.footer.chapter.dy

  // Odd pages are right-hand pages: the number on the outer (right) edge,
  // `dx` mirrored; even pages are left-hand pages, as given.
  if lr == "right" {
    chap-align = right
    number-dx = -number-dx
    chapter-dx = -chapter-dx
  }

  set image(width: self.theme.footer.image.scale)

  align(
    bottom + center,
    [
      #place(
        chap-align + top,
        dx: number-dx,
        dy: number-dy,
        circle(radius: 12pt, stroke: self.theme.footer.number.debug-circle-fill)[
          #align(center + horizon)[
            #text(
              ..self.theme.footer.number.text,
            )[
              #context counter(page).display("1")
            ]
          ]
        ],
      )
      #place(
        chap-align + top,
        dx: chapter-dx,
        dy: chapter-dy,
        {
          // One line, as wide as the label: it grows from beside the page
          // number towards the other side of the page instead of wrapping.
          let label = text(..self.theme.footer.chapter.text, chapter-name)
          box(width: measure(label).width, label)
        },
      )
      #self.theme.footer.image.at(lr)
    ],
  )
}


/// Footer label: the current part (when parts are shown) and the current
/// chapter of that part, e.g. `PART 2: PART TWO | CHAPTER 1 | ALPHA`.
/// Returns none before the first part/chapter.
#let footer-label(self) = {
  let where(level) = selector(heading.where(level: level, outlined: true))
  // statblocks listed in the outline (`theme.monster.outline`) are not parts
  // or chapters
  let query(sel) = std.query(sel).filter(h => h.at("label", default: none) != <dnd-monster-entry>)
  // With `use-part: false`, `=` headings are the chapters and there are no parts.
  let part = if self.use-part { query(where(1).before(here())).at(-1, default: none) }
  let chapter-level = if self.use-part { 2 } else { 1 }
  // Only a chapter of the current part is the current chapter.
  let chapters = if part != none {
    where(chapter-level).after(part.location()).before(here())
  } else {
    where(chapter-level).before(here())
  }
  let chapter = query(chapters).at(-1, default: none)

  let pieces = ()
  if part != none and self.show-part {
    let n = counter(heading).at(part.location()).first()
    pieces.push([#lang.tr("part") #n: #short-title(part.body)])
  }
  if chapter != none {
    if self.show-chapter {
      // Same number as the chapter heading: restarts in every part.
      let n = counter(heading).at(chapter.location()).last()
      pieces.push([#lang.tr("chapter") #n | #short-title(chapter.body)])
    } else {
      pieces.push(short-title(chapter.body))
    }
  }
  if pieces.len() == 0 { none } else { pieces.join(" | ") }
}

/// Whether the current page opens a part (a numbered `=` heading, with
/// parts on): part pages have no footer, as in printed books.
#let is-part-page(self) = {
  if not self.use-part { return false }
  let page = here().page()
  query(heading.where(level: 1, outlined: true)).any(h => h.numbering != none and h.location().page() == page and h.at("label", default: none) != <dnd-monster-entry>)
}

/// Replaces the footer label of the page it is on ("Part 1 | Chapter 2 |
/// ...") with `body`, styled as the label; `none` removes that page's
/// footer. Anywhere on the page, e.g. `#footer-text[The Drowned Bell]`.
#let footer-text(body) = [#metadata(body)<dnd-footer-text>]

/// The `footer-text` of the current page (the last one on it), or `auto`.
#let custom-footer-text() = {
  let page = here().page()
  let on-page = query(<dnd-footer-text>).filter(m => m.location().page() == page)
  if on-page.len() == 0 { auto } else { on-page.last().value }
}

#let setup-footer-rules(self, body) = context {
  let custom = custom-footer-text()
  let label = if custom != auto { custom } else if is-part-page(self) { none } else { footer-label(self) }
  if label != none {
    // Format the label
    let chapter-name = utils.call-if-fn(self.theme.footer.chapter.text-style, label)

    // Even pages on the left, odd pages on the right
    let lr = if calc.rem(here().page(), 2) == 0 { "left" } else { "right" }
    footer-template(self, lr: lr, chapter-name: chapter-name)
  }
}

// context {
//       {
//         let elements = query(selector(heading.where(level: 2, outlined: true)).before(here()))

//         if elements.len() > 0 {
//           let chapter-name = none
//           if self.show-chapter {
//             chapter-name = upper([#external.transl("chapter") ] + str(elements.len()) + " | " + elements.last().body)
//           } else {
//             chapter-name = elements.last().body
//           }

//           // Format the chapter name
//           chapter-name = utils.call-if-fn(self.theme.footer.chapter.text-style, chapter-name)

//           // Determine if the current page is even or odd
//           let is-even-page = calc.rem(here().page(), 2) == 0

//           // Define footer content based on page parity
//           let footer-content = if is-even-page {
//             footer-template(self, lr: "left", chapter-name: chapter-name)
//           } else {
//             footer-template(self, lr: "right", chapter-name: chapter-name)
//           }

//           // Render the footer content
//           footer-content
//         }
//       }
//     }

#import "../utils/core.typ"
#import "../utils/utils.typ"
#import "../utils/lang.typ"

/// Formats a map or dungeon area with automatic area numbering.
/// Numbering starts at 1 for each new area and resets when dnd-area
/// is called again.
///
/// === Usage:
/// ```typst
/// #dnd-area[
///   = Area Name
///   Area description.
///   == Subarea Name
///   Subarea description.
/// ]
/// ```
///
/// === Config structure:
/// ```
/// (
///   heading: (
///     level-1: (
///       text: (text-fn-arguments),
///       text-style: (text-fn-arguments),
///       numbering: (numbering-style),
///     ),
///     level-2: (
///       text: (text-fn-arguments),
///       text-style: (text-fn-arguments),
///       numbering: (numbering-style),
///     ),
///   )
///   text: (text-fn-arguments):
///   decorative-line: line or shape or image. Drawn as-is.
/// )
/// ```
/// - config (dict):
/// - body (content):
/// -> formatted area
///
/// Marks the headings of a `dnd-area`, so that `area-ref` recognizes them.
#let area-supplement = [dnd-area]

/// Show rule for references (installed by `dnd-template`): `@shrine` to an
/// area heading prints "area 1.b", with the number the area shows (its own
/// numbering style included); `@shrine[Area]` replaces the word. Area
/// headings have no Typst numbering, so the default reference would fail.
#let area-ref(it) = {
  let el = it.element
  if el == none or el.func() != heading or el.supplement != area-supplement {
    return it
  }
  let number = query(selector(<dnd-area-number>).after(el.location())).first().value
  let word = if it.supplement == auto { lang.tr("area-ref") } else { it.supplement }
  link(el.location(), [#word~#number])
}

#let dnd-area(config: (:), body) = core.fn-wrapper(self => {
  self = self.theme.area
  if config != (:) {
    self = utils.merge-dicts(self, config)
  }

  let area-counter = counter("dnd-area")

  // Saved so that a nested dnd-area doesn't disturb the outer numbering.
  let outer = area-counter.get()

  // Reset both levels whenever a new dnd-area starts.
  area-counter.update((0, 0))

  set heading(outlined: false, numbering: none, supplement: area-supplement)
  set text(..self.text)

  show heading.where(level: 1): it => {
    [
      #area-counter.step(level: 1)
      #context {
        let n = area-counter.get().at(0)
        n = numbering(self.heading.level-1.numbering, n)
        [#metadata(n)<dnd-area-number>]

        set text(..self.heading.level-1.text)

        stack(
          spacing: 3pt,
          [
            #v(-0.5em)
            #utils.call-if-fn(
              self.heading.level-1.text-style,
              [#n #it.body],
            )
          ],
          self.decorative-line,
        )
      }
    ]
  }

  show heading.where(level: 2): it => {
    [
      #area-counter.step(level: 2)
      #context {
        let n = area-counter.get()
        n = numbering(self.heading.level-2.numbering, n.at(0), n.at(1))
        [#metadata(n)<dnd-area-number>]

        set text(..self.heading.level-2.text)

        [
          #v(-0.5em)
          #utils.call-if-fn(
            self.heading.level-2.text-style,
            [#n #it.body],
          )
        ]
      }
    ]
  }

  body

  area-counter.update(outer)
})

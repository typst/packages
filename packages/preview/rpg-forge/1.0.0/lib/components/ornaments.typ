// Ornaments: section separator and drop cap.
#import "themed.typ": themed
#import "../checks/tools.typ": check-type

// --- Separator ----------------------------------------------------------------

// Default separator: two short rules around a small diamond.
#let default-separator(theme) = {
  let color = theme.colors.accent
  box(width: 40%, grid(columns: (1fr, auto, 1fr), column-gutter: 0.5em, align: horizon,
    line(length: 100%, stroke: 0.6pt + color),
    text(fill: color, size: 0.8em, "◆"),
    line(length: 100%, stroke: 0.6pt + color)))
}

// The separator drawing of a theme: `theme.ornaments.separator` is content,
// or a function theme => content to follow `customize`.
#let separator-ornament(theme) = {
  let sep = theme.at("ornaments", default: (:)).at("separator", default: default-separator)
  if type(sep) == function { sep(theme) } else { sep }
}

// A centred ornament between two sections of text.
#let separator() = themed("separator",
  theme => block(width: 100%, above: 1.2em, below: 1.2em, align(center, separator-ornament(theme))),
  arguments())

// --- Drop cap -----------------------------------------------------------------

// Splits content into small pieces (words, spaces, other elements), so that
// the beginning of a paragraph can be cut after any word.
#let _pieces(body) = {
  if type(body) == str { return _pieces(text(body)) }
  if body.func() == text {
    body.text.split(" ").map(w => text(w)).intersperse([ ])
  } else if body.has("children") {
    body.children.map(_pieces).flatten()
  } else {
    (body,)
  }
}

// The first letter of `body`, and the rest of it.
#let _split-first-letter(body) = {
  let pieces = _pieces(body)
  let first = pieces.position(p => p.func() == text and p.text.len() > 0)
  assert(first != none, message: "`drop-cap` needs a body that starts with text")
  let word = pieces.at(first).text
  let letter = word.clusters().first()
  let rest-word = word.clusters().slice(1).join()
  pieces.at(first) = text(if rest-word == none { "" } else { rest-word })
  (letter, pieces.slice(first))
}

#let _drop-cap(theme, lines: 2, gap: 0.3em, body) = layout(size => {
  let (letter, pieces) = _split-first-letter(body)

  // Height of `lines` lines of text, from the cap height of the first line
  // to the baseline of the last one.
  let lines-height = measure(
    block(width: size.width, {
      set text(top-edge: "cap-height", bottom-edge: "baseline")
      range(lines).map(_ => [X]).join(linebreak())
    })).height
  let letter-style(size, bottom: "baseline") = text.with(font: theme.fonts.display, fill: theme.colors.primary,
    size: size, top-edge: "bounds", bottom-edge: bottom)
  // The letter stands on the baseline of the last line. If it goes below (the
  // tail of a Q, the swash of a decorative A), it may use half of the space
  // between two lines; beyond that it is made smaller, not to touch the text.
  let unit = measure(letter-style(1em)(letter)).height
  let full = calc.max(unit, measure(letter-style(1em, bottom: "bounds")(letter)).height)
  let room = par.leading.to-absolute() / 2
  let scale = calc.min(lines-height / unit, (lines-height + room) / full)
  let cap = letter-style(1em * scale)(letter)
  // Some letters are drawn wider than the width they declare, which Typst
  // cannot measure: the theme gives this overhang, in em of the letter.
  let overhang = theme.at("ornaments", default: (:)).at("drop-cap-overhang", default: (:)).at(letter, default: 0)
  let cap-width = measure(cap).width + calc.max(gap.to-absolute(),
    (1em * scale * overhang).to-absolute() + gap.to-absolute() / 3)
  let narrow = size.width - cap-width

  // The number of pieces that fit next to the letter, in at most `lines` lines.
  let fits(n) = measure(block(width: narrow, par(pieces.slice(0, n).join()))).height <= lines-height * 1.3
  let n = 0
  let step = pieces.len()
  while step > 0 {
    if n + step <= pieces.len() and fits(n + step) { n += step } else { step = calc.quo(step, 2) }
  }
  // Do not end the first part on a space.
  while n > 0 and pieces.at(n - 1) == [ ] { n -= 1 }

  let rest = pieces.slice(n)
  while rest.len() > 0 and rest.first() == [ ] { rest = rest.slice(1) }
  let head = pieces.slice(0, n).join()
  let tail = rest.join()
  block(above: 0pt, below: 0pt, grid(columns: (cap-width, 1fr), box(cap),
    par(if tail != none { [#head#linebreak(justify: true)] } else { head })))
  if tail != none {
    v(par.leading, weak: true)
    par(first-line-indent: 0pt, tail)
  }
})

// A paragraph starting with a large initial letter that sinks into `lines` lines.
//   #drop-cap[Once upon a time, in a land far away…]
// The body must start with text; it may contain emphasis and other markup.
#let drop-cap(lines: 2, gap: 0.3em, body) = {
  check-type("drop-cap.lines", lines, (int,))
  assert(lines >= 1, message: "`drop-cap.lines` must be at least 1")
  check-type("drop-cap.gap", gap, (length,))
  check-type("drop-cap.body", body, (str, content))
  themed("drop-cap", _drop-cap, arguments(lines: lines, gap: gap, body))
}

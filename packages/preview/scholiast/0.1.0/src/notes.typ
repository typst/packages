#import "@preview/marginalia:0.3.1"
#import "config.typ": config, fixed-counter, sidenote-counter
#import "geometry.typ": resolve-side, widen

/// Render a note marker.
#let _mark(n) = super(std.numbering("1", n))

/// A numbering function that ignores the counter and always shows `n`.
#let _fixed-mark(n) = (..) => _mark(n)

/// Forbids a line break between a word and the marker that follows it.
#let _glue = sym.wj

/// A numbered note in the margin.
///
/// LaTeX equivalent: `\sidenote[number][offset]{text}`.
/// -> content
#let sidenote(
  /// -> content
  body,
  /// An explicit marker number. ```typc auto``` steps @sidenote-counter; any
  /// other value is shown verbatim and leaves the counter alone.
  /// -> auto | int
  number: auto,
  /// Vertical offset from the anchor, before collision avoidance.
  /// -> length
  dy: 0pt,
  /// Which margin to use. See @resolve-side.
  /// -> auto | str
  side: auto,
  /// Lay the note out wider than its column: a length, or a ratio of the column
  /// width. See @widen for the caveats.
  /// -> auto | length | ratio
  width: auto,
  /// Direction the surplus width grows in when `width` is set.
  /// -> str
  extend: "outward",
  /// Whether the note may move to avoid its neighbours. Passed to marginalia.
  /// -> auto | bool | str
  shift: auto,
  /// How the note aligns with its anchor: ```typc "baseline"```,
  /// ```typc "top"``` or ```typc "bottom"```.
  /// -> str
  alignment: "baseline",
  /// Forwarded to `marginalia.note`.
  ..args,
) = _glue + context {
  let cfg = config.get()
  let side = if width == auto { side } else { resolve-side(side) }
  let body = if width == auto { body } else { widen(body, width, extend, side) }

  marginalia.note(
    counter: if number == auto { sidenote-counter } else { fixed-counter },
    numbering: if number == auto { (..i) => _mark(i.pos().first()) } else { _fixed-mark(number) },
    side: side,
    dy: dy,
    shift: shift,
    alignment: alignment,
    text-style: cfg.text-style,
    par-style: cfg.par-style,
    ..args,
    body,
  )
}

/// An unnumbered note in the margin.
///
/// LaTeX equivalent: `\marginnote{text}`.
/// -> content
#let margin-note(
  /// -> content
  body,
  /// -> length
  dy: 0pt,
  /// -> auto | str
  side: auto,
  /// -> auto | length | ratio
  width: auto,
  /// -> str
  extend: "outward",
  /// -> auto | bool | str
  shift: auto,
  /// Forwarded to `marginalia.note`.
  ..args,
) = context {
  let cfg = config.get()
  let side = if width == auto { side } else { resolve-side(side) }
  let body = if width == auto { body } else { widen(body, width, extend, side) }

  marginalia.note(
    counter: none,
    side: side,
    dy: dy,
    shift: shift,
    text-style: cfg.text-style,
    par-style: cfg.par-style,
    ..args,
    body,
  )
}

/// Free-standing text in the margin, set to yield to numbered notes.
///
/// LaTeX equivalent: the `sidetext` environment.
/// -> content
#let side-text = margin-note.with(shift: "avoid")

/// Place a sidenote marker without its text.
///
/// Use where the note body cannot be written in place — inside a table cell,
/// say — and supply the body later with @sidenote-text.
///
/// LaTeX equivalent: `\sidenotemark[number]`.
/// -> content
#let sidenote-mark(
  /// -> auto | int
  number: auto,
) = {
  _glue
  if number != auto {
    [#metadata(number)#label("scholiast:mark")]
    _mark(number)
  } else {
    sidenote-counter.step()
    context {
      let n = sidenote-counter.get().first()
      [#metadata(n)#label("scholiast:mark")]
      _mark(n)
    }
  }
}

/// Place the body of a note whose marker was set by @sidenote-mark.
///
/// Marks and texts are paired in document order rather than by counter timing,
/// so an ordinary @sidenote may safely appear between the two halves.
///
/// LaTeX equivalent: `\sidenotetext[number][offset]{text}`.
/// -> content
#let sidenote-text(
  /// -> content
  body,
  /// Overrides the number that would be inferred from the matching mark.
  /// -> auto | int
  number: auto,
  /// -> length
  dy: 0pt,
  /// -> auto | str
  side: auto,
  /// -> auto | length | ratio
  width: auto,
  /// -> str
  extend: "outward",
  /// Forwarded to `marginalia.note`.
  ..args,
) = {
  [#metadata("scholiast:text")#label("scholiast:text")]
  context {
    let cfg = config.get()
    let number = if number != auto { number } else {
      let index = query(selector(label("scholiast:text")).before(here())).len()
      let marks = query(label("scholiast:mark"))
      assert(
        marks.len() >= index,
        message: "sidenote-text has no matching sidenote-mark (found "
          + str(marks.len())
          + " mark(s) for "
          + str(index)
          + " text(s)).",
      )
      marks.at(index - 1).value
    }
    let side = if width == auto { side } else { resolve-side(side) }
    let body = if width == auto { body } else { widen(body, width, extend, side) }

    marginalia.note(
      counter: fixed-counter,
      numbering: _fixed-mark(number),
      anchor-numbering: none,
      flush-numbering: false,
      side: side,
      dy: dy,
      text-style: cfg.text-style,
      par-style: cfg.par-style,
      ..args,
      body,
    )
  }
}

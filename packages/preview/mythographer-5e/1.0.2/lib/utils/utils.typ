#import "flex-heading.typ"

#let to-string(it) = {
  if type(it) == str {
    it
  } else if type(it) != content {
    str(it)
  } else if it.has("text") {
    it.text
  } else if it.has("children") {
    it.children.map(to-string).join(default: "")
  } else if it.has("body") {
    to-string(it.body)
  } else if it.has("child") {
    // styled content, e.g. `text(fill: red)[b]` or `[#set text(..); b]`
    to-string(it.child)
  } else if it == [ ] {
    " "
  }
}

/// Add a dictionary to another dictionary recursively
///
/// Example: `add-dicts((a: (b: 1), (a: (c: 2))` returns `(a: (b: 1, c: 2)`
///
/// -> dictionary
#let add-dicts(dict-a, dict-b) = {
  // Equal dictionaries merge to themselves: comparing them is native and much
  // cheaper than walking them (e.g. `dnd-template.with(default-config-14, ..)`
  // merges the default config into itself).
  if dict-a == dict-b { return dict-a }
  let res = dict-a
  for (key, b) in dict-b {
    let a = res.at(key, default: none)
    if type(a) == dictionary and type(b) == dictionary {
      if a != b { res.insert(key, add-dicts(a, b)) }
    } else {
      res.insert(key, b)
    }
  }
  return res
}

/// Merge some dictionaries recursively
///
/// Example: `merge-dicts((a: (b: 1)), (a: (c: 2)))` returns `(a: (b: 1, c: 2))`
///
/// -> dictionary
#let merge-dicts(init-dict, ..dicts) = {
  assert(
    dicts.named().len() == 0,
    message: "You must provide dictionaries as positional arguments",
  )
  let res = init-dict
  for dict in dicts.pos() {
    res = add-dicts(res, dict)
  }
  return res
}

#let typst-builtin-sequence = ([A] + [ ] + [B]).func()

/// Determine if a content is a sequence.
///
/// Example: `is-sequence([a])` returns `true`
///
/// -> bool
#let is-sequence(it) = {
  type(it) == content and it.func() == typst-builtin-sequence
}

/// Determine if a content is a metadata.
///
/// Example: `is-metadata(metadata((a: 1)))` returns `true`
///
/// -> bool
#let is-metadata(it) = {
  type(it) == content and it.func() == metadata
}

/// Determine if a content is a metadata with a specific kind.
///
/// -> bool
#let is-kind(it, kind) = {
  (
    is-metadata(it) and type(it.value) == dictionary and it.value.at("kind", default: none) == kind
  )
}

/// Remove leading and trailing empty elements from an array of content
///
/// Example: `trim(([], [ ], parbreak(), linebreak(), [a], [ ], [b], [c], linebreak(), parbreak(), [ ], [ ]))` returns `([a], [ ], [b], [c])`
///
/// #let arr = `array(content)`
///
/// - arr (arr): The array of content to trim
///
/// - empty-contents (array): An array of content that is considered empty
///
/// -> content
#let trim(arr, empty-contents: ([], [ ], parbreak(), linebreak())) = {
  let i = 0
  let j = arr.len() - 1
  while i != arr.len() and arr.at(i) in empty-contents {
    i += 1
  }
  while j != i - 1 and arr.at(j) in empty-contents {
    j -= 1
  }
  arr.slice(i, j + 1)
}

#let typst-builtin-styled = [#set text(fill: red)].func()

/// Determine if a content is styled.
///
/// Example: `is-styled(text(fill: red)[Red])` returns `true`
///
/// -> bool
#let is-styled(it) = {
  type(it) == content and it.func() == typst-builtin-styled
}

#let call-if-fn(fn, args) = {
  if type(fn) == function {
    (fn)[#args]
  } else {
    args
  }
}

/// Apply styles if they are not none
///
/// This method is a decent way to avoid rewriting styling methods to include/exclude macros like `smallcaps`, `emph`, etc.
#let maybe-apply-style(style, body) = {
  if style != none {
    (style)[#body]
  } else {
    [#body]
  }
}

/// Top-balanced columns
///   many thanks to this angel: https://forum.typst.app/t/how-to-display-the-table-of-contents-in-two-columns-with-an-even-distribution/4514/3
///
/// Example:
/// #balance(columns(2)[
//    #lorem(500)
//  ])
// #let columns-balance(fill: none, n-cols: 2, height-correction: 10pt, content) = layout(size => {
//   let textheight = measure(content, width: size.width).height / n-cols
//   let height = measure(content, height: textheight + height-correction, width: size.width).height
//   block(height: height, fill: fill, width: 100%, content)
// })

#let columns-balance(fill: none, correction-factor: 1, n-cols: 2, content) = layout(size => {
  let textheight = measure(content, width: size.width).height / n-cols

  // 2em is the horizontal space taken by the column dividers in the block inset, so we need to add it to the height of the block to make sure the content fits.
  let corrected-height = (textheight + ((n-cols) * 1em)) * correction-factor

  let height = measure(content, height: corrected-height, width: size.width).height
  if n-cols == 1 {
    height = corrected-height
  }

  // Taller than the page: a balanced, unbreakable block would overflow, so let
  // the columns flow across pages instead.
  if (height + 3em).to-absolute() > size.height {
    return block(fill: fill, width: 100%, inset: 1em, above: 1em, below: 1em, breakable: true, content)
  }

  block(
    height: height + 1em,
    fill: fill,
    width: 100%,
    inset: 1em,
    above: 1em,
    below: 1em,
    breakable: false,
    sticky: false,
  )[
    #content]
})

#let dnd-dice-average(amount, die) = {
  let average = int(amount * (die / 2 + 0.5))
  return average
}


#let format-dice(amount, die, modifier, symbol) = {
  let average = dnd-dice-average(amount, die)
  let value = if symbol == "-" { average - modifier } else { average + modifier }
  let expr = if modifier == 0 {
    [#amount\d#die]
  } else {
    [#amount\d#die #symbol #modifier]
  }
  [#value (#expr)]
}

/// Calculates the average result of a dice expression and returns the average
/// followed by the normalized expression, e.g. `13 (3d8 + 3)`.
///
/// - body: Dice expression as content or string, in one of these forms:
///   - `"3d8"`       → average of a single die type
///   - `"3d8+3"`     → with positive modifier
///   - `"3d8 - 3"`   → with negative modifier (spaces optional)
///   - Content blocks work too, e.g. `[3d8 + 3]`, but a literal `-` must be
///     escaped as `\-` inside content, because `[...]` is markup mode.
/// - returns: `[13 (3d8 + 3)]` on success, or `none` if the expression is
///   invalid or the internal assertion fails.
#let dnd-dice(body) = {
  assert(
    type(body) == str or type(body) == content,
    message: "dnd-dice: expected a string or content like \"3d8 + 3\", got " + str(type(body)),
  )

  if type(body) == content {
    body = to-string(body)
  }
  if body == none { return none }

  // In markup a `-` before a digit becomes a minus sign (U+2212): accept both.
  body = body.replace("−", "-")

  let re = regex("^\s*(\d+)?\s*d\s*(\d+)\s*([+-])?\s*(\d+)?")
  let m = body.match(re)
  if m == none { return none }

  let multiplier = if m.captures.at(0) != none { int(m.captures.at(0)) } else { 1 }
  let dice = int(m.captures.at(1))
  let symbol = if m.captures.at(2) != none { m.captures.at(2) } else { "+" }
  let modifier = if m.captures.at(3) != none { int(m.captures.at(3)) } else { 0 }

  return format-dice(multiplier, dice, modifier, symbol)
}

#let show-outline(n-cols: 2, do-pagebreak: true, balance-columns: false) = {
  show outline: it => {
    flex-heading.in-outline.update(true)
    it
    flex-heading.in-outline.update(false)
  }

  // weak: a new page after a title page, but no empty page at the start
  if (do-pagebreak == true) {
    pagebreak(weak: true)
  }

  let l-outline = columns(n-cols)[
    #outline()
  ]

  if balance-columns {
    columns-balance(
      n-cols: n-cols,
      l-outline,
    )
  } else {
    l-outline
  }

  set page(columns: 1)
}

/// Small caps for any font: lowercase letters become capitals at `size` of
/// the text size, so fonts without small caps (e.g. Gillius) still get them.
///
/// -> content
#let faux-smallcaps(body, size: 0.78em) = {
  // each text is split once: a `show regex` rule nests one level per match
  // and fails ("maximum grouping depth exceeded") past a few hundred words
  let lower = regex("\p{Ll}+")
  show text: it => {
    let s = it.text
    if s.match(lower) == none { return it }
    let out = ()
    let last = 0
    for m in s.matches(lower) {
      if m.start > last { out.push(s.slice(last, m.start)) }
      out.push(text(size: size, upper(m.text)))
      last = m.end
    }
    if last < s.len() { out.push(s.slice(last)) }
    out.join()
  }
  body
}

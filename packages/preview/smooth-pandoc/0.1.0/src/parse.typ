// Pandoc citation syntax, read from a string or from parsed Typst markup.
//
// Markup is first flattened to one string. Formatted pieces (emphasis, quotes,
// math, ...) become placeholder characters and are put back afterwards, so the
// same parser serves both inputs.

#import "locator.typ": parse-locator, split-label, is-plural

#let atom-base = 0xE000
#let ref-open = "\u{F8F0}"
#let ref-close = "\u{F8F1}"

#let is-atom(c) = c.to-unicode() >= atom-base and c.to-unicode() < 0xF800

#let flatten(node, atoms) = {
  if type(node) == str { return (node, atoms) }
  let kind = repr(node.func())
  if kind == "sequence" {
    let out = ""
    for piece in node.children {
      let (text, next) = flatten(piece, atoms)
      out += text
      atoms = next
    }
    return (out, atoms)
  }
  if kind == "space" or kind == "parbreak" or kind == "linebreak" { return (" ", atoms) }
  // `--`, `---` and `~` arrive as `symbol` elements.
  if kind == "text" or kind == "symbol" { return (node.text, atoms) }
  // `@key` or `@key[...]`, which Typst has already turned into a reference.
  if kind == "ref" or kind == "cite" {
    let key = str(if kind == "ref" { node.target } else { node.key })
    // The element itself is kept, for a reference inside a prefix or suffix.
    let out = "@" + ref-open + str.from-unicode(atom-base + atoms.len()) + key + ref-close
    atoms.push(node)
    let supplement = node.at("supplement", default: auto)
    if supplement not in (auto, none) {
      let (text, next) = flatten(supplement, atoms)
      out += "[" + text + "]"
      atoms = next
    }
    return (out, atoms)
  }
  // Typst links bare URLs; inside `@{...}` the URL is part of the key. A link
  // with its own text stays a link.
  if kind == "link" and type(node.dest) == str {
    let body = node.body
    if body.has("text") and body.text in (node.dest, node.dest.trim("mailto:", at: start)) {
      return (node.dest, atoms)
    }
  }
  let placeholder = str.from-unicode(atom-base + atoms.len())
  atoms.push(node)
  (placeholder, atoms)
}

/// Turn a slice of the flattened string back into content.
#let restore(text, atoms) = {
  if text == "" { return none }
  if not text.clusters().any(is-atom) { return text }
  let parts = ()
  let run = ""
  let chars = text.codepoints()
  let i = 0
  while i < chars.len() {
    let c = chars.at(i)
    if c == "@" and chars.at(i + 1, default: "") == ref-open {
      // A whole reference, brackets included, becomes its element again.
      parts.push(run)
      parts.push(atoms.at(chars.at(i + 2).to-unicode() - atom-base))
      run = ""
      while chars.at(i) != ref-close { i += 1 }
      i += 1
      if chars.at(i, default: "") == "[" {
        let depth = 0
        while i < chars.len() {
          if chars.at(i) == "[" { depth += 1 }
          if chars.at(i) == "]" { depth -= 1 }
          i += 1
          if depth == 0 { break }
        }
      }
      continue
    }
    if is-atom(c) {
      parts.push(run)
      parts.push(atoms.at(c.to-unicode() - atom-base))
      run = ""
    } else {
      run += c
    }
    i += 1
  }
  parts.push(run)
  parts.map(p => [#p]).join()
}

/// Split at `separator` outside braces and brackets.
#let split-top(text, separator) = {
  let pieces = ()
  let depth = 0
  let current = ""
  for c in text.codepoints() {
    if c in ("{", "[") { depth += 1 }
    if c in ("}", "]") { depth -= 1 }
    if c == separator and depth <= 0 {
      pieces.push(current)
      current = ""
    } else {
      current += c
    }
  }
  pieces.push(current)
  pieces
}

/// Index just past the bracket that closes the one at the start of `text`.
#let closing(text, open, close) = {
  let depth = 0
  let position = 0
  for c in text.codepoints() {
    position += c.len()
    if c == open { depth += 1 }
    if c == close {
      depth -= 1
      if depth == 0 { return position }
    }
  }
  none
}

#let key-tail = regex("^(?:[\\p{L}\\p{N}_]|[:.#$%&\\-+?<>~/][\\p{L}\\p{N}_])*")

/// Read a citation key at the start of `text` (just after the `@`).
#let read-key(text) = {
  if text.starts-with("{") {
    let end = closing(text, "{", "}")
    if end == none { panic("smooth-pandoc: unclosed @{ in citation") }
    // Markup may have wrapped part of a braced key in a reference.
    let key = text.slice(1, end - 1)
      .replace(regex(ref-open + "."), "")
      .replace(ref-close, "")
    return (key: key, rest: text.slice(end))
  }
  if text.starts-with(ref-open) {
    let end = text.position(ref-close)
    // Skip the character that stands for the element.
    let key = text.slice(ref-open.len(), end).codepoints().slice(1).join("")
    let rest = text.slice(end + ref-close.len())
    // Typst stops a reference at characters such as `/` that Pandoc allows.
    let tail = rest.match(regex("^(?:[:.#$%&\\-+?<>~/][\\p{L}\\p{N}_])+[\\p{L}\\p{N}_]*"))
    if tail != none {
      let more = rest.match(key-tail).text
      return (key: key + more, rest: rest.slice(more.len()))
    }
    return (key: key, rest: rest)
  }
  let found = text.match(regex("^[\\p{L}\\p{N}_]"))
  if found == none { return none }
  let key = text.match(key-tail).text
  (key: key, rest: text.slice(key.len()))
}

#let cite-start = regex("[-−=]?@(?:\\{|\u{F8F0}|[\\p{L}\\p{N}_])")

// The first `@key` in `text` that is not part of a word, such as an address.
#let find-cite(text) = {
  for found in text.matches(cite-start) {
    let before = text.slice(0, found.start)
    if before.match(regex("[\\p{L}\\p{N}_.]$")) == none { return found }
  }
  none
}

/// Read what follows a key: locator (with optional label) and suffix.
#let read-tail(text, atoms, extra) = {
  let out = (locator: none, label: none, raw: none, plural: false, suffix: none)
  let rest = text

  // `@b[p. 3]`, the native spelling, is the same as `@b, p. 3`.
  if rest.starts-with("[") {
    let end = closing(rest, "[", "]")
    if end != none { rest = rest.slice(1, end - 1) + rest.slice(end) }
  }

  // `{...}` forces a locator; `{}` stops the suffix being read as one.
  let braced = rest.match(regex("^\\s*,?\\s*\\{"))
  if braced != none {
    let open = braced.text.len() - 1
    let end = closing(rest.slice(open), "{", "}")
    if end == none { panic("smooth-pandoc: unclosed { in citation locator") }
    let inner = rest.slice(open + 1, open + end - 1).trim()
    rest = rest.slice(open + end)
    if inner != "" {
      let (label, rest: value) = split-label(inner, extra: extra)
      // Without a label term the braces are printed as written.
      out.label = label
      out.locator = restore(value, atoms)
      out.raw = out.locator
      if label != none { out.raw = restore(inner, atoms) }
      out.plural = is-plural(value)
    }
  } else {
    let comma = rest.match(regex("^\\s*,?\\s*"))
    let parsed = parse-locator(rest.slice(comma.end), extra: extra)
    if parsed != none {
      let typed = rest.slice(comma.end, rest.len() - parsed.rest.len())
      out.locator = parsed.value
      out.label = parsed.label
      out.raw = typed.trim()
      out.plural = is-plural(parsed.value)
      rest = parsed.rest
    }
  }
  if rest.trim() != "" { out.suffix = restore(rest.trim(at: end), atoms) }
  out
}

/// Extensions put settings for one work inside its text as metadata, e.g.
/// `@a[#tune(..) p. 3]`. Take them out before reading the text.
#let take-options(segment, atoms) = {
  let text = ""
  let options = (:)
  for c in segment.codepoints() {
    if is-atom(c) {
      let atom = atoms.at(c.to-unicode() - atom-base)
      if atom.func() == metadata and type(atom.value) == dictionary and atom.value.at("kind", default: none) == "smooth-pandoc-option" {
        options += atom.value.options
        continue
      }
    }
    text += c
  }
  (text, options)
}

#let read-item(segment, atoms, extra) = {
  let (segment, options) = take-options(segment, atoms)
  let found = find-cite(segment)
  if found == none { return none }
  let at = found.start + found.text.position("@")
  let marker = found.text.slice(0, found.text.position("@"))
  let key = read-key(segment.slice(at + 1))
  if key == none { return none }
  let prefix = restore(segment.slice(0, found.start).trim(), atoms)
  (
    key: key.key,
    prefix: prefix,
    suppress-author: marker in ("-", "−"),
    locator-only: marker == "=",
    options: options,
    ..read-tail(key.rest, atoms, extra),
  )
}

// What can end a citation: a reference, its brackets, a page number or a key.
#let cite-end = regex("(?:\u{F8F1}|\\]|\\p{N}|(?:^|\\s)[-−=]?@[^\\s@]+)$")

/// Split works written side by side with no `;`: `@a[p. 3] @b`, `@a, p. 3 @b`.
/// A key that follows words stays where it is, as in `see @fig`. `after-key`
/// says the text already belongs to a work named before it.
#let split-adjacent(text, after-key: false) = {
  let pieces = ()
  let start = 0
  for found in text.matches(cite-start) {
    if found.start <= start { continue }
    let before = text.slice(start, found.start)
    let done = before.trim(at: end)
    let depth = done.matches("[").len() - done.matches("]").len()
    if (
      done.len() < before.len() and depth == 0 and done.match(cite-end) != none
        and (after-key or start > 0 or find-cite(done) != none)
    ) {
      pieces.push(done)
      start = found.start
    }
  }
  pieces.push(text.slice(start))
  pieces
}

/// Items of a bracketed citation: `see @a, p. 3; also @b`.
#let read-items(text, atoms, extra) = {
  let segments = ()
  for piece in split-top(text, ";") {
    if find-cite(piece) == none and segments.len() > 0 {
      // A semicolon inside a suffix.
      segments.last() = segments.last() + ";" + piece
    } else {
      segments.push(piece)
    }
  }
  segments.map(split-adjacent).join().map(s => {
    let item = read-item(s, atoms, extra)
    if item == none { panic("smooth-pandoc: no @key found in \"" + s + "\"") }
    item
  })
}

/// An author-in-text citation: `@a`, `@a [p. 3]`, `@a [p. 3; also @b]`.
#let read-in-text(text, atoms, extra) = {
  let text = text.trim()
  if not text.starts-with("@") { panic("smooth-pandoc: an in-text citation starts with @key") }
  let key = read-key(text.slice(1))
  if key == none { panic("smooth-pandoc: no key after @") }
  let rest = key.rest.trim()
  let others = ()
  let (rest, options) = take-options(rest, atoms)
  rest = rest.trim()
  let tail = rest
  if rest.starts-with(cite-start) {
    // `@a @b`
    tail = ""
    others = read-items(rest, atoms, extra)
  } else if rest.starts-with("[") {
    let end = closing(rest, "[", "]")
    if end == none { panic("smooth-pandoc: unclosed [ after @" + key.key) }
    let pieces = split-top(rest.slice(1, end - 1), ";")
    let inside = split-adjacent(pieces.first(), after-key: true)
    tail = inside.first()
    let more = inside.slice(1) + pieces.slice(1)
    // `@a [p. 3] @b`: another work after the brackets.
    let after = rest.slice(end)
    if after.trim().starts-with(cite-start) { more.push(after.trim()) } else { tail += after }
    if more.len() > 0 { others = read-items(more.join(";"), atoms, extra) }
  }
  let first = (
    key: key.key,
    prefix: none,
    suppress-author: true,
    locator-only: false,
    options: options,
    ..read-tail(tail, atoms, extra),
  )
  (first, ..others)
}

/// Returns (in-text, items). `input` is a string or content.
#let parse(input, in-text: auto, extra: (:)) = {
  let (text, atoms) = flatten(input, ())
  text = text.trim()
  if type(input) == str {
    if text.starts-with("[") and text.ends-with("]") {
      text = text.slice(1, text.len() - 1)
      if in-text == auto { in-text = false }
    } else if in-text == auto {
      in-text = text.starts-with("@")
    }
  }
  if in-text == true {
    (in-text: true, items: read-in-text(text, atoms, extra))
  } else {
    (in-text: false, items: read-items(text, atoms, extra))
  }
}

// Stands for the key already written before the brackets: `@a[see @, p. 3]`.
#let placeholder = regex("(^|[\\s])([-−=]?)@($|[\\s,;])")

/// Read the brackets of a native `@key[...]`. Returns `none` when they hold
/// nothing for this package, so Typst's own handling applies.
#let parse-supplement(key, input, extra: (:), forms: ("p",)) = {
  let (text, atoms) = flatten(input, ())
  text = text.trim()

  // Form prefixes such as `p:`. Longest first, so `ps:` is not read as `p:`.
  let form = none
  // Placeholders for settings may come before the prefix.
  let found = text.match(regex(
    "^([\u{E000}-\u{F7FF}\\s]*)(" + forms.sorted(key: f => -f.len()).join("|") + "):\\s*",
  ))
  if found != none {
    form = found.captures.last()
    text = found.captures.first() + text.slice(found.end)
  }

  let pieces = split-top(text, ";")
  let inside = split-adjacent(pieces.first(), after-key: true)
  pieces = inside + pieces.slice(1)
  // Further works start at the first later piece that names a key.
  let split = 1
  while split < pieces.len() and find-cite(pieces.at(split)) == none { split += 1 }
  let head = pieces.slice(0, split).join(";")
  let others = if split < pieces.len() { read-items(pieces.slice(split).join(";"), atoms, extra) } else { () }

  let (head, options) = take-options(head, atoms)
  head = head.trim()
  let prefix = none
  let marker = ""
  let tail = head
  let here = head.match(placeholder)
  if here != none {
    let at = here.start + here.captures.at(0).len()
    marker = here.captures.at(1)
    prefix = restore(head.slice(0, at).trim(), atoms)
    tail = head.slice(at + marker.len() + 1)
  }
  let first = (
    key: key,
    prefix: prefix,
    suppress-author: marker in ("-", "−"),
    locator-only: marker == "=",
    options: options,
    ..read-tail(tail, atoms, extra),
  )
  let free-text = tail.trim().starts-with("{}")
  if form == none and here == none and others.len() == 0 and first.locator == none and options.len() == 0 and not free-text {
    return none
  }
  (form: form, items: (first, ..others))
}

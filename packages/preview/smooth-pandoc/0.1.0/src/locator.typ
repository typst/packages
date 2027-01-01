// Pandoc locator labels, locator recognition and CSL page-range formats.

// Spellings from the en-US locale, as listed in the Pandoc manual.
#let default-labels = (
  "appendix": ("appendix", "appendices", "app.", "apps."),
  "book": ("book", "books", "bk.", "bks."),
  "chapter": ("chapter", "chapters", "chap.", "chaps."),
  "column": ("column", "columns", "col.", "cols."),
  "equation": ("equation", "equations", "eq.", "eqq."),
  "figure": ("figure", "figures", "fig.", "figs."),
  "folio": ("folio", "folios", "fol.", "fols."),
  "issue": ("issue", "issues"),
  "line": ("line", "lines", "l.", "ll."),
  "note": ("note", "notes", "n.", "nn."),
  "number": ("number", "numbers", "no.", "nos."),
  "opus": ("opus", "opera", "op.", "opp."),
  "page": ("page", "pages", "p.", "pp."),
  "paragraph": ("paragraph", "paragraphs", "para.", "paras.", "¶", "¶¶"),
  "part": ("part", "parts", "pt.", "pts."),
  "section": ("section", "sections", "sec.", "secs.", "§", "§§"),
  "sub-verbo": ("sub verbo", "s.v.", "s.vv."),
  "table": ("table", "tables", "tbl.", "tbls."),
  "verse": ("verse", "verses", "v.", "vv."),
  "volume": ("volume", "volumes", "vol.", "vols."),
)

/// Split a leading label off `text`. `extra` maps spellings to CSL terms.
#let split-label(text, extra: (:)) = {
  let spellings = ()
  for (term, forms) in default-labels {
    for form in forms { spellings.push((form, term)) }
  }
  for (form, term) in extra { spellings.push((form, term)) }
  // Longest first, so "pp." wins over "p." and "chaps." over "chap.".
  for (form, term) in spellings.sorted(key: p => -p.at(0).len()) {
    if not lower(text).starts-with(lower(form)) { continue }
    let rest = text.slice(form.len())
    let closed = form.ends-with(".") or form.ends-with("§") or form.ends-with("¶")
    if closed or rest.starts-with(regex("[\\s\\d]")) {
      return (label: term, rest: rest.trim(at: start))
    }
  }
  (label: none, rest: text)
}

#let roman = regex("^\\(?([ivxlcdm]+|[IVXLCDM]{2,})\\)?\\.?$")

#let looks-like-locator(token, labelled) = (
  token.contains(regex("\\d"))
    or token.match(roman) != none
    or (labelled and token.match(regex("^\\(?[A-Z]\\)?$")) != none)
)

/// Read a locator value such as "33-35, 38" from the start of `text`.
/// Returns (value, rest) or none.
#let take-value(text, labelled) = {
  let token = regex("^\\(?[\\p{L}\\p{N}][\\p{L}\\p{N}.:()]*|^\\([\\p{L}\\p{N}]+\\)")
  let separator = regex("^\\s*(-{1,3}|[–—,&])\\s*")
  let end = 0
  let position = 0
  while true {
    let found = text.slice(position).match(token)
    if found == none or not looks-like-locator(found.text, labelled) { break }
    // As in Pandoc, only a number can be a locator without a label.
    if end == 0 and not labelled and not found.text.starts-with(regex("\\d")) { break }
    position += found.end
    end = position
    let gap = text.slice(position).match(separator)
    if gap == none { break }
    position += gap.end
  }
  if end == 0 { return none }
  // A final full stop belongs to the sentence, not the locator.
  if text.slice(0, end).ends-with(".") { end -= 1 }
  (value: text.slice(0, end), rest: text.slice(end))
}

/// Parse "p. 33, and passim" style text into label, value and remaining suffix.
#let parse-locator(text, extra: (:)) = {
  let (label, rest) = split-label(text.trim(at: start), extra: extra)
  let taken = take-value(rest, label != none)
  if taken == none { return none }
  (label: if label == none { "page" } else { label }, value: taken.value, rest: taken.rest)
}

#let is-plural(value) = value.contains(regex("[-–—,&]"))

#let shorten(first, last, keep) = {
  if last.len() != first.len() { return last }
  let same = 0
  while same < last.len() - 1 and first.at(same) == last.at(same) { same += 1 }
  last.slice(calc.min(same, calc.max(last.len() - keep, 0)))
}

#let format-range(first, last, format) = {
  if format == none { return last }
  // Expand an abbreviated second number before reformatting it.
  let full = if last.len() < first.len() { first.slice(0, first.len() - last.len()) + last } else { last }
  if int(full) < int(first) { return last }
  if format == "expanded" { return full }
  if format == "minimal" { return shorten(first, full, 1) }
  if format == "minimal-two" { return shorten(first, full, 2) }
  if format.starts-with("chicago") {
    let n = int(first)
    if n < 100 or calc.rem(n, 100) == 0 { return full }
    if calc.rem(n, 100) < 10 { return shorten(first, full, 1) }
    let short = shorten(first, full, 2)
    if format != "chicago-16" and first.len() == 4 and short.len() >= 3 { return full }
    return short
  }
  last
}

/// The CSL `is-numeric` test: numbers, optionally with letters attached, joined
/// by commas, ampersands or ranges.
#let is-numeric(value) = (
  type(value) == str
    and value.match(regex("^\\s*\\p{L}{0,2}\\d+\\p{L}{0,2}(\\s*[-–,&]\\s*\\p{L}{0,2}\\d+\\p{L}{0,2})*\\s*$")) != none
)

/// Apply the style's page-range format to number ranges, and an en dash to
/// every range.
#let format-locator(value, format) = (
  value
    .replace("---", "—")
    .replace("--", "–")
    .replace(
      regex("(^|[^\\p{L}\\p{N}])(\\d+)\\s*[-–]\\s*(\\d+)"),
      m => {
        let (before, first, last) = m.captures
        before + first + "–" + format-range(first, last, format)
      },
    )
    .replace(regex("([\\p{L}\\p{N})])-([\\p{L}\\p{N}(])"), m => m.captures.at(0) + "–" + m.captures.at(1))
)

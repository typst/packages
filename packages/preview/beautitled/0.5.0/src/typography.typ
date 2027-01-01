// Shared typography helpers.

#let colon-space() = context {
  if text.lang == "fr" { [#"\u{00a0}"] } else { [] }
}

// Apply the optional heading face without forcing users to configure one.
// Newer styles use this helper so their display typography can be changed
// independently while legacy renderers keep their exact output.
#let heading-face(cfg, body) = {
  if cfg.at("heading-font", default: none) != none {
    set text(font: cfg.heading-font)
  }
  body
}

#let _number-with(pattern, fallback, ..values) = {
  if pattern == auto {
    fallback
  } else {
    numbering(pattern, ..values.pos())
  }
}

// In the appendix (see beautitled-appendix) chapters are numbered with
// `appendix-numbering` ("A" by default) instead of their usual numbers.
#let _in-appendix(cfg) = cfg.at("appendix", default: false)

// The counting symbols of a numbering pattern, as Typst reads them.
#let _counting-symbols = ("1", "a", "A", "i", "I", "α", "Α", "一", "壹", "あ", "い", "ア", "イ", "א", "가", "ㄱ", "*", "①", "⓵")

// The chapter part of a heading number: the chapter number, or its letter in
// the appendix. Styles that print the chapter inside section numbers (2.3,
// A.3) build that part with this function. Only the pattern's counting
// symbol is used: an appendix numbering "A." gives A.1, not A..1.
#let chapter-tag(ch, cfg) = {
  if not _in-appendix(cfg) { return str(ch) }
  let pattern = cfg.at("appendix-numbering", default: "A")
  if type(pattern) == str {
    let symbol = pattern.clusters().find(c => c in _counting-symbols)
    numbering(if symbol == none { "A" } else { symbol }, ch)
  } else {
    numbering(pattern, ch)
  }
}

// A numbering pattern whose first counting symbol (the chapter's, in a
// pattern such as "1.1") is replaced with the appendix's: "1.1" -> "A.1".
// Left as it is when either side is not a string pattern.
#let _appendix-pattern(pattern, cfg) = {
  let letter = cfg.at("appendix-numbering", default: "A")
  if type(pattern) != str or type(letter) != str { return pattern }
  let symbol = letter.clusters().find(c => c in _counting-symbols)
  if symbol == none { return pattern }
  let clusters = pattern.clusters()
  let i = clusters.position(c => c in _counting-symbols)
  if i == none { return pattern }
  clusters.slice(0, i).join() + symbol + clusters.slice(i + 1).join()
}

// A pattern of a level below the chapter, read with the chapter number first
#let _sub-chapter-pattern(cfg, key) = {
  let pattern = cfg.at(key, default: auto)
  if pattern != auto and _in-appendix(cfg) { _appendix-pattern(pattern, cfg) } else { pattern }
}

#let part-number(num, cfg, fallback: auto) = {
  let fallback = if fallback == auto { numbering("I", num) } else { fallback }
  _number-with(cfg.at("part-numbering", default: auto), fallback, num)
}

#let chapter-number(num, cfg, fallback: auto) = {
  // The appendix numbering replaces the chapter numbering and the style's own
  if _in-appendix(cfg) { return numbering(cfg.at("appendix-numbering", default: "A"), num) }
  let fallback = if fallback == auto { [#num] } else { fallback }
  _number-with(cfg.at("chapter-numbering", default: auto), fallback, num)
}

#let section-number(ch-num, sec-num, cfg, fallback: auto) = {
  let fallback = if fallback == auto {
    if ch-num > 0 { [#chapter-tag(ch-num, cfg).#sec-num] } else { [#sec-num] }
  } else { fallback }
  if ch-num > 0 {
    _number-with(_sub-chapter-pattern(cfg, "section-numbering"), fallback, ch-num, sec-num)
  } else {
    _number-with(cfg.at("section-numbering", default: auto), fallback, sec-num)
  }
}

#let subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: auto) = {
  let fallback = if fallback == auto {
    if ch-num > 0 { [#chapter-tag(ch-num, cfg).#sec-num.#subsec-num] } else { [#sec-num.#subsec-num] }
  } else { fallback }
  if ch-num > 0 {
    _number-with(_sub-chapter-pattern(cfg, "subsection-numbering"), fallback, ch-num, sec-num, subsec-num)
  } else {
    _number-with(cfg.at("subsection-numbering", default: auto), fallback, sec-num, subsec-num)
  }
}

#let subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: auto) = {
  let fallback = if fallback == auto {
    if ch-num > 0 { [#chapter-tag(ch-num, cfg).#sec-num.#subsec-num.#subsubsec-num] } else { [#sec-num.#subsec-num.#subsubsec-num] }
  } else { fallback }
  if ch-num > 0 {
    _number-with(_sub-chapter-pattern(cfg, "subsubsection-numbering"), fallback, ch-num, sec-num, subsec-num, subsubsec-num)
  } else {
    _number-with(cfg.at("subsubsection-numbering", default: auto), fallback, sec-num, subsec-num, subsubsec-num)
  }
}

// Space between a heading number and its title. The config key
// <level>-number-gap overrides it; auto keeps the style's own value.
#let number-gap(cfg, level, default) = {
  let v = cfg.at(level + "-number-gap", default: auto)
  if v == auto { default } else { v }
}

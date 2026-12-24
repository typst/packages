#import "state.typ": sections

#let filled(x) = x not in (none, "")

// Turn a string or simple content into plain text.
// jilid uses it to compare [TEXT] with "text".
#let plain(it) = if type(it) == str { it } else if it == [ ] {
  " "
} else if it.has("text") {
  it.text
} else if it.has("children") {
  it.children.map(plain).sum(default: "")
} else if it.has("body") { plain(it.body) } else { "" }

// Put the label before the value.
// If the value already starts with the label, skip the label and put `sep` after those words.
#let prefixed(label, value, sep: [ ]) = {
  let l = upper(plain(label))
  let v = upper(plain(value))
  if l == "" or (v != l and not v.starts-with(l + " ")) {
    return [#label#sep#value]
  }
  let words = if type(value) == str or value.has("text") {
    plain(value).split(" ")
  } else { () }
  let n = l.split(" ").len()
  if sep == [ ] or words.len() <= n { return value }
  [#words.slice(0, n).join(" ")#sep#words.slice(n).join(" ")]
}

#let h1-title(cfg, body, appendix: false) = {
  let up = if appendix { cfg.appendix.upper } else { cfg.chapter.upper }
  if up { upper(body) } else { body }
}

#let h1-number(cfg, sec, n, supplement: auto) = {
  let style = if sec == sections.main {
    cfg.chapter
  } else if sec == sections.back {
    cfg.appendix
  } else { return none }
  if style.numbering == none { return none }
  let word = if supplement == auto { style.label } else { supplement }
  let num = numbering(style.numbering, n)
  if word in (none, "", []) { [#num] } else { [#word #num] }
}

#let section-style(cfg, level) = if level == 2 { cfg.section } else if (
  level == 3
) {
  cfg.subsection
} else { cfg.subsubsection }

#let counting-symbol = regex("[1aAiIαΑ一壹あいアイא가ㄱ*١۱१১ক①⓵]")

#let heading-number(cfg, sec, nums, pattern: auto, supplement: auto) = {
  if pattern == none { return none }
  if nums.len() == 1 {
    return h1-number(cfg, sec, nums.first(), supplement: supplement)
  }
  if pattern != auto { return numbering(pattern, ..nums) }
  let fmt = section-style(cfg, nums.len()).numbering
  if fmt == none { return none }
  // if a pattern has one counting symbol, omit parent counts to prevent Typst from repeating that symbol.
  // see https://typst.app/docs/reference/model/numbering/#parameters-numbering for counting symbols.
  if type(fmt) == str and fmt.matches(counting-symbol).len() == 1 {
    return numbering(fmt, nums.last())
  }
  numbering(fmt, ..nums)
}

// Write `body` in a text style.
// A style takes any `text` argument, plus `upper` and `underline`.
#let styled(style, body) = {
  if body == none { return none }
  let args = style
  let up = args.remove("upper", default: false)
  let line = args.remove("underline", default: false)
  if up { body = upper(body) }
  if line { body = underline(body) }
  text(..args, body)
}

// Accept only the values in the list.
// Any other value fails.
#let one-of(..values) = (
  check: v => v in values.pos(),
  message: "must be one of " + values.pos().map(repr).join(", "),
)
#let hook = (
  check: v => v == auto or type(v) == function,
  message: "must be auto or a function, e.g. `it => [...]`",
)

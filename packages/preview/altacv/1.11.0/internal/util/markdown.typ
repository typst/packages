// JSON Resume's inline Markdown (1.8.0), as `@jsonresume/utils` reads
// it: `**strong**` or `__strong__`, `*emphasis*` or `_emphasis_` (an
// underscore only at a word's edge, so `snake_case` stays), `` `code` ``
// and `[links](https://…)`, keeping only `http`, `https` and `mailto`
// targets, labelled `<alta-internal-markdown-link>` for the template to
// style. A backslash makes a mark literal. Block syntax stays text.

// Read first, left to right, so no emphasis is read inside them: an
// escaped character, a code span, a link (its label gets its own pass).
#let _literal = regex(
  "\\\\([\\\\`*_\\[\\]()!#])|`([^`]+)`|\\[([^\\]]+)\\]\\(([^)\\s]+)\\)",
)
// Text between `mark`s, starting and ending on a non-space, without
// `char`, the mark's character.
#let _span(mark, char) = (
  mark + "([^" + char + "\\s](?:[^" + char + "]*[^" + char + "\\s])?)" + mark
)
#let _strong = regex(_span("\\*\\*", "*") + "|" + _span("__", "_"))
#let _emphasis = regex(_span("\\*", "*") + "|" + _span("_", "_"))
#let _any-mark = regex("[*_`\\[\\\\]")
#let _word-char = regex("[\\p{L}\\p{N}_]")
#let _safe-url = regex("(?i)^(https?://|mailto:)")

// `text` split at `pattern`'s matches: each match through `on-match`,
// the text between through `on-text`, joined.
#let _split(text, pattern, on-match, on-text) = {
  let matches = text.matches(pattern)
  let starts = matches.map(m => m.start) + (text.len(),)
  let ends = (0,) + matches.map(m => m.end)
  let gaps = ends.zip(starts).map(((a, b)) => on-text(text.slice(a, b)))
  gaps.zip(matches.map(on-match) + (none,)).flatten().join()
}

#let _emphasised(text) = _split(
  text,
  _emphasis,
  m => {
    let (star, under) = m.captures
    // An underscore mark counts only between non-word characters.
    let at-edge = (
      not text.slice(0, m.start).ends-with(_word-char)
        and not text.slice(m.end).starts-with(_word-char)
    )
    if star != none {
      emph(star)
    } else if at-edge {
      emph(under)
    } else {
      m.text
    }
  },
  t => t,
)

#let _marked(text) = _split(
  text,
  _strong,
  m => strong(_emphasised(m.captures.find(c => c != none))),
  _emphasised,
)

// `value`'s inline Markdown as content; a string without any marks, or
// a non-string, as it is.
#let _inline-markdown(value) = {
  if type(value) != str or not value.contains(_any-mark) { return value }
  _split(
    value,
    _literal,
    m => {
      let (escaped, code, label, url) = m.captures
      if escaped != none {
        escaped
      } else if code != none {
        raw(code)
      } else if url.match(_safe-url) != none {
        [#link(url, _marked(label))<alta-internal-markdown-link>]
      } else {
        _marked(label)
      }
    },
    _marked,
  )
}

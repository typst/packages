/// PDF~file utilities.

/// Iterate over~bytes from~offset in~direction and~look for~pattern.
#let find(data, offset, pattern, direction: ttb) = {
  let start = if direction == btt { offset - pattern.len() } else { offset }
  let end = if direction == btt { -1 } else { data.len() - (pattern.len() - 1) }
  let step = if direction == btt { -1 } else { 1 }

  for i in range(start, end, step: step) {
    if data.slice(i, count: pattern.len()) == pattern {
      return (start: i, end: i + pattern.len())
    }
  }
}

/// Find PDF~dictionary type (bytes enclosed in~`<<` and~`>>`) around range.
#let find-dictionary-around(data, start, end) = {
  let open = find(data, start, bytes("<<"), direction: btt)
  if open == none { return none }

  let close = find(data, open.end, bytes(">>"))
  if close == none { return none }

  if close.start < end { return none }

  return (start: open.start, end: close.end)
}

/// Tries to~find the~page count of~the~PDF~document.
#let get-page-count(pdf) = {
  let data = read(pdf, encoding: none)

  // PDF Pages object is described in:
  // Portable Document Format Reference Manual (ISBN 0–201–62628–4) chapter 6.3

  let cursor = 0
  while true {
    // `/Kids` is the least common token that always appears in Pages object.
    let match = find(data, cursor, bytes("/Kids"))
    if match == none { break }
    cursor = match.end

    let dictionary-offsets = find-dictionary-around(data, match.start, match.end)

    // Either not found or `/Kids` was encountered outside of a dictionary.
    if dictionary-offsets == none or dictionary-offsets.end < match.end { continue }

    let dictionary-text = str(data.slice(dictionary-offsets.start, dictionary-offsets.end))

    // Root Pages object has no `/Parent`.
    let parent = dictionary-text.match(regex("/Parent"))
    if parent != none { continue }

    // `/Count` is the page count.
    let count = dictionary-text.match(regex("/Count (\d+)"))
    if count == none { continue }

    let page-count = int(count.captures.at(0))
    return page-count
  }
}

#let valid-tokens(tokens) = (type(tokens) == array and tokens.len() > 0
  and tokens.all(t => type(t) == str and t != "")
)

#let tokenization-data(source, tokens, offsets: auto) = {
  assert(type(source) == str and source != "", message: "nlpict: source must be a nonempty string")
  assert(valid-tokens(tokens), message: "nlpict: tokens must be nonempty strings")
  let characters = source.clusters()
  let spans = ()
  let cursor = 0
  if offsets == auto {
    for token in tokens {
      while cursor < characters.len() and characters.at(cursor).trim() == "" { cursor += 1 }
      let end = cursor + token.clusters().len()
      assert(end <= characters.len() and characters.slice(cursor, end).join() == token,
        message: "nlpict: token does not match source; supply explicit offsets for normalized tokens")
      spans.push((cursor, end))
      cursor = end
    }
  } else {
    assert(type(offsets) == array and offsets.len() == tokens.len(), message: "nlpict: one offset pair per token required")
    spans = offsets
  }
  cursor = 0
  for pair in spans {
    assert(type(pair) == array and pair.len() == 2 and pair.all(x => type(x) == int)
      and pair.at(0) >= cursor and pair.at(0) < pair.at(1) and pair.at(1) <= characters.len(),
      message: "nlpict: offsets must be ordered non-overlapping half-open source ranges")
    assert(characters.slice(cursor, pair.at(0)).all(c => c.trim() == ""),
      message: "nlpict: token offsets leave non-whitespace source uncovered")
    cursor = pair.at(1)
  }
  assert(characters.slice(cursor).all(c => c.trim() == ""), message: "nlpict: token offsets leave non-whitespace source uncovered")
  (characters: characters, offsets: spans, tokens: tokens,
    source-pieces: spans.map(p => characters.slice(..p).join()))
}

#let subword-data(words, pieces) = {
  assert(valid-tokens(words), message: "nlpict: words must be nonempty strings")
  assert(type(pieces) == array and pieces.len() == words.len() and pieces.all(valid-tokens),
    message: "nlpict: provide one nonempty piece array per word")
  let flat = ()
  let owners = ()
  let ranges = ()
  for (i, group) in pieces.enumerate() {
    let start = flat.len()
    flat += group
    owners += (i,) * group.len()
    ranges.push((start, flat.len()))
  }
  (words: words, pieces: pieces, flat-pieces: flat, word-indices: owners, ranges: ranges)
}

#let span(start, end, label, id: none) = {
  assert(type(start) == int and type(end) == int and start >= 0 and start < end,
    message: "nlpict: span must be a nonempty half-open token range")
  assert(type(label) == str and label != "", message: "nlpict: span label must be a nonempty string")
  assert(id == none or (type(id) == str and id != ""), message: "nlpict: span id must be a nonempty string")
  (start: start, end: end, label: label, id: id)
}

#let overlap(a, b) = a.start < b.end and b.start < a.end

#let span-data(tokens, spans, bio: auto) = {
  assert(valid-tokens(tokens), message: "nlpict: tokens must be nonempty strings")
  assert(type(spans) == array, message: "nlpict: spans must be an array")
  assert(bio in (auto, true, false), message: "nlpict: bio must be auto, true, or false")
  let normalized = spans.enumerate().map(((i, s)) => {
    assert(type(s) == dictionary and ("start", "end", "label").all(k => k in s),
      message: "nlpict: spans need start, end, and label fields")
    let validated = span(s.start, s.end, s.label, id: s.at("id", default: none))
    assert(s.end <= tokens.len(), message: "nlpict: span extends beyond tokens")
    (..validated, id: if validated.id == none { str(i) } else { validated.id }, index: i)
  })
  assert(normalized.map(s => s.id).dedup().len() == normalized.len(), message: "nlpict: duplicate span id")
  let flat = true
  for (i, a) in normalized.enumerate() {
    if normalized.slice(i + 1).any(b => overlap(a, b)) { flat = false }
  }
  assert(bio != true or flat, message: "nlpict: overlapping spans cannot be represented by one BIO row")
  let tags = none
  if flat and bio != false {
    tags = ("O",) * tokens.len()
    for s in normalized {
      tags.at(s.start) = "B-" + s.label
      for i in range(s.start + 1, s.end) { tags.at(i) = "I-" + s.label }
    }
  }
  // Short inner spans occupy lower lanes; enclosing spans rise above them.
  let lanes = ()
  let packed = ()
  for s in normalized.sorted(key: s => (s.end - s.start, s.start, s.index)) {
    let lane = 0
    while lane < lanes.len() and lanes.at(lane).any(other => overlap(s, other)) { lane += 1 }
    if lane == lanes.len() { lanes.push(()) }
    lanes.at(lane).push(s)
    packed.push((..s, lane: lane))
  }
  (spans: packed.sorted(key: s => s.index), bio: tags, lanes: lanes.len(), flat: flat)
}

#let bio-tags(tokens, spans) = span-data(tokens, spans, bio: true).bio

#let bio-spans(tags) = {
  assert(type(tags) == array and tags.len() > 0 and tags.all(t => type(t) == str),
    message: "nlpict: BIO tags must be a nonempty string array")
  let result = ()
  let start = none
  let label = none
  for (i, tag) in tags.enumerate() {
    assert(tag == "O" or ((tag.starts-with("B-") or tag.starts-with("I-")) and tag.clusters().len() > 2),
      message: "nlpict: BIO tags must be O, B-label, or I-label")
    let kind = if tag == "O" { none } else { tag.clusters().slice(2).join() }
    if tag.starts-with("I-") {
      assert(start != none and label == kind, message: "nlpict: I-tag must continue the same entity in strict BIO")
    } else {
      if start != none { result.push(span(start, i, label)) }
      start = if tag == "O" { none } else { i }
      label = kind
    }
  }
  if start != none { result.push(span(start, tags.len(), label)) }
  result
}

#let dependency-data(tokens, heads, relations) = {
  assert(valid-tokens(tokens), message: "nlpict: tokens must be nonempty strings")
  let count = tokens.len()
  assert(type(heads) == array and heads.len() == count and heads.all(h => h == none or (type(h) == int and h >= 0 and h < count)),
    message: "nlpict: one valid zero-based head or none per token required")
  assert(valid-tokens(relations) and relations.len() == count, message: "nlpict: one dependency relation per token required")
  assert(heads.filter(h => h == none).len() == 1, message: "nlpict: dependency tree needs exactly one root")
  let root = heads.position(h => h == none)
  for i in range(count) {
    let seen = ()
    let current = i
    while heads.at(current) != none {
      assert(current not in seen, message: "nlpict: dependency heads contain a cycle")
      seen.push(current)
      current = heads.at(current)
    }
  }
  let arcs = heads.enumerate().filter(((i, h)) => h != none).map(((i, h)) =>
    (head: h, dependent: i, label: relations.at(i), left: calc.min(i, h), right: calc.max(i, h)))
  let crossings = ()
  for (i, a) in arcs.enumerate() {
    for b in arcs.slice(i + 1) {
      if ((a.left < b.left and b.left < a.right and a.right < b.right)
        or (b.left < a.left and a.left < b.right and b.right < a.right)) {
        crossings.push((a.dependent, b.dependent))
      }
    }
    // The artificial root edge also matters for projectivity.
    if a.left < root and root < a.right { crossings.push((a.dependent, root)) }
  }
  (root: root, heads: heads, relations: relations, arcs: arcs, crossing-pairs: crossings, projective: crossings.len() == 0)
}

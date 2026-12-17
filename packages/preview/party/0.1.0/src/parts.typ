// The nearest registered theorem owns the active item. Entering a theorem clears
// the item so an inner theorem cannot accidentally acquire an outer part's key.
#let frames = state("party:frames", ((owner: none, item: none),))
#let pop(stack) = stack.slice(0, -1)

#let as-key(key) = {
  assert(type(key) in (label, str), message: "A part key must be a label or a string.")
  label(str(key))
}

// A private function identifies these records even when other metadata contains the same key.
#let key-record(key) = (key-record, key)

/// Give the current item a private key within its enclosing theorem.
#let part-label(key) = metadata(key-record(as-key(key)))

// The link destination belongs to an invisible anchor at the start of the item.
#let anchor(marker) = context {
  let target = (marker: marker, dest: here())
  frames.update(stack => stack + ((owner: stack.last().owner, item: target),))
}

/// Each positional content argument is one item. Only part-label registers a part key.
#let items(..args, numbering: none, start: auto, end-par: true) = context {
  assert(args.named() == (:), message: "Pass each part as a positional content block. Use part-label(key) inside it to name it.")
  let parts = args.pos()
  assert(parts.all(part => type(part) == content), message: "Each part must be a content block.")
  let pattern = if numbering in (none, auto) { enum.numbering } else { numbering }
  let start = if start == auto { enum.start } else { start }
  let reversed = enum.reversed
  let first = if start != auto { start } else if reversed { parts.len() } else { 1 }
  assert(type(first) == int and first >= 0, message: "start must be a nonnegative integer.")
  let markers = range(parts.len()).map(i => {
    let n = if reversed { calc.max(0, first - i) } else { first + i }
    std.numbering(pattern, n)
  })
  let bodies = parts.enumerate().map(((i, body)) => {
    anchor(markers.at(i))
    body
    frames.update(pop)
  })
  if bodies == () { return }
  if target() == "html" {
    // The HTML enum renderer uses browser ordinals. Include our actual markers.
    let rows = bodies.enumerate().map(((i, body)) => html.elem("li", [#(markers.at(i)) #body]))
    let attrs = (start: str(first), style: "list-style: none", role: "list")
    if reversed { attrs.insert("reversed", "") }
    html.elem("ol", attrs: attrs, rows.join())
  } else {
    // Delegate line wrapping and page breaks. The explicit entries own the numbering.
    enum(
      start: first, full: false,
      numbering: n => markers.at(calc.abs(n - first)),
      ..bodies,
    )
    if not end-par { v(par.leading, weak: true) }
  }
}

#let list = items

#let find-item(scope, key, parent-name: none) = {
  let private-key = metadata.where(value: key-record(key))
  let candidates = query(private-key.within(scope))
  let matches = candidates.map(hit => frames.at(hit.location()).last())
    .filter(frame => frame.owner == scope and frame.item != none)
    .dedup(key: frame => frame.item.dest)
  let parent = if parent-name == none { "the enclosing theorem" } else { repr(parent-name) }
  let name = repr(key) + " in " + parent
  assert(matches.len() > 0, message: "Unknown part " + name)
  assert(matches.len() == 1, message: "Ambiguous part " + name)
  matches.first().item
}

#let format-part(parent, marker) = {
  if type(marker) == str and (marker.starts-with("(") or marker.starts-with("[")) {
    [#parent#marker]
  } else {
    [#parent~#marker]
  }
}

#let part-link(target, parent: none, format: format-part, local: false) = {
  let body = if local { target.marker } else {
    // Keep the theorem package's reference text inside the link to the item.
    show link: it => it.body
    format(ref(parent), target.marker)
  }
  link(target.dest, body)
}

/// Link to a part of the current parent, using just its printed marker.
#let part-ref(key) = context {
  let owner = frames.get().last().owner
  assert(owner != none, message: "A local part-ref must be inside a registered parent.")
  part-link(find-item(owner, as-key(key)), local: true)
}

/// Enable @parent[@key] and @parent[local,@key] for the selected parents.
#let rules(parents, body, format: format-part) = {
  let parents = selector(parents)
  show parents: parent => {
    let frame = (owner: parent.location(), item: none)
    frames.update(stack => stack + (frame,))
    parent
    frames.update(pop)
  }
  show ref.where(form: "normal"): r => {
    let child = r.supplement
    if type(child) != content { return r }
    if r.element == none or query(parents.and(r.element.location())) == () {
      return r
    }
    let local = false
    if child.func() == [].func() {
      let pieces = child.children.filter(piece => piece != [ ])
      if pieces.len() == 2 and pieces.first() == [local,] {
        local = true
        child = pieces.last()
      }
    }
    if child.func() != ref or child != ref(child.target) {
      return ref(r.target, form: r.form, supplement: auto) + r.supplement
    }
    let target = find-item(r.element.location(), child.target, parent-name: r.target)
    part-link(target, parent: r.target, format: format, local: local)
  }
  body
}

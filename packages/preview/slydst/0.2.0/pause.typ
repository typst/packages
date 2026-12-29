// Subslides with `pause`, `reveal` and `insert`.
//
// A slide is repeated once per subslide, with what is not shown yet covered,
// such that all subslides have the same layout. Everything is decided when
// the content is built, except the pages of the slides that overflow, which
// are found by measuring.
//
//  1. Markers: the three functions only leave a marker in the content.
//  2. Stream: the content is flattened into a stream of elements, each with
//     the styles that apply to it, and nested back afterwards.
//  3. Subslide: the elements of a slide are transformed for one subslide.
//  4. Slides: the stream is cut into slides, which are repeated.

// -----------------------------------------------------------------------------
// 1. Markers
// -----------------------------------------------------------------------------

#let marker(kind, ..fields) = metadata((slydst: kind, ..fields.named()))

#let pause = marker("pause")
#let reveal(when, body) = marker("reveal", when: when, body: body)
#let insert(when, body) = marker("insert", when: when, body: body)

#let marker-kind(it) = {
  if it.func() == metadata and type(it.value) == dictionary {
    it.value.at("slydst", default: none)
  }
}

// The subslides of `reveal` and `insert`, as (first, last) ranges, where last
// is none for open ranges.
#let ranges(when) = {
  if type(when) == int {
    return ((when, when),)
  }
  if type(when) == array {
    return when.map(ranges).join()
  }
  let invalid = (
    "slydst: invalid subslides " + repr(when) + " in `reveal` or `insert`, expected an " +
    "integer, an array or a string such as \"2\", \"2-\", \"-3\" or \"1, 3-4\""
  )
  if type(when) != str {
    panic(invalid)
  }
  return when.split(",").map(part => {
    let bounds = part.split("-").map(str.trim)
    if bounds.len() > 2 or bounds.all(x => x == "") or bounds.any(x => x != "" and x.match(regex("^\d+$")) == none) {
      panic(invalid)
    }
    let first = if bounds.first() == "" { 1 } else { int(bounds.first()) }
    let last = if bounds.len() == 1 { first } else if bounds.last() != "" { int(bounds.last()) }
    (first, last)
  })
}

#let matches(ranges, index) = ranges.any(((first, last)) => first <= index and (last == none or index <= last))

#let last-subslide(ranges) = calc.max(0, ..ranges.map(((first, last)) => if last == none { first } else { last }))

// -----------------------------------------------------------------------------
// 2. Stream
// -----------------------------------------------------------------------------

#let sequence = [].func()
#let styled = { set text(red); [a] }.func()
#let space = [ ].func()

// What an element holds: its number of pauses, the last subslide given to
// `reveal` and `insert`, whether it holds an `insert`, whether it holds special
// elements (labelled, outlined or footnotes), and its footnotes.
#let scan(it) = {
  let info = (pauses: 0, last: 0, insert: false, special: false, notes: ())
  let kind = marker-kind(it)
  let values = ()
  if kind == "pause" {
    info.pauses = 1
  } else if kind != none {
    info.last = last-subslide(ranges(it.value.when))
    info.insert = kind == "insert"
    values = (it.value.body,)
  } else {
    if it.func() == footnote and type(it.body) == content {
      info.notes.push(it)
    }
    info.special = it.has("label") or it.func() in (heading, figure, footnote)
    values = it.fields().values()
  }
  // (the rows of a matrix are arrays in an array)
  for child in values.map(value => if type(value) == array { value.flatten() } else { (value,) }).join(default: ()) {
    if type(child) == content {
      let other = scan(child)
      info.pauses += other.pauses
      info.last = calc.max(info.last, other.last)
      info.insert = info.insert or other.insert
      info.special = info.special or other.special
      info.notes += other.notes
    }
  }
  return info
}

// The elements that can be rebuilt from their fields, with the names of their
// positional arguments. Markers are only supported inside these.
#let bodied = (
  strong, emph, underline, overline, strike, highlight, smallcaps, sub, super,
  box, block, pad, move, scale, hide, par, quote, footnote, heading, figure,
  figure.caption, math.equation, list.item, grid.cell, table.cell, rect,
  square, circle, ellipse,
)
#let variadic = (
  list, enum, terms, grid, table, stack, grid.header, grid.footer,
  table.header, table.footer,
)
#let others = (
  (align, ("alignment", "body")),
  (place, ("alignment", "body")),
  (link, ("dest", "body")),
  (columns, ("count", "body")),
  (rotate, ("angle", "body")),
  (enum.item, ("number", "body")),
  (terms.item, ("term", "description")),
)
#let positional(func) = {
  if func in bodied {
    return ("body",)
  }
  if func in variadic {
    return ("children",)
  }
  let found = others.find(((other, names)) => other == func)
  if found != none {
    return found.last()
  }
}

#let call(func, fields) = {
  let args = ()
  for name in positional(func) {
    if name == "children" {
      args += fields.remove(name, default: ())
    } else if name in fields {
      args.push(fields.remove(name))
    }
  }
  return func(..fields, ..args)
}

// The elements of a paragraph that only style their content, which can be cut
// in two when the paragraph is cut.
#let wrappers = (strong, emph, underline, overline, strike, highlight, smallcaps, link)

// Flatten content into a stream of items, each with
//  - stack: the levels around it, from the outermost: the styles that apply to
//    it (`styles`) and, in pieces, the wrappers that it is in (`elem`),
//  - key: a string that identifies this stack,
//  - conds: the `reveal` and `insert` that it is in,
//  - info: what it holds (see `scan`).
// A loop is used instead of recursion, since each top-level set rule nests
// the rest of the document one level deeper.
//
// With `pieces`, an item `of` a slide is flattened into the pieces between
// which its paragraph can be cut: words, spaces, and the content of wrappers.
// The identifiers of their levels then start with `pieces`.
#let flatten(body, of: (stack: (), key: "", conds: ()), pieces: none) = {
  let items = ()
  let todo = ((body, of.stack, of.key, of.conds),)
  let count = 0
  while todo.len() > 0 {
    let (it, stack, key, conds) = todo.pop()
    let kind = marker-kind(it)
    let id = if pieces == none { count + 1 } else { pieces + str(count + 1) }
    if it.func() == sequence {
      todo += it.children.rev().map(child => (child, stack, key, conds))
    } else if it.func() == styled {
      count += 1
      todo.push((it.child, stack + ((id: id, styles: it.styles),), key + "/" + str(id), conds))
    } else if kind in ("reveal", "insert") {
      todo.push(([#it.value.body], stack, key, conds + ((kind: kind, when: ranges(it.value.when)),)))
    } else if pieces != none and it.func() in wrappers and not it.has("label") {
      count += 1
      todo.push((it.body, stack + ((id: id, elem: it),), key + "/" + str(id), conds))
    } else if pieces != none and it.func() == text and not it.has("label") {
      for (n, word) in it.text.split(" ").enumerate() {
        for piece in (if n > 0 { [ ] }, if word != "" { [#word] }).filter(x => x != none) {
          items.push((elem: piece, stack: stack, key: key, conds: conds, info: scan(piece)))
        }
      }
    } else {
      items.push((elem: it, stack: stack, key: key, conds: conds, info: scan(it)))
    }
  }
  return items
}

// Put content in a level of a stack.
#let nest(level, body) = {
  if "cover" in level {
    (level.cover)(body)
  } else if "elem" in level {
    call(level.elem.func(), (..level.elem.fields(), body: body))
  } else {
    styled(body, level.styles)
  }
}

// Nest a stream back into content: consecutive items are put together in the
// levels of their stacks that they share.
#let unflatten(items) = {
  let open = ((none, ()),) // the levels being filled, with their children
  let path = () // the identifiers of these levels
  let key = ""
  for item in items {
    if item.key != key {
      let common = 0
      let depth = calc.min(path.len(), item.stack.len())
      while common < depth and path.at(common) == item.stack.at(common).id {
        common += 1
      }
      while path.len() > common {
        let (level, children) = open.pop()
        let _ = path.pop()
        open.last().at(1).push(nest(level, children.join()))
      }
      for level in item.stack.slice(common) {
        open.push((level, ()))
        path.push(level.id)
      }
      key = item.key
    }
    open.last().at(1).push(item.elem)
  }
  while open.len() > 1 {
    let (level, children) = open.pop()
    open.last().at(1).push(nest(level, children.join()))
  }
  return open.first().at(1).join()
}

// The levels that two stacks share.
#let common(a, b) = {
  let n = 0
  while n < calc.min(a.len(), b.len()) and a.at(n).id == b.at(n).id {
    n += 1
  }
  return a.slice(0, n)
}

// -----------------------------------------------------------------------------
// 3. Subslide
// -----------------------------------------------------------------------------

// The elements that only have a meaning directly inside their parent, and
// whose content is covered instead.
#let structural = (
  figure.caption,
  grid.cell, grid.header, grid.footer, grid.hline, grid.vline,
  table.cell, table.header, table.footer, table.hline, table.vline,
)

// The items that Typst gathers into lists, with the function of their list.
#let listed = ((list.item, list), (enum.item, enum), (terms.item, terms))
#let list-of(func) = {
  let found = listed.find(((item, list)) => item == func)
  if found != none {
    found.last()
  }
}

// A list made of some of the items of a list, when it is split. Its numbers
// are aligned as in the whole list. When `continued`, it continues an item of
// the previous page: its marker, number or term is hidden.
#let sublist(func, fields, items, numbers, all-numbers, continued: false) = {
  if func != enum and not continued {
    return func(..fields, ..items)
  }
  if func == terms {
    return context pad(left: terms.indent + terms.hanging-indent, items.map(item => item.description).join(parbreak()))
  }
  if func == list {
    return context {
      // The marker of the items, not of the lists inside them
      let marker = fields.at("marker", default: list.marker)
      let at(depth) = {
        if type(marker) == function { marker(depth) } else if type(marker) == array { marker.at(calc.rem(depth, marker.len())) } else { marker }
      }
      list(..fields + (marker: depth => if depth == 0 { hide(at(0)) } else { at(depth) }), ..items)
    }
  }
  let item(body, number) = enum.item(number, if body.func() == enum.item { body.body } else { body })
  context {
    let width(numbers) = measure(enum(..fields, ..numbers.map(number => enum.item(number)[]))).width
    let lack = width(all-numbers) - width(numbers)
    let align = fields.at("number-align", default: enum.number-align).x
    let share = if align in (start, left) { 0 } else if align == center { 0.5 } else { 1 }
    let pattern = fields.at("numbering", default: enum.numbering)
    enum(..fields + (
      indent: fields.at("indent", default: enum.indent) + share * lack,
      body-indent: fields.at("body-indent", default: enum.body-indent) + (1 - share) * lack,
      numbering: if continued { (..numbers) => hide(numbering(pattern, ..numbers)) } else { pattern },
    ), ..items.zip(numbers).map(x => item(..x)))
  }
}

// The spacing between two parts of a list, as between its items.
#let list-gap(func, fields) = context {
  let spacing = fields.at("spacing", default: func.spacing)
  if spacing == auto {
    spacing = if fields.at("tight", default: true) { par.leading } else { par.spacing }
  }
  v(spacing, weak: true)
}

// A transformation has a context `ctx` made of
//  - index: the subslide,
//  - repeated: whether the slide was already shown at a previous subslide,
//  - mode: "show" to cover what is not shown yet, "hide" to cover everything,
//    or "strip" to only remove the markers, inside what is already covered,
//  - cover: the function that covers content,
//  - pages: for a slide that overflows, the page of each item, of which only
//    those from `first-page` to `last-page` are kept (none otherwise),
// and a state `st` made of the number of pauses so far and of the labels
// already attached at a previous subslide.

// A pause between the children of an element, which Typst wraps in a cell or
// an item when it is given as a child.
#let is-pause(it) = type(it) == content and (marker-kind(it) == "pause" or (
  it.func() in (table.cell, grid.cell, list.item, enum.item) and it.fields().len() == 1 and marker-kind(it.body) == "pause"
))

// Rebuild an element from its fields, with its content transformed.
#let rebuild(it, info, ctx, st, walk) = {
  let func = it.func()
  if positional(func) == none {
    if info.pauses > 0 or info.last > 0 {
      panic(
        "slydst: `pause`, `reveal` and `insert` cannot be used inside `" + repr(func) + "`. " +
        "They can be used directly in a slide and inside common elements (blocks, lists, tables, figures, etc.). " +
        "Try to put the whole `" + repr(func) + "` in `reveal` or `insert` instead."
      )
    }
    return (it, st)
  }
  let fields = it.fields()
  let label = fields.remove("label", default: none)
  let result = none

  if func in (list, enum, terms) and ctx.mode == "show" {
    // A list is split into runs of shown and covered items
    let runs = ()
    let number = fields.at("start", default: auto)
    number = if type(number) == int { number } else { 1 }
    for child in fields.remove("children", default: ()) {
      if is-pause(child) {
        st.pauses += 1
        continue
      }
      let shown = st.pauses < ctx.index
      (child, st) = walk(child, (..ctx, mode: if shown { "show" } else { "strip" }), st)
      if func == enum and child.func() == enum.item and type(child.at("number", default: none)) == int {
        number = child.number
      }
      if runs.len() == 0 or runs.last().shown != shown {
        runs.push((shown: shown, items: (), numbers: ()))
      }
      runs.last().items.push(child)
      runs.last().numbers.push(number)
      number += 1
    }
    if runs.all(run => run.shown) {
      result = func(..fields, ..runs.map(run => run.items).join())
    } else {
      let numbers = runs.map(run => run.numbers).join()
      let parts = runs.map(run => {
        let part = sublist(func, fields, run.items, run.numbers, numbers)
        if run.shown { part } else { (ctx.cover)(part) }
      })
      return (parts.join(list-gap(func, fields)), st)
    }
  } else {
    // The content is in the fields, or in arrays in the fields
    for (name, value) in fields {
      if type(value) == content {
        (value, st) = walk(value, ctx, st)
      } else if type(value) == array {
        let children = ()
        for child in value {
          if is-pause(child) {
            st.pauses += 1
            continue
          }
          if type(child) == content {
            (child, st) = walk(child, ctx, st)
          }
          children.push(child)
        }
        value = children
      }
      fields.insert(name, value)
    }
    if ctx.repeated and func in (heading, figure) {
      fields.insert("outlined", false)
    }
    if ctx.mode == "hide" and ctx.cover == hide and func in (grid.cell, table.cell) {
      // The fill of a cell is drawn by its table, and is hidden here
      let _ = fields.remove("fill", default: none)
    }
    result = call(func, fields)
    if ctx.mode == "strip" and func == footnote and type(fields.body) == content {
      // Its note is covered by `cover-notes`
      return ([#result<slydst-covered>], st)
    }
  }

  // A label is attached the first time that its element is shown
  if label != none and ctx.mode == "show" and str(label) not in st.labels {
    st.labels.insert(str(label), true)
    result = [#result#label]
  }
  return (result, st)
}

// The lists that Typst will make from a stream: consecutive items of the same
// kind, which are tight if not separated by paragraph breaks, and are in the
// levels that their items share. Returns these lists and, for each item of the
// stream, its list and number in this list. The parts of an item (see
// `parts`) share its number.
#let find-lists(items) = {
  let lists = ()
  let memberships = ()
  let current = none
  let broken = false
  let number = 1
  for item in items {
    let func = item.elem.func()
    let membership = none
    if func == parbreak {
      broken = true
    } else if func != space and func != metadata {
      let kind = list-of(func)
      if kind == none {
        current = none
      } else {
        let part = item.at("part", default: none)
        if current == none or lists.at(current).func != kind {
          lists.push((func: kind, fields: (tight: true), split: false, numbers: (), page: none, stack: item.stack))
          current = lists.len() - 1
          number = 1
        } else if broken {
          lists.at(current).fields.tight = false
        } else if part != none and not part.first {
          number -= 1
        }
        if func == enum.item and type(item.elem.at("number", default: none)) == int {
          number = item.elem.number
        }
        lists.at(current).numbers.push(number)
        lists.at(current).stack = common(lists.at(current).stack, item.stack)
        membership = (list: current, number: number)
        number += 1
      }
      broken = false
    }
    memberships.push(membership)
  }
  return (lists, memberships)
}

// Transform the items of a stream into entries (to `assemble`): the markers
// are removed, what is not shown is covered and the elements are rebuilt.
#let resolve(items, ctx, st, walk) = {
  let (lists, memberships) = find-lists(items)
  let entries = ()
  for (index, (item, membership)) in items.zip(memberships).enumerate() {
    let (elem, info, conds) = (item.elem, item.info, item.conds)
    if marker-kind(elem) == "pause" {
      st.pauses += 1
      continue
    }
    if not conds.all(c => c.kind != "insert" or matches(c.when, ctx.index)) {
      st.pauses += info.pauses
      continue
    }
    let page = if ctx.pages == none { 0 } else { ctx.pages.at(index) }
    if ctx.pages != none and (page < ctx.first-page or page > ctx.last-page) {
      st.pauses += info.pauses
      if membership != none {
        // What remains of the list keeps its spacing and numbers
        lists.at(membership.list).split = true
      }
      continue
    }
    let shown = ctx.mode == "strip" or (
      ctx.mode == "show" and st.pauses < ctx.index and conds.all(c => c.kind != "reveal" or matches(c.when, ctx.index))
    )
    let covered = not shown and elem.func() not in structural
    let mode = if shown { ctx.mode } else if covered { "strip" } else { "hide" }
    if info.pauses > 0 or info.last > 0 or info.special or mode == "hide" {
      (elem, st) = rebuild(elem, info, (..ctx, mode: mode, pages: none), st, walk)
    }
    if membership != none {
      // A list is split when it is partially covered or on several pages
      let list = lists.at(membership.list)
      lists.at(membership.list).split = list.split or not shown or (list.page != none and list.page != page)
      lists.at(membership.list).page = page
    }
    entries.push((
      index: index,
      elem: elem,
      stack: item.stack + if covered { ((id: "cover", cover: ctx.cover),) } else { () },
      key: item.key + if covered { "/cover" } else { "" },
      shown: shown,
      membership: membership,
      page: page,
      part: item.at("part", default: none),
    ))
  }
  return (entries, lists, st)
}

// The elements that are known to start a block, and those that are known to
// be in a paragraph (the entries of a stream can be the pieces of a paragraph).
#let blocks = (
  parbreak, pagebreak, colbreak, v, list.item, enum.item, terms.item, list,
  enum, terms, block, figure, heading, table, grid, stack, pad, align,
  columns, place, rect, square, circle, ellipse, outline, bibliography,
)
#let inlines = (
  text, strong, emph, underline, overline, strike, highlight, smallcaps, sub,
  super, link, box, h, footnote, ref, cite, smartquote, math.equation, raw,
)
#let is-block(it) = it.func() in blocks or (it.func() in (math.equation, raw, quote) and it.at("block", default: false))

// Where a paragraph can be cut: for each item, whether it is a word after a
// space, after an element that is known to be in a paragraph.
#let paragraph-cuts(items) = {
  let cuts = ()
  let inside = false
  let spaced = false
  for item in items {
    let func = item.elem.func()
    cuts.push(inside and spaced and func == text)
    if func == space {
      spaced = true
    } else {
      inside = func in inlines and not is-block(item.elem)
      spaced = false
    }
  }
  return cuts
}

// The end of the first part of a paragraph that is cut, justified as its other
// lines.
#let paragraph-end = context linebreak(justify: par.justify)

// The start of a page of a slide, given its index (see `rewind`). Typst lays
// out the notes of a page with the styles shared by the blocks of the page:
// this mark, at the outer level, makes these the styles of the slide, with
// which the notes are measured.
#let page-mark(page) = [#v(0pt, weak: true)#metadata(page)<slydst-page>]

#let body-name(it) = if it.func() == terms.item { "description" } else { "body" }

// Add content to a list item, to join two of its parts (see `parts`).
#let join-item(it, body) = {
  let fields = it.fields()
  fields.insert(body-name(it), fields.at(body-name(it)) + body)
  return call(it.func(), fields)
}

// A table or grid in rows, to cut it between them: its children before, in
// and after its body rows (the header and footer, repeated on each page, and
// its lines), and the pauses after each row. None when its cells are not
// simply placed one after another.
#let table-rows(it) = {
  let kind = if it.func() == table { table } else { grid }
  let columns = it.at("columns", default: auto)
  let count = if type(columns) == int { columns } else if type(columns) == array { columns.len() } else { 1 }
  if (it.at("rows", default: auto), it.at("row-gutter", default: auto)).any(x => type(x) == array and x.len() > 1) {
    return none
  }
  let rows = (head: (), body: (), tail: (), lines: (), header: 0, repeat: (true, true))
  let row = ()
  let width = 0
  let span(cells) = cells.map(cell => if cell.func() == kind.cell { cell.at("colspan", default: 1) } else { 1 }).sum(default: 0)
  for child in it.children {
    let func = child.func()
    let placed = child.at("x", default: auto) != auto or child.at("y", default: auto) != auto
    if func == kind.header and rows.body.len() == 0 and width == 0 {
      rows.head.push(child)
      rows.header += calc.ceil(span(child.children.filter(cell => cell.func() not in (kind.hline, kind.vline))) / count)
      rows.repeat.at(0) = child.at("repeat", default: true)
    } else if func == kind.footer {
      rows.tail.push(child)
      rows.repeat.at(1) = child.at("repeat", default: true)
    } else if rows.tail.len() > 0 or placed or child.at("rowspan", default: 1) > 1 {
      return none
    } else if func == kind.vline {
      rows.lines.push(child)
    } else if func == kind.hline and rows.body.len() == 0 and width == 0 {
      // Lines before the first row go with the header
      rows.head.push(child)
    } else if is-pause(child) and width == 0 {
      if rows.body.len() == 0 {
        return none
      }
      rows.body.last().pauses += 1
    } else {
      row.push(child)
      width += if func == kind.hline or is-pause(child) { 0 } else { span((child,)) }
      if width >= count {
        rows.body.push((children: row, pauses: 0))
        row = ()
        width = 0
      }
    }
  }
  if width > 0 {
    rows.body.push((children: row, pauses: 0))
  } else if rows.body.len() == 0 {
    return none
  } else {
    rows.tail = row + rows.tail
  }
  return rows
}

// The rows of a table from `first` to `last` (excluded), as Typst shows them
// on a page, with the pauses between them unless when measuring. The functions
// of rows receive the position of a row in the whole table.
#let cut-table(it, rows, range, pauses: true) = {
  let (first, last) = range
  let header = if first == 0 or rows.repeat.first() { rows.header } else { 0 }
  let count = last - first
  let position(y) = {
    if y < header { y } else if y < header + count { y - header + rows.header + first } else { y - header - count + rows.header + rows.body.len() }
  }
  let fields = it.fields()
  for name in ("fill", "stroke", "align", "inset").filter(name => type(fields.at(name, default: none)) == function) {
    let function = fields.at(name)
    fields.insert(name, (x, y) => function(x, position(y)))
  }
  let children = rows.lines + if header > 0 or first == 0 { rows.head }
  for (n, row) in rows.body.slice(first, last).enumerate() {
    children += row.children + if pauses and n < count - 1 { (pause,) * row.pauses }
  }
  children += if last == rows.body.len() or rows.repeat.last() { rows.tail }
  return call(it.func(), fields + (children: children))
}

// Join a part of an item with the next parts on its page, given what they add:
// the content of a list item, or the rows of a table.
#let join(item, rest, pauses: true) = {
  if "table" in item.part {
    return cut-table(item.part.table.it, item.part.table.rows, (item.part.range.first(), rest.last().range.last()), pauses: pauses)
  }
  return join-item(item.elem, rest.join())
}

// Assemble entries into a stream. A list that is split is made of several
// lists: one per run of consecutive items of the list on the same page, all
// shown or all covered with the same styles. The spaces after a run are kept
// apart until the run is over. A page break is added where the page changes.
#let assemble(entries, lists) = {
  // The parts of an item on the same page are joined (only when measuring).
  // Without its first part, an item is `continued`.
  let joined = ()
  let rest = () // for each joined entry, the bodies of its other parts
  for entry in entries {
    let last = joined.at(-1, default: (part: none))
    if entry.part != none and last.part != none and entry.part.id == last.part.id and entry.page == last.page {
      if "table" in entry.part {
        rest.last().push(entry.part)
      } else {
        let body = entry.elem.at(body-name(entry.elem))
        rest.last().push(if entry.shown == last.shown { body } else { hide(body) })
      }
    } else {
      joined.push((..entry, continued: entry.part != none and not entry.part.first))
      rest.push(())
    }
  }
  joined = joined.zip(rest).map(((entry, rest)) => {
    if rest.len() > 0 {
      entry.elem = join(entry, rest, pauses: false)
    }
    entry
  })

  // As when Typst groups the items of a list, the parts of a list are in the
  // levels of the list, and the other levels of an item are around its content
  joined = joined.map(entry => {
    if entry.membership == none or not lists.at(entry.membership.list).split {
      return entry
    }
    let outer = lists.at(entry.membership.list).stack
    let inner = entry.stack.filter(level => "cover" not in level).slice(outer.len())
    if inner.len() == 0 {
      return entry
    }
    let fields = entry.elem.fields()
    for name in ("term", body-name(entry.elem)).filter(name => name in fields) {
      fields.insert(name, inner.rev().fold(fields.at(name), (body, level) => nest(level, body)))
    }
    let stack = outer + entry.stack.filter(level => "cover" in level)
    (..entry, elem: call(entry.elem.func(), fields), stack: stack, key: stack.map(level => "/" + str(level.id)).join(default: ""))
  })

  let result = ()
  let run = none
  let spaces = ()
  for entry in joined + (none,) {
    let list = if entry != none and entry.membership != none { lists.at(entry.membership.list) }
    let split = list != none and list.split
    if run != none {
      let same = split and entry.membership.list == run.membership.list
      let alike = same and entry.shown == run.shown and entry.key == run.key and entry.page == run.page
      if alike and not entry.continued and not run.continued {
        run.items.push(entry.elem)
        run.numbers.push(entry.membership.number)
        spaces = ()
        continue
      }
      if not split and entry != none and entry.elem.func() in (space, parbreak) {
        spaces.push(entry)
        continue
      }
      let whole = lists.at(run.membership.list)
      result.push((
        ..run,
        elem: sublist(whole.func, whole.fields, run.items, run.numbers, whole.numbers, continued: run.continued),
      ))
      result += if same { ((..entry, elem: list-gap(whole.func, whole.fields)),) } else { spaces }
      run = none
      spaces = ()
    }
    if split {
      run = (..entry, items: (entry.elem,), numbers: (entry.membership.number,))
    } else if entry != none {
      result.push(entry)
    }
  }

  let paged = ()
  for (n, item) in result.enumerate() {
    if n > 0 and item.page > result.at(n - 1).page {
      paged.push((elem: pagebreak(weak: true), stack: (), key: "", page: item.page))
      paged.push((elem: page-mark(item.page), stack: (), key: "", page: item.page))
    }
    paged.push(item)
  }
  return paged
}

// Transform content.
#let walk(body, ctx, st) = {
  let (entries, lists, st) = resolve(flatten(body), ctx, st, walk)
  let result = unflatten(assemble(entries, lists))
  return (if result == none { [] } else { result }, st)
}

// -----------------------------------------------------------------------------
// 4. Slides
// -----------------------------------------------------------------------------

// Go back to the beginning of some pages of a slide, to show them again: the
// page counter by their number of pages, and the other counters by what they
// increased on them, page by page, from the last time that each was shown
// (from its mark to the next mark or end). The updates are relative, and to
// values read within a subslide: an update to a value read across subslides
// would only converge one subslide at a time.
#let rewind(pages, counters) = context {
  let marks = query(selector(<slydst-page>).or(<slydst-end>).before(here()))
  let shown = pages.map(index => {
    let n = marks.rev().position(it => it.label == <slydst-page> and it.value == index)
    if n != none and n > 0 {
      (marks.at(-1 - n).location(), marks.at(-n).location(), marks.at(-n).label == <slydst-end>)
    }
  })
  if shown.contains(none) {
    counter(page).update(n => n - pages.len())
    [#metadata(pages.len())<slydst-repeat>]
    return
  }
  let count = shown.map(((start, next, end)) => next.page() - start.page() + int(end)).sum()
  counter(page).update(n => n - count)
  [#metadata(count)<slydst-repeat>]
  let figures = shown.map(((start, next, _)) => query(selector(figure).after(start).before(next))).join()
  for c in (counter(heading), counter(math.equation), counter(footnote), ..counters, ..figures.map(it => it.counter)).dedup() {
    let steps = shown.rev().map(((start, next, _)) => (c.at(start), c.at(next)))
    c.update((..levels) => {
      let levels = levels.pos()
      for (before, after) in steps {
        levels = range(after.len()).map(n => levels.at(n, default: 0) + before.at(n, default: 0) - after.at(n))
        // A level that did not exist before (a first subheading) is removed
        while levels.len() > 1 and levels.last() == 0 {
          let _ = levels.pop()
        }
      }
      levels
    })
  }
}

// The number of the current page, in its header, where the page counter does
// not include the update made by `rewind` on the page yet.
#let page-number() = {
  let repeat = query(selector(<slydst-repeat>).after(here())).at(0, default: none)
  let rewound = if repeat != none and repeat.location().page() == here().page() { repeat.value } else { 0 }
  return counter(page).get().first() - rewound
}

// The size available for content on the current page.
#let page-size() = {
  let margin = page.margin
  let size(length, sides) = {
    if length == auto {
      return auto
    }
    for side in sides {
      let side = if type(margin) == dictionary { margin.at(side, default: auto) } else { margin }
      if side == auto {
        length -= 2.5 / 21 * calc.min(page.width, page.height)
      } else {
        let side = side + 0% + 0pt
        length -= side.length.to-absolute() + side.ratio * length
      }
    }
    return length
  }
  return (width: size(page.width, ("left", "right")), height: size(page.height, ("top", "bottom")))
}

#let notes-of(items) = items.map(item => item.info.notes).join(default: ())

// The height of the notes of some footnotes, as Typst lays them out with the
// styles of the slide (see `page-mark`).
#let notes-height(notes, width) = {
  if notes.len() == 0 {
    return 0pt
  }
  let entry(note) = {
    set text(0.85em)
    set par(leading: 0.5em)
    h(footnote.entry.indent) + super[1] + note.body
  }
  let heights = notes.map(note => footnote.entry.gap.to-absolute() + measure(width: width, entry(note)).height)
  return footnote.entry.clearance.to-absolute() + heights.sum()
}

// Typst does not accept content that is even slightly too high, so rounding
// errors are tolerated below the available height.
#let fits(height, size) = height <= size.height - 0.01pt

// Cut a list item of a slide into parts, between the blocks of its body and
// between the words of its paragraphs, such that a page can be broken there.
// A part that starts with a word continues the paragraph of the previous part
// (`word`). A pause at the end of a part is put after it in the slide.
#let parts(item, id, width) = {
  let it = item.elem
  if it.has("label") or item.info.last > 0 {
    return (item,)
  }
  if it.func() in (table, grid) {
    // A table is cut between its rows, with the pauses between them
    let rows = table-rows(it)
    if rows == none or rows.body.len() < 2 {
      return (item,)
    }
    return rows.body.enumerate().map(((n, row)) => {
      let elem = cut-table(it, rows, (n, n + 1))
      let part = (id: id, first: n == 0, word: false, table: (it: it, rows: rows), range: (n, n + 1))
      ((..item, elem: elem, info: scan(elem), part: part),) + ((..item, elem: pause, info: scan(pause)),) * row.pauses
    }).join()
  }
  if list-of(it.func()) == none {
    return (item,)
  }
  // Its words are only cut when it has enough lines (see `paginate`)
  let lines = 2 + int(text.costs.orphan > 0%) + int(text.costs.widow > 0%)
  let words = measure(width: width, it).height >= measure(width: width, (([x],) * lines).join(linebreak())).height - 0.01pt
  let pieces = flatten(it.at(body-name(it)), pieces: if words { "part" + str(id) + "." })
  // The lists inside keep their numbers when they are cut
  pieces = pieces.zip(find-lists(pieces).at(1)).map(((piece, membership)) => {
    if piece.elem.func() == enum.item and not piece.elem.has("label") {
      piece.elem = enum.item(membership.number, piece.elem.body)
    }
    piece
  })
  // A part ends before or after a block, or before a word, and has more than
  // spaces and pauses
  let paused(piece) = marker-kind(piece.elem) == "pause"
  let empty(piece) = piece.elem.func() in (space, parbreak) or paused(piece)
  let cuts = if words { paragraph-cuts(pieces) } else { (false,) * pieces.len() }
  let groups = ((),)
  let words = (false,) // whether each part starts with a word
  for (n, piece) in pieces.enumerate() {
    let boundary = n > 0 and (is-block(piece.elem) or is-block(pieces.at(n - 1).elem))
    if (boundary or cuts.at(n)) and not empty(piece) and not groups.last().all(empty) {
      groups.push(())
      words.push(not boundary)
    }
    groups.last().push(piece)
  }
  if groups.len() == 1 {
    return (item,)
  }
  let result = ()
  for (n, group) in groups.enumerate() {
    let end = group.len()
    if n < groups.len() - 1 {
      // What follows the last pause at the end of the part stays in it
      while end > 0 and empty(group.at(end - 1)) {
        end -= 1
      }
      let pause = group.slice(end).position(paused)
      end = if pause == none { group.len() } else { end + pause }
    }
    let elem = call(it.func(), it.fields() + ((body-name(it)): [#unflatten(group.slice(0, end))]))
    result.push((..item, elem: elem, info: scan(elem), part: (id: id, first: n == 0, word: words.at(n))))
    result += group.slice(end).filter(paused).map(piece => (..item, elem: piece.elem, info: piece.info))
  }
  return result
}

// Join back the parts of the items of a slide that are on the same page, with
// the pauses between them, such that what is covered in an item is handled as
// in any element. The first part of a paragraph that is cut at the end of a
// page is closed by a line break, as when it was measured.
#let join-parts(slide, pages) = {
  let joined = ()
  let joined-pages = ()
  let rest = () // for each joined item, what is added to its body
  let pauses = () // since the last part
  let cuts = paragraph-cuts(slide)
  let previous = none // the last item with a page
  for (n, (item, page)) in slide.zip(pages).enumerate() {
    let last = joined.at(-1, default: (:))
    if "part" in last and marker-kind(item.elem) == "pause" {
      pauses.push(item)
      continue
    }
    if cuts.at(n) and page != none and previous != none and page > previous.page {
      joined.push((..previous.item, elem: paragraph-end, info: scan(paragraph-end)))
      joined-pages.push(previous.page)
      rest.push(())
    }
    if page != none {
      previous = (item: item, page: page)
    }
    let same = "part" in item and "part" in last and item.part.id == last.part.id
    if same and page == joined-pages.last() {
      rest.last() += if "table" in item.part { (item.part,) } else {
        pauses.map(item => item.elem) + (item.elem.at(body-name(item.elem)),)
      }
    } else {
      if same and item.part.word {
        rest.last().push(paragraph-end)
      }
      joined += pauses + (item,)
      joined-pages += (none,) * pauses.len() + (page,)
      rest += ((),) * (pauses.len() + 1)
    }
    pauses = ()
  }
  joined = joined.zip(rest).map(((item, rest)) => {
    if rest.len() == 0 {
      return item
    }
    let elem = join(item, rest)
    (..item, elem: elem, info: scan(elem))
  })
  return (joined + pauses, joined-pages + (none,) * pauses.len())
}

// The page of each entry of a slide, found by measuring: a page takes as many
// of the next entries as fit on it, with their notes. A page starts before a
// block or in a paragraph. As in Typst, a paragraph is not cut after its first
// line (an orphan) or before its last one (a widow), unless they cost 0%.
#let paginate(slide, entries, lists, size) = {
  let lists = lists.map(list => (..list, split: true))
  let count = entries.len()
  // A paragraph is cut before a word, at the top level or in a list item
  let words = entries.map(entry => entry.part != none and entry.part.word)
  let cuts = paragraph-cuts(entries).zip(words).map(((cut, word)) => cut or word)
  // The height of some entries, with the end of a paragraph that is cut, as
  // added by `join-parts`
  let height(first, last) = {
    let entries = entries.slice(first, last)
    if last < count and words.at(last) {
      entries.last().elem = join-item(entries.last().elem, paragraph-end)
    } else if last < count and cuts.at(last) {
      entries.push((..entries.last(), elem: paragraph-end, part: none, membership: none))
    }
    return measure(width: size.width, [#unflatten(assemble(entries, lists))]).height
  }
  let fit(first, last) = {
    let notes = notes-of(entries.slice(first, last).map(entry => slide.at(entry.index)))
    fits(height(first, last) + notes-height(notes, size.width), size)
  }
  let blocked = entries.map(entry => is-block(entry.elem))
  let breaks = range(1, count).filter(n => blocked.at(n - 1) or blocked.at(n) or cuts.at(n)) + (count,)
  // Whether an entry is in the same paragraph as the previous one
  let continues(n) = words.at(n) or not (blocked.at(n - 1) or blocked.at(n))

  let pages = ()
  let first = 0
  let next = 0 // the first break after the beginning of the page
  while first < count {
    // A page has more than spacing, even when what follows does not fit
    while next < breaks.len() - 1 and entries.slice(first, breaks.at(next)).all(
      entry => entry.elem.func() in (space, parbreak, metadata, v),
    ) {
      next += 1
    }
    // The end of the page, by bisection (at least the next break)
    let (low, high) = (next, breaks.len() - 1)
    while low < high {
      let middle = calc.div-euclid(low + high + 1, 2)
      if fit(first, breaks.at(middle)) {
        low = middle
      } else {
        high = middle - 1
      }
    }
    let end = breaks.at(low)
    if end < count and cuts.at(end) {
      // The paragraph that is cut, from `start` (or the top of the page)
      let start = end
      while start > first and continues(start) {
        start -= 1
      }
      let stop = end
      while stop < count and continues(stop) {
        stop += 1
      }
      let line = height(end, end + 1) + 0.01pt
      let found = low
      if text.costs.widow > 0% and height(end, stop) <= line {
        // A single line would remain: the line before goes with it
        let whole = height(start, end)
        while low > next and height(start, breaks.at(low)) > whole - 0.01pt {
          low -= 1
        }
      }
      if text.costs.orphan > 0% and height(start, breaks.at(low)) <= line {
        // A single line would be left: the paragraph is not cut, if it can
        low = if start > first { breaks.position(n => n == start) } else { found }
      }
      end = breaks.at(low)
    }
    pages += (pages.at(-1, default: -1) + 1,) * (end - first)
    first = end
    next = low + 1
  }
  return pages
}

// The pages changed by each subslide, given the page of each entry: from the
// first page where it reveals or covers something (what follows the previous
// pause or what `reveal` changes) to the page of what precedes its own pause.
#let changed-pages(slide, entries, pages, total) = {
  let page-of = (none,) * slide.len()
  for (entry, page) in entries.zip(pages) {
    if entry.elem.func() not in (space, parbreak) {
      page-of.at(entry.index) = page
    }
  }
  let before = () // the page of what precedes each pause
  let after = () // the page of what follows each pause
  let revealed = (calc.inf,) * (total + 1) // the first page that `reveal` changes
  let current = 0
  for (item, page) in slide.zip(page-of) {
    if page != none {
      after += (page,) * (before.len() - after.len())
      current = page
      // `reveal` changes an item where its subslides start or end, or at any
      // subslide up to the last one given inside the item
      let changes = range(2, item.info.last + 2)
      for (first, last) in item.conds.filter(c => c.kind == "reveal").map(c => c.when).join(default: ()) {
        changes += (first, if last == none { first } else { last + 1 })
      }
      for index in changes.filter(index => before.len() < index and index <= total) {
        revealed.at(index) = calc.min(revealed.at(index), page)
      }
    }
    before += (current,) * item.info.pauses
    if page != none {
      after += (page,) * (before.len() - after.len())
    }
  }
  let last = pages.at(-1, default: 0)
  after += (last,) * (before.len() - after.len())
  return range(1, total + 1).map(index => {
    let last = if index <= before.len() { before.at(index - 1) } else { last }
    let first = if index == 1 or after.len() == 0 { 0 } else { after.at(calc.min(index - 1, after.len()) - 1) }
    (first: calc.min(first, last, revealed.at(index)), last: last)
  })
}

// The first page on which two layouts, the items with their pages, differ.
#let first-difference(a, b) = {
  let (a, b) = (a, b).map(layout => layout.map(((index, page)) => (str(index), page)).to-dict())
  let pages = (a.pairs().filter(((key, page)) => b.at(key, default: none) != page)
    + b.pairs().filter(((key, page)) => a.at(key, default: none) != page)).map(pair => pair.last())
  return calc.min(calc.inf, ..pages)
}

// Replace a slide by its subslides, or by its last one without `subslides`.
//
// A slide that overflows continues on other pages. A subslide is then only
// made of the pages that it changes, or of all its pages when its content
// varies. The pages are broken where found by `paginate`, such that a page is
// the same each time that it is repeated.
#let repeat-slide(slide, subslides, counters, cover) = {
  let pauses = slide.map(item => item.info.pauses).sum(default: 0)
  let last = calc.max(0, ..slide.map(item => calc.max(item.info.last, ..item.conds.map(c => last-subslide(c.when)))))
  if pauses == 0 and last == 0 {
    return slide
  }
  let total = calc.max(pauses + 1, last)
  let ctx = (index: total, mode: "show", repeated: false, cover: cover, pages: none)
  let st = (pauses: 0, labels: (:))
  let indices = if subslides { range(1, total + 1) } else { (total,) }

  // The levels shared by all the items stay around the subslides
  let stack = slide.map(item => item.stack).reduce(common)
  let key = stack.map(level => "/" + str(level.id)).join(default: "")
  let slide = slide.map(item => (..item, stack: item.stack.slice(stack.len())))

  let subslide(slide, index, labels, ..pages) = {
    let ctx = (..ctx, index: index, repeated: index > indices.first(), ..pages.named())
    let (entries, lists, st) = resolve(slide, ctx, (..st, labels: labels), walk)
    let items = assemble(entries, lists)
    return (unflatten(items), st.labels)
  }
  // The slide with its paragraphs in pieces and its list items in parts
  let pieces(width) = slide.enumerate().map(((n, item)) => {
    if item.elem.func() == text or item.elem.func() in wrappers {
      flatten(item.elem, of: item, pieces: "piece" + str(n) + ".")
    } else {
      parts(item, n, width)
    }
  }).join()
  // Whether the content of the subslides varies, and what is in a subslide
  let varies = slide.any(item => item.info.insert or item.conds.any(c => c.kind == "insert"))
  let present(index) = slide.filter(item => item.conds.all(c => c.kind != "insert" or matches(c.when, index)))

  // The usual case, a slide that fits, is prepared out of `context`, which is
  // evaluated each time that the document is laid out.
  let usual = ()
  let labels = (:)
  for index in indices {
    let (body, new) = subslide(slide, index, labels)
    labels = new
    usual.push(body)
  }

  let body = context {
    let size = page-size()
    let overflows = size.height != auto and (if varies { indices } else { (total,) }).any(index => {
      let notes = notes-height(notes-of(present(index)), size.width)
      not fits(measure(width: size.width, usual.at(index - indices.first())).height + notes, size)
    })
    // The slide with the page of each of its items, and the pages shown by
    // each subslide. When the content varies, a subslide also shows the pages
    // from the first one whose items differ from the previous subslide.
    let plans = ()
    if overflows {
      let plan(index) = {
        let slide = pieces(size.width)
        let (entries, lists, _) = resolve(slide, (..ctx, index: index), st, walk)
        let entry-pages = paginate(slide, entries, lists, size)
        let pages = (none,) * slide.len()
        for (entry, page) in entries.zip(entry-pages) {
          pages.at(entry.index) = page
        }
        let changed = changed-pages(slide, entries, entry-pages, total)
        let layout = entries.map(entry => entry.index).zip(entry-pages)
        let (slide, pages) = join-parts(slide, pages)
        (slide: slide, pages: pages, changed: changed, layout: layout)
      }
      let common = if not varies { plan(total) }
      for index in indices {
        let (slide, pages, changed, layout) = if varies { plan(index) } else { common }
        let (first, last) = changed.at(index - 1)
        if not subslides {
          first = 0
        } else if varies and plans.len() > 0 {
          first = calc.min(first, first-difference(plans.last().layout, layout))
        }
        plans.push((slide: slide, pages: pages, first: first, last: last, layout: layout))
      }
    }
    let labels = (:)
    for (n, index) in indices.enumerate() {
      let body = usual.at(n)
      let first = if overflows { plans.at(n).first } else { 0 }
      if overflows {
        let plan = plans.at(n)
        (body, labels) = subslide(plan.slide, index, labels, pages: plan.pages, first-page: first, last-page: plan.last)
      }
      // The pages shown again, from the first one of the subslide
      let again = if overflows and n > 0 { range(first, plans.at(n - 1).last + 1) } else { (0,) }
      if n > 0 {
        pagebreak()
        if again.len() > 0 {
          rewind(again, counters)
        }
      }
      page-mark(first)
      body
      [#metadata(none)<slydst-end>]
    }
  }
  return ((elem: body, stack: stack, key: key),)
}

// The markers that remain were in content produced during layout, where they
// cannot be handled.
#let check-markers() = context {
  for it in query(metadata) {
    let kind = marker-kind(it)
    if kind != none {
      panic(
        "slydst: `" + kind + "` cannot be used on page " + str(it.location().page()) + ", " +
        "inside content that is only produced during layout (`context`, show rules, or " +
        "functions of other packages such as drawings). " +
        "Try to put this whole content in `reveal` or `insert` instead."
      )
    }
  }
}

// The notes of covered footnotes are covered. When they are hidden, so is the
// line above the notes of a page that are all hidden: Typst lays out this
// line once for all pages, so it is replaced by a line above the first shown
// note of each page.
#let cover-notes(body, cover) = {
  let covered(note) = note.at("label", default: none) == <slydst-covered>
  if cover != hide {
    show footnote.entry: it => if covered(it.note) { cover(it) } else { it }
    body
  } else {
    set footnote.entry(separator: none)
    show footnote.entry: it => {
      if covered(it.note) {
        return hide(it)
      }
      place(context {
        let page = it.note.location().page()
        let previous = query(selector(footnote).before(it.note.location(), inclusive: false)).rev()
        let shown = previous.find(note => note.location().page() != page or not covered(note))
        if shown == none or shown.location().page() != page {
          // The gap above a note is relative to the text of the page, of which
          // the text of the notes is 85%
          let gap = footnote.entry.gap
          place(dy: -gap.abs - gap.em * 1em / 0.85, line(length: 30%, stroke: 0.5pt))
        }
      })
      it
    }
    body
  }
}

// Cut the document into slides, at slide titles and page breaks, and repeat
// the slides that have subslides.
#let break-slides(body, subslides: true, counters: (), cover: hide) = {
  let result = ()
  let slide = ()
  for item in flatten(body) + (none,) {
    let func = if item != none { item.elem.func() }
    let level = if func == heading {
      let level = item.elem.at("level", default: auto)
      if level == auto { item.elem.at("depth", default: 1) } else { level }
    }
    let boundary = func == pagebreak or (func == heading and level <= 2)
    if item != none and (not boundary or item.conds.len() > 0) {
      slide.push(item)
      continue
    }
    result += repeat-slide(slide, subslides, counters, cover)
    slide = ()
    if item != none {
      result.push(item)
    }
  }
  cover-notes(unflatten(result), cover)
  check-markers()
}

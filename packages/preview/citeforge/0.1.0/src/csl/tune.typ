// Per-citation changes to a style: hide or add parts, change how names print,
// swap brackets, or replace the format of one citation altogether.

#import "@preview/smooth-pandoc:0.1.0": csl
#import "added.typ"

#let element = csl.element
#let elements = csl.elements
#let child = csl.child

#let listed(value) = if type(value) == str { (value,) } else { value }

/// Settings for one citation, written inside it: `@a[#tune(hide: "year") p. 3]`.
///
/// - `hide`: any of "author", "year", "title", "locator".
/// - `add`: any of "author", "year", "title".
/// - `names`: `form` ("long"/"short"), `et-al-min`, `et-al-use-first`,
///   `initials` (false spells given names out), `and-word` ("text"/"symbol").
/// - `brackets`: a pair such as `("[", "]")`, or none.
/// - `between`: the separator between works.
///
/// `brackets` and `between` apply to the whole citation, the rest to one work.
#let tune(..settings) = {
  assert(settings.pos().len() == 0, message: "citeforge: tune takes only named settings")
  let options = settings.named()
  for name in options.keys() {
    assert(
      name in ("hide", "add", "names", "brackets", "between"),
      message: "citeforge: unknown setting `" + name + "`",
    )
  }
  for (name, allowed) in (hide: ("author", "year", "title", "locator"), add: ("author", "year", "title")) {
    if name in options {
      options.insert(name, listed(options.at(name)))
      for value in options.at(name) {
        assert(value in allowed, message: "citeforge: cannot " + name + " \"" + value + "\"")
      }
    }
  }
  metadata((kind: "smooth-pandoc-option", options: options))
}

#let suffix = "--x"

// Apply `change` to every element, top down, and point macro calls at the
// copies so the originals (used by sorting and the bibliography) stay as is.
#let walk(node, change, macros, inside-substitute: false) = {
  if type(node) != dictionary { return node }
  let node = change(node, inside-substitute)
  if "macro" in node.attrs and node.attrs.macro in macros { node.attrs.macro += suffix }
  let inside = inside-substitute or node.tag == "substitute"
  node.children = node.children.map(c => walk(c, change, macros, inside-substitute: inside))
  node
}

// A variable that is practically never filled. Using it in place of a removed
// element lets the surrounding group (and its brackets) vanish as CSL intends.
#let nothing = element("text", attrs: (variable: "scale"))

#let hide-node(node, hidden) = {
  let variable = node.attrs.at("variable", default: none)
  if "year" in hidden {
    if node.tag == "date" and variable in ("issued", "original-date") { return nothing }
    if node.tag == "text" and variable == "year-suffix" { return nothing }
    if node.tag == "text" and node.attrs.at("term", default: none) == "no date" { return nothing }
  }
  if "title" in hidden and node.tag == "text" and variable in ("title", "title-short") { return nothing }
  node
}

#let set-names(node, names) = {
  let attrs = node.attrs
  if "form" in names { attrs.insert("form", names.form) }
  for key in ("et-al-min", "et-al-use-first") {
    if key in names { attrs.insert(key, str(names.at(key))) }
  }
  if "and-word" in names { attrs.insert("and", names.and-word) }
  if "initials" in names {
    // `initialize="false"` also overrides an `initialize-with` set higher up.
    if names.initials { attrs.insert("initialize-with", ". ") }
    attrs.insert("initialize", if names.initials { "true" } else { "false" })
  }
  node + (attrs: attrs)
}

// The style's own title macro, so an added title is formatted its way.
#let title-node(macros) = {
  let named = macros.keys().filter(k => k in ("title", "title-short", "title-citation", "title-and-descriptions-short"))
  if named.len() > 0 {
    let pick = if "title-short" in named { "title-short" } else { named.first() }
    return element("text", attrs: (macro: pick + suffix))
  }
  added.title()
}

#let transform(style, options) = {
  let root = csl.load-style(style)
  if root == none {
    panic("citeforge: changing a citation needs the CSL file. Use `path(\"your-style.csl\")`.")
  }
  let macros = (:)
  for m in elements(root, "macro") { macros.insert(m.attrs.name, m) }
  let citation = child(root, "citation")
  if "author" in options.at("hide", default: ()) { citation = csl.without-year-suffix(citation) }
  let layout = child(citation, "layout")

  let hidden = options.at("hide", default: ())
  let names = options.at("names", default: (:))
  let change(node, inside-substitute) = {
    if hidden.len() > 0 { node = hide-node(node, hidden) }
    if names.len() > 0 {
      if node.tag == "name" { node = set-names(node, names) }
      // A name list without <name> inherits defaults; give it one to change.
      if node.tag == "names" and not inside-substitute and child(node, "name") == none {
        node.children = (set-names(element("name"), names),) + node.children
      }
    }
    node
  }
  let copies = ()
  if hidden.len() > 0 or names.len() > 0 {
    for (name, m) in macros {
      let copy = walk(m, change, macros)
      copy.attrs.name = name + suffix
      copies.push(copy)
    }
    layout = walk(layout, change, macros)
  } else {
    // Still make the copies an added part may refer to.
    for (name, m) in macros {
      let copy = walk(m, (node, _) => node, macros)
      copy.attrs.name = name + suffix
      copies.push(copy)
    }
  }

  let extra = options.at("add", default: ()).map(what => if what == "title" {
    title-node(macros)
  } else if what == "author" {
    added.author()
  } else {
    added.year()
  })
  if extra.len() > 0 {
    let join(children) = (element("group", attrs: (delimiter: ", "), children: children + extra),)
    // Add inside the brackets a style such as IEEE puts on a group.
    let only = layout.children.filter(c => type(c) == dictionary)
    if only.len() == 1 and only.first().tag == "group" and "prefix" in only.first().attrs {
      let group = only.first()
      group.children = join(group.children)
      layout.children = (group,)
    } else {
      layout.children = join(layout.children)
    }
  }

  // Some styles (IEEE) put the brackets on a group inside the layout.
  let bracketed = layout.attrs
  let inner = layout.children.filter(c => type(c) == dictionary)
  let in-group = (
    "prefix" not in layout.attrs
      and inner.len() == 1
      and inner.first().tag == "group"
      and "prefix" in inner.first().attrs
  )
  if "brackets" in options {
    for name in ("prefix", "suffix") {
      let value = if options.brackets != none { options.brackets.at(if name == "prefix" { 0 } else { 1 }) }
      if in-group {
        let group = inner.first()
        let _ = if name in group.attrs { group.attrs.remove(name) }
        if value != none { group.attrs.insert(name, value) }
        inner = (group,)
        layout.children = inner
      } else {
        let _ = if name in layout.attrs { layout.attrs.remove(name) }
        if value != none { layout.attrs.insert(name, value) }
      }
    }
  }
  if "between" in options { layout.attrs.insert("delimiter", options.between) }

  let citation-attrs = citation.attrs
  for key in ("et-al-min", "et-al-use-first") {
    if key in names { citation-attrs.insert(key, str(names.at(key))) }
  }

  let children = ()
  for node in root.children {
    if type(node) == dictionary and node.tag == "citation" {
      children += copies
      children.push(element("citation", attrs: citation-attrs, children: node.children
        .filter(c => type(c) == dictionary)
        .map(c => if c.tag == "layout" { layout } else { c })))
    } else {
      children.push(node)
    }
  }
  bytes(csl.serialize(element("style", attrs: root.attrs, children: children)))
}

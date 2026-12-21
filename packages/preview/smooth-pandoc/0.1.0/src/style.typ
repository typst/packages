// Read the document's active CSL and derive per-citation variants from it.

/// The style value Typst will use for a citation at this location.
/// Must be called in context.
#let active-style() = {
  if cite.style != auto { return cite.style }
  let bibs = query(bibliography)
  if bibs.len() > 0 {
    bibs.first().at("style", default: bibliography.style)
  } else {
    bibliography.style
  }
}

// Typst's XML reader reports comments as elements with an empty tag.
#let clean(node) = {
  if type(node) != dictionary { return node }
  node.children = node.children.filter(c => type(c) != dictionary or c.tag != "").map(clean)
  node
}

/// Parse the active style. Returns `none` for Typst's built-in styles, whose
/// XML a package cannot read.
#let load-style(style) = {
  if type(style) == str {
    if style.ends-with(".csl") or style.ends-with(".xml") {
      panic(
        "smooth-pandoc: a package cannot open the relative file name \"" + style
          + "\". Write `style: path(\"" + style + "\")` instead.",
      )
    }
    return none
  }
  let root = xml(style).find(n => type(n) == dictionary and n.tag == "style")
  if root == none { panic("smooth-pandoc: the CSL file has no <style> element") }
  clean(root)
}

#let elements(node, tag) = node.children.filter(c => type(c) == dictionary and c.tag == tag)

#let child(node, tag) = elements(node, tag).at(0, default: none)

/// Facts about a style that decide how a citation is assembled.
#let style-info(root) = {
  let citation = child(root, "citation")
  if citation == none {
    panic("smooth-pandoc: this CSL file has no <citation> element (a dependent style? use its parent)")
  }
  let layout = child(citation, "layout")
  let info = child(root, "info")
  let formats = if info != none {
    elements(info, "category").map(c => c.attrs.at("citation-format", default: none)).filter(f => f != none)
  } else { () }
  (
    // Whether a reader identifies a work by its author, so that a bare locator
    // still means something. Numeric and note styles need their number or note.
    by-author: formats.any(f => f in ("author", "author-date")),
    note: root.attrs.at("class", default: "in-text") == "note",
    prefix: layout.attrs.at("prefix", default: ""),
    suffix: layout.attrs.at("suffix", default: ""),
    delimiter: layout.attrs.at("delimiter", default: ""),
    superscript: layout.attrs.at("vertical-align", default: "") == "sup",
    page-range-format: root.attrs.at("page-range-format", default: none),
  )
}

// Ends every derived style, so the `show cite` rule can recognize its own output.
#let derived-mark = "<!--smooth-pandoc-->"

// ---------------------------------------------------------------- serializer

#let escape(s) = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;")

#let serialize(node, parent: none) = {
  if type(node) == str { return escape(node) }
  let out = "<" + node.tag
  for (name, value) in node.attrs {
    // Typst drops XML namespaces; `xml:lang` comes back as `lang`.
    let name = if name == "lang" and node.tag in ("style", "locale", "term") { "xml:lang" } else { name }
    out += " " + name + "=\"" + escape(value) + "\""
  }
  if node.tag == "style" { out += " xmlns=\"http://purl.org/net/xbiblio/csl\"" }
  if node.children.len() == 0 { return out + "/>" }
  out + ">" + node.children.map(c => serialize(c)).join() + "</" + node.tag + ">"
}

// ---------------------------------------------------------------- transforms

#let element(tag, attrs: (:), children: ()) = (tag: tag, attrs: attrs, children: children)

#let empty-text = element("text", attrs: (value: ""))

// Whether a name list can print the author: itself, or as a fallback inside its
// <substitute> (APA asks for `composer` first and falls back to `author`).
#let names-author(node) = (
  type(node) == dictionary
    and (
      (node.tag == "names" and "author" in node.attrs.at("variable", default: "").split(" "))
        or node.children.any(names-author)
    )
)

// CSL forbids empty groups, branches and macros.
#let filled(children) = {
  if children.any(c => type(c) == dictionary) { children } else { (empty-text,) }
}

// Decide the tests on the locator now that its label and value are known.
// `locator="..."` cannot be tested by Typst on a supplement, and neither can
// `is-numeric="locator"`. Returns `result: none` for a still conditional branch.
#let resolve-condition(attrs, opts) = {
  if opts.label == none { return (result: none, attrs: attrs) }
  let match = attrs.at("match", default: "all")
  let rest = attrs
  let hits = ()
  if "locator" in rest {
    hits += rest.remove("locator").split(" ").map(w => w.replace("sub verbo", "sub-verbo") == opts.label)
  }
  let numeric = rest.at("is-numeric", default: "").split(" ")
  if "locator" in numeric {
    hits.push(opts.numeric)
    let others = numeric.filter(v => v != "locator")
    if others.len() > 0 { rest.is-numeric = others.join(" ") } else { let _ = rest.remove("is-numeric") }
  }
  if hits.len() == 0 { return (result: none, attrs: attrs) }
  let has-other = rest.keys().any(k => k != "match" and k != "disambiguate-only")
  let result = if match == "any" {
    if hits.any(h => h) { true } else if has-other { none } else { false }
  } else if match == "none" {
    if hits.any(h => h) { false } else if has-other { none } else { true }
  } else {
    if not hits.all(h => h) { false } else if has-other { none } else { true }
  }
  (result: result, attrs: rest)
}

/// Rewrite one node. Returns an array, because a resolved <choose> is spliced
/// into its parent and a dropped node yields nothing.
#let rewrite(node, opts, macros) = {
  if type(node) != dictionary { return (node,) }
  let recurse(children) = children.map(c => rewrite(c, opts, macros)).join() + ()

  // Suppress the author: every name list that includes `author` goes, together
  // with its <substitute> fallbacks, which stand in for the author.
  if opts.suppress-author and node.tag == "names" and names-author(node) {
    return ()
  }

  // Pandoc-style locator label: print the style's own term for it.
  if opts.label != none and node.tag == "label" and node.attrs.at("variable", default: none) == "locator" {
    let attrs = node.attrs
    let _ = attrs.remove("variable")
    let plural = attrs.at("plural", default: "contextual")
    let _ = if "plural" in attrs { attrs.remove("plural") }
    attrs.insert("term", opts.label)
    attrs.insert(
      "plural",
      if plural == "always" or (plural == "contextual" and opts.plural) { "true" } else { "false" },
    )
    let term = element("text", attrs: attrs)
    let branch = element("if", attrs: (variable: "locator"), children: (term,))
    return (element("choose", children: (branch,)),)
  }

  if node.tag == "choose" {
    let branches = ()
    let decided = false
    for branch in node.children.filter(c => type(c) == dictionary) {
      if decided { break }
      if branch.tag == "else" {
        branches.push(element("else", children: filled(recurse(branch.children))))
        continue
      }
      let (result, attrs) = resolve-condition(branch.attrs, opts)
      if result == false { continue }
      if result == true {
        branches.push(element("else", children: filled(recurse(branch.children))))
        decided = true
        continue
      }
      branches.push(element(branch.tag, attrs: attrs, children: filled(recurse(branch.children))))
    }
    if branches.len() == 0 { return () }
    // Only an unconditional branch is left: splice its contents.
    if branches.first().tag == "else" { return branches.first().children }
    branches.first().tag = "if"
    for i in range(1, branches.len()) {
      if branches.at(i).tag == "if" { branches.at(i).tag = "else-if" }
    }
    return (element("choose", children: branches),)
  }

  let attrs = node.attrs
  if "macro" in attrs and attrs.macro in macros { attrs.macro = attrs.macro + "--pc" }
  if node.children.len() == 0 { return (element(node.tag, attrs: attrs),) }
  let children = recurse(node.children)
  if node.tag == "group" and not children.any(c => type(c) == dictionary) { return () }
  if node.tag in ("substitute", "if", "else-if", "else", "layout") { children = filled(children) }
  (element(node.tag, attrs: attrs, children: children),)
}

/// Facts about the active style, or `none` for a built-in one.
/// Keyed on the style value so Typst can memoize it cheaply.
#let info-for(style) = {
  let root = load-style(style)
  if root != none { style-info(root) }
}

/// For variants that print no author. Two authors' works from one year would
/// look identical there, and Typst would tell them apart with a false "2024a"
/// and "2024b". One author's own works still get their letters.
#let without-year-suffix(citation) = {
  let _ = if "disambiguate-add-year-suffix" in citation.attrs {
    citation.attrs.remove("disambiguate-add-year-suffix")
  }
  citation
}

/// Build the bytes of a CSL style derived from `style`.
/// Only the citation layout changes; the bibliography and the sort keys keep
/// the original macros, so ordering and disambiguation stay as they were.
#let derive(
  style,
  label: none,
  plural: false,
  numeric: false,
  suppress-author: false,
  strip-affixes: false,
  in-text: false,
) = {
  let root = load-style(style)
  let opts = (label: label, plural: plural, numeric: numeric, suppress-author: suppress-author)
  let macros = (:)
  for m in elements(root, "macro") { macros.insert(m.attrs.name, m) }

  let new-macros = ()
  for (name, m) in macros {
    let children = m.children.map(c => rewrite(c, opts, macros)).join() + ()
    new-macros.push(element("macro", attrs: (name: name + "--pc"), children: filled(children)))
  }

  let citation = child(root, "citation")
  if suppress-author { citation = without-year-suffix(citation) }
  let layout = child(citation, "layout")
  layout = rewrite(layout, opts, macros).first()
  if strip-affixes {
    for name in ("prefix", "suffix", "vertical-align") {
      let _ = if name in layout.attrs { layout.attrs.remove(name) }
    }
  }

  let attrs = root.attrs
  if in-text { attrs.insert("class", "in-text") }
  let children = ()
  for node in root.children {
    if type(node) != dictionary { continue }
    if node.tag == "citation" {
      children += new-macros
      children.push(element(
        "citation",
        attrs: citation.attrs,
        children: node.children.filter(c => type(c) == dictionary).map(c => if c.tag == "layout" { layout } else { c }),
      ))
    } else {
      children.push(node)
    }
  }
  bytes(serialize(element("style", attrs: attrs, children: children)) + derived-mark)
}

/// Whether the citation layout prints a term for this locator label (APA's
/// "p."), as opposed to the bare value (APSA pages).
#let prints-label(style, label) = {
  let root = load-style(style)
  if root == none { return false }
  let opts = (label: label, plural: false, numeric: true, suppress-author: false)
  let macros = (:)
  for m in elements(root, "macro") { macros.insert(m.attrs.name, m) }
  let queue = rewrite(child(child(root, "citation"), "layout"), opts, macros)
  let seen = ()
  // A work list, because following macros recursively overruns the call depth.
  while queue.len() > 0 {
    let node = queue.pop()
    if type(node) != dictionary { continue }
    if node.tag == "text" and node.attrs.at("term", default: none) == label { return true }
    let macro = node.attrs.at("macro", default: "")
    if node.tag == "text" and macro.ends-with("--pc") and macro not in seen {
      seen.push(macro)
      queue += rewrite(macros.at(macro.slice(0, -4)), opts, macros)
    }
    queue += node.children
  }
  false
}

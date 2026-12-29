// Turn parsed items into Typst citations that follow the active CSL.

#import "parse.typ": parse-supplement
#import "style.typ": active-style, info-for, derive, prints-label, derived-mark
#import "locator.typ": format-locator, is-numeric

#let in-footnote = state("smooth-pandoc:in-footnote", false)

#let plain(value) = {
  if value == none { "" } else if type(value) == str { value } else if value.has("text") {
    value.text
  } else if value.has("children") {
    value.children.map(plain).join("")
  } else if value.has("body") { plain(value.body) } else { " " }
}

// Typst merges neighbouring citations into one group and gives the whole group
// the first one's style and form. Zero-width spacing keeps them apart.
#let barrier = h(0pt)

// Marks a supplement the package has already processed.
#let done = "smooth-pandoc:done"

#let is-done(supplement) = (
  supplement not in (none, auto)
    and supplement.has("children")
    and supplement.children.any(c => c.func() == metadata and c.value == done)
)

#let one(key, supplement: none, style: none) = {
  if supplement != none { supplement = [#metadata(done)#supplement] }
  let args = (supplement: supplement)
  if style != none { args.insert("style", style) }
  // Explicit, so that a document's `set cite(form: ..)` cannot change it.
  cite(label(key), form: "normal", ..args)
}

/// The supplement text for one item.
#let locator-of(item, info) = {
  if item.locator == none { return none }
  // Built-in styles cannot be adapted, so the locator stays as typed.
  if info == none { return item.raw }
  if type(item.locator) != str or item.label == none { return item.locator }
  format-locator(item.locator, if item.label == "page" { info.page-range-format })
}

#let supplement-of(item, info) = {
  let locator = locator-of(item, info)
  let tail = item.at("tail", default: none)
  if tail == none { locator } else { [#locator#tail] }
}

#let needs-label(source, item, info) = (
  info != none
    and item.locator != none
    and item.label != none
    and prints-label(item.at("style", default: source), item.label)
)

/// What a single derived style would have to be for this item.
#let variant-of(source, item, info) = (
  label: if needs-label(source, item, info) { item.label },
  plural: needs-label(source, item, info) and item.plural,
  numeric: needs-label(source, item, info) and is-numeric(item.locator),
  suppress-author: item.suppress-author,
  style: item.at("style", default: none),
)

/// The citation itself (no author-in-text name). Must be called in context.
/// `bare` drops the style's surrounding brackets and punctuation.
#let group(items, source, info, footnoted, bare: false) = {
  if info == none and (bare or items.any(i => i.suppress-author)) {
    panic(
      "smooth-pandoc: suppressing the author needs the CSL file. "
        + "Set the bibliography style to `path(\"your-style.csl\")` instead of a built-in name.",
    )
  }

  let note = info != none and info.note
  let parenthesize = note and footnoted
  let variants = items.map(i => variant-of(source, i, info))
  // Items with no locator take whatever label the others use.
  let located = items.zip(variants).filter(((i, _)) => i.locator != none).map(((_, v)) => (v.label, v.plural, v.numeric))
  // One derived style can cover the whole group, so Typst's own sorting and
  // collapsing still apply.
  let together = (
    items.all(i => i.prefix == none and i.suffix == none)
      and located.dedup().len() <= 1
      and variants.map(v => (v.suppress-author, v.style)).dedup().len() == 1
  )
  let strip = info != none and (not together or parenthesize or bare)

  // A page locator may sit beside other citations in one native group: whichever
  // style the group takes, the worst case is a missing "p.". Anything else that
  // changes the style must be kept apart, or it would spread to the neighbours.
  let mergeable = (
    together
      and not strip
      and variants.all(v => v.label in (none, "page") and not v.suppress-author and v.style == none)
  )

  let style-for(v) = {
    let (style: own, ..opts) = v
    let changed = opts.label != none or opts.suppress-author or own != none or strip
    // A note style only stays as it is when Typst can make the footnote itself.
    if info == none or not (changed or parenthesize) { return none }
    // A mergeable note style stays a note style, so Typst makes the footnote.
    derive(if own == none { source } else { own }, ..opts, strip-affixes: strip, in-text: note and not mergeable)
  }

  let body
  let derived = false
  if together {
    let shared = variants.first()
    if located.len() > 0 {
      shared.label = located.first().at(0)
      shared.plural = located.first().at(1)
      shared.numeric = located.first().at(2)
    }
    let style = style-for(shared)
    derived = style != none and not mergeable
    body = items.map(i => one(i.key, supplement: supplement-of(i, info), style: style)).join()
  } else {
    derived = true
    let parts = ()
    for (item, v) in items.zip(variants) {
      let part = ()
      if item.prefix != none {
        part.push(item.prefix)
        if not plain(item.prefix).ends-with(regex("\\s")) { part.push(" ") }
      }
      part.push(barrier)
      part.push(one(item.key, supplement: supplement-of(item, info), style: style-for(v)))
      part.push(barrier)
      if item.suffix != none {
        if plain(item.suffix).starts-with(regex("[\\p{L}\\p{N}(]")) { part.push(" ") }
        part.push(item.suffix)
      }
      parts.push(part.map(p => [#p]).join())
    }
    body = parts.join(if info == none { "; " } else { info.delimiter })
  }

  if info == none { return body }

  if strip and not bare {
    let (before, after) = if parenthesize { ("(", ")") } else { (info.prefix, info.suffix) }
    // Do not double the full stop a suffix already ends with.
    let last = items.last().suffix
    if after == "." and plain(last).ends-with(".") { after = "" }
    body = [#before#body#after]
    if info.superscript { body = super(body) }
  }

  if note and derived and not footnoted { return footnote(body) }
  if derived and not note {
    // Keep a neighbouring citation from inheriting the derived style. A leading
    // barrier would keep the space that superscript styles normally remove.
    if info.superscript { return [#body#barrier] }
    return [#barrier#body#barrier]
  }
  body
}

// Without the superset, its settings must not be silently ignored.
#let check-core(items) = for item in items {
  if item.locator-only {
    panic("smooth-pandoc: =@" + item.key + " (locator only) needs the citeforge package")
  }
  if item.options.len() > 0 { panic("smooth-pandoc: per-citation settings need the citeforge package") }
}

/// Render parsed items. `form` is "normal", "in-text", or a superset form.
/// An `extension` may rewrite the items, form and style first.
#let render(items, form: "normal", source: auto, extension: none) = context {
  let source = if source == auto { active-style() } else { source }
  // `name`, from an extension, rewrites the author name printed in running text.
  let (items, form, source, possessive, name) = if extension == none {
    check-core(items)
    (items, form, source, none, none)
  } else {
    let resolved = (extension.resolve)(items, form, source)
    if "content" in resolved { return resolved.content }
    (resolved.items, resolved.form, resolved.source, resolved.at("possessive", default: "’s"), resolved.at("name", default: none))
  }
  let info = info-for(source)
  let footnoted = in-footnote.get()

  if form == "normal" or form == "bare" {
    return group(items, source, info, footnoted, bare: form == "bare")
  }

  let first = items.first()
  let author-args = (form: "author")
  if "style" in first { author-args.insert("style", first.style) }
  let author = [#barrier#cite(label(first.key), ..author-args)]
  if name != none { author = name(author) }
  // `possessive` is a suffix, or a function that rewrites the name.
  if form == "possessive" {
    author = if type(possessive) == function { possessive(author) } else { author + possessive }
  }
  if form == "possessive-author" {
    return if type(possessive) == function { possessive(author) } else { author + possessive }
  }

  if info == none {
    // Built-in style: Typst's own prose form is the best available.
    assert(name == none, message: "smooth-pandoc: rewriting the author name needs the CSL file")
    if form == "in-text" {
      // The first work in prose, then any others as their own citations.
      let typed = supplement-of(first, none)
      if typed != none { typed = [#metadata(done)#typed] }
      let parts = (barrier,)
      if first.prefix != none { parts.push([#first.prefix ]) }
      parts.push(cite(label(first.key), form: "prose", supplement: typed))
      parts.push(barrier)
      if first.suffix != none { parts.push([#first.suffix]) }
      if items.len() > 1 { parts.push([ #group(items.slice(1), source, info, footnoted)]) }
      return parts.join()
    }
  }

  let rest = (first + (suppress-author: true), ..items.slice(1))
  let body = group(rest, source, info, footnoted)
  if info != none and info.note {
    // Inside a footnote: "Doe, Frogs, 4", with no brackets.
    if footnoted { return [#author, #group(rest, source, info, true, bare: true)] }
    return [#author#body]
  }
  // Without the barrier the name and number would merge into one citation.
  if info != none and info.superscript { return [#author#barrier#body] }
  [#author#barrier #body]
}

/// The style for citations without a locator of their own. Typst gives a whole
/// group the first citation's style, so in a style that prints "p." every
/// citation carries the page variant and `@a @b[p. 3]` keeps its label.
#let page-style(source, info, plural: false) = {
  if info == none or info.note or not prints-label(source, "page") { return none }
  derive(source, label: "page", plural: plural, numeric: true)
}

/// Native suffixes travel inside the supplement, so the work still merges,
/// sorts and collapses like any other citation.
#let fold-suffix(item) = {
  if item.suffix == none { return item }
  if item.locator != none { return item + (tail: item.suffix, suffix: none) }
  let suffix = item.suffix
  // The style supplies the delimiter, so drop a typed one, formatted or not.
  let comma = regex("^\\s*,?\\s*")
  if type(suffix) == str {
    suffix = suffix.replace(comma, "")
  } else {
    let parts = if suffix.has("children") { suffix.children } else { (suffix,) }
    if parts.len() > 0 and parts.first().has("text") {
      parts.at(0) = [#(parts.first().text.replace(comma, ""))]
      suffix = parts.join()
    }
  }
  item + (locator: suffix, label: none, raw: suffix, suffix: none)
}

/// `show cite:` rule that gives `@key[...]` and `#cite` the Pandoc features.
#let native(it, extra: (:), extension: none) = {
  let supplement = it.at("supplement", default: none)
  let style = it.at("style", default: auto)
  if it.form not in ("normal", "prose") or is-done(supplement) { return it }
  if type(style) == bytes and str(style).ends-with(derived-mark) { return it }

  // `@key[]` would print "(Doe 1999, )"; it means the citation with no supplement.
  if supplement == [] {
    let args = (form: it.form)
    if style != auto { args.insert("style", style) }
    return cite(it.key, ..args)
  }

  if supplement in (none, auto) {
    if it.form != "normal" { return it }
    return context {
      let source = if style == auto { active-style() } else { style }
      let info = info-for(source)
      if info != none and info.note and in-footnote.get() {
        // A note style would open a footnote inside the writer's footnote.
        let work = (
          key: str(it.key), prefix: none, locator: none, label: "page", raw: none,
          plural: false, suffix: none, suppress-author: false, locator-only: false, options: (:),
        )
        return group((work,), source, info, true)
      }
      let paged = page-style(source, info)
      if paged == none { it } else { cite(it.key, style: paged) }
    }
  }

  let forms = ("p",) + if extension == none { () } else { extension.forms }
  let parsed = parse-supplement(str(it.key), supplement, extra: extra, forms: forms)
  if parsed == none { return it }
  let form = parsed.form
  if form == none and it.form == "prose" { form = "p" }
  let items = parsed.items.map(fold-suffix)

  context {
    let source = if style == auto { active-style() } else { style }
    render(items, form: if form == none { "normal" } else if form == "p" { "in-text" } else { form }, source: source, extension: extension)
  }
}

// Acronyms: the long form is printed at the first use, the short form later.

#import "utils.typ": dot-leaders, in-outline, page-number-at

#let definitions = state("uni-weimar-acronyms", (:))

// Every use is registered, also the copies of headings and captions in the table
// of contents and in page headers. Those are ignored when the first use is
// determined. Registering conditionally would keep the layout from converging.
#let use-label(key) = label("uni-weimar-acronym-" + key)
#let first-use(key) = {
  let uses = query(use-label(key)).map(use => use.location())
  uses.find(loc => not in-outline.at(loc))
}

// Accepts `key: [long]` or `key: (short: .., long: .., short-plural: .., long-plural: ..)`.
#let normalize(acronyms) = {
  let result = (:)
  for (key, value) in acronyms {
    let entry = if type(value) == dictionary { value } else { (long: value) }
    assert(
      "long" in entry,
      message: "acronym \"" + key + "\" needs a `long` form",
    )
    let short = entry.at("short", default: key)
    result.insert(key, (
      short: short,
      long: entry.long,
      short-plural: entry.at("short-plural", default: [#short\s]),
      long-plural: entry.at("long-plural", default: [#entry.long\s]),
    ))
  }
  result
}

#let lookup(key, output) = context {
  let all = definitions.get()
  // Nothing is known yet in the first layout pass.
  if all.len() == 0 { return key }
  assert(
    key in all,
    message: "unknown acronym \""
      + key
      + "\"; add it to the `acronyms` argument of `weimar-thesis`",
  )
  output(all.at(key))
}

#let print(key, short, long) = {
  [#metadata(key)#use-label(key)]
  lookup(key, entry => {
    let first = first-use(key)
    let is-first = (
      not in-outline.get()
        and first != none
        and query(selector(use-label(key)).before(here())).last().location()
          == first
    )
    if is-first [#long(entry) (#short(entry))] else { short(entry) }
  })
}

/// Acronym: "long (short)" at the first use, "short" afterwards.
#let ac(key) = print(key, e => e.short, e => e.long)

/// Plural of an acronym.
#let acp(key) = print(key, e => e.short-plural, e => e.long-plural)

/// Like `ac`, but appends an ending to the long form, e.g. `ace("VIV")['s]`.
#let ace(key, ending) = print(key, e => e.short, e => e.long + ending)

/// Always the short form. Does not count as a use.
#let acs(key) = lookup(key, e => e.short)

/// Always the long form. Does not count as a use.
#let acl(key) = lookup(key, e => e.long)

// The list of all acronyms that are used in the document.
#let acronym-list() = context {
  let rows = ()
  for (key, entry) in definitions.final() {
    let first = first-use(key)
    if first == none { continue }
    rows.push(entry.short)
    rows.push(link(first, {
      entry.long
      dot-leaders
      box(width: 1.55em, align(right, page-number-at(first)))
    }))
  }
  if rows.len() > 0 {
    // At least the width that the LaTeX template reserves for the short forms.
    let shorts = range(0, rows.len(), step: 2).map(i => rows.at(i))
    let widest = calc.max(..shorts.map(it => measure(it).width))
    let label-width = calc.max(52.9pt, widest + 1em.to-absolute())
    block(width: 95%, grid(
      columns: (label-width, 1fr),
      row-gutter: 7.1pt,
      ..rows,
    ))
  }
}

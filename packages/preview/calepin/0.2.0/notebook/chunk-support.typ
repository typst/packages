#let _disable-raw-chunk-transforms = state("calepin-disable-raw-chunk-transforms", false)

// Render `body()` with the fenced-chunk show rules suppressed, so Calepin's own
// rendered code never re-enters chunk detection. Lives here rather than in
// `chunk.typ` because `code.typ` needs it too and `chunk.typ` imports `code.typ`.
#let _without-raw-chunk-transforms(body) = context {
  let disabled = _disable-raw-chunk-transforms.get()
  _disable-raw-chunk-transforms.update(_ => true)
  let rendered = body()
  _disable-raw-chunk-transforms.update(_ => disabled)
  rendered
}

// A `raw` show rule can only replace a fence from inside the styles Typst gives
// code: monospace at 0.8em, in English, unhyphenated and unjustified. A chunk's
// output is not code, so it must not inherit them, but nothing inside the rule
// can ask what the style outside was. `_recording-style` therefore records it
// as the document goes by, and `_outside-raw` puts it back.
#let _surrounding-style = state("calepin-surrounding-style", none)

#let _record-style = context _surrounding-style.update((
  text: (
    font: text.font,
    size: text.size,
    lang: text.lang,
    hyphenate: text.hyphenate,
    overhang: text.overhang,
    cjk-latin-spacing: text.cjk-latin-spacing,
  ),
  par: (justify: par.justify),
))

#let _sequence = [#metadata(none)#metadata(none)].func()
#let _styled = text(size: 1em)[].func()

// Everything after a top-level `#set` or `#show` is one styled element, the last
// child of what came before it. Following that chain finds each point where the
// document's own style changes. Styles set inside a nested block are not
// recorded; a fence there gets the style around the block.
#let _record-changes(body) = {
  if body.has("label") {
    body
  } else if body.func() == _sequence and body.children.len() > 0 {
    body.children.slice(0, -1).sum(default: []) + _record-changes(body.children.last())
  } else if body.func() == _styled {
    _styled(_record-style + _record-changes(body.child), body.styles)
  } else {
    body
  }
}

#let _recording-style(body) = _record-style + _record-changes(body)

// Render `body()`, the replacement for a fence, in the style around the fence.
// Needs context, which a show rule provides.
#let _outside-raw(body) = {
  let style = _surrounding-style.get()
  if style == none {
    return body()
  }
  set text(..style.text)
  set par(..style.par)
  // The parts of a chunk that are code keep the reduced size they had.
  show selector.or(
    <calepin-input>,
    <calepin-output>,
    <calepin-result>,
    <calepin-warning>,
    <calepin-error>,
  ): set text(size: 0.8em)
  body()
}

// Deferred output. A chunk stashes its resolved render options here keyed by
// label, so a `#calepin.results(label)` call placed elsewhere can render the
// same output with identical settings. Read with `.final()` so the lookup works
// regardless of document order (a relocation may appear before its chunk).
#let _relocate-opts = state("calepin-relocate-opts", (:))

#let _raw-node(body) = {
  if body.has("text") {
    return body
  }
  if body.has("children") {
    let candidates = body.children.filter(child => child.has("text"))
    if candidates.len() == 1 {
      return candidates.at(0)
    }
  }
  panic("calepin chunks must contain exactly one raw code element")
}

#let _raw-text(body) = _raw-node(body).text

#let _sync-auto-label-counter(auto-label-state, label) = {
  if label.starts-with("chunk-") {
    let suffix = label.slice(6)
    let is-int = suffix.matches(regex("^[0-9]+$")) != ()
    if is-int {
      let next = int(suffix) + 1
      auto-label-state.update(n => if next > n { next } else { n })
    }
  }
}

// Accept `label` as none | str | array of str. Returns the internal id (used
// for results lookup + artifact filenames) and the raw label-name list.
#let _derive-label(label-opt, generated-prefix, counter-value) = {
  if label-opt == none {
    (id: generated-prefix + "-" + str(counter-value), names: (), generated: true)
  } else if type(label-opt) == str {
    (id: label-opt, names: (label-opt,), generated: false)
  } else if type(label-opt) == array {
    if label-opt.len() == 0 { panic("calepin.chunk: label list must not be empty") }
    for entry in label-opt {
      if type(entry) != str { panic("calepin.chunk: label entries must be strings") }
    }
    (id: label-opt.first(), names: label-opt, generated: false)
  } else {
    panic("calepin.chunk: label must be a string or an array of strings")
  }
}

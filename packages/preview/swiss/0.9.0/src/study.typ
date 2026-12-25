// Study blocks: theorem, definition, lemma, example and proof.
//
// The numbered ones are figures of their own kind, so a label on them can
// be referenced (@pythagoras gives "Theorem 3") and the name is translated.
// They share one counter or count each kind on its own (`theorem-counter`
// of the templates). Bold label, the body upright (no italic in this
// style); where the page has a margin column, the number hangs in it, as
// the heading numbers do.

#import "tokens.typ": theme, u
#import "components.typ": one-of, md, study-kinds
#import "longform.typ": layout, geometry, side-row
#import "i18n.typ": str-for

/// "shared" (default) | "separate": one counter for every kind, or one each.
#let theorem-counter = state("swiss-theorem-counter", "shared")

/// Check the setting and set it for the document.
#let set-theorem-counter(who, value) = {
  one-of(who, "theorem-counter", value, ("shared", "separate"))
  theorem-counter.update(value)
}

// The number of the n-th block of `kind`: n itself with separate counters,
// else its place among all numbered blocks of the document.
#let _number(kind, n) = context {
  if theorem-counter.get() == "separate" { return str(n) }
  let mine = query(figure.where(kind: kind))
  if n > mine.len() { return str(n) }
  let loc = mine.at(n - 1).location()
  str(query(selector.or(..study-kinds.map(k => figure.where(kind: k))).before(loc)).len())
}

#let _statement(key, title, body) = {
  let kind = "swiss-" + key
  if title != none and type(title) not in (str, content) {
    panic(key + ": title must be a text, e.g. title: \"Pythagoras\", got " + repr(title))
  }
  figure(
    kind: kind,
    supplement: context str-for(theme.get(), key),
    numbering: n => _number(kind, n),
    outlined: false,
    placement: none,
    caption: none,
    context {
      let t = theme.get()
      let label = text(weight: "bold", str-for(t, key))
      let num = text(weight: "bold", _number(kind, counter(figure.where(kind: kind)).get().first()))
      let name = if title != none [ (#md(title))]
      let hang = geometry(t, layout.get()).hang > 0pt
      if hang {
        side-row(t, num, [#label#name #body])
      } else {
        [#label #num#name #body]
      }
    },
  )
}

/// A theorem, numbered: `#theorem(title: "Pythagoras")[$a^2 + b^2 = c^2$] <pyth>`,
/// then `@pyth` gives "Theorem 1".
/// - title: none (default) | content, in brackets after the number
/// Example: #theorem(title: "Pythagoras")[$a^2 + b^2 = c^2$]
#let theorem(title: none, body) = _statement("theorem", title, body)

/// A definition, numbered like a theorem.
/// - title: none (default) | content
/// Example: #definition(title: "Grid")[A set of columns and rows that places the content.]
#let definition(title: none, body) = _statement("definition", title, body)

/// A lemma, numbered like a theorem.
/// - title: none (default) | content
/// Example: #lemma[If $a > b$ and $b > c$, then $a > c$.]
#let lemma(title: none, body) = _statement("lemma", title, body)

/// An example, numbered like a theorem.
/// - title: none (default) | content
/// Example: #example[The unit vectors are a basis of $RR^2$.]
#let example(title: none, body) = _statement("example", title, body)

/// A proof: the bold label, the text, a small square in ink at its end.
/// Example: #proof[By induction on $n$.]
#let proof(body) = context {
  let t = theme.get()
  let s = t.size.small * t.cap
  block(above: par.spacing, below: par.spacing, breakable: true,
    [#text(weight: "bold", str-for(t, "proof")) #body#h(0.5em)#box(width: s, height: s, fill: t.ink)])
}

// Formal statements (definitions, results, invariants), proofs, algorithms and callouts: the
// "in symbols" register of a document. Environments are figures, so `@label` refers to them.

#import "theme.typ": theme, web

// kind: (supplement, theme key of its colour)
#let environments = (
  definition: ([Definition], "definition"),
  lemma: ([Lemma], "result"),
  theorem: ([Theorem], "result"),
  proposition: ([Proposition], "result"),
  invariant: ([Invariant], "invariant"),
)

#let environment(kind) = (title: none, body) => figure(
  kind: kind,
  supplement: environments.at(kind).at(0),
  caption: title,
  body,
)
/// A numbered definition, `#definition(title: [...])[...] <def:x>`: a tinted box in the PDF, a
/// `<div class="ep-env ep-definition">` on the web.
#let definition = environment("definition")
/// A numbered lemma; see `definition`.
#let lemma = environment("lemma")
/// A numbered theorem; see `definition`.
#let theorem = environment("theorem")
/// A numbered proposition; see `definition`.
#let proposition = environment("proposition")
/// A numbered invariant: a property the method keeps at every step; see `definition`.
#let invariant = environment("invariant")

/// A proof or proof sketch, closed with a square.
#let proof(body) = context if web() {
  html.elem("div", attrs: (class: "ep-proof"))[_Proof._ #body #html.elem("span", attrs: (class: "ep-qed"))[∎]]
} else {
  block(breakable: true, above: 0.6em, below: 1em)[
    _Proof._ #body #h(1fr) $square$
  ]
}

/// A numbered algorithm, `#algorithm(caption: [...], pseudocode(lines)) <alg:x>`: between rules
/// in the PDF, a `<figure class="ep-algorithm" data-label="alg:x">` on the web, so a live figure
/// can light up its lines (see web/live.js).
#let algorithm(caption: none, body) = figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: caption,
  body,
)

// The figure's label as an attribute value, so a script on the page can find an algorithm (to
// highlight its lines) by the label the document gave it.
#let label-of(it) = if it.has("label") and it.label != none { str(it.label) } else { "" }

// Draws environments as tinted boxes and algorithms between rules; `report` installs it. In HTML
// they are a <div class="ep-env ep-{kind}"> and a <figure class="ep-algorithm">.
#let environment-rules(it) = context {
  if web() and type(it.kind) == str and it.kind in environments {
    html.elem("div", attrs: (class: "ep-env ep-" + it.kind), {
      html.elem("strong", attrs: (class: "ep-env-name"))[#it.supplement #it.counter.display(it.numbering)#if it.caption != none [ (#it.caption.body)].]
      [ ]
      it.body
    })
  } else if web() and it.kind == "algorithm" {
    html.elem("figure", attrs: (class: "ep-algorithm", data-label: label-of(it)), {
      html.elem("figcaption")[#html.elem("strong")[#it.supplement #it.counter.display(it.numbering)]#if it.caption != none [: #it.caption.body]]
      it.body
    })
  } else if type(it.kind) == str and it.kind in environments {
    let colour = theme().at(environments.at(it.kind).at(1))
    block(
      width: 100%,
      breakable: true,
      inset: (x: 10pt, y: 8pt),
      radius: 2pt,
      fill: colour.lighten(94%),
      stroke: (left: 2pt + colour),
      align(left)[
        #text(weight: "bold", fill: colour)[#it.supplement #it.counter.display(it.numbering)]#if it.caption != none [ (#it.caption.body)].
        #it.body
      ],
    )
  } else if it.kind == "algorithm" {
    // An algorithm is read as a whole, so it is never split across pages.
    block(
      width: 100%,
      breakable: false,
      stroke: (top: 0.8pt, bottom: 0.8pt),
      inset: (y: 6pt),
      align(left)[
        #text(weight: "bold")[#it.supplement #it.counter.display(it.numbering)]#if it.caption != none [: #it.caption.body]
        #line(length: 100%, stroke: 0.4pt)
        #it.body
      ],
    )
  } else {
    it
  }
}

/// A titled box for an aside, coloured by the theme entry `key`; `note`, `pitfall` and
/// `implementation` are callouts. On the web, an `<aside class="ep-callout ep-{key}">`.
#let callout(title, key, body) = context if web() {
  html.elem("aside", attrs: (class: "ep-callout ep-" + key))[#html.elem("strong")[#title.] #body]
} else {
  let colour = theme().at(key)
  block(
    width: 100%,
    breakable: true,
    inset: (x: 10pt, y: 8pt),
    radius: 2pt,
    fill: colour.lighten(92%),
    stroke: (left: 2.5pt + colour),
  )[#text(weight: "bold", fill: colour)[#title.] #body]
}
/// A callout for context the reader may want; `title` replaces "Note".
#let note(body, title: [Note]) = callout(title, "accent", body)
/// A callout for a trap an implementation or a reader can fall into.
#let pitfall(body, title: [Pitfall]) = callout(title, "danger", body)
/// A callout for engineering detail: how the code does it, and why.
#let implementation(body, title: [Implementation]) = callout(title, "implementation", body)

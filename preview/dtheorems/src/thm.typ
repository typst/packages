#import "counter.typ": thm-counter-get, thm-counter-step, thm-counters
#import "fmt.typ": *
#import "utils.typ": *

/// Numbered theorem environment.
/// #example(
/// ```
/// >>>#show: thm-rules
/// #thm(base: none)[Name][
///   #lorem(10)
/// ]
///
/// #thm(supplement: "Corollary", base: "Theorem")[
///   #lorem(7)
/// ]
/// ```,
/// mode: "markup",
/// )
/// -> figure
#let thm(
  /// Extra arguments.
  /// Positional arguments: see @thm.name.
  /// Named arguments: arguments passed to @thm.fmt.
  /// -> arguments
  ..args,
  /// Theorem body.
  /// -> content
  body,
  /// Theorem supplement.
  /// -> str | content
  supplement: "Theorem",
  /// Environment counter name.
  /// If ```typc auto```, defaults to @thm.supplement.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(
  ///   supplement: "Proposition",
  ///   counter: "Theorem",
  ///   base: none
  /// )[
  ///   #lorem(7)
  /// ]
  /// ```,
  /// mode: "markup",
  /// )
  /// -> str | auto
  counter: auto,
  /// Base counter name, whose numbering prefixes the theorem environment
  /// numbering.
  /// If ```typc "heading"```, use the heading counter.
  /// If ```typc none```, the theorem environment maintains a global count with no
  /// prefix.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(supplement: "Example", base: "Theorem")[
  ///   #lorem(4)
  /// ]
  /// ```,
  /// mode: "markup",
  /// )
  /// -> str | none
  base: "heading",
  /// Base level, determining the number of levels of the `base` numbering to
  /// use for the theorem environment numbering.
  /// If ```typc none```, all levels from the `base` numbering are used.
  /// Setting a base level higher than what the `base` provides will introduce zeros for padding.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(
  ///   supplement: "Sub-Sub-Theorem",
  ///   base: "Theorem",
  ///   base-level: 2
  /// )[
  ///   #lorem(12)
  /// ]
  /// ```,
  /// mode: "markup",
  /// )
  /// -> int | none
  base-level: none,
  /// Theorem name.
  /// If ```typc auto```, the first positional argument from
  /// @thm.args (if present) is chosen as the theorem environment's name.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(name: "Named", base: none)[
  ///   #lorem(4)
  /// ]
  /// #thm(base: none)[Also Named][
  ///   #lorem(8)
  /// ]
  /// ```,
  /// mode: "markup",
  /// )
  /// -> content
  name: auto,
  /// Theorem number.
  /// If ```typc auto``` (and @thm.numbering is not ```typc none```), the
  /// number is computed based on @thm.counter, @thm.base, @thm.base-level.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(number: $dagger dagger$)[
  ///   #lorem(5)
  /// ] <d-dag>
  ///
  /// Recall @d-dag.
  /// ```,
  /// mode: "markup",
  /// )
  /// -> content | auto | none
  number: auto,
  /// Theorem numbering style.
  /// If ```typc none```, numbering is suppressed.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #thm(supplement: "Remark", numbering: none)[
  ///   #lorem(5)
  /// ]
  /// ```,
  /// mode: "markup",
  /// )
  /// -> str | function | none
  numbering: "1.1",
  /// Label for being deferred to later, without appearing in the current position.
  /// If ```typc none```, the theorem is not deferred.
  /// If a label, the theorem is deferred and can be restated using this label.
  /// See @restate.
  /// -> label | none
  defer: none,
  /// Formatting function controlling the appearance of the theorem
  /// environment.
  /// It has for (named) arguments:
  /// - The body of the theorem: `body`.
  /// - A dictionary `info` with general information about the theorem
  ///   retrieved from the arguments of @thm. The keys are:
  ///   `name`, `numbering`, `supplement`, `counter`, `base`, `base-level` and `ref-fmt`.
  /// - The number of the theorem: `number`.\
  ///   #emoji.warning Should appear once and only once for the numbering to work well.
  /// - The extra named arguments passed to @thm.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #let thm-color = thm.with(
  ///   base: none,
  ///   fmt: (color: black, ..args) => {
  ///     [*#args.info.supplement~#args.number.*
  ///     #text(color, args.body)]
  ///   }
  /// )
  ///
  /// #thm-color[#lorem(15)]
  /// #thm-color(color: blue)[#lorem(7)]
  /// ```,
  /// mode: "markup",
  /// )
  /// -> function
  fmt: thm-fmt-block,
  /// Formatting function for references.
  /// It has for (named) arguments `info` and `number` as @thm.fmt.
  /// #example(
  /// ```
  /// >>>#show: thm-rules
  /// #let thm-ref-name = thm.with(
  ///   base: none,
  ///   ref-fmt: (..args) => {
  ///     [#args.info.name
  ///     (#args.info.supplement~#args.number)]
  ///   },
  /// )
  ///
  /// #thm-ref-name[Gauss][#lorem(17)] <gauss>
  ///
  /// By @gauss, ...
  /// ```,
  /// mode: "markup",
  /// )
  /// -> function
  ref-fmt: ref-fmt,
) = {
  let counter = if counter == auto {
    supplement
  } else {
    counter
  }

  let name = if name == auto {
    if args != none and args.pos().len() > 0 {
      args.pos().first()
    } else {
      none
    }
  } else {
    name
  }

  // Bundled general information
  // Passed to the different metadata and to the fmt function
  let thm-info = (
    name: name,
    numbering: numbering,
    supplement: supplement,
    ref-fmt: ref-fmt,
    counter: counter,
    base: base,
    base-level: base-level,
  )

  let (number, numbering) = {
    if number == none {
      (none, numbering)
    } else if number == auto {
      if numbering == none {
        (none, none)
      } else {
        // metadata to compute the number
        (
          metadata((
            kind: "thm-number-new",
            info: thm-info,
          )),
          id => metadata((
            kind: "thm-number-ref",
            id: id,
            info: thm-info,
          )),
        )
      }
    } else {
      // some user given content
      (number, _ => number)
    }
  }

  let body = fmt(body: body, number: number, info: thm-info, ..args.named())

  let fig = figure(
    kind: "thm",
    supplement: supplement,
    outlined: false,
    numbering: numbering,
    caption: name,
    body,
  )

  if defer != none { place(hide[#fig#defer]) } else { fig }
}

/// Restating function.
/// Restate the theorem referenced by a label (the theorem may be a deferred one).
/// A restate call should always be done *later* in the document
/// than the restated theorem.
/// -> context
#let restate(
  /// Label pointing to the theorem to restate.
  /// -> label
  label,
) = {
  show metadata: filter-metadata.with(kind: "thm-number-new", f: v => {
    metadata((kind: "thm-number-restate", info: v.info, label: label))
  })

  context query(label).first()
}

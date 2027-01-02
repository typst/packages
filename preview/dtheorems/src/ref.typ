#import "utils.typ": *
#import "counter.typ": *

#let resolve-number(numbering, id) = _numbering(
  numbering,
  ..thm-counters.final().at("all").at(int(id) - 1),
)

/// Show rule function for references.
/// It resolves the numbers where a metadata "thm-number-ref" has been inserted.
/// Also allow for the `@mylabel[!]`, `@mylabel[!!]` and `@mylabel[%]` syntax:
/// - `@mylabel[!]` displays the name of the theorem (or nothing if there is none)
/// - `@mylabel[!!]` displays the supplement of the theorem (e.g. `Theorem`)
/// - `@mylabel[%]` displays the number of the theorem, wthout the supplement
//
#let show-ref = body => {
  show ref: r => {
    if (
      r.element != none
        and r.element.func() == figure
        and r.element.kind == "thm"
    ) {
      if r.supplement == [!] {
        show metadata: filter-metadata.with(
          kind: "thm-number-ref",
          f: v => v.info.name,
        )
        ref(r.target, supplement: none)
      } else if r.supplement == [!!] {
        show metadata: filter-metadata.with(
          kind: "thm-number-ref",
          f: v => v.info.supplement,
        )
        ref(r.target, supplement: none)
      } else if type(r.supplement) == content {
        show metadata: filter-metadata.with(
          kind: "thm-number-ref",
          f: v => context resolve-number(v.info.numbering, v.id),
        )
        let ref = ref(r.target, supplement: none)
        if r.supplement == [] {
          ref
        } else {
          [#r.supplement~#ref]
        }
      } else if r.supplement == auto {
        // a bit hacky: is set to auto when figure.supplement is set to something (here it's always "thm")
        show metadata: filter-metadata.with(kind: "thm-number-ref", f: v => {
          context (v.info.ref-fmt)(
            info: v.info,
            number: resolve-number(v.info.numbering, v.id),
          )
        })
        ref(r.target, supplement: none)
      } else {
        r
      }
    } else {
      r
    }
  }
  body
}

/// Customise the appearance of a reference to a theorem.
/// -> content
#let custom-ref(
  /// Label of the reference.
  /// -> label
  label,
  /// Formatting function for the reference. Takes 3 positional arguments:
  /// - the supplement,
  /// - the number,
  /// - and the name.
  /// -> function
  fmt: (supplement, number, name) => [#supplement~#number],
) = {
  let supplement = ref(label, supplement: [!!])
  let number = ref(label, supplement: [])
  let name = ref(label, supplement: [!])
  fmt(supplement, number, name)
}

// /// Remove the links of the reference.
// /// NOT WORKING
// #let no-link-ref(body) = {
//   // show ref: it => it.body
//   // show ref: r => repr(r)
//   body
// }

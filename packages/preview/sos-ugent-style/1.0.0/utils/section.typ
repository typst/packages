// A 'section' is a template specific interpretation of what happens when you
// enter a specific part of a document, i.e. the preface, body, annex, ...
// Templates need to export some function for this, since this cannot be tied
// to some other Typst element (otherwise templates could apply it as show-rules).
//
// Example usage in template:
// `TODO`
// Before entering the specified section in an end-user document:
// `#show: my-template.section.with("body")`
// or any other template specific string
//
// Typically, these rules also update some state like resetting the page count.

// *REMARK FOR TEMPLATE DEVELOPERS*:
// Normally, users only enter a specific section once, but this should also be
// advertised by the template. This because state is reset.
// Since the new 'subfile' structure, there is no big need anymore to use the
// trapdoor implementation[^1], but it is still available in any case.
//
// In all cases, the show-rule implementations need some care:
// - Only add deviations from the main template, choose good defaults there.
//   For example, headers can change depending on the section, but they should
//   all be blue (which is programmed in the main template).
// - These sections apply to the complete document thereafter. Hence, the last
//   section will probably need to counteract the effects of the previous
//   sections...
//   Hopefully improvements can be made in the future to make it easier to
//   implement show-rules from A to B only (without resorting to encapsulating
//   the complete section in a scope, with indentation and everything?).
// - It might be waaaay more efficient (and less error-prone) to just ask your
//   users to scope sections and apply a show rule within this scope.
//   The minor ergonomic inconvenience might actually not be worth this whole
//   module... Time will tell.
//
// [^1]: This allows users to enter the section multiple times, with only the
// first entry really having an effect.

/// Usage: `#show: section.with("body")` before entering the specified section
/// Idempotent if already in the specified section.
/// ~~For projects using the 'subfile' structure.~~
// *REMARK FOR DEVELOPERS*: this is done by taking care that these section-rules
// are themselves idempotent! show-set rules should normally be idempotent, but
// e.g. counter updates should be guarded by context expressions!
// For example, use `state("section").get() == "...-activate"` as guard when needed.
// Because context blocks should be kept small, the concern of using these
// contextual guards is pushed on developers. Due to this, these section-rules
// are probably different from those in single-use-section!
#let idempotent-trapdoor(next) = {
  // return the update function
  (current) => {
    let next-act = next + "-activate"
    if current == next-act or current == next {
      next
    } else {
      next-act // Active phase, only entered once, even with multiple ugent-section calls
    }
  }
}
#let trapdoor-section(trapdoor: true, ..section-rules, section, body) = {
  assert.eq(0, section-rules.pos().len(), message: "section-rules can only contain named arguments")

  if trapdoor {
    state("section").update(idempotent-trapdoor(section))
  }
  show: section-rules.at(section, default: (_) => panic(
    "Section " + section + " not recognized! " +
    "Should be 1 of: " + repr(section-rules.named().keys())
  ))
  if trapdoor {
    state("section").update(idempotent-trapdoor(section))
  }
  body
}

// section-rules is an arguments dict from string to show rule for that section
#let single-use-section(..args) = {
  // Make section rules made for trapdoor sections compatible with single-use-sections
  // (obviously not the other way around!)
  state("section").update(args.at(0) + "-activate")
  trapdoor-section(..args, trapdoor: false)
}

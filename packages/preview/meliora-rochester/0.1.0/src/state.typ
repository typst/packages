// Document-wide settings shared between the template function and the
// content functions the author calls in the body.

#import "compat.typ"

/// The resolved `compat` switches (see `compat.typ`).
#let compat-switches = state("meliora-rochester-compat", compat.defaults)

/// The font families in use, so text show rules can recognize monospaced text.
#let font-families = state("meliora-rochester-fonts", none)

/// Whether the appendix has started (chapters are lettered from then on).
#let in-appendix = state("meliora-rochester-appendix", false)


/// The current chapter's number as printed: 1, 2, ... or A, B, ... in the
/// appendix. Call in context.
#let chapter-number() = {
  let pattern = if in-appendix.get() { "A" } else { "1" }
  numbering(pattern, counter(heading).get().first())
}

/// The chapter number at a location, as printed.
#let chapter-number-at(location) = {
  let pattern = if in-appendix.at(location) { "A" } else { "1" }
  numbering(pattern, counter(heading).at(location).first())
}

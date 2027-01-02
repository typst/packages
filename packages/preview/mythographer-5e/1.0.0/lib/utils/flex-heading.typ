// Thanks: https://forum.typst.app/t/how-to-use-different-text-in-outline-and-actual-heading/3093
#let in-outline = state("in-outline", false)

/// A heading title with a long form, shown in the text, and a short form,
/// shown in the outline and in the footer.
///
/// It is a labelled metadata, displayed by `show-flex-heading` (installed by
/// `dnd-template`), so that code can still read the short form from a
/// heading's body (see `short-title`).
///
/// Example: `== #flex-heading[Chapters (`==`)][Chapters]`
#let flex-heading(long, short) = [#metadata((long: long, short: short))<flex-heading>]

/// Show rule for `<flex-heading>`: the long form, or the short one inside the
/// outline.
#let show-flex-heading(it) = context if in-outline.get() { it.value.short } else { it.value.long }

/// `body` with every flex-heading replaced by its short form.
#let short-title(body) = {
  if type(body) != content {
    body
  } else if body.func() == metadata and body.at("label", default: none) == <flex-heading> {
    body.value.short
  } else if body.has("children") {
    body.children.map(short-title).join(default: [])
  } else {
    body
  }
}

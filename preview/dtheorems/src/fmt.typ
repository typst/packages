/// Default formatting function for theorem environments, wrapping everything in a block.
/// Intended for use in @thm.fmt.
/// Named arguments from @thm.args can override all of the arguments below;
/// any remaining named arguments are passed to the block.
/// Blocks have ```typc width: 100%``` set by default.
/// #example(
/// ```
/// >>>#show: thm-rules
/// #thm(
///   base: none,
///   fmt: thm-fmt-block,
///   title-fmt: x => strong(smallcaps(x)),
///   separator: [\ ],
///   stroke: (left: 1pt),
///   inset: (x: 0.7em, y: 0.2em)
/// )[Special][
///   #lorem(16)
/// ]
/// ```,
/// mode: "markup",
/// )
///
/// -> content
#let thm-fmt-block(
  /// Theorem information. A dictionary with the following keys
  /// - name
  /// - numbering
  /// - supplement
  /// - ref-fmt
  /// - counter
  /// - base
  /// - base-level
  /// See @thm.fmt for details.
  /// -> dictionary
  info: (:),
  /// Body of the theorem.
  /// -> content
  body: none,
  /// Number of the theorem.
  /// Should be used once and only once for the numbering to work correctly.
  /// To display more than once the theorem number, one can use a reference with the [] supplement.
  /// -> content
  number: none,
  /// Formatting for the environment name.
  /// -> function
  name-fmt: x => [(#x)],
  /// Formatting for the environment title (head and number).
  /// -> function
  title-fmt: strong,
  /// Formatting for the environment body.
  /// -> function
  body-fmt: emph,
  /// Separator between title and body.
  /// -> content
  separator: [*.* ],
  /// Named arguments for the block.
  ..block-args,
) = {
  let name = if info.name != none {
    [ #name-fmt(info.name)]
  } else {
    none
  }

  let title = info.supplement
  if number != none {
    title += [ #number]
  }
  title = title-fmt(title)
  let body = body-fmt(body)
  return block(
    width: 100%,
    ..block-args,
    [#box[#title]#name#separator#body],
  )
}

/// Default reference formatting function.
#let ref-fmt(
  /// Theorem information.
  /// See @thm.fmt for details.
  /// -> dictionary
  info: (:),
  /// Number of the theorem.
  /// -> content
  number: none,
) = [#info.supplement~#number]

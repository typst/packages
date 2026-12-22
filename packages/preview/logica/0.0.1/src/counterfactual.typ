// Axis-centering approach inspired by egreg's answer:
// https://tex.stackexchange.com/questions/139546/is-there-a-logic-symbol-for-counterfactuals

/// Combines a modal shape and a right arrow with relation spacing.
///
/// - shape (symbol): The shape before the arrow.
/// - overlap (length): How far the arrow overlaps the shape.
/// -> content
#let counterfactual(shape, overlap) = math.class("relation", {
  // Center the shape on the math axis; suppress spacing inside the composite.
  math.class("normal", math.class("large", shape))
  h(-overlap)
  math.class("normal", sym.arrow.r)
})

/// Lewis would-counterfactual, composed from □ and → with relation spacing.
///
/// #example(`$ A Boxright B $`)
#let Boxright = counterfactual(sym.square, 0.14em)

/// Lewis might-counterfactual, composed from ◇ and → with relation spacing.
///
/// #example(`$ A Diamondright B $`)
#let Diamondright = counterfactual(sym.diamond, 0.16em)

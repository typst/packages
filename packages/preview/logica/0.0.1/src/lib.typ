/// Extends Typst with logic notation and optional shorthands.
///
/// #example(`$ Box phi -> Diamond phi $`)

/* Modal notation */

/// Modal necessity.
///
/// #example(`$ Box phi $`)
#let Box = sym.square

/// Modal possibility.
///
/// #example(`$ Diamond phi $`)
#let Diamond = sym.diamond

/* Logical relations */

#import "turnstile.typ": turnstile

/// Fish-hook notation for strict implication.
///
/// #example(`$ phi strictif psi $`)
#let strictif = symbol("⥽")

/* Additional notation */

/// Falsity.
///
/// #example(`$ falsum -> phi $`)
#let falsum = sym.bot

/// Truth.
///
/// #example(`$ phi -> verum $`)
#let verum = sym.top

/// Logical NAND.
///
/// #example(`$ phi nand psi $`)
#let nand = sym.arrow.t

/// Logical NOR.
///
/// #example(`$ phi nor psi $`)
#let nor = sym.arrow.b

/// Traditional tilde negation (∼), with ordinary-symbol spacing.
///
/// #example(`$ oldneg phi $`)
#let oldneg = math.class("normal", sym.tilde.op)

#import "corner.typ": corner

// Axis-centering approach inspired by egreg's answer:
// https://tex.stackexchange.com/questions/139546/is-there-a-logic-symbol-for-counterfactuals

/// Combines a modal shape and a right arrow with relation spacing.
///
/// - shape (symbol): The shape before the arrow.
/// - overlap (length): How far the arrow overlaps the shape.
/// -> content
#let _counterfactual(shape, overlap) = math.class("relation", {
  // Center the shape on the math axis; suppress spacing inside the composite.
  math.class("normal", math.class("large", shape))
  h(-overlap)
  math.class("normal", sym.arrow.r)
})

/// Lewis would-counterfactual, composed from □ and → with relation spacing.
///
/// #example(`$ A Boxright B $`)
#let Boxright = _counterfactual(sym.square, 0.14em)

/// Lewis might-counterfactual, composed from ◇ and → with relation spacing.
///
/// #example(`$ A Diamondright B $`)
#let Diamondright = _counterfactual(sym.diamond, 0.16em)

#import "shorthands.typ": logica-shorthands

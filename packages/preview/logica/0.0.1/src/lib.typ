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

#import "counterfactual.typ": Boxright, Diamondright

#import "shorthands.typ": logica-shorthands

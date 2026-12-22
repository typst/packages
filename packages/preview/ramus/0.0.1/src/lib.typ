/// Typeset semantic tableaux (truth trees) with nested lists.
#import "tableau.typ": tableau
#import "parse.typ": world

/// Marks an open branch. Use in math as `$p \ open$` or after a formula as `#open`.
#let open = sym.circle.small

/// Marks a closed branch. A closure can cite lines, e.g. `#closed (2,3)`.
#let closed = sym.times

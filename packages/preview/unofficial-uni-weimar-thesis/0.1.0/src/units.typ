// Numbers and units from the package zero. `weimar-thesis` sets their format.

#import "@preview/zero:0.7.1" as zero: num, zi

/// A unit with or without a number, e.g. `quan("3.5 kN/cm^2")`. The box prevents
/// line breaks within the unit.
#let quan(..args) = box(zero.quan(..args))

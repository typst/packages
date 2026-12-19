/// Enables optional logic shorthands within the supplied content.
///
/// Use with `#show: logica-shorthands` or call directly for a local scope.
/// Disable a group with `#show: logica-shorthands.with(modal: false)` or
/// `#show: logica-shorthands.with(turnstiles: false)`.
///
/// You can use the following shorthands:
///
/// Modal (`modal: true`):
/// - `$[]$` renders as $square$
/// - `$<>$` renders as $diamond$
///
/// Turnstiles (`turnstiles: true`):
/// - `$|||-$` renders as $#symbol("⊪")$
/// - `$||!-$` renders as $forces.not$
/// - `$||-$` renders as $forces$
/// - `$||!=$` renders as $#symbol("⊯")$
/// - `$||=$` renders as $#symbol("⊫")$
/// - `$|!-$` renders as $tack.r.not$
/// - `$|-$` renders as $tack.r$
/// - `$|!=$` renders as $tack.rr.not$
/// - `$|=$` renders as $tack.rr$
///
/// - modal (bool): Whether to enable modal shorthands (`[]`, `<>`).
/// - turnstiles (bool): Whether to enable turnstile shorthands (`|-`, `|=`, etc.).
/// - body (content): Content to transform.
/// -> content
#let logica-shorthands(modal: true, turnstiles: true, body) = {
  let rules = (
    ..(if modal {
      (
        // Modal operators.
        ($[]$, sym.square),
        ($<>$, sym.diamond),
      )
    } else { () }),
    ..(if turnstiles {
      (
        // Three vertical strokes.
        ($|||-$, symbol("⊪")),

        // Two vertical strokes.
        ($||!-$, sym.forces.not),
        ($||-$, sym.forces),
        ($||!=$, symbol("⊯")),
        ($||=$, symbol("⊫")),

        // One vertical stroke.
        ($|!-$, sym.tack.r.not),
        ($|-$, sym.tack.r),
        ($|!=$, sym.tack.rr.not),
        ($|=$, sym.tack.rr),
      )
    } else { () }),
  )

  if rules.len() == 0 {
    return body
  }

  import "@preview/quick-maths:0.2.1": shorthands
  show: shorthands.with(..rules)
  body
}

/// Direct zine API.
///
/// Strokes, panels and~linear‑space coordinates:
///
/// ```
///  ┌───────┬───────┬───────┬───────┐ ← (trim stroke)
/// ⁷|      ⁶|      ⁵|      ⁴|      ³|
///  |   6   |   5   |   4   |   3   |
///  |       |       |       |       |
///  ├───────┼──(cut stroke)─┼───────┤ ← (centerline stroke)
///  |⁷     ⁸|⁰      |¹      |²      |³
///  |   7   |   0   |   1   |   2   |
///  |  back | front |       |       |
///  └───────┴───────┴───────┴───────┘
///                          ⬑ (fold stroke)
/// ```

#import "layout.typ"
#import "render.typ": layout-strokes, panel-hint, place-spans

/// Get~the~size of~one~zine panel at~current location in~the~document.
///
/// Returns a~dictionary with~keys `width` and~`height`.
///
/// -> dictionary
#let panel-size() = layout.panel-size-state.get()

/// Create zines from~content.
///
/// Fragments are~by~default laid~out counterclockwise around the~page, from~front to~back.
/// Change the~first panel placed with `start-at`.
/// Change `direction` and~`flip` to~change how~the~zine is~laid~out.
///
/// Fragments are~by~default laid~out automatically in~panel‑sized boxes (1~fragment = 1~panel).
/// If~`freeform` is~`true` fragments are~laid out~continuously using their~inherent size.
/// This~way you~can~for~example have~the~front and~back cover as~one continuous page
/// or~create continuous centerfolds.
///
/// - fragments (arguments): Pass `content` positionally.
/// - direction (direction): Pass `ltr`, `rtl`, `ttb`, or~`btt` to~control the~layout direction.
///   Horizontal axis directions are~for~portrait zines, vertical axis for~landscape ones.
///   The~start side of~the~direction is~where the~spine will~be when~looking at~the~front cover.
/// - flip (bool): Controls on~which side of~the~pages the~centerline fold will~end~up.
/// - freeform (bool): By~default (`false`) fragments will~be~wrapped in~panel‑sized boxes.
///   When~this~is~overridden with~`true`, fragments are~laid~out according to~their inherent sizes.
/// - start-at (int): Offset the~first panel placed.
/// - stroke (stroke, none): Zine strokes setup. This~can~be:
///   - `none` for~no~strokes.
///   - any `stroke` to~apply it~around all~panels.
///   - `dictionary` where the~above values can~be~assigned to:
///     - `trim` The~outside trim stroke just inside the~page margins.
///     - `fold` The~three short fold lines.
///     - `centerline` The~one long fold line.
///     - `cut` The~line along the~centerline that~should be~cut.
///     - `rest` The~default value for~all of~the~above that~are~not~specified.
/// - strokes-back (bool): Place strokes on~a~second page for~two‑sided printing.
///
/// -> content
#let zine(
  ..fragments,

  direction: ltr,
  flip: false,
  freeform: false,
  start-at: 0,

  strokes-back: false,
  stroke: 0.5pt + black.transparentize(90%),
) = {
  let fragments = fragments.pos()

  // Render zine pages.
  layout.panel-layout(direction, panel-size => {
    // Convert fragments to measured spans.
    let spans = (
      if fragments.len() == 0 {
        // Show panel hints if no fragments are given.
        layout.fragments-paged(..range(8).map(it => panel-hint(it)), panel-size: panel-size)
      } else if not freeform {
        layout.fragments-paged(..fragments, panel-size: panel-size, start: start-at)
      } else {
        layout.fragments-continuous(
          ..fragments,
          direction: direction,
          panel-size: panel-size,
          start: start-at,
        )
      }
    )

    // Place spans.
    place-spans(spans, direction, flip, panel-size)
  })

  // Render strokes.
  layout-strokes(stroke, direction: direction, back-facing: strokes-back)
}

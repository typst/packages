/// Author zines from~Typst~documents.

#import "preview.typ": preview
#import "zine/zine.typ": panel-size, zine

/// Document template for~authoring zines.
///
/// Typical use:
///
/// ```typ
/// #set page(/* Set up combined page. */)
///
/// #show: template(
///   // pdf: "main.pdf", // Uncomment this line after building the PDF.
/// )
///
/// #set page(/* Set up individual pages. */)
///
/// // Write your document content here as you normally would.
/// ```
///
/// `main.pdf` in~this~example is~the~output from~building this~document.
/// In~this~setup the~laid~out zine is~on~the~first page of~the~PDF and~individual pages follow.
/// You~always need~to~build your~document twice in~row after making changes to~get a~complete PDF.
///
/// By~default `pdf` is~`none`, rendering a~blank zine with~page hints.
///
/// - pdf (path, dictionary, none): PDF~file to~lay~out. This~can~be one~of:
///   - `none` to~render template hints. _(default)_
///   - `path("path-to-your-file.pdf")` to~lay~out.
///   - `dictionary` of~the~following:
///     - `path` The~path to~your PDF~file or~`none` by~default.
///     - `fit` How~to~fit the~pages to~panels (`"contain"`, `"cover"`, `"stretch"`)
///       or~`none` to~use~inherent sizes.
///     - `start` The~1‑indexed PDF page to~start the~layout~on.
///       Overrides default `auto` where `start` is~either~2 or~3 if~`strokes-back` is~`true`.
///     - `pages` The~number of~pages to~lay~out.
///       Overrides default `auto` detection of~PDF page count.
/// - direction (direction): Pass `ltr`, `rtl`, `ttb`, or `btt` to control the layout direction.
///   Horizontal axis directions are for portrait zines, vertical axis for landscape ones.
///   The start side of the direction is where the spine will be when looking at the front cover.
/// - flip (bool): Controls on~which side of~the~pages the~centerline fold will~end~up.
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
#let template(
  pdf: none,
  direction: ltr,
  flip: false,
  start-at: 0,
  stroke: 0.5pt + black.transparentize(90%),
  strokes-back: false,
) = doc => [
  #page[
    #preview(
      pdf: pdf,

      direction: direction,
      flip: flip,
      start-at: start-at,

      strokes-back: strokes-back,
      stroke: stroke,
    )
  ]

  #context {
    let size = panel-size()

    // Set page size and reset rest to defaults where possible.
    set page(
      width: size.width,
      height: size.height,

      background: none,
      binding: auto,
      bleed: (:),
      columns: 1,
      fill: auto,
      flipped: false,
      footer: auto,
      footer-descent: 30% + 0pt,
      foreground: none,
      header: auto,
      header-ascent: 30% + 0pt,
      margin: auto,
      number-align: center + bottom,
      numbering: none,
      supplement: auto,
    )

    doc
  }
]

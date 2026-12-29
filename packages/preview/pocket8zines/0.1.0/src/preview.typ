/// Preview PDF~file as~a~zine.

#import "pdf.typ": get-page-count
#import "zine/zine.typ": zine

/// Decode `pdf`~argument from~different forms.
#let decode-pdf-argument(value, strokes-back: false) = {
  if type(value) != dictionary {
    return decode-pdf-argument(
      (path: value),
      strokes-back: strokes-back,
    )
  }

  let path-value = value.at("path", default: none)

  let fit-value = value.at("fit", default: none)

  let start-value = value.at("start", default: auto)
  let start-value = if start-value != auto { start-value } else { if strokes-back { 3 } else { 2 } }

  let pages-value = value.at("pages", default: auto)
  let pages-value = if pages-value != auto { pages-value } else {
    let pages = if path-value == none { 0 } else { get-page-count(path-value) }
    calc.max(0, pages + 0 - (start-value - 1))
  }

  return (
    path: path-value,
    fit: fit-value,
    start: start-value,
    pages: pages-value,
  )
}

/// Create zines from~PDF~files.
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
///
/// -> content
#let preview(
  pdf: none,
  direction: ltr,
  flip: false,
  start-at: 0,
  stroke: 0.5pt + black.transparentize(90%),
  strokes-back: false,
) = {
  let pdf = decode-pdf-argument(pdf, strokes-back: strokes-back)

  let freeform = pdf.fit == none
  let page-count = if freeform { pdf.pages } else { calc.min(8, pdf.pages) }

  let preview-page(page) = {
    let args = if freeform { (:) } else { (width: 100%, height: 100%, fit: pdf.fit) }
    image(pdf.path, ..args, page: page + pdf.start)
  }

  zine(
    ..if pdf == none { () } else { range(page-count).map(i => preview-page(i)) },

    direction: direction,
    flip: flip,
    freeform: freeform,
    start-at: start-at,

    strokes-back: strokes-back,
    stroke: stroke,
  )
}

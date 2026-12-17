// Page geometry and running head.

#import "metrics.typ": *

/// The page number, set flush right on the running head's baseline.
#let running-head = context {
  set text(..text-size("normal"))
  align(right, counter(page).display())
}

/// Page settings shared by every page. The content area starts
/// `top-overhang` above LaTeX's text area; see `metrics.typ`.
#let page-settings = (
  paper: paper,
  margin: (
    left: margin-left,
    right: 8.5in - margin-left - text-width,
    top: text-top - top-overhang,
    bottom: 11in - text-top - text-height,
  ),
  header: running-head,
  header-ascent: text-top - top-overhang - head-baseline,
  footer: none,
)

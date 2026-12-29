// Public API (unconfigured)

#import "@preview/sos-ugent-style:1.0.0": *

// Show rules
#import "style.typ": (
  ugent-ingproject-style as style,
  ugent-section as section,
  subfile,
  subfile-default-template,
)

// Functions that produce content
#import "elements.typ": (
  titlepage,
)

// Subfiles
#let subfile = subfile.with(
  configured-api: (
    style: style,
    titlepage: titlepage,
  ),
)

// Public API (unconfigured)

#import "@preview/sos-ugent-style:1.0.0": (
  glossary,
  i18n,
  utils,
)

// Show rules
#import "style.typ": (
  ugent-thesis-style as style,                     // entry point
  // Use: `show: ugent.section.with("preface")`
  ugent-section as section,                        // enter preface/body/annex
  subfile,
  subfile-default-template,
)

// Functions that produce content
#import "elements.typ": (
  ugent-titlepage as titlepage,
  ugent-abstract-info as abstract-info,
)

#let subfile = subfile.with(
  configured-api: (
    style: style,
    titlepage: titlepage,
  ),
)

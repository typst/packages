// Public API (unconfigured)

// TODO: improve (check also sos-ugent-thesis)

// Show rules
#import "style.typ": (
  ugent-doc-style as style,
  ugent-doc-style-enhanced as style2,
  font-default,
)
#import "section.typ": (
  ugent-section as section,
)

// TODO: decent titlepage and API cleanup
#import "@preview/sos-ugent-style:1.0.0": modules
#import modules.styling.cover: ugent-cover-layout-page as titlepage

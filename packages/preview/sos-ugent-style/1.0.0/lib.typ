/// Usage:
/// `#import "@preview/sos-ugent-style:1.0.0" as ugent`
/// `#show: ugent.poster-template.with(...)`
#import "src/ugent-poster.typ" as poster: ugent-poster-template as poster-template

#import "src/styling/elements.typ": ugent-glossary as glossary
/// Proprietary UGent font, only use as UGent staff for UGent purposes. See fonts/README.md
#let font-panno = "UGent Panno Text"
#import "src/styling/colors.typ" as colors
#import "logos/logo.typ" as logo


// Some submodules are lazy loaded
/// Usage (different ways, according to preference):
/// #import "@preview/sos-ugent-style:1.0.0" as ugent: utils.todo
/// #import ugent.utils.glossy(): *
/// #import todo(): *
/// The brackets are to execute the function, it returns the module
#import "utils/lib.typ" as utils
#import "src/i18n.typ"


/// There should be no need to access anything except the exported functions.
/// If you still have some advanced use-case, use `ugent.modules.styling.elements.special-function`
// TODO: improve and stabilise this temporary API
#let modules = (
  styling: (
    elements: { import "src/styling/elements.typ"; elements },
    // Everything related to covers, should you feel a need to customize
    cover:    { import "src/styling/cover.typ";    cover },
  ),
  utils: (
    smart-referencing: { import "src/utils/smart-referencing.typ"; smart-referencing },
    links: { import "src/utils/links.typ"; links },
  ),
)

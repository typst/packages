// cmpd-nums example — compound numbering for text and figures.
//
// Run from this directory:  typst compile example.typ
// (once published, the @preview import resolves; before publication, swap
//  "@preview/cmpd-nums:0.2.1" for a local deployment to test.)

#import "@preview/cmpd-nums:0.2.1": *

// One-call setup: load the YAML label file, build every dictionary
// internally, and hand back only what the document flow needs — the
// symbol for text labels, a figure function pre-configured with the
// (internal) flattened dictionary, and the show rule that renders the
// symbols as bold text.
#let (c, cmpd, image-replace-dict, setup-cmpd-nums) = compound-init(
  path("example-cmpd-numbers.yaml"),
  // main-key: "main",    // OPTIONAL: family-number key in the YAML (default "main")
  // separator: "##",     // OPTIONAL: placeholder delimiter in SVG images (default "##")
  image-settings: (      // OPTIONAL: forwarded to image() via ..args
    width: 90%,
  ),
)
#show: setup-cmpd-nums

#set page(width: 420pt, margin: 2cm)
#set text(size: 11pt)

// The sections below demonstrate the full dictionary set and the other
// builders; load those once for the demos (the simple init above keeps
// only what the document flow itself needs).
#let labels = yaml("example-cmpd-numbers.yaml")
#let CompoundNumbers = labels.CompoundNumbers
#let GeneralProcedures = labels.GeneralProcedures
#let (cmpd-bold, flattened, flattened-bold, map, _) = create-compound-dictionaries(CompoundNumbers)

= Compound labels in the text (using symbols dictionary - preferred)

Compound #c.RBpin, and its variant #c.RBpin.bicy can be numbered and called in the text conveniently. 
The radical #c.Rad.Cp, catalyst #c.catBNPhth, and simple entries #c.B2cat2 and #c.NHPI_DA can also be reported.

= Two representations of every label: symbols vs formatted content

The aggregate returns the same labels in two forms. They differ in what
they hold, what they need to render, and when to prefer each.

*Symbols (`c`) — preferred for text.* Every label is a symbol variant;
an inherited sub-label such as the bicy member of #c.RBpin is reachable
as a single token, #c.RBpin.bicy, keeping family number and sub-label
together. Advantages: compact source, consistent typography, and no risk
of separating a label from its family. Cost: the document applies
`#show: setup-cmpd-nums` once so the private-use codepoints render as
bold text.

*Formatted content (`cmpd-bold`) — maximum compatibility.* Every value
is plain bold markup (`strong()`), i.e. ordinary content that renders
anywhere with nothing configured — handy in contexts where the symbol
rule does not reach, or whenever you want proof that the labels are just
text. Trade-off: family members stay separate pieces (main "2", bicy
"k"), so an inherited label must be composed by hand leading to a more verbose source file.

The same label "2k" through each representation:

- via the preferred symbol, one token: #c.RBpin.bicy
- via formatted content, composed from its pieces: #cmpd-bold.RBpin.main#cmpd-bold.RBpin.bicy

= Building each dictionary independently

The aggregate above is defined by these builders; each one can also be used
on its own:

- bold-dict: #bold-dict(CompoundNumbers).B2cat2 (bold "5")
- flattened-dict: #flattened.RBpin.bicy is written #flattened.RBpin.bicy
- flattened-bold-dict: feeds the symbol (not shown)
- compound-symbol: returns the (map, symbol) pair used above

= Replacing labels in an SVG figure

Given a sample SVG image with label placeholders (delimited, for example,
by `##`):

#image(path("figure.svg"), width: 90%)

Replacement runs on the SVG string, so the dictionary feeding it must
hold plain strings — the plain flattened dictionary, which
`compound-init` keeps internal precisely for this purpose. (Calling
`image-replace-dict-base` directly, that means passing `flattened`, not the
bold variant whose content `str.replace` rejects:)

- `flattened.RBpin.bicy` → #repr(flattened.RBpin.bicy) (a string: accepted)
- `flattened-bold.RBpin.bicy` → #repr(flattened-bold.RBpin.bicy) (content: rejected)

The `image-replace-dict` function returned by `compound-init` (an
`image-replace-dict-base` pre-configured via `.with()` with the internal
flattened dictionary and the `image-settings` above) replaces the
placeholders (`##RAE##` → "1", `##RBpin##` → "2", `##B2cat2##` → "5",
`##RAE.bicy##` → "2k"):

#image-replace-dict(path("figure.svg"))

Pass a `path()` created in your document so the file resolves relative to
your document (plain strings would resolve relative to the package
directory).

= One YAML, one source of truth for many lists of labels beyond compound numbers

Other label lists — such as GeneralProcedures — can live in the same YAML
file. Flat label lists are valid input for figure replacement and for
reshikist's cmpd-dict option, so a single YAML file drives compound numbers in the text,
general procedure letters, and compound numbers in figures across all the documents in a project (i.e.: manuscript and SI files):

#let gp = flattened-dict(GeneralProcedures)
General Procedure #gp.RBcat was applied using compound #c.RAE.Cy and bis(catecholato)diboron (#c.B2cat2).

In contrast General Procedure #gp.methylene_cBu was applied to obtain compound #c.RBpin.Cp in high yield.
// cmpd-nums — the recommended minimal setup.
//
// One compound-init call configures everything. Filler prose comes from
// Typst's lorem() (argument = word count) with label calls woven in; a
// captioned figure wrapper and a section/subsection pair show labels
// working in every text context. Compound labels enter the document in
// ascending numeric order of their "main" number (the order-of-first-
// appearance convention used in papers); repeated calls show labels being
// reused downstream.
//
// Run from this directory:  typst compile example-recommended.typ
// (before publication, swap "@preview/cmpd-nums:0.2.1" for a local
//  deployment to test.)

#import "@preview/cmpd-nums:0.2.1": *

// c: symbols for labels in the text; cmpd: the plain flattened compound
// dictionary — feed it to reshikist as its cmpd-dict (e.g.
// chem-image.with(cmpd-dict: cmpd)) to replace the same ##key##
// placeholders in reshikist-rendered figures; image-replace-dict:
// pre-configured figure replacement; setup-cmpd-nums: the show rule.
#let (c, cmpd, image-replace-dict, setup-cmpd-nums) = compound-init(
  path("example-cmpd-numbers.yaml"),
  image-settings: (
    width: 90%, // forwarded to image() via ..args
  ),
)
#show: setup-cmpd-nums


= Recommended implementation

#lorem(20) Compound #c.RAE reacted with #c.RBpin under #c.RBcat catalysis;
the bicy variant #c.RBpin.bicy behaved analogously, and the radical
#c.Rad.Cp added across the alkene after workup with #c.B2cat2 proved
routine. #lorem(20)

#figure(
  image-replace-dict(path("figure.svg")),
  caption: [Reaction scheme: substrate #c.RAE and reagent #c.RBpin under
    #c.B2cat2 give product #c.RAE.bicy.],
)

#lorem(20) Recycling the mother liquor of #c.RAE gave a second crop of
#c.RAE.bicy, and unreacted #c.RBpin was recovered by filtration. The
boryl #c.boryl served as the stoichiometric partner and #c.IP as the
initiator; with catalyst #c.catBNPhth the sequence closed cleanly.
#lorem(20)

= Results and discussion

#lorem(20) The phthalimide #c.PhthNH behaved as a competent mediator
throughout the campaign. #lorem(20)

== Scope and limitations

#lorem(20) Substrates bearing #c.catBBOH2 tolerated the conditions,
whereas #c.cat.H2 variants did not; #c.B2cat2 remained recoverable in
both cases. #lorem(20)
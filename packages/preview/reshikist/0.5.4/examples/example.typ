// Use @local for local testing. Switch to @preview after publishing on Typst Universe.
// #import "@preview/reshikist:0.5.4": chemistry-image, smiles-image, rsmi-image
#import "@local/reshikist:0.5.4": chemistry-image, smiles-image, rsmi-image

= ReShiki Typst Plugin Test

== Pyrrole — file path via path()
#chemistry-image(path("pyrrole.rsk"), width: 30%)

== Polycyclic structure RSK — explicit format with bytes
#chemistry-image(read("molecule.rsk", encoding: none), format: "rsk", width: 40%)

== Transparent background
#chemistry-image(path("pyrrole.rsk"), width: 30%, background: "transparent")

== Blue background
#chemistry-image(path("pyrrole.rsk"), width: 30%, background: rgb(240, 248, 255))

== ChemDraw (CDXML)
#chemistry-image(path("indole.cdxml"), width: 30%)

== Pyrrole with outlined text
#chemistry-image(path("pyrrole.rsk"), width: 30%, outline-text: true)

== MOL file (benzene)
#chemistry-image(path("benzene.mol"), width: 25%)

== SMILES input: benzene
#smiles-image("c1ccccc1", width: 25%)

== SMILES input: branched alkane
#smiles-image("CC(C)C(C)(C)C", width: 25%)

== SMILES input: strychnine
#smiles-image("C1CN2CC3=CCO[C@H]4CC(=O)N5[C@H]6[C@H]4[C@H]3C[C@H]2[C@@]61C7=CC=CC=C75", width: 30%)

== RSMI input: reaction SMILES
#rsmi-image("CCO.O=C=O>>CCOC(=O)O", width: 40%)

== Configuration example — set defaults once with .with()
#let my-chem = chemistry-image.with(outline-text: true)
#my-chem(path("pyrrole.rsk"), width: 30%)

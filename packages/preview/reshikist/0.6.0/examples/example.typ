// Compound dictionary for label replacement in drawings.
// Keys wrapped in ##...## in the source file are replaced during rendering.
#let cmpd = (
  substrate: "1a",
  product: "2",
  reagent: "3",
)

// Use @local for local testing. Switch to @preview after publishing on Typst Universe.
// #import "@local/reshikist:0.6.0": *
#import "@preview/reshikist:0.6.0": *

#let chem-image(data, ..args) = { // Custom wrapper for proper path resolution
  let resolved = if type(data) == str {
    let (is-path, _) = _detect-path(data)
    if is-path { path(data) } else { data }
  } else { data }
  chemistry-image(resolved, ..args)
}

#let chem-image = chem-image.with( // Configure defaults once
  format: "auto",
  width: auto,
  height: auto,
  background: "canvas",
  outline-text: false,
  //fonts: (path("fonts/font1.ttf"), path("fonts/font2.ttf")), // paths to font files

// OPTIONAL! -- Only when a compound dictionary has been declared above (remove if this functionality is not used)
  cmpd-dict: cmpd, // declare before with let or import
  main-key: "main", // key in the dictionary for compound family numbers, see above (i.e. "1" in a family that contains 1a, 1b, 1c, etc..)
  separator: "##", // wrapper for labels to be substituted in the artwork (i.e. "##substrate.Ph##")
// ------------------------------------------------

)



#set text(font: "Liberation Sans")

= ReShiki Typst Plugin Test - Input types

== Original image (without compound label replacement)
#chem-image("pyrrole.rsk", width: 30%, cmpd-dict: none)

== ChemDraw (CDXML)
#chem-image("indole.cdxml", width: 15%)

== SMILES with preset
#smiles-image("c1ccccc1", width: 25%, style: "nature")

= Pyrrole — file path as string (ReShiki´s built-in styles)

=== Preset: ACS / JACS (default)
#chem-image("pyrrole.rsk", width: 15%, style: "jacs")

=== Preset: Nature
#chem-image("pyrrole.rsk", width: 15%, style: "nature")

=== Preset: RSC
#chem-image("pyrrole.rsk", width: 15%, style: "rsc")

=== Preset: Angewandte
#chem-image("pyrrole.rsk", width: 15%, style: "angewandte")

=== Preset: SYNLETT / SYNTHESIS
#chem-image("pyrrole.rsk", width: 15%, style: "synthesis")

=== Preset: ACS Document 1996
#chem-image("pyrrole.rsk", width: 15%, style: "acs1996")

=== Preset: Presentation
#chem-image("pyrrole.rsk", width: 15%, style: "presentation")

== Inline JSON style
// Partial JSON overrides. Fields that affect world/pt bonds need both values;
// font and line fields can be changed independently.
#chem-image("pyrrole.rsk", width: 15%,
  style: "{\"name\":\"Custom\",\"font_size_pt\":14.0,\"line_width_pt\":0.8,\"bold_width_pt\":2.0}")

=== JSON style file (.reshiki-style)
#chem-image("pyrrole.rsk", width: 15%, style: read("custom-bold.reshiki-style"))

=== CDS style file (ChemDraw stationery)
#chem-image("pyrrole.rsk", width: 15%, style: read("custom-bold.cds", encoding: none))



== Compound dictionary (label replacement)

Drawings with `##placeholder##` text are replaced at render time.
Even without placeholders the dictionary is valid and compiles fine.

=== Label replacement with compound dictionary
#chem-image("pyrrole.rsk", width: 15%, cmpd-dict: cmpd)

=== Label replacement with custom style file
#chem-image("pyrrole.rsk", width: 15%,
  style: read("custom-bold.reshiki-style"), cmpd-dict: cmpd)

= File paths and formats

== Path specified RSK
#chem-image(path("pyrrole.rsk"), width: 15%)

== Polycyclic structure RSK — explicit format
#chem-image(read("molecule.rsk", encoding: none), format: "rsk", width: 40%)

= Added backgrounds
== Transparent background
#chem-image("pyrrole.rsk", width: 15%, background: "transparent")

== Blue background
#chem-image("pyrrole.rsk", width: 15%, background: rgb(240, 248, 255))


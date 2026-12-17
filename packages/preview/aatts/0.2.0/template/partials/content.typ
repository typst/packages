// content shared by the slides, poster, article and book starters
//
// paths are relative to this file, so the assets resolve from `partials/`


// authors and affiliations, e.g. for the cover slide or the poster header
#let byline = [
  #text(weight: "semibold")[Author Name] \
  Affiliation
]

// project website, e.g. behind a QR code
#let website = "https://simon-muenker.github.io/"

// structure of an IMRaD paper for a tidy tree, written as a nested bullet list;
// the leaves are the moves each section makes (after Booth et al. 2016, Swales 1990)
#let imrad = [
  - *Paper*
    - Introduction
      - Context
      - Problem
      - Response
    - Methods
      - Material
      - Procedure
    - Results
      - Figures
      - Tables
    - Discussion
      - Meaning
      - Limits
]

// rows of the structure table: section, the question it answers, what it holds
#let imrad-rows = (
  ([Introduction], [Why does it matter?], [context, problem, response]),
  ([Methods], [How was it studied?], [material, procedure, measures]),
  ([Results], [What was found?], [findings as figures and tables]),
  ([Discussion], [What does it mean?], [meaning, limits, next steps]),
)

// the IMRaD sections as a table, `args` go to the figure (e.g. `caption: [..]`)
#let imrad-table(..args) = figure(
  // ragged right, a narrow column would stretch the justified cells
  {
    set par(justify: false)
    table(
      columns: (auto, 1fr, 1fr),
      // also in a float, which would pass on its own alignment
      align: left + top,
      table.header[Section][Question][Content],
      ..imrad-rows.map(((section, question, content)) => (strong(section), question, content)).flatten(),
    )
  },
  caption: [The four IMRaD sections, the question each answers, and its content.],
  ..args,
)

// figure from an imported PDF, `args` go to the image (e.g. `height: 76%`)
#let ega-figure(..args) = figure(
  image("../assets/image-graph_ega.pdf", ..args),
  caption: [EGA plot of human HSQ answers #box[@munker-2025-fingerprinting.]],
)

// reliability scores of the worked example, `args` go to the figure (e.g. `caption: [..]`)
#let alpha-table(..args) = figure(
  table(
    columns: 5,
    align: (left, right, right, right, right),
    table.header[Condition][Aff.][See.][Agg.][Sed.],
    [Random],       [0.089],   [0.134],   [0.083],   [0.065],
    [Human Full],   [*0.841*], [*0.820*], [*0.790*], [*0.815*],
    [Mistral 7B],   [0.460],   [0.513],   [0.514],   [0.617],
    [Qwen2.5 7B],   [0.492],   [0.535],   [0.551],   [0.298],
  ),
  caption: [Cronbach's $alpha$ per HSQ humor style @munker-2025-fingerprinting, highest scores in *bold*.],
  ..args,
)

// bibliography in APA style, `args` go to the bibliography (e.g. `title: [References]`)
#let references(..args) = bibliography(
  "../assets/references.bib",
  style: "apa",
  ..args,
)

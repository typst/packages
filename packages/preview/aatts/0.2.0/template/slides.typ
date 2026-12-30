// ---- plugins
#import "@preview/codly:2.0.0" as codly

// code blocks setup
#show raw.where(block: true): codly.new
#show: codly.theme("github-light")

// ---- theme
#import "@preview/aatts:0.2.0": constants, slides, scales

// ---- partials
#import "partials/helpers.typ": split, gap, meta, note, vspace, hspace
#import "partials/plugins.typ": tree, qr
#import "partials/content.typ": byline, website, imrad, ega-figure, references

#let footer = [Structuring a Research Talk · Venue, Date]

#show: slides.theme.style.with(footer: footer)
#set document(
  title: "Structuring a Research Talk",
  author: "Author Name",
  date: auto,
)

// ---- helpers
// colour of each IMRaD segment, used on the agenda and in the slide titles
#let colors = (
  I: constants.palette.red,
  M: constants.palette.green,
  R: constants.palette.blue,
  D: constants.palette.magenta,
)

// colored letter of the segment a slide belongs to, used in slide titles
#let step(key) = text(fill: colors.at(key))[[#key]]

// colored segment entry for the agenda slide
#let segment(key, label, question, body) = [
  #text(fill: colors.at(key), weight: "semibold")[#key :: #upper(label)]
  #hspace("sm")
  #text(weight: "semibold", question)
  #block(width: constants.span.p8, above: .5em, body)
]

// cells side by side, w/ more room between the columns on slides
#let split = split.with(gutter: "lg")


// ============================================================
// Title
// ============================================================

#let cover = arguments(
  title: [Structuring a Research Talk: \ IMRaD in Ten Minutes],
  subtitle: [How to turn a paper into fourteen slides an audience can follow],
  meta-top: meta[
    Teaching Material · Venue, Date
  ],
  meta-bottom: byline,
)

#slides.layouts.title(..cover)


// ============================================================
// Opening
// ============================================================

#slides.layouts.base(title: [A Talk Is Heard Once, in Order])[
  #split(
    [
      *Context.* Readers of a paper skim, jump to the figures, and reread @booth-etal-2016-craft. An audience cannot: it hears every sentence once, in the order you chose.

      #gap

      *Problem.* A talk told as the story of the project loses the audience before the finding arrives.#footnote[A tenet of journalism is that "the reader knows nothing" @zinsser-2006-writing; a listener knows even less.]
    ],
    [
      *Response.* Borrow the order the audience already knows from papers:

      - *One question* per segment
      - *One finding* per slide
      - *One sentence* to remember at the end
    ],
  )
]

#slides.layouts.base(title: [Four Questions, Four Segments])[
  #segment("I", "Introduction", [Why does it matter?])[
    Context, problem, and the question the talk answers.
  ]

  #gap

  #segment("M", "Methods", [How was it studied?])[
    Just enough of the material and procedure to trust the result.
  ]

  #gap

  #segment("R", "Results", [What was found?])[
    One finding per slide, the claim in the title, the evidence below.
  ]

  #gap

  #segment("D", "Discussion", [What does it mean?])[
    Meaning, limits, and the one sentence to remember.
  ]
]

#slides.layouts.base(title: [The Talk Mirrors the Paper, Scaled Down])[
  #tree(imrad)

  #gap

  #split(
    [
      Each *section* of the paper becomes a *segment* of the talk, each *move* one or two slides.

      #note[Tree set with `tdtr` from a nested list.]
    ],
    slides.widgets.card(title: [Cut, Don't Compress], highlight: constants.palette.blue)[
      A talk is not a paper read faster. Leave out what the audience does not need to follow the argument.
    ],
  )
]

#slides.layouts.base(title: [Spend the Minutes Where the News Is])[
  #split(
    columns: (1fr, 1.2fr),
    [
      #table(
        columns: (1fr, auto, auto),
        align: (left, right, right),
        table.header([Segment], [Minutes], [Slides]),
        [#step("I") Introduction], [2], [3],
        [#step("M") Methods], [2], [2],
        [#step("R") Results], [4], [4],
        [#step("D") Discussion], [1.5], [2],
        [Closing], [0.5], [1],
        [*Total*], [*10*], [*12*],
      )
      #note[A suggested budget, plus a title and a final slide.]
    ],
    [
      #slides.widgets.bar-chart(
        (label: [Results], share: .40, value: [40 %], color: colors.R),
        (label: [Introduction], share: .20, value: [20 %], color: colors.I),
        (label: [Methods], share: .20, value: [20 %], color: colors.M),
        (label: [Discussion], share: .15, value: [15 %], color: colors.D),
        (label: [Closing], share: .05, value: [5 %], color: constants.palette.grey.medium),
      )
      #note[Share of the ten minutes per segment.]
    ],
  )
]


// ============================================================
// Introduction, Methods
// ============================================================

#let problem = arguments(title: [Open With a Problem, Not a Topic #hspace("sm") #step("I")])[
  #context grid(
    columns: (1fr, 1fr, 1fr),
    gutter: scales().space.md,
    align: top,
    slides.widgets.card(title: [Topic], highlight: constants.palette.red)[
      _I am studying_ how humans and language models respond to statements about their humor,
    ],
    slides.widgets.card(title: [Question], highlight: constants.palette.olive)[
      _because I want to find out_ whether the models answer as consistently as humans do,
    ],
    slides.widgets.card(title: [Significance], highlight: constants.palette.green)[
      _in order to help my audience understand_ whether such answers can stand in for people.
    ],
  )

  #gap

  Say the problem in the first minute: a topic alone invites a _so what?_ @booth-etal-2016-craft
]

#slides.layouts.base(..problem)

#slides.layouts.base(title: [Define Each Measure Once #hspace("sm") #step("M")])[
  #split(
    columns: (1fr, 1.15fr),
    align: left + horizon,
    [
      *Reliability.* Cronbach's $alpha$ of $k$ items, from the item variances $sigma_i^2$ and the variance of the sum, $sigma_X^2$:

      $ alpha = k / (k - 1) (1 - (sum_(i=1)^k sigma_i^2) / sigma_X^2) $

      #vspace("sm")

      Show the formula only if the audience needs it to read the results; otherwise, name the measure and its range.
    ],
    [
      ```py
      def cronbach_alpha(x):
          """x: respondents x items."""
          k = x.shape[1]
          items = x.var(axis=0, ddof=1).sum()
          total = x.sum(axis=1).var(ddof=1)
          return k / (k - 1) * (1 - items / total)
      ```

      #vspace("xs")
      #note[Fenced blocks become `codly` listings via one show rule.]
    ],
  )
]


// ============================================================
// Results
// ============================================================

#let results = arguments(title: [Humans Answer Most Consistently #hspace("sm") #step("R")])[
  #split(
    columns: (1.25fr, 1fr),
    [
      #slides.widgets.bar-chart(
        (label: [Human Full], share: .82, value: [.82], color: colors.R),
        (label: [Mistral 7B], share: .53, value: [.53], color: constants.palette.grey.medium),
        (label: [Qwen2.5 7B], share: .47, value: [.47], color: constants.palette.grey.medium),
        (label: [Random], share: .09, value: [.09], color: constants.palette.grey.medium),
      )
      #note[Mean Cronbach's $alpha$ over four humor styles @munker-2025-fingerprinting]
    ],
    [
      The title states the *finding* as a sentence; the chart below is its *evidence*.

      #gap

      #slides.widgets.card(title: [Assertion–Evidence], highlight: colors.R)[
        Sentence titles with visual evidence improved comprehension over topics and bullets @garner-alley-2013-slides.
      ]
    ],
  )
]

#slides.layouts.base(..results)

#slides.layouts.base(title: [Human Answers Form Four Groups #hspace("sm") #step("R")])[
  #split(
    columns: (1.6fr, 1fr),
    align: left + horizon,
    ega-figure(height: 9cm),
    [
      The items of the questionnaire group into *four communities*, one per humor style.

      #gap

      Point the audience to what they should see: _"each colour is one style."_ A figure rarely speaks for itself @booth-etal-2016-craft.
    ],
  )
]


// ============================================================
// Discussion, Closing
// ============================================================

#let key-message = arguments(title: [Say What It Means, and Where It Stops #hspace("sm") #step("D")])[
  #split(
    columns: (1.3fr, 1fr),
    align: left + horizon,
    slides.widgets.statement(width: 100%, highlight: colors.D, byline: [Answer the question from the opening])[
      Here, reliability separates human from model answers.
    ],
    slides.widgets.card(width: 100%, title: [Limits], highlight: constants.palette.blue)[
      One questionnaire, two 7B models, one random baseline. Name the limits before the audience does @booth-etal-2016-craft.
    ],
  )
]

#slides.layouts.base(..key-message)

#let closing = arguments[
  #slides.widgets.statement(
    byline: [Leave the audience with one thought it did not have before @zinsser-2006-writing],
    highlight: constants.palette.blue,
    width: constants.span.p10,
  )[
    End on the one sentence you want the audience to repeat after the talk.
  ]
]

#slides.layouts.base(..closing)

#slides.layouts.base(title: [Wrap Up])[
  #block(width: constants.span.p12)[
    *First takeaway.* Follow the IMRaD order the audience already knows from papers. \
    *Second takeaway.* Put the claim in the slide title and the evidence below it @garner-alley-2013-slides.

    #vspace("xs")

    *$arrow$ Recommendation.* Spend most of the minutes on the Results, and rehearse to time.

    #gap

    *? Which slide could the audience skip without losing the argument?* \
    *? What is the one sentence they should repeat?*
  ]
]

#slides.layouts.base(title: [References])[
  #references(title: none)
]


// ============================================================
// Final Slide
// ============================================================

// borderless image on the left, title content on the right
#let cover-split = arguments(
  image("assets/image-header_split.webp"),
  title: [Thank You],
  subtitle: [Questions and discussion],
  meta-top: meta[
    Structuring a Research Talk · Venue, Date
  ],
  meta-bottom: [
    #byline
    #vspace("sm")
    #qr(website, width: 3.5cm)
  ],
)

#(slides.layouts.title-split)(..cover-split)

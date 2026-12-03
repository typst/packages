// ---- theme
#import "@preview/aatts:0.2.0": constants, poster

// ---- partials
#import "partials/helpers.typ": gap, meta
#import "partials/plugins.typ": qr
#import "partials/content.typ": byline, website, imrad-table, ega-figure, references
#import "partials/displays.typ": quoted
#import "partials/diagrams.typ": flow

#show: poster.theme.style
#set document(
  title: "IMRaD on One Page",
  author: "Author Name",
  date: auto,
)


// ============================================================
// Header
// ============================================================

#let hero = (
  title: [IMRaD on One Page],
  subtitle: [What each section of a research poster owes its reader, shown in the structure it describes],
  meta-top: [
    #byline
    #h(1fr)
    #meta[Conference Name · Venue, Date · author\@affiliation.org]
  ],
  abstract: [
    Readers look for the question, the answer, and the evidence in fixed places. IMRaD fixes those places, but not what belongs in them. We condense the advice of two writing handbooks into one question per section: why it matters, how it was studied, what was found, and what it means. A poster answers the same four questions as a paper, in a few minutes of reading while standing.
  ],
  aside: stack(qr(website, width: 12cm)),
)


// ============================================================
// Body
// ============================================================

#let body = [

  == Introduction

  *Context.* Readers of research do not read from the first word to the last; they look for the question, the answer, and the evidence @booth-etal-2016-craft. IMRaD puts each in a fixed place, and became the norm in medical journals by the 1980s @sollaci-pereira-2004-imrad.

  #gap

  *Problem.* The four headings do not say what goes under them. A section can still retell the history of a project or string sources together without stating a problem @booth-etal-2016-craft. The cost falls on the reader, who cannot find the claim and walks on to the next poster.

  #gap

  #poster.widgets.card(title: [Research Question], highlight: constants.palette.green)[
    What does each IMRaD section owe its reader, and how can a writer check a draft?
  ]

  == Methods

  *Material.* Two handbooks on writing @booth-etal-2016-craft @zinsser-2006-writing, complemented by studies of research introductions @swales-1990-genre and of reader expectations @gopen-swan-1990-science.

  #gap

  *Procedure.* Each piece of advice was assigned to the section where a reader expects it, then grouped into the _moves_ a section makes, the steps to its answer.

  #gap

  #flow(
    columns: 3,
    [Collect\ advice],
    [Assign it to\ a section],
    [Group it\ into moves],
    [State one\ question],
    [Test it on\ a paragraph],
    [Revise\ the scheme],
  )

  #gap

  *Worked example.* The Results are illustrated with a study that compares the answers of humans and language models to the Humor Styles Questionnaire (HSQ) @munker-2025-fingerprinting. It serves to show how a finding is reported, not to make a claim about the models. A method needs enough detail for a reader to judge the study, and no more: dead ends are left out unless they teach something @booth-etal-2016-craft. Clear method writing is a linear sequence of steps @zinsser-2006-writing.

  #gap

  *Test.* The scheme then serves as a test of a draft, which passes if every answer is yes:

  #{
    set par(justify: false)
    [
      - Does every section answer one question?
      - Does the Introduction state a problem?
      - Does every result open with its finding?
      - Does the Discussion name the limits?
      - Is every word necessary?
    ]
  }

  #colbreak()

  == Results

  *One question per section.* Each IMRaD section answers exactly one question of the reader, and makes two or three moves to answer it.

  #gap

  #{
    show table: set text(size: .8em)
    imrad-table()
  }

  #gap

  *The problem is the decisive move.* It names a condition, something the field does not know, and its consequence, the cost of not knowing it @booth-etal-2016-craft. The response then states the question or, better, the answer, so that a reader knows what to look for in the rest of the poster. Without a cost, there is no reason for anyone to read on.

  #gap

  *A finding comes before its evidence.* A graphic rarely speaks for itself, so the text says what to see in it @booth-etal-2016-craft. In the worked example, human answers form four groups: the items largely divide into one community per humor style. The caption only describes the data; the claim stays in the text.

  #gap

  #ega-figure(width: 95%)

  #gap

  *A few numbers need no table.* Humans answer most consistently: their reliability lies between 0.790 and 0.841 in every style, that of the random baseline stays below 0.14 @munker-2025-fingerprinting. A sentence says so in less space, and leaves the interpretation to the Discussion.

  #gap

  *The same logic holds in a sentence.* Readers expect the familiar at its beginning and the new information at its end @gopen-swan-1990-science. What IMRaD does for a poster, this order does for a sentence: it lets the reader predict where to look.

  #colbreak()

  == Discussion

  *Main point.* The headings mark the places; one question per section fills them. A writer can check every paragraph against the four questions and cut or move what answers none of them @zinsser-2006-writing. The scheme puts existing rules where readers need them.

  #gap

  *Other formats.* A talk, a poster, and a thesis answer the same four questions at different lengths. On slides, a title that states the finding improves comprehension @garner-alley-2013-slides; on a poster, the same title lets a passing reader decide whether to stay.

  #gap

  #poster.widgets.card(title: [Limits], highlight: constants.palette.red)[
    A small set of English-language sources, no test with readers. IMRaD is a convention: many fields merge Results and Discussion or argue in a plan of their own.
  ]

  == Conclusion

  *Write for the reader who is looking for something.* Put the question, the answer, and the evidence where that reader will look, and stop when the point is made. The same four questions structure a paper, a talk, and a thesis, which differ in length but not in their purpose. Stating one question per section turns four headings into a checklist that a writer can apply to any draft.

  #gap

  #quoted(attribution: cite(<zinsser-2006-writing>, form: "prose"))[
    The secret of good writing is to strip every sentence to its cleanest components.
  ]

  #references(title: [References])
]

// `body` is a variable, main.typ reuses it (w/ `hero`) for the preview
#show: poster.layouts.base.with(..hero)

#body

// ---- theme
#import "@preview/aatts:0.2.0": constants, book, scales

// ---- partials
#import "partials/helpers.typ": meta, split
#import "partials/content.typ": byline, references, imrad-rows
#import "partials/displays.typ": quoted, tag, match, bracket, grouped-table, tiles, heatmap, spans
#import "partials/diagrams.typ": syntax-tree, sink, dependency, levels, triangle, offsets, converge, flow

// ---- sections of the article, imported into the chapters below
#import "article.typ" as paper

#show: book.theme.style
#set document(
  title: "From Question to Chapter",
  author: "Author Name",
  date: auto,
)


// ============================================================
// Title Page
// ============================================================

#book.layouts.title(
  title: [From Question to Chapter: Structuring a Thesis with IMRaD],
  subtitle: [A short thesis on the structure of theses, written in the structure it describes],
  authors: byline,
  meta-top: meta[Master's Thesis · Department Name · University Name],
  meta-bottom: meta[
    First Supervisor: Supervisor Name \
    Second Supervisor: Supervisor Name \
    Submitted #datetime.today().display("[month repr:long] [day padding:none], [year]")
  ],
)


// ============================================================
// Front Matter
// ============================================================

#show: book.layouts.front-matter

#align(center)[
  #context block(
    inset: (top: scales().space.xxl),
    width: constants.span.p8
    )[
    #align(left)[
      *Abstract*
      Examiners read a thesis as a whole, but they still look for its question, its answer, and its evidence in fixed places. The IMRaD structure of Introduction, Methods, Results, and Discussion fixes those places for a research paper, yet neither its four headings nor the conventions of a thesis tell a student what belongs in each place. This thesis condenses the advice of two writing handbooks and three studies of scientific writing into one question and a small set of moves per section, illustrates the Results section with a worked example from a study of language models, and extends the scheme from the paper to the thesis. Each chapter of the main matter answers exactly one question of the reader: why the work matters, how it was done, what it found, and what that means. The front matter leads the reader in, and the back matter holds the sources and the material behind the argument. A student can check a draft against these questions chapter by chapter, and the same scheme carries over to a paper, a talk, and a poster.
    ]
  ]
]

#outline(depth: 2)

// both lists on one page: one chapter, the lists w/o their own titles below its (unlisted) sections
= Figures and Tables

#heading(level: 2, outlined: false)[List of Figures]

#book.layouts.figures(title: none)

#heading(level: 2, outlined: false)[List of Tables]

#book.layouts.tables(title: none)


// ============================================================
// Main Matter
// ============================================================

#show: book.layouts.main-matter

// references to chapters, e.g. "Chapter 2"
#show heading.where(level: 1): set heading(supplement: [Chapter])

= Introduction

#paper.introduction("thesis")

*Structure of this thesis.* @ch-methods describes the material, the procedure, and the worked example. @ch-results reports the scheme section by section and extends it from the paper to the thesis. @ch-discussion discusses its meaning and limits, @ch-conclusion concludes, @app-checklist turns the scheme into a checklist for revising a draft, and @app-displays shows each kind of display once.

= Methods <ch-methods>

#paper.methods("thesis", float: false)

== Reproducibility

A thesis is read by examiners who may want to repeat a step, and by students who build on it. A short section at the end of the methods tells both what they need. It names the *data*, with the version and the date of access, and says what cannot be shared and why. It names the *code*, with the repository, the version of every package, and the seed of every random step. And it states the *order* of the steps, so that a reader can enter the procedure at any point. @fig-procedure shows that order for this thesis.

#figure(
  flow(
    columns: 3,
    [Collect\ advice],
    [Assign it to\ a section],
    [Group it\ into moves],
    [State one\ question],
    [Test it on\ a paragraph],
    [Revise\ the scheme],
  ),
  caption: [The procedure, read from left to right and back.],
) <fig-procedure>

Draw a procedure only if its order matters. A list of steps that could be taken in any order is better set as a list, and a step that a reader would expect anyway needs no box. Each box names an action, so it starts with a verb; the objects the action works on belong in the text, where they can be described in full.

The material of this thesis consists of published books and articles, all listed in the references, so that no data had to be collected. The scores of the worked example are quoted from the study itself @munker-2025-fingerprinting. The thesis is set in Typst; its source holds every table and every diagram as text, which means that a change in the data changes the display.

= Results <ch-results>

#paper.results("thesis", figure-width: 42%, float: false)

== From Paper to Thesis

A thesis answers the same four questions as a paper, but at greater length and for a different reader. Its sections grow into chapters, and it adds two parts that a paper leaves to the journal: front matter that leads the reader in, and back matter that holds what supports the argument without belonging to it. @tab-thesis lists the three parts and how they are numbered. For planning a thesis as a whole, from the first outline to the finished draft, see #cite(<dunleavy-2003-authoring>, form: "prose").

#figure(
  table(
    columns: (auto, 1fr, auto, auto),
    align: (left, left, left, left),
    table.header[Part][Holds][Pages][Chapters],
    [*Front Matter*], [title page, abstract, contents, lists], [i, ii, iii], [unnumbered],
    [*Main Matter*], [chapters, introduction to conclusion], [1, 2, 3], [1, 1.1],
    [*Back Matter*], [references, appendix], [continued], [A, A.1],
  ),
  caption: [The parts of a thesis and their numbering in this template.],
) <tab-thesis>

=== Front Matter

The front matter is everything before the first chapter: the title page with the work, the author, the degree, the institution, the supervisors, and the date of submission; the abstract, which makes the same moves as the abstract of a paper (@ch-results); and the contents and the lists of figures and tables, which let a reader find a part without reading the whole. Acknowledgments or a list of abbreviations may precede the contents. Its pages are numbered in roman numerals, so that the first chapter starts on page 1.

=== Main Matter

The main matter holds the argument, one chapter per question. Each chapter opens on a new page, so that a reader recognizes where one part ends and the next begins @booth-etal-2016-craft. Many theses add a chapter on the background and related work between the introduction and the methods; it belongs to the context and should end in the problem the thesis responds to. A separate conclusion restates the main point, adds a new significance, and calls for the research that remains @booth-etal-2016-craft.

=== Back Matter

The back matter holds what a reader may need to check the argument but not to follow it: the references, in the style the institution prescribes (here APA); the appendix with questionnaires, additional tables, or code, lettered so that a reference such as @app-checklist marks it as supplementary; and, at many universities, a signed declaration of authorship as the last page.

== Displays of Evidence

A thesis has room for more evidence than a paper, and the form of a display already makes a claim. Exact values belong in a table; a chart gives up precision for impact, and the kind of chart matters: "a bar chart emphasizes contrasts among discrete items", while "a line graph suggests continuous change over time" @booth-etal-2016-craft. The same holds for diagrams. A tree claims that its parts are nested, a flow that its steps are ordered, a matrix that everything was compared with everything. @tab-displays sorts the displays of this template by the claim they make, and @app-displays shows each of them.

#figure(
  kind: table,
  grouped-table(
    columns: (auto, 1fr, auto),
    ([The claim], [What the reader should see], [Display]),
    ([Structure], (
      ([parts nested in a whole], [tree, brackets, spans]),
      ([parts that depend on each other], [dependency arcs]),
      ([levels that contain each other], [rings]),
    )),
    ([Relation], (
      ([three terms and their relations], [triangle]),
      ([a difference that repeats], [offsets]),
      ([many forms of one thing], [converging arrows]),
      ([everything against everything], [heatmap]),
    )),
    ([Process], (
      ([steps in a fixed order], [flow]),
    )),
    ([Wording], (
      ([a voice other than the writer's], [quotation]),
      ([words of a certain kind], [tags]),
      ([what two versions share], [marked words]),
    )),
  ),
  caption: [Displays by the claim they make, each shown in @app-displays.],
) <tab-displays>

== Summary

The scheme holds at every length. A paper gives each question a section, a thesis gives it a chapter, and both lead their reader in with a title and an abstract that repeat the argument in brief. What a thesis adds is room: front matter and back matter that a paper leaves to the journal, and displays that a paper would have to cut.

Three findings carry over to any draft. A section is complete when a reader can name its answer; a display is necessary when the text claims something a sentence cannot show; and a sentence is finished when nothing can be taken from it. The first concerns the chapters, the second their evidence, the third their wording, and @app-checklist turns them into questions in the same order.

= Discussion <ch-discussion>

#paper.discussion("thesis")

== Comparison with Prior Work

The scheme is closest to the three moves of #cite(<swales-1990-genre>, form: "prose"), which describe what introductions do, and extends the idea of a move to the other sections. It differs in purpose: a genre analysis describes the texts a community writes, a checklist tells one writer what is missing. From #cite(<gopen-swan-1990-science>, form: "prose") it takes the view that structure is a matter of what readers expect, and from #cite(<booth-etal-2016-craft>, form: "prose") the rule that a problem needs both a condition and a consequence.

Guides to the thesis cover more than its structure. #cite(<dunleavy-2003-authoring>, form: "prose"), for example, follows the work from planning to publication. The scheme leaves those questions open: it says where an answer belongs, not how to find it.

= Conclusion <ch-conclusion>

#paper.conclusion("thesis")

== Future Work

A call for further research is most useful when it names a study that someone could start. Three follow from the limits named in @ch-discussion.

*Readers.* Whether the scheme helps readers is an empirical question. Two versions of the same chapter, one revised with the checklist and one without it, could be given to readers who then locate the question, the answer, and the evidence; the time they need and the errors they make would measure the difference.

*Writers.* Whether the scheme helps writers could be tested in a writing course, by comparing drafts before and after a revision with the checklist. Such a study should report which questions changed a draft and which were answered without any effect, so that the list can be shortened.

*Other plans.* Many fields do not write in IMRaD. Theses in the humanities answer a question and present evidence as well, but distribute both over chapters that follow the argument. Finding out which of the four questions survive in such a plan, and where, would show how far the scheme reaches.

#references(title: [References])


// ============================================================
// Appendix
// ============================================================

#show: book.layouts.appendix

#show heading.where(level: 1): set heading(supplement: [Appendix])
// list the appendices only, so that the contents stay on one page
#show heading.where(level: 2): set heading(outlined: false)

= Revision Checklist <app-checklist>

The checklist turns the scheme of @tab-imrad into questions for revising a draft, from the whole to the sentence @booth-etal-2016-craft.

*The whole.*

- Does every chapter answer exactly one of the four questions, and does the reader know which?
- Can the main point be found in the abstract, at the end of the introduction, and at the start of the conclusion?

*The chapters.*

- Does the introduction state a problem with a condition and a consequence, not just a topic?
- Do the methods define every measure before the results use it?
- Does every paragraph of the results open with its finding and point to its evidence?
- Does the discussion name the limits before a reader does?

*The sentences.*

- Does each sentence begin with familiar information and end with the new @gopen-swan-1990-science?
- Can any word be cut without loss @zinsser-2006-writing?

= Gallery of Displays <app-displays>

Each display is one call to a partial of this template, in `partials/displays.typ` and `partials/diagrams.typ`. All of them take their content as arguments and their sizes from the theme, so that the same call works on a slide or a poster. Copy the call, replace the content, and keep the caption to one sentence that says what the display shows.

== Structure

A *tree* shows what belongs together. The sentence in @fig-tree could be cut after any of its phrases, and the tree shows where; `sink` aligns the labels above the words. A _labelled bracketing_ says the same in one line of text: #bracket("S")[#bracket("NP")[The student] #bracket("VP")[revises #bracket("NP")[every draft]]]. *Spans* (@fig-spans) sit between the two: they keep the words in line and show one level of grouping per row.

#figure(
  syntax-tree[
    - S
      - NP
        - Det #sink(1)
          - The
        - N #sink(1)
          - student
      - VP
        - V #sink(1)
          - revises
        - NP
          - Det
            - every
          - N
            - draft
  ],
  caption: [A tree of the phrases of a sentence.],
) <fig-tree>

#figure(
  spans(
    ([The], [student], [revises], [every], [draft]),
    ((0, 5, [S]),),
    ((0, 2, [NP]), (2, 3, [VP])),
    ((2, 1, [V]), (3, 2, [NP])),
  ),
  caption: [The same phrases as spans above the words.],
) <fig-spans>

*Dependency arcs* show which part depends on which. In @fig-dependency, each arc points from a head to its dependent and carries the name of the relation, here after the Universal Dependencies @demarneffe-etal-2021-universal. The arcs may stand for any relation between items in a fixed order, such as steps that require an earlier one.

#figure(
  dependency(
    ([The], [student], [revises], [every], [draft]),
    ((1, 0, [det]), (2, 1, [nsubj]), (4, 3, [det]), (2, 4, [obj])),
  ),
  caption: [The dependencies of a sentence, drawn from head to dependent.],
) <fig-dependency>

*Rings* show levels that contain each other. @fig-levels applies them to a text: every level has its own unit of revision, and a change on an outer level may undo the work on an inner one, so that revision starts outside.

#figure(
  levels(
    ("Sentence", "word order"),
    ("Paragraph", "claim and evidence"),
    ("Chapter", "question and answer"),
    ("Thesis", "problem and main point"),
  ),
  caption: [The levels of a text, each with what to revise on it.],
) <fig-levels>

== Relation

A *triangle* relates three terms. The example in @fig-triangle goes back to #cite(<ogden-richards-1923-meaning>, form: "prose"): a symbol stands for a referent only by way of a thought, so the base of the triangle is dotted.

#figure(
  triangle(
    ([Symbol], [Thought], [Referent]),
    ([symbolizes], [refers to], [stands for]),
  ),
  caption: [The semiotic triangle after #cite(<ogden-richards-1923-meaning>, form: "prose").],
) <fig-triangle>

*Offsets* show a difference that repeats. In word vectors, pairs of words with the same relation differ by similar offsets @mikolov-etal-2013-regularities; @fig-offsets draws the idea, not data. *Converging arrows* show several forms reduced to one. The stem in @fig-converge is what an algorithm for suffix stripping leaves of the forms @porter-1980-suffix; the lemma is their entry in a dictionary.

#figure(
  split(
    align: center + horizon,
    offsets(
      title: [Gender],
      (((2, 4.2), [man]), ((5, 5.4), [woman])),
      (((5, 1.6), [king]), ((8, 2.8), [queen])),
    ),
    offsets(
      title: [Tense],
      (((2, 1.6), [walking]), ((3.6, 5), [walked])),
      (((6, 1.2), [swimming]), ((7.6, 4.6), [swam])),
    ),
  ),
  caption: [Word vectors with parallel offsets (schematic).],
) <fig-offsets>

#figure(
  split(
    align: center + horizon,
    converge(([change], [changes], [changed], [changing]), [chang], title: [Stemming]),
    converge(([change], [changes], [changed], [changing]), [change], title: [Lemmatization], color: constants.palette.green),
  ),
  caption: [The same word forms reduced to a stem and to a lemma.],
) <fig-converge>

A *heatmap* shows every comparison at once. @fig-heatmap compares the questions of @tab-imrad by the words they share, the number of shared words divided by the number of different words in both. The values are computed from the table when the document is compiled.

// words of the questions, and the overlap (Jaccard index) of each pair
#let questions = imrad-rows.map(((_, question, _)) => lower(question.text.replace("?", "")).split(" "))
#let overlap(a, b) = a.filter(word => word in b).len() / (a + b).dedup().len()

#figure(
  heatmap(
    imrad-rows.map(((section, ..)) => section),
    questions.map(a => questions.map(b => overlap(a, b))),
    column-labels: imrad-rows.map(((section, ..)) => text(size: .9em, section)),
    cell: 5em,
  ),
  caption: [Word overlap of the four questions, from 0 (none) to 1 (the same).],
) <fig-heatmap>

== Process

A *flow* shows steps in a fixed order. In @fig-procedure, the steps run in rows, every second row backwards; with `columns: 1`, they are stacked, as in @fig-flow.

#figure(
  flow(
    columns: 1,
    width: 18em,
    height: 2.4em,
    [Revise the chapters],
    [Revise the paragraphs],
    [Revise the sentences],
  ),
  caption: [The order of a revision, from the outside to the inside.],
) <fig-flow>

== Wording

A *quotation* in a card gives a voice other than the writer's its own space. It suits a sentence that the text returns to, not one that could be paraphrased:

#quoted(attribution: [#cite(<zinsser-2006-writing>, form: "prose")])[
  The secret of good writing is to strip every sentence to its cleanest components.
]

*Tags* mark words of a certain kind, e.g. the names in a sentence, and *marked words* show what two versions share (@tab-match):

#block(inset: (x: 1em))[
  #set par(leading: 1em, justify: false)
  In #tag("DATE", color: constants.palette.red)[2016], the #tag("ORG")[University of Chicago Press] published the #tag("ORDINAL", color: constants.palette.olive)[fourth] edition of #tag("WORK", color: constants.palette.magenta)[The Craft of Research].
]

#figure(
  kind: table,
  {
    set par(justify: false)
    table(
      columns: (auto, 1fr),
      align: left + horizon,
      table.header[Version][Sentence],
      [*Draft*], [It is important to note that #match[the results] of the study clearly #match[show that the scheme] is something that #match[helps writers].],
      [*Revision*], [#match[The results] #match[show that the scheme] #match[helps writers].],
    )
  },
  caption: [A sentence before and after revision, the words kept are marked.],
) <tab-match>

*Tiles* set a few items side by side when they need no order, e.g. the symbols a reader may have to look up:

#tiles(
  columns: 4,
  ($alpha$, [Alpha], [reliability]),
  ($arrow(bold(c))$, [Fingerprint], [correlations]),
  ($l$, [Length], [of a fingerprint]),
  ($k$, [Index], [of a correlation]),
)

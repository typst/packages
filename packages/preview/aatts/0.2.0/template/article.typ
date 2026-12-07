// ---- theme
#import "@preview/aatts:0.2.0": constants, article, scales

// ---- partials
#import "partials/plugins.typ": tree
#import "partials/content.typ": imrad, imrad-table, ega-figure, alpha-table, references

#show: article.theme.style.with(header: [IMRaD: A Structural Research Outline · Author Name])
#set document(
  title: "IMRaD: Introduction, Methods, Results, and Discussion – A Structural Research Outline",
  author: "Author Name",
  date: auto,
)


// ============================================================
// Header
// ============================================================

#let hero = (
  title: [
    IMRaD: Introduction, Methods, Results, and Discussion -- A Structural Research Outline
  ],
  subtitle: [
    A short paper on the structure of empirical research articles, written as a self-explanatory guideline for teaching and research.
  ],
  meta-top: context text(size: scales().font.sm, fill: constants.palette.grey.medium)[
    Preprint · Teaching Material · #datetime.today().display("[month repr:long] [year]")
  ],
  authors: [
    #text(weight: "semibold")[Author Name#super[1], Co-Author Name#super[1,2]] \
    #context text(size: scales().font.sm, fill: constants.palette.grey.medium)[
      #super[1]Affiliation, City #h(scales().space.sm)
      #super[2]Second Affiliation, City #h(scales().space.sm)
      author\@affiliation.org
    ]
  ],
  abstract: [
    We rarely read a scientific article from its first word to its last. Researchers look for the question, the answer, and the evidence, and they expect to find each in common places. The IMRaD structure of Introduction, Methods, Results, and Discussion fixes those places structurally. It is abstract enough to be applied across disciplines. In this short paper, we condense the advice of two writing handbooks and three studies of scientific writing into one question and a small set of moves per section, and we illustrate the Results section with a worked example from a study of language models. Each section answers exactly one question of the reader: why the work matters, how it was done, what it found, and what that means. A writer can check a draft against these four questions paragraph by paragraph, and the same scheme carries over to a talk, a poster, and a thesis.
  ],
)


// ============================================================
// Sections
// ============================================================

#let introduction(work) = [
  *Setting the scene.* Readers of research do not read like readers of novels. They begin with the title and the abstract, look at the figures, jump to the conclusion, and only then decide whether the rest is worth their time. As #cite(<booth-etal-2016-craft>, form: "prose") put it, readers "want to begin with a sense of the whole, its structure, and, most important, why they should read your paper in the first place." Writers serve such readers best when they put the same kind of information in the same place every time, so that a reader who has read one paper knows where to look in the next.

  In the experimental sciences, that convention is the IMRaD structure: an Introduction, the Methods, the Results, and a Discussion.#footnote[The lower-case _a_ stands for _and_; the acronym is also written IMRAD.] It was recommended for a long time before it was followed. In a survey of four leading medical journals from 1935 to 1985, #cite(<sollaci-pereira-2004-imrad>, form: "prose") found that IMRaD became the majority format only in the 1970s, and that all four journals had adopted it fully by 1985. Today, readers in the experimental sciences expect a report to follow this plan, and many venues stipulate it @booth-etal-2016-craft.

  *The problem.* Knowing the four headings is not the same as knowing what goes under them. #cite(<booth-etal-2016-craft>, form: "prose") describe two plans that new researchers fall back on: a paper organized as a narrative of the writer's thinking, from the first idea through every dead end, and a paper assembled as a patchwork of sources. Both survive inside the IMRaD headings. A Methods section can still retell the history of a project, and an Introduction can still summarize one source after another without ever stating a problem. The cost falls on the reader, who cannot find the claim and stops reading. In the words of #cite(<booth-etal-2016-craft>, form: "prose"), a writer can always work with readers who disagree; "what you can't survive are those who shrug and say, I don't care."

  *Our response.* This #work states, for each IMRaD section, the one question it answers for the reader and the moves it makes to answer it. It is itself written in IMRaD, so that each of its sections also serves as an example of the section it describes.

  #v(article.units.space.md)

  #article.widgets.card(title: [Research Question], highlight: constants.palette.blue)[
    What does each IMRaD section owe its reader, and how can a writer check a draft?
  ]
]

// the tree (across both columns) and the table float by default, `float: false` keeps them in the flow
#let methods(work, float: true) = [
  == Material

  We draw on two handbooks that address the writer rather than the reviewer. #cite(<booth-etal-2016-craft>, form: "prose") treat research as an argument: a problem, a claim that responds to it, reasons and evidence that support the claim, and an acknowledgment of the questions a reader will raise. #cite(<zinsser-2006-writing>, form: "prose") treats nonfiction as a craft of clarity: simple sentences, no clutter, a strong lead, and an ending that stops when the point is made. We complement both with three studies of academic writing: the analysis of research introductions by #cite(<swales-1990-genre>, form: "prose"), the reader-expectation approach to scientific prose by #cite(<gopen-swan-1990-science>, form: "prose"), and the historical survey of IMRaD by #cite(<sollaci-pereira-2004-imrad>, form: "prose").

  == Procedure

  We read the material for advice that concerns the structure of a paper, rather than its grammar or its citations, and assigned each piece of advice to the section in which a reader expects to see it applied. We then grouped the advice within each section into a small number of _moves_, the steps a section takes to answer its question. @fig-imrad shows the hierarchy, @tab-imrad the question each section answers.

  #figure(
    tree(imrad),
    placement: if float { top },
    scope: if float { "parent" } else { "column" },
    caption: [The IMRaD structure as a hierarchy of sections and their moves.],
  ) <fig-imrad>

  #imrad-table(placement: if float { bottom }) <tab-imrad>

  The scheme gives a writer a test that needs no outside reader: for every paragraph of a draft, ask which of the four questions in @tab-imrad it answers. A paragraph that answers none of them is clutter in the sense of #cite(<zinsser-2006-writing>, form: "prose") and should be cut; a paragraph that answers the question of another section should be moved there.

  == Worked Example

  To illustrate the Results section, we use a study that compares the answers of humans and of large language models to the Humor Styles Questionnaire (HSQ) @munker-2025-fingerprinting. The study describes each set of answers by a fingerprint, a vector $arrow(bold(c))$ of $l$ correlations, and compares two fingerprints by their cosine similarity (@eq-sim). An equation in the Methods defines a measure once, so that the Results can refer to it by name.

  $ "sim"(arrow(bold(c))_1, arrow(bold(c))_2) = (sum_(k=1)^l c_(1,k) c_(2,k)) / (
    sqrt(sum_(k=1)^l c_(1,k)^2) sqrt(sum_(k=1)^l c_(2,k)^2)
  ) $ <eq-sim>

  Every symbol is introduced in the sentence before the equation, so that a reader can skip the formula and still follow the argument.
]

// `figure-width` of the EGA plot, the table floats as in `methods`
#let results(work, figure-width: 70%, float: true) = [
  The material converges on one question per section. We report the findings in the order of @fig-imrad, preceded by the two parts every reader sees first, and illustrate the Results with the worked example.

  == Title and Abstract

  Most readers meet a #work through its title and abstract alone, and decide there whether to read on. A title should name the topic and, where possible, the claim; a title in two parts can do both, with the topic before the colon and the claim after it. An abstract does three things an introduction does, in fewer words: it states the research problem, announces the key themes, and states the main point or a launching point that anticipates it @booth-etal-2016-craft. The most common pattern is an abbreviated introduction of context, problem, and main point; a second pattern replaces the main point by a launching point that only names the kind of result, and a third summarizes the evidence or the methods before the result. The abstract of this #work follows the first pattern.

  == Introduction: Why Does It Matter?

  All introductions share three elements, whatever their field: a contextualizing background, a statement of the problem, and a response to it @booth-etal-2016-craft. #cite(<swales-1990-genre>, form: "prose") describes the same sequence as three moves: establishing a territory, establishing a niche in it, and occupying the niche. The problem is the decisive move. It names a condition, something the field does not know or understand, and its consequence, the cost of not knowing it @booth-etal-2016-craft. #cite(<booth-etal-2016-craft>, form: "prose") offer a formula that tests a problem before a single paragraph is written: _I am studying X, because I want to find out Y, in order to help my reader understand Z._ The response then states the research question, or better, the answer, so that the reader knows what to look for. The first sentence matters most: "if it doesn't induce the reader to proceed to the second sentence, your article is dead" @zinsser-2006-writing.

  == Methods: How Was It Studied?

  The Methods tell a reader what was done in enough detail to judge, and in principle to repeat, the study. They name the material (the data, the participants, the corpus), the procedure, and the measures, and they define every measure before the Results use it. They are not the story of how the project developed; dead ends belong in the Discussion if they teach the reader something, and nowhere if they do not @booth-etal-2016-craft. Clear method writing is a linear sequence of steps: "this is no place for fanciful leaps or implied truths" @zinsser-2006-writing.

  == Results: What Was Found?

  The Results report findings, not procedures. Each paragraph opens with the finding it reports and follows with the evidence, usually a figure or a table. A graphic rarely speaks for itself, so the text must tell the reader what to see in it, and its caption describes the data, not the conclusion @booth-etal-2016-craft. When there are only a few numbers, a sentence serves better than a table.

  The worked example shows the pattern. _The human answers form a clear structure._ In @fig-ega, the items of the HSQ largely group into four communities, one per humor style.

  #ega-figure(width: figure-width) <fig-ega>

  _The human answers are the most reliable, the language models fall in between, and the random baseline sets the floor._ @tab-alpha reports Cronbach's $alpha$ per humor style. The full human condition reaches the highest score in every style (0.790 to 0.841), the random baseline stays below 0.14, and the two 7B models lie in between, with Qwen2.5 7B dropping to 0.298 on self-defeating humor.

  #alpha-table(placement: if float { auto }) <tab-alpha>

  Each of the two paragraphs leads with its claim, points to one graphic, and names the numbers a reader should take away. The interpretation of the scores is left to the Discussion.

  == Discussion: What Does It Mean?

  The Discussion answers the research question and says why the answer matters. #cite(<booth-etal-2016-craft>, form: "prose") recommend building it from the elements of the introduction in reverse order: begin with the main point, add a new significance or application, and close with a call for the research that remains. Between point and significance, it acknowledges the limits of the study and the alternatives a critical reader will raise, and it responds to them @booth-etal-2016-craft. A limit that the writer names first costs less credibility than one that a reviewer finds.

  == Paragraphs and Sentences

  The logic of fixed places does not stop at the section headings. #cite(<gopen-swan-1990-science>, form: "prose") show that readers take many of their interpretive decisions from where information appears within a sentence. They expect the beginning of a sentence, the topic position, to link back to what they already know, and the end of a sentence, the stress position, to carry the new and important information. They also expect a grammatical subject to be followed soon by its verb. #cite(<booth-etal-2016-craft>, form: "prose") state the same principle as _old before new_. What IMRaD does for a #work, these expectations do for a sentence: they let the reader predict where to look. The last step is to cut what serves no purpose: "the secret of good writing is to strip every sentence to its cleanest components" @zinsser-2006-writing.
]

#let discussion(work) = [
  *Main point.* Each section of an IMRaD #work owes its reader the answer to one question: why the work matters, how it was done, what it found, and what that means. A writer who checks every paragraph against @tab-imrad will notice the two flawed plans described by #cite(<booth-etal-2016-craft>, form: "prose") before a reader does: the narrative of the project shows up as paragraphs that answer no question, the patchwork of sources as an Introduction without a problem. The scheme adds no new rules; it orders existing ones by the place where a reader needs them.

  *Other formats.* The four questions do not depend on the length of a text. A ten-minute talk answers them in a few slides each, and an audience that cannot reread a slide depends even more on a predictable order; a slide title that states the finding as a sentence, supported by visual evidence, improved comprehension over the common topic-and-bullets design in a study with engineering students @garner-alley-2013-slides. A thesis keeps the four questions as its chapters and adds front matter that leads the reader in and back matter that holds the sources.

  *Limits.* We condensed the advice of a small and deliberately selected set of sources, all written in and for English-language academia. We did not test the scheme with readers, so we cannot claim that it improves comprehension, only that it is consistent with the advice it summarizes. IMRaD itself is a convention and not a law: many fields merge Results and Discussion, add a separate Conclusion, or, like much of the humanities, argue in a plan of their own @booth-etal-2016-craft. The worked example serves to illustrate how results are reported, not to make a claim about language models.
]

#let conclusion(work) = [
  IMRaD fixes where a reader finds the question, the procedure, the findings, and their meaning; it does not fix what a writer puts there. Stating one question per section, and the moves that answer it, turns the four headings into a checklist that a writer can apply to a draft without outside help. The same four questions structure a ten-minute talk, a poster, and a thesis, which differ in length but not in what their audience needs to know. As #cite(<zinsser-2006-writing>, form: "prose") advises, "when you're ready to stop, stop."
]


// ============================================================
// Body
// ============================================================

// the part that fits on the first page, main.typ shows it in the preview
#let first-page = [
  = Introduction

  #introduction("paper")
]

#let body = [
  #first-page

  = Methods

  #methods("paper")

  = Results

  #results("paper")

  = Discussion

  #discussion("paper")

  = Conclusion

  #conclusion("paper")

  #references(title: [References])
]

#show: article.layouts.base.with(..hero)

#body

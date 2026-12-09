// main.typ — anonymized JAIS manuscript.
//
// JAIS uses double-blind review: keep author names, affiliations and
// acknowledgments out of this file. Your cover letter (submitted separately
// in ScholarOne) must state the paper category and the word count, including
// references and appendices.

#import "@preview/jaunty-jais:0.1.0": jais, appendix

#show: jais.with(
  title: [Digital Transformation and Organizational Resilience: A Longitudinal Study of Enterprise Systems Adoption],
  abstract: [
    Digital transformation has become a strategic imperative for organizations operating in turbulent environments. Drawing on dynamic capabilities theory, this study examines how enterprise systems adoption shapes organizational resilience over time. We conducted a three-year longitudinal field study of twelve organizations in financial services and healthcare. Resilience outcomes depend less on the technical capabilities of adopted systems than on whether organizations develop complementary routines for sensing environmental change and reconfiguring digital resources. We identify three adoption trajectories and show that organizations following an adaptive trajectory achieve higher resilience than those following compliance-driven or avoidance trajectories.
  ],
  keywords: ("Digital Transformation", "Organizational Resilience", "Enterprise Systems", "Dynamic Capabilities", "Longitudinal Study"),
)

// Capitalize the main words of headings. JAIS allows at most three levels.
= Introduction

Information systems researchers have long recognized that technology adoption is an ongoing organizational process rather than a discrete event @orlikowski1992duality. As enterprises invest in digital transformation, questions about how these investments become durable organizational capabilities remain open.#footnote[JAIS uses footnotes, not endnotes. Place the footnote mark after punctuation.] Prior work has tended to examine adoption outcomes at a single point in time @brynjolfsson2022computers.

This study examines how the trajectory of enterprise systems adoption shapes organizational resilience over three years. Following #cite(<creswell2017research>, form: "prose"), we use a mixed-methods longitudinal design suited to process-level questions. Our research context faces simultaneous pressure from regulatory change, competitive disruption, and operational complexity @brown2023fault @gupta2018economic.

= Theoretical Background

Dynamic capabilities theory holds that competitive advantage accrues to firms that can sense environmental shifts, seize opportunities, and reconfigure resources @orlikowski1992duality. Behavioral intentions are shaped by social influence and facilitating conditions as much as by perceived usefulness @venkatesh2012consumer.

== Organizational Resilience

We define organizational resilience as the capacity to absorb disruption while maintaining operations and then adapt structural routines to new demands. Quotations of more than 40 words are indented and set in italics:

#quote(block: true)[
  Organizations that build resilience do not simply bounce back to a prior state. They reconfigure routines, reallocate resources, and revise the assumptions that guided earlier investments, so that the next disruption meets an organization that has already learned from the last one and has the slack to respond.
]

=== Measuring Resilience

Resilience is measured at each time point with a multi-item scale adapted from prior work @creswell2017research[p. 42].

= Method

We used a longitudinal multiple-case design with data collected at three time points across twelve organizations. @fig:design shows the research design, and @tab:stats summarizes the sample.

#figure(
  rect(width: 4.5in, height: 2.25in, fill: luma(230)),
  caption: [Longitudinal Research Design],
) <fig:design>

// Table captions go above the table with main words capitalized. Put table
// notes in the last row. In cells, capitalize only the first word.
#figure(
  table(
    columns: (2.2fr, 1fr, 1.4fr),
    align: (left, center, center),
    table.header([Variable], [Mean], [Standard deviation]),
    [Digital transformation capability], [3.84], [0.72],
    [Organizational resilience (T3)], [4.12], [0.65],
    [Enterprise system maturity], [3.97], [0.81],
    [Environmental uncertainty], [4.23], [0.58],
    table.cell(colspan: 3, align: left)[_Note:_ n = 12 organizations, 847 respondents.],
  ),
  caption: [Descriptive Statistics for Key Study Variables],
) <tab:stats>

= Discussion

Organizations that followed an adaptive trajectory achieved higher resilience at T3 than those following other trajectories. For practice, the adoption journey matters as much as the adoption decision.

#bibliography("references.bib", title: "References")

// Appendices: level-1 headings become "Appendix A. ...", "Appendix B. ...".
#show: appendix

= Survey Instrument

All items were measured on a seven-point Likert scale anchored at 1 ("strongly disagree") and 7 ("strongly agree").

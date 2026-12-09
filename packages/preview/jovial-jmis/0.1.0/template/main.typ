// main.typ — anonymized JMIS manuscript.
//
// JMIS wants two files: this anonymized manuscript and a cover letter that
// includes the title page. Fill in title-page.typ for the cover letter.
// Keep author names and acknowledgments out of this file.

#import "@preview/jovial-jmis:0.1.0": jmis

#show: jmis.with(
  title: [Digital Transformation and Organizational Resilience: A Longitudinal Study of Enterprise Systems Adoption],
  // Up to 150 words, with no citations.
  abstract: [
    Digital transformation has become a strategic imperative for organizations operating in turbulent environments. Drawing on dynamic capabilities theory, this study examines how enterprise systems adoption shapes organizational resilience over time. We conducted a three-year longitudinal field study of twelve organizations in financial services and healthcare. Resilience outcomes depend less on the technical capabilities of adopted systems than on whether organizations develop complementary routines for sensing environmental change and reconfiguring digital resources. We identify three adoption trajectories and show that organizations following an adaptive trajectory achieve higher resilience than those following compliance-driven or avoidance trajectories. We discuss implications for IS research and practice.
  ],
  keywords: ("digital transformation", "organizational resilience", "enterprise systems", "dynamic capabilities", "longitudinal study"),
  // JMIS wants figures and tables at the end of the paper. Set this to false
  // to see them inline while you write.
  figures-at-end: true,
)

= Introduction

Information systems researchers have long recognized that technology adoption is an ongoing organizational process rather than a discrete event @orlikowski1992duality. As enterprises invest in digital transformation, questions about how these investments become durable organizational capabilities remain open. Prior work has tended to examine adoption outcomes at a single point in time, obscuring the processes through which organizations develop resilience in response to disruption @brynjolfsson2022computers.

This study examines how the trajectory of enterprise systems adoption shapes organizational resilience over three years. Following Creswell and Creswell @creswell2017research, we use a mixed-methods longitudinal design suited to process-level questions. Our research context, financial services and healthcare, faces simultaneous pressure from regulatory change, competitive disruption, and operational complexity @brown2023fault @gupta2018economic.

= Theoretical Background

Dynamic capabilities theory holds that competitive advantage accrues to firms that can sense environmental shifts, seize opportunities, and reconfigure resources @orlikowski1992duality. Institutional theory offers a complementary view: organizations adopt enterprise systems to improve operations and to signal legitimacy. Behavioral intentions are shaped by social influence and facilitating conditions as much as by perceived usefulness @venkatesh2012consumer.

== Organizational Resilience

We define organizational resilience as the capacity to absorb disruption while maintaining operations and then adapt structural routines to new demands.

=== Measuring Resilience

Resilience is measured at each time point with a multi-item scale adapted from prior work. Citations can carry page numbers, too @creswell2017research[p. 42].

= Method

We used a longitudinal multiple-case design with data collected at three time points (T1, T2, T3) across twelve organizations. @fig:design shows the research design, and @tab:stats summarizes the sample.

#figure(
  rect(width: 4.5in, height: 2.25in, fill: luma(230)),
  caption: [Longitudinal research design. Each organization was observed at three time points separated by twelve-month intervals.],
) <fig:design>

#figure(
  table(
    columns: (2.5fr, 1fr, 1fr),
    align: (left, center, center),
    stroke: none,
    table.hline(),
    table.header([Variable], [Mean], [SD]),
    table.hline(stroke: 0.5pt),
    [Digital transformation capability], [3.84], [0.72],
    [Organizational resilience (T3)], [4.12], [0.65],
    [Enterprise system maturity], [3.97], [0.81],
    [Environmental uncertainty], [4.23], [0.58],
    table.hline(),
  ),
  caption: [Descriptive statistics for key study variables (n = 12 organizations, 847 respondents).],
) <tab:stats>

= Discussion

Organizations that followed an adaptive trajectory, characterized by iterative experimentation and routine reconfiguration, achieved higher resilience at T3 than those following other trajectories. For practice, the adoption journey matters as much as the adoption decision.

#bibliography("references.bib", title: "References")

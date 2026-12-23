#import "@preview/groundwork-proposal:1.0.0": alignment-table, proposal, timeline

#show: proposal.with(
  title: "Your working title: topic, group and setting",
  author: "Your name",
  programme: "MSc Your Programme",
  supervisor: "Dr Name",
  date: "January 2027",
)

= Background and problem
Say what is known, what is missing and who is affected. Two or three paragraphs are usually enough. End with the gap your study will address.

= Aim and research questions
State one aim. Then show how each question will be answered.

#figure(
  alignment-table(
    (question: [How do first-year students choose sources?], data: [12 interviews], analysis: [Thematic analysis]),
    (question: [Is confidence linked to library use?], data: [Survey, 80 or more replies], analysis: [Correlation]),
  ),
  caption: [Research questions, data and analysis],
)

= Methods
Describe the design, sample, data collection and analysis. Explain why each choice suits the questions above.

= Ethics and access
Cover consent, confidentiality, data storage and any permission you need before you start.

= Timeline
#figure(
  timeline(
    periods: 12,
    unit: "Week",
    ("Literature review", 1, 4),
    ("Ethics approval", 2, 4),
    ("Data collection", 5, 7),
    ("Analysis", 7, 9),
    ("Writing up", 8, 11),
    ("Proofreading", 12, 12),
  ),
  caption: [Twelve-week plan],
)

= Risks and limits
Name the two or three things most likely to go wrong and what you will do about each.

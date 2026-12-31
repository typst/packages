// ============================================================
//  CONTROL PANEL
//  Every size, gap and color of the resume. Change a value once
//  and it updates everywhere, in main.typ, data.typ and inline.typ.
//  Lengths can be pt, mm, cm, in or em.
// ============================================================

#let settings = (
  // — Page —
  paper: "a4", // or "us-letter"
  margin: (x: 1cm, y: 0.3cm), // also (left: …, right: …, top: …, bottom: …)
  lang: "en",

  // — Font sizes —
  font: "Libertinus Serif",
  text-size: 9.6pt, // everything not listed below
  name-size: 20pt, // name at the top
  section-size: 10.5pt, // section titles
  entry-size: 10.5pt, // titles of jobs and projects
  skill-size: 10pt, // technical skills
  name-tracking: 2pt, // space between the letters of the name
  section-tracking: 1pt, // and of the section titles

  // — Colors —
  accent: rgb("#000080"), // name, titles, links, skills
  text-color: rgb("#000000"),
  section-color: rgb("#444444"),
  rule-color: rgb("#000000"), // line under a section title

  // — Links —
  link-style: "labels", // or "icons", which needs the Font Awesome 7 fonts
  underline-links: true,
  icons: (:), // more icons by address, e.g. ("kaggle.com": "kaggle")

  // — Spacing. Gaps are added to the normal line distance, so many are
  //   negative. A larger number gives more space. —
  leading: 0.65em, // between lines and bullets
  name-gap: 1pt, // above the name
  section-gap: -5pt, // above a section title
  rule-width: 1pt, // thickness of the line under a section title
  rule-gap: -6pt, // that line to the content
  content-inset: 8pt, // left and right of the content
  education-gap: -3pt, // between two schools
  entry-gap: -4pt, // between two jobs or projects
  entries-end-gap: 3pt, // after the last job or project of a section
  skill-gap: -2.5pt, // between two rows of skills

  // — Words and marks —
  date-format: "[month repr:short] [year]", // "[month]/[year]" prints 05/2026
  present: "Present",
  bullet: "•",
  highlight-separator: "•",
  contact-separator: "  |  ",
  contact-per-row: 3,
)

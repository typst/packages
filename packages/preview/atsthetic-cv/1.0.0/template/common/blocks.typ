#import "@preview/atsthetic-cv:1.0.0": generate-blocks

#let (
  init-cv,
  header,
  section,
  activity,
  skills,
  skill: s,
) = generate-blocks(
  name: "Jane Doe",
  title: [Full-stack Developer],
  additional-info: [Based in Madrid, Spain (UTC+1)],
  summary: context [
    #box(heading(level: 2, text(size: text.size)[Summary])) --- Full-stack
    developer with 3+ years of experience building production systems end to
    end, from frontend interfaces to backend infrastructure and DevOps
    tooling.],
  email: "jane.doe@example.com",
  socials: (
    (type: [Website], display: [example.com], url: "https://example.com"),
    (type: [Tel], display: [+1 (555) 123-4567], url: "tel:+15551234567"),
    (type: [Github], display: [\@janedoe], url: "https://github.com/janedoe"),
  ),
  colors: (
    foreground: rgb("#504945"),
    muted: rgb("#504945").transparentize(85%),
    accent: rgb("#B57614"),
  ),
  font-size: 8pt,
  font-family: "Space Grotesk",
)

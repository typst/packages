// Content from JSON. See data.typ and inline.typ for the other two ways to write it.
#import "@preview/pepe-resume:0.1.0": cv, sde
#import "settings.typ": settings // sizes, spacing, colors and links

#sde( // one page; use `cv` for the full version
  json("resume.json"),
  hide: (), // e.g. ("achievements", "highlights.title", "projects.tech")
  titles: (:), // e.g. (experience: "Internships")
  max-entries: (:), // e.g. (experience: 2, projects: 3)
  ..settings,
)

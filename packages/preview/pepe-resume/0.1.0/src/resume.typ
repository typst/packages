#import "data.typ": *
#import "kit.typ": kit

// What differs between the two layouts. Any of it can be overridden per call.
#let presets = (
  cv: (
    sections: (
      "highlights", "summary", "education", "experience", "open_source",
      "projects", "achievements", "positions", "skills", "other",
    ),
    titles: (experience: "Work Experience", open_source: "Open Source Contributions"),
    group-projects: true,
    max-entries: (:),
  ),
  sde: (
    sections: (
      "highlights", "education", "experience", "open_source",
      "projects", "achievements", "positions", "skills", "other",
    ),
    titles: (experience: "Experience", open_source: "Open Source"),
    group-projects: false,
    max-entries: (education: 1),
  ),
)

#let base-titles = (
  highlights: "Highlights",
  summary: "Summary",
  education: "Education",
  projects: "Projects",
  achievements: "Achievements",
  positions: "Positions of Responsibility",
  skills: "Technical Skills",
)

#let section-names = presets.cv.sections

// Everything `hide` accepts
#let hideable = {
  let entry-parts = ("href", "links", "tech", "subtitle", "bullets")
  let parts = (experience: entry-parts, open_source: entry-parts, projects: entry-parts, education: ("degree", "score"))
  ("header", "contact")
  section-names
  section-names.map(name => name + ".title")
  parts.pairs().map(((name, fields)) => fields.map(field => name + "." + field)).flatten()
}

/// Renders a resume object, usually `json("resume.json")`.
/// Settings not listed here (links, fonts, colors, spacing …) are those of `kit`.
#let resume(
  data,
  layout: "cv",
  sections: auto, // order of the sections; one that is left out is not printed
  titles: (:), // e.g. (experience: "Internships")
  hide: (), // e.g. ("summary", "highlights.title", "projects.tech")
  show-dates: ("education", "experience", "open_source"), // sections that print dates
  max-entries: (:), // e.g. (experience: 2, projects: 3)
  max-bullets: none, // per entry
  group-projects: auto, // one section per project `type`
  project-order: (), // order of those types; the rest follow
  group-title: "{type} Projects",
  ..look,
) = {
  // — Settings —
  if layout not in presets { panic("pepe-resume: layout must be \"cv\" or \"sde\", not \"" + str(layout) + "\"") }
  let preset = presets.at(layout)
  let sections = if sections == auto { preset.sections } else { sections }
  let titles = base-titles + preset.titles + titles
  let group-projects = if group-projects == auto { preset.group-projects } else { group-projects }
  let max-entries = preset.max-entries + max-entries
  let check(names, allowed, setting) = for name in names {
    if name not in allowed {
      panic("pepe-resume: " + setting + " does not know \"" + name + "\". Use: " + allowed.join(", "))
    }
  }
  check(sections, section-names, "sections")
  check(titles.keys(), section-names, "titles")
  check(max-entries.keys(), section-names, "max-entries")
  check(show-dates, ("education", "experience", "open_source", "projects"), "show-dates")

  // — Data —
  let data = if "basics" in data { from-json-resume(data) } else { data }
  let name = need(data, "name", "the resume")
  // The file itself may hide things too.
  let hide = as-list(hide) + as-list(get(data, "hide"))
  check(hide, hideable, "hide")
  let limit(items, count) = if count == none { items } else { items.slice(0, calc.min(count, items.len())) }
  let field(item, section, key) = if section + "." + key not in hide { get(item, key) }

  // — Parts —
  let ui = kit(..look)
  let (rich, bullets) = ui
  let section(key, title, body) = (ui.section)(title, body, heading: key + ".title" not in hide)

  let entries(key, title, items) = section(key, title, for item in items {
    let field = field.with(item, key)
    (ui.entry)(
      need(item, "title", "every entry of \"" + key + "\""),
      bullets(limit(shown(field("bullets")), max-bullets)),
      href: field("href"),
      subtitle: field("subtitle"),
      from: get(item, "from"),
      to: get(item, "to"),
      links: field("links"),
      tech: field("tech"),
      dates: key in show-dates,
    )
  })

  let projects(items) = {
    let kind(project) = if group-projects { get(project, "type") }
    let kinds = items.map(kind).dedup()
    let ordered = project-order.filter(k => k in kinds)
    for k in ordered + kinds.filter(k => k not in ordered) {
      let title = if k == none { titles.projects } else { group-title.replace("{type}", k) }
      entries("projects", title, items.filter(p => kind(p) == k))
    }
  }

  let education(items) = for (i, item) in items.enumerate() {
    (ui.school)(
      need(item, "institution", "every entry of \"education\""),
      degree: field(item, "education", "degree"),
      score: field(item + (score: get(item, "score", default: get(item, "gpa"))), "education", "score"),
      from: get(item, "from"),
      to: get(item, "to"),
      dates: "education" in show-dates,
      last: i == items.len() - 1,
    )
  }

  let render(key, items) = {
    if key == "projects" { projects(items) }
    else if key in ("experience", "open_source") { entries(key, titles.at(key), items) }
    else if key == "other" {
      for item in items { section(key, need(item, "title", "every entry of \"other\""), bullets(get(item, "bullets"))) }
    } else {
      section(key, titles.at(key), {
        if key == "highlights" { (ui.highlights)(..items) }
        else if key == "summary" { items.map(rich).join(parbreak()) }
        else if key == "education" { education(items) }
        else if key == "skills" { (ui.skills)(..items) }
        else { bullets(items) }
      })
    }
  }

  // — Page —
  show: ui.setup.with(name: name)
  if "header" not in hide {
    (ui.header)(name, contact: if "contact" in hide { () } else { as-list(get(data, "contact")) })
  }
  for key in sections.filter(key => key not in hide) {
    let items = limit(shown(get(data, key)), max-entries.at(key, default: none))
    if items.len() > 0 { render(key, items) }
  }
}

/// Full CV: every section, projects grouped by type.
#let cv = resume.with(layout: "cv")

/// One-page software engineering resume.
#let sde = resume.with(layout: "sde")

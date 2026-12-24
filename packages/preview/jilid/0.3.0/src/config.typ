#import "cover-options.typ": (
  check-order, cover-defaults, cover-id-position-rule, cover-label-rule,
  cover-rules, cover-text-args, cover-text-styles,
)
#import "utils.typ": hook, one-of

#let defaults = (
  cover: cover-defaults,
  footer: (
    left: none,
    center: none,
    right: none,
    line: false,
    size: 9pt,
    weight: "bold",
    render: auto,
  ),
  text: (font: auto, size: 12pt),
  paragraph: (
    justify: true,
    indent: 0.63cm,
    leading: 0.575em,
    spacing: 1.15em,
  ),
  list: (indent: 0cm, marker-width: 0.75cm),
  chapter: (
    label: auto,
    numbering: "I",
    size: 12pt,
    weight: "bold",
    upper: true,
    above: 24pt,
    below: 18pt,
    page-break: true,
  ),
  section: (
    label: auto,
    numbering: "1.1.",
    size: 12pt,
    weight: "bold",
    upper: false,
    above: 24pt,
    below: 18pt,
    indent: 0cm,
  ),
  subsection: (
    numbering: "1.1.1.",
    size: 12pt,
    weight: "bold",
    upper: false,
    above: 14pt,
    below: 18pt,
    indent: 0cm,
  ),
  subsubsection: (
    numbering: "1.1.1.1.",
    size: 12pt,
    weight: "bold",
    upper: false,
    above: 12pt,
    below: 18pt,
    indent: 0cm,
  ),
  appendix: (
    label: auto,
    short-label: auto,
    group-title: auto,
    numbering: "1",
    show-number: true,
    weight: "regular",
    upper: false,
  ),
  caption: (size: 10pt, gap: 1em, render: auto),
  footnote: (size: auto),
  link: (font: auto, size: 0.85em, fill: blue.darken(20%), underline: true),
  figure: (label: auto, above: auto, below: auto),
  equation: (label: auto),
  table: (
    label: auto,
    size: 10pt,
    breakable: false,
    header: (fill: none, weight: "regular"),
    lines: "all",
    above: auto,
    below: auto,
  ),
  page-numbers: (
    front: bottom + center,
    body: bottom + center,
    chapter-start: bottom + center,
    appendix: auto,
    front-numbering: "i",
    appendix-count: "body",
    label: auto,
    edge: auto,
  ),
  references: (title: auto, leading: auto, spacing: auto),
  outlines: (
    order: ("contents", "tables", "figures", "code", "appendices"),
    contents: (
      title: auto,
      depth: 3,
      indent: "title",
      appendices: false,
      chapter: (weight: "bold"),
      leading: auto,
      spacing: auto,
    ),
    tables: (title: auto, min-items: 1, leading: auto, spacing: auto),
    figures: (title: auto, min-items: 1, leading: auto, spacing: auto),
    code: (title: auto, min-items: 1, leading: auto, spacing: auto),
    appendices: (title: auto, min-items: 1, leading: auto, spacing: auto),
    leader: ".",
    align-titles: "each",
  ),
  code: (
    label: auto,
    fill: luma(240),
    font: auto,
    size: 10pt,
    zebraw: true,
  ),
)

// The values that each option accepts.
#let numbering-rule = (
  check: v => v == none or type(v) in (str, function),
  message: "must be none, a numbering pattern or a function",
)
#let is-page-position(v) = (
  v == none or (type(v) == alignment and v.y in (top, bottom))
)
#let page-position-rule = (
  check: is-page-position,
  message: "must be none or a top or bottom alignment, e.g. `bottom + right`",
)
#let length-or-auto = (
  check: v => v == auto or type(v) == length,
  message: "must be auto or a length",
)
#let positive-integer = (
  check: v => type(v) == int and v >= 1,
  message: "must be a positive integer",
)
#let rules = (
  ..cover-rules,
  "cover.logo.width": (
    check: v => v == auto or type(v) in (length, relative, ratio),
    message: "must be auto or an image width",
  ),
  "cover.lecturers.id-pos": cover-id-position-rule,
  "cover.students.id-pos": cover-id-position-rule,
  "cover.students.columns": (
    check: v => v == auto or (type(v) == int and v >= 1),
    message: "must be auto or a whole number of 1 or more, e.g. `2`",
  ),
  "cover.render": hook,
  "footer.line": one-of(true, false),
  "footer.render": hook,
  "caption.render": hook,
  "footnote.size": (
    check: v => v == auto or (type(v) == length and v.em == 0),
    message: "must be auto or a size without em, e.g. `10pt`",
  ),
  "chapter.label": cover-label-rule,
  "section.label": cover-label-rule,
  "appendix.label": cover-label-rule,
  "appendix.short-label": cover-label-rule,
  "appendix.group-title": cover-label-rule,
  "code.label": cover-label-rule,
  "figure.label": cover-label-rule,
  "figure.above": length-or-auto,
  "figure.below": length-or-auto,
  "equation.label": cover-label-rule,
  "table.label": cover-label-rule,
  "table.above": length-or-auto,
  "table.below": length-or-auto,
  "table.lines": one-of("all", "horizontal", "none"),
  "page-numbers.label": cover-label-rule,
  "page-numbers.edge": length-or-auto,
  "references.title": cover-label-rule,
  "references.leading": length-or-auto,
  "references.spacing": length-or-auto,
  "outlines.contents.title": cover-label-rule,
  "outlines.tables.title": cover-label-rule,
  "outlines.figures.title": cover-label-rule,
  "outlines.code.title": cover-label-rule,
  "outlines.appendices.title": cover-label-rule,
  "chapter.numbering": numbering-rule,
  "section.numbering": numbering-rule,
  "subsection.numbering": numbering-rule,
  "subsubsection.numbering": numbering-rule,
  "appendix.numbering": numbering-rule,
  "chapter.page-break": one-of(true, false, "odd"),
  "appendix.show-number": one-of(true, false),
  "table.breakable": one-of(true, false),
  "page-numbers.front": page-position-rule,
  "page-numbers.body": page-position-rule,
  "page-numbers.chapter-start": page-position-rule,
  "page-numbers.appendix": (
    check: v => v == auto or is-page-position(v),
    message: "must be auto, none or a top or bottom alignment",
  ),
  "page-numbers.front-numbering": (
    check: v => type(v) in (str, function),
    message: "must be a numbering pattern or a function",
  ),
  "page-numbers.appendix-count": one-of("body", "front"),
  "outlines.align-titles": one-of("each", "shared", none),
  "outlines.contents.appendices": one-of(true, false),
  "outlines.contents.depth": positive-integer,
  "outlines.contents.indent": (
    check: v => v in ("title", auto) or type(v) in (length, relative),
    message: "must be \"title\", auto or a length, e.g. `1cm`",
  ),
  "code.zebraw": (
    check: v => type(v) in (bool, dictionary),
    message: "must be true, false, or a dictionary of zebraw options, e.g. `(lang: false)`",
  ),
)
#for name in defaults.outlines.order {
  for key in ("leading", "spacing") {
    rules.insert("outlines." + name + "." + key, length-or-auto)
  }
  if name != "contents" {
    rules.insert("outlines." + name + ".min-items", positive-integer)
  }
}

#let text-style-paths = (
  cover-text-styles
    + (
      "text",
      "chapter",
      "section",
      "subsection",
      "subsubsection",
      "appendix",
      "caption",
      "link",
      "code",
      "table",
      "table.header",
      "footer",
      "outlines.contents.chapter",
    )
)

// The margins for `margin: "print"` and `margin: "digital"`.
#let margin-presets = (
  print: (top: 3cm, bottom: 3cm, left: 4cm, right: 3cm),
  digital: 1in,
)

/// Apply overrides to a base configuration.
///
/// - base: Values to keep when no override applies.
/// - user: Overrides from a preset or document.
/// - schema: Defaults that define which options merge by key.
/// - path: Parent option path. Use an empty path for a top-level merge.
/// - source: Optional label for errors.
///
/// Returns merged option groups.
#let merge(base, user, schema: defaults, path: "", source: none) = {
  let out = base
  let prefix = if source == none { "jilid: " } else {
    "jilid: " + source + ": "
  }
  let choices = schema.keys()
  if path in text-style-paths {
    choices += cover-text-args.filter(k => k not in schema)
  }
  if path in ("footer", "outlines.contents.chapter") {
    choices += ("upper", "underline")
  }
  for (key, value) in user {
    let name = if path == "" { key } else { path + "." + key }
    assert(
      key in choices,
      message: prefix
        + "unknown option `"
        + name
        + "`. Valid options here: "
        + choices.map(k => "`" + k + "`").join(", ")
        + ".",
    )
    if name == "cover" and value == none {
      out.insert(key, none)
      continue
    }
    let default = schema.at(key, default: none)
    if type(default) == dictionary {
      let example = if name in text-style-paths {
        "size"
      } else {
        default.keys().first()
      }
      assert(
        type(value) == dictionary,
        message: prefix
          + "option `"
          + name
          + "` expects a dictionary, e.g. `"
          + name
          + ": ("
          + example
          + ": ...)`.",
      )
      let prior = base.at(key)
      if prior == none { prior = default }
      out.insert(key, merge(
        prior,
        value,
        schema: default,
        path: name,
        source: source,
      ))
    } else {
      if name == "cover.order" {
        check-order(
          value,
          name,
          defaults.cover.order,
          prefix,
          "block",
          allow-content: true,
        )
      }
      if name == "outlines.order" {
        check-order(value, name, defaults.outlines.order, prefix, "list")
      }
      if name in rules {
        let rule = rules.at(name)
        assert(
          (rule.check)(value),
          message: prefix
            + "option `"
            + name
            + "` "
            + rule.message
            + ", not "
            + repr(value)
            + ".",
        )
      }
      out.insert(key, value)
    }
  }
  out
}

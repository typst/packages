#import "config.typ": margin-presets

#let replaced-options = (
  "cover.top": "set `above` on your first visible block",
  "cover.logo-width": "use `cover.logo.width`",
  "cover.kind-pos": "move `kind` in `cover.order`",
  "cover.gap": "set `cover.course.above`, `cover.lecturers.above` or `cover.students.above`",
  "cover.gap-institution": "set `above` on your first visible institution block",
  "cover.gap-logo": "set `cover.logo.above` and `above` on your next visible block",
  "cover.student-columns": "use `cover.students.columns`",
  "cover.student-id-pos": "use `cover.students.id-pos`",
  "cover.details": "use `cover.cover-details`",
  "cover.label": "set `size` on each labeled block or style its `label` content",
  "cover.lecturer-name": "use `cover.lecturers`",
  "cover.student-name": "use `cover.students`",
  "cover.id": "set `size` on `cover.lecturers` or `cover.students` for IDs",
  "cover.institution": "style `cover.university`, `cover.faculty`, `cover.department`, `cover.program` and `cover.year` individually",
  "cover.institution-order": "use `cover.order` for all blocks, including institution lines",
  "cover.institution-render": "insert your institution content in `cover.order` or use `cover.render`",
  "labels.course": "use `cover.course.label`",
  "labels.lecturer": "use `cover.lecturers.label`",
  "labels.lecturer-id": "use `cover.lecturers.id-label`",
  "labels.students": "use `cover.students.label`",
  "labels.student-id": "use `cover.students.id-label`",
  "labels.faculty": "use `cover.faculty.label`",
  "labels.department": "use `cover.department.label`",
  "labels.program": "use `cover.program.label`",
  headings: "use `chapter`, `section`, `subsection`, `subsubsection` and `appendix` for `h1`, `h2`, `h3`, `h4` and `appendix`. Rename `uppercase` to `upper` and `pagebreak` to `page-break`",
  "typography.font-family": "use `text.font`",
  "typography.font-size": "use `text.size`",
  "typography.caption-size": "use `caption.size`",
  "typography.caption-gap": "use `caption.gap`",
  "typography.caption": "use `caption.render`",
  "typography.url": "use `link`",
  "paragraph.list-indent": "use `list.indent`",
  "paragraph.marker-width": "use `list.marker-width`",
  "numbering.chapter": "use `chapter.numbering`",
  "numbering.heading": "use `section.numbering`, `subsection.numbering` and `subsubsection.numbering`",
  "numbering.appendix": "use `appendix.numbering`",
  "numbering.appendix-prefix": "use `appendix.show-number`",
  "labels.chapter": "use `chapter.label`",
  "labels.section": "use `section.label`",
  "labels.appendix": "use `appendix.label`",
  "labels.appendix-short": "use `appendix.short-label`",
  "labels.appendices": "use `appendix.group-title`",
  "labels.code": "use `code.label`",
  "labels.figure": "use `figure.label`",
  "labels.table": "use `table.label`",
  "labels.equation": "use `equation.label`",
  "labels.page": "use `page-numbers.label`",
  "labels.toc": "use `outlines.contents.title`",
  "labels.lot": "use `outlines.tables.title`",
  "labels.lof": "use `outlines.figures.title`",
  "labels.loc": "use `outlines.code.title`",
  "labels.appendix-list": "use `outlines.appendices.title`",
  "labels.bibliography": "use `references.title`",
  "typography.table-size": "use `table.size`",
  "numbering.front": "use `page-numbers.front-numbering`",
  "numbering.back": "use `page-numbers.appendix-count`",
  "numbering.position": "use `page-numbers: (body: top + right)` for top numbering or keep its default bottom position",
  "footer.enabled": "remove footer text and `footer.render` and set each `page-numbers` position to `none` to hide both",
  "footer.show-page-number": "set each `page-numbers` position to `none` to hide numbers",
  "footer.page-number-align": "set each bottom `page-numbers` position to `bottom +` your horizontal alignment",
  "footer.text": "put text options directly in `footer`",
  "outlines.toc": "use `outlines.order` to show or hide `contents`",
  "outlines.tables": "use `outlines.order` to show or hide `tables`",
  "outlines.figures": "use `outlines.order` to show or hide `figures`",
  "outlines.codes": "use `outlines.order` to show or hide `code`",
  "outlines.appendices": "use `outlines.order` to show or hide `appendices`",
  "outlines.depth": "use `outlines.contents.depth`",
  "outlines.toc-appendices": "use `outlines.contents.appendices`",
  "outlines.h1": "use `outlines.contents.chapter`",
  "outlines.toc-indent": "use `outlines.contents.indent`",
  typography: "use `text`, `caption`, `link` and `table`",
  numbering: "use `page-numbers` for pages and set `numbering` in each heading or appendix group",
  labels: "set `label` or `title` in each option group, including `references.title`",
  include-cover: "use `cover: none` to hide a cover, omit `include-cover` for automatic display, or use `title: []` to show a cover without a title",
)

#let outline-switches = (
  "outlines.tables",
  "outlines.figures",
  "outlines.appendices",
)

#let check-replaced-options(options, source: none) = {
  let prefix = if source == none { "jilid: " } else {
    "jilid: " + source + ": "
  }
  let hits = ()
  for (path, replacement) in replaced-options {
    let keys = path.split(".")
    let opts = if keys.len() == 1 { options } else {
      options.at(keys.first(), default: none)
    }
    let key = keys.last()
    if type(opts) != dictionary or key not in opts { continue }
    if path in outline-switches and type(opts.at(key)) != bool { continue }
    // a hit inside a group already tells what to do with that group.
    if hits.any(((hit, _)) => hit.starts-with(path + ".")) { continue }
    hits.push((path, replacement))
  }
  if hits.len() == 0 { return }
  let (path, replacement) = hits.first()
  assert(
    false,
    message: prefix
      + if hits.len() == 1 {
        "`" + path + "` was replaced. Please " + replacement + "."
      } else {
        "these options were replaced:"
        for (path, replacement) in hits {
          "\n- `" + path + "`: " + replacement + "."
        }
      },
  )
}

// Turn one person or a list of people into a list.
// `option` is the argument name that errors show.
#let people(value, option) = {
  let list = if type(value) == dictionary { (value,) } else { value }
  let example = option + ": ((name: \"Nama\", id: \"1001\"),)"
  assert(
    type(list) == array,
    message: "jilid: `"
      + option
      + "` must be a list of people, e.g. `"
      + example
      + "`.",
  )
  for p in list {
    assert(
      type(p) == dictionary and "name" in p,
      message: "jilid: each entry of `"
        + option
        + "` must be `(name: .., id: ..)`, e.g. `"
        + example
        + "`. Got "
        + repr(p)
        + ".",
    )
  }
  list
}

#let content-arg(value, option, example) = assert(
  value == none or type(value) == content,
  message: "jilid: `"
    + option
    + "` must be content, e.g. `"
    + example
    + "`, not a path string.",
)

// Check the arguments outside the option groups.
// `config.rules` checks the option groups.
#let check-args(
  logo: none,
  bibliography: none,
  cover-details: (),
  margin: none,
) = {
  content-arg(logo, "logo", "logo: image(\"logo.png\")")
  content-arg(
    bibliography,
    "bibliography",
    "bibliography: bibliography(\"refs.bib\")",
  )
  for row in cover-details {
    assert(
      type(row) == array and row.len() == 2,
      message: "jilid: each `cover-details` entry must be a (label, value) pair, e.g. `(([Mitra Kolaborator], [Nama Mitra]),)`. Note the trailing comma for a single entry.",
    )
  }
  assert(
    type(margin) != str or margin in margin-presets,
    message: "jilid: `margin` must be \"print\", \"digital\" or a `page.margin` value such as `2.5cm` or `(x: 2cm, y: 3cm)`.",
  )
}

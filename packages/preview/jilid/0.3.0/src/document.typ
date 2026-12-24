#import "config.typ": defaults, margin-presets
#import "preset.typ": not-set, resolve-options
#import "../presets/mod.typ": registry
#import "validate.typ": check-args, people
#import "labels.typ": resolve as resolve-labels
#import "rules/text.typ": para-rules, text-rules
#import "rules/headings.typ": heading-rules
#import "rules/figures.typ": figure-rules
#import "rules/tables.typ": table-rules
#import "rules/refs.typ": ref-rules
#import "state.typ": bibliography-start
#import "pages/breaks.typ": opening-break
#import "pages/cover.typ": cover-layout, cover-page
#import "pages/footer.typ": page-footer, page-header
#import "matter.typ": flow
#import "utils.typ": plain

/// Formats a report, proposal or thesis for an Indonesian university.
///
/// Use it as a show rule at the top of the file.
/// jilid makes the cover, the front matter, the lists of contents, figures and tables, the chapters, the bibliography and the appendices.
///
/// = Example
///
/// ```
/// #show: jilid.with(
///   title: [Judul Laporan],
///   students: (name: "Nama Mahasiswa", id: "1000000001"),
///   university: "Universitas Negeri",
///   year: "2026",
/// )
///
/// = Pendahuluan
/// ```
///
/// = Options
///
/// Pass only changed settings, such as `chapter: (size: 14pt)`.
/// See README option sections for available keys and defaults.
///
/// - title (content, str): The document title. If it is not empty, jilid makes a cover.
/// - kind (content, str, none): The document type, such as Laporan Praktikum or Skripsi.
/// - subtitle (content, str): A second title line under the title.
/// - cover-details (array): Extra (label, value) rows under the title, such as `(([Mitra], [Nama Mitra]),)`.
/// - course (content, str): The course name.
/// - lecturers (dictionary, array): One or more lecturers as `(name: .., id: ..)`.
/// - students (dictionary, array): One or more students as `(name: .., id: ..)`.
/// - program (content, str): The study program.
/// - department (content, str): The department.
/// - faculty (content, str): The faculty.
/// - university (content, str): The university.
/// - year (content, str): The year on the cover.
/// - logo (content, none): The logo, such as `image("logo.png")`.
/// - bibliography (content, none): The result of `bibliography(..)`. jilid puts it after the last chapter.
/// - lang (str): The text language. `"id"` and `"en"` are built in.
/// - paper (str): The paper size, such as `"a4"`.
/// - margin (str, length, dictionary, auto): Set `"digital"` for 1 inch on each side.
///   Set `"print"` for a 4 cm left margin and 3 cm elsewhere.
///   Set `auto` for Typst's automatic margin.
/// - preset (none, str, dictionary): Select a bundled name or pass a local dictionary.
/// - override (array): List option paths to bypass their preset locks.
/// - body (content): The document. The show rule gives it to jilid.
/// -> content
#let jilid(
  /// The document title. If it is not empty, jilid makes a cover.
  title: "",
  /// The document type, such as Laporan Praktikum or Skripsi.
  kind: none,
  /// A second title line under the title.
  subtitle: "",
  /// Extra (label, value) rows under the title, such as `(([Mitra], [Nama Mitra]),)`.
  cover-details: (),
  /// The course name.
  course: "",
  /// One or more lecturers as `(name: .., id: ..)`.
  lecturers: (),
  /// One or more students as `(name: .., id: ..)`.
  students: (),
  /// The study program.
  program: "",
  /// The department.
  department: "",
  /// The faculty.
  faculty: not-set,
  /// The university.
  university: not-set,
  /// The year on the cover.
  year: "",
  /// The logo, such as `image("logo.png")`.
  logo: none,
  /// The result of `bibliography(..)`. jilid puts it after the last chapter.
  bibliography: none,
  /// The text language. `"id"` and `"en"` are built in.
  lang: not-set,
  /// The paper size, such as `"a4"`.
  paper: not-set,
  /// `"digital"`, `"print"` or any page margin value.
  margin: not-set,
  /// Set a custom bibliography title and control spacing within and between entries.
  references: defaults.references,
  /// Select a bundled preset by name or pass a local dictionary.
  /// Use `none` to skip preset loading.
  preset: none,
  /// List option paths to bypass their preset locks.
  override: (),
  /// Cover blocks and their order. Use `none` to hide your cover.
  cover: defaults.cover,
  /// Set footer text, alignment, and style.
  footer: defaults.footer,
  /// Set body font and size.
  text: defaults.text,
  /// Set paragraph alignment, indentation, and spacing.
  paragraph: defaults.paragraph,
  /// Set list indentation and marker width.
  list: defaults.list,
  /// Set chapter title style, numbering, and page breaks.
  chapter: defaults.chapter,
  /// Set level-two heading style, numbering, and reference labels.
  section: defaults.section,
  /// Set level-three heading style and numbering.
  subsection: defaults.subsection,
  /// Set style and numbering for headings at level four and deeper.
  subsubsection: defaults.subsubsection,
  /// Set appendix titles, numbering, and labels.
  appendix: defaults.appendix,
  /// Set image figure labels and space above and below each figure.
  figure: defaults.figure,
  /// Set labels for equation references.
  equation: defaults.equation,
  /// Set table labels, cell styles, borders, spacing, and page breaks.
  table: defaults.table,
  /// Set page number positions, formats, and reference labels.
  page-numbers: defaults.page-numbers,
  /// Set which contents and figure lists appear and how they look.
  outlines: defaults.outlines,
  /// Set caption spacing and appearance.
  caption: defaults.caption,
  /// Set footnote text size.
  footnote: defaults.footnote,
  /// Set web link font, size, color, and underline.
  link: defaults.link,
  /// Set code block highlighting, labels, and text style.
  code: defaults.code,
  /// The document. The show rule gives it to jilid.
  body,
  ..extra-args,
) = {
  assert(
    extra-args.pos().len() == 0,
    message: "jilid: expected one document body.",
  )
  let (
    lang,
    paper,
    margin,
    faculty,
    university,
    ..cfg,
  ) = resolve-options(
    preset,
    registry,
    (
      lang: lang,
      paper: paper,
      margin: margin,
      faculty: faculty,
      university: university,
      references: references,
      cover: cover,
      footer: footer,
      text: text,
      paragraph: paragraph,
      list: list,
      chapter: chapter,
      section: section,
      subsection: subsection,
      subsubsection: subsubsection,
      appendix: appendix,
      figure: figure,
      equation: equation,
      table: table,
      page-numbers: page-numbers,
      outlines: outlines,
      caption: caption,
      footnote: footnote,
      link: link,
      code: code,
      ..extra-args.named(),
    ),
    override: override,
  )
  check-args(
    logo: logo,
    bibliography: bibliography,
    cover-details: cover-details,
    margin: margin,
  )
  let students = people(students, "students")
  let lecturers = people(lecturers, "lecturers")

  let cfg = (
    cfg
      + (
        lang: lang,
        info: (
          title: title,
          kind: kind,
          subtitle: subtitle,
          cover-details: cover-details,
          course: course,
          lecturers: lecturers,
          students: students,
          program: program,
          department: department,
          faculty: faculty,
          university: university,
          year: year,
          logo: logo,
        ),
      )
  )
  let shown = cfg.cover != none and title not in ("", none)
  let plan = if shown and cfg.cover.render == auto {
    cover-layout(cfg.cover, cfg.info, cfg.lang)
  } else {
    (entries: (), missing: ())
  }
  cfg = resolve-labels(
    cfg,
    missing: plan.missing,
    has-bibliography: bibliography != none,
  )
  let cover-content = if shown { cover-page(cfg, plan.entries) }

  // Turn the student names into plain text for the PDF metadata.
  set document(title: title, author: students.map(s => plain(s.name)))

  set page(numbering: none)
  set page(header: page-header(cfg), footer: page-footer(cfg))
  set page(
    paper: paper,
    margin: if type(margin) == str { margin-presets.at(margin) } else {
      margin
    },
  )

  show: text-rules.with(cfg)
  show: heading-rules.with(cfg)
  show: figure-rules.with(cfg)
  show: ref-rules.with(cfg)

  show: it => {
    if shown { table-rules(defaults.table, cover-content) }
    table-rules(cfg.table, flow(cfg, it))
  }

  show: para-rules.with(cfg)

  body

  if bibliography != none {
    opening-break(cfg)
    [#metadata(none)#bibliography-start]
    let refs = cfg.references
    if refs.title != none {
      heading(
        level: 1,
        numbering: none,
        refs.title,
      )
    }
    set std.bibliography(title: none)
    show std.bibliography: set par(leading: refs.leading) if (
      refs.leading != auto
    )
    show std.bibliography: set par(spacing: refs.spacing) if (
      refs.spacing != auto
    )
    show std.bibliography: set block(
      spacing: refs.spacing,
    ) if refs.spacing != auto
    bibliography
  }
}

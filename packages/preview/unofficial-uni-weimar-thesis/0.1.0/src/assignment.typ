// The official form at the beginning of the thesis ("cover letter" in the LaTeX
// template). The form of the university is in German in every thesis.

/// Fills in the form. Use it as the `cover-letter` argument of `weimar-thesis`.
/// `examiners` is an array of pairs: name and role.
#let assignment-form(
  title: [Titel der Arbeit],
  author: [XXX, XXX],
  student-number: [XXX],
  registration-number: [NHRE/20XX/XX],
  thesis-type: [Masterarbeit],
  header: (
    [Bauhaus – Universität Weimar],
    [Fakultät Bauingenieurwesen],
    [Name des Instituts],
    [Name des Lehrstuhls],
  ),
  examiners: (
    ([Prof. Dr. X. Nachname], [Erstprüfer]),
    ([M.Sc. X. Nachname], [Zweitprüfer]),
  ),
  issued: [XX. Monat 20XX],
  due: [XX. Monat 20XX],
  consultation: [nach Vereinbarung mit dem Betreuer],
  place: [Weimar],
  signatory: [Prof. Dr. Nachname],
  signatory-role: [Vorsitzender des Prüfungsausschusses],
  // Liberation Sans has the same letter widths as Arial.
  font: ("Arial", "Liberation Sans", "New Computer Modern"),
) = block(width: 100%, height: 100%, inset: (
  left: 70.8pt,
  right: 70.8pt,
  top: 73.7pt,
), {
  set align(left + top)
  set text(
    font: font,
    size: 12pt,
    lang: "de",
    region: "DE",
    hyphenate: false,
    kerning: false,
  )
  set par(justify: false, leading: 5.56pt, spacing: 0pt)
  let label(body) = strong(emph(body))

  {
    set par(leading: 7.64pt)
    header.slice(0, -1).join(linebreak())
    linebreak()
    strong(header.last())
  }
  v(66.0pt)
  align(center, text(size: 14pt, strong(thesis-type)))
  v(52.05pt)
  grid(
    columns: (177.2pt, 1fr),
    row-gutter: (33.1pt, 46.94pt, 46.94pt, 46.94pt, 46.94pt, 46.94pt),
    label[Reg.-Nr.:], registration-number,
    label[Bearbeiter:], [#author \ Matr.-Nr.: #student-number],
    // Space for three lines, so that the rows below stay in place.
    label[Thema:], box(width: 100%, context {
      let content = ["#title"]
      let three-lines = measure([x \ x \ x]).height
      layout(size => {
        let height = measure(content, width: size.width).height
        block(height: calc.max(height, three-lines), content)
      })
    }),
    label[Betreuer:],
    context grid(
      columns: (auto, 1fr),
      column-gutter: 0pt,
      row-gutter: 5.56pt,
      ..examiners
        .map(((name, role)) => (
          box(width: calc.max(141.6pt, measure(name).width + 1em.to-absolute()), name),
          role,
        ))
        .flatten(),
    ),

    label[Ausgabetermin:], issued,
    label[Abgabetermin:], due,
    label[Pflichtkonsultation:], consultation,
  )
  v(60.8pt)
  [#place, #issued]
  v(46.94pt)
  [#signatory \ #signatory-role]
})

/// A page for the description of the task, in the layout of the official form.
/// Use it as the `task-sheet` argument of `weimar-thesis`. It holds one page of
/// text; pass an array of calls for more pages.
#let task-description(
  font: ("Arial", "Liberation Sans", "New Computer Modern"),
  body,
) = block(width: 100%, height: 100%, inset: (
  left: 70.8pt,
  right: 70.8pt,
  top: 73.6pt,
), {
  set align(left + top)
  set text(font: font, size: 12pt, hyphenate: false, kerning: false)
  set par(justify: true, leading: 6.65pt, spacing: 14.65pt)
  set enum(
    numbering: "1.a.",
    indent: 18pt,
    body-indent: 8pt,
    spacing: 6.65pt,
  )
  body
})

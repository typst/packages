#import "../translations.typ": translations

#let cover_page(
  is-thesis: true,
  is-master-thesis: false,
  is-bachelor-thesis: true,
  is-report: false,
  is-expose: false,
  title: "",
  author: "",
  faculty: "",
  study-course: "",
  supervisors: (),
  submission-date: none,
) = {
  // Normalize supervisors into an array so none, strings, content, and arrays all work
  let supervisor-list = if supervisors == none or supervisors == "" {
    ()
  } else if type(supervisors) == array {
    supervisors
  } else {
    (supervisors,)
  }

  let has-faculty = faculty != none and faculty != ""

  // Set the document's basic properties.
  set page(
    margin: (left: 0mm, right: 0mm, top: 0mm, bottom: 0mm),
    numbering: none,
    number-align: center,
  )

  // HAW Logo
  place(
    top + right,
    dx: -13mm,
    dy: 10mm,
    image("../assets/logo.svg", width: 164pt, alt: "HAW Hamburg logo"),
  )

  // Title etc.
  show std.title: set text(size: 31pt, weight: 500)
  pad(
    left: 57mm,
    top: 66mm,
    right: 18mm,
    stack(
      // Type
      if is-thesis or is-expose {
        let document-kind = translations.bachelor-thesis
        if is-master-thesis {
          document-kind = translations.master-thesis
        }
        if is-expose {
          document-kind = translations.expose
        }
        upper(text(document-kind, size: 9pt, weight: "bold"))
        v(2mm)
      },
      // Author
      text(author, size: 9pt),
      v(13mm),
      // Title
      std.title(),
      v(5mm),
      line(start: (0pt, 0pt), length: 30pt, stroke: 1mm),
      v(12mm),
      // Faculty
      if has-faculty {
        text(translations.faculty-of + " " + faculty, size: 10pt, weight: "bold")
      },
    ),
  )

  // University name text
  place(
    right + bottom,
    dx: -11mm,
    dy: -35mm,
    box(
      align(
        left,
        stack(
          line(start: (0pt, 0pt), length: 25pt, stroke: 0.9mm),
          v(3mm),
          text("HOCHSCHULE FÜR ANGEWANDTE", size: 9pt, weight: "bold"),
          v(2mm),
          text("WISSENSCHAFTEN HAMBURG", size: 9pt, weight: "bold"),
          v(2mm),
          text("Hamburg University of Applied Sciences", size: 9pt),
        ),
      ),
    ),
  )

  if (is-report or is-expose) {
    set text(size: 11pt)
    place(
      left + top,
      dx: 18mm,
      dy: 240mm,
      stack(
        // Submission date
        if submission-date != none {
          text(
            translations.submitted-on + ": " + (translations.submission-date-format)(submission-date),
          )

          v(10pt)
        },

        // Supervision
        if supervisor-list.len() > 0 {
          stack(
            text(
              translations.supervising-examiner + ": " + text(supervisor-list.first()),
            ),
            if supervisor-list.len() > 1 {
              v(10pt)
              text(
                translations.second-examiner + ": " + text(supervisor-list.at(1)),
              )
            },
          )
        },
      ),
    )
  }

  if is-thesis {
    // Second cover page
    pagebreak()

    // Set the document's basic properties.
    set page(
      margin: (left: 31.5mm, right: 32mm, top: 55mm, bottom: 67mm),
      numbering: none,
      number-align: center,
    )

    // Title etc.
    stack(
      // Author
      align(
        center,
        text(author, size: 14pt),
      ),
      v(23mm),
      // Title
      align(
        center,
        par(
          leading: 13pt,
          text(title, size: 31pt, weight: 500),
        ),
      ),
      v(22mm),
    )

    v(1fr)

    stack(
      // Content
      stack(
        spacing: 3mm,
        ..if is-bachelor-thesis {
          (text(translations.bachelor-thesis-submitted-for-examination-in-bachelors-degree),)
        } else if is-master-thesis {
          (text(translations.master-thesis-submitted-for-examination-in-masters-degree),)
        },
        ..if study-course != none and study-course != "" {
          (text(translations.in-the-study-course + " " + text(study-course, style: "italic")),)
        },
        ..if has-faculty {
          (text(translations.at-the-faculty-of + " " + faculty),)
        },
        text(translations.at-university-of-applied-science-hamburg),
      ),

      // Supervision
      if supervisor-list.len() > 0 {
        stack(
          v(4mm),
          line(start: (0pt, 0pt), length: 25pt, stroke: 1mm),
          v(4mm),
          {
            text(translations.supervising-examiner + ": " + text(supervisor-list.first(), weight: "bold"), size: 10pt)
            if supervisor-list.len() > 1 {
              linebreak()
              text(translations.second-examiner + ": " + text(supervisor-list.at(1), weight: "bold"), size: 10pt)
            }
          },
        )
      },

      // Submission date
      if submission-date != none {
        stack(
          v(4mm),
          line(start: (0pt, 0pt), length: 25pt, stroke: 1mm),
          v(4mm),
          text(
            translations.submitted-on + ": " + (translations.submission-date-format)(submission-date),
            size: 10pt,
          ),
        )
      },
    )
  }
}

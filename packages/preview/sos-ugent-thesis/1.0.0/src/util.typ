#import "@preview/sos-ugent-style:1.0.0": i18n

// ugent-thesis
// Implemented as a literal dict to maximize insight into the returned result.
// This also serves as the validator function of a 'thesis-info' dict with
// only the pure information.
#let thesis-info-to-full-sentences(
  title: none,
  subtitle: none,
  wordcount: 0,
  author: none,
  student-number: none,
  /// Array of supervisors
  supervisors: none,
  commissaris: none,
  submitted-for: none,
  academic-year: none,
) = (
  title: title,
  subtitle: subtitle,
  wordcount: i18n.word-count + ": " + [#wordcount],
  author: author,
  student-number: i18n.student-number + ": " + student-number,
  supervisors: {
    if type(supervisors) == array and supervisors.len() > 1 {
      i18n.supervisors
    } else {
      i18n.supervisor
    }
    ": "
    if type(supervisors) == array {
      supervisors.join(", ")
    } else {
      supervisors
    }
  },
  commissaris: if commissaris != none {
    i18n.commissaris + ": " + commissaris
  },
  submitted-for: submitted-for,
  academic-year: i18n.academic-year + " " + academic-year,
)

// The HM faculties and central institutions, by their code. Colors are
// `--main-faculty-color` on their websites, e.g. `cs.hm.edu` for FK07, and match
// the design guidelines.

/// Faculty codes with their color and their name in German and English.
#let faculties = (
  FK01: (
    color: rgb("#89AA9F"),
    name: (de: "Fakultät für Architektur", en: "Department of Architecture"),
  ),
  FK02: (
    color: rgb("#0033CC"),
    name: (
      de: "Fakultät für Bauingenieurwesen",
      en: "Department of Civil Engineering",
    ),
  ),
  FK03: (
    color: rgb("#008DD0"),
    name: (
      de: "Fakultät für Maschinenbau, Fahrzeugtechnik, Flugzeugtechnik",
      en: "Department of Mechanical, Automotive and Aeronautical Engineering",
    ),
  ),
  FK04: (
    color: rgb("#33CCCC"),
    name: (
      de: "Fakultät für Elektrotechnik und Informationstechnik",
      en: "Department of Electrical Engineering and Information Technology",
    ),
  ),
  FK05: (
    color: rgb("#80DE27"),
    name: (
      de: "Fakultät für Technische Systeme, Prozesse und Kommunikation",
      en: "Department of Technical Systems, Processes and Communication",
    ),
  ),
  FK06: (
    color: rgb("#3366CC"),
    name: (
      de: "Fakultät für Angewandte Naturwissenschaften und Mechatronik",
      en: "Department of Applied Sciences and Mechatronics",
    ),
  ),
  FK07: (
    color: rgb("#5555FC"),
    name: (
      de: "Fakultät für Informatik und Mathematik",
      en: "Department of Computer Science and Mathematics",
    ),
  ),
  FK08: (
    color: rgb("#003333"),
    name: (
      de: "Fakultät für Geoinformation",
      en: "Department of Geoinformatics",
    ),
  ),
  FK09: (
    color: rgb("#3E46D9"),
    name: (
      de: "Fakultät für Wirtschaftsingenieurwesen",
      en: "Department of Engineering and Management",
    ),
  ),
  FK10: (
    color: rgb("#00677F"),
    name: (de: "HM Business School", en: "HM Business School"),
  ),
  FK11: (
    color: rgb("#FF9900"),
    name: (
      de: "Fakultät für Angewandte Sozialwissenschaften",
      en: "Department of Applied Social Sciences",
    ),
  ),
  FK12: (
    color: rgb("#000000"),
    name: (de: "Fakultät für Design", en: "Department of Design"),
  ),
  FK13: (
    color: rgb("#73F1A2"),
    name: (
      de: "Fakultät für Studium Generale und Interdisziplinäre Studien",
      en: "Department of General and Interdisciplinary Studies",
    ),
  ),
  FK14: (
    color: rgb("#A1E3B8"),
    name: (de: "Fakultät für Tourismus", en: "Department of Tourism"),
  ),
  "MUC.DAI": (
    color: rgb("#6200FF"),
    name: (
      de: "MUC.DAI Munich Center for Digital Sciences and AI",
      en: "MUC.DAI Munich Center for Digital Sciences and AI",
    ),
  ),
  "MUC.HEALTH": (
    color: rgb("#96F0EB"),
    name: (
      de: "MUC.HEALTH Munich Campus for Health and Engineering",
      en: "MUC.HEALTH Munich Campus for Health and Engineering",
    ),
  ),
)

/// A faculty by its code such as `"FK07"`, in any case: its `color`, and its
/// `name` as a dictionary by language.
#let faculty-info(code) = {
  let key = upper(code)
  assert(
    key in faculties,
    message: "unknown faculty "
      + repr(code)
      + ", expected one of "
      + faculties.keys().join(", "),
  )
  faculties.at(key)
}

/// The name of the faculty `code` in the document's language: German for `de`,
/// English otherwise.
#let faculty-name(code) = context {
  let names = faculty-info(code).name
  names.at(text.lang, default: names.en)
}

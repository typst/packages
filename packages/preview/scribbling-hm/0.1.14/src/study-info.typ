#let study-name = (
  IFB: "Informatik Bachelor",
  IGM: "Informatik Master",
  DCB: "Data Science Bachelor",
  ICB: "Scientific Computing Bachelor",
  ITM: "IT-Sicherheit Master",
  ISM: "Stochastic Engineering in Business and Finance",
  IBB: "Wirtschaftsinformatik Bachelor",
  WDB: "Wirtschaftsinformatik - Digitales Management Bachelor",
  WTB: "Wirtschaftsinformatik - Informationstechnologie Bachelor",
  INM: "Wirtschaftsinformatik Master",
  IDB: "Informatik und Design Bachelor",
  DEB: "Digital Engineering Bachelor",
  GSB: "Geodata Science Bachelor",
)

#let major-name = (
  EC: "Embedded Computing",
  ITSEC: "IT-Sicherheit",
  SWE: "Software Engineering",
  AISE: "AI Systems Engineering",
  VCML: "Visual Computing and Machine Learning"
)

#let study-info = (
  IFB: (
    fk: "07",
    name: "IF",
    degree: "BSc",
  ),
  IGM: (
    fk: "07",
    name: "IF",
    degree: "MSc",
  ),
  DCB: (
    fk: "07",
    name: "Data Science & Scientific Computing",
    degree: "BSc",
  ),
  ICB: (
    fk: "07",
    name: "Scientific Computing",
    degree: "BSc",
  ),
  ITM: (
    fk: "07",
    name: "IT-Sicherheit",
    degree: "MSc",
  ),
  ISM: (
    fk: "07",
    name: "Stochastic Engineering in Business and Finance",
    degree: "MSc",
  ),
  IBB: (
    fk: "07",
    name: "WI",
    degree: "BSc",
  ),
  WDB: (
    fk: "07",
    name: "Wirtschaftsinformatik - Digitales Management",
    degree: "BSc",
  ),
  WTB: (
    fk: "07",
    name: "Wirtschaftsinformatik - Informationstechnologie",
    degree: "BSc",
  ),
  INM: (
    fk: "07",
    name: "WI",
    degree: "MSc",
  ),
  IDB: (
    fk: "21",
    name: "Informatik und Design",
    degree: "BSc",
  ),
  DEB: (
    fk: "21",
    name: "Digital Enginerring",
    degree: "BSc",
  ),
  GSB: (
    fk: "21",
    name: "Geodata Science",
    degree: "BSc",
  ),
)

#let fk = (
  "07": (
    de: "Fakultät für Informatik und Mathematik",
    en: "Department of Computer Science and Mathematics"
  ),
  "21": "Munich Center for Digital Sciences and AI",
)

#let degree = (
  "BSc": "Bachelor of Science",
  "MSc": "Master of Science",
)

#let study-name-long = (
  "IF": (
    de: "Informatik",
    en: "Computer Science"
  ),
  "WI": "Wirtschaftsinformatik",
)

#let thesis-type = (
  "B": (
    de: "Bachelorarbeit",
    en: "Bachelor's thesis"
  ),
  "M": (
    de: "Masterarbeit",
    en: "Master's thesis"
  ),
)

#let resolve(val, lang) = if type(val) == dictionary {
  if lang == "de" { val.de } else { val.en }
} else { val }

#let get-study-info(name, lang: "de") = {
  let key = study-name.keys().at(study-name.values().position(x => x == name))
  if key in study-name {
    let info = study-info.at(key)

    return (
      fk: resolve(fk.at(info.fk), lang),
      name: resolve(study-name-long.at(info.name, default: info.name), lang),
      degree: degree.at(info.degree),
      degree-level: if info.degree.at(0) == "B" { "Bachelor" } else { "Master" },
      thesis-type: resolve(thesis-type.at(info.degree.at(0)), lang),
    )
  }
}

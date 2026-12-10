#let university = "电子科技大学"
#let university-en = "University of Electronic Science and Technology of China"

#let default-info = (
  title: "电子科技大学学位论文",
  title-en: "A Thesis at UESTC",
  author: "",
  author-en: "",
  student-id: "",
  school: "",
  school-en: "",
  major: "",
  major-en: "",
  degree-category: "",
  degree-category-en: "",
  field: "",
  supervisor: "",
  supervisor-title: "",
  supervisor-en: "",
  supervisor-unit: university,
  supervisor-city: "成都",
  co-supervisors: (),
  clc: "",
  udc: "",
  secrecy: "公开",
  submit-date: "",
  defend-date: "",
  confer-date: "",
  chairman: "",
  reviewers: (),
)

#let date-text(value) = if type(value) == datetime {
  value.display("[year]年[month]月[day]日")
} else { value }

#let degree-labels(doctype, degree) = {
  let name = (bachelor: "学士", master: "硕士", doctor: "博士").at(doctype)
  let professional = degree == "professional"
  let title = (if professional { "专业学位" } else { "" }) + name + "学位论文"
  let english = (
    bachelor: "Bachelor Thesis",
    master: "Master Thesis",
    doctor: "Doctoral Dissertation",
  ).at(doctype)
  (
    name: name,
    title: title,
    english: english,
    cover-en: upper(
      english + if professional { " for Professional Degree" } else { "" },
    ),
    major-label: if professional { "专业学位类别" } else { "学科专业" },
    header: university + name + "学位论文",
  )
}

#let configure(doctype, degree, anonymous, twoside, info) = {
  assert(
    doctype in ("bachelor", "master", "doctor"),
    message: "Invalid doctype",
  )
  assert(degree in ("academic", "professional"), message: "Invalid degree")
  assert(
    doctype != "bachelor" or degree == "academic",
    message: "Bachelor mode uses degree: academic",
  )
  assert(
    type(anonymous) == bool and type(twoside) == bool,
    message: "anonymous and twoside must be booleans",
  )
  assert(type(info) == dictionary, message: "info must be a dictionary")
  for key in info.keys() {
    assert(key in default-info, message: "Unknown info field: " + key)
  }
  let info = default-info + info
  assert(type(info.reviewers) == array, message: "reviewers must be an array")
  assert(
    type(info.co-supervisors) == array and info.co-supervisors.len() <= 2,
    message: "co-supervisors accepts at most two dictionaries",
  )
  for person in info.co-supervisors {
    assert(
      type(person) == dictionary,
      message: "Each co-supervisor must be a dictionary",
    )
    let fields = ("name", "title", "unit", "city", "en")
    for key in fields {
      assert(key in person, message: "Co-supervisor is missing " + key)
    }
    for key in person.keys() {
      assert(key in fields, message: "Unknown co-supervisor field: " + key)
    }
  }
  if degree == "professional" {
    assert(
      info.degree-category != "" and info.degree-category-en != "",
      message: "Professional degrees require degree-category and degree-category-en",
    )
  }
  (
    doctype: doctype,
    degree: degree,
    anonymous: anonymous,
    twoside: twoside,
    info: info,
    labels: degree-labels(doctype, degree),
  )
}

#let discipline(config, english: false) = {
  let key = if config.degree == "professional" { "degree-category" } else {
    "major"
  }
  config.info.at(key + if english { "-en" } else { "" })
}

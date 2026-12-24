#let cover-labels = (
  id: (
    "course.label": "Mata Kuliah :",
    "lecturers.label": "Dosen Pengampu :",
    "lecturers.id-label": "NIP",
    "students.label": [Disusun oleh :],
    "students.id-label": "NIM",
    "faculty.label": "FAKULTAS",
    "department.label": "JURUSAN",
    "program.label": "PROGRAM STUDI",
  ),
  en: (
    "course.label": "Course :",
    "lecturers.label": "Lecturer :",
    "lecturers.id-label": "NIP",
    "students.label": "Prepared by :",
    "students.id-label": "NIM",
    "faculty.label": "FACULTY OF",
    "department.label": "DEPARTMENT OF",
    "program.label": "STUDY PROGRAM OF",
  ),
)

#let strings = (
  "chapter.label": (id: "BAB", en: "CHAPTER"),
  "section.label": (id: "Bagian", en: "Section"),
  "appendix.label": (id: "Lampiran", en: "Appendix"),
  "appendix.short-label": (id: "L", en: "A"),
  "appendix.group-title": (id: [LAMPIRAN-LAMPIRAN], en: [APPENDICES]),
  "code.label": (id: "Kode", en: "Code"),
  "figure.label": (id: "Gambar", en: "Figure"),
  "equation.label": (id: "Persamaan", en: "Equation"),
  "table.label": (id: "Tabel", en: "Table"),
  "page-numbers.label": (id: "halaman", en: "page"),
  "outlines.contents.title": (id: [DAFTAR ISI], en: [TABLE OF CONTENTS]),
  "outlines.tables.title": (id: [DAFTAR TABEL], en: [LIST OF TABLES]),
  "outlines.figures.title": (id: [DAFTAR GAMBAR], en: [LIST OF FIGURES]),
  "outlines.code.title": (id: [DAFTAR KODE], en: [LIST OF CODES]),
  "outlines.appendices.title": (
    id: [DAFTAR LAMPIRAN],
    en: [LIST OF APPENDICES],
  ),
  "references.title": (id: [DAFTAR PUSTAKA], en: [BIBLIOGRAPHY]),
)

/// Fill automatic labels and titles for a document language.
///
/// - cfg: Merged options with a language code.
/// - missing: Visible cover label paths that need values.
/// - has-bibliography: Include a title when a bibliography is present.
///
/// Return options with resolved words, or report all missing paths in one error.
#let resolve(cfg, missing: (), has-bibliography: false) = {
  let lang = cfg.lang
  let apply(opts, keys, word) = {
    let key = keys.first()
    let val = opts.at(key, default: none)
    if keys.len() == 1 {
      if val != auto { return (opts, false) }
      if word == auto { return (opts, true) }
      opts.insert(key, word)
      return (opts, false)
    }
    let (child, need) = apply(val, keys.slice(1), word)
    opts.insert(key, child)
    (opts, need)
  }

  for (path, words) in strings {
    let keys = path.split(".")
    if path == "references.title" and not has-bibliography { continue }
    if keys.first() == "outlines" and keys.at(1) not in cfg.outlines.order {
      continue
    }
    let (opts, need) = apply(cfg, keys, words.at(lang, default: auto))
    cfg = opts
    if need { missing.push(path) }
  }
  assert(
    missing.len() == 0,
    message: "jilid: language `"
      + lang
      + "` is not built in (built in: `id`, `en`). Set values for: "
      + missing.map(k => "`" + k + "`").join(", ")
      + ".",
  )
  cfg
}

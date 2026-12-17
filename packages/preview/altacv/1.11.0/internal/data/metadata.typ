// `_pdf-metadata`: the read CV's PDF metadata, as arguments for
// `set document(..)`.

#import "../util/dates.typ": _iso-datetime
#import "../util/fields.typ": _field, _string-at
#import "../util/values.typ": _fill-template, _present-str
#import "cv.typ": _translations

// Skill keywords for the PDF `Keywords` field, first occurrence first.
#let _collect-keywords(skills) = (
  skills
    .map(group => group.at("keywords", default: ()))
    .sum(default: ())
    .filter(_present-str)
    .dedup()
)

// Unset fields are dropped: `set document(..)` rejects a `none` date.
// It has no URL or version field, so `meta.canonical` /
// `meta.version` and the translations' URLs ride the Keywords, the
// only machine-readable home; `_string-at`, as Keywords must be
// strings. `uppercase-name` is purely visual, so the
// title and author keep the name as given. A CV without a name sets
// neither: a title of its own goes in `set document(title: ..)`.
#let _pdf-metadata(cv, sections, labels) = {
  let meta = cv.meta
  let keywords = (
    _collect-keywords(sections.skills)
      + (_string-at(meta, "canonical"), _string-at(meta, "version")).filter(
        v => v != none,
      )
      + _translations(cv).map(t => t.url)
  )
  let name = _field(cv.basics, "name")
  let description = _field(cv.basics, "summary")
  let date = _iso-datetime(meta.at("last-modified", default: none))
  (
    title: if name != none {
      _fill-template(labels.document-title, (name: name))
    },
    author: name,
    keywords: if keywords.len() > 0 { keywords },
    description: description,
    date: date,
  )
    .pairs()
    .filter(((_, v)) => v != none)
    .to-dict()
}

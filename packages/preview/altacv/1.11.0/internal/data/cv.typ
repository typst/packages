// Accessors that know the CV's shape: the references flag, a profile's
// network, a location, an entry's period, ratings from terms, a
// publication's authors and identifiers, and altacv's own
// `custom.altacv` namespace.

#import "../design/icon-set.typ": _network-aliases
#import "../util/dates.typ": _date-span
#import "../util/fields.typ": (
  _array-or-empty, _dict-or-empty, _field, _string-at,
)
#import "../util/values.typ": _lang-re, _present, _region-re, _round-half

// A `references[]` entry's flag: only a real boolean counts, so a
// stray `"yes"` doesn't hide a quote. Rendering reads it kebab-case
// (`_kebab-fields`), the checks under JSON Resume's name.
#let _on-request(r, key: "available-on-request") = (
  r.at(key, default: false) == true
)

// A reference worth rendering, read before the field names go
// kebab-case (`_read-sections`' `keep`, `_canonical-cv`): a quote, or
// the on-request flag.
#let _reference-usable(r) = (
  _on-request(r, key: "availableOnRequest") or _field(r, "reference") != none
)

// `(:)` when either level is missing or not a dictionary.
#let _altacv-ns(obj) = _dict-or-empty(
  _dict-or-empty(obj.at("custom", default: none)).at("altacv", default: none),
)

// One of altacv's non-spec fields (`focusAreas`, `skills[].rating`,
// `awards[].url`) from its own `custom` namespace (#242), on the CV
// root or an entry. `_canonical-cv` has already lifted the deprecated
// top-level forms there.
#let _altacv(obj, key, default: none) = _altacv-ns(obj).at(
  key,
  default: default,
)

// A `basics.profiles[]` entry's network as its icon key: lowercased,
// with renamed networks mapped to the key their icon still ships under.
#let _profile-network(profile) = {
  let raw = lower(profile.network)
  _network-aliases.at(raw, default: raw)
}

// A profile network's FontAwesome glyph from the merged, lowercase-keyed
// `preferences.profile-icons`, or `none` for a network it doesn't map.
// The network as written is looked up before its alias's key, so `x`
// can be mapped apart from `twitter`, and a `twitter` mapping covers
// both.
#let _profile-glyph(profile, profile-icons) = {
  let raw = lower(profile.network)
  profile-icons.at(
    raw,
    default: profile-icons.at(_profile-network(profile), default: none),
  )
}

// JSON Resume's `location` (a string or the shared dict), collapsed
// one way for every caller so a location reads the same everywhere.
// `address` / `postalCode` are accepted but not rendered — a CV isn't
// a mailing label. The fields are JSON Resume's names, for the checks;
// the display order is rendering's (`_kebab-fields`). Absent values
// become `none`, so callers' `!= none` checks leave no orphan row or
// blank-query maps URL.
#let _location-fields = (
  "address",
  "postalCode",
  "city",
  "countryCode",
  "region",
)
#let _location-display-order = ("city", "region", "country-code")
// A `location` (an entry's or `basics`') as its present parts, for
// `_fact-line` to join with the theme's separator; `()` when there are
// none. It has passed `_check-location` (`cv-checks.typ`).
#let _location-parts(value) = {
  if not _present(value) { return () }
  if type(value) == str { return (value,) }
  _location-display-order.map(k => _field(value, k)).filter(_present)
}

// A period from `start` to `end` as `_date-span` sides, an absent
// (`_present`) end reading `present` (`labels.present`); a fully
// undated one has neither side, not a bare "Present".
#let _date-sides(start, end, format-date, present) = {
  let (start, end) = (start, end).map(v => if _present(v) { v })
  if start == none and end == none { return (none, none) }
  _date-span(start, end, format-date, open-end: present)
}

// A `start-date` / `end-date` entry's `_date-sides`.
#let _entry-period(entry, ..args) = _date-sides(
  entry.at("start-date", default: none),
  entry.at("end-date", default: none),
  ..args,
)

// Rating terms as fractions of the full scale, matched
// case-insensitively: LinkedIn's `languages[].fluency` and the common
// `skills[].level` words.
#let _fluency-terms = (
  "Native": 1.0,
  "Bilingual": 1.0,
  "Full Professional": 0.8,
  "Professional Working": 0.6,
  "Limited Working": 0.4,
  "Elementary": 0.2,
)
#let _skill-levels = (
  "Beginner": 0.2,
  "Novice": 0.2,
  "Intermediate": 0.6,
  "Advanced": 0.8,
  "Expert": 1.0,
  "Master": 1.0,
)

// The value of `term` in `terms`, matched trimmed and ignoring case;
// `none` for a term it lacks or a non-string.
#let _term-match(term, terms) = {
  if type(term) != str { return none }
  let key = lower(term.trim())
  let match = terms.pairs().find(((t, _)) => lower(t) == key)
  if match != none { match.last() }
}

// A `term` (one of `terms`) as a rating on a scale of `max`, rounded
// to the half; `none` for anything else.
#let _term-rating(term, terms, max) = {
  let fraction = _term-match(term, terms)
  if fraction != none { _round-half(fraction * max) }
}

// A rating fallback for `_entry-rating`: `entry`'s `field` as a term.
#let _field-term(entry, field, terms, max) = () => _term-rating(
  entry.at(field, default: none),
  terms,
  max,
)

// `levels`, lowest first, as evenly spaced fractions of the full
// scale, the highest 1.
#let _steps(..levels) = {
  let levels = levels.pos()
  levels.enumerate().map(((i, l)) => (l, (i + 1) / levels.len())).to-dict()
}

// Published language scales (`languages[].scale`, JSON Resume 1.9.0):
// each level as a fraction of the full scale, as `_term-rating` takes.
#let _scale-levels = (
  cefr: _steps("A1", "A2", "B1", "B2", "C1", "C2"),
  jlpt: _steps("N5", "N4", "N3", "N2", "N1"),
  hsk: _steps("1", "2", "3", "4", "5", "6"),
  // 0 is no proficiency; a plus level is half a step up.
  ilr: ("0": 0.0)
    + _steps("0+", "1", "1+", "2", "2+", "3", "3+", "4", "4+", "5"),
)

// A `languages[].scale` as a rating on a scale of `max`, to the half;
// `none` for a framework or level `_scale-levels` doesn't know.
#let _scale-rating(scale, max) = {
  let scale = _dict-or-empty(scale)
  let levels = _term-match(_string-at(scale, "framework"), _scale-levels)
  if levels != none {
    _term-rating(scale.at("level", default: none), levels, max)
  }
}

// An entry's rating: its `custom.altacv.rating`, else the first of
// `fallbacks` (each a function giving a rating or `none`, tried in
// order) that gives one.
#let _entry-rating(entry, ..fallbacks) = {
  let custom = _altacv(entry, "rating")
  if custom != none { return custom }
  for fallback in fallbacks.pos() {
    let rating = fallback()
    if rating != none { return rating }
  }
}

// A language's rating on a scale of `max`: by its `scale`, else its
// `fluency` term; `none` when neither gives one, so `fluency` shows
// as text. #239: the deprecated `custom.altacv.rating` still wins
// (`_entry-rating`), until it's removed.
#let _language-rating(entry, max) = _entry-rating(
  entry,
  () => _scale-rating(entry.at("scale", default: none), max),
  _field-term(entry, "fluency", _fluency-terms, max),
)

// A `projects[]`, `publications[]` or `work[]` entry's `type`,
// trimmed, or `none` when it's untyped: missing, not a string, or
// blank. The one reading of it, so `_canonical-cv`, the sections and
// the public `adapter` can't disagree on which entries are typed.
#let _entry-type(entry) = {
  let raw = _string-at(entry, "type")
  if raw != none and raw.trim() != "" { raw.trim() }
}

// A `work[]` entry's title: its `position`, or `label` for a career
// break (`type: "career-break"`, in any case), which has none.
#let _work-title(entry, label) = {
  let type = _entry-type(entry)
  if type != none and lower(type) == "career-break" {
    label
  } else {
    _field(entry, "position")
  }
}

// A `work[]` entry's `type` as it prints. When every word is one of
// `types`' keys (JSON Resume's recommended `full-time`, `contract`, …,
// combinable as `part-time contract`), their labels in its order, the
// first letter capitalised; else as written. `none` when untyped, or
// for a career break, which isn't how a role was held.
#let _work-type(entry, types) = {
  let type = _entry-type(entry)
  let words = if type != none { lower(type).split() }
  if words in (none, ("career-break",)) { return none }
  if not words.all(w => w in types) { return type }
  let label = words.map(w => types.at(w)).join(" ")
  let first = label.clusters().at(0, default: "")
  upper(first) + label.slice(first.len())
}

// `items` grouped by `_entry-type`: `(group, items)` pairs in the
// order each group first appears. A typed item's group is `key(type)`
// (`lower` matches types ignoring case), an untyped one's `untyped`,
// which a type may share (projects' "Other"). Pairs, not a dictionary,
// as `untyped` may be `none`, which can't be a key. The one grouping,
// for the standalone sections and the public `adapter`.
#let _type-groups(items, key: t => t, untyped: none) = items.fold(
  (),
  (acc, item) => {
    let type = _entry-type(item)
    let group = if type == none { untyped } else { key(type) }
    let i = acc.position(((g, _)) => g == group)
    if i == none {
      acc + ((group, (item,)),)
    } else {
      let (_, members) = acc.at(i)
      acc.slice(0, i) + ((group, members + (item,)),) + acc.slice(i + 1)
    }
  },
)

// A skill group's `level` as a rating on `prefs.max-rating`, per
// `skill-level-display`: where it has one (`auto`, `"rating"`), else
// `none`, so the level shows as text.
#let _skill-rating(group, prefs) = if prefs.skill-level-display != "text" {
  _entry-rating(group, _field-term(
    group,
    "level",
    _skill-levels,
    prefs.max-rating,
  ))
}

// An entry's `skills` as the names it shows (`adapter.entry-skills`);
// a nameless skill object, with nothing to show, is dropped, and any
// other value left for the checks.
#let _entry-skills(entry, groups) = {
  let groups = _array-or-empty(groups).filter(g => type(g) == dictionary)
  let named(item, key) = groups.find(g => g.at(key, default: none) == item)
  _array-or-empty(entry.at("skills", default: none))
    .map(item => if type(item) == str {
      let group = ("id", "name").map(k => named(item, k)).find(g => g != none)
      if group == none { item } else { group.at("name", default: item) }
    } else if type(item) == dictionary {
      item.at("name", default: none)
    } else {
      item
    })
    .filter(_present)
    .dedup()
}

// A CV's `meta`, read leniently: the raw CV's, before any check.
#let _cv-meta(cv) = _dict-or-empty(_dict-or-empty(cv).at("meta", default: none))

// A CV's `meta.language` (BCP 47, JSON Resume 1.8.0) as `set text(..)`
// takes it (`adapter.language`), a script subtag skipped; `(:)` for a
// missing tag or one whose language isn't two or three letters.
#let _cv-language(cv) = {
  let tag = _string-at(_cv-meta(cv), "language")
  if tag == none { return (:) }
  let (lang, ..rest) = lower(tag.trim()).split("-")
  if lang.match(_lang-re) == none { return (:) }
  // The region comes before any extension or private-use sequence,
  // each led by a one-letter subtag (`de-u-co-phonebk`, `de-x-ch`).
  let end = rest.position(p => p.len() == 1)
  let subtags = if end == none { rest } else { rest.slice(0, end) }
  let region = subtags.find(part => part.match(_region-re) != none)
  (lang: lang, region: region)
}

// A CV's `meta.translations` (JSON Resume 1.8.0), the same CV in other
// languages, as the contact bar links them: each with a language and
// a URL, its language tag in capitals; the rest skipped.
#let _translations(cv) = (
  _array-or-empty(_cv-meta(cv).at("translations", default: none))
    .filter(t => type(t) == dictionary)
    .map(t => (language: _string-at(t, "language"), url: _string-at(t, "url")))
    .filter(t => t.language != none and t.url != none)
    .map(t => (language: upper(t.language.trim()), url: t.url))
)

// Names as the publication owners are matched: trimmed, lowercased;
// an absent one (`none`) dropped.
#let _owner-keys(names) = (
  names.filter(n => n != none).map(n => lower(n.trim()))
)

// A publication's `authors`, strings, in published order, trimmed,
// each flagged when it's one of `owners` (`_owner-keys`), ignoring
// case; an empty one is dropped. A CV's have only strings left
// (`_lenient-fields`).
#let _authors(authors, owners) = (
  authors
    .map(a => a.trim())
    .filter(a => a != "")
    .map(a => (name: a, owner: lower(a) in owners))
)

// Identifier scheme names are proper nouns, so not labels. Order
// matters: an unlinked title takes the first linkable scheme listed.
#let _identifier-schemes = (
  doi: (name: "DOI", url: "https://doi.org/"),
  arxiv: (name: "arXiv", url: "https://arxiv.org/abs/"),
  pmid: (name: "PMID", url: "https://pubmed.ncbi.nlm.nih.gov/"),
  isbn: (name: "ISBN", url: none),
)
#let _identifier-scheme(scheme) = _identifier-schemes.at(
  scheme,
  default: (name: scheme, url: none),
)

// A publication's `identifiers`, string IDs by scheme, as
// `(scheme, id)` pairs, the scheme lowercased; an empty ID is skipped.
// A CV's have only string IDs left (`_lenient-fields`).
#let _identifiers(ids) = (
  ids
    .pairs()
    .filter(((_, id)) => id != "")
    .map(((scheme, id)) => (lower(scheme), id))
)

// One `(scheme, name, id, url)` per identifier, `url` being `none`
// for a scheme that doesn't link.
#let _identifier-refs(ids) = ids.map(((scheme, id)) => {
  let s = _identifier-scheme(scheme)
  (scheme: scheme, name: s.name, id: id, url: if s.url != none { s.url + id })
})

// An unlinked title's destination: the first linkable ref in
// `_identifier-schemes` order, whatever order the data lists them in.
// Of two refs sharing a scheme (`DOI` and `doi`), the last wins.
#let _identifier-url(refs) = {
  let linkable = refs.rev().filter(r => r.url != none)
  let hit = _identifier-schemes
    .keys()
    .map(k => linkable.find(r => r.scheme == k))
    .find(r => r != none)
  if hit != none { hit.url }
}

#import "parse.typ": _parse-names, _plain

#let _schemes = ("none", "nty", "nyt", "ynt", "ydnt", "anyt")

// Texto de ordenación: sin marcas diacríticas ni mayúsculas ("Ł" queda igual).
#let _sort-text(text) = lower(text.normalize(form: "nfd")).replace(
  regex("\p{M}"),
  "",
)

// Letra que distingue etiquetas repetidas, por orden: "a", "b"... "aa".
#let _extra(position) = numbering("a", position + 1)

// labelalpha de biblatex (maxalphanames = 3, minalphanames = 1): "Knu84" con
// un autor, "LBH15" con dos o tres, "Vas+17" con más o con "and others". El
// campo label sustituye a los nombres; sin ambos, el título da tres letras.
#let _alpha(names, others, label, title, year) = {
  let part = if label != none {
    label
  } else if names == () {
    let word = title.split().first(default: "").clusters()
    word.slice(0, calc.min(3, word.len())).join()
  } else {
    let shown = if names.len() > 3 { 1 } else { names.len() }
    let letters = if shown == 1 {
      let family = names.first().family.clusters()
      family.slice(0, calc.min(3, family.len())).join()
    } else {
      names.slice(0, shown).map(name => name.family.clusters().first()).join()
    }
    letters + if names.len() > shown or others { "+" } else { "" }
  }
  let digits = if year != none { year.clusters() } else { () }
  part + digits.slice(calc.max(0, digits.len() - 2)).join(default: "")
}

// Claves de las marcas de cita, en orden de primera cita; "*" (nocite)
// añade todo el .bib en su orden.
#let _cited(data, markers) = {
  let cited = ()
  let seen = (:)
  for marker in markers {
    for key in marker.value.keys {
      let keys = if key == "*" { data.index.keys() } else { (key,) }
      for key in keys {
        if (
          key not in seen
            and key in data.index
            and (data.kind-of)(key) != "xdata"
        ) {
          seen.insert(key, none)
          cited.push(key)
        }
      }
    }
  }
  cited
}

// Orden de la bibliografía y etiqueta de cada entrada citada:
// key -> (label, shorthand, year, extra, position). label: número o etiqueta
// alfabética (o la shorthand); year y extra: año y letra de authoryear ("1984", "a");
// position: lugar en la bibliografía.
#let _table(data, style, sorting, cited) = {
  let rows = ()
  for (position, key) in cited.enumerate() {
    let entry = (data.label-names)(key)
    let names = if entry == none { () } else { _parse-names(entry.pieces) }
    let others = entry != none and entry.others
    let title = (data.text)(key, "sorttitle")
    let title = if title != none {
      title
    } else {
      let title = (data.text)(key, "title")
      if title != none { title } else { "" }
    }
    let year = (data.year)(key)
    let name-key = {
      let sortname = (data.field)(key, "sortname")
      if sortname != none {
        _sort-text(_plain(sortname))
      } else if names != () {
        _sort-text(
          names
            .map(name => {
              let family = if data.use-prefix {
                (name.prefix, name.family)
              } else {
                (name.family,)
              }
              (..family, name.suffix, name.given)
                .filter(part => part != "")
                .join(" ")
            })
            .join("  "),
        )
      } else {
        _sort-text(title)
      }
    }
    let sortkey = (data.text)(key, "sortkey")
    let name-key = if sortkey != none { _sort-text(sortkey) } else { name-key }
    let title-key = if sortkey != none { name-key } else { _sort-text(title) }
    let sortyear = (data.text)(key, "sortyear")
    let year-value = {
      let source = if sortyear != none { sortyear } else { year }
      let digits = if source != none { source.match(regex("^\d+")) }
      if digits != none { int(digits.text) } else { 9999 }
    }
    let shorthand = (data.text)(key, "shorthand")
    let alpha = if style != "alphabetic" {
      none
    } else if shorthand != none {
      shorthand
    } else {
      _alpha(names, others, (data.text)(key, "label"), title, year)
    }
    // Grupo de authoryear: nombres visibles en la cita y año.
    let visible = (data.cite-names)(key)
    let group = if visible == none {
      title
    } else {
      visible.names.join("|") + if visible.et-al { "|+" } else { "" }
    }
    rows.push((
      key: key,
      position: position,
      shorthand: shorthand,
      alpha: alpha,
      group: group + "\u{1}" + if year != none { year } else { "" },
      year: year,
      sort: if sorting == "nty" {
        (name-key, title-key, year-value)
      } else if sorting == "nyt" {
        (name-key, year-value, title-key)
      } else if sorting == "ynt" {
        (year-value, name-key, title-key)
      } else if sorting == "ydnt" {
        (-year-value, name-key, title-key)
      } else if sorting == "anyt" {
        (
          if alpha != none { _sort-text(alpha) } else { "" },
          name-key,
          year-value,
          title-key,
        )
      } else {
        (position,)
      },
    ))
  }
  let rows = rows.sorted(key: row => row.sort)
  // Letras en el orden de la bibliografía, solo si el grupo se repite.
  let counts = (:)
  let field = if style == "alphabetic" { "alpha" } else { "group" }
  for row in rows {
    let group = row.at(field)
    if group != none { counts.insert(group, counts.at(group, default: 0) + 1) }
  }
  let used = (:)
  let entries = (:)
  for (position, row) in rows.enumerate() {
    let group = row.at(field)
    let extra = if group != none and counts.at(group) > 1 {
      let index = used.at(group, default: 0)
      used.insert(group, index + 1)
      _extra(index)
    } else {
      ""
    }
    let label = if row.shorthand != none {
      row.shorthand
    } else if style == "alphabetic" {
      row.alpha + extra
    } else {
      str(position + 1)
    }
    entries.insert(row.key, (
      label: label,
      shorthand: row.shorthand,
      year: row.year,
      extra: extra,
      position: position,
    ))
  }
  (order: rows.map(row => row.key), entries: entries)
}

#import "parse.typ": (
  _and-join, _filled, _initials, _parse-names, _split-names, _terms, _verbatim,
)

#let _en-ordinal(n) = {
  let suffix = if calc.rem(calc.quo(n, 10), 10) == 1 {
    "th"
  } else {
    ("th", "st", "nd", "rd").at(calc.rem(n, 10), default: "th")
  }
  str(n) + suffix
}

// Cadenas abreviadas de english.lbx y spanish.lbx, con la mayúscula que llevan
// al empezar una unidad. Los demás idiomas usan las inglesas.
#let _strings = (
  en: (
    in-label: "In",
    edited-by: "Ed. by",
    translated-by: "Trans. by",
    editor: "ed.",
    editors: "eds.",
    volume: "Vol.",
    page: "p.",
    pages: "pp.",
    edition: "ed.",
    phdthesis: "PhD thesis",
    mathesis: "MA thesis",
    thesis: "Thesis",
    techreport: "Tech. rep.",
    report: "Report",
    patent: "Pat.",
    urlseen: "visited on",
    nodate: "n.d.",
    references: "References",
    et-al: "et al.",
    months: (
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ),
    date: (month, year) => month + " " + year,
    ordinal: _en-ordinal,
  ),
  es: (
    in-label: "En",
    edited-by: "Ed. por",
    translated-by: "Trad. por",
    editor: "ed.",
    editors: "eds.",
    volume: "Vol.",
    page: "pág.",
    pages: "págs.",
    edition: "ed.",
    phdthesis: "Tesis doct.",
    mathesis: "Tesis de mtría.",
    thesis: "Tesis",
    techreport: "Inf. téc.",
    report: "Informe",
    patent: "Pat.",
    urlseen: "visitado",
    nodate: "s.f.",
    references: "Referencias",
    et-al: "y col.",
    months: (
      "enero",
      "febrero",
      "marzo",
      "abril",
      "mayo",
      "junio",
      "julio",
      "agosto",
      "septiembre",
      "octubre",
      "noviembre",
      "diciembre",
    ),
    date: (month, year) => month + "\u{a0}de " + year,
    ordinal: n => str(n) + "ª",
  ),
)

// Cadenas y conjunción del idioma.
#let _locale(lang) = (
  _strings.at(lang, default: _strings.en)
    + (and-terms: _terms.at(lang, default: _terms.en))
)

// Alias de biblatex: tipo -> (driver, tipo de tesis o informe por defecto).
#let _kinds = (
  conference: ("inproceedings", none),
  phdthesis: ("thesis", "phdthesis"),
  mastersthesis: ("thesis", "mathesis"),
  techreport: ("report", "techreport"),
  electronic: ("online", none),
  www: ("online", none),
  software: ("misc", none),
  dataset: ("misc", none),
  bookinbook: ("inbook", none),
  suppbook: ("inbook", none),
  mvbook: ("book", none),
  mvcollection: ("collection", none),
  reference: ("collection", none),
  mvreference: ("collection", none),
  mvproceedings: ("proceedings", none),
  inreference: ("incollection", none),
  suppcollection: ("incollection", none),
  suppperiodical: ("article", none),
)
#let _drivers = (
  "article",
  "book",
  "inbook",
  "incollection",
  "inproceedings",
  "collection",
  "proceedings",
  "thesis",
  "report",
  "manual",
  "misc",
  "online",
  "unpublished",
  "patent",
  "booklet",
  "periodical",
)
// Tipos cuyo título va entre comillas (standard.bbx); el resto, en cursiva.
#let _quoted = (
  "article",
  "inbook",
  "incollection",
  "inproceedings",
  "patent",
  "thesis",
  "unpublished",
)
// Tipos cuyos editores encabezan la entrada si no hay autor.
#let _edited = (
  "book",
  "collection",
  "proceedings",
  "periodical",
  "manual",
  "misc",
  "booklet",
  "online",
)

#let _closing = (".", "?", "!", ",", ";", ":")

// Unidad de la entrada: contenido y el último carácter de su texto, para no
// duplicar el punto tras "?" o una inicial ("Hinton, G. E.").
#let _unit(plain, body: auto) = if plain != none and plain != "" {
  (body: if body == auto { plain } else { body }, last: plain.last())
}

// Une las unidades con ". " y cierra con punto (\newunit y \finentry).
#let _finish(units) = {
  let units = units.filter(unit => unit != none)
  let out = []
  for (position, unit) in units.enumerate() {
    if position > 0 {
      out += if units.at(position - 1).last in _closing [ ] else [. ]
    }
    out += unit.body
  }
  if units != () and units.last().last not in _closing { out += "." }
  out
}

// Une piezas de texto no vacías.
#let _join(parts, separator) = {
  let parts = parts.filter(part => part != none and part != "")
  if parts != () { parts.join(separator) }
}

// Rango de páginas con raya: "436-444" -> "436–444".
#let _pages(pages, locale) = {
  let pages = pages.replace(regex("\s*[-–]+\s*"), "–\u{2060}")
  let prefix = if pages.contains("–") or pages.contains(",") {
    locale.pages
  } else {
    locale.page
  }
  prefix + "\u{a0}" + pages
}

// Fecha de publicación: "May 2015", "mayo de 2015" o el año.
#let _date(data, key, locale) = {
  let date = (data.text)(key, "date")
  let (year, month) = if date != none {
    let parts = date.split("/").first().split("-")
    (parts.first(), parts.at(1, default: none))
  } else {
    ((data.text)(key, "year"), (data.text)(key, "month"))
  }
  if year == none { return none }
  let month = if month == none {
    none
  } else if month.match(regex("^\d+$")) != none {
    int(month)
  } else {
    let letters = month.clusters()
    let short = lower(letters.slice(0, calc.min(3, letters.len())).join())
    let names = (
      "jan",
      "feb",
      "mar",
      "apr",
      "may",
      "jun",
      "jul",
      "aug",
      "sep",
      "oct",
      "nov",
      "dec",
    )
    let found = names.position(name => name == short)
    if found != none { found + 1 }
  }
  let range = if date != none and date.contains("/") {
    "–" + date.split("/").last().split("-").first()
  } else {
    ""
  }
  if month != none and month >= 1 and month <= 12 {
    (locale.date)(locale.months.at(month - 1), year + range)
  } else {
    year + range
  }
}

// Lista de nombres de la bibliografía. inverted: el primero como "Apellido,
// Nombre" (estilo authoryear); et-al-min/use-first: maxbibnames/minbibnames.
#let _bib-names(raw, locale, options, inverted: false) = {
  let pieces = _split-names(raw)
  let others = pieces != () and pieces.last() == "others"
  if others { pieces = pieces.slice(0, -1) }
  if pieces == () { return none }
  let count = pieces.len()
  let shown = if (
    options.bib-et-al-min != none and count >= options.bib-et-al-min
  ) {
    calc.min(options.bib-et-al-use-first, count)
  } else {
    count
  }
  let names = ()
  for (position, name) in _parse-names(pieces.slice(0, shown)).enumerate() {
    let given = if options.bib-initials and name.given != "" {
      _initials(name.given).replace(". ", ".\u{a0}")
    } else {
      name.given
    }
    let family = _join((name.family, name.suffix), " ")
    names.push(if inverted and position == 0 {
      let head = if options.use-prefix {
        _join((name.prefix, family), " ")
      } else {
        family
      }
      let tail = if options.use-prefix {
        given
      } else {
        _join((given, name.prefix), " ")
      }
      _join((head, tail), ", ")
    } else {
      _join((given, name.prefix, family), " ")
    })
  }
  let text = if others or shown < count {
    names.join(", ") + " " + locale.et-al
  } else {
    _and-join(names, locale.and-terms)
  }
  (text: text, count: count, others: others)
}

// Raya que sustituye a los autores repetidos (\bibnamedash).
#let _dash = box(baseline: -0.3em, line(length: 3em, stroke: 0.04em))

// Autores o editores que abren la entrada, sin formatear: así se comparan
// con los de la entrada anterior para la raya de authoryear.
#let _head-names(data, key) = {
  let author = (data.field)(key, "author")
  if _filled(author) { return author }
  let kind = (data.kind-of)(key)
  let driver = _kinds.at(kind, default: (kind,)).first()
  if driver in _edited or driver not in _drivers {
    let editor = (data.field)(key, "editor")
    if _filled(editor) { editor }
  }
}

// Entrada de la bibliografía al estilo de standard.bbx de biblatex.
// year: none en numeric y alphabetic; en authoryear, el año con su letra
// ("1984a"), que va tras los autores. dash: sustituye los autores por una raya.
#let _driver(data, key, locale, options, year: none, dash: false) = {
  let text(name) = (data.text)(key, name)
  let first(..names) = {
    for name in names.pos() {
      let value = text(name)
      if value != none { return value }
    }
  }
  let kind = (data.kind-of)(key)
  let (driver, default-type) = _kinds.at(kind, default: (kind, none))
  if driver not in _drivers { driver = "misc" }
  let names-of(name, inverted: false) = {
    let raw = (data.field)(key, name)
    if _filled(raw) { _bib-names(raw, locale, options, inverted: inverted) }
  }
  let inverted = year != none
  let author = names-of("author", inverted: inverted)
  let edited-head = author == none and driver in _edited
  let editor = names-of("editor", inverted: inverted and edited-head)
  let edited-head = edited-head and editor != none
  let role(names) = if names.count > 1 or names.others {
    locale.editors
  } else {
    locale.editor
  }
  let names = if author != none {
    author.text
  } else if edited-head {
    editor.text + ", " + role(editor)
  }
  let title-text = {
    let title = text("title")
    let subtitle = text("subtitle")
    if title != none and subtitle != none {
      title + (if title.last() in _closing { " " } else { ". " }) + subtitle
    } else {
      title
    }
  }
  let title = if title-text != none {
    _unit(title-text, body: if driver in _quoted {
      quote(title-text)
    } else {
      emph(title-text)
    })
  }
  // authoryear: "Apellido, Nombre (1984a)"; sin autores, el título con el año.
  let head = if year == none {
    _unit(names)
  } else if names == none {
    let shown = "(" + year + ")"
    let opening = if title != none {
      (body: [#title.body #shown], last: ")")
    } else {
      _unit(shown)
    }
    title = none
    opening
  } else if dash {
    _unit("(" + year + ")", body: [#_dash (#year)])
  } else {
    _unit(names + " (" + year + ")")
  }
  let by(label, names) = if names != none { _unit(label + " " + names.text) }
  let byeditor = if not edited-head { by(locale.edited-by, editor) }
  let bytranslator = by(locale.translated-by, names-of("translator"))
  let date = if year == none { _date(data, key, locale) }
  let pages = if text("pages") != none { _pages(text("pages"), locale) }
  let edition = {
    let edition = text("edition")
    if edition == none {
      none
    } else if edition.match(regex("^\d+$")) != none {
      _unit((locale.ordinal)(int(edition)) + " " + locale.edition)
    } else {
      _unit(edition)
    }
  }
  let volume = if text("volume") != none {
    _unit(locale.volume + "\u{a0}" + text("volume"))
  }
  let series = _unit(_join((text("series"), text("number")), " "))
  let location = first("location", "address")
  // "Lugar: Editorial, fecha" (publisher+location+date).
  let published(..publishers) = {
    let publishers = _join(publishers.pos(), ", ")
    let place = if location != none and publishers != none {
      location + ": " + publishers
    } else {
      _join((location, publishers), "")
    }
    _join((place, date), ", ")
  }
  let container(name, subname) = {
    let title = text(name)
    if title == none { return none }
    let subtitle = text(subname)
    let full = if subtitle != none { title + ". " + subtitle } else { title }
    (plain: full, body: emph(full))
  }
  let in-unit(container, rest: none) = if container != none {
    let plain = (
      locale.in-label + ": " + container.plain + if rest != none { " " + rest }
    )
    _unit(
      plain,
      body: [#locale.in-label: #container.body#if rest != none [ #rest]],
    )
  }
  let type-of(fallback) = {
    let value = text("type")
    let value = if value == none { default-type } else { value }
    let value = if value == none { fallback } else { value }
    let known = (
      "phdthesis",
      "mathesis",
      "thesis",
      "techreport",
      "report",
      "patent",
    )
    if value != none and lower(value) in known {
      locale.at(lower(value))
    } else {
      value
    }
  }

  let body = if driver == "article" {
    let journal = container("journaltitle", "journalsubtitle")
    let journal = if journal == none {
      container("journal", "journalsubtitle")
    } else {
      journal
    }
    let issue = _join((text("volume"), first("number", "issue")), ".")
    let rest = _join((issue, if date != none { "(" + date + ")" }), " ")
    let unit = in-unit(journal, rest: rest)
    (title, bytranslator, if unit != none { unit } else { _unit(rest) })
  } else if driver in ("book", "collection", "proceedings", "manual") {
    let publisher = if driver == "manual" {
      first("organization", "publisher")
    } else {
      text("publisher")
    }
    (
      title,
      edition,
      byeditor,
      bytranslator,
      volume,
      series,
      _unit(published(publisher)),
    )
  } else if driver in ("inbook", "incollection", "inproceedings") {
    let book = container("booktitle", "booksubtitle")
    let publishers = if driver == "inproceedings" {
      (text("organization"), text("publisher"))
    } else {
      (text("publisher"),)
    }
    (
      title,
      bytranslator,
      in-unit(book),
      edition,
      byeditor,
      volume,
      series,
      _unit(published(..publishers)),
    )
  } else if driver == "thesis" {
    (
      title,
      _unit(type-of("thesis")),
      _unit(published(first("institution", "school"))),
    )
  } else if driver == "report" {
    (
      title,
      _unit(_join((type-of("report"), text("number")), " ")),
      _unit(published(first("institution", "organization"))),
    )
  } else if driver == "patent" {
    (title, _unit(_join((type-of("patent"), text("number")), " ")), _unit(date))
  } else if driver == "periodical" {
    let issue = _join((text("volume"), first("number", "issue")), ".")
    (title, _unit(_join((issue, if date != none { "(" + date + ")" }), " ")))
  } else if driver == "online" {
    (title, _unit(text("organization")), _unit(date))
  } else {
    // misc, booklet, unpublished: howpublished y "Lugar: Organización, fecha".
    (title, _unit(text("howpublished")), _unit(published(text("organization"))))
  }

  let tail = {
    let note = _unit(text("note"))
    let isbn = if text("isbn") != none {
      _unit("isbn: " + text("isbn"), body: [#smallcaps[isbn]: #text("isbn")])
    }
    let issn = if driver == "article" and text("issn") != none {
      _unit("issn: " + text("issn"), body: [#smallcaps[issn]: #text("issn")])
    }
    let raw(name) = {
      let value = (data.field)(key, name)
      if _filled(value) { _verbatim(value) }
    }
    let doi = if raw("doi") != none {
      let doi = raw("doi").replace(regex("^https?://(dx\.)?doi\.org/"), "")
      _unit(
        "doi: " + doi,
        body: [#smallcaps[doi]: #link("https://doi.org/" + doi, doi)],
      )
    }
    let eprint = if raw("eprint") != none {
      let kind = first("eprinttype", "archiveprefix")
      let class = first("eprintclass", "primaryclass")
      let id = raw("eprint")
      let arxiv = kind != none and lower(kind) == "arxiv"
      let label = if arxiv {
        "arXiv"
      } else if kind != none {
        kind
      } else {
        "eprint"
      }
      let shown = if arxiv {
        link("https://arxiv.org/abs/" + id, id)
      } else {
        id
      }
      let suffix = if class != none { " [" + class + "]" } else { "" }
      _unit(label + ": " + id + suffix, body: [#label: #shown#suffix])
    }
    let url = if raw("url") != none {
      let url = raw("url")
      let seen = text("urldate")
      let suffix = if seen != none {
        " (" + locale.urlseen + " " + seen + ")"
      } else {
        ""
      }
      _unit("url: " + url + suffix, body: [#smallcaps[url]: #link(url)#suffix])
    }
    (
      note,
      isbn,
      issn,
      doi,
      eprint,
      url,
      _unit(text("addendum")),
      _unit(text("pubstate")),
    )
  }
  // \bibpagespunct: las páginas se unen con coma a lo anterior.
  let body = body.filter(unit => unit != none)
  if (
    pages != none
      and driver in ("article", "inbook", "incollection", "inproceedings")
  ) {
    if body == () {
      body.push(_unit(pages))
    } else {
      body.last() = (body: body.last().body + ", " + pages, last: pages.last())
    }
  }
  _finish((head,) + body + tail)
}

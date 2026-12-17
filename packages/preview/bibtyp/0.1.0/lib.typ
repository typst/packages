// ============================================================
//  bibtyp  –  biblatex + biber para Typst
//
//  #show: bibtyp.with(read("references.bib", encoding: none))
//  configura los comandos de cita de biblatex (textcite, parencite,
//  citeauthor, fullcite...). Con #bibliography(...) las citas usan el
//  número y el formato de Typst (CSL); con #print-bibliography(), bibtyp
//  numera, ordena y formatea la lista como los estilos estándar de biblatex
//  (numeric, alphabetic, authoryear).
//
//  read() debe llamarse en TU archivo (resuelve la ruta relativa a él).
// ============================================================

#import "src/parse.typ": _and-join, _filled, _terms, _verbatim
#import "src/data.typ": _data
#import "src/table.typ": _cited, _schemes, _table
#import "src/drivers.typ": _driver, _head-names, _kinds, _locale, _quoted

// Refsection actual: 0 fuera de toda refsection; si no, su número (1, 2...).
// Las refsections no se anidan, así que basta contar inicios y finales.
#let _rs-here() = {
  let starts = query(selector(<bibtyp-rs-start>).before(here())).len()
  let ends = query(selector(<bibtyp-rs-end>).before(here())).len()
  if starts > ends { starts } else { 0 }
}

// Cada refsection tiene su propia lista de citas y su propia numeración.
#let refsection(body) = [#metadata(none)<bibtyp-rs-start>#body#metadata(
    none,
  )<bibtyp-rs-end>]

// Un comando es una marca con sus claves: la bibliografía la consulta para
// saber qué se cita y la regla de bibtyp la dibuja. Va fuera de context, así
// que en modo nativo casi no cuesta.
#let _command(name, keys, ..options) = [#metadata((
  command: name,
  keys: keys.map(str),
  ..options.named(),
))<bibtyp-cite>]

#let parencite(..keys, prenote: none, supplement: none) = _command(
  "parencite",
  keys.pos(),
  prenote: prenote,
  supplement: supplement,
)
#let textcite(..keys, prenote: none, supplement: none) = _command(
  "textcite",
  keys.pos(),
  prenote: prenote,
  supplement: supplement,
  capital: false,
)
#let Textcite(..keys, prenote: none, supplement: none) = _command(
  "textcite",
  keys.pos(),
  prenote: prenote,
  supplement: supplement,
  capital: true,
)
#let footcite(..keys, prenote: none, supplement: none) = _command(
  "footcite",
  keys.pos(),
  prenote: prenote,
  supplement: supplement,
)
#let supercite(..keys, supplement: none) = _command(
  "supercite",
  keys.pos(),
  supplement: supplement,
)
#let parencites = parencite
#let cites = parencite
#let autocite = parencite
#let textcites = textcite
#let Textcites = Textcite
#let footcites = footcite
#let citeauthor(key) = _command("citeauthor", (key,), capital: false)
#let Citeauthor(key) = _command("citeauthor", (key,), capital: true)
#let citeyear(key) = _command("citeyear", (key,))
#let citetitle(key, full: false) = _command("citetitle", (key,), full: full)
#let citeurl(key) = _command("citeurl", (key,))
#let citefield(key, name) = _command("citefield", (key,), name: name)
#let fullcite(key) = _command("fullcite", (key,))
#let footfullcite(key) = _command("footfullcite", (key,))
#let nocite(..keys) = _command("nocite", keys.pos())

// \printbibliography: la lista de la refsection actual, con los filtros de
// biblatex (type, nottype, keyword, notkeyword; texto o arreglo).
#let print-bibliography(
  title: auto,
  type: none,
  nottype: none,
  keyword: none,
  notkeyword: none,
) = [#metadata((
  title: title,
  type: type,
  nottype: nottype,
  keyword: keyword,
  notkeyword: notkeyword,
))<bibtyp-bibliography>]

// Una sola llamada interna: Typst comparte su memoización (ver _parsed).
#let _data-of(config) = _data(config.source, ..config.data)

// Marcas de cita de la refsection, por rangos entre sus marcas de inicio y fin.
#let _markers(rs) = {
  let cites = selector(<bibtyp-cite>)
  let starts = query(<bibtyp-rs-start>)
  if starts == () { return query(cites) }
  let ends = query(<bibtyp-rs-end>)
  if rs > 0 {
    return query(
      cites
        .after(starts.at(rs - 1).location())
        .before(ends.at(rs - 1).location()),
    )
  }
  // Fuera de toda refsection: antes de la primera, entre ellas y tras la última.
  let found = query(cites.before(starts.first().location(), inclusive: false))
  for (position, end) in ends.enumerate() {
    let range = cites.after(end.location(), inclusive: false)
    let range = if position + 1 < starts.len() {
      range.before(starts.at(position + 1).location(), inclusive: false)
    } else {
      range
    }
    found += query(range)
  }
  found
}

// Etiquetas de la refsection, compartidas por las citas y la bibliografía.
// _cited y _table no leen el contexto: Typst memoiza su resultado aunque se
// llamen desde cada cita.
#let _info(config, rs) = {
  let data = _data-of(config)
  _table(data, config.style, config.sorting, _cited(data, _markers(rs)))
}

#let _own() = query(<bibtyp-bibliography>) != ()

#let _entry-label(rs, key) = label("bibtyp-" + str(rs) + "-" + key)

#let _locale-of(config) = _locale(if config.lang == auto {
  text.lang
} else {
  config.lang
})

// "Autor et al." o none si la entrada no tiene nombres.
#let _names(data, key, locale, capital: false, italic: false) = {
  let visible = (data.cite-names)(key)
  if visible == none { return none }
  let names = visible.names
  if capital and names.first() != "" {
    let letter = names.first().first()
    names.first() = upper(letter) + names.first().slice(letter.len())
  }
  if visible.et-al {
    [#names.join(", ") #if italic { emph(locale.et-al) } else { locale.et-al }]
  } else {
    _and-join(names, locale.and-terms)
  }
}

// \citetitle: shorttitle salvo con full; entre comillas o en cursiva según el
// tipo, como en la bibliografía.
#let _title(data, key, full: false) = {
  let short = if not full { (data.text)(key, "shorttitle") }
  let title = if short != none { short } else { (data.text)(key, "title") }
  if title == none { panic("field \"title\" not found for key: " + key) }
  let kind = (data.kind-of)(key)
  if _kinds.at(kind, default: (kind,)).first() in _quoted {
    quote(title)
  } else {
    emph(title)
  }
}

#let _required(data, key, name) = {
  let value = (data.text)(key, name)
  if value == none { panic("field \"" + name + "\" not found for key: " + key) }
  value
}

// Comandos que no dependen del modo.
#let _common(data, payload, key) = {
  let command = payload.command
  if command == "citetitle" {
    _title(data, key, full: payload.full)
  } else if (
    command == "citeurl"
  ) {
    let url = (data.field)(key, "url")
    if not _filled(url) { panic("field \"url\" not found for key: " + key) }
    link(_verbatim(url))
  } else if command == "citefield" {
    _required(data, key, lower(payload.name))
  }
}

#let _with-notes(body, prenote, supplement) = [#if (
    prenote != none
  ) [#prenote ]#body#if (
    supplement != none
  ) [, #supplement]]

// Modo nativo: el número y el formato los pone #bibliography (CSL).
#let _native(config, data, payload) = {
  let (command, keys, ..) = payload
  let key = keys.first(default: none)
  let style = config.style
  // Solo los nombres dependen del idioma: context solo cuando hace falta.
  // "et al." en todos los idiomas, como los estilos CSL.
  let with-locale(body) = if config.lang == auto {
    context body(_locale(text.lang) + (et-al: "et al."))
  } else {
    body(_locale(config.lang) + (et-al: "et al."))
  }
  let names(key, locale, capital: false) = _names(
    data,
    key,
    locale,
    capital: capital,
    italic: style != "authoryear",
  )
  let native(key, supplement: none, form: "normal") = if supplement == none {
    cite(label(key), form: form)
  } else {
    cite(label(key), form: form, supplement: supplement)
  }
  let last-supplement(position) = if position == keys.len() - 1 {
    payload.supplement
  }
  let common = _common(data, payload, key)
  if common != none { return common }
  if command in ("parencite", "footcite") {
    let body = keys
      .enumerate()
      .map(((position, key)) => native(
        key,
        supplement: last-supplement(position),
      ))
      .join([ ])
    let body = if payload.prenote != none [#payload.prenote #body] else { body }
    if command == "footcite" { footnote(body) } else { body }
  } else if command == "textcite" {
    with-locale(locale => {
      let items = keys
        .enumerate()
        .map(((position, key)) => {
          let supplement = last-supplement(position)
          let shown = names(
            key,
            locale,
            capital: payload.capital and position == 0,
          )
          if shown == none {
            native(key, supplement: supplement, form: "prose")
          } else if style == "authoryear" {
            // form: "year" pierde el sufijo "2024a" y el suplemento; la forma
            // prose los conserva, así que se oculta su parte hasta el paréntesis.
            let year = {
              show regex("^[^(]*\("): none
              show regex("\)$"): none
              native(key, supplement: supplement, form: "prose")
            }
            [#shown (#year)]
          } else [#shown #native(key, supplement: supplement)]
        })
      if config.multi-delim != auto {
        items.join(config.multi-delim)
      } else {
        _and-join(items, locale.and-terms)
      }
    })
  } else if command == "supercite" {
    super(keys.map(key => native(key, supplement: payload.supplement)).join())
  } else if command == "fullcite" {
    native(key, form: "full")
  } else if command == "footfullcite" {
    footnote(native(key, form: "full"))
  } else if command == "citeauthor" {
    let shown = with-locale(locale => names(
      key,
      locale,
      capital: payload.capital,
    ))
    if (data.cite-names)(key) == none {
      native(key, form: "author")
    } else {
      shown
    }
  } else if command == "citeyear" {
    let year = (data.year)(key)
    if year == none { native(key, form: "year") } else { year }
  } else if command == "nocite" {
    let keys = if "*" in keys {
      data.index.keys().filter(key => (data.kind-of)(key) != "xdata")
    } else {
      keys
    }
    place(hide(keys.map(key => cite(label(key))).join()))
  }
}

// Rangos de tres o más números seguidos: (1, 2, 3, 5) -> "1–3, 5".
#let _compress(numbers) = {
  let parts = ()
  let start = 0
  for position in range(numbers.len() + 1) {
    let broken = (
      position == numbers.len()
        or (
          position > start
            and numbers.at(position).number
              != numbers.at(position - 1).number + 1
        )
    )
    if broken and position > start {
      let run = numbers.slice(start, position)
      parts += if run.len() >= 3 {
        ([#run.first().body–#run.last().body],)
      } else {
        run.map(item => item.body)
      }
      start = position
    }
  }
  parts
}

// Modo bibtyp: etiquetas y lista propias, como los estilos de biblatex.
#let _bibtyp(config, data, payload, locale, rs) = {
  let (command, keys, ..) = payload
  for key in keys {
    if key != "*" and key not in data.index {
      panic("bibtyp: key \"" + key + "\" is not in the .bib")
    }
  }
  let key = keys.first(default: none)
  let common = _common(data, payload, key)
  if common != none { return common }
  let style = config.style
  let info = _info(config, rs)
  let linked(key, body) = {
    let found = query(_entry-label(rs, key))
    if found == () { body } else { link(found.first().location(), body) }
  }
  let entry(key) = info.entries.at(key, default: (
    label: "?",
    year: none,
    extra: "",
    position: 0,
  ))
  let year(key) = {
    let entry = entry(key)
    (if entry.year == none { locale.nodate } else { entry.year }) + entry.extra
  }
  // authoryear: la shorthand sustituye al año.
  let dated(key) = {
    let shorthand = entry(key).shorthand
    linked(key, if shorthand != none { shorthand } else { year(key) })
  }
  let label-of(key) = linked(key, entry(key).label)
  let names(key, capital: false) = {
    let shown = _names(data, key, locale, capital: capital)
    if shown != none {
      shown
    } else if (data.text)(key, "title") != none {
      _title(data, key)
    } else {
      key
    }
  }
  // Etiquetas en el orden de la bibliografía; numeric comprime rangos.
  let labels(keys) = {
    let keys = keys.sorted(key: key => entry(key).position)
    let numbers = keys.map(key => {
      let digits = entry(key).label.match(regex("^\d+$"))
      (number: if digits != none { int(digits.text) }, body: label-of(key))
    })
    if style == "numeric" and numbers.all(item => item.number != none) {
      _compress(numbers)
    } else {
      numbers.map(item => item.body)
    }
  }
  // authoryear: "Knuth 1984a, 1984b; LeCun et al. 2015".
  let author-years(keys) = {
    let groups = ()
    for key in keys {
      let shown = if entry(key).shorthand == none { names(key) }
      if shown != none and groups != () and groups.last().names == shown {
        groups.last().years.push(dated(key))
      } else {
        groups.push((names: shown, years: (dated(key),)))
      }
    }
    groups
      .map(group => if group.names == none {
        group.years.first()
      } else [#group.names #group.years.join(", ")])
      .join("; ")
  }
  let delimiter = if style == "numeric" { ", " } else { "; " }
  let bracketed(keys) = {
    let body = _with-notes(
      labels(keys).join(delimiter),
      payload.prenote,
      payload.supplement,
    )
    [\[#body\]]
  }
  let parenthesized(
    keys,
  ) = [(#_with-notes(author-years(keys), payload.prenote, payload.supplement))]
  if (
    command in ("parencite", "footcite")
      or (command == "supercite" and style != "numeric")
  ) {
    let body = if style == "authoryear" {
      parenthesized(keys)
    } else {
      bracketed(keys)
    }
    if command == "footcite" { footnote(body) } else { body }
  } else if command == "supercite" {
    let body = labels(keys).join(",")
    super(if payload.supplement != none [#body, #payload.supplement] else {
      body
    })
  } else if command == "textcite" {
    let items = keys
      .enumerate()
      .map(((index, key)) => {
        let last = index == keys.len() - 1
        let supplement = if last { payload.supplement }
        let prenote = if index == 0 { payload.prenote }
        let shown = names(key, capital: payload.capital and index == 0)
        if style == "authoryear" {
          [#shown (#_with-notes(dated(key), prenote, supplement))]
        } else [#shown \[#_with-notes(label-of(key), prenote, supplement)\]]
      })
    if config.multi-delim != auto {
      items.join(config.multi-delim)
    } else {
      _and-join(items, locale.and-terms)
    }
  } else if command in ("fullcite", "footfullcite") {
    let body = _driver(data, key, locale, config.bib, year: if style
      == "authoryear" { year(key) })
    if command == "footfullcite" { footnote(body) } else { body }
  } else if command == "citeauthor" {
    names(key, capital: payload.capital)
  } else if command == "citeyear" {
    if style == "authoryear" {
      dated(key)
    } else {
      let year = (data.year)(key)
      if year == none { locale.nodate } else { year }
    }
  }
}

#let _render(config, payload, own) = {
  let payload = (prenote: none, supplement: none, capital: false) + payload
  let data = _data-of(config)
  if own {
    context _bibtyp(config, data, payload, _locale-of(config), _rs-here())
  } else {
    _native(config, data, payload)
  }
}

#let _as-array(value) = if value == none {
  none
} else if type(value) == array {
  value
} else {
  (value,)
}

#let _render-bibliography(config, options) = context {
  let rs = _rs-here()
  let data = _data-of(config)
  let locale = _locale-of(config)
  let info = _info(config, rs)
  let (type, nottype, keyword, notkeyword) = (
    _as-array(options.type),
    _as-array(options.nottype),
    _as-array(options.keyword),
    _as-array(options.notkeyword),
  )
  let keys = info.order.filter(key => {
    let kind = (data.kind-of)(key)
    let kinds = (kind, _kinds.at(kind, default: (kind,)).first())
    let words = {
      let raw = (data.text)(key, "keywords")
      if raw == none { () } else { raw.split(",").map(str.trim) }
    }
    (
      (type == none or kinds.any(kind => kind in type))
        and (nottype == none or not kinds.any(kind => kind in nottype))
        and (keyword == none or words.any(word => word in keyword))
        and (notkeyword == none or not words.any(word => word in notkeyword))
    )
  })
  let title = if options.title == auto {
    locale.references
  } else {
    options.title
  }
  if title != none { heading(numbering: none, title) }
  let target(key) = [#metadata(key)#_entry-label(rs, key)]
  if config.style == "authoryear" {
    set par(hanging-indent: 1.5em, first-line-indent: 0em)
    let previous = none
    for key in keys {
      let head = _head-names(data, key)
      let entry = info.entries.at(key)
      let year = (
        (if entry.year == none { locale.nodate } else { entry.year })
          + entry.extra
      )
      let dash = config.dashed and head != none and head == previous
      par[#target(key)#_driver(
          data,
          key,
          locale,
          config.bib,
          year: year,
          dash: dash,
        )]
      previous = head
    }
  } else {
    grid(
      columns: (auto, 1fr),
      column-gutter: 0.85em,
      row-gutter: par.spacing,
      align: (if config.style == "numeric" { right } else { left }, left),
      ..keys
        .map(key => (
          [\[#info.entries.at(key).label\]],
          [#target(key)#_driver(data, key, locale, config.bib)],
        ))
        .flatten(),
    )
  }
}

// Configura los comandos. Opciones (equivalente de biblatex entre paréntesis):
// style: "numeric", "alphabetic" o "authoryear" (style). Con #bibliography
//   decide la forma de textcite; con #print-bibliography, todo el formato.
// sorting: auto, "none", "nty", "nyt", "ynt", "ydnt" o "anyt" (sorting); auto
//   es nty en numeric, anyt en alphabetic y nyt en authoryear.
// et-al-min / et-al-use-first: nombres en las citas (maxcitenames =
//   et-al-min − 1, mincitenames); bib-et-al-min / bib-et-al-use-first, en la
//   lista (maxbibnames, minbibnames; none = todos).
// initials / bib-initials: iniciales en las citas / en la lista (giveninits).
// use-prefix (useprefix), unique-name: false, "init" o "full" (uniquename),
// unique-list (uniquelist), lang: auto o un código fijo (babel),
// multi-delim: separador de textcites (\multicitedelim), dashed (dashed).
#let bibtyp(
  source,
  style: "numeric",
  sorting: auto,
  et-al-min: 3,
  et-al-use-first: 1,
  bib-et-al-min: none,
  bib-et-al-use-first: 1,
  initials: false,
  bib-initials: false,
  use-prefix: false,
  unique-name: false,
  unique-list: false,
  lang: auto,
  multi-delim: auto,
  dashed: true,
  body,
) = {
  assert(
    style in ("numeric", "alphabetic", "authoryear"),
    message: "style must be \"numeric\", \"alphabetic\" or \"authoryear\"",
  )
  assert(
    unique-name in (false, "init", "full"),
    message: "unique-name must be false, \"init\" or \"full\"",
  )
  let sorting = if sorting == auto {
    (numeric: "nty", alphabetic: "anyt", authoryear: "nyt").at(style)
  } else {
    sorting
  }
  assert(
    sorting in _schemes,
    message: "sorting must be one of " + _schemes.join(", "),
  )
  let config = (
    // Como bytes: Typst guarda su hash, así que la memoización no lo recalcula.
    source: if type(source) == str { bytes(source) } else { source },
    style: style,
    sorting: sorting,
    lang: lang,
    multi-delim: multi-delim,
    dashed: dashed,
    data: (
      et-al-min: et-al-min,
      et-al-use-first: et-al-use-first,
      initials: initials,
      use-prefix: use-prefix,
      unique-name: unique-name,
      unique-list: unique-list,
    ),
    bib: (
      bib-et-al-min: bib-et-al-min,
      bib-et-al-use-first: bib-et-al-use-first,
      bib-initials: bib-initials,
      use-prefix: use-prefix,
    ),
  )
  let index = _data-of(config).index
  show <bibtyp-bibliography>: it => _render-bibliography(config, it.value)
  // El modo se decide una vez para todo el documento: con #print-bibliography,
  // bibtyp; si no, Typst. En modo nativo las citas no necesitan context.
  context {
    let own = _own()
    show <bibtyp-cite>: it => _render(config, it.value, own)
    // `@clave` se convierte en cita antes de que Typst lo resuelva: evita una
    // iteración de layout completa (~25 % en una tesis).
    show ref: it => if (
      it.form != "normal"
        or str(it.target) not in index
        or type(it.supplement) == function
    ) {
      it
    } else {
      let supplement = if it.supplement != auto { it.supplement }
      if own {
        parencite(str(it.target), supplement: supplement)
      } else if supplement == none {
        cite(it.target)
      } else {
        cite(it.target, supplement: supplement)
      }
    }
    body
  }
}

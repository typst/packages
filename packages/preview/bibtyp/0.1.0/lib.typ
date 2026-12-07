// ============================================================
//  bibtyp  –  comandos de cita de biblatex para Typst
//
//  textcite / Textcite / textcites / Textcites / parencite / parencites /
//  cites / autocite / citeauthor / Citeauthor / citeyear / citetitle /
//  citeurl / citefield / fullcite / footcite / footcites / footfullcite /
//  supercite / nocite, con el recuento de nombres del texto SEPARADO del de
//  la lista de Referencias (maxcitenames/mincitenames de biblatex), y
//  uniquename, uniquelist, useprefix, herencia crossref/xdata, macros
//  @string y conjunción según el idioma del texto, como biblatex+biber.
//
//  Por qué existe: Typst ata #cite(form: "prose") al renderizado de autores
//  de la bibliografía, así que no se pueden separar los dos recuentos solo
//  con CSL. Este módulo lee los nombres del .bib y los renderiza él mismo,
//  dejando el número [n] y el formato de Referencias a #bibliography.
//
//  Uso:
//    #import "@preview/bibtyp:0.1.0": bibtyp  // o ruta relativa
//    #let (textcite, parencite, citeauthor, citeyear) =
//      bibtyp(read("references.bib"))
//    #bibliography("references.bib", style: "ieee")
//
//  read() debe llamarse en TU archivo (resuelve la ruta relativa a él).
// ============================================================

// Rendimiento: el intérprete cobra cada operación y Typst clona la regex en
// cada llamada a un método de texto; la copia empieza sin caché y rehace su
// autómata, así que una regex compleja cuesta ~50 µs por llamada aunque el
// texto sea corto. Por eso las regex complejas solo recorren el .bib entero
// una vez (cabeceras y campos de cita) y los caminos calientes usan texto
// plano o regex simples. Cada entrada construye sus campos, decodifica su
// LaTeX y analiza los nombres que muestra solo cuando se cita (Typst memoiza
// las llamadas a closures).

// Grupo entre llaves con hasta cuatro niveles de anidamiento.
#let _braced = "\\{(?:[^{}]|\\{(?:[^{}]|\\{(?:[^{}]|\\{[^{}]*\\})*\\})*\\})*\\}"
#let _simple-part = "\"(?:[^\"{}]|\\{[^{}]*\\})*\"|\\{[^{}]*\\}|[A-Za-z0-9_.:+/-]+"
#let _part-pattern = regex(_simple-part)
// Cabecera `@tipo{clave,` al inicio de línea (sin clave en @string, @comment...).
#let _header-pattern = regex(
  "(?m)^[ \\t]*@([A-Za-z]+)(?-u:\\s)*[{(](?-u:\\s)*(?:([^\\x00-\\x20\"#%'(),={}]+)(?-u:\\s)*,)?",
)
// `nombre = valor`, con valor `parte # parte ...` (las partes concatenadas
// tras la primera, sin llaves anidadas). Sin capturas a propósito: con ellas
// el motor de regex recorre cada valor largo (abstract, listas de autores)
// con su autómata lento, ~30× más caro; nombre y valor se separan en Typst
// solo para las entradas que se usan.
#let _value = (
  "(?:"
    + _braced
    + "|"
    + _simple-part
    + ")(?:(?-u:\\s)*#(?-u:\\s)*(?:"
    + _simple-part
    + "))*"
)
#let _field-pattern = regex(
  "[A-Za-z][A-Za-z0-9_.:+-]*(?-u:\\s)*=(?-u:\\s)*" + _value,
)
// Primera parte de un valor concatenado con `#` (solo para esos valores).
#let _concat-pattern = regex(
  "^(" + _braced + "|" + _simple-part + ")(?-u:\\s)*#",
)
// Solo los campos que usan las citas, tras el inicio o una coma: casi todas
// las entradas tienen muchos más (abstract, keywords...).
#let _core-fields = (
  "shortauthor",
  "author",
  "shorteditor",
  "editor",
  "translator",
  "year",
  "date",
  "title",
  "shorttitle",
  "crossref",
  "xdata",
  "url",
)
#let _core-set = _core-fields.map(field => (field, none)).to-dict()
#let _core-pattern = regex(
  "(?:^|,)(?-u:\\s)*(?i:"
    + _core-fields.join("|")
    + ")(?-u:\\s)*=(?-u:\\s)*"
    + _value,
)
#let _and-pattern = regex(" (?i:and) ")
#let _token-pattern = regex(",|(?:[^\\x00-\\x20~,{}]|" + _braced + ")+")
#let _year-pattern = regex("^(?-u:\\s)*([0-9]{4})")
// Comando LaTeX (\nombre o \símbolo) y su argumento de una letra, si lo
// tiene (\'e, \'{e}, \v r, \ss{}). Simple a propósito: se usa por entrada.
#let _latex-pattern = regex(
  "\\\\([A-Za-z]+|[^A-Za-z])((?:[ ]*\\{\\\\?[A-Za-z]?\\}|[ ]*\\\\?[A-Za-z])?)",
)
// Caracteres escapados que se conservan (\& -> &).
#let _escaped = (
  "&": none,
  "%": none,
  "$": none,
  "#": none,
  "_": none,
  " ": none,
)
// Grupo de una sola letra, como el que deja {\"u}.
#let _letter-group = regex("\\{([^{}\\s])\\}")
#let _marks = (
  "'": "\u{301}",
  "`": "\u{300}",
  "^": "\u{302}",
  "\"": "\u{308}",
  "~": "\u{303}",
  "=": "\u{304}",
  ".": "\u{307}",
  u: "\u{306}",
  v: "\u{30C}",
  H: "\u{30B}",
  c: "\u{327}",
  k: "\u{328}",
  r: "\u{30A}",
  d: "\u{323}",
  b: "\u{331}",
  t: "\u{361}",
)
#let _letters = (
  ss: "ß",
  ae: "æ",
  AE: "Æ",
  oe: "œ",
  OE: "Œ",
  aa: "å",
  AA: "Å",
  o: "ø",
  O: "Ø",
  l: "ł",
  L: "Ł",
  i: "ı",
  j: "ȷ",
  dh: "ð",
  DH: "Ð",
  dj: "đ",
  DJ: "Đ",
  ng: "ŋ",
  NG: "Ŋ",
  th: "þ",
  TH: "Þ",
)
// Macros de mes predefinidas por biber.
#let _months = (
  (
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
    .enumerate()
    .map(((index, month)) => (month, str(index + 1)))
    .to-dict()
)
// Conjunción y coma serial ("A, B, and C") de cada idioma, como sus .lbx.
#let _terms = (
  en: (conjunction: "and", serial: true),
  es: (conjunction: "y", serial: false),
  pt: (conjunction: "e", serial: false),
  fr: (conjunction: "et", serial: false),
  de: (conjunction: "und", serial: false),
  it: (conjunction: "e", serial: false),
)

// Herencia crossref por defecto de biblatex.def: "padre>hijo" -> campo del
// hijo -> campo del padre (none = no se hereda). El resto se hereda tal cual.
#let _inheritance = {
  let rules = (:)
  for (parents, children, prefix) in (
    (("mvbook",), ("book", "inbook", "bookinbook", "suppbook"), "main"),
    (
      ("mvcollection", "mvreference"),
      (
        "collection",
        "reference",
        "incollection",
        "inreference",
        "suppcollection",
      ),
      "main",
    ),
    (("mvproceedings",), ("proceedings", "inproceedings"), "main"),
    (("book",), ("inbook", "bookinbook", "suppbook"), "book"),
    (
      ("collection", "reference"),
      ("incollection", "inreference", "suppcollection"),
      "book",
    ),
    (("proceedings",), ("inproceedings",), "book"),
    (("periodical",), ("article", "suppperiodical"), "journal"),
  ) {
    let rule = (
      title: none,
      subtitle: none,
      titleaddon: none,
      shorttitle: none,
      sorttitle: none,
      indextitle: none,
      indexsorttitle: none,
    )
    for field in ("title", "subtitle", "titleaddon") {
      rule.insert(prefix + field, field)
    }
    if prefix == "book" and "book" in parents {
      rule.insert("bookauthor", "author")
    }
    for parent in parents {
      for child in children { rules.insert(parent + ">" + child, rule) }
    }
  }
  rules
}
// Como diccionario: pertenencia O(1).
#let _no-inherit = (
  "ids",
  "crossref",
  "xref",
  "xdata",
  "entryset",
  "entrysubtype",
  "execute",
  "label",
  "options",
  "presort",
  "related",
  "relatedoptions",
  "relatedstring",
  "relatedtype",
  "shorthand",
  "shorthandintro",
  "sortkey",
)
.map(field => (field, none))
.to-dict()

// Acentos (\'a, \v{r}, \c c...), letras especiales (\ss, \o...), caracteres
// escapados (\&, \_...) y cualquier otro comando, que se elimina. No toca
// las llaves ({\"u} -> {ü} -> ü) para no desequilibrarlas.
#let _decode(raw) = {
  if not raw.contains("\\") { return raw }
  raw
    .replace(_latex-pattern, match => {
      let (name, argument) = match.captures
      let letter = argument.replace("{", "").replace("}", "").trim()
      if name in _marks {
        if letter == "" { "" } else {
          letter.trim("\\", at: start) + _marks.at(name)
        }
      } else if name in _letters { _letters.at(name) + letter } else if (
        name in _escaped
      ) {
        name + argument
      } else if name.len() == 1 { argument } else { argument.trim(at: start) }
    })
    .normalize()
    .replace(_letter-group, match => match.captures.first())
}

// Texto del .bib -> texto plano: LaTeX decodificado, sin llaves, espacios
// colapsados, ~ como espacio fino y guiones/comillas de TeX.
#let _plain(raw) = {
  let text = _decode(raw).replace("{", "").replace("}", "").split().join(" ")
  if text == none { return "" }
  text
    .replace("---", "—")
    .replace("--", "–")
    .replace("``", "“")
    .replace("''", "”")
    .replace("~", "\u{a0}")
}

// Texto de un campo (`, nombre = valor`) -> (nombre en minúsculas, valor
// crudo): una parte (`{...}`, `"..."` o macro) o, si se concatenó con `#`, el
// arreglo de sus partes.
#let _field(text) = {
  let split = text.position("=")
  let name = lower(text.slice(0, split).trim().trim(",", at: start).trim())
  let value = text.slice(split + 1).trim()
  let concat = if value.contains("#") { value.match(_concat-pattern) }
  if concat == none { return (name, value) }
  let rest = value
    .slice(concat.end)
    .matches(_part-pattern)
    .map(part => part.text)
  (name, (concat.captures.first(),) + rest)
}

// Parte de un valor (`{...}`, `"..."` o macro) -> texto.
#let _unquote(part, lookup) = if (
  part.starts-with("{") or part.starts-with("\"")
) {
  part.slice(1, -1)
} else { lookup(lower(part), part) }

// Campos crudos: nombre en minúsculas -> valor sin resolver (gana el primero).
#let _fields(source) = (
  source
    .matches(_field-pattern)
    .rev()
    .map(match => _field(match.text))
    .to-dict()
)

// Cabeceras, clave -> (índice de su cabecera, rango de sus campos de cita en
// found), campos de cita de todo el .bib y macros @string. Las regex
// complejas recorren el .bib una sola vez; cada entrada construye sus campos
// (y lee el resto, si se pide) solo cuando se cita.
#let _parse-bib(source) = {
  let source = if type(source) == bytes { str(source) } else { source }
  let headers = source.matches(_header-pattern)
  let found = source.matches(_core-pattern)
  let index = (:)
  let strings = ()
  let next = 0
  for (position, header) in headers.enumerate() {
    let end = headers.at(position + 1, default: (start: source.len())).start
    while next < found.len() and found.at(next).start < header.start {
      next += 1
    }
    let first = next
    while next < found.len() and found.at(next).start < end { next += 1 }
    let key = header.captures.last()
    if key != none {
      if key not in index { index.insert(key, (position, first, next)) }
    } else if lower(header.captures.first()) == "string" {
      strings.push(source.slice(header.end, end))
    }
  }
  // Todas las @string en una sola búsqueda y en orden: una macro puede usar
  // las anteriores, y una redefinición sustituye a la previa.
  // Las macros se consultan en línea: pasar el diccionario como argumento
  // obligaría a Typst a hashearlo entero en cada llamada (O(M²) en total).
  let macros = _months
  for match in strings.join("\n", default: "").matches(_field-pattern) {
    let (name, value) = _field(match.text)
    let texts = ()
    for part in if type(value) == array { value } else { (value,) } {
      texts.push(if part.starts-with("{") or part.starts-with("\"") {
        part.slice(1, -1)
      } else { macros.at(lower(part), default: part) })
    }
    macros.insert(name, texts.join())
  }
  (headers: headers, index: index, found: found, macros: macros)
}

// Typst memoiza cada llamada junto con la posición de sus argumentos en el
// código: dos sitios que llaman a la misma función con lo mismo no comparten
// el resultado. Las funciones caras que se llaman desde varios sitios pasan
// por un envoltorio cuya única llamada interna sí se comparte.
#let _parsed(source) = _parse-bib(source)

// Separa en " and " de nivel cero de llaves ("{Barnes and Noble}" es un nombre).
#let _split-names(raw) = {
  let raw = raw.split().join(" ", default: "")
  if raw == "" { return () }
  // Typst clona la regex en cada llamada y la clonada empieza sin caché, así
  // que en este camino caliente se separa con texto plano y solo se recurre a
  // la regex si hay "AND"/"And" (BibTeX no distingue mayúsculas).
  let pieces = raw.split(" and ")
  if pieces.len() != lower(raw).split(" and ").len() {
    pieces = raw.split(_and-pattern)
  }
  if not raw.contains("{") { return pieces }
  // Trozos del nombre en curso: se unen una sola vez al cerrar sus llaves.
  let joined = ()
  let group = ()
  let depth = 0
  for piece in pieces {
    group.push(piece)
    depth += piece.split("{").len() - piece.split("}").len()
    if depth <= 0 {
      joined.push(group.join(" and "))
      group = ()
      depth = 0
    }
  }
  if group != () { joined.push(group.join(" and ")) }
  joined
}

// Nombre BibTeX ("First von Last", "von Last, First", "von Last, Jr, First")
// -> (family, given, prefix, suffix) en texto plano.
#let _parse-name(raw) = {
  // Decodificado antes de separar: {\"u}ber tiene la caja de su letra.
  let raw = _decode(raw)
  let grouped = raw.contains("{") or raw.contains("~")
  let parts = if grouped {
    let parts = ((),)
    for token in raw.matches(_token-pattern) {
      if token.text == "," { parts.push(()) } else {
        parts.at(-1).push(token.text)
      }
    }
    parts
  } else { raw.split(",").map(str.split) }
  let words = parts.first()
  let last = calc.max(words.len() - 1, 0)
  // Palabras en minúscula (partícula "von"); un grupo {...} no tiene caja.
  let lowers = ()
  for index in range(last) {
    let letter = words.at(index).first()
    if letter != "{" and lower(letter) == letter and upper(letter) != letter {
      lowers.push(index)
    }
  }
  let (given, prefix, family) = if parts.len() > 1 {
    let split = if lowers == () { 0 } else { lowers.last() + 1 }
    (parts.at(-1), words.slice(0, split), words.slice(split))
  } else if lowers == () {
    (words.slice(0, last), (), words.slice(last))
  } else {
    (
      words.slice(0, lowers.first()),
      words.slice(lowers.first(), lowers.last() + 1),
      words.slice(lowers.last() + 1),
    )
  }
  let name = (
    family: family.join(" ", default: ""),
    given: given.join(" ", default: ""),
    prefix: prefix.join(" ", default: ""),
    suffix: if parts.len() > 2 { parts.at(1).join(" ", default: "") } else {
      ""
    },
  )
  if grouped {
    for (part, text) in name {
      name.insert(part, text.replace("{", "").replace("}", ""))
    }
  }
  name
}

// Lista de nombres ya separada (y con espacios colapsados) -> nombres. Los
// casos comunes, "Last, First" y "First Last" sin LaTeX, se resuelven aquí
// mismo: una llamada a closure por nombre cuesta más que el propio análisis.
#let _parse-names(pieces) = {
  let names = ()
  for raw in pieces {
    let parts = raw.split(",")
    let words = parts.first().split()
    let letter = words.first(default: "a").first()
    names.push(if raw.contains("\\") or raw.contains("{") or raw.contains("~") {
      _parse-name(raw)
    } else if parts.len() == 2 and words.len() == 1 {
      (
        family: words.first(),
        given: parts.last().trim(),
        prefix: "",
        suffix: "",
      )
    } else if parts.len() == 1
      and words.len() == 2
      and upper(letter) == letter {
      (family: words.last(), given: words.first(), prefix: "", suffix: "")
    } else { _parse-name(raw) })
  }
  names
}

// "Jean-Pierre Q." -> "J.-P. Q."
#let _initials(given) = (
  given
    .split()
    .map(word => word
      .split("-")
      .filter(part => part != "")
      .map(part => upper(part.first()) + ".")
      .join("-"))
    .join(" ")
)

// "A", "A and B", "A, B, and C" (sin coma serial en español: "A, B y C").
#let _and-join(items, terms) = if items.len() < 3 {
  items.join(" " + terms.conjunction + " ")
} else {
  items.join(
    ", ",
    last: (if terms.serial { ", " } else { " " }) + terms.conjunction + " ",
  )
}

// `@clave` crea un ref, que Typst resuelve por introspección y le cuesta una
// iteración de layout completa extra (~25-30 % del tiempo en una tesis). Esta
// regla convierte en cite los ref a claves del .bib antes de resolverlos; el
// resultado es idéntico. Uso: #show ref: refs-as-cites(read("references.bib"))
#let refs-as-cites(bib-source) = {
  // La misma lectura memoizada que bibtyp: con los mismos argumentos
  // el .bib se recorre una sola vez.
  let keys = _parsed(bib-source).index
  it => {
    if (
      it.form != "normal"
        or str(it.target) not in keys
        or type(it.supplement) == function
    ) {
      it
    } else if it.supplement == auto {
      cite(it.target)
    } else {
      cite(it.target, supplement: it.supplement) // @clave[p. 10]
    }
  }
}

// Construye los comandos a partir del contenido del .bib.
// et-al-min / et-al-use-first: con et-al-min o más nombres se muestran solo
//   los et-al-use-first primeros y "et al." (maxcitenames = et-al-min − 1,
//   mincitenames = et-al-use-first).
// initials: nombres como "J. Smith" en vez de "Smith".
// use-prefix: muestra el prefijo "von" sin nombre de pila ("von Berg").
// unique-name: false, "init" o "full"; desambigua apellidos repetidos con
//   iniciales o con el nombre completo (uniquename de biber).
// unique-list: alarga las listas recortadas que coinciden hasta distinguirlas.
// lang: auto toma la conjunción del idioma del texto; o un código fijo.
// multi-delim: auto une textcites como una lista ("A [1], B [2], and C [3]").
// cite-style: "numeric" ("Smith _et al._ [1]") o "authoryear" ("Smith et al.
//   (2024)"), como citestyle de biblatex. Typst no expone el estilo de
//   #bibliography(style: ...), así que hay que indicarlo.
#let bibtyp(
  bib-source,
  et-al-min: 3,
  et-al-use-first: 1,
  initials: false,
  use-prefix: false,
  unique-name: false,
  unique-list: false,
  lang: auto,
  multi-delim: auto,
  cite-style: "numeric",
) = {
  assert(
    cite-style in ("numeric", "authoryear"),
    message: "cite-style must be \"numeric\" or \"authoryear\"",
  )
  assert(
    unique-name in (false, "init", "full"),
    message: "unique-name must be false, \"init\" or \"full\"",
  )
  let (headers, index, found, macros) = _parsed(bib-source)
  // Como los CSL: IEEE pone "et al." en cursiva; APA y biblatex, en redonda.
  let et-al = if cite-style == "numeric" { emph[et al.] } else [et al.]
  // Valor crudo -> texto. Closure que captura las macros: Typst calcula el hash
  // de lo capturado una vez, no en cada llamada como con un argumento.
  let lookup(name, default) = macros.at(name, default: default)
  let resolve(value) = if type(value) == array {
    value.map(part => _unquote(part, lookup)).join()
  } else { _unquote(value, lookup) }
  let kind-of(key) = lower(headers.at(index.at(key).first()).captures.first())
  // Inicio de los campos (tras `clave,`) y fin de la entrada.
  let bounds(key) = {
    let position = index.at(key).first()
    (
      headers.at(position).end,
      headers.at(position + 1, default: (start: bib-source.len())).start,
    )
  }
  let all-fields(key) = {
    let (start, end) = bounds(key)
    _fields(if type(bib-source) == bytes {
      str(bib-source.slice(start, end))
    } else { bib-source.slice(start, end) })
  }
  // Campos de cita de una entrada, con su LaTeX decodificado en una sola llamada.
  let core-fields-of(key) = {
    let (_, from, to) = index.at(key)
    let fields = (:)
    let latex = () // campos con LaTeX
    let texts = () // y sus valores
    for match in found.slice(from, to) {
      let (name, value) = _field(match.text)
      if name not in fields {
        fields.insert(name, value)
        if type(value) == str and value.contains("\\") {
          latex.push(name)
          texts.push(value)
        }
      }
    }
    if latex != () {
      let decoded = _decode(texts.join("\u{1}")).split("\u{1}")
      for (name, value) in latex.zip(decoded) { fields.insert(name, value) }
    }
    fields
  }
  let core-fields(key) = core-fields-of(key) // ver _parsed
  // Campo con herencia de xdata y crossref, como biber. Memoizado por (clave,
  // campo): cada par se resuelve una vez aunque varias entradas hereden de él.
  // Un ciclo termina en el error "maximum function call depth exceeded".
  let field-of(key, name) = {
    if key not in index { return none }
    let own = if name in _core-set { core-fields(key) } else {
      all-fields(key)
    }
    let value = own.at(name, default: none)
    if value != none { return resolve(value) }
    if name in _no-inherit { return none }
    let xdata = own.at("xdata", default: none)
    if xdata != none {
      for parent in resolve(xdata).split(",") {
        let inherited = field-of(parent.trim(), name)
        if inherited != none { return inherited }
      }
    }
    let parent = own.at("crossref", default: none)
    if parent != none { parent = resolve(parent).trim() }
    if parent == none or parent not in index { return none }
    let rule = _inheritance.at(
      kind-of(parent) + ">" + kind-of(key),
      default: (:),
    )
    let source = rule.at(name, default: name)
    if source != none { field-of(parent, source) }
  }
  let field(key, name) = field-of(key, name) // ver _parsed
  // labelname de biblatex: shortauthor, author, shorteditor, editor, translator.
  let label-names-of(key) = {
    let sources = (
      "shortauthor",
      "author",
      "shorteditor",
      "editor",
      "translator",
    )
    let own = if key in index { core-fields(key) } else { (:) }
    let raw = none
    // Primero los campos propios, sin llamadas; luego los heredados.
    for source in sources {
      if source in own {
        raw = resolve(own.at(source))
        break
      }
    }
    if raw == none {
      for source in sources {
        raw = field(key, source)
        if raw != none { break }
      }
    }
    if raw == none { return none }
    let pieces = _split-names(raw)
    let others = pieces.len() > 0 and pieces.last() == "others"
    if others { pieces = pieces.slice(0, -1) }
    // Sin analizar: las citas solo analizan los nombres que muestran.
    (pieces: pieces, others: others)
  }
  let label-names(key) = label-names-of(key) // ver _parsed
  let truncated(count) = if count >= et-al-min {
    calc.min(et-al-use-first, count)
  } else { count }
  let family-of(name) = (name.prefix, name.family, name.suffix).join("|")

  // uniquename/uniquelist se calculan sobre todo el .bib (biber usa solo las
  // entradas citadas, pero saberlas exigiría introspección).
  let lists = if unique-name == false and not unique-list { (:) } else {
    index
      .keys()
      .filter(key => kind-of(key) != "xdata")
      .map(key => (key, label-names(key)))
      .filter(((_, entry)) => entry != none)
      .map(((key, entry)) => (key, _parse-names(entry.pieces)))
      .to-dict()
  }
  let extended = (:)
  if unique-list {
    // Una lista recortada muestra tantos nombres como su prefijo común más
    // largo con otra lista distinta, más uno. Trie en un diccionario plano
    // ("nodo padre" + nombre -> nodo) que cuenta cuántas listas distintas pasan
    // por cada nodo: el prefijo compartido son los nodos iniciales con 2 o más.
    // O(total de nombres), sin ordenar ni comparar pares.
    let child = (:)
    let through = (0,) // nodo -> listas distintas que pasan por él (0 = raíz)
    let ends = (:) // nodos donde termina alguna lista: deduplica las idénticas
    let paths = () // (clave, nodos de su lista)
    for (key, names) in lists {
      if names.len() >= et-al-min {
        let node = 0
        let path = ()
        for name in names {
          let step = str(node) + "\u{1}" + family-of(name) + "|" + name.given
          if step not in child {
            child.insert(step, through.len())
            through.push(0)
          }
          node = child.at(step)
          path.push(node)
        }
        if str(node) not in ends {
          ends.insert(str(node), none)
          for passed in path { through.at(passed) += 1 }
        }
        paths.push((key, path))
      }
    }
    for (key, path) in paths {
      let shared = 0
      while shared < path.len() and through.at(path.at(shared)) > 1 {
        shared += 1
      }
      // Solo se alargan las que coinciden en lo visible.
      if shared >= truncated(path.len()) {
        extended.insert(key, calc.min(shared + 1, path.len()))
      }
    }
  }
  // Apellido -> nombres de pila distintos visibles, y apellido -> iniciales ->
  // cuántos de esos nombres las comparten (solo para "full").
  let givens = (:)
  let sharing = (:)
  if unique-name != false {
    for (key, names) in lists {
      let shown = extended.at(key, default: truncated(names.len()))
      for name in names.slice(0, shown) {
        let family = family-of(name)
        if family not in givens { givens.insert(family, (:)) }
        givens.at(family).insert(name.given, none)
      }
    }
    if unique-name == "full" {
      for (family, known) in givens {
        if known.len() > 1 {
          let counts = (:)
          for given in known.keys() {
            let initial = _initials(given)
            counts.insert(initial, counts.at(initial, default: 0) + 1)
          }
          sharing.insert(family, counts)
        }
      }
    }
  }
  // 0 = apellido, 1 = iniciales + apellido, 2 = nombre completo + apellido.
  let name-mode(name) = {
    let family = family-of(name)
    if givens.at(family, default: (:)).len() < 2 { int(initials) } else if (
      unique-name == "init" or sharing.at(family).at(_initials(name.given)) < 2
    ) { 1 } else { 2 }
  }
  let terms = _terms.at(
    if lang == auto { "en" } else { lang },
    default: _terms.en,
  )
  let and-join(items) = if lang == auto {
    context _and-join(items, _terms.at(text.lang, default: _terms.en))
  } else { _and-join(items, terms) }
  // "Autor et al." o none si la entrada no tiene nombres.
  let authors-of(key, capital) = {
    let entry = label-names(key)
    if entry == none or entry.pieces == () { return none }
    let count = entry.pieces.len()
    let shown = extended.at(key, default: truncated(count))
    let names = ()
    for name in _parse-names(entry.pieces.slice(0, shown)) {
      let mode = if givens == (:) { int(initials) } else { name-mode(name) }
      let family = if name.suffix == "" { name.family } else {
        name.family + " " + name.suffix
      }
      let head = if name.prefix != "" and (use-prefix or mode > 0) {
        name.prefix + " " + family
      } else { family }
      names.push(if name.given == "" or mode == 0 { head } else if mode == 1 {
        _initials(name.given) + " " + head
      } else { name.given + " " + head })
    }
    if capital and names.first() != "" {
      let letter = names.first().first()
      names.first() = upper(letter) + names.first().slice(letter.len())
    }
    if entry.others or shown < count [#names.join(", ") #et-al] else {
      and-join(names)
    }
  }
  let authors(key, capital) = authors-of(key, capital) // ver _parsed
  let required(key, name) = {
    let value = field(str(key), name)
    if value == none {
      panic("field \"" + name + "\" not found for key: " + str(key))
    }
    value
  }
  let as-label(key) = label(str(key))
  let textcite-with(capital) = (key, ..args) => {
    // \textcite -> "Autor et al. [n]" o "Autor et al. (2024)"
    let names = authors(str(key), capital)
    if names == none {
      cite(as-label(key), form: "prose", ..args)
    } else if cite-style == "numeric" {
      [#names #cite(as-label(key), ..args)]
    } else {
      // form: "year" pierde el sufijo "2024a" y el suplemento; la forma prose
      // los conserva, así que se oculta su parte hasta el primer paréntesis.
      let year = {
        show regex("^[^(]*\\("): none
        show regex("\\)$"): none
        cite(as-label(key), form: "prose", ..args)
      }
      [#names (#year)]
    }
  }
  let textcites-with(capital) = (..keys) => {
    let items = keys
      .pos()
      .enumerate()
      .map(((index, key)) => textcite-with(capital and index == 0)(key))
    if multi-delim != auto { items.join(multi-delim) } else { and-join(items) }
  }
  let citeauthor-with(capital) = (key, ..args) => {
    let names = authors(str(key), capital)
    if names == none { cite(as-label(key), form: "author", ..args) } else {
      names
    }
  }
  let parencite(key, ..args) = cite(as-label(key), ..args) // \parencite / \cite -> [n]
  // Varias claves: las citas adyacentes las agrupa Typst ("[1], [2]" o "[1]-[3]").
  let parencites(..keys) = keys.pos().map(key => cite(as-label(key))).join([ ])
  (
    parencite: parencite,
    autocite: parencite, // \autocite equivale a \parencite en numeric y authoryear
    cites: parencites,
    parencites: parencites,
    footcites: (..keys) => footnote(parencites(..keys)),
    fullcite: (key, ..args) => cite(as-label(key), form: "full", ..args),
    footcite: (key, ..args) => footnote(cite(as-label(key), ..args)),
    footfullcite: (key, ..args) => footnote(cite(
      as-label(key),
      form: "full",
      ..args,
    )),
    supercite: (key, ..args) => super(cite(as-label(key), ..args)), // [n] en superíndice
    nocite: (..keys) => {
      // \nocite; "*" añade todo el .bib
      let keys = keys.pos().map(str)
      if "*" in keys {
        keys = index.keys().filter(key => kind-of(key) != "xdata")
      }
      place(hide(keys.map(key => cite(label(key))).join()))
    },
    textcite: textcite-with(false),
    Textcite: textcite-with(true),
    textcites: textcites-with(false),
    Textcites: textcites-with(true),
    citeauthor: citeauthor-with(false),
    Citeauthor: citeauthor-with(true),
    citeyear: (key, ..args) => {
      // año de year o, si falta, de date
      let value = field(str(key), "year")
      let source = if value != none { value } else { field(str(key), "date") }
      let year = if source != none {
        let match = source.match(_year-pattern)
        if match != none { match.captures.first() } else if value != none {
          _plain(value)
        }
      }
      if year == none or year == "" {
        cite(as-label(key), form: "year", ..args)
      } else { year }
    },
    // \citetitle usa shorttitle si existe; full: true (\citetitle*) siempre title.
    citetitle: (key, full: false) => {
      let short = if not full { field(str(key), "shorttitle") }
      _plain(if short != none { short } else { required(key, "title") })
    },
    citeurl: key => {
      let url = required(key, "url").replace("\\", "")
      link(url)
    },
    citefield: (key, name) => _plain(required(key, lower(name))),
  )
}

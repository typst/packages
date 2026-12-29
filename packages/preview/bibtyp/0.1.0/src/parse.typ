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
  TeX: "TeX",
  LaTeX: "LaTeX",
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
        if letter == "" {
          ""
        } else {
          letter.trim("\\", at: start) + _marks.at(name)
        }
      } else if name in _letters {
        _letters.at(name) + letter
      } else if (
        name in _escaped
      ) {
        name + argument
      } else if name.len() == 1 {
        argument
      } else {
        argument.trim(at: start)
      }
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

// Campo literal (url, doi, eprint): sin llaves ni barras, y sin
// convertir ~ ni guiones como _plain.
#let _verbatim(raw) = (
  raw.replace("{", "").replace("}", "").replace("\\", "").trim()
)

// Campo con algo más que llaves y espacios: `author = {}` cuenta como vacío.
#let _filled(raw) = (
  raw != none and raw.replace("{", "").replace("}", "").trim() != ""
)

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
} else {
  lookup(lower(part), part)
}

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
      } else {
        macros.at(lower(part), default: part)
      })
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
      if token.text == "," {
        parts.push(())
      } else {
        parts.at(-1).push(token.text)
      }
    }
    parts
  } else {
    raw.split(",").map(str.split)
  }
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
    suffix: if parts.len() > 2 {
      parts.at(1).join(" ", default: "")
    } else {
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
    } else {
      _parse-name(raw)
    })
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

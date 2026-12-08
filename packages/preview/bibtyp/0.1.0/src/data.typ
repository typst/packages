#import "parse.typ": (
  _core-set, _decode, _field, _fields, _filled, _inheritance, _initials,
  _no-inherit, _parse-names, _parsed, _plain, _split-names, _unquote,
  _year-pattern,
)

// Datos de un .bib para las citas y la bibliografía: campos con herencia,
// labelname y los nombres visibles en las citas con uniquename/uniquelist.
// Cada función se memoiza por clave, así que las entradas que no se citan no
// cuestan nada.
#let _data(
  source,
  et-al-min: 3,
  et-al-use-first: 1,
  initials: false,
  use-prefix: false,
  unique-name: false,
  unique-list: false,
) = {
  let (headers, index, found, macros) = _parsed(source)
  // Valor crudo -> texto. Closure que captura las macros: Typst calcula el hash
  // de lo capturado una vez, no en cada llamada como con un argumento.
  let lookup(name, default) = macros.at(name, default: default)
  let resolve(value) = if type(value) == array {
    value.map(part => _unquote(part, lookup)).join()
  } else {
    _unquote(value, lookup)
  }
  let kind-of(key) = lower(headers.at(index.at(key).first()).captures.first())
  // Inicio de los campos (tras `clave,`) y fin de la entrada.
  let bounds(key) = {
    let position = index.at(key).first()
    (
      headers.at(position).end,
      headers.at(position + 1, default: (start: source.len())).start,
    )
  }
  let all-fields(key) = {
    let (start, end) = bounds(key)
    _fields(if type(source) == bytes {
      str(source.slice(start, end))
    } else {
      source.slice(start, end)
    })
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
    let own = if name in _core-set {
      core-fields(key)
    } else {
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
        if _filled(raw) { break }
        raw = none
      }
    }
    if raw == none {
      for source in sources {
        raw = field(key, source)
        if _filled(raw) { break }
        raw = none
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
  } else {
    count
  }
  let family-of(name) = (name.prefix, name.family, name.suffix).join("|")

  // uniquename/uniquelist se calculan sobre todo el .bib (biber usa solo las
  // entradas citadas, pero saberlas exigiría introspección).
  let lists = if unique-name == false and not unique-list {
    (:)
  } else {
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
    if givens.at(family, default: (:)).len() < 2 {
      int(initials)
    } else if (
      unique-name == "init" or sharing.at(family).at(_initials(name.given)) < 2
    ) {
      1
    } else {
      2
    }
  }
  // Nombres visibles en las citas como texto: (names, et-al) o none.
  let cite-names-of(key) = {
    let entry = label-names(key)
    if entry == none or entry.pieces == () { return none }
    let count = entry.pieces.len()
    let shown = extended.at(key, default: truncated(count))
    let names = ()
    for name in _parse-names(entry.pieces.slice(0, shown)) {
      let mode = if givens == (:) { int(initials) } else { name-mode(name) }
      let family = if name.suffix == "" {
        name.family
      } else {
        name.family + " " + name.suffix
      }
      let head = if name.prefix != "" and (use-prefix or mode > 0) {
        name.prefix + " " + family
      } else {
        family
      }
      names.push(if name.given == "" or mode == 0 {
        head
      } else if mode == 1 {
        _initials(name.given) + " " + head
      } else {
        name.given + " " + head
      })
    }
    (names: names, et-al: entry.others or shown < count)
  }
  let text-of(key, name) = {
    let value = field(key, name)
    if value == none { return none }
    let value = _plain(value)
    if value == "" { none } else { value }
  }
  // Año de year o, si falta, de date.
  let year-of(key) = {
    let value = field(key, "year")
    let source = if value != none { value } else { field(key, "date") }
    if source == none { return none }
    let match = source.match(_year-pattern)
    if match != none {
      match.captures.first()
    } else if value != none {
      let year = _plain(value)
      if year != "" { year }
    }
  }
  (
    index: index,
    kind-of: kind-of,
    field: field,
    text: text-of,
    year: year-of,
    label-names: label-names,
    cite-names: key => cite-names-of(key), // ver _parsed
    use-prefix: use-prefix,
  )
}

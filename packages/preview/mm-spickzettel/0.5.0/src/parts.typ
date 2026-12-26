// mm-spickzettel – Bausteine: woran eine Themenbox und eine Zelle erkennen, was
// sie enthalten, die Überlaufprüfung für einen einzelnen Platz, der Innenabstand
// der Zellen, der Umbruch von Titeln und das Erkennen hoher Formeln.
#import "internal.typ": overflow-state

// `cell`, `section` und `cell-grid` tragen eine unsichtbare Marke. Zelle und
// Raster hinterlegen darin `make`, damit Karten sie mit ihren Angaben setzen
// können: `make(fills, group)`. `fills` sagt, ob der Baustein die Höhe seines
// Platzes füllt (`auto` folgt `fill-state`); `group` ist `none` oder ein
// Dictionary: `joined` schließt die nächste Karte oben an eine Überschrift an,
// `shown` zeigt ihren Inhalt. `stretch` sagt, ob der Baustein mit `1fr` nach der
// Höhe seines Platzes verlangt.
#let mark-key = "mm-spickzettel/kind"
#let mark(kind, body, ..data) = metadata(((mark-key): kind, ..data.named())) + body

#let sequence = [a *b*].func()
#let space = [ ].func()
#let styled = [#set text(red); a].func()

#let mark-of(it) = if type(it) == content and it.func() == metadata and type(it.value) == dictionary and mark-key in it.value {
  it.value
}

// Zerlegt Inhalt in Bausteine: `(kind, body, ..)`; `kind` ist `none` für alles,
// was keine Marke trägt (aufeinanderfolgendes wird zusammengefasst). Bausteine
// hinter einer `set`- oder `show`-Regel behalten sie.
#let parts(body) = {
  if type(body) != content { return ((kind: none, body: [#body]),) }
  let children = if body.func() == sequence { body.children } else { (body,) }
  let result = ()
  let i = 0
  while i < children.len() {
    let child = children.at(i)
    let data = mark-of(child)
    if data != none and i + 1 < children.len() {
      result.push((..data, kind: data.at(mark-key), body: child + children.at(i + 1)))
      i += 2
      continue
    }
    let found = if child.func() == sequence {
      parts(child)
    } else if child.func() == styled {
      let dress(it) = styled(it, child.styles)
      let inner = parts(child.child)
      if inner.all(part => part.kind == none) {
        ((kind: none, body: child),)
      } else {
        inner.map(part => (..part, body: dress(part.body))
          + if "make" in part { (make: (..args) => dress((part.make)(..args))) })
      }
    } else {
      ((kind: none, body: child),)
    }
    for part in found {
      if part.kind == none and result.len() > 0 and result.last().kind == none {
        result.last().body += part.body
      } else {
        result.push(part)
      }
    }
    i += 1
  }
  // Leerraum zwischen den Bausteinen fällt weg
  let blank(it) = if it.func() == sequence { it.children.all(blank) } else { it.func() in (space, parbreak) }
  result.filter(part => part.kind != none or not blank(part.body))
}

// Besteht ein Inhalt aus keinem der Bausteine, also nur aus Text, Bildern, …?
#let is-bare(body) = parts(body).all(part => part.kind == none)

// Schließt eine Überschrift direkt an diese Anordnung an? Nur untereinander und
// nur, wenn keine Zelle darin eine eigene Überschrift hat.
#let is-plain(items, direction) = direction == "vertical" and items.all(item => (
  parts(item).all(part => part.kind == none or (part.kind == "cell" and part.plain))
))

// Verlangt ein Baustein im Inhalt mit `1fr` nach der Höhe seines Platzes?
#let stretches(body) = parts(body).any(part => part.at("stretch", default: false))

// Setzt einen Inhalt aus Bausteinen neu. `shown: false` verdeckt nur, was in den
// Zellen steht, nicht ihre Trennlinien; `natural` gibt jeder Zeile die Höhe ihres
// Inhalts, auch `1fr`-Zeilen (in einem Platz ohne bestimmte Höhe).
#let rebuild(body, shown: true, natural: false) = parts(body).map(part => {
  if part.kind == none {
    if shown { part.body } else { hide(part.body) }
  } else if part.kind in ("grid", "layout") {
    (part.make)(if natural { false } else { auto }, (joined: false, shown: shown))
  } else if part.kind == "cell" and natural {
    (part.make)(false, none)
  } else {
    part.body
  }
}).join()

// Ein Raster mit `1fr`-Zeilen rechnet in Typst mit der Höhe des ganzen Platzes,
// auch wenn Text darüber oder darunter steht, und ragt dann unten heraus. Hier
// bekommt es genau den Rest: `gap` ist der Abstand zu dem, was daneben steht.
#let fill-rest(body, gap) = {
  // Inhalt flach als Liste, `set`- und `show`-Regeln bleiben an jedem Teil
  let flat(it) = if type(it) != content { (it,) } else if it.func() == sequence {
    it.children.map(flat).flatten()
  } else if it.func() == styled {
    let inner = flat(it.child)
    if inner.any(part => type(part) == dictionary) {
      inner.map(part => if type(part) == dictionary { (fills: styled(part.fills, it.styles)) } else { styled(part, it.styles) })
    } else { (it,) }
  } else if it.func() in (grid, table) and type(it.at("rows", default: ())) == array and it.at("rows", default: ()).any(row => type(row) == fraction) {
    ((fills: it),)
  } else { (it,) }
  let blank(it) = type(it) == content and (it.func() in (space, parbreak) or (it.func() == styled and blank(it.child)))
  let found = flat(body)
  let at = found.position(part => type(part) == dictionary)
  // Mehrere solche Raster hintereinander teilt Typst wie bisher auf
  if at == none or found.filter(part => type(part) == dictionary).len() > 1 { return body }
  let (before, after) = (found.slice(0, at), found.slice(at + 1))
  let (above, below) = (before, after).map(side => side.any(part => not blank(part)))
  if not above and not below { return body }
  grid(
    columns: (1fr,),
    rows: (if above { (auto,) }, (1fr,), if below { (auto,) }).filter(it => it != none).join(),
    row-gutter: gap,
    ..if above { (before.join(),) },
    found.at(at).fills,
    ..if below { (after.join(),) },
  )
}

// Steht in einem Inhalt loser Text (oder eine Formel, eine Liste)? Er bekommt den
// Innenabstand einer Zelle; Flächen, Bilder und Raster reichen bis an den Rand.
#let is-prose(body) = type(body) != content or {
  let kind = body.func()
  if kind == sequence {
    body.children.any(is-prose)
  } else if kind == styled {
    is-prose(body.child)
  } else {
    kind in (text, strong, emph, math.equation, list.item, enum.item, terms.item, raw, par)
  }
}

// Mit `mark-overflow`: rot umranden, was höher ist als sein Platz. Je Platz, denn
// die Prüfung der ganzen Themenbox sieht eine einzelne zu kleine Zeile nicht.
// `slack` ist Innenabstand, den der Inhalt selbst mitbringt und der schwinden darf.
#let overflow-check(body, slack: 0pt) = if overflow-state.get() {
  place(top + left, layout(size => {
    if size.height < 100000pt and measure(block(width: size.width, body)).height > size.height + 0.5pt + slack.to-absolute() {
      rect(width: size.width, height: size.height, stroke: 1.5pt + red)
      // oben, damit der Vermerk der Themenbox unten rechts lesbar bleibt
      if size.height > 8mm { place(top + right, dx: -1mm, dy: 1mm, box(fill: white, inset: 0.4mm, text(red, size: 7pt, weight: "bold")[Inhalt zu lang])) }
    }
  }))
}

// Luft über und unter dem Inhalt einer Zelle mit Überschrift, als Vielfaches von
// `spacing.cell`. Unten zählt sie ab der Grundlinie, die Unterlängen ragen hinein.
#let cell-air = (
  bar: (top: 0.75, bottom: 0.75),
  label: (top: 1.0, bottom: 0.95),
  chip: (top: 0.85, bottom: 0.95),
  highlighter: (top: 0.7, bottom: 0.9),
)

// Innenabstand einer Zelle bei `inset: auto`
#let cell-inset(theme, title) = {
  let side = theme.spacing.cell
  let (top, bottom) = cell-air.at(theme.style.header)
  (x: side, top: side * if title == none { 0.75 } else { top }, bottom: side * bottom)
}

// Titel und Überschriften brechen linksbündig um und trennen Wörter nur, wenn
// eines allein nicht in die Zeile passt.
#let ragged(size, body) = {
  set par(justify: false, linebreaks: "optimized", leading: 0.45 * size.to-absolute())
  set text(hyphenate: true, costs: (hyphenation: 10000%))
  body
}

// Zusätzliche Höhe, die ein Titel in der Breite `width` gegenüber einer Zeile
// braucht; eine etwas höhere Formel in der Zeile zählt nicht. Nur in einem
// `context` aufrufen.
#let extra-height(label, width, size) = {
  let em = size.to-absolute()
  let natural = measure(label).height
  let one-line = if natural < 0.85 * em { natural } else { 0.66 * em }
  let extra = measure(block(width: width, label)).height - one-line
  if extra > 0.75 * em { extra } else { 0pt }
}

// Enthält eine Formel Bruch, Wurzel, Matrix oder Ähnliches, das höher ist als
// eine Textzeile?
#let is-tall(body) = {
  if type(body) == array { return body.any(is-tall) }
  if type(body) != content { return false }
  body.func() in (math.frac, math.root, math.mat, math.vec, math.cases, math.binom) or body.fields().pairs().any(((key, value)) => (
    key in ("body", "children", "child", "base", "t", "b") and is-tall(value)
  ))
}

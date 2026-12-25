// Content blocks for technical and editorial documents: code, terminals,
// file trees, diffs, quotes, timelines, checklists. Every block is built
// from the tokens and the existing components: mono on tint for anything
// typed into a computer, label rows for anything in sequence, the accent
// colour and bold for emphasis, grey for what is secondary.

#import "tokens.typ": theme, u, leading, line-gap
#import "grid.typ": span-width, page-width
#import "components.typ": one-of, md, label-row-with, type-size-with
#import "i18n.typ": str-for

// ---- Code -----------------------------------------------------------------

// Line numbers as a list: an int, an array of ints, or ranges inside it.
#let _lines(value) = {
  if value == none { return () }
  if type(value) == int { return (value,) }
  if type(value) != array { panic("code: highlight must be a line number or a list of them, got " + repr(value)) }
  value.map(v => if type(v) == array { v } else { (v,) }).flatten()
}

/// Code as a block: `code(```py ... ```)` with the extras a raw block lacks.
/// - line-numbers: false (default) | true. Small and grey, flush right
/// - highlight: line numbers to mark, e.g. (3, 4) or range(3, 6), with a
///   heavy accent bar at the left edge
/// - filename: a small grey label on top of the block
/// - caption: a numbered "Listing" figure with this caption
/// Example: #code(```py print("Hello, grid") ```, filename: "hello.py")
#let code(body, line-numbers: false, highlight: (), filename: none, caption: none) = {
  if type(body) != content or body.func() != raw {
    panic("code: pass the code as a raw block, code(```py ... ```), got " + repr(type(body)))
  }
  one-of("code", "line-numbers", line-numbers, (false, true))
  let marked = _lines(highlight)
  let inner = context {
    let t = theme.get()
    show raw.line: it => {
      let digits = str(it.count).len()
      let num = if line-numbers {
        box(width: digits * 0.6em, align(end, text(fill: t.gray, str(it.number))))
        h(1.2em)
      }
      let line = [#num#it.body]
      if it.number in marked {
        // A bar at the edge of the tint, the height of the line plus the
        // leading, so marked lines next to each other form one bar.
        // the leading content-rules gives code blocks
        let lead = leading(t, "small")  // the pitch of small text in this template
        box(width: 100%, stroke: (left: t.stroke.heavy + t.accent),
          outset: (left: u(t, 1) - t.stroke.heavy / 2, y: lead / 2 + 0.25pt), line)
      } else { line }
    }
    let label = if filename != none {
      block(width: 100%, fill: t.tint, inset: (x: u(t, 1), top: u(t, 1), bottom: 0pt), below: 0pt,
        // to the descender, so the code block below does not cover it
        text(font: t.font, size: t.size.small, fill: t.gray, bottom-edge: "descender", md(filename)))
    }
    if label != none { stack(spacing: 0pt, label, body) } else { body }
  }
  if caption != none { figure(inner, kind: raw, caption: caption) } else { inner }
}

// ---- Figures --------------------------------------------------------------

/// A source line under a figure or a table, small and grey:
///   #figure(caption: [..])[#image("a.png") #source[Federal Statistical Office]]
/// Example: #source[Federal Statistical Office]
#let source(body) = context {
  let t = theme.get()
  block(above: u(t, 0.75), below: 0pt,
    type-size-with(t, "small", fill: t.gray, text(hyphenate: false)[#str-for(t, "source") #body]))
}

/// One picture of a group of subfigures, numbered (a), (b), …; give it a
/// label to refer to it ("Figure 2a"):
///   subfigure(image("a.png"), caption: [Before], label: <fig-before>)
/// - caption: none (default) | content. Under the picture, after its letter
/// - label: none (default) | label. A label, e.g. <fig-before>, to refer to it
#let subfigure(body, caption: none, label: none) = {
  let f = figure(body, kind: "subfigure", supplement: none, numbering: "a", caption: caption, outlined: false)
  if label == none { f } else [#f#label]
}

/// Subfigures side by side on the grid columns, under one numbered figure:
///   #subfigures(caption: [Two views.], subfigure(..), subfigure(..)) <fig-views>
/// - columns: auto (default). The columns split evenly, or the grid columns
///   of each subfigure, e.g. (5, 3)
/// - caption: none (default) | content. The caption of the whole figure
/// Example: #subfigures(caption: [Two views.], subfigure(placeholder(height: 30mm)[Front], caption: [Front]), subfigure(placeholder(height: 30mm)[Side], caption: [Side]))
#let subfigures(caption: none, columns: auto, ..cells) = {
  let cells = cells.pos()
  if cells.len() == 0 { panic("subfigures: give at least one subfigure(..)") }
  if columns != auto and (type(columns) != array or columns.len() != cells.len() or columns.any(c => type(c) != int or c < 1)) {
    panic("subfigures: columns must be auto or one whole number of grid columns per subfigure, got " + repr(columns))
  }
  let body = {
    counter(figure.where(kind: "subfigure")).update(0)
    context layout(size => {
      let t = theme.get()
      // the page grid: how many of its columns the text area holds
      let col = span-width(t, 1, page-width() - t.margin.left - t.margin.right)
      let k = calc.floor((size.width + t.gutter) / (col + t.gutter) + 0.001)
      let spans = if columns == auto { cells.map(_ => calc.max(1, calc.floor(k / cells.len()))) } else { columns }
      let need = spans.sum() 
      if need > k {
        panic("subfigures: the subfigures need " + str(need) + " grid columns, the text area has " + str(k))
      }
      grid(
        columns: spans.map(n => n * col + (n - 1) * t.gutter),
        column-gutter: t.gutter,
        align: start + top,
        ..cells,
      )
    })
  }
  figure(body, kind: image, caption: caption)
}

// ---- Numbers --------------------------------------------------------------

/// The chapter numbering for figures (`figure-numbering: "chapter"`):
/// "2.1", or "A.1" in the appendix. Typst counts on through the document;
/// the chapter and the number in it come from the figure's own place, so
/// references and lists show the same number.
#let chapter-number(kind) = n => {
  let numbered = query(figure.where(kind: kind)).filter(f => f.numbering != none)
  if n < 1 or n > numbered.len() { return str(n) }
  let chapter(f) = {
    let hs = query(heading.where(level: 1).before(f.location()))
    if hs.len() == 0 or hs.last().numbering == none { return none }
    numbering(hs.last().numbering, counter(heading).at(f.location()).first())
  }
  let here = chapter(numbered.at(n - 1))
  let local = numbered.slice(0, n).filter(f => chapter(f) == here).len()
  if here == none { str(local) } else { here + "." + str(local) }
}

// Separators by region and language: Switzerland 1’000.50, German and
// Italian 1.000,50, French 1 000,50 (narrow spaces), English 1,000.50.
#let _separators(t) = {
  let region = if t.region == none { none } else { lower(t.region) }
  if region == "ch" { ("\u{2019}", ".") }
  else if t.lang == "fr" { ("\u{202F}", ",") }
  else if t.lang in ("de", "it") { (".", ",") }
  else { (",", ".") }
}

/// format-number with the tokens given (for templates); a string when
/// there is no unit.
#let format-number-with(t, value, decimals: auto, unit: none) = {
  if type(value) not in (int, float, decimal) {
    panic("format-number: the value must be a number, got " + repr(value))
  }
  if decimals != auto and (type(decimals) != int or decimals < 0) {
    panic("format-number: decimals must be auto or a whole number from 0, got " + repr(decimals))
  }
  let (group, point) = _separators(t)
  let v = if decimals == auto { value } else { calc.round(value, digits: decimals) }
  let negative = v < 0
  let s = str(calc.abs(v))
  let (whole, frac) = if s.contains(".") { s.split(".") } else { (s, "") }
  if decimals != auto {
    frac = (frac + "0" * decimals).slice(0, decimals)
  }
  let digits = whole.clusters()
  let parts = ()
  while digits.len() > 3 {
    parts.insert(0, digits.slice(-3).join())
    digits = digits.slice(0, -3)
  }
  parts.insert(0, digits.join())
  let out = (if negative { "\u{2212}" } else { "" }) + parts.join(group) + (if frac != "" { point + frac } else { "" })
  if unit == none { out }
  else if unit == "%" and t.lang == "en" { out + "%" }
  else [#out#"\u{202F}"#unit]
}

/// A number with the separators of the document's region and language:
/// 1’000.50 in Switzerland (`tokens: (region: "ch")`), 1.000,50 in German,
/// 1 000,50 in French, 1,000.50 in English; a real minus sign, a narrow
/// space before the unit.
///   #format-number(1234.5, decimals: 2, unit: "CHF")
/// - decimals: auto (default). As given, or a whole number of decimal places
/// - unit: none (default). A unit after the number, e.g. "kg" or "%"
/// Example: #format-number(1234.5, decimals: 2, unit: "CHF")
#let format-number(value, decimals: auto, unit: none) = context format-number-with(theme.get(), value, decimals: decimals, unit: unit)

// ---- Text blocks ----------------------------------------------------------

// The width of one page-grid column plus its gutter.
#let _column(t) = span-width(t, 1, page-width() - t.margin.left - t.margin.right) + t.gutter

/// A quotation set off from the text, indented by whole grid columns:
///   #quote-block(source: [Max Bill])[Good form is …]
/// - style: "large" (default) | "bold". The quotation in the large size, or
///   bold in the body size; never italic
/// - indent: 1 (default). Grid columns to indent by, from 0
/// - source: none (default). Who said it, small and grey underneath
/// Example: #quote-block(source: [Max Bill])[Good form is the form that fits its purpose.]
#let quote-block(body, source: none, style: "large", indent: 1) = context {
  let t = theme.get()
  one-of("quote-block", "style", style, ("large", "bold"))
  if type(indent) != int or indent < 0 {
    panic("quote-block: indent must be a whole number of grid columns from 0, got " + repr(indent))
  }
  let key = if style == "large" { "large" } else { "body" }
  pad(left: indent * _column(t), block(width: 100%, {
    block(below: 0pt, {
      set text(size: t.size.at(key), weight: if style == "bold" { "bold" } else { "regular" }, hyphenate: false)
      set par(leading: leading(t, key))
      body
    })
    if source != none {
      block(above: line-gap(t, 0, key: "small") + u(t, 0.25), below: 0pt,
        type-size-with(t, "small", fill: t.gray, md(source)))
    }
  }))
}

// Pairs as (label, content): validated with the block's name in the message.
#let _pairs(who, items) = {
  for item in items {
    if type(item) != array or item.len() != 2 {
      panic(who + ": give each entry as (label, content), e.g. (\"2024\", [Founded]), got " + repr(item))
    }
  }
  items
}

/// Events in order on label rows, the dates bold in the accent colour:
///   #timeline(("2019", [Founded in Zurich]), ("2024", [The second office]))
/// - split: 3 (default). Grid columns for the dates
/// Example: #timeline(("2019", [Founded in Zurich]), ("2024", [The second office]))
#let timeline(..entries, split: 3) = context {
  let t = theme.get()
  // one block, so the text around it keeps the spacing of a block; the
  // rows follow one another on the baseline grid
  block(for (date, body) in _pairs("timeline", entries.pos()) {
    label-row-with(t, md(date), md(body), split: split, label-style: "accent", gap: line-gap(t, 0))
  })
}

/// Numbered steps on label rows, the numbers bold in the accent colour:
///   #steps([Install Typst], ([Set up], [Run `swiss new report`.]))
/// An entry is content, or (title, content) for a bold title above it.
/// - split: 1 (default). Grid columns for the numbers
/// Example: #steps([Install Typst], ([Set up], [Run swiss install.]))
#let steps(..items, split: 1) = context {
  let t = theme.get()
  let rows = ()
  for (i, item) in items.pos().enumerate() {
    let body = if type(item) == array {
      if item.len() != 2 { panic("steps: give a step as content or as (title, content), got " + repr(item)) }
      [#text(weight: "bold", md(item.at(0)))\ #md(item.at(1))]
    } else { md(item) }
    rows.push(label-row-with(t, str(i + 1), body, split: split, label-style: "accent", gap: line-gap(t, 0)))
  }
  block(rows.join())
}

/// A stand-in for a picture that is not there yet: a tint field with a
/// hair rule, its size in the top left corner, and what goes there:
///   #figure(placeholder(height: 40mm)[Floor plan], caption: [..])
/// - width: 100% (default) | a length or a share of the column
/// - height: 40mm (default) | a length; rounded up to whole units, so the
///   text after it stays on the baseline grid
/// - text: none (default) | content, the picture that goes there
/// Example: #placeholder(height: 40mm)[Photo of the entrance]
#let placeholder(width: 100%, height: 40mm, ..what) = context {
  let t = theme.get()
  let body = what.pos().at(0, default: none)
  if what.pos().len() > 1 or what.named().len() > 0 {
    panic("placeholder: give width, height and one text for what goes there, got " + repr(what))
  }
  if type(width) not in (length, ratio, relative) {
    panic("placeholder: width must be a length or a share, e.g. 100% or 60mm, got " + repr(width))
  }
  if type(height) != length or height <= 0pt {
    panic("placeholder: height must be a length above 0, e.g. 40mm, got " + repr(height))
  }
  let h = calc.ceil(height.to-absolute() / t.unit) * t.unit
  layout(size => {
    let w = if type(width) == length { width.to-absolute() } else { width * size.width }
    let mm(x) = str(calc.round(x / 1mm))
    block(width: w, height: h, fill: t.tint, stroke: t.stroke.hair + t.rule, inset: u(t, 0.5),
      breakable: false, above: 0pt, below: 0pt, align(start + top, {
        set text(size: t.size.small, fill: t.gray, hyphenate: false)
        set par(leading: leading(t, "small"))
        set par.line(numbering: none)
        [#mm(w) × #mm(h) mm]
        if body != none { linebreak(); body }
      }))
  })
}

/// A checklist with square boxes: open ones drawn in ink, done ones filled
/// with the accent colour, like the marker.
///   #checklist([Book the room], ([Send the invitation], true))
/// An entry is content (open), or (content, true) when it is done.
/// Example: #checklist([Book the room], ([Send the invitation], true))
#let checklist(..items) = context {
  let t = theme.get()
  let s = t.size.body * t.cap
  let cells = ()
  for item in items.pos() {
    let (body, done) = if type(item) == array {
      if item.len() != 2 or type(item.at(1)) != bool {
        panic("checklist: give an entry as content, or as (content, true) when it is done, got " + repr(item))
      }
      item
    } else { (item, false) }
    let square = if done { box(width: s, height: s, fill: t.accent) } else {
      box(width: s, height: s, stroke: t.stroke.regular + t.ink)
    }
    cells.push(square)
    cells.push(md(body))
  }
  grid(columns: (s, 1fr), column-gutter: 0.6em, row-gutter: leading(t, "body"), ..cells)
}

// ---- Mono blocks ----------------------------------------------------------
// Anything typed into a computer: a raw block, so it takes the tint, the
// mono font and the spacing of code; each line is styled by its role.

#let _mono(who, body) = {
  if type(body) == content and body.func() == raw { return body.text }
  if type(body) == str { return body }
  panic(who + ": pass the text as a string or a raw block, got " + repr(type(body)))
}

/// A terminal session: the prompt grey, the commands bold, the output as
/// it is.
///   #terminal("$ swiss new report\nCreated report/main.typ")
/// - prompt: "$" (default). The prompt that starts a command line
/// Example: #terminal("$ swiss new report\nCreated report/main.typ")
#let terminal(body, prompt: "$") = context {
  let t = theme.get()
  let lines = _mono("terminal", body)
  show raw.line: it => {
    if it.text.starts-with(prompt + " ") or it.text == prompt {
      text(fill: t.gray, prompt)
      text(weight: "bold", it.text.slice(prompt.len()))
    } else { it.text }
  }
  raw(lines, block: true)
}

/// A file tree from indented lines (two spaces a level); a name ending
/// in / is a folder and is set bold. The tree lines are grey.
///   #file-tree("report/\n  main.typ\n  figures/\n    chart.svg")
/// Example: #file-tree("report/\n  main.typ\n  figures/\n    chart.svg")
#let file-tree(body) = context {
  let t = theme.get()
  let rows = _mono("file-tree", body).split("\n").filter(l => l.trim() != "")
  let levels = rows.map(l => calc.quo(l.len() - l.trim(at: start).len(), 2))
  let names = rows.map(l => l.trim())
  let out = ()
  for (i, name) in names.enumerate() {
    let level = levels.at(i)
    if i > 0 and level > levels.at(i - 1) + 1 {
      panic("file-tree: \"" + name + "\" is indented more than one level below the line above")
    }
    // the last entry of its folder: no later line on the same level
    // before the folder ends
    let last(at) = {
      let j = i + 1
      while j < names.len() and levels.at(j) > at { j += 1 }
      j >= names.len() or levels.at(j) < at
    }
    let prefix = ""
    for l in range(1, level) {
      // a level above: is the folder at that level still open?
      let j = i + 1
      let open = false
      while j < names.len() and levels.at(j) >= l {
        if levels.at(j) == l { open = true; break }
        j += 1
      }
      prefix += if open { "│   " } else { "    " }
    }
    if level > 0 { prefix += if last(level) { "└── " } else { "├── " } }
    out.push(prefix + name)
  }
  show raw.line: it => {
    let name = it.text.trim(regex("^[│├└─ ]+"), at: start)
    text(fill: t.gray, it.text.slice(0, it.text.len() - name.len()))
    if name.ends-with("/") { text(weight: "bold", name) } else { name }
  }
  raw(out.join("\n"), block: true)
}

/// A diff: added lines (+) bold, removed lines (−) grey, the rest as it
/// is. No red and green: weight and grey carry the change.
///   #diff("- old line\n+ new line\n  unchanged")
/// Example: #diff("- old line\n+ new line\n  unchanged")
#let diff(body) = context {
  let t = theme.get()
  show raw.line: it => {
    let s = it.text
    if s.starts-with("+") { text(weight: "bold", s) }
    else if s.starts-with("-") { text(fill: t.gray, "\u{2212}" + s.slice(1)) }
    else if s.starts-with("@@") { text(fill: t.gray, s) }
    else { s }
  }
  raw(_mono("diff", body), block: true)
}

/// An API endpoint: the method bold and the path in mono on the tint, an
/// optional description and parameters underneath.
///   #api-endpoint("GET", "/v1/users/{id}", [One user.], params: (("id", [The user id]),))
/// - params: () (default). (name, description) pairs, the names in mono
/// Example: #api-endpoint("GET", "/v1/readings/{station}", [The last readings of one station.], params: (("station", [The station id]),))
#let api-endpoint(method, path, description, params: ()) = context {
  let t = theme.get()
  if type(method) != str or type(path) != str {
    panic("api-endpoint: give the method and the path as strings, e.g. api-endpoint(\"GET\", \"/v1/users\", [..])")
  }
  let mono(body) = text(font: t.mono, size: t.size.small * 1.05, top-edge: "cap-height", bottom-edge: "baseline", body)
  block(width: 100%, fill: t.tint, inset: (x: u(t, 1), y: u(t, 1)), {
    set par(leading: leading(t, "body"), spacing: line-gap(t, 0.5))
    mono[#text(weight: "bold", upper(method))#h(1em)#path]
    if description != none { parbreak(); md(description) }
    let rows = _pairs("api-endpoint", params)
    if rows.len() > 0 {
      parbreak()
      grid(columns: (auto, 1fr), column-gutter: t.gutter, row-gutter: leading(t, "body"),
        ..rows.map(((name, text)) => (mono(name), md(text))).flatten())
    }
  })
}

// ---- QR code --------------------------------------------------------------

/// A QR code in ink, as wide as whole grid columns:
///   #qr-code("https://example.com")
/// - width: 2 (default). Grid columns, or a length
/// Example: #qr-code("https://example.com", width: 2)
#let qr-code(data, width: 2) = context {
  // imported here: only documents with a QR code need the package
  import "@preview/tiaoma:0.4.0"
  let t = theme.get()
  if type(data) != str { panic("qr-code: give the data as a string, got " + repr(type(data))) }
  let w = if type(width) == int and width > 0 { width * _column(t) - t.gutter }
    else if type(width) == length { width }
    else { panic("qr-code: width must be a number of grid columns or a length, got " + repr(width)) }
  tiaoma.qrcode(data, fill: t.ink, width: w)
}

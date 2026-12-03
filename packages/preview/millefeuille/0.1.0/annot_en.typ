// annot_en.typ — PDF annotations for Typst, to be used together with ocgpp_en.py (millefeuille package)
//
// Principle: like ocg_en.typ, each annotation is written as a "marker" link (address "annot-…") placed on some content;
// ocgpp_en.py then replaces this link, at the same position, by a real PDF annotation. Typst natively only writes
// link annotations: without the post-processor, the markers do nothing.
//
// Functions:
//   annot-note(text)              note (speech bubble): a "Note" icon whose text opens on click, at the position of the text or
//                                 attached to some content (body:); side: "left" | "right" puts it in the margin
//   annot-highlight(content)      highlight, underline, strikeout or squiggly line on the content (kind:), with an optional
//                                 comment (note:); the content can wrap onto several lines
//   annot-attach(path)            attaches a file to the PDF (pdf.attach) AND creates in the body of the document a button that
//                                 gives access to it (a "file attachment" annotation placed on the button)
//
// The text of notes is plain text (no formatting, no formulas). Notes and markings are real annotations: the reader
// can read, edit or delete them, and sees them in the comments panel.

#let _annot-n = counter("annot-n")

// Text percent-encoded (UTF-8), to write it in the address of a marker link.
#let _enc(t) = {
  let safe = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~"
  array(bytes(t)).map(b => if b < 128 and safe.contains(str.from-unicode(b)) { str.from-unicode(b) } else {
    "%" + (if b < 16 { "0" } else { "" }) + upper(str(b, base: 16))
  }).join("")
}

// Colour in RRGGBB format.
#let _hex(c) = rgb(c).to-hex().slice(1, 7)

// Marker link "annot-<kind>:key=value&…" (the values are encoded) placed on `body`.
#let _marker(kind, params, body) = context {
  let n = _annot-n.get().first() + 1
  _annot-n.step()
  let pairs = params.pairs().filter(((k, v)) => v != none).map(((k, v)) => k + "=" + _enc(str(v)))
  link("annot-" + kind + ":id=" + str(n) + if pairs.len() > 0 { "&" + pairs.join("&") } else { "" }, body)
}

// Note (speech bubble): an icon that the reader opens to read the text. Without `body`, the icon is placed at the insertion
// point; with `body`, it is placed at the start of that content (which stays displayed as it is). The text is plain text.
// Requires annot_en.typ and ocgpp_en.py.
// ```example
// Check this calculation. #annot-note("Redo the calculation with the exact value.", title: "Teacher")
// ```
// ```example
// //Note attached to some content, placed in the right margin and open when the document is opened
// #annot-note("Mind the sign!", body: [$x = -3$], side: "right", icon: "Comment", color: red, open: true)
// ```
// -> content
#let annot-note(
  // Text of the note (plain text) -> str
  message,
  // Content the note is attached to; none: the note is placed at the insertion point -> none | content
  body: none,
  // Title of the note (author shown by the reader) -> none | str
  title: none,
  // Icon: "Note", "Comment", "Help", "Insert", "Key", "NewParagraph" or "Paragraph" -> str
  icon: "Note",
  // Colour of the icon -> color
  color: yellow,
  // Note open when the document is opened -> bool
  open: false,
  // Placed in the margin (the icon keeps the height of the text): none (at the insertion point), "left" or "right" ->
  // none | str
  side: none,
  // Note printed with the page (not by default: a note is a comment) -> bool
  print: false,
) = {
  assert(side in (none, "left", "right"), message: "annot-note: side must be none, \"left\" or \"right\"")
  _marker("note", (
    msg: message, title: title, icon: icon, c: _hex(color), open: if open { 1 } else { 0 },
    side: side, print: if print { 1 } else { 0 },
  ), if body == none { box(width: 1pt, height: 1pt) } else { body })
}

// Highlight, underline, strikeout or squiggly line on the content. The content can wrap onto several lines (one zone per
// line). With `note`, the comment opens on click on the marked text. Requires annot_en.typ and ocgpp_en.py.
// ```example
// The result is a positive #annot-highlight(note: "To be justified.")[whole number].
// ```
// ```example
// //Red underline and squiggly line
// #annot-highlight(kind: "underline", color: red)[underlined] and #annot-highlight(kind: "squiggly", color: blue)[squiggly]
// ```
// -> content
#let annot-highlight(
  // Content to mark -> content
  body,
  // Comment shown by the reader (plain text) -> none | str
  note: none,
  // Kind: "highlight", "underline", "strikeout" or "squiggly" -> str
  kind: "highlight",
  // Colour of the marking -> color
  color: yellow,
  // Title of the comment (author shown by the reader) -> none | str
  title: none,
  // Opacity of the marking, from 0 to 1; auto: that of the reader -> auto | float
  opacity: auto,
  // Marking printed with the page -> bool
  print: true,
) = {
  assert(kind in ("highlight", "underline", "strikeout", "squiggly"),
    message: "annot-highlight: kind must be \"highlight\", \"underline\", \"strikeout\" or \"squiggly\"")
  _marker("hl", (
    kind: kind, msg: note, title: title, c: _hex(color), op: if opacity == auto { none } else { opacity },
    print: if print { 1 } else { 0 },
  ), body)
}

// Attaches a file to the PDF (like `pdf.attach`) and creates in the body of the document a button that gives access to
// it: a "file attachment" annotation is placed exactly on the button, without an icon of its own; the file is written only
// once. Depending on the reader, a click (or a double-click) on the button offers to open or save the file.
// The default button is a small grey frame "↓ file name"; `label` changes its text, `fill`, `stroke`, `inset` and
// `radius` its look, and `body` replaces it entirely (any content: image, text...). Requires annot_en.typ and
// ocgpp_en.py; the file must exist in the project.
// ```example
// The data: #annot-attach("data.csv", description: "Measurements")
// ```
// ```example
// //Custom button, and a second button to the same file
// #annot-attach("data.csv", label: [Download the measurements], fill: blue.lighten(85%), stroke: 0.6pt + blue, radius: 4pt)
// #annot-attach("data.csv", embed: false, body: underline[or here])
// ```
// -> content
#let annot-attach(
  // Path of the file (as for `pdf.attach`); Typst stores it in the PDF under its path from the project root, for example
  // "folder/data.csv", and the post-processor finds it by the end of the path -> str
  path,
  // Content of the file; auto: read from `path` -> auto | bytes
  data: auto,
  // Content of the button; auto: the default button -> auto | content
  body: auto,
  // Text of the default button; auto: the file name -> auto | content
  label: auto,
  // Description of the attached file -> none | str
  description: none,
  // Relationship of the file with the document (see pdf.attach); auto: Typst's default -> auto | none | str
  relationship: auto,
  // MIME type of the file; auto: Typst's default -> auto | none | str
  mime-type: auto,
  // Attaches the file; false: button only, to a file already attached (by another button or by pdf.attach) -> bool
  embed: true,
  // Background of the default button -> none | color
  fill: luma(245),
  // Frame of the default button -> none | stroke
  stroke: 0.5pt + luma(130),
  // Inner margins of the default button -> length | dictionary
  inset: (x: 5pt, y: 2.5pt),
  // Corner radius of the default button -> length
  radius: 3pt,
) = {
  if embed {
    let opts = (:)
    if relationship != auto { opts.insert("relationship", relationship) }
    if mime-type != auto { opts.insert("mime-type", mime-type) }
    if description != none { opts.insert("description", description) }
    if data == auto { pdf.attach(path, ..opts) } else { pdf.attach(path, data, ..opts) }
  }
  let shown = if body != auto { body } else {
    let name = path.split("/").last()
    box(fill: fill, stroke: stroke, inset: inset, radius: radius, outset: (y: 0.5pt),
      [#sym.arrow.b #h(0.25em) #if label == auto { name } else { label }])
  }
  _marker("attach", (name: path, msg: description), shown)
}

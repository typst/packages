// Make up for the differences between BibTeX and Typst's reading of it that
// lose an arXiv number or a web address. Works on the text of the `.bib` file.

// All patterns are constants because building one is slow, and a file can have
// thousands of entries.

/// The start of an entry up to the comma after its key, as in `@misc{key,`.
#let entry-start = regex("(?m)^[ \t]*@[ \t]*\w+\s*[{(]\s*[^\s,{}=\"]+\s*,")

/// An arXiv identifier, new (`1412.6980v2`) or old (`hep-th/9711200`).
#let arxiv-id = regex(
  "^(?i:arxiv:\s*)?(\d{4}\.\d{4,5}(?:v\d+)?|[a-z-]+(?:\.[A-Z]{2})?/\d{7}(?:v\d+)?)$",
)

#let has-address = regex("(?i)(?:^|,)\s*(?:url|doi)\s*=")
#let archive-field = regex(
  "(?i)(?:^|,)\s*(?:archiveprefix|eprinttype)\s*=\s*[{\"]+([^{}\"]*)",
)
#let eprint-field = regex("(?i)(?:^|,)\s*eprint\s*=\s*[{\"]+([^{}\"]*)")

/// `howpublished = {\url{...}}`, with nothing else in the field.
#let web-field = regex(
  "(?i)\bhowpublished([ \t]*=[ \t]*)[{\"][ \t]*\\\\url\{([^{}]*)\}[ \t]*[}\"]",
)
#let url-command = regex("\\\\url\{([^{}]*)\}")

/// The address of an entry on arXiv, or `none` if it is not there.
#let arxiv-url(fields) = {
  let archive = fields.match(archive-field)
  if archive != none and lower(archive.captures.first().trim()) != "arxiv" {
    return none
  }
  let eprint = fields.match(eprint-field)
  if eprint == none { return none }
  let id = eprint.captures.first().trim().match(arxiv-id)
  if id != none { "https://arxiv.org/abs/" + id.captures.first() }
}

/// Fix the fields of one entry, given as the text after its key.
#let fix-fields(fields) = {
  if "\\url" in fields {
    // Typst reads `howpublished` as a note, which a real `note` overwrites, and
    // it prints `\url` as it stands.
    if fields.match(has-address) == none {
      fields = fields.replace(
        web-field,
        m => "url" + m.captures.at(0) + "{" + m.captures.at(1) + "}",
        count: 1,
      )
    }
    fields = fields.replace(url-command, m => m.captures.first())
  }
  // Typst reads `eprint` but does not show it to citation styles. The address
  // goes on the line of the key, to keep line numbers in error messages right.
  if fields.match(has-address) == none {
    let url = arxiv-url(fields)
    if url != none { return " url = {" + url + "}," + fields }
  }
  fields
}

/// Fix all entries in the text of a `.bib` file.
#let fix-entries(source) = {
  let entries = source.matches(entry-start)
  if entries.len() == 0 { return source }
  let stops = entries.slice(1).map(entry => entry.start)
  stops.push(source.len())
  let parts = (source.slice(0, entries.first().start),)
  for (entry, stop) in entries.zip(stops) {
    parts.push(entry.text)
    parts.push(fix-fields(source.slice(entry.end, stop)))
  }
  parts.join()
}

/// Read a `.bib` file for use in `bibliography`, as in
/// `#bibliography(bibtex("refs.bib"))`. Entries that would lose their arXiv
/// number or web address keep it as a `url`.
///
/// - file (str, bytes): Path of the file, or its content as bytes.
#let bibtex(..file) = {
  assert(
    file.pos().len() == 1 and file.named().len() == 0,
    message: "arxiv: `bibtex` takes one file. For several, pass an array to "
      + "`bibliography`: (bibtex(\"a.bib\"), bibtex(\"b.bib\"))",
  )
  let source = if type(file.pos().first()) == bytes {
    str(file.pos().first())
  } else {
    // Passing the arguments on as they are makes Typst look for the file next
    // to the user's document. `read(file.pos().first())` would look in here.
    read(..file)
  }
  bytes(fix-entries(source))
}

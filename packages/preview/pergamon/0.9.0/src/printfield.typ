#import "@preview/nth:1.0.1": *
#import "bib-util.typ": fd, ifdef, concatenate-names
#import "templating.typ": *
#import "names.typ": format-name, is-andothers-name, parse-name-format
#import "bib-util.typ": is-integer
#import "dates.typ": is-year-defined

#let make-eprint-url(eprint, eprint-type) = {
  if eprint-type == none {
    return none
  } else if lower(eprint-type) == "hdl" {
    "http://hdl.handle.net/" + eprint
  } else if lower(eprint-type) == "arxiv" {
      "https://arxiv.org/abs/" + eprint
  } else if lower(eprint-type) == "jstor" {
      "http://www.jstor.org/stable/" + eprint
  } else if lower(eprint-type) == "pubmed" {
      "http://www.ncbi.nlm.nih.gov/pubmed/" + eprint
  } else if (lower(eprint-type) == "googlebooks" or lower(eprint-type) == "google books") {
      "http://books.google.com/books?id=" + eprint
  } else {
    none
  }
}

#let eprint(reference, options) = {
  let eprint-type = fd(reference, "eprinttype", options)

  ifdef(reference, "eprint", options, eprint => {
    let url = make-eprint-url(eprint, eprint-type)

    if eprint-type != none and lower(eprint-type) == "hdl" {
      [HDL: #link(url, eprint)]
    } else if eprint-type != none and lower(eprint-type) == "arxiv" {
      let suffix = ifdef(reference, "eprintclass", options, eprintclass => options.at("format-brackets")(eprintclass))
      [arXiv: #link(url, spaces(eprint, suffix))]
    } else if eprint-type != none and lower(eprint-type) == "jstor" {
      [JSTOR: #link(url, eprint)]
    } else if eprint-type != none and lower(eprint-type) == "pubmed" {
      [PMID: #link(url, eprint)]
    } else if eprint-type != none and (lower(eprint-type) == "googlebooks" or lower(eprint-type) == "google books") {
      [Google Books: #link(url, eprint)]
    } else {
      let suffix = ifdef(reference, "eprintclass", options, eprintclass => options.at("format-brackets")(eprintclass))
      let eprint-type = if eprint-type == none { "eprint" } else { eprint-type }
      [#eprint-type: #link(eprint, spaces(eprint, suffix))]
    }
  })
}

/// Evaluates a caller-provided title string and optionally links it to the entry.
/// Content is passed through without evaluation.
///
/// -> str | content
#let link-title(
  /// The bibliography entry providing the link target.
  /// -> dictionary
  reference,

  /// The reference style's evaluation and linking options.
  /// -> dictionary
  options,

  /// The title to display.
  /// -> str | content
  title,
) = {
  if options.eval-mode != none and type(title) == str {
    title = eval(title.trim(), mode: options.eval-mode, scope: options.eval-scope)
  } else if type(title) == str {
    title = title.trim()
  }

  link-formatted-title(reference, options, title)
}

// Field formatters have already evaluated the title components.
#let link-formatted-title(reference, options, title) = {
  if not options.link-titles {
    title
  } else if "doi" in reference.fields {
    link("https://doi.org/" + reference.fields.doi)[#title]
  } else if "url" in reference.fields {
    link(reference.fields.url)[#title]
  } else {
    let eprint-url = make-eprint-url(fd(reference, "eprint", options), fd(reference, "eprinttype", options))
    if eprint-url != none {
      link(eprint-url)[#title]
    } else {
      title
    }
  }
}

// Prints a list of author names. Names are formatted and concatenated
// as specified in the options.
// `name-parts-array` is an array of name-parts dictionaries.
// "name-type" is the Bibtex field name, e.g. "author" or "editor".
// The function assumes that `options` has an entry `name-format`, and that it contains
// a parsed name-format dictionary as returned by `parse-name-format`.
#let print-name(name-parts-array, name-type, options) = {
  let andothers = name-parts-array.len() > 0 and is-andothers-name(name-parts-array.last())
  if andothers {
    name-parts-array = name-parts-array.slice(0, name-parts-array.len() - 1)
  }

  let names = name-parts-array.map(d => format-name(d, name-type, options.name-format))
  concatenate-names(names, options: options, minnames: options.minnames, maxnames: options.maxnames, andothers: andothers)
}

#let parsed-name-fields = (
  "afterword", "annotator", "author", "bookauthor", "commentator",
  "editor", "editora", "editorb", "editorc", "foreword", "holder",
  "introduction", "shortauthor", "shorteditor", "sortname", "translator",
)

#let parsed-date-fields = ("date", "eventdate", "origdate", "urldate")
#let derived-fields = ("extradate",)

#let name-field-format(name-type) = {
  (value, reference, field, options, style) => print-name(value, name-type, options)
}

#let default-field-formats = (
  // Used in the bibliography and bibliography lists

  "doi": (value, reference, field, options, style) => {
    [DOI: #link("https://doi.org/" + value, value)]
  },

  "edition": (value, reference, field, options, style) => {
    if is-integer(value) {
      spaces(nth(int(value)), options.bibstring.edition)
    } else {
      value
    }
  },

  "eprint": (value, reference, field, options, style) => {
    eprint(reference, options)
  },

  "issn": (value, reference, field, options, style) => {
    spaces("ISSN:", value)
  },

  "isbn": (value, reference, field, options, style) => {
    spaces("ISBN:", value)
  },

  "isrn": (value, reference, field, options, style) => {
    spaces("ISRN:", value)
  },

  "pages": (value, reference, field, options, style) => {
    if value.contains("-") or value.contains(sym.dash.en) {
      // Typst biblatex library converts "--" into an endash "–"
      spaces(options.bibstring.pages, value)
    } else {
      spaces(options.bibstring.page, value)
    }
  },

  "volume": (value, reference, field, options, style) => {
    if reference.entry_type in ("article", "periodical") {
      value
    } else {
      spaces(options.bibstring.volume, value)
    }
  },

  "file": (value, reference, field, options, style) => {
    raw(value)
  },

  "chapter": (value, reference, field, options, style) => {
    spaces(options.bibstring.chapter, value)
  },

  "part": (value, reference, field, options, style) => {
    // physical part of a logical volume
    "." + value
  },

  "series": (value, reference, field, options, style) => {
    if reference.entry_type in ("article", "periodical") {
      // series of a journal
      if is-integer(value) {
        spaces(nth(int(value)), options.bibstring.jourser)
      } else {
        options.bibstring.at(value, default: value)
      }
    } else {
      // publication series
      value
    }
  },

  "pubstate": (value, reference, field, options, style) => {
    options.bibstring.at(value, default: value)
  },

  "title": (value, reference, field, options, style) => value,

  "type": (value, reference, field, options, style) => {
    options.bibstring.at(value, default: value)
  },

  "url": (value, reference, field, options, style) => {
    [URL: #link(value, value)]
  },

  "urldate": (value, reference, field, options, style) => {
    spaces(
      options.bibstring.urlseen,
      (options.format-date)(value, reference, "urldate", options),
    )
  },

  "version": (value, reference, field, options, style) => {
    spaces(options.bibstring.version, value)
  },

  "volumes": (value, reference, field, options, style) => {
    spaces(value, options.bibstring.volumes)
  },

  "date": (value, reference, field, options, style) => {
    (options.format-date)(value, reference, "date", options)
  },

  "eventdate": (value, reference, field, options, style) => {
    (options.format-date)(value, reference, "eventdate", options)
  },

  "origdate": (value, reference, field, options, style) => {
    (options.format-date)(value, reference, "origdate", options)
  },

  "extradate": (value, reference, field, options, style) => {
    if is-year-defined(reference) {
      numbering("a", value+1)
    } else {
      (options.format-brackets)(numbering("a", value+1))
    }
  },

  "afterword": name-field-format("afterword"),
  "annotator": name-field-format("annotator"),
  "author": name-field-format("author"),
  "bookauthor": name-field-format("bookauthor"),
  "commentator": name-field-format("commentator"),
  "editor": name-field-format("editor"),
  "editora": name-field-format("editora"),
  "editorb": name-field-format("editorb"),
  "editorc": name-field-format("editorc"),
  "foreword": name-field-format("foreword"),
  "holder": name-field-format("holder"),
  "introduction": name-field-format("introduction"),
  "shortauthor": name-field-format("shortauthor"),
  "shorteditor": name-field-format("shorteditor"),
  "sortname": name-field-format("sortname"),
  "translator": name-field-format("translator"),

  "language": (value, reference, field, options, style) => {
    if value == none {
      none
    } else {
      let language-list = value.split(regex("\s+and\s+")).map({ id => options.bibstring.at(id, default: id) })

      concatenate-names(language-list, options: options, maxnames: 99)
    }
  },

  "location": (value, reference, field, options, style) => {
    if value == none {
      none
    } else {
      let location-list = value.split(regex("\s+and\s+")).map({ id => options.bibstring.at(id, default: id) })
      concatenate-names(location-list, options: options, maxnames: 99)
    }
  }

  /*
  TODO currently unsupported:

  \DeclareFieldFormat{month}{\mkbibmonth{#1}}
  \DeclareFieldFormat{pagetotal}{\mkpagetotal[bookpagination]{#1}}
  \DeclareFieldFormat{related}{#1}
  \DeclareFieldFormat{related:multivolume}{#1}
  \DeclareFieldFormat{related:origpubin}{\mkbibparens{#1}}
  \DeclareFieldFormat{related:origpubas}{\mkbibparens{#1}}
  \DeclareFieldFormat{relatedstring:default}{#1\printunit{\relatedpunct}}
  \DeclareFieldFormat{relatedstring:reprintfrom}{#1\addspace}
  */
)

/// Formats one field of a preprocessed reference.
///
/// Recognized name and date fields are read from `reference.parsed`, and
/// `extradate` is read exclusively from `reference.derived`. A raw BibTeX
/// value of the same name remains accessible through `reference.fields`.
/// Other fields use `reference.fields` with support for BibLaTeX aliases.
///
/// Returns `none` when the requested field is suppressed or its canonical value
/// is absent.
///
/// -> any | none
#let printfield(
  /// A preprocessed reference dictionary.
  /// -> dictionary
  reference,

  /// The logical BibLaTeX field name to format.
  /// -> str
  field,

  /// Formatting options, including `field-formatters` and `suppressed-fields`.
  /// -> dictionary
  options,

  /// Optional style information forwarded to the field formatter.
  /// -> any
  style: none,
) = {
  field = lower(field)

  // short-circuit on suppressed fields
  if field in options.at("suppressed-fields", default: ()) {
    return none
  }

  let field-formats = options.at("field-formatters")
  let format = field-formats.at(field, default: none)
  let parsed = reference.at("parsed", default: (:))
  let derived = reference.at("derived", default: (:))
  let value = if field in parsed-name-fields or field in parsed-date-fields {
    parsed.at(field, default: none)
  } else if field in derived-fields {
    derived.at(field, default: none)
  } else {
    fd(reference, field, options)
  }
  if value == none {
    return none
  }

  // format != none means we actually found a formatting function
  if format != none {
    value = format(value, reference, field, options, style)
  }

  // run through eval if requested
  if options.eval-mode != none and type(value) == str {
    eval(value, mode: options.eval-mode, scope: options.eval-scope)
  } else {
    value
  }
}

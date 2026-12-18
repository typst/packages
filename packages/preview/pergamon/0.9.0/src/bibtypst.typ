#import "@preview/oxifmt:1.0.0": strfmt
#import "@preview/citegeist:0.4.0": load-bibliography
#import "bib-util.typ": collect-deduplicate, fd, expand-parent-references
#import "bibliography-layout.typ": render-bibliography
#import "names.typ": parse-reference-names
#import "dates.typ": sorting-date, date-sort-key, preprocess-reference-dates

#let REFSECTION-END-MARKER = "refsection-end"

#let reference-collection = state("reference-collection", ())
#let bibliography = state("bibliography", (:))
#let local-bibliographies = state("local-bibliographies", ())
#let bibliography-position = state("pergamon-bibliography-position", (row: 0, number: 0))
#let categories = state("categories", (:))


// A first refsection without a style retains the original placeholder output.
#let current-style-bundle = state("pergamon-style", (
  citation-style: (
    format-citation: (items, form, options) => [CITATION],
    label-generator: (index, ref) => ((value: index + 1), str(index + 1)),
    reference-label: (index, ref) => none,
  ),
  reference-style: ref => [REFERENCE],
))

#let validate-citation-style(citation) = {
  assert(type(citation) == dictionary,
    message: "Expected a complete citation style such as format-citation-numeric().")
  assert(("label-generator" in citation) != ("global-label-generator" in citation),
    message: "A citation style must provide exactly one of label-generator and global-label-generator.")
  let generator = if "label-generator" in citation { "label-generator" } else { "global-label-generator" }
  for key in ("format-citation", "reference-label", generator) {
    assert(type(citation.at(key, default: none)) == function,
      message: "The citation style's " + key + " must be a function.")
  }
}

/// Parses #bibtex references and makes them available to #bibtypst.
/// Due to architectural limitations in Typst, #bibtypst cannot read
/// #bibtex from a file. You will therefore typically call `read` yourself, like this:
/// ```resource-example
/// #add-bib-resource(read("bibliography.bib"))
/// ```
///
/// You can call `add-bib-resource` multiple times, and this will add
/// the contents of multiple bib files. By default, duplicate bibliography
/// keys are an error, even if they occur in different source files.
///
/// #pergamon trims leading and trailing whitespace from imported strings.
/// It treats empty fields as if they were not present in the #bibtex entry.
/// This mirrors the default behavior of #biblatex.
///
/// -> none
#let add-bib-resource(
    /// A #bibtex string to be parsed.
    /// -> str
    bibtex-string,

    /// If `source-id` is not `none`, it is added to all references loaded from
    /// this #bibtex source under the `source-id` field. This can e.g. be used
    /// to filter bibliographies by source id.
    ///
    /// For instance, this value of `filter` for @print-bibliography will only
    /// show the references that were assigned the source id `other.bib`:
    ///
    /// ```filter-example
    /// filter: reference => reference.fields.at("source-id", default: none) == "other.bib"
    /// ```
    ///
    /// -> str | none
    source-id: none,

    /// Marks this bibliography resource as _local_. Local bibliographies are
    /// only available within the `refsection` in which they are defined; papers
    /// in these bibliographies cannot be referenced from outside this refsection.
    ///
    /// Pergamon allows you to define the same entry key in both the global
    /// and a local bibliography. In case of such collisions, the entry in the
    /// local bibliography wins.
    ///
    /// Calls to `add-bib-resource` with `local: true` from outside of a
    /// refsection are not allowed and will cause an error message.
    ///
    /// -> bool
    local: false,

    /// Controls whether #pergamon should convert the titles of all
    /// references to #link("https://apastyle.apa.org/style-grammar-guidelines/capitalization/sentence-case")[sentence case].
    ///
    /// If `true`, titles will be converted to sentence case.
    /// If `false`, titles will be typeset with the verbatim capitalization
    /// specified in the #bibtex entries.
    ///
    /// -> bool
    sentence-case-titles: false,

    /// Controls how duplicate bibliography keys are handled. The value
    /// `"error"` aborts with an error, `"keep-first"` keeps the first entry
    /// with a duplicate key, and `"keep-last"` keeps the last entry.
    ///
    /// This policy applies both to duplicates within this #bibtex source and
    /// to duplicates across multiple calls to `add-bib-resource`.
    ///
    /// -> str
    on-duplicate: "error",
  ) = {
    if not on-duplicate in ("error", "keep-first", "keep-last") {
      panic("Unknown on-duplicate policy '" + on-duplicate + "'.")
    }

    let update-bib-dict(old-bib) = {
      for (key, value) in load-bibliography(bibtex-string, sentence-case-titles: sentence-case-titles, on-duplicate: on-duplicate).pairs() {
        if key in old-bib and on-duplicate == "error" {
          panic("Duplicate definition of bibliography key '" + key + "'.")
        } else if key in old-bib and on-duplicate == "keep-first" {
          continue
        }

        // Until Citegeist drops blank fields, discard their parsed values too.
        for (field-key, field-value) in value.fields.pairs() {
          if type(field-value) == str {
            let trimmed = field-value.trim()
            if trimmed == "" {
              let _ = value.fields.remove(field-key)
              let _ = value.parsed_names.remove(field-key, default: none)
              let _ = value.parsed_dates.remove(field-key, default: none)
            } else {
              value.fields.insert(field-key, trimmed)
            }
          }
        }

        if source-id != none {
          value.fields.insert("source-id", source-id)
        }

        old-bib.insert(key, value)
      }

      old-bib
    }

    if local  {
      local-bibliographies.update(old-bib-list => {
        if old-bib-list.len() == 0 {
          panic("add-bib-resource(local: true) is only allowed inside a refsection!")
        } else {
          let old-bib = old-bib-list.pop()
          old-bib = update-bib-dict(old-bib)
          old-bib-list.push(old-bib)
          old-bib-list
        }
      })
    } else {
      bibliography.update(old-bib => {
        update-bib-dict(old-bib)
      })
    }
  }
}


/// Adds a category to the given bibliography entries.
/// The primary use of a category is in splitting bibliographies;
/// you could e.g. have one bibliography with highlighted references
/// and another one with the other references by adding some
/// references to a `"highlighted"` category. See the `has-category`
/// function for looking up categories.
///
/// Like in #biblatex, a category is defined globally for the
/// entire document, not per refsection. Calls to `add-category`
/// should come after the call to `add-bib-resource` that loaded
/// the references to which a category is assigned.
///
/// To print only the two highlighted entries:
/// ```collection-example
/// #add-category("highlighted", "atlas", "maps")
/// #refsection(style: authoryear-style())[
///   #print-bibliography(
///     show-all: true,
///     filter: ref => has-category(ref, "highlighted"),
///   )
/// ]
/// ```
#let add-category(
  /// The category to which the keys should be assigned.
  /// -> str
  category,

  /// The entry keys in the bibliography that should be assigned
  /// to the bibliography.
  /// -> arguments
  ..keys
) = {
  for key in keys.pos() {
    categories.update(cat-dict => {
      let cats = cat-dict.at(key, default: ())
      cats.push(category)
      cat-dict.insert(key, cats)
      cat-dict
    })
  }
}

/// Checks whether a bibliography entry has been assigned to the
/// given category. The primary purpose of this function is to be
/// used as a `filter` in `print-bibliography`.
///
/// The `key` argument can be a string; in this case it is interpreted
/// as the Bibtex key of a bibliography entry, and the function checks
/// whether this key has been assigned to the given `category`.
///
/// Alternatively, you can pass a reference dictionary as the `key`
/// argument. In this case, the function will check whether `key.entry_key`
/// has been assigned to the given category.
///
/// -> bool
#let has-category(
  /// The key that should be looked up.
  /// -> str | dict
  key,

  /// The category that should be checked.
  /// -> str
  category
) = {
  let kkey = if type(key) == dictionary and "entry_key" in key {
    key.entry_key
  } else {
    key
  }

  category in categories.get().at(kkey, default: ())
}

// Returns the current refsection identifier.
//
// -> str
#let current-refsection() = {
  let refsection-count = reference-collection.get().len()
  "ref" + str(refsection-count)
}

// Prepends x with the current refsection identifier.
// Can be used to generate globally unique labels for references,
// even when they appear in multiple refsections.
//
// -> str
#let refsectionize(x) = current-refsection() + "-" + x


/// Helper function for rendering the links to a bibliography entry.
/// The first argument is assumed to be a Typst #link("https://typst.app/docs/reference/model/link/")[link]
/// element, obtained e.g. as the argument of a show rule. If this `link` is a citation
/// pointing to a bibliography entry managed by Pergamon, e.g. generated by Pergamon's `cite` function,
/// the function passes the metadata
/// of this bib entry to the `citation-content` function and returns the content this
/// function generated. Otherwise, the `link` is passed to `other-content` for further processing.
///
/// The primary purpose of `if-citation` is to facilitate the definition of show rules.
/// A typical example is the following show rule, which colors references to my own publications
/// green and all others blue.
///
/// ```link-example
/// #show link: it => if-citation(it, value => {
///    if "Koller" in family-names(value.reference.parsed.author) {
///      set text(fill: green)
///      it
///    } else {
///      set text(fill: blue)
///      it
///  }})
/// ```
///
/// -> content
#let if-citation(
    /// A Typst `link` element.
    /// -> link
    it,

    /// A function that maps the metadata associated with a Pergamon reference to
    /// a piece of content. The metadata is a dictionary with keys `reference`, `index`, and
    /// `key`. `reference` is a reference dictionary (see @sec:reference),
    /// `key` is the key of the bib entry, and `index`
    /// is the position in the bibliography.
    ///
    /// -> function
    citation-content,

    /// A function that maps the `link` to a piece of content. The default argument
    /// simply leaves the `link` untouched, permitting other show rules to trigger and
    /// render it appropriately.
    /// -> function
    other-content: x => x
  ) = {
    if type(it.dest) == str or type(it.dest) == label {
      let lbl-name = str(it.dest)
      let targets = query(label(lbl-name))

      if targets != none and targets.len() > 0 {
        let meta = targets.first() // reference metadata
        if "value" in meta.fields() and type(meta.value) == dictionary and meta.value.at("kind", default: none) == "reference-data" {
          return citation-content(meta.value)
        }
      }
    }

    return other-content(it)
  }

/// Defines a section of the document with its own bibliography.
/// You need to load a bibliography with the @add-bib-resource function
/// in a place that is earlier than the refsection in rendering order.
///
/// Every refsection uses a specific citation style, which determines how
/// citations within the refsection are rendered. You must specify either
/// a citation style using the `format-citation` parameter or a style bundle
/// using the `style` parameter. If both parameters are `auto` (the default),
/// a refsection will use the citation style of the preceding refsection.
/// If the first refsection is `auto`, citations and references appear
/// as placeholders.
///
/// Each refsection is automatically assigned a unique identifier that distinguishes
/// it from all other refsections in the document. These refsection identifiers are
/// used to generate unique Typst labels for all references in the document, even
/// when they represent the same Bibtex key. Users should make no assumptions about
/// the form of these identifiers beyond their uniqueness.
///
/// -> none
#let refsection(
  /// A style bundle such as `numeric-style()`. Its `reference-style`
  /// function formats each entry and is used automatically by the `print-bibliography`
  /// calls in this refsection. Its `citation-style` dictionary determines
  /// how works are cited and labelled. See @sec:style-bundles for examples
  /// and @sec:custom-styles for the functions a custom style must supply.
  ///
  /// -> dictionary | auto
  style: auto,

  /// A citation style such as `format-citation-numeric()`.
  /// It supplies both citation formatting and bibliography labels.
  /// Use this instead of `style` and pass `format-reference` to each
  /// @print-bibliography call in the section.
  ///
  /// -> dictionary | auto
  format-citation: auto,

  /// The section of the document that is to be wrapped in this `refsection`.
  /// -> content
  doc) = {

  // Reset the keys that are cited in this section. Note that reference-collection
  // is an array of dictionaries, with one element per refsection in the document.
  // The last element of the array collects the references for the current refsection.
  reference-collection.update(rc => {
    rc.push((:))
    rc
  })

  // Append a new element to the list of local bibliographies. Each refsection has
  // its own local bibliography, which is not accessible from the other refsections
  // and shadows any bib entries with the same key from the global bibliographies.
  local-bibliographies.update(lb => {
    lb.push((:))
    lb
  })

  bibliography-position.update((row: 0, number: 0))

  if style != auto {
    assert(format-citation == auto,
      message: "Pass either style or format-citation to refsection, not both.")
    assert(type(style) == dictionary and type(style.at("reference-style", default: none)) == function,
      message: "A style bundle needs a reference-style function.")
    validate-citation-style(style.at("citation-style", default: none))
    current-style-bundle.update(style)
  } else if format-citation != auto {
    validate-citation-style(format-citation)
    current-style-bundle.update((citation-style: format-citation, reference-style: none))
  }

  context {
    // check that we have a bibliography loaded
    if bibliography.get() == none {
      panic("Add a bibliography before starting a refsection.")
    }
  }

  doc

  // Add a label at the end of the refsection, so that print-bibliography
  // can access the state of reference-collection at the end of the refsection.
  metadata((kind: REFSECTION-END-MARKER))
}

// Returns the metadata element at the end of the current refsection.
// The location() of this element can be used to retrieve the full set
// of references cited in the refsection, including ones that were only
// cited after the print-bibliography call.
//
// -> metadata
#let find-refsection-end() = {
  let upcoming = query(selector(metadata).after(here()))
  let matching = upcoming.filter(m => {
    let v = m.value
    type(v) == dictionary and v.at("kind", default: none) == REFSECTION-END-MARKER
  })

  if matching.len() > 0 {
    matching.first()
  } else {
    none
  }
}

// Returns the set of all reference keys that were cited in the
// current refsection.
//
// -> array
#let references-at-refsection-end() = {
  let ref-end = find-refsection-end()

  if ref-end != none {
    let loc = ref-end.location()
    reference-collection.at(loc).last().keys()
  } else {
    return ()
  }
}

// Returns the local bibliography for the current refsection.
//
// -> dictionary
#let local-bibliography-at-refsection-end() = {
  let ref-end = find-refsection-end()

  if ref-end != none {
    let loc = ref-end.location()
    local-bibliographies.at(loc).last()
  } else {
    return (:)
  }
}

/// Typesets a citation to the bibliography entry with the given keys.
/// The `cite` function keeps track of what `refsection` we are in and
/// uses that refsection's citation formatter to typeset the
/// citation.
///
/// You can pass a single key, `cite(key)`, to typeset a citation of a
/// single reference. Alternatively, you can pass multiple keys,
/// `cite(key1, key2, key3)`, to generate a sequence of citations. Depending
/// on the citation style, this may give you a compact and neat citation,
/// such as "[1, 5]" or "(Author 2020; Other 2021)".
///
/// Note that bib keys are always given as strings in #bibtypst,
/// e.g. `cite("paper1")`. This is in contrast to Typst's builtin cite function,
/// which expects labels.
///
/// You can pass a `form` for finer control over the citation string,
/// depending on what your citation style supports (see   @sec:builtin-citation-styles). If you do not specify
/// the `form`, its default value of `auto` will generate a default form
/// that depends on the citation style.
///
/// You can optionally pass a `prefix` or `suffix` argument to the `cite` call.
/// The authoryear style will place these before or after the main citation,
/// separated by its `prefix-separator` and `suffix-separator` parameters.
///
/// -> content
#let cite(
  /// The keys of the #bibtex entries you want to cite.
  ///
  /// -> arguments
  ..keys,

  /// The citation form.
  ///
  /// -> str | auto
  form: auto,
) = context {
  let format-citation = current-style-bundle.get().citation-style.format-citation
  let to-format = ()

  let xkeys = keys.pos()
  let local-bibs = local-bibliographies.get()
  let current-local-bib = if local-bibs.len() == 0 { (:) } else { local-bibs.last() }
  let current-bib = bibliography.get() + current-local-bib

  for key in xkeys {
    if type(key) != str {
      panic("Pergamon's cite function wants strings, but you passed " + str(type(key)) + ": " + str(key))
    }

    // collect individual citations
    reference-collection.update(rc => {
      rc.last().insert(key, 1)
      rc
    })

    // Render the citation.
    let lbl = refsectionize(key)
    let targets = query(label(lbl)) // find metadata object generated by print-bibliography
    if targets.len() == 0 {
      if key in current-bib {
        // On early layout passes, the bibliography label does not exist yet.
        // This is distinct from an actually missing bibliography key.
        to-format.push((kind: "pending-citation", key: key))
      } else {
        to-format.push(key)
      }
    } else if "value" in targets.first().fields() { // not sure why I need this
      // on second pass, we can generate the real citation
      let value = targets.first().value
      // [|#value|]
      to-format.push((lbl, value))
    }
  }

  // call the citation formatter to typeset the citations
  format-citation(to-format, form, keys.named()) // XXX
  // [#format-citation]
}

/// Typesets a citation with the form `"t"`, e.g. "Smith et al. (2020)".
/// See @cite for details.
#let citet(
  /// The keys of the #bibtex entries you want to cite.
  /// -> arguments
  ..keys
) = cite(..keys, form: "t")

/// Typesets a citation with the form `"p"`, e.g. "(Smith et al. 2020)".
/// See @cite for details.
#let citep(
  /// The keys of the #bibtex entries you want to cite.
  /// -> arguments
  ..keys
) = cite(..keys, form: "p")

/// Typesets a citation with the form `"g"`, e.g. "Smith et al.'s (2020)".
/// See @cite for details.
#let citeg(
  /// The keys of the #bibtex entries you want to cite.
  /// -> arguments
  ..keys
) = cite(..keys, form: "g")

/// Typesets a citation with the form `"n"`, e.g. "Smith et al. 2020".
/// See @cite for details.
#let citen(
  /// The keys of the #bibtex entries you want to cite.
  /// -> arguments
  ..keys
) = cite(..keys, form: "n")

/// Typesets a citation with the form `"name"`, e.g. "Smith et al.".
/// See @cite for details.
#let citename(
  /// The keys of the #bibtex entries you want to cite.
  /// -> arguments
  ..keys
) = cite(..keys, form: "name")

/// Typesets a citation with the form `"year"`, e.g. "2020a".
/// See @cite for details.
#let citeyear(
  /// The keys of the #bibtex entries you want to cite.
  /// -> arguments
  ..keys
) = cite(..keys, form: "year")


#let construct-sorting(sorting-string) = {
  let i = 0
  let ret = ()

  if sorting-string == "none" {
    return none
  }

  while i < sorting-string.len() {
    let sort-key = sorting-string.at(i)
    let sorting-function = if sort-key == "y" {
      // year
      let extract-date(reference) = {
        let start = sorting-date(reference)
        if start != none { start.year } else { 0 }
      }

      if i+1 < sorting-string.len() and sorting-string.at(i+1) == "d" {
        reference => -extract-date(reference)
        i += 1
      } else {
        reference => extract-date(reference)
      }
    } else if sort-key == "d" {
      // date
      let extract-date(reference, negate-year) = {
        date-sort-key(reference, reversed: negate-year)
      }

      if i+1 < sorting-string.len() and sorting-string.at(i+1) == "d" {
        reference => extract-date(reference, true)
        i += 1
      } else {
        reference => extract-date(reference, false)
      }
    } else if sort-key == "n" {
      // author name
      reference => reference.derived.sorting.at("name_key", default: reference.entry_key)
    } else if sort-key == "t" {
      // paper title
      reference => {
        let sorttitle = fd(reference, "sorttitle", (:))
        if sorttitle != none {
          return sorttitle.trim()
        }
        let labeltitle = reference.derived.at("labeltitle", default: none)
        if labeltitle != none {
          return labeltitle.value.trim()
        }
        let title = fd(reference, "title", (:))
        if title != none {
          return title.trim()
        }
        reference.entry_key
      }
    } else if sort-key == "v" {
      // volume
      reference => if "volume" in reference.fields { reference.fields.volume } else { "ZZZZZZZZZZ" }
    } else if sort-key == "a" {
      reference => reference.derived.at("label_key", default: "ZZZZZZZZZ")
    } else {
      panic(strfmt("Sorting key {} is not implemented yet.", sort-key))
    }

    i += 1
    ret.push(sorting-function)
  }

  it => ret.map(f => f(it))
}

// Lift a row generator into the same two-pass pipeline as a global generator.
#let per-reference(generator) = (start, references) => {
  let labels = references.enumerate(start: start).map(((index, reference)) => generator(index, reference))
  (labels, start + references.len())
}

#let apply-labels(references, generate, start) = {
  let (labels, next-index) = generate(start, references)
  assert(type(labels) == array and labels.len() == references.len(),
    message: "A global label generator must return one label per reference.")
  assert(type(next-index) == int, message: "A global label generator must return an integer next-index.")
  for (index, label) in labels.enumerate() {
    let (style-data, label-key) = label
    assert(type(style-data) == dictionary, message: "Label style data must be a dictionary.")
    assert(type(label-key) == str, message: "A label key must be a string.")
    references.at(index).insert("style", style-data)
    references.at(index).derived.insert("label_key", label-key)
  }
  (references, next-index)
}

#let label-sort-deduplicate(references, generate, sorting-function, start-index) = {
  // Preliminary labels supply sorting and collision keys. Only the final
  // pass advances the continuation, even if sorting changes the allocation.
  let (bibl-unsorted, _) = apply-labels(references, generate, start-index)

  // Sort and collect label collisions
  let sorted = bibl-unsorted.sorted(key: sorting-function)
  let sorted-labeled = sorted.enumerate().map(pair => (pair.at(1).derived.label_key, pair.at(0)))
  let grouped = collect-deduplicate(sorted-labeled) // dict label key => list(reference-index)

  // Add extradates where needed
  for (lbl-repr, indices) in grouped {
    if indices.len() > 1 {
      let extradate = 0
      for ix in indices {
        sorted.at(ix).derived.insert("extradate", extradate)
        extradate += 1
      }
    }
  }

  apply-labels(sorted, generate, start-index)
}

// order in which parsed name fields are used for "n" sorting
#let namefield-sort-order = ("sortname", "author", "editor", "translator")

// A per-entry override has priority over the bibliography defaults.
// Only name lists qualify for labelname, even though parsed also holds dates.
#let populate-label-source(ref, target, candidates) = {
  let preferred = fd(ref, target + "field", (:))
  if preferred != none { candidates = (preferred,) + candidates }
  for field in candidates {
    let value = if target == "labelname" {
      let names = ref.parsed.at(field, default: none)
      if type(names) == array and names.len() > 0 { names }
    } else {
      fd(ref, field, (:))
    }
    if value != none {
      ref.derived.insert(target, (value: value, source: field))
      break
    }
  }
  ref
}

#let populate-sortstr(ref) = {
  let sorting = ref.derived.sorting
  let by-name-field = sorting.by_name_field
  for fieldname in namefield-sort-order {
    let value = by-name-field.at(fieldname, default: none)
    if value != none {
      sorting.insert("name_key", value)
      break
    }
  }

  if "name_key" not in sorting {
    let labeltitle = ref.derived.at("labeltitle", default: none)
    for fieldname in ("sorttitle", "title", "label", "shorthand") {
      let value = if fieldname == "title" and labeltitle != none {
        labeltitle.value
      } else {
        fd(ref, fieldname, (:))
      }
      if value != none {
        sorting.insert("name_key", value)
        break
      }
    }
  }

  if "name_key" not in sorting {
    sorting.insert("name_key", ref.entry_key)
  }

  ref.derived.insert("sorting", sorting)
  ref
}

#let preprocess-reference(reference, labelname-fields, labeltitle-fields: ("shorttitle", "title", "maintitle"), use-prefix-in-sorting: false) = {
  let ref = parse-reference-names(reference, use-prefix-in-sorting: use-prefix-in-sorting)
  ref = preprocess-reference-dates(ref)
  ref.insert("style", (:))

  ref = populate-label-source(ref, "labelname", labelname-fields)
  ref = populate-label-source(ref, "labeltitle", labeltitle-fields)
  ref = populate-sortstr(ref)

  ref
}


/// Prints the bibliography for the @refsection in which it is contained.
/// This function cannot be used outside of a refsection.
///
/// -> none
#let print-bibliography(
    /// Reference style that will be used to format the entries in this bibliography.
    /// See @sec:custom-styles for an explanation of reference styles.
    ///
    /// If `auto`, it will use the reference style from the surrounding refsection's
    /// style bundle. If the refsection specifies
    /// only `format-citation`, the `format-reference` argument is required.
    /// Otherwise it overrides the bundle's reference
    /// style for this list.
    ///
    /// -> auto | function
    format-reference: auto,

    /// Highlights a reference. The argument is a function that takes
    /// the rendered reference (of type `content`) as the first argument and the underlying
    /// reference dictionary as the second. It returns `content` which may either be
    /// the original rendered reference or some modified version of it. See
    /// @sec:highlighting for usage examples.
    ///
    /// -> function
    highlight: (rendered, reference) => rendered,

    /// A function that defines the order in which references are shown in the bibliography.
    /// This function takes a #link(<sec:reference>)[reference dictionary] as input and returns a value that can be
    /// #link("https://typst.app/docs/reference/foundations/array/#definitions-sorted")[sorted],
    /// e.g. a number, a string, or an array of sortable values.
    ///
    /// Alternatively, you can specify a #biblatex\-style sorting string. The following strings are
    /// supported:
    /// - `n`: author name (lastname firstname)
    /// - `t`: paper title
    /// - `y`: the year in which the paper was published; write `yd` for descending order
    /// - `d`: the date on which the paper was published; write `dd` for descending order
    /// - `v`: volume, if defined
    /// - `a`: `reference.derived.label_key`; for the `alphabetic` style, this amounts to the alphabetic paper key
    ///
    /// For instance, `"nydt"` sorts the references first by author name, then by descending year, then by title.
    ///
    /// See @sec:dates for details on how parsed dates are exposed by Citegeist. If
    /// a field of the publication date (year, month, day) is missing, it is treated
    /// as zero for the purposes of sorting. If the date is a range, both year and date
    /// sorting use the start of the date range, so an open start counts as a missing date.
    ///
    /// If `none` or the string `"none"` is passed as the `sorting` argument, the references
    /// are sorted in the order in which they are cited in the document.
    ///
    /// -> function | str | none
    sorting: none,

    /// If `true`, name prefixes such as `van` and `de` are included in the
    /// built-in name sorting key `n`. If `false`, names are sorted by family
    /// name without the prefix, e.g. `van Gennep` sorts under `Gennep`.
    ///
    /// -> bool
    use-prefix-in-sorting: false,

    /// Determines whether the printed bibliography should contains all references from the loaded bibliographies
    /// (`true`) or only those that were cited in the current refsection (`false`).
    /// -> bool
    show-all: false,

    /// If a bib entry is specified as the parent of another entry through
    /// `crossref` links, it will be included in the bibliography when enough
    /// of its children have been cited -- even if it wasn't cited itself.
    /// This option specifies how many children must be cited. It
    /// corresponds to `mincrossrefs` in #biblatex.
    ///
    /// -> int
    mincrossrefs: 2,

    /// If a bib entry is specified as the parent of another entry through
    /// `xref` links, it will be included in the bibliography when enough
    /// of its children have been cited -- even if it wasn't cited itself.
    /// This option specifies how many children must be cited. It
    /// corresponds to `minxrefs` in #biblatex.
    ///
    /// -> int
    minxrefs: 2,

    /// Filters which references should be included in the printed bibliography. This makes sense only if
    /// `show-all` is `true`, otherwise not all your citations will be resolved to bibliography entries.
    /// The parameter should be a function that takes a #link(<sec:reference>)[reference dictionary] as argument
    /// and returns a boolean value. The printed bibliography will contain exactly those references
    /// for which the function returned `true`.
    /// -> function
    ///
    filter: reference => true,

    /// Horizontal space between a bibliography label and its body
    /// (for styles in which bibliography entries have labels, e.g. _alphabetic_ and _numeric_).
    ///
    /// In styles that do not show labels in the bibliography (such as _authoryear_),
    /// `label-sep` does not add any space.
    ///
    /// -> length
    label-sep: 0.8em,

    /// Width reserved for labels in paged output
    /// (for styles in which bibliography entries have labels, e.g. _alphabetic_ and _numeric_).
    ///
    /// Use `auto` for the widest label. Highlighting may change the width of the labels, e.g.
    /// when highlighted references are set in boldface. In this case, label width is measured
    /// _after_ highlighting to ensure clean alignment.
    ///
    /// In styles that do not show labels in the bibliography (such as _authoryear_),
    /// `label-width` does not add any space.
    ///
    /// -> auto | length
    label-width: auto,

    /// The title that will be typeset above the bibliography in the document.
    /// The string given here will be rendered as a first-level heading without numbering.
    /// Pass `none` to suppress the bibliography title.
    ///
    /// -> str | content | none
    title: "References",

    /// Whether the title of the bibliography should appear in the document's #link("https://typst.app/docs/reference/model/outline/")[outline].
    ///
    /// -> bool
    outlined: true,

    /// #bibtex fields that will be considered when determining the entry's labelname.
    /// The labelname is the field that will be used when generating the labels for
    /// the _authoryear_ and _alphabetic_ citation styles. Labelnames are computed as follows:
    ///
    /// - If the #bibtex entry specified a field with the name `labelnamefield`, then the
    ///   #bibtex field specified under `labelnamefield` is used.
    /// - Otherwise, the first field name in `labelname-fields` that is defined in the
    ///   #bibtex entry is used.
    /// - If none of these fields is defined, the reference has no labelname and
    ///   the citation style may fall back to a label, title, or entry key.
    ///
    /// On success, the parsed name value and source field are stored together in
    /// `reference.derived.labelname` as `(value: ..., source: ...)`.
    ///
    /// -> array
    labelname-fields: (
      "shortauthor",
      "author",
      "shorteditor",
      "editor",
      "translator"
    ),

    /// #bibtex fields that will be considered when determining the entry's
    /// labeltitle. The labeltitle is the title-like fallback used by citation
    /// styles when no labelname is available.
    ///
    /// If the #bibtex entry specified a field with the name `labeltitlefield`,
    /// that field is tried before the fields listed here.
    ///
    /// -> array
    labeltitle-fields: (
      "shorttitle",
      "title",
      "maintitle"
    ),

    /// Continue numbering within the same refsection. By default, each
    /// _numeric_ bibliography starts at 1. Pass `resume-after: 7` to start at
    /// 8, or `resume-after: auto` to continue where the previous list ended.
    ///
    /// -> int | auto
    resume-after: 0,

    /// Prints the bibliography in reverse order. This does not change the
    /// numbering of the references -- e.g. in the numeric style, the first
    /// reference in the order of the `sorting` order is still called "[1]".
    /// However, if `reversed` is set to `true`, the reference [1] will be
    /// the final reference in the bibliography.
    ///
    /// -> bool
    reversed: false
  ) = context {
  let style = current-style-bundle.get()
  let citation = style.citation-style
  let describe = if format-reference == auto { style.reference-style } else { format-reference }

  assert(describe != none,
    message: "Missing reference style. Pass format-reference: format-reference() to print-bibliography " +
      "or use a style bundle instead, e.g. refsection(style: numeric-style()).")

  let start = if resume-after == auto { bibliography-position.get() } else {
    (row: resume-after, number: resume-after)
  }
  let (generate, offset) = if "label-generator" in citation {
    (per-reference(citation.label-generator), start.row)
  } else {
    (citation.global-label-generator, start.number)
  }

  // Combine the local bibliography for this refsection with the global bibliography.
  // In case of duplicate keys, the definition in the local bibliography wins.
  let bib = bibliography.get() + local-bibliography-at-refsection-end()

  // construct sorting function if necessary
  let sorting-function = if type(sorting) == str { construct-sorting(sorting) } else { sorting }
  if sorting-function == none {
    sorting-function = it => 0
  }

  // extract references for the cited keys
  let bibl-unsorted = ()
  let count-references = 0

  if show-all {
    for reference in bib.values() {
      if lower(reference.entry_type) != "xdata" {
        let ref = preprocess-reference(reference, labelname-fields, labeltitle-fields: labeltitle-fields, use-prefix-in-sorting: use-prefix-in-sorting)
        bibl-unsorted.push(ref)
      }
    }
  } else {
    let cited-keys = references-at-refsection-end()
    let selected-keys = expand-parent-references(cited-keys, bib, mincrossrefs: mincrossrefs, minxrefs: minxrefs)
    for key in selected-keys {
      if key in bib { // skip references to labels that are not bib keys
        let bib-entry = bib.at(key)
        if lower(bib-entry.entry_type) != "xdata" {
          bib-entry = preprocess-reference(bib-entry, labelname-fields, labeltitle-fields: labeltitle-fields, use-prefix-in-sorting: use-prefix-in-sorting)
          bibl-unsorted.push(bib-entry)
        }
      }
    }
  }

  bibl-unsorted = bibl-unsorted.filter(filter)
  let (sorted, next-index) = label-sort-deduplicate(bibl-unsorted, generate, sorting-function, offset)
  let n = sorted.len()

  // Apply the advance to the running state. Storing an absolute value from
  // get() here would add a layout dependency for each successive bibliography.
  let advance = next-index - offset
  if resume-after == auto {
    bibliography-position.update(pos => (row: pos.row + n, number: pos.number + advance))
  } else {
    bibliography-position.update((row: start.row + n, number: start.number + advance))
  }

  // Assign row positions once, in sorted order. The same enriched reference
  // is used by both style functions, the highlighter and citation metadata.
  let entries = sorted.enumerate(start: start.row).map(((index, reference)) => {
    let ref = reference
    ref.derived.insert("index", index)
    let key = ref.entry_key
    let meta = (kind: "reference-data", key: key, index: index, reference: ref)
    let marker = (citation.reference-label)(index, ref)
    assert(marker == none or type(marker) in (content, str),
      message: "Reference label for '" + key + "' must be inline content or none.")
    let body = describe(ref)
    assert(type(body) == content or type(body) == str,
      message: "Reference style for '" + key + "' must return inline content instead of a row of cells.")
    (
      ref: ref,
      anchor: [#metadata(meta)#label(refsectionize(key))],
      marker: marker,
      body: [#body],
    )
  })
  if reversed { entries = entries.rev() }

  render-bibliography(entries, title, outlined, highlight, label-sep, label-width)
}

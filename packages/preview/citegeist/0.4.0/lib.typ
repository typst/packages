/// Parses BibTeX into a dictionary keyed by citation key.
/// Each entry includes `parsed_dates` for valid dates and `date_errors`
/// for dates that could not be parsed.
///
/// -> dictionary
#let load-bibliography(
  /// BibTeX source text or bytes.
  /// -> str | bytes
  bibtex-string,
  /// Keep name fields as strings alongside the parsed names.
  /// -> bool
  keep-raw-names: true,
  /// Convert titles to sentence case.
  /// -> bool
  sentence-case-titles: true,
  /// How to handle duplicate keys. Accepts `"error"`, `"keep-first"`, or `"keep-last"`.
  /// -> str
  on-duplicate: "error",
  /// Source label for parse diagnostics.
  /// -> str | none
  source: none,
  /// Use `"report"` to record failures in `date_errors` or `"error"` to abort.
  /// -> str
  on-invalid-date: "report",
) = {
  assert(on-invalid-date in ("report", "error"), message: "on-invalid-date must be \"report\" or \"error\".")
  let p = plugin("citegeist.wasm")
  let raw-names-opt = if keep-raw-names { bytes((1,)) } else { bytes((0,)) }
  let sentence-opt = if sentence-case-titles { bytes((1,)) } else { bytes((0,)) }
  let source-opt = if source == none { bytes(()) } else { bytes(source) }

  // on-duplicate: "error" (0, default) / "keep-first" (1) / "keep-last" (2)
  let dup-opt = bytes((
    if on-duplicate == "keep-first" { 1 }
    else if on-duplicate == "keep-last" { 2 }
    else { 0 },
  ))

  let serialized = p.get_bib_map(bytes(bibtex-string), raw-names-opt, sentence-opt, dup-opt, source-opt)
  let bib-map = cbor(serialized)

  if on-invalid-date == "error" {
    for (key, entry) in bib-map {
      for (field, message) in entry.date_errors {
        panic("invalid date in entry `" + key + "`: field `" + field + "`: " + message)
      }
    }
  }

  bib-map
}

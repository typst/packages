


// Functions for parsing and formatting names.
// The central data structure of this file is a "name-parts dictionary",
// whose keys are the parts of a name (family, given, ...).

#let name-part(name-parts-dict, key) = {
  name-parts-dict.at(key, default: "")
}

#let name-initial(name-parts-dict, key, initials-key: none) = {
  let initials = if initials-key == none { "" } else { name-part(name-parts-dict, initials-key) }
  let value = name-part(name-parts-dict, key)

  if initials != "" {
    initials
  } else if value != "" {
    value.at(0)
  } else {
    ""
  }
}

#let family-name(name-parts-dict) = {
  let prefix = name-part(name-parts-dict, "prefix")
  let family = name-part(name-parts-dict, "family")

  if name-parts-dict.at("use-prefix", default: false) and prefix != "" {
    prefix + " " + family
  } else {
    family
  }
}

#let prefix-labelalpha(name-parts-dict) = {
  let prefix = name-part(name-parts-dict, "prefix")
  let initials = name-part(name-parts-dict, "prefix-initials")

  if not name-parts-dict.at("use-prefix", default: false) or prefix == "" {
    ""
  } else if initials != "" {
    initials
  } else {
    prefix.split(regex("\s+")).map(part => part.at(0)).join("")
  }
}

#let first-characters(value, width) = {
  let chars = value.clusters()
  chars.slice(0, calc.min(width, chars.len())).join("")
}

#let labelalpha-name(name-parts-dict, family-width: none) = {
  let family = name-part(name-parts-dict, "family")
  let family-part = if family-width == none {
    family
  } else {
    first-characters(family, family-width)
  }

  prefix-labelalpha(name-parts-dict) + family-part
}

#let sort-name(name-parts-dict, use-prefix-in-sorting: false) = {
  let prefix = name-part(name-parts-dict, "prefix")
  let family = name-part(name-parts-dict, "family")
  let given = name-part(name-parts-dict, "given")
  let sort-family = if use-prefix-in-sorting and prefix != "" { prefix + " " + family } else { family }

  (sort-family, given).filter(x => x != "").join(",")
}

#let is-andothers-name(name-parts-dict) = {
  name-part(name-parts-dict, "family") == "others" and name-part(name-parts-dict, "given") == "" and name-part(name-parts-dict, "prefix") == "" and name-part(name-parts-dict, "suffix") == ""
}

#let name-format-default = "{given} {prefix} {family} {suffix}"
#let name-format-fields = (
  "given": 1,
  "prefix": 1,
  "family": 1,
  "suffix": 1,
  "given-initials": 1,
  "prefix-initials": 1,
  "g": 1,
  "p": 1,
  "f": 1,
  "s": 1,
)

#let parse-name-format-str(format-str) = {
  let tokens = ()
  let chars = format-str.codepoints()
  let literal = ()
  let i = 0

  while i < chars.len() {
    if chars.at(i) == "{" {
      let j = i + 1
      while j < chars.len() and chars.at(j) != "}" {
        j += 1
      }

      if j < chars.len() {
        let field = chars.slice(i + 1, j).join("")
        if field in name-format-fields {
          // Keep leading text even when the first name part is empty.
          if tokens.len() == 0 and literal.len() > 0 {
            tokens.push(literal.join(""))
            literal = ()
          }
          tokens.push((field: field, prefix: literal.join("")))
          literal = ()
          i = j + 1
          continue
        }
      }
    }

    literal.push(chars.at(i))
    i += 1
  }

  if literal.len() > 0 {
    tokens.push(literal.join(""))
  }

  tokens
}

/// Parses a name-format option (such as `"{given} {family}"`) for repeated use with `format-name`.
///
/// The result is an opaque dictionary. Its contents may change in later versions of #pergamon
/// Pass it unchanged to @format-name
/// for each name in the list.
///
/// For example, to print the family name first:
///
/// ```name-example
/// let parsed-format = parse-name-format("{family}, {given}")
/// format-name(name-parts, "author", parsed-format)
/// ```
///
/// -> dictionary
#let parse-name-format(
  /// A format string, or a dictionary mapping name types such as `"author"`
  /// and `"editor"` to format strings. The special key `"*"` specifies the
  /// fallback for name types without their own entry.
  ///
  /// -> str | dictionary
  format,
) = {
  let parsed = ("*": parse-name-format-str(name-format-default))

  if type(format) == dictionary {
    for (name-type, format-str) in format {
      parsed.insert(name-type, parse-name-format-str(format-str))
    }
  } else {
    parsed.insert("*", parse-name-format-str(format))
  }

  parsed
}


#let render-name-format(format, name-parts-dict) = {
  let buffer = ()
  let emitted-part = false
  for token in format {
    if type(token) == str {
      buffer.push(token)
    } else {
      let value = if token.field == "g" {
        name-initial(name-parts-dict, "given", initials-key: "given-initials")
      } else if token.field == "p" {
        name-initial(name-parts-dict, "prefix", initials-key: "prefix-initials")
      } else if token.field == "f" {
        name-initial(name-parts-dict, "family")
      } else if token.field == "s" {
        name-initial(name-parts-dict, "suffix")
      } else {
        name-parts-dict.at(token.field, default: "")
      }

      if value != "" {
        if emitted-part {
          buffer.push(token.prefix)
        }
        buffer.push(value)
        emitted-part = true
      }
    }
  }

  buffer.join("")
}

// Normalizes Citegeist's parsed name lists into `reference.parsed` and
// precomputes per-field name sorting keys in `reference.derived.sorting`.
#let parse-reference-names(reference, use-prefix-in-sorting: false) = {
  let parsed = (:) + reference.at("parsed", default: (:))
  let derived = (:) + reference.at("derived", default: (:))
  let previous-sorting = derived.at("sorting", default: (:))
  let by-name-field = (:) + previous-sorting.at("by_name_field", default: (:))

  for (field, parsed-names) in reference.at("parsed_names", default: (:)) {
    parsed.insert(field, parsed-names)
    by-name-field.insert(
      field,
      parsed-names.map(it => sort-name(it, use-prefix-in-sorting: use-prefix-in-sorting)).join(" "),
    )
  }

  derived.insert("sorting", previous-sorting + (by_name_field: by-name-field))
  let ret = reference + (parsed: parsed, derived: derived, style: (:))
  ret.remove("parsed_names")
  ret
}

/// Extracts the list of family names from the list of name-part dictionaries.
/// For instance, the `reference.parsed.author` entry of the example in @fig:reference-dict
/// will be mapped to the array `("Bender", "Koller")`.
///
/// Warning: this is a convenience helper for simple family-name extraction and
/// custom show rules. It flattens parsed name dictionaries, so it is not suitable
/// for BibLaTeX-style label construction such as alphabetic citation labels.
///
/// If `parsed-names` is `none`, the function returns `none`.
///
/// -> array | none
#let family-names(parsed-names) = {
  if parsed-names == none {
    none
  } else {
    parsed-names.map(family-name)
  }
}

/// Formats one name using the format for its field, such as `"author"` or `"editor"`.
///
/// Prepare the format once with @parse-name-format and reuse it for each name.
/// In a field formatter, Pergamon has already prepared `options.name-format`,
/// so you can call `format-name(name, field, options.name-format)` directly.
///
/// -> str
#let format-name(
  /// A name-part dictionary
  /// -> dictionary
  name-parts-dict,

  /// The name type whose preparsed format should be selected, such as
  /// `"author"` or `"editor"`.
  /// -> str
  name-type,

  /// The opaque dictionary returned by `parse-name-format`.
  /// -> dictionary
  parsed-format,
) = {
  render-name-format(
    parsed-format.at(name-type, default: parsed-format.at("*")),
    name-parts-dict
  )
}

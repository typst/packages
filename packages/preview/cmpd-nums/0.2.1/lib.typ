#import "@preview/symbolx:1.1.0": symbol, symbolx-rule

// COMPOUND NUMBERING AND LABELS FOR CHEMISTRY DOCUMENTS
//
// Build compound-number dictionaries from a YAML file, turn them into bold
// symbols for use in the text, and replace ##key## placeholders in SVG
// figures.
//
// USE (text labels):
/*
#let CompoundNumbers = yaml("/compound_numbers.yaml").CompoundNumbers
#let (cmpd_bold, flattened, flattened_bold, map, c) = create-compound-dictionaries(CompoundNumbers)
#show: symbolx-rule(map)
#let gp = yaml("/compound_numbers.yaml").GeneralProcedures
*/
//
// The individual dictionary types can also be built independently with
// `bold-dict`, `flattened-dict`, `flattened-bold-dict` and `compound-symbol`.

// ---------------------------------------------------------------------------
// Internal helpers (not part of the public API; underscore-prefixed)
// ---------------------------------------------------------------------------

/// Return `dict` with every label value wrapped in `strong()`.
/// Nested family dictionaries are bolded key by key; Typst dictionaries are
/// mutated in place by `insert()`, and function arguments are passed as
/// copies, so the caller's dictionary is never modified.
#let _bold-labels(dict) = {
  let result = (:)

  for (key, value) in dict {
    if type(value) == dictionary {
      for (subkey, subvalue) in value {
        value.insert(subkey, strong(subvalue))
      }
      result.insert(key, value)
    } else {
      result.insert(key, strong(value))
    }
  }

  result
}

/// Flatten compound families: every sub-label inherits the family's main
/// number. Given `(RAE: (main: "1", Cp: "a,b"))`, returns
/// `(RAE: (main: "1", Cp: "1a,b"))`.
///
/// With plain-string input the inherited labels are strings ("1a,b"); with
/// bold content input they become sequences of bold content
/// (sequence(strong[1], strong[a,b])), because content concatenation
/// replaces string concatenation.
#let _flatten-dict(dict, prefix: none, main-key: "main") = {
  let result = (:)

  for (key, value) in dict {
    if type(value) != dictionary {
      result.insert(key, prefix + value)
      continue
    }
    assert(
      main-key in value,
      message: "Dictionaries without main key are not allowed",
    )

    let main-value = value.at(main-key)
    let new-nested = (:)
    assert(
      type(main-value) != dictionary,
      message: "Main key can't have dictionary value",
    )

    new-nested.insert(main-key, main-value)

    let dict = value
    _ = dict.remove(main-key)
    new-nested += _flatten-dict(
      dict,
      prefix: main-value,
      main-key: main-key,
    )

    result.insert(key, new-nested)
  }

  result
}

/// Validate the shape of a compound dictionary before transforming it:
/// every nested family must carry a main key, and the main value must not
/// be a dictionary. Run before bolding so the dedicated error messages win
/// over opaque `strong()` failures.
#let _validate-input(dict, main-key) = {
  for value in dict.values() {
    if type(value) == dictionary {
      assert(
        main-key in value,
        message: "Dictionaries without main key are not allowed",
      )
      assert(
        type(value.at(main-key)) != dictionary,
        message: "Main key can't have dictionary value",
      )
    }
  }
}

/// Assemble a symbolx `symbol` from a flattened dictionary. Every key
/// becomes a symbol rule: plain keys map to their own label
/// (`("RAE", <label>)`), nested sub-labels to dotted keys
/// (`("RAE.Cp", <label>)`). Multi-character variants are registered in the
/// symbolx private-use area, so the function returns a `(map, symbol)` pair
/// whenever any variant was assigned a private-use codepoint.
#let _symbol-from-dict(dict, main-key: "main") = {
  let args = ()
  if main-key in dict {
    args.push(dict.at(main-key))
    _ = dict.remove(main-key)
  } else {
    args.push(sym.zws)
  }
  for (key, value) in dict {
    if type(value) != dictionary {
      args.push((key, value))
      continue
    }
    for (subkey, subvalue) in value {
      if subkey == main-key {
        args.push((key, subvalue))
        continue
      }
      args.push((key + "." + subkey, subvalue))
    }
  }
  symbol(..args)
}

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/// Return `dict` with every compound/procedure label bolded
/// (`strong()`). Use as the base for the other builders.
///
/// - `dict`: compound dictionary as read from YAML
///   (e.g. `yaml("compound_numbers.yaml").CompoundNumbers`).
/// - Returns: the bolded dictionary (same shape as the input).
#let bold-dict(dict) = _bold-labels(dict)

/// Return the flattened compound dictionary: each sub-label inherits its
/// family's main number (`RAE.Cp` with `main: "1"` becomes `"1a,b"`).
///
/// - `dict`: compound dictionary as read from YAML.
/// - `main-key`: key holding the family number (default `"main"`,
///   matching reshikist's `main-key`).
/// - Returns: the flattened dictionary with plain-string labels, suitable
///   for SVG placeholder replacement with `image-replace-dict-base`.
/// - Errors: a nested family without `main-key` raises the assertion
///   "Dictionaries without main key are not allowed".
#let flattened-dict(dict, main-key: "main") = _flatten-dict(dict, main-key: main-key)

/// Return the flattened dictionary with bold labels. Sub-labels become
/// sequences of bold content (the bold analogue of `flattened-dict`).
///
/// - `dict`: compound dictionary as read from YAML.
/// - `main-key`: key holding the family number (default `"main"`).
/// - Returns: the bold flattened dictionary feeding `compound-symbol`.
#let flattened-bold-dict(dict, main-key: "main") = {
  _validate-input(dict, main-key)
  _flatten-dict(_bold-labels(dict), main-key: main-key)
}

/// Build the package symbol for in-text compound labels.
///
/// - `dict`: compound dictionary as read from YAML.
/// - `main-key`: key holding the family number (default `"main"`).
/// - Returns: a `(map, symbol)` pair — pass `map` to symbolx's
///   `symbolx-rule` (`#show: symbolx-rule(map)`) so the private-use
///   codepoints assigned to multi-character labels render as bold text.
///
/// Access labels with symbol-modifier syntax: `#c.RBpin` (family number),
/// `#c.RBpin.bicy` (sub-label). Dictionary-style access (`c.at(...)`) is
/// not available on symbols.
///
/// The `symbolx-rule` show rule is re-exported by this package, so it can
/// be imported together with the builders and applied as
/// `#show: symbolx-rule(map)`.
#let compound-symbol(dict, main-key: "main") = {
  _validate-input(dict, main-key)
  _symbol-from-dict(_flatten-dict(_bold-labels(dict), main-key: main-key), main-key: main-key)
}

/// Backwards-compatible aggregate: build every dictionary type at once.
/// Defined by calling the individual builders, so there is no duplicated
/// logic.
///
/// - `compound-numbers`: compound dictionary as read from YAML
///   (e.g. `yaml("compound_numbers.yaml").CompoundNumbers`).
/// - `main-key`: key holding the family number (default `"main"`),
///   forwarded to every builder.
/// - Returns: `(cmpd_bold, flattened, flattened_bold, map, c)` — the
///   bolded dictionary, the plain flattened dictionary, the bold flattened
///   dictionary, the symbolx private-use map, and the in-text symbol.
#let create-compound-dictionaries(compound-numbers, main-key: "main") = {
  _validate-input(compound-numbers, main-key)
  let cmpd-bold = bold-dict(compound-numbers)
  let flattened = flattened-dict(compound-numbers, main-key: main-key)
  let flattened-bold = flattened-bold-dict(compound-numbers, main-key: main-key)
  let (map, c) = compound-symbol(compound-numbers, main-key: main-key)

  return (cmpd-bold, flattened, flattened-bold, map, c)
}

/// Replace `##key##` (family/main labels) and `##key.sub##` (sub-labels)
/// placeholders inside an SVG figure with the labels from a compound
/// dictionary, and return the result as an `image`.
///
/// Placeholder syntax matches reshikist's compound-dictionary label
/// replacement, so the same dictionary works for both packages.
///
/// - `file`: the SVG file. Prefer a `path()` created in your document
///   (resolved relative to your document). Plain strings are also accepted
///   by the underlying `read()`, but they resolve relative to the package
///   directory when the package is imported, so they only suit files
///   bundled inside the package (or flat-file imports). Typst resolves
///   strings inside the file where the reading function is *defined*, so
///   to keep using plain strings document-relative, define a one-line
///   wrapper in your document:
///   `#let fig = f => image-replace-dict(path(f))` — the `path()` call
///   then happens at the call site and resolves against your document.
/// - `cmpd-dict`: REQUIRED flattened compound dictionary (see
///   `flattened-dict`); enforced by an assertion. Must hold plain strings,
///   not bold content (the bold variant cannot be passed to `str.replace`).
///   Being a named argument, every option can be configured once up front
///   with `.with()`:
///   `#let labeled-figure = image-replace-dict-base.with(cmpd-dict: flattened,
///   width: 90%)`, then `#labeled-figure(path("figure.svg"))`.
/// - `main-key`: key holding the family number (default `"main"`).
/// - `separator`: placeholder delimiter (default `"##"`).
/// - `..args`: forwarded to `image()` (e.g. `width`, `height`).
#let image-replace-dict-base(file, cmpd-dict: none, main-key: "main", separator: "##", ..args) = {
  assert(
    cmpd-dict != none,
    message: "cmpd-dict is required: pass the plain flattened dictionary (see flattened-dict)",
  )

  let svg = read(file) // accepts path objects (call-site relative) and strings (root relative)

  for (key, value) in cmpd-dict {
    if type(value) == dictionary {
      for (subkey, subvalue) in value {
        if subkey == main-key {
          svg = svg.replace(separator + key + separator, subvalue)
        } else {
          svg = svg.replace(separator + key + "." + subkey + separator, subvalue)
        }
      }
    } else {
      svg = svg.replace(separator + key + separator, value)
    }
  }
  return image(bytes(svg), ..args)
}

/// Minimal one-call setup for a document: load the YAML label file, build
/// every dictionary, and hand back only what the document flow needs.
///
/// Destructure the result and apply the show rule:
///
/// ```typst
/// #let (c, cmpd, image-replace-dict, setup-cmpd-nums) = compound-init(path("compound_numbers.yaml"))
/// #show: setup-cmpd-nums
/// ```
///
/// - `file`: the YAML label file, as a `path()` created in your document
///   (resolved relative to your document). Plain strings resolve relative
///   to the package directory when imported, so prefer `path()`.
/// - `main-key`: key holding the family number (default `"main"`).
/// - `separator`: placeholder delimiter in SVG figures (default `"##"`).
/// - `image-settings`: dictionary forwarded to `image()` via `..args`
///   (any argument of Typst's `image()` function, e.g. `width`, `height`).
/// - Returns: `(c, cmpd, image-replace-dict, setup-cmpd-nums)` —
///   - `c`: the symbol for in-text labels (`#c.RBpin`, `#c.RBpin.bicy`);
///     renders once `setup-cmpd-nums` is applied.
///   - `cmpd`: the plain flattened compound dictionary — the same shape
///     and placeholder syntax reshikist expects, so it can be passed to
///     reshikist as its `cmpd-dict` (e.g. `chem-image.with(cmpd-dict:
///     cmpd)`) to replace `##key##` placeholders in reshikist-rendered
///     figures with the very same labels.
///   - `image-replace-dict`: `image-replace-dict-base` pre-configured with
///     `cmpd` and the options above — call it with just the figure file,
///     e.g. `#image-replace-dict(path("fig.svg"))`.
///   - `setup-cmpd-nums`: the show rule transforming the symbol's
///     private-use codepoints into bold labels; apply with
///     `#show: setup-cmpd-nums`.
#let compound-init(file, main-key: "main", separator: "##", image-settings: ()) = {
  let labels = yaml(file)
  let (cmpd-bold, flattened, flattened-bold, map, c) = create-compound-dictionaries(labels.CompoundNumbers, main-key: main-key)

  let image-replace-dict = image-replace-dict-base.with(
    cmpd-dict: flattened,
    main-key: main-key,
    separator: separator,
    ..image-settings,
  )

  let setup-cmpd-nums = symbolx-rule(map)

  return (c, flattened, image-replace-dict, setup-cmpd-nums)
}

// Paragraph: #c.RBpin another #c.RBpin.bicy one more #c.NHPI_DA and a simple one #c.acetate_CH2CF3
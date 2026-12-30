#let reshiki = plugin("reshikist.wasm")

// -----------------------------------------------------------------------
//  Internal helpers
// -----------------------------------------------------------------------

/// Build the CBOR options dictionary.
#let _opts(background, outline-text, style) = {
  let opts = (:)
  if background == "transparent" {
    opts.background = "transparent"
  } else if type(background) == color {
    let c = background.components()
    opts.background = (color: (
      r: int(c.at(0) / 100% * 255),
      g: int(c.at(1) / 100% * 255),
      b: int(c.at(2) / 100% * 255),
    ))
  } else if background != "canvas" {
    opts.background = background
  }
  if outline-text {
    opts.outline-text = true
  }
  // Style override: string (preset name or inline JSON) or bytes (CDS/JSON)
  if style != none {
    if type(style) == str {
      let presets = ("jacs", "nature", "rsc", "angewandte", "synthesis", "acs1996", "presentation")
      if style in presets {
        opts.style-preset = style
      } else {
        // Treat as inline JSON
        opts.style-json = style
      }
    } else if type(style) == bytes {
      // CDS files start with magic byte 0x56 ('V'); JSON/reshiki-style never does.
      if style.at(0) == 86 {
        opts.style-cds = style
      } else {
        opts.style-json = str(style)
      }
    }
  }
  opts
}

/// Load fonts into the WASM plugin.
///
/// Each entry can be a file path (`str` or `path`) or raw `bytes`.
/// Passing `bytes` is useful on Typst < 0.15.0 when the package is
/// installed, because the sandbox prevents the package from reading
/// project-relative paths. In that case the caller can do
/// `read("font.ttf", encoding: none)` and pass the bytes directly.
#let _load-fonts(fonts) = {
  for font in fonts {
    let data = if type(font) == bytes { font } else { read(font, encoding: none) }
    let _ = reshiki.add_font(data)
  }
}

/// Heuristic to decide whether a string is a file path and infer the
/// format from its extension.
///
/// Returns a tuple `(is-file-path, inferred-format)`.
#let _detect-path(s) = {
  let ext-format = (
    ".rsk": "rsk",
    ".mol": "mol",
    ".cdxml": "cdxml",
    ".smi": "smiles",
    ".sdf": "mol",
    ".rxn": "rxn",
  )
  if s.contains("/") or s.contains("\\") {
    for (ext, fmt) in ext-format {
      if s.ends-with(ext) {
        return (true, fmt)
      }
    }
    return (true, "auto")
  }
  for (ext, fmt) in ext-format {
    if s.ends-with(ext) {
      return (true, fmt)
    }
  }
  (false, "auto")
}

// -----------------------------------------------------------------------
//  Core renderer — files only (no SMILES fallback)
// -----------------------------------------------------------------------

/// Render a chemical drawing from a **file** in any supported format.
///
/// `data` must be one of:
/// - `str`  — a file path. The file is read and the format is inferred
///   from the file extension (`".rsk"`, `".mol"`, `".cdxml"`, `".smi"`,
///   `".sdf"`, `".rxn"`). You can also set `format` explicitly.
/// - `path` — a resolved file path (Typst 0.15.0+, use `path("molecule.rsk")`).
///   Required when passing project-relative paths into an installed package.
/// - `bytes` — raw file contents already loaded with `read(..., encoding: none)`.
///
/// **SMILES strings are not accepted here.** Use `#smiles-image` for inline
/// structure strings.
///
/// Supported formats: `"rsk"`, `"cdxml"`, `"mol"`, `"smiles"`, `"rxn"`,
/// `"rsmi"`. Use `"auto"` to let the plugin infer the format from file
/// content.
///
/// # Parameters
/// - `data`: Input data (`str`, `path` or `bytes`).
/// - `format`: Format name string (`"auto"`, `"rsk"`, `"mol"`, `"cdxml"`,
///   `"smiles"`, `"rxn"`, `"rsmi"`). Default is `"auto"`.
/// - `width`, `height`: Optional sizing constraints (passed to `#image`).
/// - `background`: `"canvas"`, `"transparent"`, or a `color`.
/// - `outline-text`: When `true`, convert text to SVG paths. Default `false`.
/// - `fonts`: Array of font file paths (`str` or `path`) or raw `bytes`
///   to load before rendering.
/// - `style`: Optional drawing style override. Can be:
///   - A preset name: `"jacs"`, `"nature"`, `"rsc"`, `"angewandte"`,
///     `"synthesis"`, `"acs1996"`, `"presentation"`
///   - Inline JSON: `'{ "bond_length_pt": 20, "font_size_pt": 12 }'`
///   - File bytes: `read("custom.reshiki-style")` or `read("custom.cds", encoding: none)`
///   Defaults to `none` (keep the document's original style).
/// - `cmpd-dict`: Optional dictionary for label replacement.
///   For CDXML and RSK source files, occurrences of `##key##` in the
///   source text are replaced before rendering. Defaults to `none`.
/// - `main-key`: Key used for the main label when `cmpd-dict` values are
///   nested dictionaries. Defaults to `"main"`.
/// - `separator`: Delimiter that wraps the keys to search for.
///   Defaults to `"##"`.
///
/// # Returns
/// An `image` element on success; returns `none` on failure.
#let chemistry-image(
  data,
  format: "auto",
  width: auto,
  height: auto,
  background: "canvas",
  outline-text: false,
  fonts: (),
  style: none,
  cmpd-dict: none,
  main-key: "main",
  separator: "##",
) = {
  _load-fonts(fonts)

  let (render-data, render-format) = if type(data) == str {
    // Strings are always treated as file paths (no SMILES fallback).
    let (_, inferred) = _detect-path(data)
    let fmt = if format == "auto" { inferred } else { format }
    (read(data, encoding: none), fmt)
  } else if type(data) == bytes {
    (data, format)
  } else {
    // Typst 0.15.0+ `path` type (or any other value accepted by `read()`).
    // `read()` resolves `path()` values at the call site, allowing an
    // installed package to read project-relative files.
    // We extract the virtual path string from repr() so that we can infer
    // the format from the file extension just like we do for string paths.
    let path-str = repr(data).slice(6, -2)
    let (_, inferred) = _detect-path(path-str)
    let fmt = if format == "auto" { inferred } else { format }
    (read(data, encoding: none), fmt)
  }

  let opts = _opts(background, outline-text, style)
  let format-bytes = bytes(render-format)

  let result = if cmpd-dict != none {
    let replacements = (:)
    for (key, value) in cmpd-dict {
      if type(value) == dictionary {
        for (subkey, subvalue) in value {
          if subkey == main-key {
            replacements += ((separator + key + separator): subvalue)
          } else {
            replacements += ((separator + key + "." + subkey + separator): subvalue)
          }
        }
      } else {
        replacements += ((separator + key + separator): value)
      }
    }
    let labels-cbor = cbor.encode(replacements)
    if opts.len() == 0 {
      reshiki.render_from_format_with_labels(render-data, format-bytes, labels-cbor)
    } else {
      reshiki.render_from_format_with_labels_and_options(render-data, format-bytes, labels-cbor, cbor.encode(opts))
    }
  } else {
    if opts.len() == 0 {
      reshiki.render_from_format(render-data, format-bytes)
    } else {
      reshiki.render_from_format_with_options(render-data, format-bytes, cbor.encode(opts))
    }
  }
  if result.len() == 0 {
    return none
  }

  // Detect WASM error returns (prefix "ERROR: ") and surface them.
  let result-str = str(result)
  if result-str.starts-with("ERROR: ") {
    return text[
      #set text(fill: red)
      #result-str
    ]
  }

  image(result, format: "svg", width: width, height: height)
}

// -----------------------------------------------------------------------
//  String renderers — SMILES / RSMI
// -----------------------------------------------------------------------

/// Render a molecule from a SMILES string.
///
/// This is the dedicated entry point for inline structure strings.
/// It converts the string to bytes and renders it with `format: "smiles"`.
///
/// # Parameters
/// - `data`: A SMILES string (e.g. `"c1ccccc1"`) or raw bytes.
/// - `width`, `height`, `background`, `outline-text`, `fonts`:
///   Forwarded to `chemistry-image`.
#let smiles-image(
  data,
  width: auto,
  height: auto,
  background: "canvas",
  outline-text: false,
  fonts: (),
  ..args
) = {
  let data-bytes = if type(data) == str { bytes(data) } else { data }
  chemistry-image(
    data-bytes,
    format: "smiles",
    width: width,
    height: height,
    background: background,
    outline-text: outline-text,
    fonts: fonts,
    ..args,
  )
}

/// Render a reaction from a reaction SMILES (RSMI) string.
///
/// Dedicated entry point for RSMI input. Converts the string to bytes and
/// renders it with `format: "rsmi"`.
///
/// # Parameters
/// - `data`: An RSMI string (e.g. `"CCO.O=C=O>>CCOC(=O)O"`) or raw bytes.
/// - `width`, `height`, `background`, `outline-text`, `fonts`:
///   Forwarded to `chemistry-image`.
#let rsmi-image(
  data,
  width: auto,
  height: auto,
  background: "canvas",
  outline-text: false,
  fonts: (),
  ..args
) = {
  let data-bytes = if type(data) == str { bytes(data) } else { data }
  chemistry-image(
    data-bytes,
    format: "rsmi",
    width: width,
    height: height,
    background: background,
    outline-text: outline-text,
    fonts: fonts,
    ..args,
  )
}

// -----------------------------------------------------------------------
//  Convenience wrapper — auto-wraps detected string paths
// -----------------------------------------------------------------------

/// Convenience wrapper around `#chemistry-image`.
///
/// When `data` is a string that looks like a file path (contains `/` or `\`,
/// or ends with a known chemical file extension), it is automatically wrapped
/// with `path()` before being passed to `#chemistry-image`. This makes paths
/// resolve in the caller's project context when `lib.typ` is used directly
/// (i.e. copied into your project, not installed as a package).
///
/// # Important caveat — package sandboxing
///
/// This wrapper uses `path()` inside its body. When `chem-image` is defined
/// **inside an installed package** (e.g. `@local/reshikist:0.6.0`), the
/// `path()` call resolves relative to the *package* directory, not your
/// project. This means string file paths will **not** work when using
/// reshikist as an installed package.
///
/// **Recommended workarounds:**
/// 1. Use `chemistry-image` directly with explicit `path()` values:
///    ```typst
///    #chemistry-image(path("molecule.rsk"))
///    ```
/// 2. Define your own wrapper in your document:
///    ```typst
///    #let chem-image(data, ..args) = {
///      let resolved = if type(data) == str {
///        let (is-path, _) = _detect-path(data)
///        if is-path { path(data) } else { data }
///      } else { data }
///      chemistry-image(resolved, ..args)
///    }
///    ```
/// 3. Copy `lib.typ` directly into your project instead of installing it
///    as a package; then the wrapper works transparently.
///
/// # Parameters
/// Same as `chemistry-image`.
#let chem-image(
  data,
  format: "auto",
  width: auto,
  height: auto,
  background: "canvas",
  outline-text: false,
  fonts: (),
  cmpd-dict: none,
  main-key: "main",
  separator: "##",
  ..args
) = {
  let resolved-data = if type(data) == str {
    let (is-path, _) = _detect-path(data)
    if is-path { path(data) } else { data }
  } else { data }

  let resolved-fonts = fonts.map(f =>
    if type(f) == str { path(f) } else { f }
  )

  chemistry-image(
    resolved-data,
    format: format,
    width: width,
    height: height,
    background: background,
    outline-text: outline-text,
    fonts: resolved-fonts,
    cmpd-dict: cmpd-dict,
    main-key: main-key,
    separator: separator,
    ..args,
  )
}

// -----------------------------------------------------------------------
//  Deprecated — kept for backward compatibility
// -----------------------------------------------------------------------

/// Render ReShiki `.rsk` bytes as a Typst image.
///
/// *Deprecated:* Use `#chemistry-image(data, format: "rsk")` or
/// `#chem-image(data, format: "rsk")` instead.
#let rsk-image(data, ..args) = chemistry-image(data, format: "rsk", ..args)

/// Convenience: render with a transparent background.
///
/// *Deprecated:* Use `#chemistry-image(data, format: "rsk", background: "transparent")`
/// or `#chem-image(data, format: "rsk", background: "transparent")` instead.
#let rsk-transparent(data, ..args) = chemistry-image(data, format: "rsk", background: "transparent", ..args)

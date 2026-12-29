#import "src/lib.typ" as _api: *

// The `config()` function returns the exact same public API as exported by "src/lib.typ",
// but as a dictionary with all functions pre-configured (see DESIGN_RATIONALE.md).

#let config(
  // Both styling and (meta)data
  title: none,
  author: none,
  language: "nl",

  // We don't forward arguments used in a single API function. These should
  // be configured as seen in `template/preamble.typ`. See DESIGN_RATIONALE.md.
) = {
  let configured-api = (
    // Ensure the API is always exactly the same as when using the top-level functions by importing all here
    ..dictionary(_api),

    // Override those symbols that need configuration
    style: style.with(
      title: title,
      author: author,
      faculty: "ea",
      language: language,
    ),
    titlepage: titlepage.with(
      title: title,
      author: author,
      faculty: "ea",
    )
  )
  // Since users need to fine-tune the API module/dict themselves, this might be less usefull...
  return configured-api + (subfile: subfile.with(configured-api: configured-api))
}

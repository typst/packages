#import "src/lib.typ" as _api: *

// The `config()` function returns the exact same public API as exported by "src/lib.typ",
// but as a dictionary with all functions pre-configured (see DESIGN_RATIONALE.md).

#let config(
  // Both styling and (meta)data
  title: "Your thesis title",
  author: "Your name",
  faculty: "ea", // just to show something
  secondary-faculty: none,

  // Thesis info (front-page and abstract)
  subtitle: none,
  wordcount: 0,
  student-number: none,
  supervisors: (),
  commissaris: none,
  submitted-for: none,
  academic-year: none,

  // Dissertation options
  /// Capitalize heading references? From 'see chapter 3 and annex A' to 'see Chapter 3 and Annex A'
  /// Remark you can always use `:cap` and `:nocap` modifiers.
  default-capitalize-heading-refs: false,
  reference-unnumbered-subheadings: false,
  language: "nl",
  ..kwargs,
) = {
  let thesis-info = (
    title: title,
    subtitle: subtitle,
    wordcount: wordcount,
    student-number: student-number,
    author: author,
    supervisors: supervisors,
    commissaris: commissaris,
    submitted-for: submitted-for,
    academic-year: academic-year,
  )

  let configured-api = (
    // Ensure the API is always exactly the same as when using the top-level functions by importing all here
    ..dictionary(_api),
    // Override those symbols that need configuration
    style: style.with(
      title: title,
      author: author,
      faculty: faculty,
      secondary-faculty: secondary-faculty,
      default-capitalize-heading-refs: default-capitalize-heading-refs,
      reference-unnumbered-subheadings: reference-unnumbered-subheadings,
      language: language,
      ..kwargs,
    ),
    titlepage: titlepage.with(
      faculty: faculty,
      secondary-faculty: secondary-faculty,
      info: thesis-info,
    ),
    abstract-info: abstract-info.with(info: thesis-info),
    // TODO: maybe even include config() itself? (recursive)
  )

  return configured-api + (subfile: subfile.with(configured-api: configured-api))
}

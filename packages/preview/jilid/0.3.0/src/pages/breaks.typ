#let break-start = <jilid-break-start>
#let break-end = <jilid-break-end>

/// Start a new page for a chapter, a bibliography or an appendix group.
///
/// - cfg: Document options. `chapter.page-break` selects odd pages.
///
/// Return a page break between two markers that `is-blank` reads.
#let opening-break(cfg) = {
  [#metadata(none)#break-start]
  if cfg.chapter.page-break == "odd" {
    pagebreak(weak: true, to: "odd")
  } else { pagebreak(weak: true) }
  [#metadata(none)#break-end]
}

/// Tell whether `opening-break` added this page to reach an odd page.
///
/// - cfg: Document options.
///
/// Return true in context of an added blank page.
#let is-blank(cfg) = {
  if cfg.chapter.page-break != "odd" { return false }
  let page = here().page()
  query(break-start)
    .zip(query(break-end))
    .any(((a, b)) => (
      a.location().page() < page and page < b.location().page()
    ))
}

// The state that the rules, pages and footer read.

// The parts of a document.
// A typo such as `sections.mian` fails.
#let sections = (cover: "cover", front: "front", main: "main", back: "back")
#let section = state("jilid-section", sections.front)
#let appendix-group-start = <jilid-section-back>
#let bibliography-start = <jilid-bibliography-start>

// The text from `set-footer-text`.
// none uses `footer.left`.
#let footer-text = state("jilid-footer-text", none)
#let signature-depth = state("jilid-signature-depth", 0)

#let page-format(cfg, sec) = {
  if (
    sec == sections.main
      or (sec == sections.back and cfg.page-numbers.appendix-count == "body")
  ) {
    "1"
  } else {
    cfg.page-numbers.front-numbering
  }
}

// The page number at `loc` as text, as the footer shows it, such as "iv".
#let page-label(cfg, loc) = numbering(
  page-format(cfg, section.at(loc)),
  counter(page).at(loc).first(),
)

// Citations and bibliography (natbib `round` + `plainnat.bst`).

#import "metrics.typ": *
#import "logos.typ": LaTeX, TeX
#import "page-shrink.typ": nested

/// The CSL style reproducing `plainnat`.
#let plainnat-style = read("plainnat.csl", encoding: none)

/// `\bibhang`: hanging indent of continuation lines (1em of Computer Modern).
#let bib-hang = 11.74983 * tpt
/// Space between entries (`\bibsep` + `\itemsep`).
#let bib-sep = 10 * tpt

/// Label that marks an entry block already given its hanging indent.
#let entry-label = <meliora-rochester-bib-entry>

/// Give a bibliography entry LaTeX's hanging indent and spacing. Typst lays
/// out each entry as a block and fixes any hanging indent at 1.5em, so the
/// style declares none and the indent is added here.
#let hang-entry(entry) = {
  // Heading blocks (sticky) and empty blocks are not entries.
  if entry.at("label", default: none) == entry-label or entry.body == auto or entry.sticky {
    return entry
  }
  [#block(above: bib-sep, below: bib-sep, inset: (left: bib-hang), {
      // Blocks inside the entry (such as a raised letter) stay as they are.
      show block: it => it
      h(-bib-hang)
      entry.body
    })#entry-label]
}

/// Show rule for the bibliography: an unnumbered chapter titled
/// "Bibliography" (or the bibliography's own title), listed in the table of
/// contents.
#let show-bibliography(it) = {
  // Typst prints a title given to the bibliography itself.
  if it.title == none { heading(level: 1, numbering: none, outlined: true)[Bibliography] }
  set par(first-line-indent: 0pt)
  show block: hang-entry
  // BibTeX typesets `\TeX` and `\LaTeX` in .bib fields as logos. The .bib
  // parser turns `\TeX` into the letters "TeX" and keeps `\LaTeX` verbatim.
  show regex("\\\\LaTeX"): LaTeX
  show regex("TeX"): TeX
  // plainnat's name for a doctoral thesis; TeX prints ' as a closing quote.
  show "Doctoral dissertation": "PhD thesis"
  show "'": "’"
  nested(it)
}

/// Color only the author and year of a citation, as hyperref does, leaving
/// parentheses and separators in the text color.
#let show-cite(link-color, parens-in-text-color) = it => {
  if not parens-in-text-color { return text(fill: link-color, it) }
  show regex("[^();,]+"): set text(fill: link-color)
  it
}

# crisp-econ

Working papers and journal submissions in economics, finance and management.
Requires Typst 0.15 or later. The default fonts ship with Typst.

[Typst Universe](https://typst.app/universe/package/crisp-econ/) · [Standalone project](https://github.com/xiyanzhou/crisp-econ/releases/download/v0.2.0/crisp-econ-0.2.0.zip) · [Sample PDF](https://github.com/xiyanzhou/crisp-econ/releases/download/v0.2.0/working-paper.pdf)

![Title page, estimates and references from a paper on retail prices](preview.png)

## Start a paper

```sh
typst init @preview/crisp-econ:0.2.0 my-paper
cd my-paper
typst compile main.typ
```

The standalone project also compiles with `typst compile main.typ`.
Edit `main.typ` and `bibliography.bib`. The example uses simulated data from
`sales.typ`. Remove its import when you replace the table and plot.

For a blank manuscript, start with this file.

```typ
#import "@preview/crisp-econ:0.2.0": econ-paper

#show: econ-paper.with(
  title: [Temporary Price Cuts and the Timing of Purchases],
  authors: ((name: "Mira Chen", affiliation: "Northbridge University"),),
  abstract: [We study how a one-week sale changes purchases in later weeks.],
  keywords: ("Retail demand", "Sales promotions"),
  jel-codes: ("D12", "L81"),
)

= Research design
```

## Prepare a submission

Change `mode` in the template or pass it at compile time. The same source can
produce the anonymous manuscript and its separate author page.

```sh
typst compile --input mode=aer main.typ manuscript.pdf
typst compile --input mode=title-page main.typ title-page.pdf
```

| Mode | Layout |
| --- | --- |
| `working-paper` (default) | Separate cover, 11 pt, 1.2 spacing, navy links |
| [`aer`](https://www.aeaweb.org/journals/aer/submissions) | Anonymous, 11 pt, 1.5 spacing, Roman sections, equation numbers on the left |
| [`management-science`](https://pubsonline.informs.org/page/mnsc/submission-guidelines) | Anonymous, 11 pt, 1.5 spacing, decimal sections |
| [`jf`](https://afajof.org/submissions/) | Named cover, 12 pt, 1.5 spacing, 1.5 in top and bottom margins |
| `title-page` | Cover with authors and notes, no manuscript |

Check the journal's current instructions. AER and JF limit abstracts to 100
words. For JF, supply each author's statement in `disclosures` for the page
after the cover. Replace the example prompts before submitting.

The anonymous modes and `blinded: true` omit author metadata, names,
affiliations, notes, disclosures, date and the working-paper URL. Check your
own text, references, links, figures and appendices for identifying details.

## Formatting

- **Authors.** Use names or records with `name`, `affiliation` (or
  `affiliations`) and `note`. Set `author-format: "vertical"` to stack them.
  Use `title-footnote` for acknowledgments.
- **Cover.** Set `date` to text or `auto` for today. Use `article-url` for
  the current draft. Customize their text with `date-prefix` and
  `article-url-label`. Both appear in working papers only.
- **Layout.** Override `paper`, `margin`, `font`, `font-size`, `line-spacing`
  or `indent` in `econ-paper.with`. The defaults use US Letter and Libertinus
  Serif. Set `link-color: black` for a monochrome draft. Override `cite-color`
  and `url-color` independently, or change `math-font` and `mono-font`.
- **Citations.** Write `@gupta1988` for (Gupta 1988) and
  `#cite(<gupta1988>, form: "prose")` for Gupta (1988). End with
  `#bibliography("bibliography.bib")`. Override `bibliography-style` with a
  built-in style or `path("journal.csl")`.
- **Tables and figures.** `booktabs-table` adds outer rules and a rule below
  `table.header`. Use `top-rule`, `mid-rule`, `cmid-rule` and `bottom-rule`
  for custom rules. Place `table-note` or `figure-note` inside the figure to
  keep the note with it.
- **Theory.** Label `theorem`, `proposition`, `lemma`, `corollary`, `assumption`,
  `definition` and `remark` with `<label>` and cite them with `@label`.
  Use `proof` for proofs and `supplementary-heading` for an appendix.

## License

[MIT for the package and MIT-0 for the starter files](LICENSE). The layout
builds on [Hyoungchul Kim and Wooyong Park's economics template](https://github.com/hchulkim/econ-paper-template)
and [JASA](https://github.com/quarto-journals/jasa).

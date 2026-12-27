# Kestrel Madrid

Make academic slide decks in Typst with a layout based on LaTeX Beamer's Madrid theme. This independent implementation uses Typst functions and markup. The title page counts as frame 1. The linked agenda finds the sections in document order.

```typst
#import "@preview/kestrel-madrid:0.1.0": *
#show: deck.with(title: [A measurement], short: [Timing], font: "Libertinus Serif")
#agenda()
#frame([What did we measure?], section: [Method])[
  #panel[Latency][Count cycles from input to output.]
]
#frame([Timing result], section: [Findings], steps: 2, i => [
  The clock period is 5 ns.
  #uncover(i, 2)[#exampleblock[Example][$ 12 times 5 " ns" = 60 " ns" $]]
])
```

## Start a project

Run `typst init @preview/kestrel-madrid:0.1.0 my-talk` and open the new folder. Compile `main.typ` for a worked example or edit `starter.typ` for your own talk.

## Presentation settings

Use title, subtitle, author, institute, date, short, short-author and short-institute in deck.with. Prefer short footer strings to keep them legible. The default ratio is "4:3" (128 by 96 mm). Choose "16:9" for 160 by 90 mm. Set navigation: false to hide the PDF controls. Set header: true for a section label. The accent color affects the title and frame headings. Logo and watermark accept content. Pass small images with an explicit width.

The example uses Libertinus Serif, which ships with Typst. To match the LaTeX look, install Latin Modern Sans or put its fonts in your project and set font: "Latin Modern Sans". On the command line add `--font-path fonts`. The package defaults to Libertinus Serif.

## Frames and navigation

Use section on the first frame in each topic. Subsection and subsubsection entries appear with `#agenda(subsections: true)`. Use current: 2 to emphasize the second section. Use `#section-page[Method]` instead of declaring that section again. The navigation symbols link to the first page, previous page, first agenda, next page and last page. Without an agenda the middle control returns to the cover.

Use `#panel[Title][Text]`, exampleblock or alertblock. Use `#definition[Text]`, theorem, lemma, corollary or proof for unnumbered statements. Use `#description[Term][Meaning]`, `#split[Left][Right]` or `#cols[A][B][C]`. Pass top: true to a frame for top alignment.

For overlays set steps and give frame a function of the step number. uncover, pause and onslide reserve space until a starting step. only displays on one step without reserving space. visible and invisible reserve space for one-step visibility or hiding. alt selects between two contents on one step. covered grays ordinary text before its starting step. Use alert for red text. A handout keeps the final step of each frame. Use `typst compile --input handout=true main.typ handout.pdf`.

To repeat a frame, bind its body to a variable and pass it to againframe with a title. Split long material manually with `#continuation[Title][First part][Second part]`. Appendix inserts a divider and continues numbering. Pass notes: [Cue] to a frame and call `#speaker-notes()` at the end only for a presenter copy. It appends notes as visible pages.

## Limits

The helpers cover common Beamer patterns. They do not parse TeX, implement arbitrary overlay specifications, automatically split overflowing material or embed private presenter notes. Check dense frames manually. Mathematical glyphs, vertical spacing, table rules and navigation differ from Beamer. Use Typst's figure, bibliography and equation syntax.

MIT with additional permission for the template files as stated in LICENSE.

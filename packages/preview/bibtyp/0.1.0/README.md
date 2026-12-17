# bibtyp

`biblatex` + `biber` for [Typst](https://typst.app): the `biblatex` citation
commands (`textcite`, `parencite`, `citeauthor`, `fullcite`…), with
**separate author counts** for in-text citations and the reference list, and
`biber`'s name handling: BibTeX name parsing ("von" particles, "Jr."
suffixes, `{Braced Corporate Names}`, `and others`), `uniquename`,
`uniquelist`, `useprefix`, `shortauthor`, `crossref`/`xdata` inheritance,
`@string` macros with `#` concatenation, LaTeX escapes and a language-aware
"and".

It works in two ways:

- **With Typst's `#bibliography`**: the citations keep Typst's numbers and any
  CSL style, and bibtyp only writes the author names. Typst alone can't print
  "Smith et al. [1]" in the text and the full author list in the references.
- **With bibtyp's `#print-bibliography`**: bibtyp numbers, sorts and formats
  everything like `biblatex`'s standard styles (`numeric`, `alphabetic`,
  `authoryear`), with `biblatex`'s sorting schemes, filters and `refsection`s.

![Code on the left; on the right, "Krizhevsky et al. [1]" in the text and the full author list in IEEE references](docs/example-native.png)

## Usage

```typst
#import "@preview/bibtyp:0.1.0": *
#show: bibtyp.with(read("references.bib", encoding: none))

#textcite("smith2024") and #parencite("doe2025", supplement: [p. 10]).
@smith2024 works too.

#bibliography("references.bib", style: "ieee")   // Typst's bibliography (CSL)
// or
#print-bibliography()                            // bibtyp's bibliography
```

`read()` must be called in **your** file (it resolves the path relative to the
caller, not the package). Pass the `.bib` as bytes (`encoding: none`): Typst
caches the hash of bytes, so an unchanged `.bib` costs nothing to recompile.

bibtyp turns `@key` into a citation before Typst resolves it, which saves a
full layout pass (about 25% of the compile time of a long document). Refs to
headings, figures, etc. are left alone, and `@key[p. 10]` keeps its supplement.

If `*` brings names that clash with yours, import only what you use:
`#import "@preview/bibtyp:0.1.0": bibtyp, textcite, parencite`.

## Bibliography styles

`#print-bibliography()` prints the entries cited in the current `refsection`,
in the style set with `style:`. The same document in the three styles:

![The same text and references in the numeric, alphabetic and authoryear styles](docs/example-styles.png)

- **`numeric`**: "[1]", runs compressed to "[2–4]"; `supercite` gives a
  superscript number.
- **`alphabetic`**: `biblatex`'s labels: "[Knu84]" (one author), "[KSH12]"
  (two or three), "[Vas+17]" (more, or `and others`), with "a", "b"… for
  repeated labels.
- **`authoryear`**: "Knuth (1984a)", "(LeCun et al. 2015, p. 437)"; repeated
  authors in the list become a dash (`dashed: false` turns it off).

The entries follow `biblatex`'s `standard.bbx` for `article`, `book`,
`inbook`, `incollection`, `inproceedings`, `collection`, `proceedings`,
`thesis` (`phdthesis`, `mastersthesis`), `report` (`techreport`), `manual`,
`misc`, `online`, `unpublished`, `patent`, `booklet` and `periodical`; other
types print as `misc`. DOIs, arXiv eprints and URLs become links. Strings
("In:", "Ed. by", "pp."…) come in English and Spanish, from `english.lbx` and
`spanish.lbx` (so Spanish uses "y col." for "et al."); other languages use the
English ones. With a CSL style, citations keep "et al." in every language, as
CSL does.

| Option or argument | biblatex | |
|---|---|---|
| `sorting:` | `sorting` | `"none"` (citation order), `"nty"`, `"nyt"`, `"ynt"`, `"ydnt"`, `"anyt"`; `auto` uses `nty` in numeric, `anyt` in alphabetic and `nyt` in authoryear, as `biblatex` does. For IEEE-like citation order, use `"none"` |
| `bib-et-al-min: N` | `maxbibnames` = N − 1 | `none`: every name |
| `bib-et-al-use-first: N` | `minbibnames` | 1 |
| `bib-initials: true` | `giveninits` | "D. E. Knuth" instead of "Donald E. Knuth" |
| `print-bibliography(title: [Works])` | `title=` | `auto`: "References", "Referencias"; `none` for no heading |
| `print-bibliography(type: "article")`, `nottype:` | `type=`, `nottype=` | a type or an array of types |
| `print-bibliography(keyword: "ml")`, `notkeyword:` | `keyword=`, `notkeyword=` | from the `keywords` field |
| `#refsection[...]` | `refsection` | its own citations, numbering and bibliography |

Sorting ignores case and accents ("Álvarez" sorts with "Alvarez") and honours
the `sortkey`, `sortname`, `sorttitle` and `sortyear` fields; `shorthand`
replaces the label (in `authoryear`, the year; `parencite` shows it alone) and
`label` replaces the names in `alphabetic` labels. Filtered bibliographies keep the numbers of the whole
`refsection`, like `biblatex` without `defernumbers`.

## Commands

With `smith2024` (four authors) and `doe2025` (two authors) in the `.bib`, in
the numeric style; the forms of `print-bibliography`'s authoryear style are in
brackets:

| Command | biblatex | Renders as |
|---|---|---|
| `#textcite("smith2024")` | `\textcite` | Smith et al. [1] (Smith et al. (2024)) |
| `#textcite("doe2025")` | `\textcite` | Doe and Roe [2] (Doe y Roe [2] in Spanish) |
| `#textcite("smith2024", "doe2025")` | `\textcites` | Smith et al. [1] and Doe and Roe [2] |
| `#Textcite(...)`, `#Citeauthor(...)` | `\Textcite`… | first letter capitalised ("Van Beethoven", with `use-prefix: true`) |
| `#parencite("doe2025")` | `\parencite`, `\cite` | [2] ((Doe and Roe 2025)) |
| `#parencite("smith2024", "doe2025")` | `\parencites`, `\cites` | [1, 2] with `print-bibliography`; [1], [2] with CSL |
| `#parencite("doe2025", prenote: [see], supplement: [p. 10])` | `\parencite[see][p. 10]` | [see 2, p. 10]; with CSL the prenote goes outside: see [2, p. 10] |
| `#footcite(...)` | `\footcite` | the same inside a footnote |
| `#autocite(...)` | `\autocite` | alias of `parencite`, as in the standard styles |
| `#citeauthor("smith2024")` | `\citeauthor` | Smith et al. |
| `#citeyear("smith2024")` | `\citeyear` | 2024 (2024a, with its letter) |
| `#citetitle("smith2024")` | `\citetitle` | `shorttitle` if present, else `title`; quoted for articles, italic for books |
| `#citetitle("smith2024", full: true)` | `\citetitle*` | always `title` |
| `#citeurl("smith2024")` | `\citeurl` | the `url` field as a link |
| `#citefield("smith2024", "journal")` | `\citefield` | any field, as plain text |
| `#fullcite("smith2024")` | `\fullcite` | the full reference-list entry, inline |
| `#footfullcite("smith2024")` | `\footfullcite` | the full entry inside a footnote |
| `#supercite("smith2024")` | `\supercite` | superscript ¹ (keeps the brackets with CSL) |
| `#nocite("smith2024")`, `#nocite("*")` | `\nocite` | nothing; the entries appear in the bibliography |

`textcites`, `Textcites`, `parencites`, `cites` and `footcites` are aliases:
every citation command takes one or more keys, as strings or labels
(`#textcite(<smith2024>)`). `@smith2024` is `#parencite("smith2024")`. With
`print-bibliography`, use these commands or `@key` instead of `#cite`, which
needs Typst's `#bibliography`.

## Options

`#show: bibtyp.with(source, ...)`:

| Option | biblatex | Default |
|---|---|---|
| `style:` | `style` | `"numeric"`; also `"alphabetic"`, `"authoryear"` |
| `et-al-min: N` | `maxcitenames` = N − 1 | 3: from 3 names, "First et al." |
| `et-al-use-first: N` | `mincitenames` | 1: names kept before "et al." |
| `initials: true` | `giveninits` + given-family | "J. Smith" instead of "Smith" in citations |
| `use-prefix: true` | `useprefix` | "van Beethoven" instead of "Beethoven" |
| `unique-name: "init"` / `"full"` | `uniquename=init` / `full` | off; "A. Smith" vs. "Z. Smith" when surnames collide |
| `unique-list: true` | `uniquelist` | off; lengthens truncated lists that would look identical |
| `lang: "es"` | `babel` language | `auto`: follows `text.lang` |
| `multi-delim: ", "` | `\multicitedelim` | `auto`: `textcite` joins several keys like a list ("A, B, and C") |
| `dashed: false` | `dashed` | `true` |

plus the bibliography options above. The conjunction and serial comma follow
`biblatex`'s `.lbx` files (English "Doe, Roe, and Poe", Spanish "Doe, Roe y
Poe") for en, es, pt, fr, de and it.

Labelname follows `biblatex`: `shortauthor`, `author`, `shorteditor`,
`editor`, `translator`. Missing fields are inherited through `xdata` and
`crossref` with `biblatex.def`'s default rules (an `@incollection` takes the
`editor` and `year` of its `@collection`, whose `title` becomes `booktitle`).

### With a CSL style

With `#bibliography`, the number and the reference list come from Typst, so
tell bibtyp the kind of CSL style:

- numeric or alphanumeric CSL (IEEE, Vancouver…): the default
  `style: "numeric"` gives "Smith _et al._ [1]", with an italic "et al." as in
  IEEE.
- author-year CSL (APA, Chicago author-date, Harvard…): `style: "authoryear"`
  gives "Smith et al. (2024)". The year comes from Typst's citation, so it
  keeps the "2024a" suffix, the link and the supplement.

Typst doesn't expose the style passed to `#bibliography`, so bibtyp can't
detect it.

## Limitations

- With a CSL style, Typst's citations don't expose the bare number: the
  prenote goes outside the brackets and `supercite` keeps them.
- `unique-name`/`unique-list` look at the whole `.bib`; `biber` only looks at
  the cited entries, which would need introspection (slow).
- `print-bibliography` covers the standard styles, not the variants
  (`numeric-comp` is the default compression; there is no `verbose` or
  `ibid` tracking) nor date fields beyond year, month and ranges.
- Entry headers must start a line (`@article{key,`), as every exporter writes
  them. Field values may nest braces up to four levels; values concatenated with
  `#` can't nest braces after the first part.
- LaTeX: accents, special letters (`\ss`, `\o`, `\l`…), `\TeX`, `\&`/`\%`/`\_`…
  and TeX dashes/quotes are converted; other commands are dropped, keeping their
  argument (`\emph{Deep}` → "Deep"). Math is left as is.

## Performance

A document with 1020 citations (`textcite`, `parencite` and `@key`) of 68
entries compiles in 0.31 s with Typst's citations alone, 0.47 s with bibtyp
and `#bibliography`, and 0.61 s with bibtyp's `#print-bibliography` (minimums
of interleaved runs). How:

- The `.bib` is scanned once by each complex regex, because Typst clones a
  regex on every call. Each entry builds its fields, decodes its LaTeX and
  parses the names it shows only the first time it is cited (Typst memoises
  closure calls), so uncited entries cost next to nothing.
- The mode (CSL or bibtyp) is decided once per document, so with
  `#bibliography` the citations need no `context`.
- With `print-bibliography`, the labels of a `refsection` are computed once per
  layout pass by memoised functions that don't read the context, and shared by
  every citation and the bibliography.
- `unique-list` uses a trie, `unique-name` dictionaries, and inheritance is
  memoised per (key, field): every step is linear in the size of the `.bib`.

## See also

If you need bibliography styles written in Typst code with filtered reference
sections and don't mind replacing the built-in bibliography, look at
[`pergamon`](https://typst.app/universe/package/pergamon/). For a CSL
processor written in Typst, [`citrus`](https://typst.app/universe/package/citrus/).
For author-year prose sugar over native `cite()`,
[`citesugar`](https://typst.app/universe/package/citesugar/).

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).

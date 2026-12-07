# bibtyp

`biblatex`-style citation commands for [Typst](https://typst.app), with
**separate author counts** for in-text citations vs. the reference list (like
`biblatex`'s `maxcitenames` / `maxbibnames`), and the name handling of
`biblatex`+`biber`: BibTeX name parsing ("von" particles, "Jr." suffixes,
`{Braced Corporate Names}`, `and others`), `uniquename`, `uniquelist`,
`useprefix`, `shortauthor`, `crossref`/`xdata` inheritance, `@string` macros
with `#` concatenation, LaTeX escapes and a language-aware "and".

## Why

Typst ties `#cite(form: "prose")` to the bibliography's author rendering, so
you can't truncate in-text authors ("Smith et al.") while keeping the full list
in the references using CSL alone. This package reads author names from the
`.bib` and renders them itself, leaving the numeric `[n]` and the reference-list
format to `#bibliography`.

## Usage

```typst
#import "@preview/bibtyp:0.1.0": bibtyp
#let (textcite, parencite, citeauthor, citeyear) = bibtyp(read("references.bib", encoding: none))

#textcite(<smith2024>) and #textcite("doe2025")         // labels or string keys
#bibliography("references.bib", style: "ieee")
```

![A numeric example: code on the left, the output with IEEE references on the right](docs/example-numeric.png)

`read()` must be called in **your** file (it resolves the path relative to the
caller, not the package). Pass the `.bib` as bytes (`encoding: none`): Typst
caches the hash of bytes, so when the `.bib` hasn't changed a recompilation
reuses the parsed `.bib` in O(1); a string (plain `read("references.bib")`)
also works, but it is hashed in full, O(N), on every compilation.

### Faster `@key` citations

`@key` creates a `ref`, which Typst resolves through introspection at the cost
of one extra full layout pass. `refs-as-cites` turns refs to `.bib` keys into
`cite` before that happens. The output is identical, and a long document compiles
about 25% faster. Refs to headings, figures, etc. are left untouched, and
`@key[p. 10]` keeps its supplement:

```typst
#import "@preview/bibtyp:0.1.0": refs-as-cites
#show ref: refs-as-cites(read("references.bib", encoding: none))
```

## Commands

With `smith2024` (four authors) and `doe2025` (two authors) in the `.bib`:

| Command | biblatex | Renders as |
|---|---|---|
| `#textcite("smith2024")` | `\textcite` | Smith et al. [1] |
| `#textcite("doe2025")` | `\textcite` | Doe and Roe [2] (Doe y Roe [2] in Spanish) |
| `#Textcite(...)`, `#Citeauthor(...)`, `#Textcites(...)` | `\Textcite`… | first letter capitalised ("Van Beethoven", with `use-prefix: true`) |
| `#textcites("smith2024", "doe2025")` | `\textcites` | Smith et al. [1] and Doe and Roe [2] |
| `#parencite("doe2025")` | `\parencite`, `\cite` | [2] |
| `#parencite("doe2025", supplement: [p. 10])` | `\parencite[p. 10]` | [2, p. 10] |
| `#parencites(...)` / `#cites(...)` | `\parencites`, `\cites` | [1], [2] (Typst groups adjacent cites; runs become [1]-[3]) |
| `#footcites(...)` | `\footcites` | the same inside a footnote |
| `#autocite("doe2025")` | `\autocite` | [2] (alias of `parencite`, as in numeric and author-year styles) |
| `#citeauthor("smith2024")` | `\citeauthor` | Smith et al. |
| `#citeyear("smith2024")` | `\citeyear` | 2024 (from `year`, or from `date`) |
| `#citetitle("smith2024")` | `\citetitle` | `shorttitle` if present, else `title` |
| `#citetitle("smith2024", full: true)` | `\citetitle*` | always `title` |
| `#citeurl("smith2024")` | `\citeurl` | the `url` field as a link |
| `#citefield("smith2024", "journal")` | `\citefield` | any field, as plain text |
| `#fullcite("smith2024")` | `\fullcite` | the full reference-list entry, inline |
| `#footcite("smith2024")` | `\footcite` | [1] inside a footnote |
| `#footfullcite("smith2024")` | `\footfullcite` | the full entry inside a footnote |
| `#supercite("smith2024")` | `\supercite` | [1] as superscript (keeps the CSL brackets) |
| `#nocite("smith2024", "doe2025")`, `#nocite("*")` | `\nocite` | nothing; the entries appear in the bibliography |

`@smith2024` (Typst's own syntax) is equivalent to `#parencite("smith2024")`.

## Options

| Option | biblatex | Default |
|---|---|---|
| `et-al-min: N` | `maxcitenames` = N − 1 | 3: from 3 names, "First et al." |
| `et-al-use-first: N` | `mincitenames` | 1: names kept before "et al." |
| `initials: true` | `giveninits` + given-family | "J. Smith" instead of "Smith" |
| `use-prefix: true` | `useprefix` | "van Beethoven" instead of "Beethoven" |
| `unique-name: "init"` / `"full"` | `uniquename=init` / `full` | off; "A. Smith" vs. "Z. Smith" when surnames collide |
| `unique-list: true` | `uniquelist` | off; lengthens truncated lists that would look identical |
| `lang: "es"` | `babel` language | `auto`: the conjunction follows `text.lang` (en, es, pt, fr, de, it) |
| `multi-delim: ", "` | `\multicitedelim` | `auto`: `textcites` joins like a list ("A, B, and C") |
| `cite-style: "authoryear"` | `citestyle=authoryear` | `"numeric"`: `textcite` gives "Smith _et al._ [1]"; with `"authoryear"`, "Smith et al. (2024)" (upright "et al.", as in APA) |

The conjunction and serial comma follow `biblatex`'s `.lbx` files: English
"Doe, Roe, and Poe", Spanish "Doe, Roe y Poe".

Labelname follows `biblatex`: `shortauthor`, `author`, `shorteditor`,
`editor`, `translator`. Missing fields are inherited through `xdata` and
`crossref` with `biblatex.def`'s default rules (an `@incollection` takes the
`editor` and `year` of its `@collection`, whose `title` becomes `booktitle`).

### Author-year styles

With an author-year CSL style (APA, Chicago author-date, Harvard…), set
`cite-style: "authoryear"` so that `textcite` gives "Smith et al. (2024)"
instead of repeating the names inside the citation. The year comes from
Typst's own citation, so it keeps the "2024a"/"2024b" suffixes, the link to the
reference list and the supplement ("Smith et al. (2024, p. 10)").
Typst doesn't expose the style passed to `#bibliography`, so the package can't
detect it:

```typst
#let (textcite, parencite) = bibtyp(read("references.bib", encoding: none), cite-style: "authoryear")
#bibliography("references.bib", style: "apa")
```

![An author-year example: code on the left, the output with APA references on the right](docs/example-authoryear.png)

## What stays with Typst

Sorting, the reference-list format, `crossref` in the reference list, and
multiple bibliographies are handled by Typst's own `#bibliography` (CSL via
hayagriva). The package only renders text in the citations.

## Limitations

- Typst's citations don't expose the bare number, so there's no prenote inside
  the brackets ("[see 1]"), and `supercite` keeps the brackets.
- `unique-name`/`unique-list` look at the whole `.bib`; `biber` only looks at
  the cited entries, which would need introspection (slow).
- Entry headers must start a line (`@article{key,`), as every exporter writes
  them. Field values may nest braces up to four levels; values concatenated with
  `#` can't nest braces after the first part.
- LaTeX: accents, special letters (`\ss`, `\o`, `\l`…), `\&`/`\%`/`\_`… and
  TeX dashes/quotes are converted; other commands are dropped, keeping their
  argument (`\emph{Deep}` → "Deep"). Math is left as is.

## Performance

The `.bib` is scanned once by each complex regex (entry headers and the fields
citations use), because Typst clones a regex on every call and the clone
rebuilds its automaton: on short strings that costs ~50 µs per call. Each entry
builds its fields, decodes its LaTeX and parses only the names it shows the
first time it is cited (Typst memoises closure calls), so uncited entries cost
next to nothing. On a 2000-entry `.bib` the package is ~1.5× faster than the
previous version; on a small one where every entry is cited, it is a few
milliseconds slower, which is lost in a document's compile time.

Every step is linear in the size of the `.bib` (or of the names it handles),
with O(1) dictionary lookups:

- `unique-list` inserts the truncated name lists into a trie (a flat
  dictionary keyed by parent node + name) that counts how many distinct lists
  pass through each node; a list's shared prefix is its run of nodes with two or
  more, so there is no sorting and no pairwise comparison.
- `unique-name` keeps surname → given names and surname → initials → count in
  dictionaries.
- `@string` macros are read in one regex call; macro lookups go through a
  closure, because Typst hashes a dictionary argument in full on every call.
- Inheritance is memoised per (key, field), so a `crossref`/`xdata` parent is
  resolved once however many entries inherit from it.
- The regex that finds the citation fields has no capture groups: with them,
  the regex engine walks every long value (abstracts, author lists) with its
  slow automaton (1.3 s instead of 0.1 s on an 8.5 MB `.bib`). Name and value
  are split in Typst only for the entries that are cited.
- With the `.bib` as bytes, a recompilation whose `.bib` hasn't changed costs
  the package O(1): it is as fast as a document that only reads the file.
- Typst's memoisation key includes where each argument comes from in the code,
  so two places calling the same function with the same values don't share the
  result. Expensive functions called from several places (the `.bib` parsing,
  per-entry fields, labelname, author rendering) go through a wrapper with a
  single inner call, which is shared: `bibtyp` and `refs-as-cites` now
  parse the `.bib` once instead of twice.
- Splitting the `.bib` into memoised blocks (divide and conquer, so that editing
  the `.bib` only re-reads one block) was measured and rejected: every block pays
  for a fresh copy of the regexes, which made cold compiles about twice as slow
  for a smaller gain on `.bib` edits.

## See also

This package deliberately keeps Typst's native `#bibliography`. If you need
bibliography styles defined in Typst code or filtered reference sections, and
don't mind a larger dependency that replaces the built-in bibliography, look at
[`pergamon`](https://typst.app/universe/package/pergamon/). For author-year
prose sugar over native `cite()`,
[`citesugar`](https://typst.app/universe/package/citesugar/).

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).

# smooth-pandoc

Move from Quarto and Pandoc to Typst without giving up how you cite. The goal
of this package is to make that migration as smooth as it can be: Pandoc's
citation features (prefixes, page numbers, suffixes, several works, suppressed
and in-text authors, `nocite`) added to Typst's own `@key[...]` and `#cite`,
following whatever CSL style your document uses. Needs Typst 0.15.

It covers what Pandoc can express and nothing more. For more control, see the
separate [citeforge](https://github.com/112345brian/citeforge) package, which builds on this one.

```typ no-run
#import "@preview/smooth-pandoc:0.1.0": *
#show: smooth-pandoc
#set bibliography(style: path("apsa.csl"))

@doe99[p. 319-320]                      // (Doe 1999, 319–20)
@doe99[see @, p. 3]                     // (see Doe 1999, 3)
@doe99[-@, p. 3]                        // (1999, 3)
@doe99[p:p. 33] argues ...              // Doe (1999, 33) argues
@doe99[p. 3; also @smith04, chap. 1]    // (Doe 1999, 3; also Smith 2004, chap. 1)

#bibliography(path("refs.bib"))
```

To switch styles, change the one `path(...)`. No citation changes.

## Coming from Quarto

Keep your `.bib` file and your `.csl` file. The YAML header becomes:

| Quarto front matter | Typst |
| --- | --- |
| `bibliography: refs.bib` | `#bibliography(path("refs.bib"))`, where the list should go |
| `csl: apsa.csl` | `#set bibliography(style: path("apsa.csl"))` |
| `nocite: '@*'` | `#set bibliography(full: true)` |
| `suppress-bibliography: true` | `#show bibliography: none` |

In the text, the one change to watch: **a bare `@key` means the opposite.** In
Pandoc it puts the author in your sentence; in Typst it is parenthetical.

| Pandoc | Typst | Prints (APSA) |
| --- | --- | --- |
| `[@doe99]` | `@doe99` | (Doe 1999) |
| `@doe99` | `@doe99[p:]` | Doe (1999) |
| `[@doe99, p. 3]` | `@doe99[p. 3]` | (Doe 1999, 3) |
| `[see @doe99, p. 3]` | `@doe99[see @, p. 3]` | (see Doe 1999, 3) |
| `[-@doe99]` | `@doe99[-@]` | (1999) |
| `@doe99 [p. 3]` | `@doe99[p:p. 3]` | Doe (1999, 3) |

To keep Pandoc's meaning of a bare `@key` instead, set it once:

```typ no-run
#show: smooth-pandoc.with(bare: "in-text")
```

Then `@doe99` prints Doe (1999), and `@doe99[]` is the parenthetical (Doe
1999). `#cite`, and references to figures and headings, are unaffected.

To paste Pandoc citations without rewriting them, wrap them in `#pc[...]` for
bracketed ones and `#pct[...]` for in-text ones. The full list is under
[Syntax](#syntax).

## Give the style as `path(...)`

A package cannot open a file named by a plain string, and cannot read the XML
of Typst's built-in styles. So write

```typ no-run
#set bibliography(style: path("apsa.csl"))     // or
#bibliography(path("refs.bib"), style: path("apsa.csl"))
```

not `style: "apsa.csl"`. `#set cite(style: path(...))` and
`style: read("apsa.csl", encoding: none)` also work.

With a built-in name (`"apa"`, `"ieee"`, or no style at all) prefixes,
suffixes, locators and `nocite` still work, but locators print exactly as
typed, a citation that needs prefixes or suffixes prints each work in its own
brackets with the prefix outside them, and `-@` stops with an error. Download
the `.csl`
file from the [CSL repository](https://github.com/citation-style-language/styles)
instead.

## Install

```typ no-run
#import "@preview/smooth-pandoc:0.1.0": *
#show: smooth-pandoc
```

Until it is listed on Typst Universe, clone this repository to
`{data-dir}/typst/packages/preview/smooth-pandoc/0.1.0`, where `{data-dir}` is
`~/Library/Application Support` on macOS, `~/.local/share` on Linux and
`%APPDATA%` on Windows.

The native syntax needs `#show: smooth-pandoc`; `#pc` and `#pct` work without it,
except that citations inside your own footnotes need it with a note style.
`labels:` adds locator spellings: `#show: smooth-pandoc.with(labels: ("S.": "page"))`.

## Syntax

`#show: smooth-pandoc` turns this on. The key stays where Typst puts it, and the
brackets hold the rest of a Pandoc citation item, with a bare `@` standing for
that key.

| Pandoc | Typst with smooth-pandoc |
| --- | --- |
| `[@a]` | `@a` |
| `[@a, p. 3]` | `@a[p. 3]` |
| `[see @a, p. 3, and passim]` | `@a[see @, p. 3, and passim]` |
| `[-@a, p. 3]` | `@a[-@, p. 3]` |
| `[see @a, p. 3; also @b, chap. 1]` | `@a[see @, p. 3; also @b, chap. 1]` (or `@b[chap. 1]`) |
| `[@a; @b]` | `@a @b` (native) or `@a[; @b]` |
| `@a` | `@a[p:]` |
| `@a [p. 3; also @b]` | `@a[p:p. 3; also @b]` |

`#cite` takes the same text: `#cite(<a>, supplement: [see @, p. 3])`, and
`#cite(<a>, form: "prose", supplement: [p. 3])` is author-in-text.

What changes for citations you already have: a locator in `@a[...]` is now
formatted by the style, so `@a[p. 3]` prints `(Doe 1999, 3)` in APSA and
`(Doe, 1999, p. 3)` in APA. Brackets with no locator, such as
`@a[emphasis added]`, are left to Typst. Figure and section references are not
touched.

**Grouping.** Write citations next to each other: `@a[p. 3] @b[p. 4]` merges as
it always does. A citation that needs `-@`, a prefix, or a non-page label the
style spells out stands alone, so put the works in one set of brackets with `;`.
Inside `#pc[...]`, works written side by side need no `;`.

### Literal Pandoc strings

`#pc` and `#pct` take Pandoc's syntax as written, as markup or a string. Use
them to paste from Markdown, or for keys that `@` cannot hold.

```typ no-run
#pc("[@{https://example.com/bib?x=1}, p. 3]")
#pct("@a [p. 3; also @b]")
#pc[see @a, p. 3; also @b]
```

In strings, `*emphasis*` is not interpreted. `#pc-items(item(<a>, prefix:
[see], locator: 3, label: "page"), <b>)` builds a citation from data.

## Support

Compared with the citation sections of the Pandoc manual, using Pandoc 3.12.1
as the reference.

| Pandoc feature | Status | Notes |
| --- | --- | --- |
| Bracketed citations, several works with `;` | Supported | |
| Prefix and suffix, with formatting | Partial | A group with a prefix keeps the written order and is not collapsed or sorted. A native suffix travels inside the supplement, so numeric styles print it inside the brackets; `#pc` places it outside, as Pandoc does. |
| Locator labels (`chap.`, `pp.`, `§`, …) | Supported | Recognized in English, plus your `labels:`. Printed with the style's own terms and forms. |
| Locator without a label means page | Supported | |
| Locators with different labels in one group | Partial | Each is correct, but the group is not sorted or collapsed (APSA prints the author twice for one author's two works). |
| Braced locator `@a{ii, A}`, `{pp. iv, vi-xi}`, `@a{}` | Supported | |
| Style's page-range format and en dash | Supported | `expanded`, `minimal`, `minimal-two`, `chicago`, `chicago-16`. |
| Suppress author `-@a` | Supported | Drops only the author names, including their fallbacks. The year stays: `(2004, 319–20)` in APSA. |
| Author-in-text, with locator and further works | Supported | Numeric styles print the name and number (`Doe [1]`); Pandoc prints only the number. |
| Keys with punctuation, `@{...}`, URL keys | Supported | URL keys need the string form. |
| Author-date, numeric and note styles | Supported | Tested with APSA, APA, IEEE, Nature and Chicago notes. |
| Note styles make their own footnotes | Supported | |
| Citations inside your footnotes | Supported | Parenthesized as in Pandoc. Needs `#show: smooth-pandoc`. |
| `notes-after-punctuation` (move the note or superscript past `.`) | Not possible | A citation cannot see or move the text after it. Type it after the period. |
| `reset-citation-positions` | Not possible | Typst keeps one sequence of positions for the document. |
| `nocite` | Supported | `#nocite[@a @b]` |
| `nocite: @*` | Supported, natively | `#set bibliography(full: true)` |
| `suppress-bibliography` | Supported, natively | `#show bibliography: none` |
| Bibliography placement and title | Supported, natively | Put `#bibliography` where you want it; `title:`. |
| `link-citations`, `link-bibliography` | Native | Typst's own linking; `#show` rules control it. |
| Choosing a CSL style | Supported | With `path(...)`; see above. Dependent styles need their parent file. |
| `lang` / localized terms | Partial | Terms follow Typst's `text.lang`; locator *input* is English plus `labels:`. |
| Bibliography formats | Partial, Typst's limit | BibLaTeX and Hayagriva YAML. No CSL JSON, CSL YAML or RIS. |
| `citation-abbreviations` | Not possible | Typst has no input for abbreviation lists. |
| Pandoc's exact spelling `[see @a]` in markup | Not possible | Typst parses markup before show rules run. Write `@a[see @]`, or `#pc[see @a]`. |

## How it works

A `show cite` rule reads the brackets of `@key[...]`. Typst does the citation
formatting. When a citation needs something Typst's
`cite` cannot express, the package reads your CSL file, derives a variant of
its citation layout, and passes it to `cite(style: ...)`:

- a locator label: the style's `<label variable="locator">` becomes that term,
  and its tests on `locator` are decided in advance;
- `-@`: name lists that can print the author are removed;
- prefix or suffix: the works are cited one by one and the style's brackets and
  delimiter are added around them.

The bibliography and sort keys are left alone, so numbering and year suffixes
stay consistent. No WASM and no second citation processor.

## Known limits

- In a note style, an author-in-text citation (`@a[p:]`) that is a work's first
  gets the short note, not the full one.
- Declare your own `show cite:` rules *before* `#show: smooth-pandoc`. Declared
  after it, they can apply twice in styles that print "p.".
- Don't put `#nocite` directly against a citation; Typst would group the two.
- `; see @fig` after a page number is read as another work. Write the cross-
  reference without the semicolon.
- A reference straight after a page number, as in `p. 3 @fig`, is also read as
  another work. Put words before it: `p. 3, see @fig`.
- Where Typst's CSL engine differs from Pandoc's, Typst's output wins. Seen in
  testing: Chicago notes prints `“Flies”.` where Pandoc prints `“Flies.”`, and
  in author-in-text position IEEE lists every author.
- In a style that prints `p.`, every citation under `#show: smooth-pandoc` uses a
  page variant of it so that groups keep their labels. In a native group mixing
  `p.` and `pp.`, the first work decides which is printed; `;` inside one set of
  brackets gets each right.
- Derived styles cost compile time. With APSA, 450 citations took about 1 s;
  with the much larger Chicago notes file, about 6 s (native: 0.2 s).
- Only the first `bibliography` in a document is consulted for the style.

## Prior art

Checked on Typst Universe: [citesugar](https://typst.app/universe/package/citesugar/)
(short forms and possessives, and the inspiration for the `p:` prefix syntax
here; can stay loaded alongside this package),
[citrus](https://typst.app/universe/package/citrus/) (a separate CSL processor
in Typst with its own citation and bibliography functions; no prefix, suffix or
suppress-author calls found in its public API),
[pergamon](https://typst.app/universe/package/pergamon/) (biblatex-like, not
CSL) and [alexandria](https://typst.app/universe/package/alexandria/)
(multiple bibliographies).

## Tests

```bash
sh tests/run.sh
```

Compiles each case and compares the `pdftotext` output with `tests/expected/`.
After an intended change, run `sh tests/run.sh --update` and read the diff.

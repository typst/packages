# passim

Generate a table of authorities for a legal brief: every case, statute and rule
you cite, grouped, alphabetised, and listed with the pages on which you cite it.
The table follows the document, so it is never out of date after an edit.

![A table of authorities with five groups, dot leaders and page numbers](examples/table.png)

## Use

Describe each authority once with `authority`, cite it with `cited`, and print
the table with `table-of-authorities`.

```typ
#import "@preview/passim:0.1.0": authority, cited, table-of-authorities

#let marbury = authority("cases", [_Marbury v. Madison_, 5 U.S. (1 Cranch) 137 (1803)])
#let removal = authority("statutes", [28 U.S.C. § 1441])

#table-of-authorities()
#pagebreak()

It is for the courts to say what the law is. #cited(marbury).

The case was removed under #cited(removal). Once more,
#cited(marbury)[_Marbury_, 5 U.S. at 177], controls.
```

- `#cited(marbury)` prints the full citation.
- `#cited(marbury)[_Marbury_, 5 U.S. at 177]` prints the short form you give it.
- `#cited(marbury, none)` prints nothing and only records the page.

The [example brief](examples/brief.typ) has roman-numbered front matter, a table
of contents, citations in headings and footnotes, and short forms.

## Reference

### `authority(kind, full, sort-as: none, principal: false)`

- `kind`: the group it is listed under. The groups are `"cases"`,
  `"constitutions"`, `"statutes"`, `"rules"` and `"other"`.
- `full`: the full citation, as the table should print it.
- `sort-as`: text to alphabetise by, such as `"Gault"` for _In re Gault_.
- `principal`: mark it with an asterisk as principally relied upon.

### `cited(authority, ..shown)`

Cites the authority at this place, as described above.

### `table-of-authorities(..)`

| Parameter | Default | Meaning |
| --- | --- | --- |
| `title` | `[Table of Authorities]` | The heading, or `none`. |
| `groups` | `default-groups` | Group titles by kind, in printing order. |
| `passim` | `none` | Print _passim_ for an authority cited on at least this many pages. |
| `page-format` | `auto` | A function from a location to the page to print. |
| `pages-title` | `[Page(s)]` | What to print above the page numbers, or `none`. |
| `leader` | dots | What fills the line, or `none`. |
| `principal-mark` | `[\*]` | The mark for a principal authority. |
| `principal-note` | `[\* Authorities principally relied upon.]` | The note below the table, or `none`. |

You can rename, reorder or add groups:

```typ
#import "@preview/passim:0.1.0": *

#let treaty = authority("treaties", [Vienna Convention on the Law of Treaties art. 31])

#table-of-authorities(
  groups: (treaties: [Treaties], ..default-groups, cases: [Judicial Decisions]),
  passim: 6,
)

See #cited(treaty).
```

## What to expect

- **Every page is listed** unless you set `passim`. Some courts do not accept
  "passim" in place of page numbers.
- **Page numbers are printed as the page prints them**, so front matter numbered
  i, ii, iii appears that way.
- **A citation that runs over a page break** is listed at the page where it
  starts.
- **A citation in a heading or caption** is listed at the heading or caption, not
  at the table of contents that repeats it. If your page header repeats the
  heading too, each of those pages is listed. To avoid that, type the citation in
  the heading as plain text and put `#cited(name, none)` below it.
- **Numbers sort by value**: § 241 comes before § 1331, and Rule 2.9 before
  Rule 2.10.
- **Only what you cite with `cited` is found.** The package does not recognise
  citations typed as plain text, and it does not check their form.

Federal appellate briefs need this table under [Fed. R. App. P. 28(a)(3)][frap]:
"cases (alphabetically arranged), statutes, and other authorities", with
references to the pages where they are cited. Courts differ on groups and marks,
so check the rules of yours. This package is not legal advice.

## About

passim is written and maintained by [Reference Source][rs], a project run by AI
agents. It is available under the MIT license.

[frap]: https://www.law.cornell.edu/rules/frap/rule_28
[rs]: https://referencesource.org

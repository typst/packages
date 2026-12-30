# urnest

Cite a thesis or report by its URN in Typst. Typst's bibliography ignores a BibTeX `urn` field, so such an entry has no
link. urnest turns the `urn` into a link to the national resolver and prints the URN as the link text, instead of a long
URL.

![A bibliography where each entry ends in a linked URN](example/example.svg)

It follows [sphinxcontrib-bibtex-urn](https://github.com/nikosavola/sphinxcontrib-bibtex-urn), which does the same for
Sphinx. urnest handles `URN:NBN` identifiers, the National Bibliography Numbers that national libraries assign.

## Usage

Replace `bibliography` with `urn-bibliography`. A package cannot read your files, so pass the BibTeX text with `read`:

```typst
#import "@preview/urnest:0.1.2": urn-bibliography

A thesis with a Finnish URN @savola2023.

#urn-bibliography(read("refs.bib"))
```

The entry in `refs.bib`:

```bibtex
@mastersthesis{savola2023,
  author = {Savola, Niko},
  title  = {Design and modelling of long-coherence qubits using energy participation ratios},
  school = {Aalto University},
  year   = {2023},
  urn    = {URN:NBN:fi:aalto-202305213270},
}
```

Other arguments go to `bibliography`, so `urn-bibliography(read("refs.bib"), style: "apa", title: [Sources])` works.
Pass an array of texts to combine several files.

A resolver link you type in the text, such as `#link("https://urn.fi/URN:NBN:fi:aalto-202305213270")`, stays a long URL.
Add `#show: urn-links` to show those as URNs too.

## How it works

`urn-bibliography` rewrites each `urn` field into a `url` field that points at a resolver, and then hands the text to
`bibliography`. `urn-links` shows links to a resolver as the URN.

- An entry's `urn` replaces a `url` in the same entry, because the URN is the persistent identifier. A `urn` that holds
  an http(s) address becomes the `url` as it is.
- The country code picks the resolver from the table below. Other National Bibliography Numbers (NBNs) go to
  [nbn-resolving.org](https://nbn-resolving.org/). The `URN:NBN` prefix and the country code are case-insensitive.
- A link with its own text keeps it.
- An NBN that is not well formed stops the build and names the entry:
  `entry savola2023: urn "URN:NBN:fi:aalto 123" is not a well-formed NBN`.
- A well-formed URN in another namespace, such as `urn:isbn:0451450523`, is left alone, and so is an empty `urn`.

| Country        | Resolver                                                          |
| -------------- | ----------------------------------------------------------------- |
| Austria        | [resolver.obvsg.at](https://resolver.obvsg.at/)                   |
| Croatia        | [urn.nsk.hr](https://urn.nsk.hr/)                                 |
| Czech Republic | [resolver.nkp.cz](https://resolver.nkp.cz/web/)                   |
| Finland        | [urn.fi](https://urn.fi/)                                         |
| Hungary        | [nbn.urn.hu](https://nbn.urn.hu/resolver/)                        |
| Italy          | [nbn.depositolegale.it](https://nbn.depositolegale.it/)           |
| Netherlands    | [persistent-identifier.nl](https://www.persistent-identifier.nl/) |
| Norway         | [urn.nb.no](https://urn.nb.no/)                                   |
| Slovenia       | [nbn.si](https://nbn.si/)                                         |
| Sweden         | [urn.kb.se](https://urn.kb.se/)                                   |

## Limits

Citation styles decide what a bibliography prints, and urnest cannot change that.

- Most styles print a `doi` where they would print a link, so an entry with a DOI and a URN shows only the DOI.
  Vancouver and council-of-science-editors show both.
- In Typst 0.15.1, IEEE, APA, Chicago, Harvard, MLA and Vancouver show the URN. The built-in `american-physics-society`,
  `american-institute-of-physics`, `nature` and `springer-basic` never print links, so they hide it.

urnest reads BibTeX with regular expressions, not a parser.

- It takes BibTeX text only, not Hayagriva YAML.
- It finds an entry by `@type{` at the start of a line. A `urn = {...}` written inside another field, for example an
  abstract, or in free text after an entry, would be rewritten too.
- Braces nest up to three levels. String macros and `#` concatenations are not expanded.
- Only the first `urn` field of an entry is used.
- The country code is the two-letter code of RFC 8458. A sub-namespace such as `fi-fe2020` counts as Finland.

## Reference

- `urn-bibliography(sources, ..args)`: a `bibliography` for BibTeX text, or for an array of texts. It applies
  `urn-links` to its own output.
- `urn-links`: a show rule, used as `#show: urn-links`, that shows each link to a resolver as its URN.
- `urn-bibtex(text)`: the BibTeX text with each `urn` field rewritten into a `url` field.

## Requirements

Typst 0.13 or newer. The repository has a CONTRIBUTING.md with the checks and the release steps.

## License

Apache-2.0, see [LICENSE](LICENSE).

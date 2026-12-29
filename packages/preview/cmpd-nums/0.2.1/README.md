# cmpd-nums

Number compounds and label figures in chemistry papers. Build bold compound
numbers and sub-labels for your text, and replace `##key##` placeholders in
SVG figures with the same YAML-driven dictionary. The placeholder syntax and
parameter names match [reshikist](https://typst.app/universe/package/reshikist)'s
compound-dictionary label replacement, so one dictionary drives both packages.

## Recommended minimal example

The whole workflow in one file — `compound-init` configuration, labels woven
into running text (`#lorem(n)` supplies filler; its argument is the word
count), a captioned figure wrapper, and section/subsection usage. Labels
enter in ascending numeric order of their `main` number. Full runnable
version: `examples/example-recommended.typ`.

```typst
#import "@preview/cmpd-nums:0.2.1": *

// c: symbols for labels in the text; cmpd: the plain flattened compound
// dictionary — feed it to reshikist as its cmpd-dict (e.g.
// chem-image.with(cmpd-dict: cmpd)) to replace the same ##key##
// placeholders in reshikist-rendered figures; image-replace-dict:
// pre-configured figure replacement; setup-cmpd-nums: the show rule.
#let (c, cmpd, image-replace-dict, setup-cmpd-nums) = compound-init(
  path("compound_numbers.yaml"),
  image-settings: (
    width: 90%, // forwarded to image() via ..args
  ),
)
#show: setup-cmpd-nums

= Recommended implementation

#lorem(20) Compound #c.RAE reacted with #c.RBpin under #c.RBcat catalysis;
the bicy variant #c.RBpin.bicy behaved analogously, and the radical
#c.Rad.Cp added across the alkene after workup with #c.B2cat2 proved
routine. #lorem(20)

#figure(
  image-replace-dict(path("figure.svg")),
  caption: [Reaction scheme: substrate #c.RAE and reagent #c.RBpin under
    #c.B2cat2 give product #c.RAE.bicy.],
)

#lorem(20) Recycling the mother liquor of #c.RAE gave a second crop of
#c.RAE.bicy, and unreacted #c.RBpin was recovered by filtration. The
boryl #c.boryl served as the stoichiometric partner and #c.IP as the
initiator; with catalyst #c.catBNPhth the sequence closed cleanly.
#lorem(20)

= Results and discussion

#lorem(20) The phthalimide #c.PhthNH behaved as a competent mediator
throughout the campaign. #lorem(20)

== Scope and limitations

#lorem(20) Substrates bearing #c.catBBOH2 tolerated the conditions,
whereas #c.cat.H2 variants did not; #c.B2cat2 remained recoverable in
both cases. #lorem(20)
```

## Authors

Created by Abraham Mendoza at the Institute of Molecular Science (ICMol),
University of Valencia (Spain).

## Features

- **One-call setup** — `compound-init` loads your YAML and returns the text
  symbol (`c`), the flattened dictionary (`cmpd`, ready to hand to
  reshikist as its `cmpd-dict`), a pre-configured figure-replacement
  function, and the show rule: two lines from YAML file to a fully
  labelled document.
- **Bold compound labels in text** — compound families and sub-labels become
  symbols backed by [symbolx](https://typst.app/universe/package/symbolx);
  apply the returned show rule once and write `#c.RBpin`,
  `#c.RBpin.bicy`.
- **Two label representations** — the same labels come back as symbols
  (`c`, preferred for text: inherited labels as single tokens) and as bold
  formatted content (`cmpd-bold`, maximum compatibility: renders anywhere
  with nothing configured).
- **Independent dictionary builders** — `bold-dict`, `flattened-dict`,
  `flattened-bold-dict`, and `compound-symbol` each build one dictionary
  type straight from your YAML; the `create-compound-dictionaries` aggregate
  is defined in terms of them.
- **Figure label replacement** — `image-replace-dict-base` swaps `##key##` (main
  labels) and `##key.sub##` (sub-labels) in an SVG and returns it as an
  `image`. Configure it once up front with `.with()`; accepts `path()`
  objects and strings.
- **Single source of truth** — compound numbers, general procedures, and any
  other label list can live in the same YAML file.
- **reshikist-compatible** — the same dictionary and placeholder syntax work
  with reshikist's `cmpd-dict` option; `compound-init` returns exactly that
  dictionary as `cmpd`.

## Quick start

```typst
#import "@preview/cmpd-nums:0.2.1": *

#let (c, cmpd, image-replace-dict, setup-cmpd-nums) = compound-init(path("compound_numbers.yaml"))
#show: setup-cmpd-nums

Compound #c.RBpin, its bicy variant #c.RBpin.bicy, reagent #c.B2cat2.

#image-replace-dict(path("figure.svg"))
```

Optional `compound-init` arguments: `main-key` (the family-number key in
the YAML, default `"main"`), `separator` (placeholder delimiter in SVG
figures, default `"##"`), and `image-settings` (a dictionary forwarded to
Typst's `image()` via `..args`, e.g. `(width: 90%)`). It returns the text
symbol `c`, the plain flattened dictionary `cmpd` (pass it to reshikist as
its `cmpd-dict` to label reshikist-rendered figures with the same labels),
the pre-configured `image-replace-dict`, and the show rule
`setup-cmpd-nums`. Reach for the individual builders below when you need
more exposure.

The YAML file maps each compound family to a `main` number and sub-labels:

```yaml
CompoundNumbers:
  RAE:
    main: "1"
    Cp: "a,b"
    bicy: "k"
  RBpin:
    main: "2"
    Cp: "a,b"
    bicy: "k"
  B2cat2: "5"
```

## Building dictionaries independently

Each builder takes the YAML dictionary directly:

```typst
#import "@preview/cmpd-nums:0.2.1": bold-dict, flattened-dict, flattened-bold-dict, compound-symbol

#let CompoundNumbers = yaml("compound_numbers.yaml").CompoundNumbers

// every label bolded
#let bold = bold-dict(CompoundNumbers)

// sub-labels inherit the family number ("1a,b", "1k", etc.); plain
// strings, ready for figure replacement
#let flat = flattened-dict(CompoundNumbers)

// bold analogue of the flattened dictionary (feeds the symbol)
#let flat-bold = flattened-bold-dict(CompoundNumbers)

// the (map, symbol) pair for in-text labels
#let (map, c) = compound-symbol(CompoundNumbers)
```

## Symbols vs formatted content: which representation to use

The aggregate returns the same labels in two forms. Knowing the difference
tells you which dictionary reaches which destination.

### `c` — symbols (preferred for text)

`c` is a symbol whose variants are private-use codepoints mapped to the
bold labels. Family number and sub-labels stay glued together: an inherited
label is one expression, `#c.RBpin.bicy`, rendering "2k".

```typst
#import "@preview/cmpd-nums:0.2.1": create-compound-dictionaries, symbolx-rule

#let CompoundNumbers = yaml("compound_numbers.yaml").CompoundNumbers
#let (cmpd-bold, flattened, flattened-bold, map, c) = create-compound-dictionaries(CompoundNumbers)
#show: symbolx-rule(map)

Compound #c.RBpin, its bicy variant #c.RBpin.bicy, catalyst #c.B2cat2.
```

Advantages:

- **Single-token inherited labels** — `#c.RBpin.bicy` keeps the family
  number and sub-label together; nothing can separate a label from its
  family, and chained access (`c.Family.sub`) reads like the chemistry.
- **Compact, consistent source** — every label renders through the same
  mechanism, so typography never drifts between compounds.

Trade-offs:

- The document must apply `#show: symbolx-rule(map)` once; without the show
  rule the codepoints render as private-use tofu.
- Labels are symbol values, not strings or content: they cannot be fed to
  string manipulation or dropped into contexts expecting plain content.

### `cmpd-bold` — formatted content (maximum compatibility)

`cmpd-bold` is the input dictionary with every value wrapped in
`strong()`: ordinary bold markup that renders **anywhere with nothing
configured** — useful where the symbol rule does not reach (inside certain
functions, fields, or embedded contexts), or whenever you need proof that
the labels are just text.

```typst no-run
// family members stay separate pieces: main is "2", bicy is "k"
#cmpd-bold.RBpin.main

// compose an inherited label by hand:
#cmpd-bold.RBpin.main#cmpd-bold.RBpin.bicy
```

Trade-off: an inherited label must be composed manually from its pieces;
there is no single-expression equivalent of `#c.RBpin.bicy`.

### Where each representation belongs

| Destination | Use | Why |
| --- | --- | --- |
| Labels in running text | `c` (symbol) | single-token inherited labels |
| Slots expecting plain content, outside the show rule | `cmpd-bold` | renders with nothing configured |
| SVG placeholder replacement | `flattened` | plain strings (next section) |

## Replacing labels in an SVG figure

Placeholder replacement runs on the SVG **string**, so the dictionary must
hold plain strings: pass the plain `flattened` dictionary. The bold variant
(`flattened-bold`) holds content, which `str.replace` rejects:

```typst no-run
#repr(flattened.RBpin.bicy)
// "2k" — a string: accepted by image-replace-dict-base

#repr(flattened-bold.RBpin.bicy)
// sequence(strong(body: [2]), strong(body: [k])) — content: rejected
```

If you used `compound-init`, you already have the configured function
(`image-replace-dict`) — call it with just the figure file. For custom
setups, configure `image-replace-dict-base` **once** with `.with()` — every
option bound up front at the start of the document; afterwards only the
figure file varies per call:

```typst
#import "@preview/cmpd-nums:0.2.1": create-compound-dictionaries, image-replace-dict-base

#let CompoundNumbers = yaml("compound_numbers.yaml").CompoundNumbers
#let (cmpd-bold, flattened, flattened-bold, map, c) = create-compound-dictionaries(CompoundNumbers)

#let labeled-figure = image-replace-dict-base.with(
  cmpd-dict: flattened, // required: the plain flattened dictionary
  main-key: "main",     // key holding the family number
  separator: "##",      // placeholder delimiter
  width: 90%,           // forwarded to image() via ..args
)

// RAE -> "1",  RBpin -> "2",  RAE.bicy -> "2k"
#labeled-figure(path("figure.svg"))
```

Pass a `path()` created in your document so the file resolves relative to
your document. Plain strings are also accepted, but they resolve relative
to the package directory when the package is imported — they only suit
files bundled inside the package. Typst resolves strings inside the file
where the reading function is *defined*, so a package cannot reinterpret
them relative to your document. To keep writing plain strings, define a
one-line wrapper in your document — `path()` is then evaluated at the
call site and resolves against your document:

```typst no-run
#let fig = f => image-replace-dict(path(f))

#fig("images/mechanism.svg")   // plain string, document-relative
```

## Usage reference

### `compound-init(file, main-key: "main", separator: "##", image-settings: ())`

The recommended entry point: load the YAML label file and build everything
internally, returning only what the document flow needs:

- `c` — the symbol for in-text labels (`#c.RBpin`, `#c.RBpin.bicy`);
  renders once `setup-cmpd-nums` is applied.
- `cmpd` — the plain flattened compound dictionary; pass it to reshikist
  as its `cmpd-dict` (e.g. `chem-image.with(cmpd-dict: cmpd)`) so
  reshikist-rendered figures carry the same labels.
- `image-replace-dict` — `image-replace-dict-base` pre-configured with
  `cmpd` and the options above; call it with just the figure file, e.g.
  `#image-replace-dict(path("fig.svg"))`.
- `setup-cmpd-nums` — the show rule transforming the symbol's private-use
  codepoints into bold labels; apply with `#show: setup-cmpd-nums`.

Pass `file` as a `path()` created in your document (plain strings would
resolve relative to the package directory).

### `create-compound-dictionaries(compound-numbers, main-key: "main")`

Builds every dictionary type at once and returns
`(cmpd_bold, flattened, flattened_bold, map, c)`. Defined by calling the
individual builders; kept for backwards compatibility. `main-key` is
forwarded to every builder.

### `bold-dict(dict)`

Returns `dict` with every label value wrapped in `strong()`.

### `flattened-dict(dict, main-key: "main")`

Returns the dictionary with sub-labels inheriting the family's main number
(`RAE.Cp` with `main: "1"` becomes `"1a,b"`). Labels are plain strings —
the form `image-replace-dict-base` requires. A nested family without `main-key`
raises an assertion.

### `flattened-bold-dict(dict, main-key: "main")`

The bold analogue of `flattened-dict`; feeds `compound-symbol`.

### `compound-symbol(dict, main-key: "main")`

Returns the `(map, symbol)` pair. Access labels with symbol-modifier syntax:
`#c.RBpin` (family number), `#c.RBpin.bicy` (sub-label). Dictionary-style
access such as `c.at("RAE")` is not available on symbols. Pass `map` to
`symbolx-rule` so multi-character labels render as bold text.

### `image-replace-dict-base(file, cmpd-dict: none, main-key: "main", separator: "##", ..args)`

Replaces placeholders in an SVG file and returns an `image`. `cmpd-dict`
must be supplied — an assertion enforces it — and must be the plain
flattened dictionary (bold content cannot be passed to string replacement).
Because every option is a named argument, the whole configuration can be
bound once via `.with()` at the start of the document, leaving only the
file per call:

```typst
#import "@preview/cmpd-nums:0.2.1": create-compound-dictionaries, image-replace-dict-base
#let (cmpd-bold, flattened, flattened-bold, map, c) = create-compound-dictionaries(yaml("compound_numbers.yaml").CompoundNumbers)
#let labeled-figure = image-replace-dict-base.with(cmpd-dict: flattened, width: 90%)
#labeled-figure(path("figure.svg"))
```

`..args` is forwarded to `image()` (e.g. `width`, `height`).

## One YAML, one source of truth

Other label lists — such as `GeneralProcedures` — can be defined in the same
YAML file and used wherever a dictionary is accepted, if desired:

```yaml
GeneralProcedures:
  RBcat: "A"
  methylene_cBu: "B"
```

Flat lists like this are valid input for `image-replace-dict-base` and for
reshikist's `cmpd-dict`, so a single file can drive compound numbers,
procedure letters, and figure labels across your documents.

## Notes and constraints

- **Rendering**: the package re-exports `symbolx-rule`; import it together
  with the builders and apply `#show: symbolx-rule(map)`. Without the show
  rule, labels render as private-use tofu.
- **Figure replacement**: pass the plain `flattened-dict` as `cmpd-dict`;
  the bold variant holds content, which `str.replace` rejects.
- **File paths**: use `path("figure.svg")` from your document; plain
  strings passed to an imported package resolve relative to the package
  directory (Typst sandboxing), not your document.
- **Families need a `main` key**: every nested compound must carry one
  (default key `"main"`, configurable via `main-key`).
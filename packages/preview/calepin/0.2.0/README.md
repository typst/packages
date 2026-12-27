# Calepin

**Documentation, installation, and tutorials: <https://vincentarelbundock.github.io/calepin>**

Calepin turns standard Typst documents into computational notebooks and static websites. Write prose, executable code chunks, and inline computations in a single `.typ` file; figures, tables, and numbers are computed at render time instead of pasted in by hand. Calepin supports Python, R, Julia, and shell code, along with diagram tools such as Mermaid, Graphviz, TikZ, and D2. It renders single documents to PDF or HTML, and builds entire websites, from a simple blog to a multi-section documentation site with themes, layouts, and navigation.

## Running code needs the Calepin application

No Typst package can run Python, R, or any other program. The `calepin` command-line application runs the code and saves the results:

```sh
calepin compile paper.typ
```

This package lets the *same document* compile with plain `typst`, for example in the web app or on the computer of a co-author who does not have Calepin.

## Minimal example

````typst
#import "@preview/calepin:0.2.0" as calepin
#show: calepin.document

= My analysis

```python
x = 21
print(x * 2)
```
````

## Show the results without Calepin

Save the results next to the document:

```sh
calepin export paper.typ
```

Then name the file in the document:

```typst no-run
#show: calepin.document.with(results: path("paper.ipynb"))
```

`typst compile paper.typ` now shows the same figures, tables and numbers, in PDF and in HTML. Calepin's theme is not applied, so code and output look plainer, unless the document sets their style itself.

Plain Typst hides all saved outputs if you change executable code, its language, execution options or store inputs in the document. Adding, removing or reordering chunks also hides all outputs. Reading a stored value stops compilation because the value may be outdated. Run `calepin compile paper.typ` and `calepin export paper.typ --force` to refresh the notebook.

To read a stored value, write `#context calepin.store.get("name")`. To set one, write `#calepin.store.set_("name", 1)`. Plain Typst does not accept `calepin.store.set`, because `set` is a keyword.

Without `results`, code chunks appear as listings, references to their figures still resolve, and a notice explains that nothing was run. To hide this notice and those about outdated results:

```typst
#import "@preview/calepin:0.2.0" as calepin

#calepin.setup(fallback-warning: false)
```

## Reading saved results

The `notebook` module works under plain `typst` too. It displays the code and outputs saved in a Jupyter notebook, including one written by `calepin export`, and never runs any code:

```typst no-run
#import "@preview/calepin:0.2.0" as calepin

#let book = calepin.notebook.open(path("analysis.ipynb"))
#calepin.notebook.code(book, 0)
#calepin.notebook.output(book, 0)
```

See the [module reference](https://github.com/vincentarelbundock/calepin/blob/1e5fba772eb6b2c01040cc43d71c0852f2458300/calepin/src/assets/typst-runtime/reader/README.md).

## Versioning

This package tracks Calepin's public Typst API (`document`, `setup`, `chunk`, `inline`, `results`, `store`, `pages`, `elements`, `notebook`), not the CLI release cadence. New versions are published only when that API surface changes.

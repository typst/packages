# Brand v0.0.1

Apply the same identity, typography, and page layout across proposals, invoices, and reports. Brand provides reusable letterheads, covers, cards, and typed tables. You supply the document content and can define a schema to validate structured inputs before rendering.

Requires Typst 0.15.0 or later. Brand has no Typst package dependencies.

## Start with a brand kit

```typst
#import "@preview/brand:0.0.1": make-brand

#let kit = make-brand(
  identity: (name: "Northstar Studio"),
  tokens: (
    colors: (primary: rgb("#145e70")),
    fonts: (body: ("Libertinus Serif",), heading: ("Libertinus Serif",)),
  ),
)
#show: kit.document.with(meta: (title: "Project brief", page_numbers: true))

#(kit.letterhead)(title: "Project brief", reference: "PRJ-001")
#(kit.card)(title: "Scope")[Refresh the customer onboarding guide.]
```

Use `corporate`, `editorial`, or `minimal` to choose a preset. The presets use DejaVu by default. The example uses Libertinus Serif, which ships with the Typst CLI. Set `locale: "es"` for the Spanish catalog. Call a function stored in the kit with `(kit.method)(...)`.

To use your own logo, pass `identity: (name: "Northstar Studio", logo_asset: "logo")` and `assets: (logo: (path: path("logo.png"), mime_type: "image/png"))` to `make-brand`. Construct `path("logo.png")` in your document so Brand can resolve it in your project.

## Validate a document's data

```typst
#import "@preview/brand:0.0.1": define-template, make-brand, render-document

#let receipt = define-template(
  id: "demo/receipt",
  version: "0.0.1",
  schema: (kind: "object", fields: (
    reference: (kind: "string", required: true, nonempty: true),
    total: (kind: "money", required: true),
  )),
  render: (kit, data, ctx) => [
    #(kit.letterhead)(title: "Receipt", reference: data.reference)
    #(kit.summary)(rows: (), total: (label: "Total", value: (kit.money)(data.total)))
  ],
)
#let kit = make-brand(
  identity: (name: "Northstar Studio"),
  tokens: (fonts: (body: ("Libertinus Serif",), heading: ("Libertinus Serif",))),
)
#show: render-document.with(
  template: receipt,
  brand: kit,
  data: (reference: "REC-001", total: (amount: "1499.00", currency: "USD")),
  meta: (title: "Receipt"),
)
```

Brand applies declared defaults, validates the resulting data, and calls the renderer. Money values use decimal strings and a currency code. Brand formats amounts you supply.

## Documentation

- [Public API](docs/api.md) covers kits, bound components, and formatting helpers.
- [Data schemas and JSON](docs/schema.md) covers the `brand.render/1` envelope, including project-local paths.
- [PDF manual](docs/manual.pdf) covers document composition and includes component examples.

## Development workspace

From the workspace root, run `just ci brand` for the native examples, metadata, and entry point checks. Run `just manual brand` to render the manual and `just build brand preview` followed by `just verify brand --to preview` to check the packaged import.

Brand is distributed under the MIT License.

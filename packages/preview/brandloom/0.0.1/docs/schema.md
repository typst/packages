# Data schemas and `brand.render/1`

Brandloom validates a chosen trusted template schema. It never infers a template from data, evaluates strings as Typst, or accepts an import path from JSON.

## Generic schema descriptors

Each descriptor has `kind`, optionally `required`, `nullable`, `default`, `nonempty`, and kind-specific `fields`/`items`/`allow_unknown`. Kinds: object, array, string, integer, number, boolean, money, date, percent, asset.

Objects are closed by default. `fields` maps literal property names to descriptors; arrays have one `items` descriptor. `allow_unknown: true` is a deliberate native schema exception. `nonempty` applies to strings/arrays/objects. Missing required fields fail; optional omitted fields stay omitted; declared defaults are validated at definition and applied only when missing; null needs `nullable: true`. A required field cannot also declare a default. Zero and false are values, not missing fields.

Money is exactly `{ "amount": "1499.00", "currency": "USD" }`. Amounts have two decimal digits, no grouping/exponent/leading zeros, and no negative zero. Supported codes: USD/MXN/EUR/GBP/CAD. Floats are rejected, regardless of how convincingly they print. Grouping is added with string operations; no rounding or binary arithmetic occurs.

Dates are real Gregorian `YYYY-MM-DD` values; percentages are exact expressed percentage strings (`"16"` means 16%, `"0.16"` means 0.16%). An asset value is a logical ASCII ID, resolved against the manifest. Nonfinancial numbers may be finite native numeric values. This release does not define fiscal schemas or validation of real-world business amounts.

## Complete envelope

All five top-level fields are required; unknown generic fields fail:

```json
{
  "schema": "brand.render/1",
  "brand": {
    "id": "northstar", "version": "0.0.1", "preset": "corporate",
    "identity": { "name": "Northstar Studio" },
    "tokens": { "colors": { "primary": "#145e70" } }
  },
  "document": {
    "id": "brochure-001", "template_id": "marketing/brochure",
    "template_version": "0.0.1", "title": "Product brochure", "locale": "en",
    "created_at": "2026-10-10T22:00:00Z",
    "generated_by": { "kind": "system", "id": "example-producer" },
    "page_numbers": true, "watermark": null
  },
  "data": {
    "title": "Industrial Controller", "sku": "CTRL-001",
    "specifications": [{ "label": "Power", "value": "24 V DC" }],
    "price": { "amount": "1499.00", "currency": "USD" }
  },
  "assets": {}
}
```

Document requires id/template_id/template_version/title/locale/created_at/generated_by/page_numbers/watermark explicitly. Locale is en/es, provenance kind user/system with nonempty id, and created_at is valid UTC `YYYY-MM-DDTHH:MM:SSZ`. Optional native metadata fields from the API may also be serialized. The brand id/version identify consumer configuration; Brandloom does not resolve them through a hidden registry. Template ID/version must match the host-imported descriptor exactly.

`assets` maps logical IDs to closed `{path, mime_type}` entries, with root-relative `/assets/…` paths and PNG/JPEG/WebP MIME types. URLs, traversal, backslashes, NULs, empty/dot segments and arbitrary absolute paths are rejected. Missing IDs fail before the recipe runs. Missing files fail in the compiler when actually rendered. Unused manifest entries are not eagerly loaded by Typst.

The host is responsible for staging and authorizing the image files. Native code can supply a Typst `path` value for an asset after the JSON strings have been validated.

## Load a job from your project

Define the trusted template in your project. Pass a path from the calling file and resolve the validated asset paths there as well.

```typst
#import "@preview/brandloom:0.0.1": load-render, render-job
#import "brochure.typ": brochure

#let job = load-render(path: path("render.json"))
#let assets = (:)
#for (id, asset) in job.assets {
  assets.insert(id, (..asset, path: path(asset.path)))
}
#show: render-job.with((..job, assets: assets), template: brochure)
```

For an older payload, read JSON in your entry point and adapt it to the schema for your chosen template. Use `render-document` with the resulting data and kit.

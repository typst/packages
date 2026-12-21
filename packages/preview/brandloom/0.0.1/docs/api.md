# Brandloom 0.0.1 public API

Import `@preview/brandloom:0.0.1`. Brandloom has no Typst package dependencies. A kit is an immutable value that captures its validated configuration. Call its function fields with `(kit.method)(...)`.

| Export | Contract |
| --- | --- |
| `make-brand(preset: "corporate", identity: (:), tokens: (:), locale: "en", assets: (:), catalog: (:))` | Resolve defaults → preset → overrides, then bind components |
| `inspect-brand(kit)` | Pure identity/tokens/locale; no closure serialization |
| `define-template(id:, version:, schema:, render:, validate: none)` | Required descriptor values are validated; root schema is object |
| `render-document(template:, data:, brand:, meta: (:), options: (:), body)` | Normalized data → optional hook → render → document wrapper |
| `provided(data, parts)` | Test whether a dictionary path exists, including keys whose value is `none`. |
| `walk(data, parts, path: "data", required: true)` | Read a dictionary path. Pass `required: false` to return `none` when a key is missing. |
| `resolve-catalog(locale, extra: (:))` | Resolve the English or Spanish catalog with a validated pair of extension catalogs. |
| `brand-from-json(brand, locale: "en", assets: (:))` | Strict JSON token conversion into the same native kit |
| `load-render(path: "/render.json")` | Read and validate the envelope. Pass `path("render.json")` from the consumer project to load its file. |
| `render-job(job, template:, body)` | Require fixed descriptor ID/revision match, then run it |
| `load-input()` | Require string `sys.inputs.data_file`, read JSON; no fallback |
| `format-money`, `format-date`, `format-percent` | Exact display helpers, also bound as kit methods |
| `raw-card`, `raw-badge`, `raw-metric`, `raw-data-table`, `raw-media` | Explicit advanced primitives; native styling arguments |

Required named arguments use `none` defaults internally because Typst does not accept a bare `id:` in a function definition. Omitting a required value raises a validation diagnostic.

## Bound methods

| Method | Inputs / behavior |
| --- | --- |
| `document(meta:, header: auto, footer: auto, body)` | Top-level metadata, typography, margins, optional watermark/counts |
| `page(paper: auto, header: auto, footer: auto, body)` | Scoped page settings; author uses explicit page breaks; no reset |
| `page-numbers()` | Contextual continuous count using the kit's locale/font |
| `heading(body, level: 1)` | Semantic native heading; levels 1–3 |
| `section(id:, title:, level: 1, body)` | Semantic heading/label; document-wide duplicate IDs fail |
| `body(body)`, `fine-print(body)` | Captured typography; normal native paragraph composition |
| `space(multiplier: 1)` | Density-resolved base spacing multiplied by a nonnegative factor |
| `card(body, title: none, intent: "neutral", breakable: true)` | Breakable in-flow container; intent foreground/background/border |
| `badge(body, intent: "neutral")`, `metric(label, value, intent: "neutral")` | Short atomic display; amounts are already supplied/ formatted |
| `facts(items, columns: 4)` | Ordered `{label, value}` items; literal/content values |
| `note(body, title: none, intent: "neutral")` | Readable fine-print content in a card |
| `data-table(columns:, rows:, empty: "omit", empty-text: none)` | Typed record rows, semantic repeating header, striping/alignment |
| `summary(rows:, total: none)` | Ordered literal label/value rows and a supplied emphasized total |
| `party(person, title: none)`, `party-grid(parties)` | Generic name/lines/email/phone; no fiscal rules |
| `contact(person)`, `signature(person, date: none)` | Person with optional role/contact/photo; supplied literal date |
| `letterhead(title:, subtitle:, reference:, date:)` | Requires nonempty identity name; optional contained logo |
| `cover(title:, subtitle:, date:, contact:)` | Generic cover content; suppress footer via `page(footer: none)` |
| `media(asset-id, width: 100%, height: auto, fit: auto, caption: none, required: true)` | Approved local asset; absent optional ID omits media |
| `hero(asset-id, title:, subtitle:, height: 180pt, required: true)` | Cropped image then safe in-flow title/address |
| `masthead(title:, subtitle:, value:)` | Heading/subtitle and optional literal value |
| `money(value)`, `date(value)`, `percent(value)`, `t(key)` | Exact money, locale-bound date, expressed percent, strict catalog lookup |

Pass a Typst `path` value in an asset entry to use an image from your project. For example, `assets: (logo: (path: path("logo.png"), mime_type: "image/png"))` can supply `identity.logo_asset: "logo"`. String paths use the module's root. See [Data schemas and JSON](schema.md) for loading and resolving assets from a JSON envelope.

Intents: neutral, success, warning, danger, info. Templates provide meaningful words/symbols independent of color. Components respect available parent width; unusually wide content needs deliberate columns or paper settings.

## Identity, tokens, and catalogs

Identity accepts name/tagline strings, optional `logo_asset` (absent/null means omit), contact strings for email/phone/website, and ordered `address_lines`. Native plain documents may omit a name; letterheads require it. Serialized brands require a nonempty name plus id/version/preset.

Token families and exact leaves are in `src/theme/tokens.typ`. Unknown leaves fail. Arrays replace whole font lists. Colors are native colors, dimensions are nonnegative absolute lengths, font lists are nonempty, and type sizes/spacing base are positive. Papers are `a4`, `us-letter`, `a5`; a margin is an absolute length or all four sides and must leave positive space. Density is compact/comfortable/spacious. JSON uses `#RRGGBB` and `{value, unit}` dimensions (pt/mm/cm). Null does not request a default.

An overridden primary color supplies the default table header background. Explicit table colors stay in effect. Configure intent colors separately. Corporate uses DejaVu Sans. Minimal and editorial use DejaVu Serif for body text and DejaVu Sans for headings. Supply those fonts in your Typst environment or choose your own font families through `tokens.fonts`.

Shared catalog contains page/of/yes/no/no_media/empty/date/contact. Native `catalog` extensions require both en/es dictionaries with identical key sets and string values. Unknown locale/key fails. Domain labels remain in the example consumer's catalog.

## Metadata and slots

Native metadata allows title, author, subject, keywords, paper, page_numbers (default false), watermark (default null), and the envelope provenance fields. `subject` maps to Typst's document `description`; an explicit created_at maps to its metadata date, otherwise the date is none. No clock fallback is used.

Headers/footers accept `auto` (kit defaults), `none`, or trusted native content/text. The runner exposes those slots as `options`. Native page zones do not reset metadata or counters. Do not nest document wrappers; compose sections/pages inside one wrapper. Very long chrome may require custom slots or larger margins.

## Typed tables

Columns are ordered records with path (nonempty array of literal keys), label (text/content), kind (text/number/money/date/percent/boolean), optional native width/alignment, required (default true), and optional trusted `render(value, row)`. Callbacks are native code, never JSON.

A required missing/null cell fails. `required: false` permits an omitted/null blank cell. A number is finite and nonfinancial. Text refuses dictionaries. Empty policy omit returns no table, message needs explicit text, error rejects no rows. `raw-data-table` uses cell-array rows and refuses wrong widths/nested dictionaries/arrays.

## Diagnostics

Failures carry stable `BRAND_* at path: message` strings for schema/token/value/asset/template/locale problems. The runner does not swallow compiler errors. A declared file that does not exist produces Typst's native `file not found` diagnostic. Request hosts are responsible for authentication, template authorization, download policy, byte limits, symlink containment and output/error transport.

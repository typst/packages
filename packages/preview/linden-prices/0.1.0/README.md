# Linden Prices · DASTA Price List Compare

Compare two EUR price lists by item code and produce a purchasing report in English or German. A supplier can reorder the rows without changing the result. Leading zeros are part of the code.

[English walkthrough](https://www.dasta-gmbh.de/en/insights/price-list-compare/) · [Deutsche Anleitung](https://www.dasta-gmbh.de/wissen/preislisten-vergleichen/)

## Start with the sample

For the GitHub release, download and extract the [v0.1.0 source archive](https://github.com/DASTA-GmbH/price-list-compare/archive/refs/tags/v0.1.0.zip). Open a terminal in its root and run these commands with Typst 0.15 or later.

```sh
typst compile --root . local.typ report.pdf
typst compile --root . --input lang=de local.typ bericht.pdf
```

The archive reads the two files in `template/` through a local import. The [English PDF](https://github.com/DASTA-GmbH/price-list-compare/blob/v0.1.0/examples/compare-en.pdf) and [German PDF](https://github.com/DASTA-GmbH/price-list-compare/blob/v0.1.0/examples/compare-de.pdf) use the same eight sample items. To run the integration checks from the GitHub archive, use `python3 tests/check.py` with Python 3.10 or later and Typst on your path.

With a copy installed in the Typst package path or once available on Typst Universe, start a new project with these commands.

```sh
typst init @preview/linden-prices:0.1.0 my-prices
cd my-prices
typst compile main.typ
```

Replace the two CSV files and recompile. To use German labels and decimal commas in the report, change `lang: "en"` to `lang: "de"` in `main.typ`. Replace the sample reference K-42 with your own identifier. The pricing unit stays as supplied.

## CSV contract

Use UTF-8, comma separators and this exact header in both files. Include at least one data row in each. Quote fields containing a comma.

```csv
sku,item,unit,price_eur
0012,Filter A,1,12.50
0301,LED 24 V,10,8.00
```

- `sku` is a unique, case-sensitive text identifier. Codes 0012 and 12 are different. Whitespace at field boundaries is trimmed.
- `item` is the display name. If it changes, both names appear. Check that the code still represents the same product.
- `unit` is the price basis, for example 10 for ten pieces. The two labels must match exactly for the same code. No unit conversions are performed.
- `price_eur` is the nonnegative price for that unit in EUR, with up to eight digits before the decimal point and at most two after it. Use a dot, no thousands separators and no currency symbol. Supply the same tax basis and discount terms in both files.

Empty fields, duplicate codes, changed units and malformed prices stop the comparison. Use short, single-line labels. Inspect the PDF for unusually long fields or unsupported glyphs. Export only approved columns and rows. The report contains the supplied names, item codes and prices. The package does not read spreadsheets or send data to a service.

## In another document

```typ
#import "@preview/linden-prices:0.1.0": price-report
#let header = ("sku", "item", "unit", "price_eur")
#price-report(
  (header, ("0012", "Filter A", "1", "12.50")),
  (header, ("0012", "Filter A", "1", "13.50")),
  lang: "en",
  reference: "K-42",
)
```

- `price-report(before, after, lang: "en", reference: "")` creates an A4 report with counts and a table. Pass two arrays from Typst's `csv` function, including their headers. The language can be `"en"` or `"de"`. The optional reference is text.
- `compare-prices(before, after)` takes the same arrays and returns records sorted by `sku` as text. Each record contains `sku`, `before`, `after`, `status`, `delta` and `bp`. Each present side holds `name`, `unit` and integer `cents`. An absent side is `none`. Status is `"up"`, `"down"`, `"same"`, `"new"` or `"removed"` and refers to price or presence only.

The signed difference `delta` is in cents. Percentage change uses the old price as denominator. The result `bp` is in basis points (100 bp = 1%), rounded to the nearest integer with ties away from zero. A zero starting price yields `none` for `bp`. New or removed items have neither a difference nor a percentage. A dash in the PDF indicates a missing value. For 0012 in the sample the price rises by €1.00 or 8%. The report does not estimate spend without purchase volumes.

## License

MIT-0 covers the library, template and synthetic examples. You may adapt and redistribute the template without attribution.

# gintaras-saskaita

Invoices in Lithuanian (*sąskaita faktūra* and *PVM sąskaita faktūra*). The template adds up the rows, works out the VAT and writes the total in words with the right grammatical forms (*vienas euras*, *du eurai*, *vienuolika eurų*), which Lithuanian invoices usually carry.

*Gintaras* is Lithuanian for amber; *sąskaita* means invoice.

## Usage

Start a new project from the template:

```sh
typst init @preview/gintaras-saskaita:0.1.0
```

or use it in an existing document:

```typ
#import "@preview/gintaras-saskaita:0.1.0": saskaita

#show: saskaita.with(
  serija: "KS",
  numeris: "0042",
  data: datetime(year: 2026, month: 12, day: 1),
  terminas: datetime(year: 2026, month: 12, day: 15),
  pvm: 21,
  pardavejas: [UAB „Pavyzdys“ \ Įmonės kodas 123456789 \ PVM kodas LT123456789],
  pirkejas: [MB „Bandymas“ \ Įmonės kodas 987654321],
  prekes: (
    (pavadinimas: "Svetainės kūrimas", kiekis: 1, vnt: "vnt.", kaina: 1000),
    (pavadinimas: "Konsultacija", kiekis: 1.5, vnt: "val.", kaina: "35.00"),
  ),
)

Anything you write here is printed under the totals.
```

## Parameters of `saskaita`

| Parameter | Default | Meaning |
|---|---|---|
| `serija`, `numeris` | `none` | Series and number of the invoice |
| `data`, `terminas` | `none` | Issue date and payment due date: a `datetime` (printed as *2026 m. gruodžio 1 d.*) or any text |
| `pardavejas`, `pirkejas` | `[]` | Seller and buyer details |
| `prekes` | `()` | Rows: `(pavadinimas: …, kiekis: …, vnt: …, kaina: …)` or `(name, quantity, unit, price)`. Prices are in euros without VAT; a string such as `"35.00"` is fine |
| `pvm` | `none` | VAT rate in percent. With `none` the document is a plain *sąskaita faktūra* without VAT |
| `israse` | `none` | Name printed under the signature line |
| `akcentas` | amber | Accent colour |
| `sriftas` | `"Libertinus Serif"` | Font |

Amounts are counted in whole cents, so sums and VAT are exact. VAT is rounded once, on the total.

## Helper functions

```typ
#import "@preview/gintaras-saskaita:0.1.0": skaicius-zodziais, suma-zodziais, pinigai, centai, data-lt, forma

#skaicius-zodziais(1921)   // vienas tūkstantis devyni šimtai dvidešimt vienas
#suma-zodziais(192148)     // Vienas tūkstantis devyni šimtai dvidešimt vienas euras, 48 centai
#pinigai(123456)           // 1 234,56
#centai("49.90")           // 4990
#data-lt(datetime.today()) // 2026 m. gruodžio 1 d.
#forma(22, "vienetas", "vienetai", "vienetų") // vienetai
```

## Lietuviškai

Šablonas lietuviškoms sąskaitoms faktūroms ir PVM sąskaitoms faktūroms: susumuoja eilutes, apskaičiuoja PVM ir parašo sumą žodžiais su teisingomis linksnių formomis. Sumos skaičiuojamos centais, todėl apvalinimo klaidų nėra. Tą patį darantis LaTeX paketas – [ltsaskaita](https://ctan.org/pkg/ltsaskaita).

## Licence

MIT No Attribution (MIT-0), so the template files can be used and changed freely. Made by Justas Arbatauskis, [kokybiskasvetaine.lt](https://kokybiskasvetaine.lt/).

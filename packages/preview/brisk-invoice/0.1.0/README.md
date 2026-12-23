# brisk-invoice

Clean US invoices and sales receipts with sales tax. You list the items, and the
subtotal, discount, sales tax, shipping and total are worked out for you in
exact decimal math, rounded to the cent.

- `invoice(...)`: a full page invoice (US Letter by default) with bill to, ship to,
  due date, terms, notes, amount paid and balance due.
- `receipt(...)`: a sales receipt, either as a narrow 80 mm thermal till roll or as
  a full page.
- One sales tax rate, or several tax lines (for example a state rate plus a city rate).
- Items can be marked as not taxable. Shipping can be taxable or not.
- `totals(...)` returns all the numbers if you want to build your own layout.

<img alt="Sample invoice from Northwind Studio to Contoso Ltd with a 10% discount, 8.25% sales tax, shipping and a total of $2,525.20" src="docs/invoice.png" width="49%"> <img alt="Sample 80 mm thermal sales receipt from Northwind Market paid in cash, showing sales tax and change" src="docs/receipt.png" width="30%">

## Getting started

In the web app, click "Start from template" and search for `brisk-invoice`.
On the command line, run:

```sh
typst init @preview/brisk-invoice:0.1.0
```

This creates `main.typ` with a sample invoice that you can edit and compile.

## Invoice

```typ
#import "@preview/brisk-invoice:0.1.0": invoice

#invoice(
  number: "INV-1042",
  date: datetime(year: 2026, month: 3, day: 2),
  due-date: datetime(year: 2026, month: 4, day: 1),
  payment-terms: "Net 30",
  seller: (
    name: "Northwind Studio",
    address: ("210 Harbor Street, Suite 4", "Portland, OR 97204"),
    email: "billing@northwind.example",
  ),
  buyer: (name: "Contoso Ltd", address: ("88 Lakeview Avenue", "Austin, TX 78701")),
  items: (
    (description: "Brand identity design", qty: 1, price: 1200),
    (description: "Website page layouts", qty: 6, price: 185, unit: "pages"),
    (description: "Consulting call", qty: 1.5, price: 120, unit: "hr", taxable: false),
  ),
  discount-rate: 10,
  tax-rate: 8.25,
  shipping: 25,
  notes: [Thank you for your business.],
)
```

You can also use it as a show rule. Anything you write below it appears after the totals:

```typ
#import "@preview/brisk-invoice:0.1.0": invoice

#show: invoice.with(
  number: "INV-1043",
  seller: (name: "Northwind Studio"),
  buyer: (name: "Contoso Ltd"),
  items: (("Monthly support plan", 1, 450),),
  tax-rate: 6,
)

Please pay by bank transfer within 30 days.
```

### Invoice parameters

| Parameter | Default | Meaning |
| --- | --- | --- |
| `seller`, `buyer`, `ship-to` | `none` | A party. Either content, or a dictionary with `name`, `address` (string or array of lines), `phone`, `email`, `website` and `extra` (string or array of extra lines, such as a tax ID). |
| `logo` | `none` | Content shown above the seller name, for example `image("logo.png", width: 3cm)`. |
| `number`, `po-number`, `payment-terms` | `none` | Shown in the details box at the top right. |
| `date`, `due-date` | `none` | A `datetime` or a string. Datetimes use `date-format`. |
| `details` | `()` | Extra `(label, value)` pairs for the details box. |
| `items` | `()` | The line items (see below). |
| `discount` | `0` | A fixed discount amount, taken before tax. |
| `discount-rate` | `none` | A percentage discount, for example `10` for 10%. Use this or `discount`. |
| `tax-rate` | `0` | Sales tax in percent, for example `8.25`. Or an array of tax lines: `((label: "State tax", rate: 6.25), (label: "City tax", rate: 2))`. |
| `tax-label` | `"Sales tax"` | Label for a single tax line. |
| `shipping` | `0` | Shipping or delivery charge. |
| `shipping-taxable` | `false` | Set to `true` if your state taxes shipping. |
| `amount-paid` | `0` | When above zero, the invoice shows the amount paid and the balance due. |
| `status` | `none` | A small stamp next to the title, for example `"Paid"`. |
| `notes`, `payment-info`, `terms` | `none` | Text blocks shown to the left of the totals. |
| `footer` | `none` | Content for the page footer. Page numbers appear when the invoice has more than one page. |
| `title` | `"Invoice"` | The document title. |
| `currency` | `"$"` | Currency symbol. |
| `date-format` | `"[month repr:long] [day padding:none], [year]"` | Format for `datetime` values. |
| `accent` | `rgb("#2563eb")` | Accent color for headings, the table header and the total. |
| `paper` | `"us-letter"` | Any Typst paper name, for example `"a4"`. |
| `font`, `font-size` | `"Libertinus Serif"`, `10pt` | Text font and size. |
| `labels` | `(:)` | Override any printed label, for example `(qty: "Hours", bill-to: "Client")`. |

### Items

Each item is a dictionary:

| Key | Default | Meaning |
| --- | --- | --- |
| `description` | `""` | What was sold. |
| `qty` | `1` | Quantity. Decimals are fine, for example `1.5` hours. |
| `price` | required | Unit price. A number or a string such as `"19.99"`. |
| `unit` | `none` | Unit shown after the quantity, for example `"hr"`. |
| `note` | `none` | A small second line under the description. |
| `sku` | `none` | Item code shown after the description. |
| `taxable` | `true` | Set to `false` for items that are not subject to sales tax. |

For short lists you can also write an item as an array: `("Pen set", 2, 4.50)` means
description, quantity and unit price, and `("Setup fee", 99)` means a quantity of 1.

## Receipt

```typ
#import "@preview/brisk-invoice:0.1.0": receipt

#receipt(
  number: "R-000184",
  date: datetime(year: 2026, month: 3, day: 2),
  time: "2:41 PM",
  cashier: "Register 2",
  seller: (name: "Northwind Market", address: ("210 Harbor Street", "Portland, OR 97204")),
  items: (
    (description: "Cold brew coffee", qty: 2, price: 4.25),
    (description: "Blueberry muffin", qty: 1, price: 3.10, taxable: false),
    (description: "Travel mug", qty: 1, price: 14.99),
  ),
  discount: 2,
  tax-rate: 7.5,
  payment-method: "Cash",
  tendered: 40,
)
```

### Receipt parameters

`receipt` takes the same `seller`, `logo`, `number`, `date`, `details`, `items`,
`discount`, `discount-rate`, `tax-rate`, `tax-label`, `shipping`, `shipping-taxable`,
`notes`, `currency`, `date-format`, `accent`, `paper` and `labels` parameters as
`invoice`, plus:

| Parameter | Default | Meaning |
| --- | --- | --- |
| `layout` | `"thermal"` | `"thermal"` for a narrow till roll, `"page"` for a full page receipt. |
| `width` | `80mm` | Paper width of the thermal layout. Use `58mm` for small printers. |
| `buyer` | `none` | Customer, shown as "Sold to" in the page layout. |
| `time`, `cashier` | `none` | Extra details printed at the top. |
| `payment-method` | `none` | For example `"Cash"` or `"Visa ending 4242"`. |
| `tendered` | `none` | Amount handed over. When it is more than the total, the change is shown. |
| `footer` | `"Thank you for your purchase!"` | Closing line. |
| `title` | `"Sales receipt"` | Title used by the page layout. |
| `font`, `font-size` | `auto` | DejaVu Sans Mono 8pt for thermal, Libertinus Serif 10pt for page. |

## How totals are calculated

1. Each line amount is quantity times unit price, rounded to the cent.
2. The subtotal is the sum of all line amounts.
3. The discount is taken before tax. When some items are not taxable, the discount
   is shared between taxable and non-taxable items in proportion to their value.
4. Each tax line is the taxable amount (plus shipping, if `shipping-taxable` is set)
   times the rate, rounded to the cent, half away from zero.
5. Total = subtotal - discount + tax + shipping. Balance due = total - amount paid.

All math uses Typst's `decimal` type, so amounts like 0.1 + 0.2 add up exactly.
`totals` returns these numbers as a dictionary, and `format-money` prints an amount:

```typ
#import "@preview/brisk-invoice:0.1.0": totals, format-money

#let t = totals((("Notebook", 3, 19.99), ("Pen set", 2, 4.50)), discount: 15, tax-rate: 8.875)
Total due: #format-money(t.total)
```

The result has the keys `items`, `subtotal`, `discount`, `taxable`, `taxes`
(an array of `label`, `rate` and `amount`), `tax`, `shipping`, `total`, `paid` and `balance`.

Sales tax rules differ by state and by product. This package only does the math with
the rate you give it, so check the right rate and what is taxable for your sale.

## Fonts

The defaults, Libertinus Serif and DejaVu Sans Mono, ship with Typst, so the
template works offline and in the web app with no extra setup. Pass `font` to use
any other font installed on your system or uploaded to your project.

## About ReceiptEdit

This package is made by the ReceiptEdit Team. ReceiptEdit is a free receipt maker
and invoice generator: make itemized receipts and invoices with tax and download PDF
or PNG, no sign-up. If you need a quick receipt without writing any code, try the
[receipt maker](https://receiptedit.com/receipt-maker) or the
[invoice generator](https://receiptedit.com/invoice-generator) at
[receiptedit.com](https://receiptedit.com).

## License

The package code is licensed under the MIT License. The files in the `template/`
directory are licensed under MIT-0, so the documents you create from the template
are yours to use and share without any notice. See [LICENSE](LICENSE) for both texts.

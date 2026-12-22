# kilohinta (Typst)

Compare grocery offers by price per kilo (kilohinta, EUR/kg) and render a ranked comparison table in your document. Pack sizes differ (450 g vs 500 g coffee bags are the classic Finnish example), so the shelf price alone does not tell you which offer is cheaper.

```typst
#import "@preview/kilohinta:1.0.0": price-per-kilo, format-eur-per-kilo, compare-table

A 500 g bag at 6,00 € costs #format-eur-per-kilo(price-per-kilo(6.00, 500)).

#compare-table((
  (name: "Coffee A", price: 6.00, grams: 500),
  (name: "Coffee B", price: 5.49, grams: 450),
  (name: "Coffee C", price: 11.00, grams: 1000),
))
```

The table ranks Coffee C (11,00 €/kg) before Coffee A (12,00 €/kg) and Coffee B (12,20 €/kg), even though B has the lowest shelf price.

Live calculator: [Kahvi Tarjous kilohintalaskuri](https://kahvitarjous.com/kahvin-kilohinta/)

Maintainer: Kahvi Tarjous <support@kahvitarjous.com>. MIT license.

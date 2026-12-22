// Kilohinta: compare grocery offers by price per kilo (EUR/kg).
//
// Pack sizes differ (450 g vs 500 g coffee bags are the classic Finnish
// example), so shelf price alone does not say which offer is cheaper.
// Live calculator: https://kahvitarjous.com/kahvin-kilohinta/

/// EUR per kilogram for a pack `price` (euros) and weight `grams`.
#let price-per-kilo(price, grams) = {
  assert(price >= 0, message: "price must not be negative")
  assert(grams > 0, message: "grams must be positive")
  price / (grams / 1000)
}

/// Format a EUR/kg value Finnish style, e.g. `12,20 EUR/kg` (decimal comma).
#let format-eur-per-kilo(value) = {
  let cents = calc.round(value * 100)
  let euros = calc.div-euclid(cents, 100)
  let rest = calc.rem-euclid(cents, 100)
  str(euros) + "," + (if rest < 10 { "0" } else { "" }) + str(rest) + " \u{20ac}/kg"
}

/// Rank `offers` (array of `(name, price, grams)` dictionaries) cheapest
/// EUR/kg first and render them as a comparison table.
#let compare-table(offers) = {
  let ranked = offers.sorted(key: offer => price-per-kilo(offer.price, offer.grams))
  table(
    columns: 4,
    [*Offer*], [*Price*], [*Weight*], [*Price per kilo*],
    ..ranked.map(offer => (
      [#offer.name],
      [#format-eur-per-kilo(offer.price).replace("/kg", "")],
      [#offer.grams g],
      [#format-eur-per-kilo(price-per-kilo(offer.price, offer.grams))],
    )).flatten(),
  )
}

// Treat item codes as text. Use integer cents throughout.
#let read-list(rows, label) = {
  assert(rows.len() >= 2, message: label + " needs a header and at least one item")
  assert(rows.first() == ("sku", "item", "unit", "price_eur"),
    message: label + " expected sku,item,unit,price_eur")
  let items = (:)
  for (i, row) in rows.slice(1).enumerate() {
    let at = label + " row " + str(i + 2) + " – "
    assert(row.len() == 4, message: at + "expected four fields")
    let (sku, name, unit, price) = row.map(v => v.trim())
    assert(sku != "" and name != "" and unit != "", message: at + "missing code, item or unit")
    assert(not row.any(v => v.contains(regex("[[:cntrl:]]"))), message: at + "control character")
    assert(sku not in items, message: at + "duplicate code " + sku)
    assert(price.match(regex("^[0-9]{1,8}([.][0-9]{1,2})?$")) != none,
      message: at + "expected a nonnegative EUR price with up to eight digits and two decimals")
    let parts = price.split(".")
    let cents = 100 * int(parts.first()) + int((parts.at(1, default: "") + "00").slice(0, 2))
    items.insert(sku, (name: name, unit: unit, cents: cents))
  }
  items
}

// The signed percentage is expressed in basis points. Round ties away from zero.
#let compare-prices(before, after) = {
  let old = read-list(before, "before")
  let new = read-list(after, "after")
  let keys = old.keys() + new.keys().filter(key => key not in old)
  keys.sorted().map(sku => {
    let a = old.at(sku, default: none)
    let b = new.at(sku, default: none)
    let delta = none
    let bp = none
    let status = if a == none { "new" } else if b == none { "removed" } else {
      assert(a.unit == b.unit, message: "unit changed for " + sku)
      delta = b.cents - a.cents
      if a.cents > 0 {
        let amount = calc.quo(calc.abs(delta) * 20000 + a.cents, a.cents * 2)
        bp = if delta < 0 { -amount } else { amount }
      }
      if delta > 0 { "up" } else if delta < 0 { "down" } else { "same" }
    }
    (sku: sku, before: a, after: b, status: status, delta: delta, bp: bp)
  })
}

#let price-report(before, after, lang: "en", reference: "") = {
  assert(lang in ("de", "en"), message: "lang must be en or de")
  let rows = compare-prices(before, after)
  let t(de, en) = if lang == "de" { de } else { en }
  let ink = rgb("#123744")
  let muted = rgb("#45626c")
  let teal = rgb("#006f65")
  let warm = rgb("#9c3e24")
  let mint = rgb("#def3e9")
  let pale = rgb("#f2f6f7")
  let heading = t("Preislisten im Vergleich", "Price list comparison")
  let tags = (
    up: t("Höher", "Higher"), down: t("Niedriger", "Lower"),
    same: t("Gleich", "Same"), new: t("Neu", "New"), removed: t("Entfallen", "Removed"),
  )
  let num(n, signed: false) = {
    if n == none { return "—" }
    let a = calc.abs(n)
    let sign = if n < 0 { "−" } else if signed and n > 0 { "+" } else { "" }
    sign + str(calc.quo(a, 100)) + t(",", ".") + str(100 + calc.rem(a, 100)).slice(1)
  }
  set document(title: heading, date: none)
  set page(
    paper: "a4", margin: (x: 16mm, top: 17mm, bottom: 21mm),
    footer: context {
      set text(size: 8.5pt, fill: muted)
      line(length: 100%, stroke: 0.6pt + rgb("#c2d4d7"))
      v(4pt)
      [#heading #h(7pt) #reference #h(1fr) #t("Seite", "Page") #counter(page).display("1 / 1", both: true)]
    },
  )
  set text(font: "Libertinus Serif", lang: lang, fill: ink, size: 11pt)
  set par(leading: 0.55em)
  let label(body) = text(size: 8pt, tracking: 0.8pt, weight: "bold", body)
  block(width: 100%, fill: ink, inset: 16pt, radius: 5pt)[
    #set text(fill: white)
    #text(fill: rgb("#92e7cc"), label(t("EINKAUF", "PURCHASING")))
    #h(1fr) #label(reference)
    #v(7pt)
    #text(size: 27pt, weight: "bold", heading)
    #v(4pt)
    #t("Vergleich je Artikelnummer · Preise in EUR", "Matched by item code · Prices in EUR")
  ]
  v(5pt)
  grid(
    columns: (1fr,) * 5, gutter: 5pt,
    ..tags.pairs().map(((key, name)) => {
      let count = rows.filter(r => r.status == key).len()
      block(width: 100%, inset: 9pt, radius: 3pt, fill: if key == "up" { rgb("#fceee7") } else if key == "down" { mint } else { pale })[
        #text(19pt, weight: "bold", fill: if key == "up" { warm } else if key == "down" { teal } else { ink }, str(count))
        #linebreak()
        #text(10pt, name)
      ]
    })
  )
  v(13pt)
  text(16pt, weight: "bold", t("Artikel und Bezugsmengen", "Items and pricing units"))
  v(4pt)
  let head(s) = text(size: 9pt, weight: "bold", fill: white, s)
  let detail(r) = {
    let a = r.before
    let b = r.after
    let item = if b == none { a } else { b }
    let color = if r.status == "up" { warm } else if r.status == "down" { teal } else { ink }
    let percent = if r.bp == none { "—" } else { num(r.bp, signed: true) + t(" %", "%") }
    (
      text(font: "DejaVu Sans Mono", size: 8.5pt, r.sku),
      [#item.name#if a != none and b != none and a.name != b.name {
        linebreak()
        text(8.5pt, fill: muted, t("Zuvor ", "Was ") + a.name)
      }],
      [#item.unit],
      [#num(if a == none { none } else { a.cents })],
      [#num(if b == none { none } else { b.cents })],
      text(fill: color, weight: "bold", num(r.delta, signed: true)),
      text(fill: color, percent),
      text(fill: color, size: 9pt, tags.at(r.status)),
    )
  }
  {
    set text(size: 10pt, number-type: "lining", number-width: "tabular")
    table(
      columns: (1fr, 1.8fr, 0.8fr, auto, auto, auto, auto, auto),
      align: (left, left, right, right, right, right, right, left),
      stroke: none, inset: (x: 5pt, y: 8pt),
      fill: (x, y) => if y == 0 { teal } else if calc.even(y) { pale },
      table.header(
        head(t("Art.-Nr.", "Code")), head(t("Artikel", "Item")), head(t("Je", "Per")),
        head(t("Alt", "Before")), head(t("Neu", "After")), head("Δ EUR"),
        head("Δ %"), head("Status"),
      ),
      ..rows.map(detail).flatten(),
    )
  }
  v(9pt)
  block(width: 100%, fill: mint, inset: 12pt, radius: 4pt, breakable: false)[
    #text(weight: "bold", t("Vor der Freigabe", "Before approval"))
    #v(3pt)
    #t(
      "Prüfen Sie neue und entfallene Artikel getrennt. Bei einem Ausgangspreis von null entfällt die Prozentangabe. Die Änderung in Euro gilt für die angegebene Bezugsmenge.",
      "Check new and removed items separately. A zero starting price has no percentage change. The euro difference applies to the pricing unit shown.",
    )
  ]
}

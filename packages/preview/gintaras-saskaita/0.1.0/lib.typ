// gintaras-saskaita: Lithuanian invoices (sąskaita faktūra).
// Amounts are kept in whole cents, so the totals never pick up float errors.

#let _vienetai = ("", "vienas", "du", "trys", "keturi", "penki", "šeši", "septyni", "aštuoni", "devyni")
#let _niolika = (
  "dešimt", "vienuolika", "dvylika", "trylika", "keturiolika",
  "penkiolika", "šešiolika", "septyniolika", "aštuoniolika", "devyniolika",
)
#let _desimtys = (
  "", "", "dvidešimt", "trisdešimt", "keturiasdešimt", "penkiasdešimt",
  "šešiasdešimt", "septyniasdešimt", "aštuoniasdešimt", "devyniasdešimt",
)
#let _menesiai = (
  "sausio", "vasario", "kovo", "balandžio", "gegužės", "birželio",
  "liepos", "rugpjūčio", "rugsėjo", "spalio", "lapkričio", "gruodžio",
)

/// Picks the noun form that agrees with a number in Lithuanian:
/// `vienas` for 1, 21, 101…, `keli` for 2–9, 22…, `daug` for 0, 10–20, 30…
#let forma(n, vienas, keli, daug) = {
  let d = calc.rem(n, 10)
  let s = calc.rem(n, 100)
  if d == 0 or (s > 10 and s < 20) { daug } else if d == 1 { vienas } else { keli }
}

#let _triada(n) = {
  let z = ()
  let a = calc.quo(n, 100)
  let b = calc.rem(n, 100)
  if a > 0 {
    z.push(_vienetai.at(a))
    z.push(if a == 1 { "šimtas" } else { "šimtai" })
  }
  if b >= 20 {
    z.push(_desimtys.at(calc.quo(b, 10)))
    if calc.rem(b, 10) > 0 { z.push(_vienetai.at(calc.rem(b, 10))) }
  } else if b >= 10 {
    z.push(_niolika.at(b - 10))
  } else if b > 0 {
    z.push(_vienetai.at(b))
  }
  z
}

/// Writes a whole number from 0 to 999 999 999 in Lithuanian words:
/// `skaicius-zodziais(1921)` gives "vienas tūkstantis devyni šimtai dvidešimt vienas".
#let skaicius-zodziais(n) = {
  assert(type(n) == int and n >= 0 and n < 1000000000, message: "skaicius-zodziais: expected a whole number from 0 to 999 999 999")
  if n == 0 { return "nulis" }
  let z = ()
  let mil = calc.quo(n, 1000000)
  let tukst = calc.rem(calc.quo(n, 1000), 1000)
  let lik = calc.rem(n, 1000)
  if mil > 0 {
    z += _triada(mil)
    z.push(forma(mil, "milijonas", "milijonai", "milijonų"))
  }
  if tukst > 0 {
    z += _triada(tukst)
    z.push(forma(tukst, "tūkstantis", "tūkstančiai", "tūkstančių"))
  }
  if lik > 0 { z += _triada(lik) }
  z.join(" ")
}

/// Converts an amount in euros (int, float, decimal or string such as "49.90") to whole cents.
#let centai(x) = int(calc.round(decimal(str(x)) * 100))

/// Formats cents the Lithuanian way: `pinigai(123456)` gives "1 234,56"
/// (thousands are separated by a narrow no-break space).
#let pinigai(c) = {
  let minus = if c < 0 { "−" } else { "" }
  let c = calc.abs(c)
  let s = str(calc.quo(c, 100))
  let grupes = ()
  while s.len() > 3 {
    grupes.insert(0, s.slice(s.len() - 3))
    s = s.slice(0, s.len() - 3)
  }
  grupes.insert(0, s)
  let ct = calc.rem(c, 100)
  minus + grupes.join("\u{202F}") + "," + (if ct < 10 { "0" } else { "" }) + str(ct)
}

/// Writes an amount given in cents in words, as Lithuanian invoices usually do:
/// `suma-zodziais(192148)` gives "Vienas tūkstantis devyni šimtai dvidešimt eurų, 48 centai".
#let suma-zodziais(c) = {
  let e = calc.quo(c, 100)
  let ct = calc.rem(c, 100)
  let w = skaicius-zodziais(e) + " " + forma(e, "euras", "eurai", "eurų")
  let cl = w.clusters()
  upper(cl.first()) + cl.slice(1).join() + ", " + str(ct) + " " + forma(ct, "centas", "centai", "centų")
}

/// Formats a date in Lithuanian: `data-lt(datetime(year: 2026, month: 12, day: 1))`
/// gives "2026 m. gruodžio 1 d.". Strings and content are returned unchanged.
#let data-lt(d) = {
  if type(d) == datetime {
    str(d.year()) + " m. " + _menesiai.at(d.month() - 1) + " " + str(d.day()) + " d."
  } else { d }
}

#let _eilute(p) = {
  if type(p) == array {
    let (pavadinimas, kiekis, vnt, kaina) = p
    (pavadinimas: pavadinimas, kiekis: kiekis, vnt: vnt, kaina: kaina)
  } else {
    (pavadinimas: p.pavadinimas, kiekis: p.at("kiekis", default: 1), vnt: p.at("vnt", default: "vnt."), kaina: p.kaina)
  }
}

/// The invoice. Use it as a show rule; the document body is printed under the totals.
///
/// - `prekes`: rows as dictionaries `(pavadinimas: "…", kiekis: 2, vnt: "val.", kaina: 35)`
///   or arrays `("…", 2, "val.", 35)`. Prices are in euros without VAT.
/// - `pvm`: the VAT rate in percent (`21`), or `none` for an invoice without VAT.
#let saskaita(
  serija: none,
  numeris: none,
  data: none,
  terminas: none,
  pardavejas: [],
  pirkejas: [],
  prekes: (),
  pvm: none,
  israse: none,
  akcentas: rgb("#b45309"),
  sriftas: "Libertinus Serif",
  body,
) = {
  set document(title: "Sąskaita faktūra" + if numeris != none { " " + str(numeris) })
  set page(paper: "a4", margin: (x: 20mm, y: 18mm))
  set text(font: sriftas, size: 10.5pt, lang: "lt")
  set par(justify: false)

  let eilutes = prekes.map(_eilute)
  let sumos = eilutes.map(e => int(calc.round(decimal(str(e.kiekis)) * decimal(str(e.kaina)) * 100)))
  let be-pvm = sumos.sum(default: 0)
  let pvm-suma = if pvm == none { 0 } else { int(calc.round(decimal(be-pvm) * decimal(str(pvm)) / 100)) }
  let viso = be-pvm + pvm-suma

  align(center)[
    #block(below: 2.5mm, text(size: 17pt, weight: "bold", tracking: 0.04em)[
      #if pvm != none [PVM ]SĄSKAITA FAKTŪRA
    ])
    #if serija != none [Serija #serija ]#if numeris != none [Nr. #numeris]
    #if data != none [\ #data-lt(data)]
  ]
  line(length: 100%, stroke: 1.2pt + akcentas)
  v(4mm)

  grid(
    columns: (1fr, 1fr),
    column-gutter: 10mm,
    [#text(weight: "bold", fill: akcentas)[Pardavėjas] \ #pardavejas],
    [#text(weight: "bold", fill: akcentas)[Pirkėjas] \ #pirkejas],
  )
  v(7mm)

  let kiekis(k) = str(k).replace(".", ",")
  table(
    columns: (auto, 1fr, auto, auto, auto, auto),
    align: (right, left, right, left, right, right),
    stroke: none,
    inset: (x: 5pt, y: 4.5pt),
    table.hline(stroke: 0.8pt),
    table.header(
      [*Nr.*], [*Pavadinimas*], [*Kiekis*], [*Mato vnt.*], [*Kaina, EUR*], [*Suma, EUR*],
    ),
    table.hline(stroke: 0.4pt),
    ..eilutes.enumerate().map(((i, e)) => (
      str(i + 1), e.pavadinimas, kiekis(e.kiekis), e.vnt, pinigai(centai(e.kaina)), pinigai(sumos.at(i)),
    )).flatten(),
    table.hline(stroke: 0.8pt),
  )

  v(2mm)
  align(right, table(
    columns: 2,
    align: (left, right),
    stroke: none,
    inset: (x: 5pt, y: 3pt),
    ..if pvm != none {
      ([Suma be PVM], [#pinigai(be-pvm) EUR], [PVM #str(pvm).replace(".", ",") %], [#pinigai(pvm-suma) EUR])
    },
    table.hline(stroke: 0.4pt + akcentas),
    [*Iš viso*], [*#pinigai(viso) EUR*],
  ))

  v(4mm)
  [*Suma žodžiais:* #suma-zodziais(viso)]
  if terminas != none {
    v(2mm, weak: true)
    [*Apmokėti iki:* #data-lt(terminas)]
  }
  if body != [] {
    v(4mm, weak: true)
    body
  }

  v(16mm)
  grid(
    columns: (1fr, 1fr),
    column-gutter: 14mm,
    [#line(length: 100%, stroke: 0.4pt) #text(size: 9pt)[Sąskaitą išrašė#if israse != none [: #israse]]],
    [#line(length: 100%, stroke: 0.4pt) #text(size: 9pt)[Sąskaitą gavo]],
  )
}

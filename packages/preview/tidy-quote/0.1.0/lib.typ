// tidy-quote: quote, invoice, and follow-up plan documents for freelancers.

#let fmt-date(d) = d.display("[year]-[month]-[day]")

#let money(n) = "$" + str(calc.round(n, digits: 2))

#let total-of(items) = items.map(i => i.amount).sum()

#let items-table(items) = table(
  columns: (1fr, auto),
  inset: 8pt,
  stroke: 0.5pt + gray,
  [*Item*], [*Amount*],
  ..items.map(i => ([#i.name], [#money(i.amount)])).flatten(),
  [*Total*], [*#money(total-of(items))*],
)

#let quote-doc(
  from: "Your Name (example)",
  client: "Client Name (example)",
  items: (),
  quote-date: datetime.today(),
  valid-days: 14,
) = [
  = Quote
  From: #from \
  To: #client \
  Date: #fmt-date(quote-date) \
  Valid until: #fmt-date(quote-date + duration(days: valid-days))

  #items-table(items)
]

#let invoice-doc(
  from: "Your Name (example)",
  client: "Client Name (example)",
  items: (),
  number: "INV-001 (example)",
  issue-date: datetime.today(),
  terms-days: 14,
) = [
  = Invoice #number
  From: #from \
  To: #client \
  Issued: #fmt-date(issue-date) \
  Due: #fmt-date(issue-date + duration(days: terms-days))

  #items-table(items)

  Payment details: add your preferred payment method here.
]

#let follow-up-plan(
  client: "",
  amount: "",
  quote-date: datetime.today(),
) = {
  let name = if client == "" { "there" } else { client }
  let amt = if amount == "" { "the quoted amount" } else { amount }
  let steps = (
    (2, "Hi " + name + ", just checking the quote landed safely. Happy to walk through any part of it if useful. No rush either way."),
    (5, "Hi " + name + ", following up on the quote from " + fmt-date(quote-date) + " (" + amt + "). If the scope or timing needs adjusting, tell me what works and I will revise it."),
    (9, "Hi " + name + ", last check-in from me on this one. If now is not the right time, no problem at all — the quote stays open, and you can come back whenever it suits."),
  )
  [
    = Follow-up plan
    Quote date: #fmt-date(quote-date)
    #for (day, msg) in steps [
      == Day #day — #fmt-date(quote-date + duration(days: day))
      #msg
    ]
  ]
}

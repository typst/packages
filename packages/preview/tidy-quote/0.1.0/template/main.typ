#import "@preview/tidy-quote:0.1.0": quote-doc, invoice-doc, follow-up-plan

// Edit these details (all values are examples). The three documents
// below update together: totals and every date are calculated.
#let details = (
  from: "Your Name (example)",
  client: "Client Name (example)",
  items: (
    (name: "Design work (example)", amount: 800),
    (name: "Revisions (example)", amount: 400),
  ),
  quote-date: datetime(year: 2026, month: 12, day: 18),
)

#quote-doc(
  from: details.from,
  client: details.client,
  items: details.items,
  quote-date: details.quote-date,
)
#pagebreak()
#invoice-doc(
  from: details.from,
  client: details.client,
  items: details.items,
  issue-date: details.quote-date,
)
#pagebreak()
#follow-up-plan(
  client: details.client,
  amount: "$1,200 (example)",
  quote-date: details.quote-date,
)

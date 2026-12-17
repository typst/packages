# tidy-quote

Quote, invoice, and follow-up plan documents for freelancers.

You send a quote, then you wait. tidy-quote gives you three matching
documents from one set of details: the quote, the invoice, and a
follow-up plan that turns the quote date into Day 2, Day 5, and Day 9
dates, each with a short message you can copy and send.

## Quick start

Create a project from the template:

    typst init @preview/tidy-quote:0.1.0

Open `main.typ`, edit the details at the top (all values in the
template are examples), and compile. The quote total, the valid-until
date, the invoice due date, and the three follow-up dates are
calculated for you.

## What is inside

- Quote page: item table with a calculated total and valid-until date
- Invoice page: same details, invoice number (example), due date
  calculated from the issue date and payment terms
- Follow-up plan page: Day 2 / Day 5 / Day 9 dates calculated from
  the quote date, with one copy-ready message per date
- Plain functions (`quote-doc`, `invoice-doc`, `follow-up-plan`) if
  you want to use one document inside your own file

## Using the functions directly

    #import "@preview/tidy-quote:0.1.0": follow-up-plan

    #follow-up-plan(
      client: "Client Name (example)",
      amount: "$1,200 (example)",
      quote-date: datetime(year: 2026, month: 12, day: 18),
    )

Edit the message wording in `lib.typ` to match your tone. Client name
and amount are optional; the messages fall back to neutral wording
when they are left out.

## License

MIT. See `LICENSE`.

---

More free tools for freelancers: https://faasss.github.io/faasss/tools/

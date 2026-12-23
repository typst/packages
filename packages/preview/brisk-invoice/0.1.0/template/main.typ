#import "@preview/brisk-invoice:0.1.0": invoice

// Edit the details below. Amounts are in US dollars.
// Totals, discount and sales tax are calculated for you.
#invoice(
  number: "INV-1042",
  date: datetime(year: 2026, month: 3, day: 2),
  due-date: datetime(year: 2026, month: 4, day: 1),
  payment-terms: "Net 30",
  seller: (
    name: "Northwind Studio",
    address: ("210 Harbor Street, Suite 4", "Portland, OR 97204"),
    email: "billing@northwind.example",
    phone: "(503) 555-0142",
  ),
  buyer: (
    name: "Contoso Ltd",
    address: ("88 Lakeview Avenue", "Austin, TX 78701"),
    email: "accounts@contoso.example",
  ),
  items: (
    (description: "Brand identity design", qty: 1, price: 1200),
    (description: "Website page layouts", qty: 6, price: 185, unit: "pages"),
    (description: "Printed business cards", qty: 500, price: 0.18, note: "Two sided, matte finish"),
    (description: "Consulting call", qty: 1.5, price: 120, unit: "hr", taxable: false),
  ),
  discount-rate: 10,
  tax-rate: 8.25,
  shipping: 25,
  notes: [Thank you for your business. Please include the invoice number with your payment.],
  payment-info: [Bank transfer or check payable to Northwind Studio.],
)

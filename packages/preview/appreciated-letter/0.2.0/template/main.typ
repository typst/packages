#import "@preview/appreciated-letter:0.2.0": letter

#show: letter.with(
  sender: [
    Jane Smith, Universal Exports, 1 Heavy Plaza, Morristown, NJ 07964
  ],
  recipient: [
    Mr. John Doe \
    GlorboCorp \
    123 Glenwood Ave \
    Quarto Creek, VA 22438
  ],
  place: [Morristown],
  date: datetime(year: 2026, month: 6, day: 9),
  subject: [Revision of our Procurement Contract],
  signatory: [Jane Smith \ Regional Director],
)

Dear Joe,

#lorem(99)

Best,

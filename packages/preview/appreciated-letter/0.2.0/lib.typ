// This function gets your whole document as its `body`
// and formats it as a simple letter.
#let letter(
  // The letter's sender, which is display at the top of the page.
  sender: none,

  // The letter's recipient, which is displayed close to the top.
  recipient: none,

  // The place, displayed to the right.
  place: none,

  // The date, displayed to the right.
  date: none,

  // The subject line.
  subject: none,

  // The name with which the letter closes.
  signatory: none,

  // The letter's content.
  body
) = {
  set document(title: subject) if subject != none
  set document(date: date) if type(date) == datetime
  set page(
    header-ascent: 8pt,
    header: context if here().page() == 1 { text(size: 9pt, sender) },
  )
  set text(font: "PT Sans", size: 11pt)

  show title: set text(size: 11pt)
  show title: set block(below: auto, inset: (right: 10%))

  v(2cm)

  recipient

  v(0.5cm)

  let dateline = (
    place,
    if type(date) == datetime {
      date.display("[month repr:long] [day padding:none], [year]")
    } else {
      date
    },
  ).filter(part => part != none).join(", ")

  align(right, if dateline != none {
    dateline
  } else {
    // If there's no place or date, add some hidden text to keep the same spacing.
    hide(" ")
  })

  v(2cm)

  if subject != none {
    title()
  }

  body
  v(1.25cm)
  signatory
}

#import "@preview/anthorum:0.4.0" as anthorum

#set page(width: 15cm, height: auto, margin: 1.2cm)
#set text(font: "Libertinus Serif", size: 11pt)

#show: anthorum.note.with(
  id: "field-trip",
  title: "Field trip to the botanical garden",
  kind: "daily",
  date: "2026-05-14",
  tags: ("garden", "photography"),
)

= Field trip to the botanical garden

#anthorum.date-ref("2026-05-14")[Thursday], with
#anthorum.ref-note("ada-example")[#underline[Ada]] and the
#anthorum.ref-note("photo-club")[#underline[photo club]].
#anthorum.tag("garden") #anthorum.tag("photography")

The camellias are over, the irises have just opened. More about them in
#anthorum.ref-note("iris-notes", heading: "Bearded irises")[#underline[my iris notes]].

#anthorum.passage(
  id: "goethe-leaf",
  page: 12,
  quote: "All is leaf.",
  comment: [Compare with the photos from today.],
)

== To do

#anthorum.task(id: "sort-photos", text: "Sort the photos", status: "done")
#anthorum.task(id: "send-list", text: "Send the plant list to Ada", priority: "high", due: "2026-05-16")
#anthorum.task(id: "next-visit", text: "Book the greenhouse visit", scheduled: "2026-06-01")

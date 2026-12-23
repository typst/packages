#import "@preview/marhaba:0.1.0": chat-link, chat-qr
#set page(width: 15cm, height: 8.4cm, margin: 0pt, fill: rgb("#0f3d3a"))
#set text(font: ("Noto Sans", "Noto Sans Arabic"), fill: white)
#grid(
  columns: (1fr, 6.4cm),
  rows: 100%,
  pad(left: 1cm, y: 1cm, {
    text(size: 21pt, weight: 700, par(leading: 0.45em)[Order from \ your table])
    v(0.1cm)
    text(size: 17pt, weight: 600, lang: "ar", dir: rtl, align(left)[اطلب وأنت على طاولتك])
    v(1fr)
    text(size: 10pt, fill: rgb("#bfe3d6"))[Scan the code, or write to \ #text(size: 12pt, weight: 600, fill: white, chat-link("whatsapp", "+44 20 7946 0958", body: "+44 20 7946 0958"))]
  }),
  align(center + horizon, box(fill: white, radius: 8pt, inset: 0.45cm, chat-qr(
    "whatsapp",
    "+44 20 7946 0958",
    message: "Table 12. I would like to order",
    width: 4.3cm,
    fill: rgb("#0f3d3a"),
  ))),
)

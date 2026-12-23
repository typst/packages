# marhaba

Draw links and QR codes that open a chat with one person: WhatsApp, Telegram, Signal,
Messenger, Instagram, SMS, or a phone call. A message can wait in the chat, ready to send.

```typ
#import "@preview/marhaba:0.1.0": chat-link, chat-qr

Questions? #chat-link("whatsapp", "+44 20 7946 0958")

#chat-qr("whatsapp", "+44 20 7946 0958", message: "I would like to book a table.")
```

![A table card in English and Arabic with a QR code that opens a WhatsApp chat](docs/example.png)

The [source of this card](docs/example.typ).

Write the number and the message as you would write them anywhere. Spaces, hyphens and
brackets are taken out, Arabic and Persian digits are read, and the message is encoded in
any language, with emoji and new lines. A number that cannot be right stops the document
with an error, because a wrong code on a printed page looks just like a right one.

The name is the Arabic word for hello, مرحبا.

## Functions

### `chat-link`

Writes a link.

- `app`: `"whatsapp"`, `"telegram"`, `"signal"`, `"messenger"`, `"instagram"`, `"sms"` or
  `"phone"`.
- `contact`: `str`. A phone number, or the name of the account on Messenger and Instagram.
  Telegram takes either.
- `body`: `auto` or `content`. What to show in place of the number or the name.
- `message`: `none` or `str`. What waits in the chat. Signal, Instagram and phone calls
  have no place for one.
- `country`: `none`, `str` or `int`. The country code, for numbers written the way they are
  dialled at home.

```typ
#import "@preview/marhaba:0.1.0": chat-link

#chat-link("telegram", "@some_name", body: [Write to us])
#chat-link("sms", "020 7946 0958", country: 44)

// the same country and app for the whole document
#let whatsapp = chat-link.with("whatsapp", country: 44)
#whatsapp("020 7946 0958")
```

### `chat-qr`

Draws the QR code of the same link, and the code is a link too, for those who read the PDF
on the phone itself. It takes `app`, `contact`, `message` and `country` as above, and:

- `width`: `length`, default `3cm`.
- `fill`, `background-fill`, `quiet-zone` and `options` go to `qrcode` of
  [zebra](https://typst.app/universe/package/zebra), which draws the code.

```typ
#import "@preview/marhaba:0.1.0": chat-qr

#chat-qr(
  "signal",
  "+44 20 7946 0958",
  width: 4cm,
  fill: rgb("#0a4f3c"),
  options: (ec-level: "h"),
)
```

On a coloured or busy page, give the code a white border:
`quiet-zone: true, background-fill: white`.

### `chat-url`

Gives the address as a `str`, for another package. It takes `app`, `contact`, `message` and
`country`.

## Tests

The addresses are read back from a finished PDF, and the codes from a picture of the page,
with Typst 0.14.0, 0.14.2 and 0.15.1. In a clone of
[the repository](https://github.com/arabybot/typst-marhaba), run `bash tests/run.sh`.

The [WhatsApp link generator](https://arabybot.com/tools/whatsapp-link-generator?lang=en)
makes one link and its code in the browser. For LaTeX there is
[chatlinks](https://github.com/arabybot/chatlinks).

## Licence

MIT. Copyright 2026 ArabyBot. Written with the help of an AI assistant (Claude). The package
has no connection with the companies behind the apps, whose names belong to them. The
numbers in the examples are ones that Ofcom keeps free for films and books.

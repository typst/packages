#import "@preview/zebra:0.1.0": qrcode
#import "address.typ": chat-url, person

/// Writes a link that opens a chat with one person.
///
/// - app (str): `"whatsapp"`, `"telegram"`, `"signal"`, `"messenger"`, `"instagram"`, `"sms"` or `"phone"`.
/// - contact (str): A phone number, or the name of an account.
/// - body (auto, content): What to show in place of the number or the name.
/// - message (none, str): What waits in the chat, ready to send.
/// - country (none, str, int): The country code, for numbers written the way they are dialled at home.
/// -> content
#let chat-link(app, contact, body: auto, message: none, country: none) = {
  let url = chat-url(app, contact, message: message, country: country)
  // the two marks keep the plus before the number in Arabic and Hebrew text
  link(url, if body == auto { "\u{2066}" + person(app, contact, country) + "\u{2069}" } else { body })
}

/// Draws the QR code of the same link.
///
/// - app (str): As in `chat-link`.
/// - contact (str): As in `chat-link`.
/// - message (none, str): As in `chat-link`.
/// - country (none, str, int): As in `chat-link`.
/// - width (length): How wide the code is.
/// - ..args (arguments): Goes to `qrcode` of the package zebra: `fill`, `background-fill`, `quiet-zone` and `options`.
/// -> content
#let chat-qr(app, contact, message: none, country: none, width: 3cm, ..args) = {
  let url = chat-url(app, contact, message: message, country: country)
  link(url, qrcode(url, width: width, ..args))
}

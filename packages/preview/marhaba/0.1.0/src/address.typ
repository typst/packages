#let apps = ("whatsapp", "telegram", "signal", "messenger", "instagram", "sms", "phone")

// Marks nobody sees, which come along when a number is copied from a page
#let invisible = regex("[\u{200B}-\u{200F}\u{202A}-\u{202E}\u{2060}\u{2066}-\u{2069}\u{FEFF}]")

// The first digit of ASCII, of Arabic, and of Persian and Urdu
#let zeros = (0x0030, 0x0660, 0x06F0)
#let digits(text) = {
  let out = ""
  for sign in text.codepoints() {
    let point = str.to-unicode(sign)
    for zero in zeros {
      if point >= zero and point <= zero + 9 { out += str(point - zero) }
    }
  }
  out
}

// "0100 123 4567" and 20 -> "201001234567"
#let number(app, contact, country) = {
  let text = contact.replace(invisible, "").trim()
  let wrong(reason) = "marhaba: `" + contact + "` is not a phone number that " + app + " can open: " + reason
  assert(
    text.match(regex("^[0-9٠-٩۰-۹\\s()+./‐‑‒–—-]+$")) != none,
    message: wrong("write digits only"),
  )
  let out = digits(text)
  if not text.trim("(").starts-with("+") {
    if out.starts-with("00") {
      out = out.slice(2)
    } else if out.starts-with("0") {
      assert(
        country != none,
        message: wrong("write the country code, as in +44 20 7946 0958, or give `country`"),
      )
      out = digits(str(country)) + out.slice(1)
    }
  }
  assert(not out.starts-with("0"), message: wrong("no country code starts with 0"))
  assert(out.len() >= 7 and out.len() <= 15, message: wrong("it has " + str(out.len()) + " digits"))
  out
}

// "@some_name" -> "some_name"
#let account(app, contact) = {
  let name = contact.replace(invisible, "").trim().trim("@", at: start)
  assert(name != "", message: "marhaba: the name of the " + app + " account is empty")
  assert(
    name.match(regex("[\\s/?#&%]")) == none,
    message: "marhaba: `" + contact + "` is not the name of an account; write it without the address of the site",
  )
  name
}

// Everything but letters, digits and four signs, as %XX
#let escape(text) = text.replace(regex("[^A-Za-z0-9._~-]"), found => {
  for byte in bytes(found.text) {
    let hex = upper(str(byte, base: 16))
    "%" + if hex.len() < 2 { "0" } + hex
  }
})

// A name on Telegram starts with a letter, a number with a digit or a plus
#let dials(app, contact) = {
  if app == "telegram" {
    return contact.replace(invisible, "").trim().match(regex("^[0-9٠-٩۰-۹(+]")) != none
  }
  app in ("whatsapp", "signal", "sms", "phone")
}

// How the person is shown: +201001234567 or @some_name
#let person(app, contact, country) = {
  let app = lower(app)
  if dials(app, contact) { "+" + number(app, contact, country) } else { "@" + account(app, contact) }
}

/// The address that opens the chat, for another package.
///
/// - app (str): `"whatsapp"`, `"telegram"`, `"signal"`, `"messenger"`, `"instagram"`, `"sms"` or `"phone"`.
/// - contact (str): A phone number, or the name of an account.
/// - message (none, str): What waits in the chat, ready to send.
/// - country (none, str, int): The country code, for numbers written the way they are dialled at home.
/// -> str
#let chat-url(app, contact, message: none, country: none) = {
  let app = lower(app)
  assert(app in apps, message: "marhaba: no app is called `" + app + "`; there are " + apps.join(", ", last: " and "))
  if app in ("signal", "instagram", "phone") {
    assert(message == none, message: "marhaba: a link to " + app + " cannot carry a message")
  }
  let who = if dials(app, contact) { number(app, contact, country) } else { escape(account(app, contact)) }
  let text(field) = if message != none { "?" + field + "=" + escape(message) }
  if app == "whatsapp" {
    "https://wa.me/" + who + text("text")
  } else if app == "telegram" {
    "https://t.me/" + if dials(app, contact) { "+" } + who + text("text")
  } else if app == "signal" {
    "https://signal.me/#p/+" + who
  } else if app == "messenger" {
    "https://m.me/" + who + text("text")
  } else if app == "instagram" {
    "https://ig.me/m/" + who
  } else if app == "sms" {
    "sms:+" + who + text("body")
  } else {
    "tel:+" + who
  }
}

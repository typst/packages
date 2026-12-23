#import "domain.typ": beyond-ascii, invisible, to-ascii

// Everything an address cannot hold, as %XX. An escape that is there already stays.
#let escape(text) = {
  text.replace(regex("[^\\x21-\\x7E]|[\"<>\\\\^`{|}]"), found => {
    for byte in bytes(found.text) {
      let hex = upper(str(byte, base: 16))
      "%" + if hex.len() < 2 { "0" } + hex
    }
  })
}

#let with-scheme = regex("^[A-Za-z][A-Za-z0-9+.-]*://")

#let web(address) = {
  let scheme = address.match(with-scheme).text
  let rest = address.slice(scheme.len())
  let end = rest.position(regex("[/?#]"))
  let (site, path) = if end == none { (rest, "") } else { (rest.slice(0, end), rest.slice(end)) }

  let user = ""
  let at = site.matches("@")
  if at.len() > 0 {
    user = escape(site.slice(0, at.last().end))
    site = site.slice(at.last().end)
  }
  let port = site.match(regex(":[0-9]*$"))
  if port != none { site = site.slice(0, port.start) }
  // an IP address of version 6
  let host = if site.starts-with("[") { site } else { to-ascii(site) }
  lower(scheme) + user + host + if port != none { port.text } + escape(path)
}

#let mail(address) = {
  let end = address.position("?")
  let (box, query) = if end == none { (address, "") } else { (address.slice(0, end), address.slice(end)) }
  let at = box.matches("@")
  assert(at.len() > 0, message: "wasla: `" + address + "` is not an email address")
  escape(box.slice(0, at.last().start)) + "@" + to-ascii(box.slice(at.last().end)) + escape(query)
}

// (the address in ASCII, whether the scheme was added here)
#let parse(address, scheme) = {
  let text = address.replace(invisible, "").trim()
  if text.match(with-scheme) != none { return (web(text), "") }
  if lower(text).starts-with("mailto:") { return ("mailto:" + mail(text.slice(7)), "") }
  if text.match(regex("^[^/?#]*@[^/@]*$")) != none { return ("mailto:" + mail(text), "mailto:") }
  (web(scheme + "://" + text), scheme + "://")
}

/// The whole address in ASCII, for a link, a QR code or another package.
///
/// - address (str): A web address or an email address, with or without `https://` or `mailto:`.
/// - scheme (str): What to put before a web address that has none.
/// -> str
#let idn-url(address, scheme: "https") = parse(address, scheme).first()

/// Writes an address and links to its ASCII form.
///
/// - address (str): A web address or an email address, with or without `https://` or `mailto:`.
/// - body (auto, content): What to show in place of the address.
/// - show-as (str): `"typed"`, `"ascii"` or `"both"`.
/// - scheme (str): What to put before a web address that has none.
/// -> content
#let idn-link(address, body: auto, show-as: "typed", scheme: "https") = {
  assert(
    show-as in ("typed", "ascii", "both"),
    message: "wasla: `show-as` is \"typed\", \"ascii\" or \"both\"",
  )
  let (url, added) = parse(address, scheme)
  let ascii = url.slice(added.len())
  let shown = if body != auto { body } else if show-as == "ascii" { ascii } else if (
    show-as == "both" and ascii != address
  ) [#address (#ascii)] else { address }
  link(url, shown)
}

/// A show rule for the links that are in a document already: `#show link: idn-target`.
///
/// - it (content): The link.
/// -> content
#let idn-target(it) = {
  if type(it.dest) != str or beyond-ascii not in it.dest { return it }
  if it.dest.match(with-scheme) == none and not lower(it.dest).starts-with("mailto:") { return it }
  link(idn-url(it.dest), it.body)
}

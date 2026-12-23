#import "punycode.typ": decode, encode

#let beyond-ascii = regex("[^\\x00-\\x7F]")

// Marks nobody sees, which come along when a name is copied from a page
#let invisible = regex("[\u{AD}\u{200B}\u{200E}\u{200F}\u{202A}-\u{202E}\u{2060}\u{2066}-\u{2069}\u{FE00}-\u{FE0F}\u{FEFF}]")

// ASCII signs that no domain name holds
#let forbidden = regex("[\\x00-,/:-@\\[-^`{-\\x7F]")

// Small letters and one way of writing each of them, as a browser does it
#let tidy(domain) = {
  let small = ""
  for letter in domain.replace(invisible, "").codepoints() { small += lower(letter) }
  small.normalize(form: "nfkc").replace("。", ".")
}

/// The ASCII form of a domain name, as in `xn--4gbrim.xn--wgbh1c`.
///
/// - domain (str): The name as people write it. A name that is ASCII already stays as it is.
/// -> str
#let to-ascii(domain) = {
  let labels = tidy(domain).split(".")
  // one dot at the end is allowed
  let dot = labels.len() > 1 and labels.last() == ""
  if dot { let _ = labels.pop() }
  for (i, label) in labels.enumerate() {
    let wrong(reason) = "wasla: `" + domain + "` is not a domain name: " + reason
    assert(label != "", message: wrong("a part of it is empty"))
    let sign = label.match(forbidden)
    if sign != none { panic(wrong("it holds `" + sign.text + "`")) }
    assert(
      not label.starts-with("-") and not label.ends-with("-"),
      message: wrong("a part of it starts or ends with a hyphen"),
    )
    if beyond-ascii in label { labels.at(i) = "xn--" + encode(label) }
    assert(labels.at(i).len() <= 63, message: wrong("a part of it is too long"))
  }
  labels.join(".") + if dot { "." }
}

/// The name as people write it, from its ASCII form.
///
/// - domain (str): A name such as `xn--4gbrim.xn--wgbh1c`. A part that is not Punycode stays as it is.
/// -> str
#let to-unicode(domain) = {
  domain
    .split(".")
    .map(label => {
      let small = lower(label)
      if not small.starts-with("xn--") { return label }
      let name = decode(small.slice(4))
      if name == none or beyond-ascii not in name { return label }
      // the way there and back has to meet
      if tidy(name) == name and encode(name) == small.slice(4) { name } else { label }
    })
    .join(".")
}

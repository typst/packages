// ORCID iDs: parsing, checksum, and the linked icon.

/// The check digit of the first 15 digits of an ORCID iD (ISO 7064 mod 11-2).
#let check-digit(digits) = {
  let total = digits
    .clusters()
    .fold(0, (acc, d) => calc.rem((acc + int(d)) * 2, 11))
  let check = calc.rem(12 - total, 11)
  if check == 10 { "X" } else { str(check) }
}

/// Turn a bare iD or an orcid.org URL into the canonical `0000-0000-0000-000X`
/// form. Panics if the iD is malformed or its check digit is wrong, because a
/// mistyped iD would silently link to somebody else.
#let parse-orcid(orcid) = {
  assert(
    type(orcid) == str,
    message: "arxiv: `orcid` must be a string, got " + repr(orcid),
  )
  let id = upper(
    orcid
      .trim()
      .replace(regex("^(https?://)?(www\.)?orcid\.org/"), "")
      .trim("/", at: end),
  )
  assert(
    id.match(regex("^\d{4}-\d{4}-\d{4}-\d{3}[\dX]$")) != none,
    message: "arxiv: `"
      + orcid
      + "` is not an ORCID iD, expected the form 0000-0002-1825-0097",
  )
  let digits = id.replace("-", "")
  assert(
    check-digit(digits.slice(0, 15)) == digits.last(),
    message: "arxiv: the check digit of ORCID iD `"
      + id
      + "` is wrong, look for a typo",
  )
  id
}

/// The iD icon followed by `body`, both linked to the ORCID record.
#let orcid-link(orcid, body) = link("https://orcid.org/" + parse-orcid(orcid), {
  // As tall as a line, so that it does not push the next one down.
  box(image("../assets/orcid.svg", height: 0.7em, alt: "ORCID iD"))
  h(0.3em)
  body
})

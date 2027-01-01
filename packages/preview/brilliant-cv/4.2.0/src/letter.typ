#import "./utils/styles.typ": _awesome-colors, _set-accent-color
#import "./utils/injection.typ": _inject
#import "./utils/parts.typ": _part, _resolve-parts
#import "./utils/identity.typ": _display-name

#let _letter-header(
  sender-address: "Your Address Here",
  recipient-name: "Company Name Here",
  recipient-address: "Company Address Here",
  date: "Today's Date",
  subject: "Subject: Hey!",
  metadata: metadata,
  awesome-colors: _awesome-colors,
  address-style: "smallcaps",
) = {
  let sender-name = _display-name(metadata)

  let accent-color = _set-accent-color(awesome-colors, metadata)

  let inject = metadata.at("inject", default: (:))
  let custom-ai-prompt-text = inject.at("custom_ai_prompt_text", default: none)
  let keywords = inject.at("injected_keywords_list", default: ())
  _inject(
    custom-ai-prompt-text: custom-ai-prompt-text,
    keywords: keywords,
  )

  let parts = _resolve-parts(metadata)
  let name-part-style(part, str) = _part(
    part,
    (fill: accent-color, weight: "bold"),
    parts,
    str,
  )
  let address-part-style(part, str) = _part(
    part,
    (fill: gray, size: 0.9em),
    parts,
    if address-style == "smallcaps" { smallcaps(str) } else { str },
  )
  let letter-date-style(str) = _part(
    "letter-date",
    (size: 0.9em, style: "italic"),
    parts,
    str,
  )
  let letter-subject-style(str) = _part(
    "letter-subject",
    (fill: accent-color, weight: "bold"),
    parts,
    underline(str),
  )

  name-part-style("letter-sender-name", sender-name)
  v(1pt)
  address-part-style("letter-sender-address", sender-address)
  v(1pt)
  align(right, name-part-style("letter-recipient-name", recipient-name))
  v(1pt)
  align(right, address-part-style(
    "letter-recipient-address",
    recipient-address,
  ))
  v(1pt)
  letter-date-style(date)
  v(1pt)
  letter-subject-style(subject)
  linebreak()
  linebreak()
}

#let _letter-signature(img) = {
  set image(width: 25%)
  linebreak()
  // Keep the signature in the flow so it reserves its height: a placed
  // signature took no space and ran into the footer, or off the page, when
  // the body filled the page. An unbreakable block moves to the next page
  // instead.
  block(breakable: false, above: 0pt, width: 100%, align(right, move(
    dx: -5%,
    img,
  )))
}

#let _letter-footer(metadata) = {
  let sender-name = _display-name(metadata)
  let letter-footer-text = metadata.at("letter_footer", default: "")
  let display-footer = metadata
    .layout
    .at("footer", default: {})
    .at("display_footer", default: true)

  if not display-footer {
    return none
  }

  let parts = _resolve-parts(metadata)
  let footer-style(str) = _part(
    "footer",
    (size: 8pt, fill: rgb("#999999")),
    parts,
    smallcaps(str),
  )

  grid(
    columns: (1fr, auto),
    inset: 0pt,
    stroke: none,
    footer-style([#sender-name]), footer-style(letter-footer-text),
  )
}

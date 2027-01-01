// Legal complaint components — shared rendering for ZPO Klageschrift templates.

/// The Rubrum — who sues whom.
///
/// Plaintiff, "— Klägerin —", "gegen", defendant, "— Beklagter —".
///
/// - klagername (str): who sues
/// - klagerin-adresse (content): their address
/// - beklagter (str): who gets sued
/// - beklagter-adresse (content): their address
#let rubrum-block(
  klagername,
  klagerin-adresse,
  beklagter,
  beklagter-adresse
) = {
  text(size: 10pt)[
    #text(weight: "bold")[#klagername] \
    #klagerin-adresse \
    \
    — Klägerin — \
    \
    #text(weight: "bold")[gegen] \
    \
    #text(weight: "bold")[#beklagter] \
    #beklagter-adresse \
    \
    — Beklagter —
  ]
}

/// Render the provisional amount in dispute between two horizontal rules.
///
/// The value is printed after the fixed German label `vorläufiger Streitwert:`;
/// this helper does not parse, localize, or format the amount.
///
/// - streitwert (str): preformatted amount, for example `"600,00 EUR"`
/// -> content: ruled amount-in-dispute block
#let streitwert-block(streitwert) = {
  line(length: 100%, stroke: 0.5pt)
  v(0.3em)
  text(size: 10pt)[*vorläufiger Streitwert:* #streitwert]
  line(length: 100%, stroke: 0.5pt)
}

/// Render a German `Anlagen` list when attachments are present.
///
/// Empty arrays produce no heading or list. For a non-empty array, the helper
/// prints the fixed heading and each supplied item as one list entry. Callers
/// should number or describe each attachment in the provided string.
///
/// - anlagen (array of str): attachment labels or descriptions
/// - zeilenabstand (length): accepted for template compatibility; current
///   heading and list spacing use fixed values
/// -> content: attachment heading and list, or empty content
#let anlagen-liste(anlagen, zeilenabstand) = {
  if anlagen.len() > 0 {
    v(3em)
    text(weight: "bold", size: 10pt)[Anlagen:]
    v(0.3em)
    list(..anlagen.map(a => text(size: 9.5pt)[#a]))
  }
}

/// Render the claimant's sender details at the top right of a court filing.
///
/// The name and address use compact 8.5pt text and are right-aligned. This is a
/// court-document block rather than the DIN window-address layout used for the
/// recipient.
///
/// - name (str): claimant or sender name
/// - adresse (content): address lines, usually street and city
/// - zeilenabstand (length): accepted for template compatibility; current text
///   line spacing follows Typst's surrounding paragraph settings
/// -> content: compact, right-aligned sender block
#let court-absender-block(name, adresse, zeilenabstand) = {
  align(right, text(size: 8.5pt)[
    #name \
    #adresse
  ])
}

/// The court address for the window envelope.
///
/// Tiny return line on top, court address below.
///
/// - return-name (str): name in the tiny return line
/// - return-adresse (content): address in the tiny return line
/// - empfaenger-name (str): court name
/// - empfaenger-adresse (content): court address
#let court-empfaenger-block(return-name, return-adresse, empfaenger-name, empfaenger-adresse) = {
  block(width: 85mm)[
    #text(size: 7.5pt, fill: black)[#return-name · #return-adresse]
    #v(-2.5mm)
    #line(length: 100%, stroke: 0.25pt + black)
    #v(1.5mm)
    #text(size: 11pt)[
      #empfaenger-name \
      #empfaenger-adresse
    ]
  ]
}

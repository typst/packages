#import "components.typ": contact-info
#import "cv.typ": __document, cv-with-side
#import "state.typ": DEFAULT_STYLE


/// Cover Letter layout. Takes the same arguments as `cv`, plus the recipient.
///
/// -> content
#let letter(
  /// Author information dictionary. Available keys: `firstname`, `lastname`, `email`, `phone`, `address`, `position` (string or array),
  /// `links` (dictionary rendered by `social-links` in the given order: either `website`, `twitter`, `mastodon`, `matrix`, `github`, `gitlab`, `linkedin`,
  /// `researchgate`, `scholar`, `orcid`, `hugging-face`, `kaggle`, `medium`, `dev` or `npm` with a string, or any label with a dictionary
  /// with `url` and `icon` (optional)),
  /// `custom-contact` (array of dictionaries with `icon` (optional), `label`, and `url` (optional), rendered by `contact-info`).
  /// -> dictionary
  author: (:),
  /// Recipient address
  /// -> content
  recipient: [],
  /// Heading for the contact information in the sidebar, unused with
  /// `header-contact`
  /// -> content
  contact-title: [Contact],
  /// Profile picture
  /// -> image | none
  profile-picture: DEFAULT_STYLE.profile-picture,
  /// Accent color for highlights
  /// -> color
  accent-color: DEFAULT_STYLE.accent-color,
  /// Main text color
  /// -> color
  font-color: DEFAULT_STYLE.font-color,
  /// Color for header background
  /// -> color
  header-color: DEFAULT_STYLE.header-color,
  /// Date string for footer
  /// -> string | auto
  date: DEFAULT_STYLE.date,
  /// Font for headings
  /// -> string
  heading-font: DEFAULT_STYLE.heading-font,
  /// Font(s) for body text
  /// -> array
  body-font: DEFAULT_STYLE.body-font,
  /// Font size for body text
  /// -> length
  body-font-size: DEFAULT_STYLE.body-font-size,
  /// Paper size
  /// -> string
  paper-size: DEFAULT_STYLE.paper-size,
  /// Layout overrides. Override any subset of:
  /// - `side-width`
  /// - `header-padding` (header block bottom padding)
  /// - `header-body-gap`
  /// - `page-margin-x`
  /// - `page-margin-y`
  /// -> dictionary
  layout-overrides: DEFAULT_STYLE.layout-overrides,
  /// Show the contact information in the header. Removes the sidebar, so
  /// the letter uses the full width
  /// -> boolean
  header-contact: DEFAULT_STYLE.header-contact,
  /// Extra line below the default footer (e.g. a data processing consent)
  /// -> content | none
  footer-note: DEFAULT_STYLE.footer-note,
  /// Optional custom footer
  /// -> content | auto
  footer: DEFAULT_STYLE.footer,
  /// Main content of the letter
  /// -> content
  body,
) = {
  show: __document.with(
    title: "Cover Letter",
    footer-label: "Cover Letter",
    author: author,
    profile-picture: profile-picture,
    accent-color: accent-color,
    font-color: font-color,
    header-color: header-color,
    date: date,
    heading-font: heading-font,
    body-font: body-font,
    body-font-size: body-font-size,
    paper-size: paper-size,
    layout-overrides: layout-overrides,
    header-contact: header-contact,
    footer-note: footer-note,
    footer: footer,
  )

  let content = {
    text(size: 0.9em, recipient)
    v(1.6em)
    set par(spacing: 1.2em, leading: 0.72em)
    body
  }

  if header-contact {
    pad(x: 1.3cm, top: 6mm, content)
  } else {
    cv-with-side[
      #heading(outlined: false, contact-title)
      #contact-info()
    ][
      #v(6mm)
      #content
    ]
  }
}

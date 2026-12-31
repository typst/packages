#import "@preview/fontawesome:0.6.2": fa-icon
#import "state.typ": (
  DOT_SEPARATOR, ENTRY_CONTENT_FONT_SIZE_SCALE, ENTRY_DATE_FONT_SIZE_SCALE,
  ENTRY_LEFT_COLUMN_WIDTH, ITEM_PILLS_FONT_SIZE_SCALE, LEVEL_BAR_HEIGHT,
  SIDE_CONTENT_FONT_SIZE_SCALE, __faint-accent, __muted-color, __st-author,
  __st-theme, __stroke_length, __track-color,
)


// ---- Icon & Visual Helpers ----

/// Displays rows of FontAwesome icon + content.
///
/// -> content
#let __icon-rows(
  /// Array of `(icon, content)` pairs. `icon` can be `none`.
  /// -> array
  rows,
) = context {
  let accent-color = __st-theme.final().accent-color

  if rows.len() > 0 {
    grid(
      columns: (1.2em, 1fr),
      align: (center, left),
      column-gutter: 0.55em,
      row-gutter: 0.85em,
      ..rows
        .map(((icon, body)) => (
          if icon != none {
            // Optical alignment with the first text line
            move(dy: -0.14em, fa-icon(icon, fill: accent-color, size: 0.95em))
          },
          body,
        ))
        .flatten()
    )
  }
}


// ---- Visual Elements ----

/// Draws a horizontal level bar (for skills/languages).
///
/// -> content
#let level-bar(
  /// Filled level, from 0 to 1
  /// -> int | float
  level,
  /// Total width
  /// -> length
  width: 3.5cm,
  /// Bar color (optional)
  /// -> color | none
  accent-color: none,
) = {
  assert(
    level >= 0 and level <= 1,
    message: "Level must be between 0 and 1. Found: " + repr(level),
  )

  context {
    let accent-color-value = if accent-color == none {
      __st-theme.final().accent-color
    } else {
      accent-color
    }

    block(
      width: width,
      height: LEVEL_BAR_HEIGHT,
      fill: __track-color(accent-color-value),
      rect(width: level * 100%, height: 100%, fill: accent-color-value),
    )
  }
}

/// Displays a list of items as "pills" (tags).
///
/// -> content
#let item-pills(
  /// List of items to display as pills
  /// -> array
  items,
  /// Whether to justify the pills (default: false)
  /// -> boolean
  justify: false,
) = (
  context {
    let theme = __st-theme.final()

    set text(size: ITEM_PILLS_FONT_SIZE_SCALE * 1em, spacing: 100%)
    set par(justify: justify)

    block(
      items
        .map(item => box(
          inset: (x: 0.5em, y: 0.42em),
          stroke: __faint-accent(theme.accent-color) + __stroke_length(0.5),
          item,
        ))
        .join(" "),
    )
  }
)

/// Displays an email link.
///
/// -> content
#let email-link(
  /// Email address
  /// -> string
  email,
) = {
  link("mailto:" + email, email)
}


// ---- Entry Blocks ----

/// Generic entry for education, experience, etc.
///
/// -> content
#let entry(
  /// Entry title
  /// -> string | none
  title: none,
  /// Date or range
  /// -> string
  date: "",
  /// Institution or company
  /// -> string
  institution: "",
  /// Location
  /// -> string
  location: "",
  /// Description/details
  /// -> content
  description,
) = {
  context block(above: 1.15em, below: 1.15em)[
    #let theme = __st-theme.final()

    #grid(
      columns: (ENTRY_LEFT_COLUMN_WIDTH, 1fr),
      align: (right, left),
      column-gutter: .8em,
      {
        // Align the baseline with the (larger) title
        v(0.06em)
        text(
          size: ENTRY_DATE_FONT_SIZE_SCALE * 1em,
          fill: __muted-color(theme),
          date,
        )
      },
      {
        set text(size: ENTRY_CONTENT_FONT_SIZE_SCALE * 1em)
        set par(spacing: 0.55em)
        set list(
          spacing: 0.55em,
          marker: text(fill: theme.accent-color, sym.bullet),
        )

        text(weight: "semibold", title)

        if institution != "" or location != "" {
          block(above: 0.55em, below: 0.6em, text(size: 0.92em, {
            text(
              fill: theme.accent-color.darken(12%),
              weight: "medium",
              institution,
            )
            h(1fr)
            text(fill: __muted-color(theme), location)
          }))
        }

        block(above: 0.6em, text(size: 0.93em, description))
      },
    )
  ]
}

/// Reference entry (person name, role, contact). Semantic alias for `entry`.
///
/// -> content
#let reference(
  /// Person's name
  /// -> string | none
  name: none,
  /// Role or title
  /// -> string
  role: "",
  /// Location
  /// -> string
  location: "",
  /// Contact details or description
  /// -> content
  description,
) = entry(title: name, institution: role, location: location, description)

/// Skill or language, with an optional level bar.
///
/// -> content
#let skill(
  /// Skill name
  /// -> string
  name,
  /// Level from 0 to 1. The bar is omitted when `none`.
  /// -> int | float | none
  level: none,
  /// Optional note, shown on the right
  /// -> string
  note: "",
) = (
  context {
    let theme = __st-theme.final()

    block(above: 1em, below: 1em)[
      #text(name)
      #h(1fr)
      #text(size: 0.92em, fill: __muted-color(theme), note)
      #if level != none {
        v(-0.35em)
        level-bar(level, width: 100%)
      }
    ]
  }
)


// ---- Social & Contact Info ----

/// Built-in `author.links` keys, as `key: (icon, URL prefix)`.
#let __link-defs = (
  website: ("globe", ""),
  twitter: ("twitter", "https://twitter.com/"),
  mastodon: ("mastodon", "https://mastodon.social/"),
  matrix: ("comment", "https://matrix.to/#/"),
  github: ("github", "https://github.com/"),
  gitlab: ("gitlab", "https://gitlab.com/"),
  linkedin: ("linkedin", "https://www.linkedin.com/in/"),
  researchgate: ("researchgate", "https://www.researchgate.net/profile/"),
  scholar: ("google-scholar", "https://scholar.google.com/citations?user="),
  orcid: ("orcid", "https://orcid.org/"),
  hugging-face: ("hugging-face", "https://huggingface.co/"),
  kaggle: ("kaggle", "https://www.kaggle.com/"),
  medium: ("medium", "https://medium.com/@"),
  dev: ("dev", "https://dev.to/"),
  npm: ("npm", "https://www.npmjs.com/~"),
)

/// Displays the links in `author.links`, in the order they were written.
///
/// -> content
#let social-links() = (
  context {
    let links = __st-author.final().at("links", default: (:))

    __icon-rows(
      links
        .pairs()
        .map(((key, value)) => {
          // Custom link: the key is the label
          if type(value) == dictionary {
            return (value.at("icon", default: "link"), link(value.url, key))
          }

          assert(
            key in __link-defs,
            message: "Unknown link \""
              + key
              + "\". Use one of "
              + __link-defs.keys().join(", ")
              + ", or a dictionary with `url` and an optional `icon`.",
          )

          let (icon, url-prefix) = __link-defs.at(key)
          let url = url-prefix + value
          let display = value

          if key == "website" {
            display = display.replace(regex("https?://"), "")
          } else if key == "mastodon" {
            let parts = value.split("@")
            if parts.len() >= 3 {
              url = "https://" + parts.at(2) + "/@" + parts.at(1)
            }
          }

          (icon, link(url, display))
        }),
    )
  }
)

/// Contact information as `(icon, content)` pairs, see `__icon-rows`.
///
/// -> array
#let __contact-items(
  /// Author information
  /// -> dictionary
  author,
) = {
  let contact-defs = (
    ("email", "envelope", a => link("mailto:" + a.email, a.email)),
    ("phone", "mobile-screen", a => link("tel:" + a.phone, a.phone)),
    ("address", "house", a => a.address),
  )

  let contact-items = ()
  for (key, icon, render) in contact-defs {
    if key in author {
      contact-items.push((icon, render(author)))
    }
  }

  for item in author.at("custom-contact", default: ()) {
    contact-items.push((
      item.at("icon", default: none),
      if item.at("url", default: none) != none {
        link(item.url, item.label)
      } else {
        item.label
      },
    ))
  }

  contact-items
}

/// Displays the author's contact information (email, phone, address), followed
/// by the entries of `custom-contact`.
///
/// -> content
#let contact-info() = context __icon-rows(
  __contact-items(__st-author.final()),
)


// ---- Thin Sidebar Helpers ----

/// A section label for use in `cv-thin-side` sidebar content.
/// Displays rotated text reading top-to-bottom, styled like sidebar headings.
///
/// -> content
#let thin-label(
  /// Label text
  /// -> string
  label,
) = context {
  let theme = __st-theme.final()
  let content = text(
    font: theme.fonts.heading,
    fill: theme.accent-color,
    size: SIDE_CONTENT_FONT_SIZE_SCALE * 1.2em,
    weight: "regular",
    label,
  )
  rotate(270deg, reflow: true, box(width: measure(content).width, content))
}

/// A metric item for use in `cv-thin-side` sidebar content.
/// Displays all label–value pairs in a single rotated line with dot separators.
///
/// -> content
#let thin-metrics(
  /// Metric array of dictionaries with keys `label` and `value`.
  /// -> array
  metrics,
) = context {
  let theme = __st-theme.final()

  let items = metrics.map(metric => {
    let label = metric.at("label", default: "")
    let value = metric.at("value", default: "")

    set text(size: SIDE_CONTENT_FONT_SIZE_SCALE * 1.1em)

    [
      #text(fill: __muted-color(theme), label) #h(0.2em) #text(
        weight: "semibold",
        fill: theme.accent-color,
        value,
      )
    ]
  })

  let separator = DOT_SEPARATOR
  let content = items.join(separator)
  rotate(270deg, reflow: true, box(width: measure(content).width, content))
}

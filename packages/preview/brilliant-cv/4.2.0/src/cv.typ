/*
 * Functions for the CV template
 */

#import "@preview/fontawesome:0.6.2": (
  fa-envelope, fa-gitlab, fa-icon, fa-linkedin, fa-location-dot, fa-orcid,
  fa-pager, fa-phone, fa-researchgate, fa-square-github,
)
#import "./utils/injection.typ": _inject
#import "./utils/parts.typ": _part, _resolve-parts, _yield-fill
#import "./utils/identity.typ": _display-name, _display-name-override
#import "./utils/introspect.typ": _emit
#import "./utils/styles.typ": (
  _awesome-colors, _latin-font-list, _latin-header-font, _regular-colors,
  _resolve-accent-color, _set-accent-color, h-bar,
)

/// Metadata state to avoid passing metadata to every function
#let cv-metadata = state("cv-metadata", none)

/// Style parts for components without a `metadata` argument: read the
/// metadata that `cv()` installed, or fall back to the defaults when the
/// component is used on its own. Call it in context (`_part` does).
/// -> dictionary
#let _state-parts() = {
  let metadata = cv-metadata.get()
  if metadata == none { (:) } else { _resolve-parts(metadata) }
}

/// Resolve explicit component metadata or the state seeded by `cv()`.
/// -> dictionary
#let _resolve-component-metadata(metadata) = {
  let resolved = if metadata != none { metadata } else { cv-metadata.get() }
  if resolved == none {
    panic(
      "CV component metadata is unavailable. Pass `metadata: ...` explicitly "
        + "or use the component inside `#show: cv.with(metadata)`.",
    )
  }
  resolved
}

/// Create header style functions
/// -> dictionary
#let _header-styles(
  header-font,
  regular-colors,
  accent-color,
  header-info-font-size,
  parts,
) = (
  first-name: str => _part(
    "name-first",
    (
      font: header-font,
      size: 32pt,
      weight: "light",
      fill: regular-colors.darkgray,
    ),
    parts,
    str,
  ),
  last-name: str => _part(
    "name-last",
    (font: header-font, size: 32pt, weight: "bold"),
    parts,
    str,
  ),
  info: body => _part(
    "header-info",
    (size: header-info-font-size, fill: accent-color),
    parts,
    body,
  ),
  quote: str => _part(
    "header-quote",
    (size: 10pt, weight: "medium", style: "italic", fill: accent-color),
    parts,
    str,
  ),
)

/// Personal info icons mapping
/// -> dictionary
#let _personal-info-icons = (
  phone: fa-phone(),
  email: fa-envelope(),
  linkedin: fa-linkedin(),
  homepage: fa-pager(),
  github: fa-square-github(),
  gitlab: fa-gitlab(),
  orcid: fa-orcid(),
  researchgate: fa-researchgate(),
  location: fa-location-dot(),
  extraInfo: "",
)

/// Normalize personal info into non-empty rows before rendering separators.
/// -> array
#let _normalize-header-info(personal-info, custom-icons: (:)) = {
  let rows = ()
  let row = ()

  for (k, v) in personal-info {
    if k == "linebreak" {
      if row.len() > 0 {
        rows.push(row)
        row = ()
      }
      continue
    }

    let visible = if k.contains("custom") {
      let awesome-icon = v.at("awesomeIcon", default: "")
      let text = v.at("text", default: "")
      let icon = custom-icons.at(k, default: none)
      icon != none or awesome-icon != "" or text != ""
    } else {
      v != none and v != ""
    }

    if visible {
      row.push((k, v))
    }
  }

  if row.len() > 0 { rows.push(row) }
  rows
}

/// Render one personal-info item (icon, text, and link) as an unbreakable box.
/// -> content
#let _make-header-info-item(k, v, icons, custom-icons) = {
  if k.contains("custom") {
    let awesome-icon = v.at("awesomeIcon", default: "")
    let text = v.at("text", default: "")
    let link-value = v.at("link", default: "")
    let icon = custom-icons.at(k, default: none)
    if icon != none {
      icon = box(width: 10pt, {
        set image(width: 100%)
        icon
      })
    } else if awesome-icon != "" {
      icon = fa-icon(awesome-icon)
    }
    let body = if text != "" {
      icon
      h(5pt)
      text
    } else { icon }
    box(if link-value != "" { link(link-value)[#body] } else { body })
  } else {
    let icon = icons.at(k)
    let dest = if k == "email" {
      "mailto:" + v
    } else if k == "linkedin" {
      "https://www.linkedin.com/in/" + v
    } else if k == "github" {
      "https://github.com/" + v
    } else if k == "gitlab" {
      "https://gitlab.com/" + v
    } else if k == "homepage" {
      "https://" + v
    } else if k == "orcid" {
      "https://orcid.org/" + v
    } else if k == "researchgate" {
      "https://www.researchgate.net/profile/" + v
    } else if k == "phone" {
      "tel:" + v.replace(" ", "")
    } else {
      ""
    }
    box(
      if dest != "" {
        link(dest, {
          icon
          h(5pt)
          v
        })
      } else {
        icon
        h(5pt)
        v
      },
    )
  }
}

/// Generate personal info section.
///
/// Items are packed into lines by measuring them against the available width,
/// and separators go only between items on the same line. Letting the
/// paragraph wrap instead left a separator dangling at the end of a line,
/// which both readers and text extraction see as a stray `|`.
/// -> content
#let _make-header-info(personal-info, icons, custom-icons) = {
  let rows = _normalize-header-info(personal-info, custom-icons: custom-icons)
  let items = rows.map(row => row.map(((k, v)) => _make-header-info-item(
    k,
    v,
    icons,
    custom-icons,
  )))

  layout(size => {
    // Measure each candidate line as it renders, separators included. The
    // separator measured on its own loses its spaces, and with a profile
    // photo the header column shrinks to the widest line, so any
    // underestimate wraps a line inside its box and strands a separator.
    let lines = ()
    for row in items {
      let line = ()
      for item in row {
        let candidate = line + (item,)
        if (
          line.len() > 0 and measure(candidate.join(h-bar())).width > size.width
        ) {
          lines.push(line)
          line = (item,)
        } else {
          line = candidate
        }
      }
      if line.len() > 0 { lines.push(line) }
    }
    // Each packed line is a box, so the paragraph can never wrap inside a
    // line (h-bar() contains spaces) and strand a separator again.
    lines.map(line => box(line.join(h-bar()))).join(linebreak())
  })
}

/// Create header name section.
///
/// When `display-name` is non-none it is rendered as a single styled string
/// (in the `first-name` light style) and replaces the split first/last
/// presentation. When `display-name` is none, the conventional Latin
/// "first (light) + last (bold)" split is used.
/// -> content
#let _make-header-name-section(
  styles,
  display-name,
  first-name,
  last-name,
  header-info,
  header-quote,
) = {
  let rows = (
    if display-name != none {
      (styles.first-name)(display-name)
    } else [#(styles.first-name)(first-name) #h(5pt) #(styles.last-name)(
        last-name,
      )],
  )

  if header-info != none {
    rows.push([#(styles.info)(header-info)])
  }
  if header-quote != none {
    rows.push([#(styles.quote)(header-quote)])
  }

  let result = grid(
    columns: 1fr,
    inset: 0pt,
    stroke: none,
    row-gutter: 6mm,
    ..rows,
  )

  // With neither contact info nor a quote, retain the single row-gutter that
  // normally separates the name from the rest of the document.
  if rows.len() == 1 {
    [#result #v(6mm)]
  } else {
    result
  }
}

/// Create header photo section. When `profile-photo` is `none` the column
/// collapses to a fixed-height spacer regardless of `display-profile-photo`.
/// -> content
#let _make-header-photo-section(
  display-profile-photo,
  profile-photo,
  profile-photo-radius,
) = {
  set image(height: 3.6cm)
  if display-profile-photo and profile-photo != none {
    box(profile-photo, radius: profile-photo-radius, clip: true)
  } else {
    v(3.6cm)
  }
}

/// Create header table
/// -> content
#let _make-header(contents, columns, align) = {
  grid(
    columns: columns,
    inset: 0pt,
    stroke: none,
    column-gutter: 15pt,
    align: align + horizon,
    ..contents,
  )
}

/// Insert the header section of the CV.
///
/// - metadata (array): the metadata read from the TOML file.
/// - profile-photo (content): the profile photo image.
/// - header-font (array): the font of the header.
/// - regular-colors (array): the regular colors of the CV.
/// - awesome-colors (array): the awesome colors of the CV.
/// - custom-icons (dictionary): pre-loaded image objects for custom personal info entries.
/// - header-info (auto | none | str | content): contact information content. `auto` renders metadata.personal.info; `none` omits the row; strings or content replace the generated row.
/// -> content
#let _cv-header(
  metadata,
  profile-photo,
  header-font,
  regular-colors,
  awesome-colors,
  custom-icons,
  header-info,
) = {
  let header-alignment = eval(metadata.layout.header.header_align)
  let inject = metadata.at("inject", default: (:))
  let custom-ai-prompt-text = inject.at("custom_ai_prompt_text", default: none)
  let keywords = inject.at("injected_keywords_list", default: ())
  let personal-info = metadata.personal.info
  let first-name = metadata.personal.first_name
  let last-name = metadata.personal.last_name
  let header-quote = metadata.at("header_quote", default: none)
  let display-profile-photo = metadata.layout.header.display_profile_photo
  let profile-photo-radius = eval(metadata.layout.header.at(
    "profile_photo_radius",
    default: "50%",
  ))
  let header-info-font-size = eval(metadata.layout.header.at(
    "info_font_size",
    default: "10pt",
  ))
  let accent-color = _set-accent-color(_awesome-colors, metadata)

  let display-name = _display-name-override(metadata)

  let rendered-header-info = if header-info == auto {
    _make-header-info(
      personal-info,
      _personal-info-icons,
      custom-icons,
    )
  } else {
    header-info
  }

  _inject(
    custom-ai-prompt-text: custom-ai-prompt-text,
    keywords: keywords,
  )

  let styles = _header-styles(
    header-font,
    regular-colors,
    accent-color,
    header-info-font-size,
    _resolve-parts(metadata),
  )

  let name-section = _make-header-name-section(
    styles,
    display-name,
    first-name,
    last-name,
    rendered-header-info,
    header-quote,
  )

  let photo-section = _make-header-photo-section(
    display-profile-photo,
    profile-photo,
    profile-photo-radius,
  )

  if display-profile-photo and profile-photo != none {
    _make-header(
      (name-section, photo-section),
      (auto, 20%),
      header-alignment,
    )
  } else {
    _make-header(
      (name-section,),
      (auto,),
      header-alignment,
    )
  }
}

/// Insert the footer section of the CV.
///
/// - metadata (array): the metadata read from the TOML file.
/// -> content
#let _cv-footer(metadata) = {
  let name = _display-name(metadata)
  let footer-text = metadata.at("cv_footer", default: "")
  let display-page-counter = metadata
    .layout
    .at("footer", default: {})
    .at("display_page_counter", default: false)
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

  if display-page-counter {
    // Name and page counter take their natural widths; the center
    // footer text gets all the remaining space so long captions don't
    // get squeezed into a third of the page (issue #173).
    grid(
      columns: (auto, 1fr, auto),
      inset: -5pt,
      stroke: none,
      align(left, footer-style(name)),
      align(center, footer-style(footer-text)),
      align(right, footer-style(counter(page).display())),
    )
  } else {
    grid(
      columns: (1fr, auto),
      inset: -5pt,
      stroke: none,
      footer-style(name), footer-style(footer-text),
    )
  }
}

/// Add the title of a section.
///
/// The visual treatment of the title is driven by `[layout.section]` in the
/// profile metadata. Three modes are supported:
///
/// - `"first-letters"` (default): the first `title_highlight_letters` grapheme
///   clusters of the title are rendered in the accent color, the rest in black.
///   This is the conventional Latin-script appearance.
/// - `"full"`: the entire title is rendered in the accent color. Use this for
///   CJK / non-Latin scripts where splitting the first N grapheme clusters feels
///   unnatural.
/// - `"none"`: the entire title is rendered in black, no accent highlighting.
///
/// Per-section overrides: pass `highlight` and/or `highlight-letters` to
/// override the metadata defaults for a single section.
///
/// - title (str): The title of the section.
/// - highlight (str): (optional) override `[layout.section].title_highlight`.
///   Accepts `"first-letters"`, `"full"`, or `"none"`.
/// - highlight-letters (int): (optional) override `[layout.section].title_highlight_letters`.
/// - color (color): (optional) override the accent color for this section.
/// - metadata (dictionary): (optional) the metadata read from the TOML file.
/// - awesome-colors (dictionary): (optional) the awesome colors of the CV.
///
/// ```example
/// >>> #set text(font: "Source Sans 3")
/// #block(width: 300pt)[
///   #cv-section("Professional Experience", metadata: _metadata)
/// ]
/// ```
/// -> content
#let cv-section(
  title,
  highlight: none,
  highlight-letters: none,
  color: none,
  metadata: none,
  awesome-colors: _awesome-colors,
) = context {
  let metadata = _resolve-component-metadata(metadata)

  let section-cfg = metadata.layout.at("section", default: (:))
  let mode = if highlight != none {
    highlight
  } else {
    section-cfg.at("title_highlight", default: "first-letters")
  }
  let letters = if highlight-letters != none {
    highlight-letters
  } else {
    section-cfg.at("title_highlight_letters", default: 3)
  }

  let before-section-skip = eval(metadata.layout.at(
    "before_section_skip",
    default: "1pt",
  ))
  let accent-color = _resolve-accent-color(color, awesome-colors, metadata)

  // The highlight colors are the part's default fill; a `fill` in
  // [layout.parts.section-title] recolors the whole title, unless this
  // call passes its own `color`.
  let parts = _yield-fill(_resolve-parts(metadata), color, ("section-title",))
  let section-title-style(str, color: black) = _part(
    "section-title",
    (size: 16pt, weight: "bold", fill: color),
    parts,
    str,
  )

  v(before-section-skip)
  block(
    sticky: true,
    [#if mode == "full" {
        section-title-style(title, color: accent-color)
      } else if mode == "none" {
        section-title-style(title, color: black)
      } else {
        let clusters = title.clusters()
        let split = calc.min(letters, clusters.len())
        let highlighted-text = clusters.slice(0, split).join()
        let normal-text = clusters.slice(split).join()
        section-title-style(highlighted-text, color: accent-color)
        section-title-style(normal-text, color: black)
      }
      #h(2pt)
      #box(width: 1fr, line(stroke: 0.9pt, length: 100%))#_emit(
        "section",
        title: title,
      )],
  )
}

#let _default-before-entry-skip = "1pt"

/// Prepare common entry parameters
/// -> dictionary
#let _prepare-entry-params(metadata, awesome-colors, color: none) = {
  let accent-color = _resolve-accent-color(color, awesome-colors, metadata)
  let before-entry-skip = eval(metadata.layout.at(
    "before_entry_skip",
    default: _default-before-entry-skip,
  ))
  let before-entry-description-skip = eval(metadata.layout.at(
    "before_entry_description_skip",
    default: "1pt",
  ))
  let date-width = eval(metadata.layout.at("date_width", default: "3.6cm"))

  return (
    accent-color: accent-color,
    before-entry-skip: before-entry-skip,
    before-entry-description-skip: before-entry-description-skip,
    date-width: date-width,
    awesome-colors: awesome-colors,
    color: color,
  )
}

/// Create entry style functions
/// -> dictionary
#let _entry-styles(accent-color, before-entry-description-skip, parts) = (
  a1: str => _part("entry-primary", (size: 10pt, weight: "bold"), parts, str),
  a2: str => align(right, _part(
    "entry-primary-aside",
    (weight: "medium", fill: accent-color, style: "oblique"),
    parts,
    str,
  )),
  b1: str => _part(
    "entry-secondary",
    (size: 8pt, fill: accent-color, weight: "medium"),
    parts,
    smallcaps(str),
  ),
  b2: str => align(right, _part(
    "entry-secondary-aside",
    (size: 8pt, weight: "medium", fill: gray, style: "oblique"),
    parts,
    str,
  )),
  dates: dates => [
    #set list(marker: [])
    #dates
  ],
  description: str => {
    v(before-entry-description-skip)
    _part("entry-description", (fill: _regular-colors.lightgray), parts, str)
  },
  tag: str => align(center, _part(
    "entry-tag",
    (size: 8pt, weight: "regular"),
    parts,
    str,
  )),
)

/// Create entry tag list
/// -> content
#let _create-entry-tag-list(tags, tag-style) = {
  for tag in tags {
    box(
      inset: (x: 0.25em),
      outset: (y: 0.25em),
      fill: _regular-colors.subtlegray,
      radius: 3pt,
      tag-style(tag),
    )
    h(5pt)
  }
}

/// Core entry rendering function
/// -> content
#let _make-cv-entry(
  entry-type,
  params,
  title: none,
  society: none,
  date: none,
  location: none,
  description: none,
  logo: "",
  tags: (),
  metadata: metadata,
) = {
  let accent-color = params.accent-color
  let before-entry-skip = params.before-entry-skip
  let before-entry-description-skip = params.before-entry-description-skip
  let date-width = params.date-width

  let styles = _entry-styles(
    accent-color,
    before-entry-description-skip,
    _yield-fill(_resolve-parts(metadata), params.color, (
      "entry-primary-aside",
      "entry-secondary",
    )),
  )

  let display-logo = metadata.layout.entry.display_logo
  let society-first-setting = metadata.layout.entry.display_entry_society_first

  v(before-entry-skip)

  if entry-type == "full" {
    // The entry is two stacked rows: a top row (title/society + date/location)
    // and a bottom row (the subtitle + its counterpart). A row is dropped only
    // when BOTH of its columns are empty, so a fully-missing title+date pair
    // collapses its reserved space (issue #181) while a one-sided gap still
    // keeps the remaining text aligned with its counterpart.
    // `[]` (empty content) counts as blank too — it's the most natural way to
    // omit a field, and it renders nothing, so a kept row would only leak the
    // 6pt row gutter.
    let is-blank = v => v == none or v == "" or v == []

    let top-left = if society-first-setting { society } else { title }
    let bottom-left = if society-first-setting { title } else { society }
    let top-right = if society-first-setting { location } else { date }
    let bottom-right = if society-first-setting { date } else { location }
    // The date slot needs the list-marker reset from `styles.dates`.
    let top-right-is-date = not society-first-setting
    let bottom-right-is-date = society-first-setting

    let keep-top = not (is-blank(top-left) and is-blank(top-right))
    let keep-bottom = not (is-blank(bottom-left) and is-blank(bottom-right))

    // Coerce blanks to "" (never `none`) so styling matches a user-passed
    // empty string, and wrap the date slot in the marker-reset helper.
    let render = (style, value, is-date) => {
      let v = if is-blank(value) { "" } else { value }
      style(if is-date { (styles.dates)(v) } else { v })
    }

    let left-cells = ()
    let right-cells = ()
    if keep-top {
      left-cells.push(render(styles.a1, top-left, false))
      right-cells.push(render(styles.a2, top-right, top-right-is-date))
    }
    if keep-bottom {
      left-cells.push(render(styles.b1, bottom-left, false))
      right-cells.push(render(styles.b2, bottom-right, bottom-right-is-date))
    }

    let stack = cells => if cells.len() == 0 { [] } else {
      grid(
        columns: auto,
        inset: 0pt,
        stroke: 0pt,
        row-gutter: 6pt,
        align: auto,
        ..cells,
      )
    }

    grid(
      columns: (1fr, date-width),
      inset: 0pt,
      stroke: 0pt,
      gutter: 6pt,
      align: (x, y) => if x == 1 { right } else { auto },
      grid(
        columns: (if display-logo and logo != "" { 4% } else { 0% }, 1fr),
        inset: 0pt,
        stroke: 0pt,
        align: horizon,
        column-gutter: if display-logo and logo != "" { 4pt } else { 0pt },
        if logo == "" [] else {
          set image(width: 100%)
          logo
        },
        stack(left-cells),
      ),
      stack(right-cells),
    )
    if description != "" and description != none {
      (styles.description)(description)
    }
    _create-entry-tag-list(tags, styles.tag)
  } else if entry-type == "start" {
    if display-logo and logo != "" {
      grid(
        columns: (4%, 1fr, date-width),
        inset: 0pt,
        stroke: 0pt,
        gutter: 6pt,
        align: horizon,
        {
          set image(width: 100%)
          logo
        },
        (styles.a1)(society),
        (styles.a2)(location),
      )
    } else {
      grid(
        columns: (1fr, date-width),
        inset: 0pt,
        stroke: 0pt,
        gutter: 6pt,
        align: horizon,
        (styles.a1)(society), (styles.a2)(location),
      )
    }
    // A logo row pads the gap, so it can collapse further; -10pt without a
    // logo overlaps the next title (issue #172). Cancel any non-default
    // before_entry_skip so the company -> first role gap stays fixed (#243).
    v(
      (if display-logo and logo != "" { -10pt } else { -6pt })
        + eval(_default-before-entry-skip)
        - before-entry-skip,
    )
  } else if entry-type == "continued" {
    // If the date contains a linebreak, use legacy side-to-side layout
    let multiple-dates
    if type(date) == content {
      multiple-dates = if linebreak() in date.fields().children { true } else {
        false
      }
    } else {
      multiple-dates = false
    }

    if not multiple-dates {
      grid(
        columns: (1fr, date-width),
        inset: 0pt,
        stroke: 0pt,
        gutter: 6pt,
        align: auto,
        {
          (styles.b1)(title)
        },
        (styles.b2)((styles.dates)(date)),
      )
      if description != "" and description != none {
        (styles.description)(description)
      }
      _create-entry-tag-list(tags, styles.tag)
    } else {
      grid(
        columns: (1fr, date-width),
        inset: 0pt,
        stroke: 0pt,
        gutter: 6pt,
        align: auto,
        {
          (styles.b1)(title)
          if description != "" and description != none {
            (styles.description)(description)
          }
        },
        (styles.b2)((styles.dates)(date)),
      )
      _create-entry-tag-list(tags, styles.tag)
    }
  }
}



/// Add an entry to the CV.
///
/// When `display_entry_society_first = true` is set in `metadata.toml`, the `society`
/// field appears bold/first and `title` appears as the subtitle. When `false` (the
/// default), the `title` field is bold/first and `society` is the subtitle.
///
/// - title (str): The title of the entry (role or position).
/// - society (str): The society of the entry (company, university, etc.).
/// - date (str | content): The date(s) of the entry.
/// - location (str): The location of the entry.
/// - description (str | array): The description of the entry. It can be a string or an array of content items.
/// - logo (content | str): The logo of the society. If empty, no logo will be displayed. Pass `image("logo.png", alt: "Company logo")` so the PDF stays accessible (PDF/UA requires alt text).
/// - tags (array): The tags of the entry.
/// - color (color): (optional) override the accent color for this entry.
/// - metadata (dictionary): (optional) the metadata read from the TOML file.
/// - awesome-colors (dictionary): (optional) the awesome colors of the CV.
///
/// ```example
/// >>> #set text(font: "Source Sans 3")
/// #block(width: 300pt)[
///   #cv-entry(
///     title: [Data Analyst],
///     society: [ABC Company],
///     date: [2017 - 2020],
///     location: [New York, NY],
///     description: list(
///       [Analyzed datasets with SQL and Python],
///     ),
///     tags: ("Python", "SQL"),
///     metadata: _metadata,
///   )
/// ]
/// ```
/// -> content
#let cv-entry(
  title: "Title",
  society: "Society",
  date: "Date",
  location: "Location",
  description: "",
  logo: "",
  tags: (),
  color: none,
  metadata: none,
  awesome-colors: _awesome-colors,
) = context {
  let metadata = _resolve-component-metadata(metadata)
  let params = _prepare-entry-params(metadata, awesome-colors, color: color)

  _make-cv-entry(
    "full",
    params,
    title: title,
    society: society,
    date: date,
    location: location,
    description: description,
    logo: logo,
    tags: tags,
    metadata: metadata,
  )
  _emit(
    "entry",
    title: title,
    society: society,
    date: date,
    location: location,
  )
}

/// Add the start of an entry to the CV. Use this together with one or more
/// `cv-entry-continued` calls to list multiple roles at the same company.
/// The start renders the company name and location, while each continued entry
/// adds a role with its own dates, description, and tags.
///
/// *Requires* `display_entry_society_first = true` in `metadata.toml`.
///
/// - society (str): The society of the entry (company, university, etc.).
/// - location (str): The location of the entry.
/// - logo (content | str): The logo of the society. If empty, no logo will be displayed. Pass `image("logo.png", alt: "Company logo")` so the PDF stays accessible (PDF/UA requires alt text).
/// - color (color): (optional) override the accent color for this entry.
/// - metadata (dictionary): (optional) the metadata read from the TOML file.
/// - awesome-colors (dictionary): (optional) the awesome colors of the CV.
///
/// ```example
/// >>> #set text(font: "Source Sans 3")
/// #block(width: 300pt)[
///   #cv-entry-start(
///     society: [XYZ Corporation],
///     location: [San Francisco, CA],
///     metadata: _metadata,
///   )
///   #cv-entry-continued(
///     title: [Data Scientist],
///     date: [2017 - 2020],
///     description: list(
///       [Analyzed large datasets with SQL and Python],
///     ),
///     metadata: _metadata,
///   )
/// ]
/// ```
/// -> content
#let cv-entry-start(
  society: "Society",
  location: "Location",
  logo: "",
  color: none,
  metadata: none,
  awesome-colors: _awesome-colors,
) = context {
  let metadata = _resolve-component-metadata(metadata)
  if not metadata.layout.entry.display_entry_society_first {
    panic(
      "display_entry_society_first must be true to use cv-entry-start. Set "
        + "[layout.entry] display_entry_society_first = true in metadata.toml, "
        + "or replace each cv-entry-start and cv-entry-continued group with "
        + "one cv-entry for each role.",
    )
  }

  let params = _prepare-entry-params(metadata, awesome-colors, color: color)

  _make-cv-entry(
    "start",
    params,
    society: society,
    location: location,
    logo: logo,
    metadata: metadata,
  )
  _emit("entry-start", society: society, location: location)
}

/// Add a continued entry to the CV. Must be used after a `cv-entry-start` call
/// to add an additional role at the same company. Multiple `cv-entry-continued`
/// calls can follow a single `cv-entry-start`.
///
/// *Requires* `display_entry_society_first = true` in `metadata.toml`.
///
/// - title (str): The title of the entry (role or position).
/// - date (str | content): The date(s) of the entry.
/// - description (str | array): The description of the entry. Can be a string or an array of strings.
/// - tags (array): The tags of the entry.
/// - color (color): (optional) override the accent color for this entry.
/// - metadata (dictionary): (optional) the metadata read from the TOML file.
/// - awesome-colors (dictionary): (optional) the awesome colors of the CV.
/// -> content
#let cv-entry-continued(
  title: "Title",
  date: "Date",
  description: "",
  tags: (),
  color: none,
  metadata: none,
  awesome-colors: _awesome-colors,
) = context {
  let metadata = _resolve-component-metadata(metadata)
  if not metadata.layout.entry.display_entry_society_first {
    panic(
      "display_entry_society_first must be true to use cv-entry-continued. Set "
        + "[layout.entry] display_entry_society_first = true in metadata.toml, "
        + "or replace each cv-entry-start and cv-entry-continued group with "
        + "one cv-entry for each role.",
    )
  }

  let params = _prepare-entry-params(metadata, awesome-colors, color: color)

  _make-cv-entry(
    "continued",
    params,
    title: title,
    date: date,
    description: description,
    tags: tags,
    metadata: metadata,
  )
  _emit("entry-continued", title: title, date: date)
}

/// Add a skill to the CV.
///
/// - type (str): The type of the skill. It is displayed on the left side.
/// - info (str | content): The information about the skill. It is displayed on the right side. Items can be separated by `#h-bar()`.
/// - type-width (relative | fraction | auto): The width of the type column.
///
/// ```example
/// >>> #set text(font: "Source Sans 3")
/// #block(width: 300pt)[
///   #cv-skill(
///     type: [Tech Stack],
///     info: [Python #h-bar() SQL #h-bar() Tableau],
///   )
/// ]
/// ```
/// -> content
#let cv-skill(type: "Type", info: "Info", type-width: 17%) = {
  let skill-type-style(str) = align(right, _part(
    "skill-type",
    (size: 10pt, weight: "bold"),
    _state-parts,
    str,
  ))
  let skill-info-style(str) = _part("skill-info", (:), _state-parts, str)

  grid(
    columns: (type-width, 1fr),
    inset: 0pt,
    column-gutter: 10pt,
    stroke: none,
    skill-type-style(type), skill-info-style(info),
  )
  _emit("skill", type: type)
  v(-6pt)
}

/// Add a skill with a level to the CV.
///
/// The level is rendered as a row of 5 circles: filled circles for the skill
/// level and empty circles for the remainder (e.g., level 3 shows 3 filled
/// and 2 empty circles).
///
/// - type (str): The type of the skill. It is displayed on the left side.
/// - level (int): The level of the skill (0--5). Rendered as filled/empty circles in the middle column.
/// - info (str | content): The information about the skill. It is displayed on the right side.
/// - type-width (relative | fraction | auto): The width of the type column.
///
/// ```example
/// >>> #set text(font: "Source Sans 3")
/// >>> #import "@preview/fontawesome:0.6.2": *
/// #block(width: 300pt)[
///   #cv-skill-with-level(
///     type: [Languages],
///     level: 4,
///     info: [English #h-bar() French #h-bar() Chinese],
///   )
/// ]
/// ```
/// -> content
#let cv-skill-with-level(
  type: "Type",
  level: 3,
  info: "Info",
  type-width: 17%,
) = {
  let skill-type-style(str) = align(right, _part(
    "skill-type",
    (size: 10pt, weight: "bold"),
    _state-parts,
    str,
  ))
  let skill-info-style(str) = _part("skill-info", (:), _state-parts, str)
  let skill-level-style(str) = {
    set text(size: 10pt, fill: _regular-colors.darkgray)
    for x in range(0, level) {
      [#fa-icon("circle", solid: true) ]
    }
    for x in range(level, 5) {
      [#fa-icon("circle") ]
    }
  }

  grid(
    columns: (type-width, auto, 1fr),
    inset: 0pt,
    column-gutter: 10pt,
    stroke: none,
    skill-type-style(type), skill-level-style(level), skill-info-style(info),
  )
  _emit("skill", type: type, level: level)
  v(-6pt)
}

/// Add a skill tag to the CV.
///
/// - skill (str | content): The skill to be displayed.
///
/// ```example
/// >>> #set text(font: "Source Sans 3")
/// #block(width: 300pt)[
///   #cv-skill-tag([AWS Certified])
///   #cv-skill-tag([Python])
/// ]
/// ```
/// -> content
#let cv-skill-tag(skill) = {
  let entry-tag-style(str) = align(center, _part(
    "skill-tag",
    (size: 10pt, weight: "regular"),
    _state-parts,
    str,
  ))
  box(
    inset: (x: 0.5em, y: 0.5em),
    fill: _regular-colors.subtlegray,
    radius: 3pt,
    entry-tag-style(skill),
  )
  h(5pt)
}

/// Add a Honor to the CV.
///
/// - date (str): The date of the honor.
/// - title (str): The title of the honor.
/// - issuer (str): The issuer of the honor.
/// - url (str): The URL of the honor.
/// - location (str): The location of the honor.
/// - color (color): (optional) override the accent color for this honor.
/// - awesome-colors (dictionary): (optional) The awesome colors of the CV.
/// - metadata (dictionary): (optional) The metadata read from the TOML file.
///
/// ```example
/// >>> #set text(font: "Source Sans 3")
/// #block(width: 300pt)[
///   #cv-honor(
///     date: [2022],
///     title: [AWS Certified Security],
///     issuer: [Amazon Web Services],
///     location: [Online],
///     metadata: _metadata,
///   )
/// ]
/// ```
/// -> content
#let cv-honor(
  date: "1990",
  title: "Title",
  issuer: "",
  url: "",
  location: "",
  color: none,
  awesome-colors: _awesome-colors,
  metadata: none,
) = context {
  let metadata = _resolve-component-metadata(metadata)
  let accent-color = _resolve-accent-color(color, awesome-colors, metadata)

  let parts = _yield-fill(_resolve-parts(metadata), color, ("honor-location",))
  let honor-date-style(str) = align(right, _part("honor-date", (:), parts, str))
  let honor-title-style(str) = _part(
    "honor-title",
    (weight: "bold"),
    parts,
    str,
  )
  let honor-issuer-style(str) = _part("honor-issuer", (:), parts, str)
  let honor-location-style(str) = align(right, _part(
    "honor-location",
    (weight: "medium", fill: accent-color, style: "oblique"),
    parts,
    str,
  ))

  grid(
    columns: (16%, 1fr, 15%),
    inset: 0pt,
    column-gutter: 10pt,
    align: horizon,
    stroke: none,
    honor-date-style(date),
    if issuer == "" {
      honor-title-style(title)
    } else if url != "" {
      [
        #honor-title-style(link(url)[#title]), #honor-issuer-style(issuer)
      ]
    } else {
      [
        #honor-title-style(title), #honor-issuer-style(issuer)
      ]
    },
    honor-location-style(location),
  )
  _emit("honor", title: title, issuer: issuer, date: date)
  v(-6pt)
}

/// Add the publications to the CV by reading a bib file.
///
/// When `ref-full` is `true`, all entries in the bib file are displayed.
/// When `ref-full` is `false`, only the entries whose keys appear in
/// `key-list` are included, allowing selective publication lists.
///
/// - bib (bibliography): The `bibliography` object with the path to the bib file.
/// - key-list (list): The list of bib keys to include when `ref-full` is `false`.
/// - ref-style (str): The reference style of the publication list (e.g., `"apa"`).
/// - ref-full (bool): Whether to show all entries (`true`) or only those in `key-list` (`false`).
/// -> content
#let cv-publication(
  bib: "",
  ref-style: "apa",
  ref-full: true,
  key-list: (),
) = {
  // Wrap the bibliography itself, not the output of a `show bibliography`
  // rule: a label placed on a show rule's output is not queryable.
  let body = {
    set bibliography(title: none, style: ref-style, full: ref-full)
    if not ref-full {
      for key in key-list {
        cite(label(key), form: none)
      }
    }
    bib
  }
  _part("publication", (:), _state-parts, body)
  _emit(
    "publication",
    mode: if ref-full { "full" } else { "selected" },
    keys: if ref-full { () } else { key-list.map(str) },
  )
}

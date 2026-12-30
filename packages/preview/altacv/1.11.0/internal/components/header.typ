// The page header, laid out from the slots `sections/header.typ` maps
// the CV and preferences onto: the name line, tagline, objective and
// contact bar, with an optional photo, other images and QR around them.

#import "../design/styles.typ": _part
#import "../context.typ": _theme
#import "../icons.typ": _glyph
#import "../primitives.typ": _link-if, _logo
#import "qr.typ": _qr-render

// The photo centred above or below the text (`position`, `top` or
// `bottom`), the QR at the top row's left. `photo` and `qr` are `none`
// when absent.
#let _centred-layout(
  header-text,
  qr-size,
  theme,
  body-size,
  photo,
  qr,
  position,
) = {
  let (ornament-gutter, photo-gap, ..) = theme.header
  // Full-width `block` centres the photo against the page (a bare
  // `align(center, box)` centres against the inline position). The
  // `qr-size` spacer balances the QR so the content stays centred
  // page-wise. Only the top row gets the QR grid, so the QR stays at
  // the header's top corner whichever way the stack runs. The row gap
  // is an explicit `v(...)` because block spacing inside a grid cell
  // is consumed by the cell.
  let centred-photo = if photo != none {
    block(width: 100%, align(center, photo))
  }
  let with-qr(content) = if qr == none {
    content
  } else {
    grid(
      columns: (auto, 1fr, auto),
      align: top,
      column-gutter: ornament-gutter,
      qr, content, box(width: qr-size),
    )
  }
  let (first, second) = if centred-photo == none {
    (header-text, none)
  } else if position == top {
    (centred-photo, header-text)
  } else {
    (header-text, centred-photo)
  }
  with-qr(first)
  if second != none {
    v(photo-gap * body-size)
    second
  }
}

// The text between each side's ornaments (`_header-sides`), each side
// a row. Absent ornaments are dropped rather than left as empty cells,
// which would add a stray gutter.
#let _side-layout(header-text, theme, sides) = {
  let gutter = theme.header.ornament-gutter
  let side(items) = {
    let items = items.filter(x => x != none)
    if items != () { stack(dir: ltr, spacing: gutter, ..items) }
  }
  let cells = (
    (side(sides.left), auto),
    (header-text, 1fr),
    (side(sides.right), auto),
  ).filter(((cell, _)) => cell != none)
  if cells.len() == 1 {
    header-text
  } else {
    grid(
      columns: cells.map(((_, col)) => col),
      align: top,
      column-gutter: gutter,
      ..cells.map(((cell, _)) => cell),
    )
  }
}

// The name line, `name` labelled (`_page-header`). Inside the template
// (`title`), the `title` element, styled by `_level-headings`;
// standalone, the one level-1 heading, its styles `set` around it, so
// the bookmarks nest the sections under the person. A user's rule on
// either element restyles it.
#let _name-line(name, theme, body-size, title: false) = if title {
  std.title(name)
} else {
  block(
    spacing: 0pt,
    below: theme.header.name-below * body-size,
    [#heading(level: 1, {
      set text(
        theme.type.display.size * body-size,
        fill: theme.colours.name,
        weight: theme.type.display.weight,
      )
      name
    })<alta-internal-name>],
  )
}

// A line of the header's text, `below` apart from the next.
#let _header-line(below, body) = block(spacing: 0pt, below: below, body)

// The tagline, then the objective (a forward-looking goal) close
// under it, so the two read as one unit: who, then what next. The
// objective is set apart as a summary's preamble is
// (`treatment.preamble`, italic by default). It is `<alta-objective>`
// inside `<alta-summary>`, the part it was until it moved into the
// header, so a rule on either reaches it.
#let _tagline(tagline, objective, theme, body-size) = {
  let (tagline-below, objective-gap, ..) = theme.header
  if tagline != none {
    _header-line(
      if objective != none { objective-gap } else { tagline-below } * body-size,
      {
        set text(
          theme.type.title.size * body-size,
          fill: theme.colours.tagline,
          weight: theme.font-weight.bold,
        )
        _part("tagline", tagline)
      },
    )
  }
  if objective != none {
    _header-line(tagline-below * body-size, (theme.treatment.preamble)(
      // `#[]` gives the outer label an element of its own.
      _part("summary", [#_part("objective", objective)#[]]),
    ))
  }
}

// `contacts` are rows, each its own line, of `(glyph, value, url)`
// records with an optional `alt`, linked where `url` is set. `glyph`
// is a FontAwesome name, Solid or a brand mark (`_glyph`'s default
// `solid: true` draws either). A `box` per entry, so a long row wraps
// between entries, never between an icon and its text. The bar's text
// styles are `set` around the entries, each a `_part`.
#let _contact-bar(contacts, theme, body-size) = {
  let contact-gap = theme.header.contact-gap
  let size = theme.header.contact-size * body-size
  // The gap after the icon is the body's, not the bar's smaller text's.
  let bar-icon = _glyph.with(
    size: size,
    fill: theme.colours.accent,
    gap: theme.icon.gap * body-size,
  )
  set text(size, weight: theme.font-weight.bold)
  contacts
    .map(row => row
      .map(entry => box({
        bar-icon(entry.glyph, alt: entry.at("alt", default: none))
        _link-if(entry.url, _part("contact", entry.value))
      }))
      .join(h(contact-gap * body-size)))
    .join(linebreak())
  // Inherits `par.spacing`, so the gap tracks the rest of the document.
  parbreak()
}

// The images beside the header's text, each side in page order:
// `images`' `auto` is `photo`, anything else drawn as given at the
// photo's `height` (`_logo`). The QR code takes the side without the
// photo, at the page's edge (the left, with the photo on neither), even
// with no photo, so adding one later doesn't move it.
#let _header-sides(images, photo, qr, height) = {
  let (left, right) = (left: (), right: ()) + images
  // Adding a logo shouldn't silently drop the photo.
  if photo != none and auto not in left + right {
    panic(
      "The header's images (`header-images`, or cv-header()'s `images`) don't place the photo: add `auto` where it goes, e.g. (left: (auto,), right: (image(\"logo.svg\", alt: \"Acme\"),)), or remove the photo.",
    )
  }
  let draw(items) = items.map(i => if i == auto {
    photo
  } else {
    _logo(i, height)
  })
  let qr = if qr == none { () } else { (qr,) }
  let (l, r) = (draw(left), draw(right))
  if auto in left { (left: l, right: r + qr) } else { (left: qr + l, right: r) }
}

// `name`, `photo` (framed by `_photo`) and `qr-url` are `none` when
// absent; `photo-position` is the side of the text the photo takes:
// `left` or `right`, or centred at the `top` or `bottom`. `images`,
// when set, places it and other images instead (`_header-sides`), at
// `image-height`. `title` sets the name as the `title` element
// (`_name-line`).
#let _page-header(
  name: none,
  tagline: none,
  objective: none,
  contacts: (),
  text-align: left,
  uppercase: false,
  photo: none,
  photo-position: none,
  images: none,
  image-height: none,
  qr-url: none,
  title: false,
) = context {
  let body-size = text.size
  let theme = _theme()
  // Small enough to stay clear of the contact bar, large enough to
  // scan in print. Filled with `accent` to match the other ornaments.
  let qr-size = theme.header.qr * body-size
  let header-text = align(text-align, {
    if name != none {
      let name = _part("name", name)
      _name-line(
        if uppercase { upper(name) } else { name },
        theme,
        body-size,
        title: title,
      )
    }
    _tagline(tagline, objective, theme, body-size)
    _contact-bar(contacts, theme, body-size)
  })
  let qr = if qr-url != none {
    _qr-render(qr-url, qr-size, theme.colours.accent)
  }
  if images == none and photo-position in (top, bottom) {
    _centred-layout(
      header-text,
      qr-size,
      theme,
      body-size,
      photo,
      qr,
      photo-position,
    )
  } else {
    // A side `photo-position` is the photo alone on that side.
    let images = if images != none {
      images
    } else if photo-position == left {
      (left: (auto,))
    } else {
      (right: (auto,))
    }
    _side-layout(header-text, theme, _header-sides(
      images,
      photo,
      qr,
      image-height,
    ))
  }
}

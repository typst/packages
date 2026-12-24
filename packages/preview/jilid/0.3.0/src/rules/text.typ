#import "../utils.typ": styled

#let text-rules(cfg, body) = {
  let style = cfg.text
  if style.font == auto { let _ = style.remove("font") }
  set text(..((lang: cfg.lang) + style))

  show footnote.entry: set text(size: cfg.footnote.size) if (
    cfg.footnote.size != auto
  )

  show link: it => {
    if type(it.dest) == str {
      let style = cfg.link
      if style.at("font", default: auto) == auto {
        style.font = if cfg.code.font == auto { "DejaVu Sans Mono" } else {
          cfg.code.font
        }
      }
      styled(style, it)
    } else {
      it
    }
  }

  body
}

// Rules for the paragraph and list layout.
// The front matter and the appendices get them too.
#let para-rules(cfg, body) = {
  let p = cfg.paragraph
  set par(
    justify: p.justify,
    first-line-indent: (amount: p.indent, all: true),
    leading: p.leading,
    spacing: p.spacing,
  )
  let w = cfg.list.marker-width
  set enum(
    indent: cfg.list.indent,
    body-indent: 0pt,
    number-align: start + top,
    numbering: (..n) => box(width: w, align(left, numbering("1.", ..n))),
  )
  set list(
    indent: cfg.list.indent,
    body-indent: 0pt,
    marker: ([•], [‣], [–]).map(m => box(width: w, align(left, m))),
  )
  body
}

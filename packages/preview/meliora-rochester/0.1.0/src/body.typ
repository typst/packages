// Block-level body elements: verbatim, quotations.

#import "metrics.typ": *
#import "page-shrink.typ": body-stream, end-marker, nested

/// `\topsep` + `\parskip` around `verbatim` (12pt class: 10pt + 4pt).
#let verbatim-space = 10 * tpt + par-skip

/// A raw block set like LaTeX's `verbatim`: one line per source line at the
/// body line spacing. Long lines run into the margin instead of wrapping.
#let show-raw-block(it) = block(above: verbatim-space, below: verbatim-space, {
  set par(justify: false, first-line-indent: 0pt)
  // A box as wide as its line cannot wrap.
  show raw.line: it => context box(width: measure(it.body).width, it.body)
  it
  end-marker(body-stream)
})

/// Typewriter characters that LaTeX's OT1 encoding prints as other glyphs:
/// straight quotes become curly, `^` and `~` become accents.
#let ot1-typewriter-glyphs = ("'": "’", "`": "‘", "^": "ˆ", "~": "˜")

/// Show rule for raw text that substitutes the OT1 typewriter glyphs.
#let show-raw-ot1(it) = {
  show regex("['`^~]"): match => ot1-typewriter-glyphs.at(match.text)
  it
}

/// Space above a `quote`: `\topsep` (9pt) + `\parsep` (5pt); below: `\topsep`
/// (10pt) + `\parskip`.
#let quote-above = 9 * tpt + 5 * tpt
#let quote-below = 10 * tpt + par-skip

/// A block quotation set like LaTeX's `quote` environment: indented
/// `\leftmargini` on both sides; paragraphs separated by `\parsep` and not
/// indented.
#let show-quote-block(it) = block(
  above: quote-above,
  below: quote-below,
  inset: (x: list-indent),
  nested({
    set par(first-line-indent: 0pt, spacing: 5 * tpt)
    it.body
    if it.attribution != none {
      linebreak()
      h(1fr)
      [--- ]
      it.attribution
    }
  }) + end-marker(body-stream),
)

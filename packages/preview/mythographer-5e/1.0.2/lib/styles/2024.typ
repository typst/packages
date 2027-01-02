// The 2024 look: the values `default-config-24` shows and that every config
// group with `style: 2024` (or `auto` under a 2024 document) starts from.
// Same keys as the 2014 preset: an override written for one edition applies
// to the other.
//
// Modelled on the 2024 core books: a light paper page; a lighter book serif
// (Libertinus Serif, bundled with Typst) with true small caps; dark maroon
// section headings with thin gold rules; centered part/chapter openers with a
// small gold label; tan table stripes; mauve sidebars; a plain text footer.
// Original artwork in assets/footer/2024 and assets/decoration/2024 (SVG
// sources next to the PNGs), used through `ornament(..)`: replacing an
// ornament in the config's `ornaments` replaces it here. The page texture is assets/paper/default-2024.jpg (the 2014 paper, recolored).
#import "../utils/config-utils.typ": colors, font-family, font-size, font-weight
#import "../utils/utils.typ": faux-smallcaps, merge-dicts
#import "../components/monster/styles.typ": monster-2024
#import "../components/ornament.typ": ornament
#import "2014.typ" as p14

#let style = 2024

#let serif = font-family.main2024
#let sans = font-family.secondary
#let rule = line(stroke: (paint: colors.gold2024, thickness: 0.8pt), length: 100%)
#let heading-text(size) = (fill: colors.titlered2024, font: serif, weight: font-weight.normal, size: size)

#let page = (
  paper: "us-letter",
  fill: colors.paper2024,
  background: image("/assets/paper/default-2024.jpg", width: 100%, height: 100%),
  // as `x` / `y`, so a user's `left`, `top`, `inside` / `outside` merge over it
  margin: (x: 0.70in, y: 0.75in),
)

#let theme-base = merge-dicts(
  p14.theme-base,
  (
    text: (
      fill: colors.ink2024,
      font: serif,
      size: 10.5pt,
      tracking: 0pt,
    ),
    heading: (
      // Part and chapter openers: a small gold label over a large dark title,
      // centered (the label is "Part N" / "Chapter N").
      level-1: (
        decoration: ornament("chapter", width: 50%),
        text: (fill: colors.titledark2024, font: serif, size: 34pt, stroke: none),
        text-style: smallcaps,
        label: (
          text: (fill: colors.gold2024, size: font-size.LARGE, tracking: 0.12em),
          text-style: upper,
        ),
      ),
      level-2: (
        decoration: ornament("chapter", width: 58%),
        text: (fill: colors.titledark2024, font: serif, size: 30pt, stroke: none),
        text-style: smallcaps,
        label: (
          text: (fill: colors.gold2024, size: font-size.Large, tracking: 0.12em),
          text-style: upper,
        ),
      ),
      level-3: (text: heading-text(font-size.LARGE), text-style: smallcaps),
      level-4: (
        text: heading-text(font-size.Large),
        text-style: smallcaps,
        decorative-line: rule,
        spacing: 2pt,
      ),
      level-5: (text: heading-text(font-size.large), text-style: smallcaps),
      // run-in paragraph titles: bold, as "Step 1: Lay Out the Premise."
      level-6: (text: (font: serif, size: 10.5pt, weight: font-weight.bold), text-style: none),
      level-7: (text: (font: serif, size: 10.5pt, weight: font-weight.bold, style: "italic"), text-style: none),
    ),
    outline: (
      // no rule under the parts: the 2024 contents use plain leaders
      decorative-spacer: none,
      heading: (
        level-1: (
          text: (fill: colors.titlered2024, font: serif, weight: font-weight.bold, size: font-size.Large),
          text-style: smallcaps,
        ),
        level-2: (
          text: (fill: colors.titlered2024, font: serif, weight: font-weight.bold, size: 10.5pt),
          text-style: none,
        ),
        level-3: (
          text: (fill: colors.ink2024, font: serif, weight: font-weight.normal, size: 10.5pt),
          text-style: none,
        ),
        level-4: (
          text: (fill: colors.ink2024, font: serif, weight: font-weight.normal, size: font-size.small),
          text-style: none,
        ),
        level-5: (
          text: (fill: colors.ink2024, font: serif, weight: font-weight.normal, size: font-size.small),
          text-style: none,
        ),
      ),
    ),
    table: (
      // small caps (imitated: the sans has none)
      title: (
        text: (
          fill: colors.ink2024,
          font: sans,
          weight: font-weight.bold,
          size: font-size.normalsize,
          tracking: 0.03em,
        ),
        text-style: faux-smallcaps,
      ),
      header: (text: (fill: colors.ink2024, font: sans, weight: font-weight.bold)),
      text: (fill: colors.ink2024, font: sans, size: font-size.small),
      cell: (primary: (fill: colors.tablestripe2024), secondary: (fill: none)),
    ),
    dropcap: (
      dropcap: (height: 3, justify: true, gap: 3pt, font: serif, fill: colors.gold2024),
      first-line-style: smallcaps,
    ),
    area: (
      heading: (
        level-1: (text: heading-text(font-size.Large)),
        level-2: (text: heading-text(font-size.normalsize)),
      ),
      text: (fill: colors.ink2024, font: serif),
      decorative-line: rule,
    ),
    commentbox: (
      // the numbered notes of the 2024 books: a light box in a double frame,
      // concave top corners and cut bottom ones, the number on the top-left
      // corner; `background` is used when it's too tall for its column
      frame: (
        stroke: 2pt + colors.frame2024,
        inner: 0.6pt + colors.frame2024,
        gap: 1.4pt,
        shape: (top-left: "concave", top-right: "concave", bottom-right: "chamfer", bottom-left: "chamfer"),
        notch: 8pt,
        fill: white.transparentize(30%),
        inset: (x: 1.2em, y: 1em),
        spacing: 1.2em,
      ),
      badge: (
        fill: colors.badge2024,
        stroke: 1pt + white,
        size: 1.5em,
        text: (fill: white, font: sans, weight: font-weight.bold, size: font-size.footnotesize),
        // on the top-left corner of the frame
        dx: 0pt,
        dy: 0pt,
      ),
      background: (fill: white.transparentize(40%), stroke: 0.5pt + colors.footer2024),
      heading: (
        level-1: (
          text: (
            font: sans,
            fill: colors.ink2024,
            weight: font-weight.bold,
            size: font-size.normalsize,
            tracking: 0.03em,
          ),
          text-style: faux-smallcaps,
        ),
      ),
      text: (font: sans, size: font-size.small, fill: colors.ink2024),
    ),
    feat: (
      heading: (
        level-1: (text: heading-text(font-size.large)),
        level-2: (text: (fill: colors.ink2024, font: serif, size: font-size.normalsize, weight: font-weight.normal)),
      ),
      text: (fill: colors.ink2024, font: serif, size: 10.5pt),
      decorative-line: rule,
    ),
    item: (
      heading: (
        level-1: (text: heading-text(font-size.large)),
        level-2: (text: (font: serif, size: font-size.normalsize, weight: font-weight.normal)),
      ),
      text: (font: serif, size: 10.5pt, fill: colors.ink2024),
    ),
    image: (
      // two gold lines with concave corners (concentric: the same notch), the
      // picture cut to the inner one, the page showing between them
      frame: (
        stroke: 1.6pt + colors.imagegold2024,
        shape: "concave",
        notch: 9pt,
        inner: 0.7pt + colors.imagegold2024,
        inner-offset: 2.2pt,
        inner-shape: "concave",
        inner-notch: 9pt,
        inset: 0pt,
        corner: none,
        clip: "inner",
      ),
      caption: (
        // letter-spaced, hand-lettered small caps (the font has them: no text-style)
        text-style: none,
        align: center,
        width: 80%,
        inside: (
          text: (fill: white, font: font-family.caption, size: 9pt, style: "normal", tracking: 0.07em),
          backdrop: black.transparentize(40%),
          inset: (x: 1.2em, top: 1.8em, bottom: 1.1em),
          header: ornament("caption", width: 60%),
          footer: none,
        ),
        outside: (
          text: (fill: colors.ink2024, font: font-family.caption, size: 9pt, style: "normal", tracking: 0.06em),
          gap: 0.6em,
          header: none,
          footer: none,
        ),
      ),
      spacing: 1.1em,
    ),
    readaloud: (
      // not in the DMG (it has no read-aloud text): a quiet box in the same
      // palette, a gold rule on the left and no corner ornaments
      block: (
        stroke: (left: 2pt + colors.gold2024, right: none),
        fill: colors.readaloud2024,
        inset: (x: 1em, y: 0.8em),
      ),
      corner: (fill: colors.gold2024, draw: none),
      text: (fill: colors.ink2024, font: serif, size: 0.95em),
    ),
    sidebar: (
      background: (fill: colors.sidebar2024),
      edge: (fill: colors.sidebaredge2024),
      heading: (
        level-1: (
          text: (
            font: sans,
            fill: colors.ink2024,
            weight: font-weight.bold,
            size: font-size.normalsize,
            tracking: 0.03em,
          ),
          text-style: faux-smallcaps,
        ),
      ),
      text: (font: sans, size: font-size.small, fill: colors.ink2024),
    ),
    spell: (
      title: (text: (fill: colors.titlered2024, font: serif, size: font-size.large)),
      text: (font: serif, size: 10.5pt, fill: colors.ink2024),
    ),
    // The cover: as a part opener (a gold label over a large title and the
    // flourish), centered; over cover art, at the bottom of the page.
    title-page: (
      position: (plain: horizon, image: bottom),
      dy: (plain: 0%, image: 5%),
      label: (
        text: (fill: colors.gold2024, font: serif, size: font-size.Large, tracking: 0.12em),
        text-style: upper,
      ),
      title: (
        text: (fill: colors.titledark2024, font: serif, size: 46pt, weight: font-weight.normal),
        text-style: smallcaps,
      ),
      decoration: ornament("chapter", width: 45%),
      subtitle: (
        text: (fill: colors.titlered2024, font: serif, size: font-size.Large, style: "normal"),
        text-style: smallcaps,
      ),
      author: (
        text: (fill: colors.ink2024, font: serif, size: font-size.normalsize, tracking: 0.1em),
        text-style: upper,
      ),
      date: (text: (fill: colors.footer2024, font: serif, size: font-size.small)),
      publisher: (align: bottom + center, width: 14%),
      on-image: (
        fill: colors.paper2024,
        label-fill: none,
        title-stroke: none,
        scrim: black.transparentize(25%),
        scrim-height: 55%,
      ),
    ),
    credits-page: (
      title: (
        text: (fill: colors.titlered2024, font: serif, size: font-size.Huge),
        text-style: smallcaps,
      ),
      text: (fill: colors.ink2024, font: serif, size: font-size.small),
      role: (text: (fill: colors.ink2024, weight: font-weight.bold), text-style: none),
      label: (text: (fill: colors.titlered2024, weight: font-weight.bold), text-style: none),
      legal: (text: (fill: colors.footer2024, size: 7pt)),
    ),
    // A plain line of text: page number and "CHAPTER N | TITLE" on the outer
    // side of the page, no images. dx/dy shift it from that position.
    footer: (
      // from the paper's edges, where the 2014 footer has its number and
      // label (switching styles doesn't move the footer): the number and the
      // label from the outer side, their baseline from the bottom, the art
      // from the sides (`none`: inside the footer, `image.scale` of its width)
      edge: (number: 9.5pt, label: 45pt, bottom: 35pt, x: 20pt),
      // the height of the art's hairline, as a fraction of the art: the text sits on it
      rule-at: 50%,
      // the art along the page bottom, behind the line (assets/footer/2024/*.svg)
      image: (
        left: ornament("footer-left"),
        right: ornament("footer-right"),
        scale: 100%,
      ),
      number: (
        text: (fill: colors.footer2024, font: serif, size: font-size.large, weight: font-weight.normal),
        dx: 0pt,
        dy: 0pt,
      ),
      chapter: (
        text: (fill: colors.footer2024, font: serif, size: 7.5pt, weight: font-weight.normal, tracking: 0.1em),
        text-style: upper,
        dx: 0pt,
        dy: 0pt,
      ),
    ),
  ),
)

#let theme = {
  let t = theme-base
  // the statblock look is replaced, not merged: the two styles use different keys
  t.insert("monster", merge-dicts(monster-2024, p14.theme-base.monster))
  t
}

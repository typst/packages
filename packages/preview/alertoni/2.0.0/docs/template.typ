#import "imports.typ": *


#let package-name = "Alertoni"
#let typst-toml = toml("../typst.toml")
#import "@preview/alertoni:2.0.0" as alertoni



#let pill(content, fill) = {
  box(text(font: "Fantasque Sans Mono", content), inset: (x: 3pt), outset: (y: 3pt), fill: fill, radius: 3pt)
}

#let tytyp = (
  content: pill([content], rgb("#b5d7f4")),
  array: pill([array], rgb("#f9dfff")),
  dictionary: pill([dictionary], rgb("#f9dfff")),
  arguments: pill([arguments], rgb("#ffdfdf")),
  "none": pill([none], rgb("#ff9999")),
  "auto": pill([auto], rgb("#ff9999")),
  integer: pill([integer], rgb("#ffecbf")),
  datetime: pill([datetime], rgb("#b7daec")),
  color: pill([color], gradient.linear(
    angle: 7deg,
    (rgb("#7cd5ff"), 0%),
    (rgb("#a6fbca"), 33%),
    (rgb("#fff37c"), 66%),
    (rgb("#ffa49d"), 100%),
  )),
  gradient: pill([gradient], gradient.linear(
    angle: 7deg,
    (rgb("#7cd5ff"), 0%),
    (rgb("#ffa49d"), 100%),
  )),
  string: pill([string], rgb("#d1ffe2")),
  length: pill([length], rgb("#ffecbf")),
  function: pill([function], rgb("#d1d4fd")),
  "or": text(0.8em, [or])
)


#let icon-package(color, ..args) = image(bytes(`<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="`.text + color.to-hex() + `" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="icon icon-tabler icons-tabler-outline icon-tabler-package">
	<path stroke="none" d="M0 0h24v24H0z" fill="none" />
	<path d="M12 3l8 4.5l0 9l-8 4.5l-8 -4.5l0 -9l8 -4.5" />
	<path d="M12 12l8 -4.5" />
	<path d="M12 12l0 9" />
	<path d="M12 12l-8 -4.5" />
	<path d="M16 5.25l-8 4.5" />
</svg>`.text), ..args)


#let package = (
  color: blue,
  icon: icon-package(white, height: 1em),
  title: (package-name),
)


#let package-func(title, icon, content, paint, type, supplement, ref, ..args) = {
  box(fill: paint.lighten(80%), outset: (y: 0.15em), inset: (right: 0.25em), radius: 0.2em, grid(
    columns: 2,
    align: horizon,
    gutter: 0.25em,
    text(top-edge: "bounds", bottom-edge: "bounds", white, box(
      grid(
        columns: 2,
        gutter: 0.25em,
        icon, strong(title),
      ),
      fill: paint,
      outset: (y: 0.15em),
      inset: (x: 0.15em),
      radius: 0.2em,
    )),
    content,
  ))
}


/* -------------------------------------------------------------------------- */
/*                                  FUNCTIONS                                 */
/* -------------------------------------------------------------------------- */
#let example-inset = 2mm
#let example-gutter = 4mm


#let raw-block(raw, width: 90%, height: auto) = {
  show std.raw: set text(9pt)
  align(center, block(inset: example-inset, width: width, height: height, stroke: gray + 0.5pt, radius: example-inset / 2, align(left,raw), fill: white))
}


#let example-renderer(it, dir: ltr) = {

  let visible-lines = () // fake code
  let bts-lines = () // hidden execution

  for l in it.lines {
    if l.text.starts-with("{deco}") {
      visible-lines.push(l.text.slice(6))
      
    } else if l.text.starts-with("{hide}") {
      bts-lines.push(l.text.slice(6))

    } else {
      visible-lines.push(l.text)
      bts-lines.push(l.text)
    }
  }

  visible-lines = visible-lines.join("\n")
  bts-lines = bts-lines.join("\n")



  let code-block(width: 100%, height: auto) = {
    block(inset: example-inset, width: width, height: height, stroke: gray + 0.5pt, radius: example-inset, {
      show raw: set text(8.5pt)
      raw(visible-lines, lang: "typst", block: true)
    })
  }

  let preview-block(width: 100%, height: auto) = {
    block(inset: example-inset, clip: true, width: width, height: height, stroke: (paint: gray, thickness: 0.5pt, dash: "dashed"), radius: example-inset, {
      set text(lang: "en", hyphenate: true, region: "CH", font: ("Atkinson Hyperlegible Next", "Noto Color Emoji"), 10pt)
      eval(bts-lines, mode: "markup", scope: (
        at: alertoni,
        styles: alertoni.styles
      ))
    })
  }

  layout(size => {
    let (w, h) = (size.width, size.height)

    let c = measure(code-block(), width: (w - example-gutter) / 2)
    let p = measure(preview-block(), width: (w - example-gutter) / 2)

    let height = calc.max(c.height, p.height)

    grid(
      columns: (w / 2 - example-gutter / 2,) * 2,
      column-gutter: example-gutter,
      code-block(height: height),
      preview-block(height: height)
    )
  })
}

/* -------------------------------------------------------------------------- */
/*                                  TEMPLATE                                  */
/* -------------------------------------------------------------------------- */


#let template(body) = {
  set smartquote(
    quotes: (
      double: (sym.quote.chevron.double.l, sym.quote.chevron.double.r),
      single: (sym.quote.chevron.l, sym.quote.chevron.r),
    ),
  )

  set page(
    paper: "a4",
    margin: (x: 2cm, y: 2.5cm),
    footer: block(
      width: 100%,
      stroke: (top: (paint: gray, thickness: 0.5pt, dash: "dashed")),
      inset: (top: 0.5em),
      align(
        center,
        context [#counter(page).at(here()).first() #text(gray, [/]) #counter(page).final().first()],
      ),
    ),
    header: context if here().page() != 1 {
      block(width: 100%, stroke: (bottom: (paint: gray, thickness: 0.5pt, dash: "dashed")), inset: (bottom: 0.5em))[
        #alertoni.callout(
          type: package,
          text(number-width: "tabular", text(font: "JetBrains Mono",typst-toml.package.version)),
          style: package-func,
        )
        #h(1fr)
        _Package Documentation_
      ]
    },
  )

  set text(lang: "en", hyphenate: true, region: "CH", font: ("Atkinson Hyperlegible Next", "Noto Color Emoji"), 10pt)
  set par(justify: true)

  show heading.where(level: 1): set text(20pt)
  show heading.where(level: 1): set block(above: 2cm, below: 1em)
  show heading.where(level: 1, outlined: true): set heading(numbering: (..n) => (
    text(blue, numbering("I", ..n)) + text(gray, weight: "regular", [ \\])
  ))

  show heading.where(level: 2): set block(below: 1em, above: 1cm)
  show heading.where(level: 2): set heading(numbering: (..n) => {
    [#text(gray, weight: "regular", numbering("I.", n.at(0)))#text(blue, numbering("1", n.at(1)))]
  })

  show heading.where(level: 3): set block(below: 1em, above: 8mm)
  show heading.where(level: 3): set heading(numbering: (..n) => {
    [#text(gray, weight: "regular", numbering("I.1.", ..n.pos().slice(0, 2)))#text(blue, numbering("a", ..n
        .pos()
        .slice(2, 3)))]
  })

  set list(marker: text(blue, sym.bullet))

  set enum(numbering: n => box(inset:(x: 0.2em), radius: 0.2em, text(
    blue,
    weight: "bold",
    top-edge: "bounds",
    bottom-edge: "bounds",
    number-width: "tabular",
    numbering("1.", n),
  )), indent: 0.5em)

  show raw: set text(font: "JetBrains Mono", 0.9em)
  show raw.where(block: false): set text(1.25em)
  show raw.where(block: false): it => {
    if it.lang != none and it.lang.starts-with("boxed-") {
      set text(1.15em)
      box(inset: (x: 0.2em), outset: (y: 0.3em), radius: 0.3em, stroke: 0.5pt + gray,
        raw(it.text, lang: it.lang.trim("boxed-"))
      )
    } else {
      it
    }
  }

  show divider: set align(center)
  show divider: block(above: 1cm, below: 1cm, text(
    blue,
    top-edge: "bounds",
    bottom-edge: "bounds", {
      show "<": set text(font: "JetBrains Mono")
      [\<$ast.op$\> #box(line(length: 60%, stroke: blue + 0.75pt), baseline: -0.24em) \<$ast.op$\>]
    }
  ))

  show raw.where(block: true): it => {
    if it.lang.starts-with("block-fw-") {
      raw-block(raw(it.text, lang: it.lang.slice(9)), width: 100%)
    } else if it.lang.starts-with("block-") {
      raw-block(raw(it.text, lang: it.lang.slice(6)))
    } else {
      it
    }
  }

  show raw.where(block: true, lang: "horizontal-example"): example-renderer.with(dir: ltr)

  show link: set text(blue, font: "JetBrains Mono", 0.9em)
  show link: underline.with(offset: 0.15em)

  set underline(offset: 0.15em)
  set raw(lang: "boxed-typst")

  body
}

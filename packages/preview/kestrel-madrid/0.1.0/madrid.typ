#let fit-label(value) = layout(size => {
  let actual = measure(value, width: 3000pt).width
  if actual > size.width {scale(x: size.width / actual * 100%, origin: center, reflow: true, box(width: actual + 0.1pt, value))} else {value}
})
#let ocean = rgb("#3333b2")
#let madrid-accent = state("madrid-accent", ocean)
#let indigo = rgb("#262686")
#let deep = rgb("#191959")
#let frames = counter("madrid.frames")
#let handout = sys.inputs.at("handout", default: "false") == "true"

#let shadowed(body, centered: false) = layout(size => {
  let box-size = measure(body, width: size.width)
  block(width: 100%)[
    #for i in range(5) {
      place(top + left, dx: (4 + i) * 0.5pt - (if centered {4pt} else {0pt}), dy: (4 + i) * 0.5pt,
        rect(width: 100% + 8pt, height: box-size.height, radius: 4pt,
          fill: rgb("#00000015"), stroke: none))
    }
    #body
  ]
})

#let ball(value) = box(baseline: 0.17em, circle(radius: 0.56em,
  fill: gradient.radial(rgb("#bcbcf2"), deep, center: (36%, 30%), radius: 72%),
  inset: 0pt, align(center + horizon, text(size: 0.72em, fill: white, value))))

#let deck(title: [], subtitle: [], author: [], institute: [], date: [],
  short: auto, short-author: auto, short-institute: auto,
  font: "Libertinus Serif",
  ratio: "4:3", navigation: true, logo: none, watermark: none, header: false, accent: ocean, body) = {
  let w = if ratio == "4:3" {128mm} else {160mm}
  assert(ratio in ("4:3","16:9"))
  let who = if short-author == auto {author} else {short-author}
  let org = if short-institute == auto {institute} else {short-institute}
  let fonts = if type(font) == str { (font,) } else {font}
  set text(font: if fonts.len() > 0 {fonts} else {"Libertinus Serif"}, size: 10.9pt, hyphenate: false)
  set par(leading: 0.54em, spacing: 0.65em)
  set table(stroke: none, inset: (x: 6pt, y: 2pt))
  set list(marker: text(size: 0.54em, ball([])))
  set enum(numbering: n => ball(str(n)))
  set page(width: w, height: if ratio == "4:3" {96mm} else {90mm}, margin: (x: 10.75pt, top: if header {10pt} else {0pt}, bottom: 18pt),
    background: watermark, foreground: if logo != none {align(right + bottom, pad(right: 5pt, bottom: 21pt, logo))},
    header-ascent: 0pt,
    header: if header {context {
      let names = query(metadata).filter(m => type(m.value) == dictionary and "madrid" in m.value and m.location().page() <= here().page())
      move(dx: -10.75pt, block(width: w, height: 10pt, fill: deep, inset: (x: 8pt),
        align(horizon, text(size: 6pt,fill: white, if names.len() == 0 {[]} else {names.last().value.madrid}))))
    }},
    footer-descent: 0%, footer: context {
      let p = here().page()
      let last = counter(page).final().first()
      let menus = query(metadata.where(value: "madrid-agenda"))
      let menu = if menus.len() == 0 {1} else {menus.first().location().page()}
      let jump(n, value) = link((page: calc.clamp(n, 1, last), x: 0pt, y: 0pt), value)
      move(dx: -10.75pt, block(width: w, height: 18pt)[
        #block(height: 9pt, width: 100%, below: 0pt, inset: (right: 3.5pt))[
          #if navigation and not handout {
            set text(fill: rgb("#8585d3"), size: 6pt)
            align(right + horizon)[#jump(1,[◀◀])  #h(3pt) #jump(p - 1,[◀]) #h(3pt) #jump(menu,[≡]) #h(3pt) #jump(p + 1,[▶]) #h(3pt) #jump(last,[▶▶])]
          }
        ]
        #set text(fill: white, size: 6pt)
        #grid(columns: (1fr,1fr,1fr),
          ..((deep, center, [#who#if org != [] {h(0.45em); [(#org)]}]),
             (indigo, center, if short == auto {title} else {short}),
             (ocean, right, [#date #h(1fr) #frames.display("1 / 1", both: true)])).map(
             ((color, pos, value)) => block(height: 9pt, width: 100%, fill: color,
               inset: (x: 4pt), align(pos + horizon, if pos == right {value} else {fit-label(value)}))))
      ])
    })
  madrid-accent.update(accent)
  frames.step()
  v(1fr)
  align(center)[
    #move(dx: 0pt, shadowed(centered: true, block(width: 100% + 8pt, radius: 4pt,
      inset: (x: 6pt, y: 12.5pt), fill: accent)[
      #set text(fill: white)
      #text(size: 13.9pt, title)
      #if subtitle != [] {v(0.12em); subtitle}
    ]))
    #v(15pt)
    #author
    #v(12.5pt)
    #text(size: 8pt, institute)
    #if date != [] {v(10pt); date}
  ]
  v(1.34fr)
  body
}

#let frame(title, body, steps: 1, section: none, subsection: none, subsubsection: none, top: false, notes: none) = {
  for i in (if handout { (steps,) } else {range(1,steps+1)}) {
    pagebreak()
    if i == 1 or handout {
      frames.step()
      if section != none {metadata((madrid: section))}
      if subsection != none {metadata((sub: subsection))}
      if subsubsection != none {metadata((subsub: subsubsection))}
      if notes != none {metadata((speaker: notes))}
    }
    context move(dx: -10.75pt, block(width: 100% + 21.5pt, fill: madrid-accent.get(),
      inset: (x: 8.5pt, top: 9.4pt, bottom: 8pt), text(size: 14pt, fill: white, title)))
    if not top {v(1fr)} else {v(8pt)}
    let material = if type(body) == function {body(i)} else {body}
    material
    v(1.31fr)
  }
}

#let agenda(title: [Outline], current: none, subsections: false) = frame(title)[
  #metadata("madrid-agenda")
  #context {
    let entries = query(metadata).filter(m => type(m.value) == dictionary and ("madrid" in m.value or (subsections and ("sub" in m.value or "subsub" in m.value))))
    let n = 0
    for (i, entry) in entries.enumerate() {
      if "subsub" in entry.value {block(inset: (left: 35pt), link(entry.location(), entry.value.subsub)); continue}
      if "sub" in entry.value {block(inset: (left: 22pt), link(entry.location(), entry.value.sub)); continue}
      n += 1
      block(inset: (y: 8.5pt))[
        #link(entry.location())[#ball(str(n)) #h(1.5pt) #text(fill: if current == none or current == n {ocean} else {gray}, entry.value.madrid)]
      ]
    }
  }
]

#let panel(title, body, color: indigo) = move(dx: -4pt, shadowed(
  block(width: 100% + 8pt, breakable: false)[
    #block(width: 100%, below: 0pt, fill: color, radius: (top: 4pt),
      inset: (x: 4pt, y: 3.8pt), text(size: 11.9pt, fill: white, title))
    #block(width: 100%, above: 0pt, fill: color.lighten(90%), radius: (bottom: 4pt),
      inset: (x: 4pt, y: 4.5pt), body)
  ]))
#let exampleblock = panel.with(color: rgb("#005f00"))
#let alertblock = panel.with(color: rgb("#bf0000"))
#let split(a,b,widths: (1fr,1fr)) = grid(columns: widths, gutter: 16pt, a,b)
#let uncover(step,start,body) = if step >= start {body} else {hide(body)}




#let only(i, n, body) = if i == n {body}
#let visible(i, n, body) = if i == n {body} else {hide(body)}
#let invisible(i, n, body) = if i == n {hide(body)} else {body}
#let alt(i, n, a, b) = if i == n {a} else {b}
#let alert(body) = text(fill: red, body)
#let onslide = uncover
#let theorem = body => panel([Theorem], emph(body))
#let definition = panel.with([Definition])
#let lemma = body => panel([Lemma], emph(body))
#let corollary = body => panel([Corollary], emph(body))
#let proof = panel.with([Proof])
#let description(term, body) = [#text(fill: ocean,weight: "bold",term) #h(0.5em) #body]
#let cols(..items) = grid(columns: (1fr,) * items.pos().len(), gutter: 14pt, ..items.pos())
#let section-page(name) = frame(name,section: name)[#align(center,text(size: 19pt,fill: ocean,name))]
#let continuation(title, ..parts) = {
  for (i, part) in parts.pos().enumerate() {frame([#title (#(i+1))],part)}
}
#let appendix(body) = {frame([Appendix], section: [Appendix])[#align(center)[Supplementary material]]; body}

#let speaker-notes() = context {
  for m in query(metadata).filter(m => type(m.value) == dictionary and "speaker" in m.value) {
    pagebreak()
    frames.step()
    v(14pt)
    text(fill: ocean, size: 14pt)[Presenter notes for page #m.location().page()]
    v(12pt)
    m.value.speaker
  }
}
#let againframe = frame
#let pause = uncover
#let covered(i, start, body) = if i >= start {body} else {text(fill: gray,body)}

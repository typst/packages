#import "@preview/touying:0.8.1": (
  components, config-colors, config-common, config-methods, config-page, config-store, touying-slide,
  touying-slide-wrapper, touying-slides, utils,
)
#import "colors.typ"
#import "dims.typ"
#import "fonts.typ"
#import "elements.typ": fau-list-markers, fau-palette

#let slide(title: auto, subtitle: auto, align: auto, config: (:), ..args) = touying-slide-wrapper(
  self => {
    if title != auto {
      self.store.title = title
    }
    if subtitle != auto {
      self.store.subtitle = subtitle
    }
    let body = args.pos().at(0, default: none)
    touying-slide(
      self: self,
      config: config,
      ..if align != auto and body != none {
        (block(width: 100%, height: 100%, inset: 0pt, std.align(align, body)),)
      } else if body != none {
        (text(size: fonts.sizes.small, body),)
      },
      ..args.named(),
    )
  },
)

#let slide-title(self) = {
  if self.store.at("title", default: none) != none {
    utils.call-or-display(self, self.store.title)
  } else {
    utils.display-current-heading(
      level: self.slide-level,
      depth: self.slide-level,
      numbered: false,
    )
  }
}

#let logo-box(path, w, h) = {
  if path != none {
    image(path, fit: "contain", width: w, height: h)
  } else {
    box(width: w, height: h)
  }
}

#let logos-row(self) = {
  let d = self.store.dims
  let wm = if self.store.at("frame", default: "normal") == "title" {
    (self.store.wordmark-title, d.wordmark-title)
  } else {
    (self.store.wordmark, d.wordmark)
  }
  box(height: wm.at(1).h, {
    if self.store.at("third-logo", default: none) != none {
      logo-box(self.store.third-logo, wm.at(1).w, wm.at(1).h)
      h(d.title-skip)
    }
    if self.store.at("second-logo", default: none) != none {
      logo-box(self.store.second-logo, wm.at(1).w, wm.at(1).h)
      h(d.title-skip)
    }
    logo-box(wm.at(0), wm.at(1).w, wm.at(1).h)
  })
}

#let header-body(self, middle) = {
  let d = self.store.dims
  let p = self.store.palette
  block(width: 100%, height: 100%, inset: 0pt, outset: 0pt, breakable: false, {
    pad(left: d.sidebar-left, right: d.right-margin, middle)
    place(horizon, dx: d.sidebar-left, dy: 38pt + 0pt, block(
      width: 100% - d.sidebar-left,
      height: d.line-thick,
      fill: p.separation-line,
    ))
    block(width: 100%, height: d.header-title)
  })
}

#let normal-header(self) = {
  let d = self.store.dims
  header-body(self, {
    grid(
      columns: (1fr, auto),
      column-gutter: d.title-skip,
      inset: 0pt,
      block(
        height: d.header + d.title,
        inset: (top: d.title-skip, bottom: 0pt),
        align(left + top, {
          set par(leading: 0.2em)
          text(size: fonts.sizes.Large, weight: "bold", baseline: 12pt, slide-title(self))
          let st = self.store.at("subtitle", default: none)
          if st != none {
            //block(width: 100%, height: 10mm)
            v(0pt)
            text(size: .9em, weight: "regular", baseline: -12pt, st)
          }
        }),
      ),
      block(
        height: d.header + d.title,
        inset: (top: d.title-skip, bottom: d.title-title-skip),
        align(right + top, logos-row(self)),
      ),
    )
  })
}

#let title-header(self) = {
  let d = self.store.dims
  let p = self.store.palette
  block(width: 100%, height: 100%, inset: 0pt, outset: 0pt, breakable: false, fill: p.base-color, {
    header-body(self, {
      grid(
        columns: (1fr, auto),
        column-gutter: d.title-skip,
        inset: 0pt,
        block(
          inset: (top: d.title-title-skip),
          align(left + top, logo-box(
            self.store.wordmark-left,
            d.wordmark-left.w,
            d.wordmark-left.h,
          )),
        ),
        block(
          inset: (top: d.title-title-skip),
          align(right + top, logos-row(self)),
        ),
      )
    })
  })
}

#let header(self) = {
  if self.store.at("frame", default: "normal") == "title" {
    title-header(self)
  } else {
    normal-header(self)
  }
}

#let info-val(self, key, fallback: none) = {
  let v = self.info.at(key, default: fallback)
  if v == none or v == auto {
    none
  } else {
    v
  }
}

#let date-content(self) = {
  let dt = info-val(self, "date")
  if dt == none {
    none
  } else if type(dt) == datetime {
    dt.display(self.at("datetime-format", default: "[day] [month repr:long] [year]"))
  } else {
    dt
  }
}

#let foot-left(self) = {
  let parts = ()
  for key in ("institution", "author") {
    let v = info-val(self, key)
    if v != none {
      parts.push(v)
    }
  }
  let st = info-val(self, "short-title")
  if st == none {
    st = info-val(self, "title")
  }
  if st != none {
    parts.push(st)
  }
  parts.join(h(1em))
}

#let foot-right(self) = {
  let num = context utils.slide-counter.display()
  let total = if self.store.at("total-foot", default: false) {
    context " / " + utils.last-slide-number
  } else {
    []
  }
  let dt = date-content(self)
  if dt != none {
    [#dt #h(2em) #num#total]
  } else {
    [#num#total]
  }
}

#let footer(self) = {
  if self.store.at("frame", default: "normal") == "title" {
    return none
  }
  let d = self.store.dims
  let p = self.store.palette
  block(width: 100%, height: 100%, inset: 0pt, outset: 0pt, breakable: false, {
    place(
      top,
      dx: d.sidebar-left,
      block(width: 100% - d.sidebar-left, height: d.line-thin, fill: p.separation-line),
    )
    pad(left: d.sidebar-left, right: d.right-margin, {
      block(
        width: 100%,
        inset: (top: d.line-thin + d.foot-line-skip, bottom: 0pt, left: 0pt, right: 0pt),
        align(left + top, text(size: .58em, components.left-and-right(
          foot-left(self),
          foot-right(self),
        ))),
      )
    })
  })
}

#let title-frame-config(self) = utils.merge-dicts(
  config-store(frame: "title"),
  config-page(fill: self.store.palette.base-color),
)

#let titleimage-frame-config(self) = {
  let art = self.store.at("title-art", default: none)
  let d = self.store.dims
  let art-height = self.store.page-height - d.header - d.title-inner - d.title-line
  utils.merge-dicts(
    title-frame-config(self),
    config-page(background: if art != none {
      place(bottom, image(art, width: 100%, height: art-height, fit: "stretch"))
    }),
  )
}

#let fau-outline(self, depth: 1, on-title: auto) = context {
  let p = self.store.palette
  let on-title = if on-title == auto {
    self.store.at("frame", default: "normal") == "title"
  } else {
    on-title
  }
  let current-fill = if on-title { p.title-font } else { p.base-color }
  let shaded-fill = if on-title { p.title-font.transparentize(45%) } else { p.base-color-a }
  let current = utils.current-heading(level: 1)
  let current-loc = if current != none { current.location() }
  let nums = (0, 0, 0)
  for hd in query(heading).filter(hd => hd.level <= depth) {
    let is-current = depth == 1 and current-loc != none and hd.location() == current-loc
    if hd.level == 1 {
      nums.at(0) += 1
      nums.at(1) = 0
      nums.at(2) = 0
    } else if hd.level == 2 {
      nums.at(1) += 1
      nums.at(2) = 0
    } else {
      nums.at(2) += 1
    }
    let num = nums.slice(0, hd.level).map(str).join(".") + "." + h(0.3em)
    block(
      inset: (y: .3em, left: if hd.level == 2 { 1.5em } else { 0em }),
      text(
        fill: if is-current { current-fill } else { shaded-fill },
        weight: if is-current { "bold" } else { "regular" },
        size: if on-title { 1.3em } else { 1.1em },
        [#num#hd.body],
      ),
    )
  }
}

#let title-slide(config: (:), body: none) = touying-slide-wrapper(self => {
  let p = self.store.palette
  touying-slide(
    self: self,
    config: utils.merge-dicts(titleimage-frame-config(self), config),
    pad(top: 2em, {
      set text(fill: p.title-font)
      let t = info-val(self, "title")
      if t != none { text(size: fonts.sizes.Large, weight: "bold", t) }
      let st = info-val(self, "subtitle")
      if st != none {
        parbreak()
        text(size: 1em, st)
      }
      v(0.5em)
      let a = info-val(self, "author")
      if a != none { text(size: 0.8em, weight: "bold", a) }
      let inst = info-val(self, "institution")
      if inst != none {
        parbreak()
        text(size: .8em, inst)
      }
      let dt = date-content(self)
      if dt != none {
        parbreak()
        dt
      }
      if body != none { body }
    }),
  )
})

#let new-section-slide(config: (:), ..args) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(title-frame-config(self), config),
    pad(top: 2em, {
      set text(fill: self.store.palette.title-font)
      text(size: 2em, weight: "bold", utils.display-current-heading(level: 1, numbered: false))
    }),
    ..args,
  )
})

#let outline-slide(on-title: false, config: (:), ..args) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      if on-title { title-frame-config(self) } else { (:) },
      config,
    ),
    pad(top: 1em, {
      if on-title { set text(fill: self.store.palette.title-font) }
      fau-outline(self, on-title: on-title)
    }),
    ..args,
  )
})

#let title-frame(config: (:), ..args) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(title-frame-config(self), config),
    setting: body => {
      set text(fill: self.store.palette.title-font)
      body
    },
    ..args,
  )
})

#let titleimage-frame(config: (:), ..args) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(titleimage-frame-config(self), config),
    setting: body => {
      set text(fill: self.store.palette.title-font)
      body
    },
    ..args,
  )
})

#let plain-slide(config: (:), ..args) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-page(header: none, footer: none, margin: (top: 0pt, bottom: 0pt)),
      config,
    ),
    ..args,
  )
})

#let blank-slide(config: (:), ..args) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-page(header: none, footer: none, margin: 0pt),
      config,
    ),
    ..args,
  )
})

#let fau-theme(
  institute: "FAU",
  aspect-ratio: "16-9",
  scale: 1.0,
  total-foot: false,
  wordmark: auto,
  wordmark-title: auto,
  wordmark-left: auto,
  second-logo: none,
  third-logo: none,
  title-art: auto,
  ..args,
  body,
) = {
  let p = colors.palette(institute)
  let d = dims.dims(aspect-ratio: aspect-ratio, scale: scale)
  let page = dims.page-args(aspect-ratio: aspect-ratio, scale: scale)
  let art = if title-art == auto {
    "art/" + institute + "Title.jpg"
  } else {
    title-art
  }
  let wm = if wordmark == auto { "art/FAUWortmarkeBlau.svg" } else { wordmark }
  let wm-title = if wordmark-title == auto { "art/FAUWortmarkeWhite.svg" } else { wordmark-title }
  let wm-left = if wordmark-left == auto {
    "art/" + institute + "KennungWhite.svg"
  } else {
    wordmark-left
  }
  show: touying-slides.with(
    config-page(
      ..page,
      margin: dims.margins(d),
      header: header,
      footer: footer,
      header-ascent: 0pt,
      footer-descent: 0pt,
    ),
    config-common(
      slide-level: 2,
      slide-fn: slide,
      new-section-slide-fn: new-section-slide,
      zero-margin-header: true,
      zero-margin-footer: true,
    ),
    config-methods(
      init: (self: none, body) => {
        set text(font: fonts.font-family, size: 25pt * scale)
        set list(marker: fau-list-markers)
        show link: set text(fill: p.base-color)
        show cite: set text(fill: p.base-color)
        set heading(numbering: "1.")
        show heading.where(level: 1): set text(1.4em)
        fau-palette.update(p)
        body
      },
      alert: utils.alert-with-primary-color,
    ),
    config-colors(
      primary: p.base-color,
      primary-dark: p.base-dark-color,
      neutral-darkest: black,
      neutral-lightest: white,
    ),
    config-store(
      palette: p,
      dims: d,
      page-height: page.height,
      total-foot: total-foot,
      wordmark: wm,
      wordmark-title: wm-title,
      wordmark-left: wm-left,
      second-logo: second-logo,
      third-logo: third-logo,
      title-art: art,
      frame: "normal",
    ),
    ..args,
  )
  show <fau-block-title>: it => block(
    width: 100%,
    fill: p.base-dark-color,
    inset: 5pt,
    text(fill: p.title-font, weight: "bold", size: fonts.sizes.large, it),
  )
  show <fau-block-body>: it => block(width: 100%, fill: p.base-color-d, inset: 5pt, it)
  body
}

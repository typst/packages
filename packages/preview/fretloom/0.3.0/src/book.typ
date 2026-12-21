// Print edition. The GP5 renderer still owns the timeline and all note placement.
#import "gp.typ" as gp
#import "gp-marks.typ" as marks
#import "layout.typ" as engrave
#import "timing.typ"
#import "types.typ"

#let width = 538.5
#let graphite = rgb("#494949")
#let caps(value, size: 8pt) = text(size: size, tracking: 0.16em, weight: "bold", upper(value))
#let rule = line(length: 100%, stroke: 0.45pt + rgb("#858585"))
#let spread(left, right) = grid(columns: (1fr, 1fr), align: (start + horizon, end + horizon), left, right)

// Align fast runs on a beat grid when every fret and articulation can fit.
// In crowded rows keep the optical weights and individual minimum gaps.
#let fit-row(line) = {
  let events = line.map(m => m.beats).flatten()
  if events.any(e => e.ticks <= 24) {
    let unit = (width - line.map(m => m.fixed).sum()) / events.map(e => e.ticks).sum()
    if events.all(e => e.ticks*unit >= e.gap) {
      line = line.map(m => m + (beats: m.beats.map(e => e + (weight: e.ticks,)),))
    }
  }
  engrave.fit(line, 0, width, false, 0)
}

// Each number is the 1-based position of a system's first measure. Slice the
// prepared timeline only after links have been resolved across all boundaries.
#let paginate(bars, pages) = {
  if pages == auto {
    let rows = gp.systems(bars, width, 8)
    let groups = int(calc.ceil(rows.len()/6))
    let book = ()
    for i in range(groups) {
      let count = int(calc.floor(rows.len()/(groups - i)))
      book.push(rows.slice(0, count))
      rows = rows.slice(count)
    }
    return book
  }
  assert(type(pages) == array and pages != () and pages.all(p => type(p) == array and p != () and p.all(n => type(n) == int)),
    message: "pages needs a nonempty array of system starts for each page")
  let starts = pages.flatten() + (bars.len() + 1,)
  assert(starts.first() == 1 and starts.windows(2).all(pair => pair.first() < pair.last()),
    message: "system starts must increase from 1 through the last measure")
  let index = 0
  let book = ()
  for page in pages {
    let rows = ()
    for start in page {
      index += 1
      let line = bars.slice(start - 1, starts.at(index) - 1)
      assert(line.map(m => m.minimum).sum() <= width,
        message: "system at measure " + str(start) + " is too wide for the page")
      rows.push(fit-row(line))
    }
    book.push(rows)
  }
  book
}

#let at(y, body) = place(top + left, dy: y*1pt, block(width: 100%, body))
#let heading(score, part) = {
  let artist = score.at("artist", default: "")
  let album = score.at("album", default: "")
  let caption = if album == "" { score.at("subtitle", default: "") } else { album }
  let music = score.at("music", default: "")
  let tempo = score.at("tempo", default: none)
  let feel = score.at("tempo-name", default: "")
  at(3, align(center, caps(if artist == "" { part } else { artist }, size: 10pt)))
  at(23, align(center, text(37pt, style: "italic", weight: "bold", score.title)))
  if caption != "" { at(64, align(center, text(10pt, style: "italic", fill: graphite, caption))) }
  at(86, spread({
    if feel != "" { text(10pt, style: "italic", feel); h(8pt) }
    if tempo != none {
      box(marks.quarter())
      h(4pt)
      text(9pt, weight: "bold", "= " + str(tempo))
    }
  }, {
    if music != "" {
      text(9pt, style: "italic", fill: graphite, "Music by")
      h(2.5pt)
      text(10pt, music)
    }
  }))
  at(105, rule)
}

#let sheet(score, rows, i, count, part, tuning) = {
  let first = i == 0
  let last = i + 1 == count
  let a = rows.first().bars.first().index + 1
  let b = rows.last().bars.last().index + 1
  if first { heading(score, part) }
  else {
    at(0, spread(text(13pt, weight: "bold", style: "italic", score.title),
      caps(score.at("artist", default: part))))
    at(20, rule)
  }
  // Keep a steady distance between staves. A row with extra articulations
  // can borrow room from its neighbors without moving the final staff.
  let systems = rows.enumerate().map(((j, row)) => {
    let body = gp.render(row, last and j + 1 == rows.len(), print: true)
    let size = measure(body)
    assert(size.width <= (width + 1.6)*1pt, message: "annotation exceeds the page at measure " + str(row.bars.first().index + 1))
    // The canvas already reserves 7 pt below the beams. Only a tuplet
    // bracket or a dynamic on the preceding row needs that room.
    let occupied = j > 0 and rows.at(j - 1).bars.any(m => m.beats.any(e => "tuplet" in e or "dynamic" in e))
    (body: body, height: size.height/1pt, gap: size.height/1pt + if occupied { 7 } else { 0 }, ticks: 1)
  })
  let baseline = calc.max(if first { 225 } else { 138 }, (if first { 111 } else { 26 }) + systems.first().height)
  let gaps = systems.slice(1)
  let room = 759 - baseline
  assert(gaps.map(s => s.gap).sum(default: 0) <= room,
    message: "insufficient vertical space on page " + str(i + 1) + ", use fewer systems")
  let step = calc.min(130, engrave.spacing(gaps, room))
  for (j, system) in systems.enumerate() {
    if j > 0 { baseline += calc.max(step, system.gap) }
    at(baseline - system.height, system.body)
  }
  at(768, rule)
  at(778, grid(columns: (1fr, auto, 1fr), align: (left + horizon, center + horizon, right + horizon),
    [#caps(part, size: 7.5pt)#h(8pt)#text(8.5pt, fill: graphite, style: "italic", tuning)],
    text(9pt, fill: graphite, "mm. " + str(a) + "–" + str(b)),
    [#text(10pt, weight: "bold", str(i+1))#h(3pt)#text(9pt, fill: graphite, "/  " + str(count))]))
}

#let gp-book(score, pages: auto, part: "Electric guitar", strict: true) = {
  set page(width: 595pt, height: 842pt, margin: (left: 28.5pt, right: 28pt, y: 27pt),
    header: none, footer: none)
  set text(font: "Libertinus Serif", fill: black)
  set block(spacing: 0pt)
  let strings = types.normalize-tuning(score.at("tuning", default: "standard"))
  let tuning = if strings in (("E", "A", "D", "G", "B", "E"), ("E2", "A2", "D3", "G3", "B3", "E4")) {
    "Standard tuning"
  } else { strings.join(" ") }
  let capo = score.at("capo", default: 0)
  assert(type(capo) == int and capo >= 0, message: "capo must be a non-negative integer")
  if capo > 0 { tuning += "  ·  Capo " + str(capo) }
  let bars = timing.timeline(score.measures, time: score.at("time", default: (4, 4)), strict: strict)
  if bars == () { return [] }
  let next = 1
  for (i, m) in bars.enumerate() {
    if "marker" in m {
      bars.at(i).rehearsal = numbering("A", next)
      next += 1
    }
  }
  context {
    let book = paginate(bars.map(m => gp.prepare(m, print: true)), pages)
    for (i, rows) in book.enumerate() {
      if i != 0 { pagebreak() }
      block(width: 100%, height: 787pt, breakable: false, sheet(score, rows, i, book.len(), part, tuning))
    }
  }
}

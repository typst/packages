// anthorum-diagram: draws a laid-out board. The data format is in README.md.
#import "src/tree.typ": tree
#import "src/page.typ": bounds, page-fit
#import "src/paginate.typ": min-scale, tiles-for, markers, tile-view, overview
#import "src/compact.typ": flow, follows, sheet-view, label-room
#import "src/frames.typ": draw-frame
#import "src/edges.typ": draw-edge
#import "src/shapes.typ": draw-node

// A pen stroke: a line through its points, a dot when there is one.
#let draw-ink(s) = {
  let paint = rgb(s.color)
  if s.highlight { paint = paint.transparentize(65%) }
  let points = s.points.map(p => (p.at(0) * 1pt, p.at(1) * 1pt))
  if points.len() == 1 {
    let (x, y) = points.first()
    let r = s.width * 0.5pt
    place(top + left, dx: x - r, dy: y - r, circle(radius: r, fill: paint, stroke: none))
  } else {
    let pen = (
      paint: paint,
      thickness: s.width * 1pt,
      cap: "round",
      join: "round",
      dash: if s.dash { (array: (s.width * 3pt, s.width * 2pt), phase: 0pt) } else { none },
    )
    place(top + left, curve(
      stroke: pen,
      curve.move(points.first()),
      ..points.slice(1).map(p => curve.line(p)),
    ))
  }
}

#let board(data, ..args) = {
  let page-option = args.named().at("page", default: auto)
  // compact: true packs the blocks of a too-big board onto as few pages as
  // possible (cheat-sheet style); false keeps its layout and prints a grid of
  // parts after an overview.
  let compact = args.named().at("compact", default: true)
  // fit: "a4" or "a3" puts the whole board on one sheet of that paper,
  // however small its text gets; "poster" makes one page the board's own
  // size, so a print dialog can scale it to any paper. none (default) keeps
  // the readable multi-page print below.
  let fit-option = args.named().at("fit", default: none)
  // pictures: the bytes of a picture by node id, drawn over that node.
  let pictures = args.named().at("pictures", default: (:))
  let nodes = data.at("nodes", default: ()).map(n => {
    if n.id in pictures { n + (picture: pictures.at(n.id), title: "", body: "") } else { n }
  })
  let edges = data.at("edges", default: ())
  let frames = data.at("frames", default: ())
  let strokes = data.at("strokes", default: ())
  let b = bounds(nodes, frames + strokes)
  let fit = page-fit(b)

  let by-id = (:)
  for n in nodes {
    by-id.insert(n.at("id"), n)
  }

  let drawing = box(
    width: (b.x1 - b.x0) * 1pt,
    height: (b.y1 - b.y0) * 1pt,
    move(dx: -b.x0 * 1pt, dy: -b.y0 * 1pt, [
      #for f in frames { draw-frame(f) }
      #for g in data.at("guides", default: ()) {
        place(top + left, line(
          start: (g.x1 * 1pt, g.y1 * 1pt),
          end: (g.x2 * 1pt, g.y2 * 1pt),
          stroke: (paint: rgb("#bbbbbb"), thickness: if g.strong { 1.5pt } else { 0.6pt }, dash: "dotted"),
        ))
      }
      #for e in edges { draw-edge(e, by-id) }
      #for n in nodes { draw-node(n) }
      #for s in strokes { draw-ink(s) }
    ]),
  )
  let bw = calc.max(1, b.x1 - b.x0)
  let bh = calc.max(1, b.y1 - b.y0)
  let title = data.at("title", default: "")
  let down = bh >= bw
  // Blocks and their sheets for a w x h area, or none.
  let compacted(w, h) = {
    // Packing moves blocks apart, which would tear the ink off them.
    if not compact or strokes.len() > 0 { return none }
    // At the readable scale, or a little smaller (about 6.5 pt text) when
    // one rank is just too wide for the page.
    for k in (min-scale, 0.6) {
      let f = flow(b, nodes, edges, by-id, down, w, h, k, frames: frames)
      if f != none { return (tiles: f.tiles, sheets: f.sheets, w: w, h: h, k: k) }
    }
    none
  }
  let show-sheets(c, label, k) = {
    let place-of = follows(c.sheets, down)
    sheet-view(drawing, b, c.tiles, c.sheets.at(k), c.k, edges, by-id, label, place-of, c.w, c.h)
  }
  // `page: none` draws inside the text (a note or report): fit to the text
  // width and 85% of the page height; if the text would get too small, the
  // overview and then readable parts follow one after another.
  if fit-option != none {
    let margin = 28
    let head = if title == "" { 0 } else { 24 }
    let (pw, ph) = if fit-option == "a3" {
      (841.89, 1190.55)
    } else if fit-option == "poster" {
      (bw + 2 * margin, bh + 2 * margin + head)
    } else {
      (595.28, 841.89)
    }
    let fit(w, h) = calc.min(1.0, (w - 2 * margin) / bw, (h - 2 * margin - head) / bh)
    let (w, h, s) = if fit-option == "poster" {
      (pw, ph, 1.0)
    } else if fit(ph, pw) > fit(pw, ph) {
      (ph, pw, fit(ph, pw))
    } else {
      (pw, ph, fit(pw, ph))
    }
    set page(width: w * 1pt, height: h * 1pt, margin: margin * 1pt)
    if head > 0 { text(size: 10pt, fill: luma(110), title) }
    place(top + left, dy: head * 1pt, scale(s * 100%, origin: top + left, reflow: true, drawing))
  } else if page-option == none {
    layout(size => {
      let avail-h = if size.height.to-absolute() < 1e5pt { 0.85 * size.height / 1pt } else { 700 }
      let avail-w = size.width / 1pt
      let s = calc.min(1.0, avail-w / bw, avail-h / bh)
      if s >= min-scale {
        block(breakable: false, scale(s * 100%, origin: top + left, reflow: true, drawing))
      } else if compacted(avail-w, avail-h - 14) != none {
        let c = compacted(avail-w, avail-h - 14)
        let label(n) = [#n]
        for k in range(c.sheets.len()) {
          block(breakable: false, above: 10pt)[
            #text(size: 8pt, fill: luma(110))[#title#if c.sheets.len() > 1 [, #(k + 1) of #c.sheets.len()]]
            #show-sheets(c, label, k)
          ]
        }
      } else {
        let tiles = tiles-for(b, nodes + strokes, avail-w, avail-h - 30, min-scale)
        let label(n) = [part #n]
        block(breakable: false, overview(drawing, b, tiles, s, label))
        for (k, t) in tiles.enumerate() {
          block(breakable: false, above: 12pt)[
            #text(size: 8pt, fill: luma(110))[#title, part #(k + 1) of #tiles.len()]
            #tile-view(drawing, b, t, min-scale, markers(tiles, k, edges, by-id), label)
          ]
        }
      }
    })
  } else if page-option == auto {
    // Its own pages: A4, portrait or landscape, whichever shows it larger.
    let margin = 28
    let (pw, ph) = (595.28, 841.89)
    let fit(w, h) = calc.min(1.0, (w - 2 * margin) / bw, (h - 2 * margin) / bh)
    let portrait = fit(pw, ph)
    let landscape = fit(ph, pw)
    let (w, h, s) = if landscape > portrait { (ph, pw, landscape) } else { (pw, ph, portrait) }
    if s >= min-scale {
      set page(width: w * 1pt, height: h * 1pt, margin: margin * 1pt)
      scale(s * 100%, origin: top + left, reflow: true, drawing)
    } else if compacted(pw - 2 * margin, ph - 2 * margin - 24) != none or compacted(ph - 2 * margin, pw - 2 * margin - 24) != none {
      // Too big for one readable page: blocks packed onto as few pages as
      // the orientation allows.
      let cp = compacted(pw - 2 * margin, ph - 2 * margin - 24)
      let cl = compacted(ph - 2 * margin, pw - 2 * margin - 24)
      let (tw, th, c) = if cp == none or (cl != none and cl.sheets.len() < cp.sheets.len()) { (ph, pw, cl) } else { (pw, ph, cp) }
      let n = c.sheets.len()
      let label(n) = [#n]
      for k in range(n) {
        page(width: tw * 1pt, height: th * 1pt, margin: margin * 1pt)[
          #text(size: 9pt, fill: luma(110))[#title#if n > 1 [, page #(k + 1) of #n]. Blocks are numbered in reading order; a tag names the block a line continues in.]
          #place(top + left, dy: 24pt, show-sheets(c, label, k))
        ]
      }
    } else {
      // Too big for one readable page: an overview, then parts at a readable
      // size in the orientation that needs fewer pages.
      let head = 40
      let tp = tiles-for(b, nodes + strokes, pw - 2 * margin, ph - 2 * margin - head, min-scale)
      let tl = tiles-for(b, nodes + strokes, ph - 2 * margin, pw - 2 * margin - head, min-scale)
      let (tw, th, tiles) = if tl.len() < tp.len() { (ph, pw, tl) } else { (pw, ph, tp) }
      let label(n) = [p. #(n + 1)]
      page(width: w * 1pt, height: h * 1pt, margin: margin * 1pt)[
        #text(size: 9pt, fill: luma(110))[#title: overview. The numbered parts follow on pages 2 to #(tiles.len() + 1).]
        #place(top + left, dy: head * 1pt, overview(drawing, b, tiles, s * 0.96, label))
      ]
      for (k, t) in tiles.enumerate() {
        page(width: tw * 1pt, height: th * 1pt, margin: margin * 1pt)[
          #text(size: 9pt, fill: luma(110))[#title, part #(k + 1) of #tiles.len() (row #(t.row + 1), column #(t.col + 1))]
          #place(top + left, dy: head * 1pt, tile-view(drawing, b, t, min-scale, markers(tiles, k, edges, by-id), label))
        ]
      }
    }
  } else {
    scale(fit.scale * 100%, origin: top + left, reflow: true, drawing)
  }
}

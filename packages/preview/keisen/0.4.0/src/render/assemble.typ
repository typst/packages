///! Assembly of the spec into one native table.
///!
///! Nothing is stacked around the table, so its own width governs every part.
///! The title block is a level-1 header, the column labels a level-2 header
///! that repeats across page breaks, and the notes a footer that does not.
///! Every cell is emitted explicitly, which gives one place where fills,
///! alignment, and strokes are decided.

#import "../format/align.typ": align-slots
#import "../format/apply.typ": (
  column-axes, holds-combined-plot, matches-column, nanoplot-directives, nanoplot-track, plot-gaps, plot-rows,
  widest-nanoplot,
)
#import "../format/nanoplot.typ": in-table-text, table-text
#import "../parts/colour.typ": colour-styles
#import "../parts/marks.typ": assign-marks, footer-notes, marks-for
#import "../parts/summaries.typ": has-leading-column, summary-values
#import "../locations.typ": PARTS
#import "../style.typ": build-index, merge-styles, style-for
#import "../theme/options.typ": option
#import "../utils/errors.typ": NUMBER-TYPES, check
#import "layout.typ": (
  align-cell, column-alignments, column-cells, group-labels, label-alignment, label-settings, metrics,
  slots-to-content, stub-alignment, stub-body, stub-cells, stub-depths, summarised, summary-label-alignment,
)
#import "plan.typ": build-plan

// `fill` and `stroke` arrive from the theme and the row plan; an explicit style
// overrides either, which is why the style dictionary is read last.
#let _table-cell(properties, body, align: auto, vertical: auto, colspan: 1, fill: none, stroke: (:)) = {
  // An explicit style's alignment stands as written, its vertical part included.
  // Otherwise the theme's vertical placement applies to whatever the column
  // decided horizontally, which is why the two are added rather than replaced.
  let placement = if "align" in properties {
    properties.align
  } else if vertical == auto {
    align
  } else if align == auto {
    vertical
  } else {
    align + vertical
  }
  table.cell(
    colspan: colspan,
    align: placement,
    fill: properties.at("fill", default: fill),
    inset: properties.at("inset", default: auto),
    stroke: properties.at("stroke", default: stroke),
    if "text" in properties { text(..properties.text, body) } else { body },
  )
}

// A title, a label or a note is stored as written, and Typst takes no number as
// content. Only a number is converted: `[#value]` would print any other type as
// code.
#let _text-of(value) = if type(value) in NUMBER-TYPES { [#value] } else { value }

// A mark rides above the value, after any substitution, so it survives whatever
// the cell turned out to be.
#let _mark(marks) = super(marks.join([,]))

#let _marked(body, marks) = {
  if marks.len() == 0 { return body }
  body + _mark(marks)
}

// A mark starts a new line after a block, such as an image, so such a value is
// boxed to keep the mark beside it. Content does not say whether it is a block,
// so this measures whether the mark adds a line.
#let _inline(body, marks) = {
  if marks.len() == 0 { return body }
  let alone = measure(body).height
  let added = measure(body + _mark(marks)).height - alone
  if alone > 0pt and added > measure(_mark(marks)).height / 2 { box(body) } else { body }
}

// The languages that Typst writes right to left when `dir` is `auto`.
#let _RIGHT-TO-LEFT = ("ar", "dv", "fa", "he", "ks", "pa", "ps", "sd", "ug", "ur", "yi")

// The width of the marks of one cell, measured in its text.
#let _mark-width(marks, index, part, row, column) = {
  if marks.len() == 0 { return 0pt }
  let styled = (:) + style-for(index, part, row, column).at("text", default: none)
  measure(text(..styled, _mark(marks))).width
}

// A mark on a plot sits beside it, so its column keeps room for the widest one.
// `pads` is what each plot row of such a column adds after its own mark, so that
// every plot keeps the same place in the column.
#let _mark-room(spec, footnotes, index, part, name) = {
  let column = if part == PARTS.body { name }
  let addressed = footnotes.any(footnote => footnote.addresses.any(address => (
    address.part == part and address.column == column
  )))
  // A combined cell holds more than its plot, so it has no plot to sit beside.
  if not addressed or spec.combines.any(directive => directive.into == name) { return none }
  let widths = plot-rows(spec, name).map(row => (
    row,
    _mark-width(marks-for(footnotes, part, row, column), index, part, row, column),
  ))
  let room = calc.max(0pt, ..widths.map(((row, width)) => width))
  if room == 0pt { return none }
  (
    room: room,
    marked: widths.filter(((row, width)) => width > 0pt).map(((row, width)) => row),
    pads: widths.map(((row, width)) => (str(row), room - width)).to-dict(),
  )
}

// The largest indent of a plot in the stub, which a fixed width takes from the
// plots. An automatic column grows by itself.
#let _indent-room(spec, index, depths) = {
  let name = spec.stub.rowname
  if spec.stub.indent == none or spec.widths.at(name, default: auto) == auto { return 0pt }
  if nanoplot-directives(spec.formats, name).len() == 0 { return 0pt }
  let step = option(spec.options, "stub-indent-step")
  check(
    type(step) == length,
    "stub-indent-step",
    "a nanoplot stub with a fixed width needs an indent given as a length",
    value: step,
    hint: "Give a length, such as 1em.",
  )
  let indents = plot-rows(spec, name).map(row => {
    let styled = (:) + style-for(index, PARTS.stub, row, none).at("text", default: none)
    measure(text(..styled, box(h(step * depths.at(row))))).width
  })
  calc.max(0pt, ..indents)
}

#let _assembled(spec) = context {
  let setting(name) = option(spec.options, name)
  // Every cell takes the theme's vertical placement, so the option is read in
  // one place rather than threaded through a dozen call sites.
  let _cell(..args) = _table-cell(..args, vertical: setting("cell-vertical-align"))
  let names = spec.columns
  let has-stub = spec.stub.rowname != none
  // A summary that names the first column of a table with no stub puts its label
  // in a column in front of it. The column is empty in every other row, and a
  // style on the body does not reach it, as it does not reach a stub.
  let has-leading-column = has-leading-column(spec)
  let width = calc.max(names.len() + int(has-leading-column), 1)
  let footnotes = assign-marks(spec)

  // Data-driven colour resolves per column and merges under explicit styling,
  // so table-style always wins over a gradient.
  // Colours resolve among themselves first, last directive winning as
  // everywhere else, and the explicit styles are laid over the result.
  let colours = spec.colours.fold((:), (layer, directive) => {
    let out = layer
    for name in spec.columns.filter(name => matches-column(directive.columns, name)) {
      for (position, properties) in colour-styles(directive, spec.data, name) {
        out.insert("body|" + position + "|" + repr(name), properties)
      }
    }
    out
  })

  // How many rows the footer prints is what cells-footnotes addresses, and it is
  // known only once the marks are assigned, so the styles are indexed against a
  // spec that carries the answer.
  // Rows printed, not directives written: two cells carrying the same caveat
  // share a mark and one footer row, so counting the directives addressed a row
  // that is not there.
  let addressable = spec + (footnote-rows: footer-notes(footnotes).len())

  let index = colours.pairs().fold(build-index(addressable), (styles, pair) => {
    let (key, properties) = pair
    // The colour is the earlier style, so an explicit `text` keeps the contrast
    // fill. Without it, a dark cell has black text.
    styles.insert(key, merge-styles(properties, styles.at(key, default: (:))))
    styles
  })

  let plot-columns = names.map(name => (name, PARTS.body))
  if has-stub { plot-columns.push((spec.stub.rowname, PARTS.stub)) }
  let marked-plots = plot-columns
    .map(((name, part)) => (name, _mark-room(spec, footnotes, index, part, name)))
    .filter(((name, found)) => found != none)
    .to-dict()
  let depths = stub-depths(spec)
  let rooms = plot-columns
    .map(((name, part)) => (
      name,
      (
        mark: marked-plots.at(name, default: (room: 0pt)).room,
        indent: if part == PARTS.stub { _indent-room(spec, index, depths) } else { 0pt },
        combined: holds-combined-plot(spec.combines, name),
      ),
    ))
    .to-dict()
  // A renderer measures `ink-end` from the left, so right to left the mark stays
  // at the edge of the plot box, where it overprints nothing.
  let right-to-left = text.dir == rtl or (text.dir == auto and text.lang in _RIGHT-TO-LEFT)
  let gaps = if right-to-left { (:) } else {
    marked-plots
      .pairs()
      .map(((name, found)) => (name, plot-gaps(spec, name, found.marked, rooms.at(name))))
      .to-dict()
  }
  let axes = column-axes(spec, rooms: rooms)
  // The plan carries the spanner rows it counted, so the header the renderer
  // emits and the header the plan described cannot come from different calls.
  let (rows: plan, spanners: levels) = build-plan(spec, axes: axes)
  let indices = range(names.len())
  let plot-text = table-text()
  let cells = column-cells(spec, plot-text: plot-text, rooms: rooms)
  let summaries = summary-values(spec)

  // The stub goes through the same formatting pipeline as every other column,
  // so a format directive naming the row-name column takes effect there too.
  let stub-content = stub-cells(spec, plot-text: plot-text, rooms: rooms)

  let alignments = column-alignments(spec, cells: cells)
  let stub-align = stub-alignment(spec)

  // A column that is not start-aligned keeps room for its widest mark, so that a
  // mark does not move its value out of line. A plot column has its own room.
  let addresses = footnotes.map(footnote => footnote.addresses).flatten()
  let start-edge = (none, start, if right-to-left { right } else { left })
  let value-room(alignment, name, holds) = {
    let plot = nanoplot-directives(spec.formats, name).len() > 0
    let combined = spec.combines.any(directive => directive.into == name)
    if alignment == auto or alignment.x in start-edge or (plot and not combined) { return 0pt }
    let widths = addresses
      .filter(holds)
      .map(it => _mark-width(marks-for(footnotes, it.part, it.row, it.column), index, it.part, it.row, it.column))
    calc.max(0pt, ..widths)
  }
  let column-parts = (PARTS.column-labels, PARTS.body, PARTS.summary, PARTS.grand-summary)
  let column-rooms = names
    .zip(alignments)
    .map(((name, alignment)) => (
      name,
      value-room(alignment, name, it => it.column == name and it.part in column-parts),
    ))
    .to-dict()
  // The stub cells, the summary labels and the stubhead name no column.
  let stub-parts = (PARTS.stubhead, PARTS.stub, PARTS.summary, PARTS.grand-summary)
  let stub-room = if has-stub {
    value-room(stub-align, spec.stub.rowname, it => it.column == none and it.part in stub-parts)
  } else { 0pt }

  // A cell of a column: its marks, then what they leave of the column's room.
  let in-column(body, part, row, column) = {
    let marks = marks-for(footnotes, part, row, column)
    let out = _marked(_inline(body, marks), marks)
    let room = if column == none { stub-room } else { column-rooms.at(column) }
    if room == 0pt { return out }
    let rest = room - _mark-width(marks, index, part, row, column)
    // `pad`, not `h`: after a block, such as an image, `h` starts a new line.
    if rest == 0pt { out } else if right-to-left { pad(left: rest, out) } else { pad(right: rest, out) }
  }
  let beside-plot(body, part, row, column) = {
    let name = if column == none { spec.stub.rowname } else { column }
    let pad = marked-plots.at(name, default: (pads: (:))).pads.at(str(row), default: none)
    if pad == none { return in-column(body, part, row, column) }
    let gap = gaps.at(name, default: (:)).at(str(row), default: 0pt)
    let out = _marked(if gap == 0pt { body } else { body + h(-gap) }, marks-for(footnotes, part, row, column))
    if pad + gap == 0pt { out } else { out + h(pad + gap) }
  }
  let metrics = metrics(
    spec,
    cells,
    summaries,
    text-style: (part, row, name) => style-for(index, part, row, name).at("text", default: none),
  )

  // A rule dictionary carrying only the edges that have a rule. `(top: none)`
  // overrides the table's own stroke on that edge, so a part that names an edge
  // it does not draw swallows whatever the table drew there; an absent key
  // leaves it alone. This is the same trap a cell stroke of `none` set for the
  // table borders.
  let rules(..edges) = {
    let out = (:)
    for (edge, value) in edges.named() {
      if value != none { out.insert(edge, value) }
    }
    out
  }

  let top-border(part) = {
    if part == "group" { setting("row-group-border-top") }
    else if part == "summary" { setting("summary-border-top") }
    else if part == "grand-summary" { setting("grand-summary-border-top") }
    else { none }
  }

  let stripe-fill(entry) = {
    if entry.part != "body" { return none }
    if not setting("row-striping") { return none }
    if entry.stripe { setting("row-striping-fill") } else { none }
  }

  // The summary rule lies between a summary row and the rows it covers, so a
  // row on top draws it under itself.
  let summary-row(entry, part, row-key, side) = {
    let cells = ()
    let rule = if side == top { rules(bottom: top-border(part)) } else { rules(top: top-border(part)) }
    let label(properties) = text(
      ..label-settings(properties, weight: setting("summary-weight")),
      [#entry.label],
    )
    // A summary cell takes its marks like any other: the label cell through the
    // stub address, the rest by column.
    let marked(body, column) = in-column(body, part, row-key, column)
    let label-align = summary-label-alignment(alignments, has-leading-column, stub-align)
    if has-leading-column {
      let properties = style-for(index, part, row-key, none)
      cells.push(_cell(
        properties,
        marked(label(properties), none),
        align: label-align,
        fill: setting("summary-fill"),
        stroke: rule,
      ))
    }
    for (position, name) in names.enumerate() {
      if not has-leading-column and position == 0 {
        let properties = style-for(index, part, row-key, name)
        cells.push(_cell(
          properties,
          marked(label(properties), name),
          align: label-align,
          fill: setting("summary-fill"),
          stroke: rule,
        ))
        continue
      }
      let properties = style-for(index, part, row-key, name)
      let metric = metrics.at(position)
      cells.push(_cell(
        properties,
        marked(summarised(spec, entry, name, metric, style: properties.at("text", default: none)), name),
        align: alignments.at(position),
        fill: setting("summary-fill"),
        stroke: rule,
      ))
    }
    cells
  }

  let titled(name, body, settings, align: auto, stroke: (:)) = {
    let properties = style-for(index, PARTS.title, none, name)
    _cell(
      properties,
      _marked(
        text(..label-settings(properties, ..settings), _text-of(body)),
        marks-for(footnotes, PARTS.title, none, name),
      ),
      align: align,
      colspan: width,
      stroke: stroke,
    )
  }

  let head = ()
  if spec.header.title != none {
    head.push(titled(
      "title",
      spec.header.title,
      arguments(size: setting("header-title-size"), weight: setting("header-title-weight")),
      align: setting("header-align"),
    ))
  }
  if spec.header.subtitle != none {
    head.push(titled(
      "subtitle",
      spec.header.subtitle,
      arguments(size: setting("header-subtitle-size")),
      align: setting("header-align"),
      stroke: rules(bottom: setting("header-border-bottom")),
    ))
  }

  // A column label, a spanner and the stubhead take the same options.
  let column-label(properties, label) = text(
    ..label-settings(
      properties,
      weight: setting("column-labels-weight"),
      size: setting("column-labels-size"),
    ),
    _text-of(label),
  )

  // Spanner rows sit above the column labels inside the same repeating header,
  // highest level first, with an empty cell over the stub column. The plan says
  // how many there are and in which order.
  let labels = ()
  for entry in plan.filter(entry => entry.part == "spanner") {
    let row = levels.at(entry.source)
    if has-leading-column {
      labels.push(_cell(style-for(index, PARTS.column-spanners, row.level, none), []))
    }
    for cell in row.cells {
      let properties = style-for(index, PARTS.column-spanners, row.level, cell.label)
      let body = if cell.label == none { [] } else {
        _marked(
          column-label(properties, cell.label),
          marks-for(footnotes, PARTS.column-spanners, row.level, cell.label),
        )
      }
      labels.push(_cell(
        properties,
        body,
        align: center,
        colspan: cell.span,
        stroke: rules(bottom: setting("spanner-border-bottom")),
      ))
    }
  }

  // The label row carries the rules above and below the column labels. With no
  // title block and no spanners above it, it also carries the table's own top
  // rule, which belongs to whichever row happens to come first.
  let label-rules = rules(
    bottom: setting("column-labels-border-bottom"),
    top: setting("column-labels-border-top"),
  )

  // The stubhead labels the stub column, and is empty unless the stub names it.
  if has-stub {
    // Either spelling labels the stub: the stub's own label, or a columns-label
    // naming the row-name column.
    let label = if spec.stub.label != none {
      spec.stub.label
    } else {
      spec.labels.at(spec.stub.rowname, default: none)
    }
    let properties = style-for(index, PARTS.stubhead, none, none)
    let stubhead = if label == none { [] } else { column-label(properties, label) }
    labels.push(_cell(
      properties,
      in-column(stubhead, PARTS.stubhead, none, none),
      align: label-alignment(setting("column-labels-align"), stub-align),
      stroke: label-rules,
    ))
  } else if has-leading-column {
    labels.push(_cell((:), [], stroke: label-rules))
  }
  for (position, name) in names.enumerate() {
    let properties = style-for(index, PARTS.column-labels, none, name)
    labels.push(_cell(
      properties,
      in-column(column-label(properties, spec.labels.at(name, default: [#name])), PARTS.column-labels, none, name),
      align: label-alignment(setting("column-labels-align"), alignments.at(position)),
      stroke: label-rules,
    ))
  }

  // Axis rows are plain cells: they are not data, so no style, mark or stripe
  // reaches them. The columns without an axis on that side stay empty.
  let axis-cells(side) = {
    let out = ()
    if has-leading-column { out.push(table.cell([])) }
    for (position, pair) in axes.enumerate() {
      let drawn = pair.at(side)
      let body = if drawn == none [] else { in-table-text(plot-text, drawn) }
      let name = names.at(position)
      let room = rooms.at(name).mark + column-rooms.at(name)
      if drawn != none and room != 0pt { body += h(room) }
      out.push(table.cell(align: alignments.at(position), body))
    }
    out
  }
  let has-top-axis = plan.any(entry => entry.part == "axis-top")
  if has-top-axis { labels += axis-cells("top") }

  // Group labels are their own headers, so the body is assembled entry by entry
  // rather than as one block of rows.
  let rows = ()
  let plots(name) = nanoplot-directives(spec.formats, name)
  // The plot columns whose cells hold more than the plot: a mark, combined text or
  // a stub indent. Their stub and body cells size their track.
  let widened = plot-columns.map(((name, part)) => name).filter(name => (
    plots(name).len() > 0
      and (
        name in marked-plots
          or rooms.at(name).combined
          or (
            name == spec.stub.rowname
              and spec.stub.indent != none
              and plot-rows(spec, name).any(row => depths.at(row) > 0)
          )
      )
  ))
  let held = (:)
  let group-names = group-labels(spec)
  for entry in plan {
    if entry.part == "group" {
      let label = group-names.at(entry.source)
      let properties = style-for(index, PARTS.row-groups, entry.source, none)
      rows.push(table.header(
        level: entry.level,
        repeat: setting("row-group-repeat"),
        _cell(
          properties,
          _marked(
            text(..label-settings(properties, weight: setting("row-group-weight")), label),
            marks-for(footnotes, PARTS.row-groups, entry.source, none),
          ),
          align: start,
          colspan: width,
          fill: setting("row-group-fill"),
          stroke: rules(top: top-border("group")),
        ),
      ))
    } else if entry.part == "summary" {
      let group = summaries.groups.at(entry.source.group)
      rows += summary-row(group.at(entry.source.row), PARTS.summary, entry.source, entry.side)
    } else if entry.part == "grand-summary" {
      // Wrapped in a non-repeating header of the same level as a group label, so
      // the last group's label is retired: a repeated "South" above the grand
      // total would say the total belongs to South. A grand summary on top comes
      // before every group, so it has no label to retire and is ordinary cells.
      let row = summary-row(summaries.grand.at(entry.source), PARTS.grand-summary, entry.source, entry.side)
      if entry.side == top {
        rows += row
      } else {
        rows.push(table.header(level: 3, repeat: false, ..row))
      }
    } else if entry.part == "axis-bottom" {
      rows += axis-cells("bottom")
    } else if entry.part == "body" {
      if has-stub {
        let properties = style-for(index, PARTS.stub, entry.source, none)
        let body = stub-body(spec, stub-content.at(entry.source), depths.at(entry.source), properties: properties)
        let cell = _cell(
          properties,
          beside-plot(body, PARTS.stub, entry.source, none),
          align: stub-align,
          fill: stripe-fill(entry),
        )
        let name = spec.stub.rowname
        if name in widened { held.insert(name, held.at(name, default: ()) + (cell,)) }
        rows.push(cell)
      } else if has-leading-column {
        rows.push(_cell((:), [], fill: stripe-fill(entry)))
      }
      for position in indices {
        let name = names.at(position)
        let properties = style-for(index, PARTS.body, entry.source, name)
        let metric = metrics.at(position)
        let cell = _cell(
          properties,
          beside-plot(
            align-cell(cells.at(position).at(entry.source), metric, style: properties.at("text", default: none)),
            PARTS.body,
            entry.source,
            name,
          ),
          align: alignments.at(position),
          fill: stripe-fill(entry),
        )
        if name in widened { held.insert(name, held.at(name, default: ()) + (cell,)) }
        rows.push(cell)
      }
    }
  }

  let notes = ()
  for (position, note) in spec.source-notes.enumerate() {
    notes.push(_cell(
      style-for(index, PARTS.source-notes, position, none),
      text(size: setting("source-note-size"), _marked(
        _text-of(note),
        marks-for(footnotes, PARTS.source-notes, position, none),
      )),
      align: setting("footer-align"),
      colspan: width,
      stroke: rules(top: if position == 0 { setting("footer-border-top") } else { none }),
    ))
  }

  // The footer prints the marked notes behind their marks and then the unmarked
  // ones, and a note's place in that sequence is what cells-footnotes addresses,
  // so the order is decided in one place and counted through once.
  let footnote-row = 0
  for footnote in footer-notes(footnotes) {
    let note = _text-of(footnote.note)
    let body = if footnote.mark == none { note } else { super(footnote.mark) + note }
    notes.push(_cell(
      style-for(index, PARTS.footnotes, footnote-row, none),
      text(size: setting("footnote-size"), body),
      align: setting("footer-align"),
      colspan: width,
      stroke: rules(top: if notes.len() == 0 { setting("footer-border-top") } else { none }),
    ))
    footnote-row += 1
  }


  // A named width wins; everything else sizes itself, including the stub.
  //
  // Typst narrows an `auto` track below a box that cannot break, so a plot column
  // gets a length, the plot and its inset. Where the cells hold more, it is the
  // width of those cells alone in a table, which sees their insets, styles, marks
  // and text, less what a `show table` rule adds around any table.
  //
  // Given a table width, the columns no columns-width names share what the named
  // ones leave: an `auto` track sizes to its content and would never fill the
  // width, so the table would sit inside a block wider than itself.
  let sized = setting("table-width") != auto
  let track(name) = {
    let given = spec.widths.at(name, default: auto)
    if given != auto {
      given
    } else if plots(name).len() > 0 {
      let least = nanoplot-track(widest-nanoplot(plots(name)), setting("cell-inset"))
      if name not in widened { return least }
      let probe(cells) = measure(table(columns: 1, inset: setting("cell-inset"), stroke: none, ..cells)).width
      calc.max(least.to-absolute(), probe(held.at(name, default: ())) - probe(()))
    } else if sized {
      1fr
    } else {
      auto
    }
  }
  let tracks = if has-stub { (track(spec.stub.rowname),) } else if has-leading-column { (auto,) } else { () }
  for name in names { tracks.push(track(name)) }

  // A table that must stay whole is wrapped rather than left to the page: an
  // unbreakable block is the only thing that stops Typst splitting rows. A table
  // width is a block of its own, inside which the fractional tracks resolve.
  let wrap(body) = {
    let held = if sized { block(width: setting("table-width"), body) } else { body }
    if setting("breakable") { held } else { block(breakable: false, held) }
  }

  // Rows the table will hold, so its own rules land on the first and the last
  // whatever the parts turn out to be. A table with no notes used to lose its
  // closing rule entirely, because the footer drew it.
  let body-rows = plan.filter(entry => entry.part in ("group", "body", "axis-bottom", "summary", "grand-summary"))
  let header-rows = levels.len() + 1 + int(has-top-axis)
  let row-count = head.len() + header-rows + body-rows.len() + notes.len()

  // Where the body opens and closes: the title block and the header are counted
  // from what was built above them, so the body opens under them and closes
  // wherever the footer begins.
  let body-opens = head.len() + header-rows
  let body-closes = body-opens + body-rows.len() - 1

  wrap(table(
    columns: tracks,
    inset: setting("cell-inset"),
    // A cell at `auto`, or with only a vertical part, takes this horizontal
    // alignment. Without it, the alignment around the table reaches into it.
    align: start,
    stroke: (x, y) => (
      top: if y == 0 {
        setting("table-border-top")
      } else if y == body-opens {
        setting("body-border-top")
      } else if y == body-closes + 1 {
        // The rule closing the body is written as the top of whatever follows
        // it. Written as a bottom it would meet the next row's own top on the
        // same edge, and two table-level strokes of one thickness do not both
        // draw there.
        setting("body-border-bottom")
      } else {
        setting("row-border")
      },
      bottom: if y != row-count - 1 {
        none
      } else if setting("table-border-bottom") != none {
        setting("table-border-bottom")
      } else if y == body-closes {
        // Nothing follows the body, so its closing rule is the table's own last
        // edge, unless the table already draws one there.
        setting("body-border-bottom")
      } else {
        none
      },
      // Between the columns rather than around the table, whose own edges are
      // table-border-top and table-border-bottom.
      left: if x == 0 { none } else { setting("column-border") },
    ),
    ..if head.len() > 0 {
      (table.header(level: 1, repeat: false, ..head),)
    } else { () },
    ..if labels.len() > 0 { (table.header(level: 2, repeat: true, ..labels),) } else { () },
    ..rows,
    ..if notes.len() > 0 { (table.footer(repeat: false, ..notes),) } else { () },
  ))
}

#let assemble(spec) = {
  let font = option(spec.options, "table-font")
  let size = option(spec.options, "table-font-size")
  set text(
    ..if font == none { (:) } else { (font: font) },
    ..if size == none { (:) } else { (size: size) },
  )
  _assembled(spec)
}

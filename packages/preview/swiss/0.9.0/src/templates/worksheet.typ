// Worksheet / exam: numbered exercises with points, answer space and an
// optional solution sheet from the same source.
//
//   swiss build main.typ                          -> student version
//   swiss build main.typ --input solutions=true   -> with solutions

#import "../tokens.typ": resolve, theme, u
#import "../grid.typ": span-row-with
#import "../components.typ": one-of, base, content-rules, hrule-with, type-size-with, md, check-flags, as-list
#import "../band.typ": slots, page-band, number
#import "../i18n.typ": format-date, str-for

#let _solutions = state("swiss-solutions", false)
#let _style = state("swiss-worksheet", (numbering: "1", answers: "lines"))
#let _exercise = counter("swiss-exercise")
#let _label-span = 2
#let _variant = state("swiss-variant", none)
#let _choice = counter("swiss-choice")

// ---- Variants ---------------------------------------------------------------

// A fixed order of n items for a variant, the same on every build:
// "A" keeps the order as written, "B" shuffles it (Fisher–Yates with a
// linear congruential generator, seeded by the variant and `seed`).
#let _order(n, variant, seed: 0) = {
  let order = range(n)
  if variant != "B" or n < 2 { return order }
  let x = 2027 + seed * 7919
  for i in range(n - 1, 0, step: -1) {
    x = calc.rem(x * 1103515245 + 12345, 2147483648)
    let j = calc.rem(calc.quo(x, 65536), i + 1)
    let a = order.at(i)
    order.at(i) = order.at(j)
    order.at(j) = a
  }
  // never the written order: B must differ from A
  if order == range(n) { order = range(1, n) + (0,) }
  order
}

/// Content that differs per variant, e.g. other numbers in an exercise and
/// its solution:  `#per-variant(a: [12], b: [16])`. Without a variant, A.
/// - a: none (default) | content. In variant A and without a variant
/// - b: none (default) | content. In variant B
/// Example: #per-variant(a: [12], b: [16])
#let per-variant(a: none, b: none) = context if _variant.get() == "B" { b } else { a }

// ---- Answer space -----------------------------------------------------------

/// `n` empty writing lines, 2 units (8 mm) apart.
/// Example: #lines(4)
#let lines(n) = context {
  let t = theme.get()
  block(above: u(t, 1), below: u(t, 1), breakable: true, {
    for _ in range(n) {
      v(u(t, 2), weak: false)
      line(length: 100%, stroke: t.stroke.hair + t.rule)
    }
  })
}

/// A box with a 5 mm square grid for calculations and sketches.
/// - size: 5mm (default) | length. The side of one square
/// Example: #squares(40mm)
#let squares(height, size: 5mm) = context {
  let t = theme.get()
  let cell = tiling(size: (size, size), {
    place(line(start: (0pt, 0pt), end: (size, 0pt), stroke: t.stroke.hair + t.rule))
    place(line(start: (0pt, 0pt), end: (0pt, size), stroke: t.stroke.hair + t.rule))
  })
  block(above: u(t, 1), below: u(t, 1),
    rect(width: 100%, height: height, fill: cell, stroke: t.stroke.hair + t.rule))
}

/// Solution for the exercise. Hidden in the student version, where it
/// leaves `lines` writing lines (or `space`: a length, "squares:<n>" …).
///   #solution(lines: 4)[The grid has 12 columns.]
/// - lines: 3 (default) | int. Writing lines left in the student version
/// - space: auto (default) | length | content. Instead of the lines: empty space, or e.g. squares(40mm)
/// Example: #solution(lines: 3)[The grid has 12 columns.]
#let solution(lines: 3, space: auto, body) = context {
  let t = theme.get()
  if _solutions.get() {
    block(
      above: u(t, 1),
      below: u(t, 1),
      inset: (left: u(t, 1)),
      stroke: (left: t.stroke.heavy + t.accent),
      breakable: true,
      {
        set text(fill: t.accent)
        text(weight: "bold", str-for(t, "solution"))
        linebreak()
        body
      },
    )
  } else if space != auto {
    if type(space) == length { v(space) } else { space }
  } else if lines > 0 and _style.get().answers == "squares" {
    // Same height as the writing lines would take.
    squares(u(t, 2) * lines)
  } else if lines > 0 {
    // The `lines` parameter shadows the function: build them here.
    block(above: u(t, 1), below: u(t, 1), {
      for _ in range(lines) {
        v(u(t, 2))
        line(length: 100%, stroke: t.stroke.hair + t.rule)
      }
    })
  }
}

/// Fill-in gap inside a sentence: shows the answer with solutions, an
/// empty line otherwise.   `The grid has #blank[12] columns.`
/// - width: 25mm (default) | length. The length of the empty line
/// Example: #blank[12]
#let blank(width: 25mm, answer) = context {
  let t = theme.get()
  if _solutions.get() {
    box(stroke: (bottom: t.stroke.regular + t.accent), outset: (bottom: 2pt), text(fill: t.accent, weight: "bold", answer))
  } else {
    box(width: width, stroke: (bottom: t.stroke.regular + t.ink), outset: (bottom: 2pt), [])
  }
}

/// Multiple choice. `correct` is the index (or array of indices) of the
/// right answers, starting at 0; they are ticked with solutions.
/// In variant B the options are shuffled (and the right ones still ticked);
/// `shuffle: false` keeps their order, e.g. for "all of the above".
/// - correct: () (default) | int | array. Index or indices of the right options, from 0
/// - columns: 1 (default) | int. The options side by side in this many columns
/// - shuffle: true (default) | false. false keeps the order in variant B
/// Example: #choice([10], [12], [16], correct: 1)
#let choice(correct: (), columns: 1, shuffle: true, ..options) = context {
  let t = theme.get()
  _choice.step()
  let right = if type(correct) == int { (correct,) } else { correct }
  let show-it = _solutions.get()
  let order = if shuffle { _order(options.pos().len(), _variant.get(), seed: _choice.get().first() + 1) }
    else { range(options.pos().len()) }
  let check(on) = box(
    // cap height, as the checklist and the marker: the box ends level with the letters
    width: t.size.body * t.cap, height: t.size.body * t.cap, baseline: 0pt,
    stroke: t.stroke.regular + if on { t.accent } else { t.ink },
    fill: if on { t.accent } else { none },
  )
  block(above: u(t, 1), below: u(t, 1), grid(
    columns: (1fr,) * columns,
    row-gutter: u(t, 1),
    column-gutter: t.gutter,
    ..order.map(i => {
      let o = options.pos().at(i)
      let on = show-it and i in right
      grid(columns: (auto, 1fr), column-gutter: 0.6em, check(on), if on { text(fill: t.accent, o) } else { o })
    }),
  ))
}

// ---- Exercises ----------------------------------------------------------------

/// A numbered exercise; the number sits in the label column.
///   #exercise(points: 4, title: [Grid])[Text of the exercise …]
/// - points: none (default) | int. Points, at the right edge and in the points table
/// - title: none (default) | content. A bold title after the number
/// Example: #exercise(points: 2, title: [Grid])[How many columns has the grid? #solution[Twelve.]]
#let exercise(points: none, title: none, body) = [#context {
  let t = theme.get()
  _exercise.step()
  let n = numbering(_style.get().numbering, _exercise.get().first() + 1)
  [#metadata((points: points, number: n))<swiss-exercise>]
  block(above: u(t, 3), below: u(t, 1), breakable: true, {
    span-row-with(t,
      (_label-span, text(weight: "bold", fill: t.accent, size: t.size.large, n)),
      (t.columns - _label-span, {
        grid(columns: (1fr, auto), column-gutter: t.gutter,
          if title != none { text(weight: "bold", md(title)) },
          if points != none { text(size: t.size.small, fill: t.gray, [#points #str-for(t, "points-short")]) },
        )
        if title != none or points != none { v(u(t, 0.5)) }
        body
      }),
    )
  })
}<swiss-exercise-item>]

// The body with its exercises in the order of the variant: they trade
// places among themselves, within their section (between two headings);
// text, headings and everything else stay where they are.
#let _reorder(body, variant) = {
  if variant != "B" { return body }
  let children = if body.has("children") { body.children } else { (body,) }
  let is-ex(c) = c.at("label", default: none) == <swiss-exercise-item>
  // the places of the exercises, per section
  let sections = ((),)
  for (k, c) in children.enumerate() {
    if c.func() == heading { sections.push(()) }
    else if is-ex(c) { sections.last().push(k) }
  }
  let out = children
  for (n, places) in sections.enumerate() {
    let order = _order(places.len(), variant, seed: n)
    for (slot, from) in order.enumerate() { out.at(places.at(slot)) = children.at(places.at(from)) }
  }
  out.join()
  // Exercises inside other content (a block, the scope of a set rule)
  // cannot move: say so rather than hand out B in the order of A.
  let found = sections.map(p => p.len()).sum()
  context if query(<swiss-exercise>).len() > found {
    panic("worksheet: variant B can only reorder exercises that stand at the top level of the document, not inside a block or after a set rule; move the set rules into the tokens, or above the #show line")
  }
}

/// Table with the points per exercise, the total and empty score cells.
/// Placed automatically on the first page when `points-table: true`.
/// - grade: false (default) | true. A column for the grade
/// Example: #points-overview()
#let points-overview(grade: false) = context {
  let t = theme.get()
  let marks = query(<swiss-exercise>).map(m => m.value)
  let ex = marks.map(m => m.points)
  if ex.len() == 0 { return }
  let total = ex.filter(p => p != none).sum(default: 0)
  let n = ex.len()
  let extra = if grade { 1 } else { 0 }
  set text(size: t.size.small)
  // Horizontal rules only; the score cells are lines to write on, like the
  // name fields above, so the table needs no boxes.
  let write = box(width: 100%, height: u(t, 2), stroke: (bottom: t.stroke.regular + t.ink))
  table(
    columns: (auto,) + (1fr,) * (n + 1 + extra),
    stroke: (x, y) => (
      top: if y == 0 { t.stroke.regular + t.ink },
      bottom: if y == 0 { t.stroke.hair + t.rule },
    ),
    inset: (x, y) => (
      left: if x == 0 { 0pt } else { u(t, 0.5) },
      right: u(t, 0.5),
      top: u(t, 0.5),
      bottom: if y == 2 { 0pt } else { u(t, 0.5) },
    ),
    align: start + bottom,
    text(weight: "bold", str-for(t, "exercise")),
    ..marks.map(m => text(weight: "bold", m.number)),
    text(weight: "bold", str-for(t, "total")),
    ..if grade { (text(weight: "bold", str-for(t, "grade")),) },
    text(fill: t.gray, str-for(t, "points")),
    ..ex.map(p => text(fill: t.gray, if p == none { [–] } else { str(p) })),
    text(fill: t.gray, str(total)),
    ..if grade { ([],) },
    text(weight: "bold", str-for(t, "score")),
    ..range(n + 1 + extra).map(_ => write),
  )
}

// ---- Template -------------------------------------------------------------

/// Worksheet or exam.
///
/// - title: e.g. "Worksheet 3: Grids"
/// - subject, course: shown above the title (e.g. "Typography", "Class 3b")
/// - date: auto | datetime | content | none
/// - duration: e.g. "45 min"
/// - instructions: short note under the head (allowed aids, …)
/// - fields: auto (default, name and class) | array of labels | (); name fields to fill in
/// - points-table: overview of points per exercise on the first page
/// - grade: add a grade column to the points table
/// - solutions: auto (from `--input solutions=true`) | true | false
/// - numbering: "1" (default) | "A" | "a" | "I"; exercise numbers, any numbering pattern works
/// - answer-style: "lines" (default) | "squares" for the space solutions leave
/// - variant: auto (default) | none | "A" | "B". auto reads
///   `--input variant=A` or `B`, else none. Two versions of one exam: A keeps the order as
///   written, B has the exercises (within each section) and the options of
///   each choice in another order, the same on every build;
///   per-variant(a:, b:) for content that differs. The variant stands in
///   the head.
/// - header: none (default) | (left:, middle:, right:, first:) slots |
///   content; from the second page unless first: true
/// - footer: auto (title, page number) | none | slots | content
/// - logo: none | path("logo.svg") | image(..). Shown as `logo` in a header
///   or footer slot
/// - tokens, accent: design overrides
/// - equation-numbering: "all" (default) | "labelled" | none.
///   Which equations get a number: all, only those with a label, or none
#let worksheet(
  title: none,
  subject: none,
  course: none,
  date: auto,
  duration: none,
  instructions: none,
  fields: auto,
  points-table: true,
  grade: false,
  solutions: auto,
  numbering: "1",
  answer-style: "lines",
  variant: auto,
  header: none,
  footer: auto,
  logo: none,
  equation-numbering: "all",
  tokens: (:),
  accent: auto,
  body,
) = {
  one-of("worksheet", "equation-numbering", equation-numbering, ("all", "labelled", none))
  let t = resolve(tokens, accent: accent, logo: logo)
  let show-solutions = if solutions == auto {
    sys.inputs.at("solutions", default: "false") in ("true", "1", "yes")
  } else { solutions }
  set document(title: if type(title) == str { title } else { none })
  show: base.with(t)
  show: content-rules.with(t, equations: equation-numbering)
  // A heading opens a part: more space above it than between two
  // exercises, so it stands apart from the exercise before it.
  show heading: set block(above: u(t, 4), below: u(t, 1))
  _solutions.update(show-solutions)
  one-of("worksheet", "answer-style", answer-style, ("lines", "squares"))
  check-flags("worksheet", (points-table: points-table, grade: grade))
  one-of("worksheet", "solutions", solutions, (auto, true, false))
  _style.update((numbering: numbering, answers: answer-style))
  one-of("worksheet", "variant", variant, (auto, none, "A", "B"))
  let variant = if variant == auto {
    let given = sys.inputs.at("variant", default: none)
    if given != none and given not in ("A", "B") {
      panic("worksheet: --input variant must be A or B, got " + repr(given))
    }
    given
  } else { variant }
  _variant.update(variant)
  set page(
    header: page-band(t, kind: "header", spans: (left: 6, right: 2), slots(header, (:), who: "worksheet", kind: "header")),
    footer: page-band(t, hide-single: true, spans: (left: 6, right: 2), slots(footer, (
      left: [#md(title)#if variant != none [ · #str-for(t, "variant") #variant]#if show-solutions [ · #text(fill: t.accent, str-for(t, "solution"))]],
      right: number(t),
    ), who: "worksheet", keep: "right")),
  )
  set enum(numbering: "a)", spacing: u(t, 1))

  // ---- Head
  span-row-with(t,
    (8, text(weight: "bold", fill: t.accent, {
      (subject, course).filter(x => x != none).map(md).join([ · ])
    })),
    (4, align(end, text(fill: t.gray, hyphenate: false, {
      let when = (if date != none { format-date(t, date) }, md(duration)).filter(x => x != none)
      let mark = if variant != none { text(weight: "bold", fill: t.ink, [#str-for(t, "variant")~#variant]) }
      if mark == none or when.len() == 0 { (..when, mark).filter(x => x != none).join([ · ]) } else {
        // One line if it fits; else the variant on a line of its own,
        // never broken: it is what a student must not miss.
        layout(size => {
          let line = (..when, mark).join([ · ])
          if measure(line).width <= size.width { line } else { when.join([ · ]); linebreak(); mark }
        })
      }
    }))),
  )
  // the accent rule that opens every document
  v(u(t, 1))
  hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 1.5))
  block(type-size-with(t, "large", weight: "bold", md(title)))
  v(u(t, 2))

  // Fields to fill in (empty for the solution sheet).
  let names = if fields == auto { (str-for(t, "name"), str-for(t, "class")) } else { as-list("worksheet", "fields", fields) }
  if names.len() > 0 {
    grid(
      columns: (auto, 1fr) * names.len(),
      column-gutter: (u(t, 1), t.gutter) * names.len(),
      ..names.map(f => (text(size: t.size.small, fill: t.gray, f), box(width: 100%, height: 1em, stroke: (bottom: t.stroke.regular + t.ink)))).flatten(),
    )
    v(u(t, 2))
  }

  if points-table { points-overview(grade: grade) }
  if instructions != none {
    v(u(t, 1))
    block(type-size-with(t, "small", fill: t.gray, md(instructions)))
  }
  hrule-with(t, strength: "heavy", above: u(t, 2), below: u(t, 1))

  _reorder(body, variant)
}

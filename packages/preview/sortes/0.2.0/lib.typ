// sortes: question banks and sampled exams.
//
// Bank:  #q(<id>)[Stem. - choice - #correct[choice] ...]
//        #q(<id>)[Stem. #blank[one-line answer]]   #q(<id>)[Stem. #answer[long answer]]
// Exam:  #show: sortes.with(bank: include "bank.typ", lock: json("sortes.lock"))
//        #draw(<section>, 5)   #pick(<id>, ...)

#let sortes-letters = "ABCDEFGHIJ"
#let sortes-question-counter = counter("sortes-q")
#let sortes-request-counter = counter("sortes-request")
#let sortes-bank = state("sortes-bank", (:))
#let sortes-lock = state("sortes-lock", none)
#let sortes-choices = state("sortes-choices", "lettered")

#let sortes-space = [ ].func()
#let sortes-blue = rgb("#2a40e2")

/// The version being rendered ("A", "B", ...). Set by `sortes build`.
#let version() = sys.inputs.at("sortes-version", default: "A")

/// True when rendering the solution copy. Follows `--input mode=sol` too, so
/// it agrees with templates that use it. Previews show solutions.
#let solution() = sys.inputs.at("sortes-mode", default: sys.inputs.at("mode", default: "sol")) == "sol"

// Markers. Each is invisible metadata carrying its body, so `q` can find it.
#let sortes-tag(name, body) = metadata(("sortes-tag": name, body: body))
#let correct(body) = sortes-tag("correct", body)
#let why(body) = sortes-tag("why", body)

/// The model answer of a question answered on one line. `expect` says what
/// to write, e.g. `expect: [a *number*]`, and shows next to the line.
#let blank(expect: none, body) = metadata(("sortes-tag": "blank", body: body, expect: expect))

/// The model answer of a question answered in a box `height` tall.
/// `height: none` prints no box, for answers written on separate paper.
#let answer(height: 4cm, body) = metadata(("sortes-tag": "answer", body: body, height: height))

#let sortes-tagged(c) = {
  if type(c) != content { return none }
  if c.func() == metadata and type(c.value) == dictionary and "sortes-tag" in c.value {
    return c.value
  }
  if c.has("children") {
    let real = c.children.filter(x => x.func() not in (sortes-space, parbreak))
    if real.len() == 1 { return sortes-tagged(real.first()) }
  }
  none
}

#let sortes-trim(xs) = {
  let empty(x) = x.func() in (sortes-space, parbreak, linebreak)
  while xs.len() > 0 and empty(xs.first()) { xs = xs.slice(1) }
  while xs.len() > 0 and empty(xs.last()) { xs = xs.slice(0, -1) }
  xs
}

// The words in some content, for recognizing a question after edits.
#let sortes-plain(c) = {
  if c == none { return "" }
  if type(c) == str { return c }
  if type(c) != content { return "" }
  if c.has("text") and type(c.text) == str { return c.text }
  if c.has("children") { return c.children.map(sortes-plain).join(" ", default: "") }
  if c.has("body") { return sortes-plain(c.body) }
  if c.has("child") { return sortes-plain(c.child) }
  ""
}

#let sortes-format-points(p) = if p == calc.floor(p) { str(int(p)) } else { str(p) }

#let sortes-bubble(letter, filled, square: false) = {
  let paint = if filled { sortes-blue } else { black }
  let mark = if letter == none { none } else {
    text(size: 0.68em, fill: if filled { white } else { black }, weight: 600, letter)
  }
  let shape = if square {
    let side = if letter == none { 0.8em } else { 1.15em }
    rect(width: side, height: side, inset: 0pt, stroke: 0.5pt + paint, fill: if filled { paint } else { none })
  } else {
    circle(radius: if letter == none { 0.43em } else { 0.58em }, inset: 0pt, stroke: 0.5pt + paint, fill: if filled { paint } else { none })
  }
  box(baseline: 0.2em, {
    shape
    place(center + horizon, mark)
  })
}

// Render one question. `perm.at(i)` is the original index of the choice shown
// at position i.
#let sortes-render(d, perm: none, points: none, show-id: false) = {
  sortes-question-counter.step()
  context {
    let sol = solution()
    let n = d.choices.len()
    let stale = perm != none and perm.sorted() != range(n)
    let perm = if perm == none or stale { range(n) } else { perm }
    let multi = d.correct.len() > 1
    let head = {
      if points != none {
        text(weight: 500)[[#sortes-format-points(points) #if points == 1 [pt] else [pts]]]
        h(0.4em)
      }
      d.stem
      if show-id {
        h(1fr)
        text(size: 0.75em, fill: luma(130), raw("<" + d.id + ">"))
      }
      if stale {
        h(1fr)
        text(size: 0.75em, fill: red.darken(20%))[changed since the last build; run `sortes build`]
      }
    }
    let body = {
      head
      if d.choices.len() > 0 {
        v(0.2em)
        grid(
          columns: range(d.cols).map(_ => 1fr),
          row-gutter: 0.75em,
          column-gutter: 1em,
          ..perm.enumerate().map(((i, j)) => grid(
            columns: (auto, 1fr),
            column-gutter: 0.55em,
            sortes-bubble(
              if sortes-choices.get() == "lettered" { sortes-letters.at(i) },
              sol and j in d.correct,
              square: multi,
            ),
            d.choices.at(j),
          ))
        )
      } else if d.form == "blank" {
        v(0.2em)
        grid(
          columns: (auto, 1fr),
          column-gutter: 0.75em,
          align: horizon,
          [*Answer* (#if d.expect != none [#d.expect on] *ONE line*):],
          box(
            width: 100%,
            height: 2em,
            inset: (x: 6pt),
            stroke: 0.5pt + if sol { sortes-blue } else { black },
            align(left + horizon, if sol and d.answer != none { text(fill: sortes-blue, d.answer) }),
          ),
        )
      } else if d.height == none {
        if sol and d.answer not in (none, []) {
          v(0.2em)
          text(fill: sortes-blue, d.answer)
        }
      } else {
        v(0.2em)
        block(
          width: 100%,
          height: if sol { auto } else { d.height },
          inset: 8pt,
          stroke: 0.5pt + if sol { sortes-blue } else { black },
          if sol and d.answer != none { text(fill: sortes-blue, d.answer) },
        )
      }
      if sol and d.why != none {
        v(0.1em)
        text(size: 0.85em, fill: luma(90))[_Why:_ #d.why]
      }
    }
    block(width: 100%, breakable: false, above: 1.4em, grid(
      columns: (1.6em, 1fr),
      [*#sortes-question-counter.display()*.],
      body,
    ))
  }
}

#let sortes-same-id(id) = "sortes: <" + id + "> is the ID of two questions; give one of them a new ID"

/// A question. Its first argument is its ID, written as a label.
///
/// A question is one of three forms:
/// - choices: a `-` list, each right one wrapped in `#correct[...]`. More than
///   one correct choice makes it multi-select.
/// - one line: the model answer in `#blank[...]`.
/// - a box: the model answer in `#answer[...]`. A question with neither
///   choices nor a `#blank` gets a box too.
#let q(id, body, kind: none, points: none, shuffle: true, cols: 1) = {
  assert(
    type(id) == label,
    message: "sortes: a question starts with its ID, written as a label: #q(<my-question>)[...]",
  )
  let name = str(id)
  let children = if body.has("children") { body.children } else { (body,) }
  let stem = ()
  // List items since the last stem content. Only the list that ends the
  // question holds the choices; a list followed by more text is part of the stem.
  let run = ()
  let why-text = none
  // The #blank or #answer, if any.
  let written = ()
  for c in children {
    let t = sortes-tagged(c)
    if t != none and t.at("sortes-tag") == "why" {
      why-text = t.body
    } else if t != none and t.at("sortes-tag") in ("blank", "answer") {
      written.push(t)
    } else if c.func() == list.item or (run.len() > 0 and c.func() in (sortes-space, parbreak)) {
      run.push(c)
    } else {
      stem += run
      run = ()
      stem.push(c)
    }
  }
  let choices = ()
  let right = ()
  for c in run.filter(c => c.func() == list.item) {
    let t = sortes-tagged(c.body)
    if t != none and t.at("sortes-tag") == "correct" {
      right.push(choices.len())
      choices.push(t.body)
    } else {
      choices.push(c.body)
    }
  }

  let marker(t) = if t.at("sortes-tag") == "blank" { "a #blank" } else { "an #answer" }
  let forms = (if choices.len() > 0 { ("choices",) } else { () }) + written.map(marker)
  assert(
    forms.len() <= 1,
    message: "sortes: question <"
      + name
      + "> has "
      + forms.slice(0, calc.min(2, forms.len())).join(" and ")
      + "; give it one of: choices, a #blank, or an #answer",
  )
  let written = written.at(0, default: (:))
  let height = written.at("height", default: 4cm)
  assert(
    height == none or type(height) in (length, ratio, relative),
    message: "sortes: question <"
      + name
      + "> has #answer(height: "
      + repr(height)
      + "); give height a length like 6cm, or none for no box",
  )

  if choices.len() > 0 {
    assert(right.len() > 0, message: "sortes: question <" + name + "> has no choice marked #correct[...]")
    assert(
      choices.len() >= 2 and choices.len() <= 5,
      message: "sortes: question <"
        + name
        + "> has "
        + str(choices.len())
        + " choices; Gradescope bubble sheets fit 2 to 5",
    )
  }
  let d = (
    "sortes-tag": "q",
    id: name,
    kind: kind,
    points: points,
    form: if choices.len() > 0 { "choices" } else { written.at("sortes-tag", default: "answer") },
    height: height,
    expect: written.at("expect", default: none),
    shuffle: shuffle,
    cols: cols,
    stem: sortes-trim(stem).join(),
    choices: choices,
    correct: right,
    why: why-text,
    answer: written.at("body", default: none),
  )
  metadata(d)
  // Exams catch this in sortes-collect; the bank preview is where a TA sees it.
  context {
    let same = query(selector(metadata).before(here())).filter(m => (
      type(m.value) == dictionary and m.value.at("sortes-tag", default: none) == "q" and m.value.id == name
    ))
    assert(same.len() < 2, message: sortes-same-id(name))
  }
  sortes-render(d, points: points, show-id: true)
}

// Walk included bank content and return its questions, each tagged with the
// label of the heading above it.
#let sortes-flatten(c) = {
  if type(c) != content { return () }
  if c.func() == heading { return (c,) }
  if c.func() == metadata {
    let v = c.value
    return if type(v) == dictionary and v.at("sortes-tag", default: none) == "q" { (c,) } else { () }
  }
  if c.has("children") { return c.children.map(sortes-flatten).flatten() }
  if c.has("child") { return sortes-flatten(c.child) }
  if c.has("body") and type(c.body) == content { return sortes-flatten(c.body) }
  ()
}

#let sortes-collect(bank) = {
  let section = none
  let qs = (:)
  for e in sortes-flatten(bank) {
    if e.func() == heading {
      section = if e.has("label") { str(e.label) } else { none }
    } else {
      let d = e.value
      assert(d.id not in qs, message: sortes-same-id(d.id))
      qs.insert(d.id, d + (section: section))
    }
  }
  qs
}

// True for a "YYYY-MM-DD" string naming a real day.
#let sortes-is-day(s) = {
  if type(s) != str { return false }
  let m = s.match(regex("^(\d{4})-(\d{2})-(\d{2})$"))
  if m == none { return false }
  let (y, mo, d) = m.captures.map(int)
  let leap = calc.rem(y, 4) == 0 and (calc.rem(y, 100) != 0 or calc.rem(y, 400) == 0)
  let days = (31, if leap { 29 } else { 28 }, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)
  mo >= 1 and mo <= 12 and d >= 1 and d <= days.at(mo - 1)
}

/// Set up an exam. `bank` is your bank file, passed with `include`; `lock` is
/// the directory's `sortes.lock`, passed with `json`. `title` names the exam; it
/// isn't printed (your template prints what it likes, e.g. from `summary()`),
/// and it tells exams with the same draws apart.
///
/// `repeats` is how many questions, as a share of the exam, may be expected
/// to repeat from exams in past terms (sibling directories). `sortes build` avoids
/// the newest past exams' questions only as far as needed to stay under it.
/// `memory` is how many of the most recent past terms count; questions from
/// older terms are fresh again. `none` counts every past term.
#let sortes(
  bank: none,
  lock: none,
  title: none,
  versions: 1,
  points: none,
  seed: none,
  max-run: 3,
  choices: "lettered",
  repeats: 10%,
  memory: 2,
  date: none,
  body,
) = {
  let date = if type(date) == datetime { date.display("[year]-[month]-[day]") } else { date }
  assert(
    date == none or sortes-is-day(date),
    message: "sortes: date is the day of the exam, like date: \"2027-02-26\" or date: datetime(year: 2027, month: 2, day: 26)",
  )
  assert(type(repeats) == ratio, message: "sortes: repeats is a percentage, like repeats: 10%")
  assert(
    memory == none or (type(memory) == int and memory >= 0),
    message: "sortes: memory is how many past terms count, like memory: 2, or none for all of them",
  )
  assert(
    choices in ("lettered", "bubbled"),
    message: "sortes: choices must be \"lettered\" (A–E, for bubble sheets) or \"bubbled\" (empty circles)",
  )
  assert(
    bank != none,
    message: "sortes: pass your bank: #show: sortes.with(bank: include \"bank.typ\", lock: json(\"sortes.lock\"))",
  )
  assert(versions >= 1 and versions <= 26, message: "sortes: versions must be between 1 and 26")
  let qs = sortes-collect(bank)
  let summary = qs
    .values()
    .map(d => (
      id: d.id,
      section: d.section,
      kind: d.kind,
      choices: d.choices.len(),
      correct: d.correct,
      points: d.points,
      shuffle: d.shuffle,
      // Text of the stem and each choice, so sortes can follow edits.
      stem: repr(d.stem),
      texts: d.choices.map(repr),
      plains: d.choices.map(sortes-plain),
    ))
  [#metadata((
      "sortes-tag": "exam",
      title: if type(title) == str { title } else { none },
      versions: versions,
      points: points,
      seed: seed,
      max-run: max-run,
      repeats: repeats / 100%,
      memory: memory,
      date: date,
      questions: summary,
    )) <sortes>]
  sortes-bank.update(qs)
  sortes-lock.update(lock)
  sortes-choices.update(choices)
  body
}

#let sortes-note(body) = block(
  width: 100%,
  inset: 10pt,
  radius: 4pt,
  stroke: (paint: luma(160), dash: "dashed"),
  text(fill: luma(90), body),
)

#let sortes-requests() = query(<sortes>).filter(m => m.value.at("sortes-tag", default: none) in ("draw", "pick"))

// This exam's entry in the lock. `sortes build` names it; a preview finds the
// entry whose draws, picks, title and number of versions match this file.
// Returns "ambiguous" when several entries match.
#let sortes-entry() = {
  let lock = sortes-lock.final()
  if type(lock) != dictionary or type(lock.at("exams", default: none)) != dictionary { return none }
  let name = sys.inputs.at("sortes-exam", default: none)
  if name != none { return lock.exams.at(name, default: none) }
  let reqs = sortes-requests().map(m => m.value)
  let exam = query(<sortes>).map(m => m.value).find(v => v.at("sortes-tag", default: none) == "exam")
  let found = lock
    .exams
    .values()
    .filter(e => (
      e.at("requests", default: none) == reqs
        and e.at("title", default: none) == exam.title
        and e.at("versions", default: (:)).len() == exam.versions
    ))
  if found.len() == 1 { found.first() } else if found.len() > 1 { "ambiguous" } else { none }
}

/// Question count and points of the exam, in total and per heading, for
/// covers and section headers. Call it inside `context`. Points are `none`
/// until the first `sortes build`.
///
/// Returns `(title: "Midterm", date: "2027-02-26", versions: 4, questions: 40, points: 100,
/// sections: ((heading: [..], label: .., questions: 8, points: 20), ..))`.
#let summary() = {
  let entry = sortes-entry()
  if type(entry) == str { entry = none }
  let sections = ()
  let total = 0
  let has-points = entry != none and entry.points.len() > 0
  let total-points = if has-points { 0 } else { none }
  let last = none
  for (i, m) in sortes-requests().enumerate() {
    let v = m.value
    let ids = if entry == none { none } else { entry.draws.at(i, default: none) }
    let n = if ids != none { ids.len() } else if v.at("sortes-tag") == "pick" { v.ids.len() } else { v.n }
    let p = if ids == none or not has-points { none } else {
      ids.map(id => entry.points.at(id, default: 0)).sum(default: 0)
    }
    let hs = query(selector(heading).before(m.location()))
    let h = if hs.len() > 0 { hs.last() } else { none }
    let loc = if h == none { none } else { h.location() }
    if sections.len() > 0 and last == loc {
      sections.last().questions += n
      if p != none { sections.last().points += p }
    } else {
      sections.push((
        heading: if h == none { none } else { h.body },
        label: if h != none and h.has("label") { h.label } else { none },
        questions: n,
        points: p,
      ))
    }
    last = loc
    total += n
    if total-points != none and p != none { total-points += p }
  }
  let exam = query(<sortes>).map(m => m.value).find(v => v.at("sortes-tag", default: none) == "exam")
  (
    title: exam.title,
    date: exam.at("date", default: none),
    versions: exam.versions,
    questions: total,
    points: total-points,
    sections: sections,
  )
}

#let sortes-request(req) = {
  [#metadata(req) <sortes>]
  sortes-request-counter.step()
  context {
    let i = sortes-request-counter.get().first() - 1
    let entry = sortes-entry()
    let ambiguous = type(entry) == str
    if ambiguous { entry = none }
    let qs = sortes-bank.get()
    let items = if entry == none { none } else {
      entry.versions.at(version(), default: ()).at(i, default: none)
    }
    // Recorded questions render from the lock; only new requests need the bank.
    if items == none and req.at("sortes-tag") == "pick" {
      for id in req.ids {
        assert(id in qs, message: "sortes: there's no question <" + id + "> in the bank")
      }
    } else if items == none {
      let n = qs.values().filter(d => d.section == req.section).len()
      assert(n > 0, message: "sortes: no questions under a heading labeled <" + req.section + "> in the bank")
    }
    if items == none {
      if req.at("sortes-tag") == "pick" {
        for id in req.ids { sortes-render(qs.at(id)) }
      } else {
        if ambiguous {
          sortes-note[Other exams in `sortes.lock` have the same draws, title and versions as this one, so the preview can't tell which is this. Give this exam its own `title:` in `sortes.with` (it isn't printed).]
        } else {
          sortes-note[#req.n #if req.n == 1 [question] else [questions] from #raw("<" + req.section + ">") will appear here after `sortes build`.]
        }
      }
    } else {
      for it in items {
        if it.id in qs {
          sortes-render(qs.at(it.id), perm: it.perm, points: entry.points.at(it.id, default: none))
        } else {
          sortes-question-counter.step()
          sortes-note[#context sortes-question-counter.display(). #raw("<" + it.id + ">") is no longer in the bank.]
        }
      }
    }
  }
}

/// Draw `n` unused questions from the bank section labeled `section`.
/// `min: (compute: 2)` asks for at least that many of a kind.
#let draw(section, n, min: (:)) = {
  assert(type(section) == label, message: "sortes: draw from a section label: #draw(<regression>, 5)")
  sortes-request(("sortes-tag": "draw", section: str(section), n: n, min: min))
}

/// Put these questions in the exam, in this order.
#let pick(..ids) = {
  for id in ids.pos() {
    assert(type(id) == label, message: "sortes: pick questions by ID: #pick(<my-question>)")
  }
  sortes-request(("sortes-tag": "pick", ids: ids.pos().map(str)))
}

#import "count.typ": clock, words
#import "story.typ": anchor, config, letters, stories

#let usual-questions = (
  failure: "Tell me about a time you failed.",
  conflict: "Tell me about a conflict with a coworker.",
  pressure: "Tell me about a time you worked under pressure.",
  problem: "Tell me about a hard problem you solved.",
  leadership: "Tell me about a time you led without the title.",
  change: "Tell me about something you changed.",
  learning: "Tell me about a time you had to learn fast.",
  proud: "What are you most proud of?",
)

#let overview(accent, questions) = context {
  let all = stories.final()
  if all.len() == 0 { return [Write your first `#story(..)`, and this page fills itself.] }
  heading(level: 2)[The stories]
  grid(
    columns: (auto, 1fr, auto), column-gutter: 10pt, row-gutter: 7pt,
    ..all.enumerate().map(((n, s)) => (
      text(weight: "bold", fill: accent)[#(n + 1)],
      link(anchor(n + 1), s.title),
      text(number-width: "tabular", clock(s.seconds)),
    )).flatten(),
  )
  heading(level: 2)[Which story for which question]
  table(
    columns: (1fr, ..all.map(_ => 26pt)), align: (left, ..all.map(_ => center)), inset: (x: 5pt, y: 5.5pt), stroke: none,
    table.hline(stroke: 0.6pt + luma(60)),
    table.header([*The question*], ..all.enumerate().map(((n, _)) => text(weight: "bold", fill: accent)[#(n + 1)])),
    table.hline(stroke: 0.6pt + luma(60)),
    ..questions.pairs().map(((key, question)) => {
      let has = all.map(s => key in s.fits)
      if has.any(x => x) {
        ([#question], ..has.map(x => if x { text(fill: accent)[●] } else { [] }), table.hline(stroke: 0.3pt + luma(200)))
      } else {
        ([#question], table.cell(colspan: all.len(), align: right, text(size: 8.5pt, fill: rgb("#8a4b00"))[no story]), table.hline(stroke: 0.3pt + luma(200)))
      }
    }).flatten(),
  )
}

#let cards(accent) = context {
  let all = stories.final()
  if all.len() > 0 {
    block(breakable: false, above: 30pt, {
      heading(level: 2)[Cards to cut out]
      grid(
        columns: (1fr, 1fr), gutter: 10pt,
        ..all.enumerate().map(((n, s)) => block(width: 100%, inset: 9pt, radius: 3pt, stroke: (paint: luma(150), thickness: 0.7pt, dash: "dashed"), {
          text(weight: "bold")[#text(fill: accent)[#(n + 1)]#h(5pt)#s.title]
          v(-3pt)
          grid(
            columns: (12pt, 1fr), row-gutter: 5.5pt,
            ..letters.enumerate().map(((k, l)) => (
              text(weight: "bold", fill: accent, upper(l.first())),
              if k < s.cue.len() { s.cue.at(k) } else { words(s.parts.at(k)).slice(0, calc.min(4, words(s.parts.at(k)).len())).join(" ") + " …" },
            )).flatten(),
          )
        })),
      )
    })
  }
}

#let sheet(
  name: none,
  role: none,
  company: none,
  day: none,
  pace: 140,
  limit: 120,
  notes: true,
  questions: usual-questions,
  ask: (),
  paper: "us-letter",
  accent: rgb("#3346c4"),
  body,
) = {
  let about = (role, company, day).filter(x => x != none)
  set document(title: "Interview stories")
  set page(
    paper: paper, margin: (x: 0.95in, top: 0.85in, bottom: 0.8in),
    footer: context text(size: 8pt, fill: luma(95))[#about.slice(0, calc.min(2, about.len())).join(" · ") #h(1fr) #counter(page).display()],
  )
  set text(size: 10pt, lang: "en")
  set par(leading: 0.62em)
  show heading.where(level: 1): set text(size: 22pt)
  show heading.where(level: 2): set text(size: 13pt)
  show heading.where(level: 2): set block(above: 20pt, below: 11pt)

  config.update((pace: pace, limit: limit, notes: notes, questions: questions, accent: accent))
  heading(level: 1, if name != none { name } else [Interview stories])
  if about.len() > 0 { block(above: 9pt, text(fill: luma(60), about.join(" · "))) }
  overview(accent, questions)
  if ask.len() > 0 {
    heading(level: 2)[Your questions for them]
    enum(..ask.map(q => [#q]), spacing: 7pt)
  }
  pagebreak(weak: true)
  body
  cards(accent)
}

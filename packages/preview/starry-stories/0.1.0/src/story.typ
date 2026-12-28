#import "count.typ": clock, plain, speaking-seconds, words

#let config = state("starry-stories-config", (pace: 140, limit: 120, notes: true, questions: (:), accent: rgb("#3346c4")))
#let stories = state("starry-stories-list", ())

#let letters = ("situation", "task", "action", "result")
#let tints = (72%, 48%, 0%, 24%)

#let anchor(n) = label("starry-story-" + str(n))

// A digit, a number word, or a word that says that the result lasted.
#let countable = regex("(?i)\p{N}|\b(two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|fifteen|twenty|thirty|forty|fifty|dozen|hundreds?|thousands?|millions?|half|third|quarter|twice|zero|none|never|still|since|today)\b")

// What a listener would tell you after the first try. Each line is a rule of thumb, no law.
#let remarks(parts, times, limit) = {
  let total = times.sum()
  let out = ()
  if total > limit { out.push([Too long by #clock(total - limit). Cut the situation first.]) }
  if total < 40 { out.push([Very short. One more step of what you did makes it real.]) }
  if times.at(0) > total * 0.35 { out.push([The situation takes #calc.round(times.at(0) / total * 100)% of the time. Two sentences are enough.]) }
  if times.at(2) < total * 0.35 { out.push([The action is only #calc.round(times.at(2) / total * 100)% of the time. It is the part they hire.]) }
  if plain(parts.at(3)).match(countable) == none {
    out.push([Nothing in the result can be counted. What changed, or what is still there today?])
  }
  let said = words(parts.at(2) + parts.at(3)).map(lower)
  let we = said.filter(w => w in ("we", "our", "us", "we've", "we'd")).len()
  let i = said.filter(w => w in ("i", "my", "me", "i'd", "i've", "i'm")).len()
  if we > i { out.push([“We” #we times, “I” #i #if i == 1 [time] else [times]. They can't hire your team.]) }
  out
}

#let bar(times, accent) = {
  let total = times.sum()
  grid(
    columns: times.map(t => calc.max(t / total, 0.06) * 1fr),
    column-gutter: 1.5pt,
    ..times.enumerate().map(((n, t)) => rect(
      width: 100%, height: 13pt, inset: 0pt, stroke: none, fill: accent.lighten(tints.at(n)),
      align(center + horizon, text(size: 7.5pt, weight: "bold", fill: if n < 2 { luma(20) } else { white }, upper(letters.at(n).first()))),
    ))
  )
}

#let story(title, situation: [], task: [], action: [], result: [], fits: (), cue: ()) = {
  let parts = (situation, task, action, result)
  context {
    let c = config.get()
    let n = stories.get().len() + 1
    let times = parts.map(p => speaking-seconds(p, pace: c.pace))
    let total = times.sum()
    for key in fits {
      assert(key in c.questions, message: "starry-stories: no question has the key \"" + key + "\". The keys are: " + c.questions.keys().join(", "))
    }
    assert(total > 0, message: "starry-stories: the story \"" + plain([#title]) + "\" has no words yet")
    block(breakable: false, above: 22pt, below: 9pt, width: 100%, {
      grid(
        columns: (1fr, auto), column-gutter: 12pt, align: (left + bottom, right + bottom),
        [#heading(level: 2, [#text(fill: c.accent)[#n]#h(8pt)#title]) #anchor(n)],
        text(size: 15pt, weight: "bold", number-width: "tabular", fill: if total > c.limit { rgb("#b3261e") } else { luma(20) }, clock(total)),
      )
      v(-4pt)
      bar(times, c.accent)
    })
    grid(
      columns: (54pt, 1fr), column-gutter: 10pt, row-gutter: 8pt,
      ..parts.enumerate().map(((k, p)) => (
        {
          text(weight: "bold", fill: c.accent)[#upper(letters.at(k).first())#letters.at(k).slice(1)]
          linebreak()
          text(size: 8pt, fill: luma(95), number-width: "tabular", clock(times.at(k)))
        },
        p,
      )).flatten(),
    )
    block(above: 10pt, breakable: false, width: 100%, {
      set text(size: 0.87em)
      if fits.len() > 0 { block(below: 6.5pt, text(fill: luma(60))[*Fits:* #fits.map(k => c.questions.at(k)).join(" ")]) }
      if c.notes {
        for line in remarks(parts, times, c.limit) { block(above: 6.5pt, below: 0pt, text(fill: rgb("#8a4b00"))[#sym.arrow.r.filled #line]) }
      }
    })
    stories.update(all => all + ((title: title, seconds: total, fits: fits, cue: cue, parts: parts),))
  }
}

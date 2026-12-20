// Read the official 2026 questionnaire as data. No TeX commands are executed.
#let answer(value) = {
  let colors = (Yes: blue, No: orange, "N/A": gray, TODO: red)
  assert(value in colors, message: "Use Yes, No or N/A for each checklist item.")
  text(fill: colors.at(value), "[#]".replace("#", value))
}

#let prose(s) = {
  let s = s.replace("\\answerNo,", "\\answerNo{},").replace("\\slash ", "/").replace("\\%", "%")
  let macro = regex("\\\\(answerYes|answerNo|answerNA|url|emph)\\{([^}]*)\\}")
  let pos = 0
  for m in s.matches(macro) {
    s.slice(pos, m.start)
    let (cmd, arg) = m.captures
    if cmd == "url" {
      link(if arg.starts-with("https://") { arg } else { "https://" + arg }, arg)
    } else if cmd == "emph" {
      emph(arg)
    } else {
      answer((answerYes: "Yes", answerNo: "No", answerNA: "N/A").at(cmd))
    }
    pos = m.end
  }
  s.slice(pos)
}

#let checklist(source, answers: ()) = {
  let parts = source.split("%%% END INSTRUCTIONS %%%").last().split("\\item {\\bf ").slice(1)
  assert(parts.len() == 16, message: "Expected the 16-item NeurIPS 2026 checklist.tex.")
  assert(answers.len() <= parts.len(), message: "Too many answers.")
  pagebreak(weak: true)
  heading(numbering: none)[NeurIPS Paper Checklist]
  set par(spacing: 6pt)
  set list(spacing: 4pt, body-indent: 6pt)
  // Normalize empty-label fields so a spaced \item [] is never a guideline bullet.
  let field = regex("^\\\\item\\s*\\[\\s*\\]\\s*")
  for (i, section) in parts.enumerate() {
    let lines = section.split("\n").map(line => line.trim().replace(field, "\\item[] "))
    let question = lines.find(line => line.starts-with("\\item[] Question:"))
    assert(question != none, message: "Missing checklist question.")
    let (choice, reason) = answers.at(i, default: ("TODO", text(fill: red)[TODO]))
    let items = ()
    let sub = ()
    let nested = false
    for line in lines {
      if line == "\\begin{enumerate}" { nested = true }
      if line == "\\end{enumerate}" and nested {
        nested = false
        items.push(items.pop() + enum(numbering: "(a)", ..sub))
      }
      if line.starts-with("\\item ") {
        let item = prose(line.slice(6))
        if nested { sub.push(item) } else { items.push(item) }
      }
    }
    block(above: 10pt, below: 5pt, sticky: true)[*#(i + 1). #lines.first().trim("}")*]
    pad(left: 14pt, {
      [#prose(question.slice(8))]
      parbreak()
      [Answer: #answer(choice)]
      parbreak()
      [Justification: #reason]
      parbreak()
      [Guidelines:]
      list(..items)
    })
  }
}

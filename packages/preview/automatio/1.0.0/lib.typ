/// Facts and tables from the web in a Typst document.
///
/// A document cannot use the network. So the functions below leave their questions in the document, the script
/// `automatio.py` finds them with `typst query`, asks them and writes the answers to a JSON file, and the document reads
/// that file:
///
/// ```typ
/// #import "@preview/automatio:1.0.0": automatio
/// #let (ask, ask-table, ask-rows) = automatio(json("automatio.json"))
/// ```
///
/// - answers (array): The content of the file that the script writes. It starts as `[]`.
/// - source (bool, function): The default for the parameter of the same name.
/// -> dictionary
#let automatio(answers, source: false) = {
  assert(
    type(answers) == array and answers.all(a => type(a) == dictionary and "question" in a),
    message: "automatio expects the content of the file with the answers, for example automatio(json(\"automatio.json\"))",
  )

  // The question for the script, and the answer, or none.
  let find(question, columns) = {
    assert(type(question) == str and question.trim() != "", message: "the question must be a string")
    if columns != none {
      assert(
        type(columns) == array and columns.len() > 0 and columns.all(c => type(c) == str),
        message: "the columns must be an array of strings, one column is (\"name\",)",
      )
    }
    (
      [#metadata((question: question, columns: columns))<automatio-question>],
      answers.find(a => a.question == question and a.at("columns", default: none) == columns),
    )
  }

  let open = text(fill: red, weight: "bold")[??]

  let note(answer, source) = {
    if source == true {
      if answer.sources.len() > 0 { footnote[#answer.sources.map(link).join[, ], #answer.asked] }
    } else if type(source) == function {
      source(answer.sources, answer.asked)
    }
  }

  let default-source = source

  /// A fact as text.
  ///
  /// - question (str): The question, in any language.
  /// - source (bool, function): `true` puts the addresses and the day of the answer in a footnote. A function gets
  ///   both, an array and a string, and returns what follows the answer.
  /// -> content
  let ask(question, source: default-source) = {
    let (marker, answer) = find(question, none)
    marker
    if answer == none { open } else {
      answer.answer
      note(answer, source)
    }
  }

  /// Rows to draw or to calculate with.
  ///
  /// - columns (array): The names of the columns, with units where they matter.
  /// - question (str): What the rows are.
  /// - body (function): Gets the array of rows and returns content. Each row is an array with numbers, strings, and
  ///   `none` for a value that was not found.
  /// - source (bool, function): As for `ask`.
  /// -> content
  let ask-rows(columns, question, body, source: default-source) = {
    let (marker, answer) = find(question, columns)
    marker
    if answer == none { open } else {
      body(answer.rows)
      note(answer, source)
    }
  }

  /// A table. Columns with numbers only are aligned to the right.
  ///
  /// - columns (array): The names of the columns, with units where they matter.
  /// - question (str): What the rows are.
  /// - missing (content): What stands for a value that was not found.
  /// - source (bool, function): As for `ask`.
  /// - ..options (arguments): Anything that `table` takes, for example `stroke`.
  /// -> content
  let ask-table(columns, question, missing: [–], source: default-source, ..options) = {
    let (marker, answer) = find(question, columns)
    marker
    if answer == none { open } else {
      let rows = answer.rows
      let is-number(cell) = type(cell) in (int, float)
      let sides = range(columns.len()).map(c => {
        if rows.all(row => row.at(c) == none or is-number(row.at(c))) { right } else { left }
      })
      let show-cell(cell) = if cell == none { missing } else { str(cell) }
      let args = (columns: columns.len(), align: sides) + options.named()
      let last = columns.len() - 1
      table(
        ..args,
        ..options.pos(),
        // The mark of a footnote stands at the last name, since it would get a line of its own below the table.
        table.header(..columns.enumerate().map(((i, name)) => strong(name) + if i == last { note(answer, source) })),
        ..rows.flatten().map(show-cell),
      )
    }
  }

  (ask: ask, ask-table: ask-table, ask-rows: ask-rows)
}

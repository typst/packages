#import "@preview/dh-sheets:0.1.1": *

#show: dh-sheets.with(
  paper-size: "us-letter",
  language: "EN",
  exam-name: "DH Sheets",
  exam-subtitle: "Documentation / Example",
  date: [Last Updated: 24 Dec 2026],
  page-bottom-label: [DH Sheets - Documentation],
  good-luck: [Enjoy!#v(3em)],
  end-of-exam: [End of documentation.],
  upper-left-label: HEADERS,
  instructions: [DH Sheets is a Typst library to enable making efficient and stylish exams, assignments, and answer sheets. This document is a guide to all its features and how to use them, in both code and visual form.
  
  This aims to be a complete, exhaustive documentation of all features provided in DH Sheets.
  
  All examples presented here are contained in the final document export, so there is no strict need to look at the source .typ file for this.],
)

#header[Short Overview]
DH Sheets is a Typst library that aims to allow the easy creation of exams, assignments, answer sheets, and other similar documents. It provides a variety of functions and mechanisms that lend themselves to creating documents with questions and points.

In this documentation, any code will be in placed in `monospace`. Any examples will have their product on the line after, all in a box.

#header[Questions and Answers]

DH Sheets provides two ways of inserting questions: implicitly and explicitly. Each, naturally, come with their individual advantages and disadvantages.

#subheader[Implicit Questions]

This style of questions is similar to how the #link("https://ctan.org/pkg/exam", [LaTeX exam class]) works. A question is numbered and inserted with the ```typst #q(pts)``` function, in which `pts` is the integer point value of the question.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #q(5)```
#q(5)
]

You, the test-writer, must provide the question text thereafter.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #q(4) What color is the sky?```
#q(4) What color is the sky?
]

Question numbers are kept track of automatically, as well as point values. The total number of points in the exam is displayed on the cover page by default.

If the point value is excluded or a value of zero is passed, the point counter is hidden.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #q() What color is the sky?```
#q() What color is the sky?
]

Optionally, a string or content may be passed in for `pts`. This gives complete control over what is placed within the parentheses, but _will not count any points in the internal counters_.

This option for custom points displays applies for all question and display functions in DH Sheets that accept a point value.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #q("1000 points") What color is the sky?
// The automatic displays will not log these points
// Look at the top right of the page for confirmation, it's not counted```
#q("1000 points") What color is the sky?
]

Optionally, the ```typst #points()``` command may be used to log points to the internal system, but without any display on the page. It takes a single integer argument, the number of points to log.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #points(10)
// The automatic displays _will_ log these points
// Look at the top right of the page, they have been counted
// There is no display created```
#points(10)
]

#subheader[Spaces and Boxes for Answers]

If you wish to provide space for answers, this may be done in two ways. First, you may add a simple vertical spacer using the ```typst #v()``` command.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #q(4) What color is the sky?
#v(5em)```
#q(4) What color is the sky?
#v(5em)
]

Second, you may provide an explicit box for answers using the provided ```typst #answerbox(height)``` command. It takes one argument, the height of the created answer box. These answer boxes do not show in a solutions document.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #q(4) What color is the sky?
#answerbox(5em)```
#q(4) What color is the sky?
#answerbox(5em)
]

#subheader[Solutions]

Solutions may be provided using the ```typst #solution()``` command. It takes one argument, the content to be displayed.

// Show all solutions in-file
#context {should-show-solutions.update(true)}

It creates a box containing solution information, and is only shown if the ```typst #show-solutions()``` command is called at the top of the Typst file. Should the command not be called, solution information is not inserted into the final document.

// Internal note: some code samples do not exactly match the code used to render them, because I don't want to have to deal with managing the state of should-show-solutions
#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #show-solutions()
#q(4) What color is the sky?
#solution[Blue]```
#q(4) What color is the sky?
#solution[Blue]
]

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #q(4) What color is the sky?
#solution[Blue]```
#q(4) What color is the sky?
]

#subheader[Question Subparts]
Some questions have subparts, maybe subsubparts, and some might even have subsubsubparts or beyond. To list questions as subparts, the ```typst #parts()``` command is used. A simple example best demonstrates its usage and syntax.

#context {should-indent-subparts.update(true)}
#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #q(3) Identify one rock or mineral.
#parts[
  #q(3) Give its chemical composition.
  #q(5) Give one process by which it may form.
]```
#q(3) Identify one rock or mineral.
#parts[
  #q(3) Give its chemical composition.
  #q(5) Give one process by which it may form.
]
]

Subparts are indented by default to show question hierarchy. This indentation may be disabled by calling ```typst #no-subpart-indents()``` at the top of the file.

#context {should-indent-subparts.update(false)}
#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #no-subpart-indents()
#q(3) Identify one rock or mineral.
#parts[
  #q(3) Give its chemical composition.
  #q(5) Give one process by which it may form.
]```
#q(3) Identify one rock or mineral.
#parts[
  #q(3) Give its chemical composition.
  #q(5) Give one process by which it may form.
]
]
#context {should-indent-subparts.update(true)}

It is important to note that, by default, the subparts are _not_ counted as a new question. There is one question outside the ```typst #parts()``` command, and then subparts within. If you don't need a preliminary part, and only need subparts pass ```typst false``` as an optional argument. Without this argument, question numbers will not be counted correctly.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #parts(false)[
  #q(3) Identify one rock.
  #q(3) Identify one mineral.
]```
#parts(false)[
  #q(3) Identify one rock.
  #q(3) Identify one mineral.
]
]

Should a question require subsubparts or beyond, embed another ```typst #parts()``` command in the first, passing `false` as needed. Question numbers and letters are counted and accounted for automatically, including for subparts. In this example, a custom point display is used to show the total point for the entire question, including subparts.

There is no code-enforced limit to the possible depth of question subparts. It just becomes impractical.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #q("15 pts") Consider the mineral Quartzite.
#parts[
  #q(3) Identify the Mohs hardness of Quartzite.
  #q(3) Identify one rock that contains Quartzite.
  #q(3) Write the chemical formula of Quartzite.
  #parts[
    #q(2) Sketch the lattice formed by Quartzite.
    #q(2) Would you expect Quartzite to react with HCl?
  ]
  #q(2) Indentify one mineral with a similar cleavage to Quartzite.
]```
#q("15 pts") Consider the mineral Quartzite.
#parts[
  #q(3) Identify the Mohs hardness of Quartzite.
  #q(3) Identify one rock that contains Quartzite.
  #q(3) Write the chemical formula of Quartzite.
  #parts[
    #q(2) Sketch the lattice formed by Quartzite.
    #q(2) Would you expect Quartzite to react with HCl?
  ]
  #q(2) Indentify one mineral with a similar cleavage to Quartzite.
]
]

Subparts work on all question functions, not merely ```typst #q()```.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #mcq(4,3)
#parts[
  #mcq(4,3)
  #parts[
    #mcq(4,3)
    #mcq(4,3)
  ]
  #mcq(4,3)
]```
#mcq(4,3)
#parts[
  #mcq(4,3)
  #parts[
    #mcq(4,3)
    #mcq(4,3)
  ]
  #mcq(4,3)
]
#v(0.6em)
]

#subheader[Explicit Questions]

The ```typst #q()``` function may define many types of questions. There are also a number of other helper functions that each define a specific type of question, with much more ease.

These explicit question functions are better integrated into the document system, but may have fewer options and very slightly less freedom than implicit questions. (I try my best to have such not be the case, however, and think I've done a pretty good job of such.)

In my personal opinion, I recommend using these explicit question functions whenever possible.

#subheader[Open-Ended Questions]

Open-ended questions may be inserted using the ```typst #openended()``` function.
```typst
#openended(
  height,                  // Height of the answer box
  pts,                     // Point value
  label: [],               // Question text
  solution: [],            // Solution information
  oneline: false,          // Whether the answer should be one line
  oneline-box-width: 1fr,  // Width of the oneline box
  show-box: true           // Whether to show the box for work
)
```

The `height` and `pts` arguments must be provided, and all others are optional. By Typst function rules, all optional arguments must be provided by name (not my rule and I don't like it). An extremely basic example:

// Now that we get into question functions, I want to hide solutions, obviously.
#context {should-show-solutions.update(false)}

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #openended(
  3em,
  5
)```
#openended(
  3em,
  5
)
]

The `label` argument provides the question text. It is of type content.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #openended(
  3em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$.]
)```
#openended(
  3em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$.]
)
]

Similarly, the `solution` field provides solution information, should it be shown.

#context {should-show-solutions.update(true)}
#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #show-solutions()
#openended(
  3em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$.],
  solution: [$2cos(2x)$]
)```
#openended(
  3em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$.],
  solution: [$2cos(2x)$]
)
]
#context {should-show-solutions.update(false)}

The `oneline` argument allows for answer boxes that are on the same line as the question text. It is intended for very brief phrasal answers. The answer box height is automatically set to be appropriate when `oneline` is `true`.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #openended(
  3em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$.],
  oneline: true
)```
#openended(
  3em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$.],
  oneline: true
)
]

Should the question text be too long, it will be split into new lines, with the question text and answer box splitting the space.

_Due to limitations in the Typst setting system, the height of the answer box will need to be adjusted manually. I'm sorry, I wish it didn't have to be this way._

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #openended(
  3.6em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$.],
  oneline: true
)```
#openended(
  3.6em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$ at $x=pi$, then triple the result, square it, subtract one, and take the tangent of it.],
  oneline: true
)
]

By default, the question text and answer box in a `oneline` equally share the space. The width of the answer box may be specified using the `oneline-box-width` command, which is by default ```typst 1fr```. (The question text always has width `1fr`.)

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #openended(
  3em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$.],
  oneline: true,
  oneline-box-width: 15em
)```
#openended(
  3em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$ at $x=pi$, then triple the result, square it, subtract one, and take the tangent of it.],
  oneline: true,
  oneline-box-width: 15.2em
)
]

No matter the other options, the answer box may be hidden (keeping the space there) by passing `false` to the `show-box` argument.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #openended(
  3em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$.],
  show-box: false
)```
#openended(
  3em,
  5,
  label: [Calculate $"d"/("d"x) sin(2x)$.],
  show-box: false
)
]

#subheader[Multiple-Choice Questions]

The ```typst #mcq()``` command creates multiple-choice questions (MCQs).
```typst
#let mcq(
  options,                 // The multiple options
  pts,                     // Point value
  label: []                // Question text
  solution: 0,             // Solution
  oneline: true            // Whether the question is on a single line
)
```

A very simple MCQ may be inserted with, for example, ```typst #mcq(4,3)```. In this case, there are four options, and it is worth three points.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #mcq(4,3)```
#mcq(4,3)
#v(0.8em) // This #v() merely for beauty. In actual documents it wouldn't be needed.
]

The `options` argument takes several types. If an integer is passed in, the MCQ will have that many letter options. For example, if `4` is passed in, the four options will be `A`, `B`, `C`, and `D`.

An array of strings or contents may also be passed in, in lieu of an integer. In this case, the MCQ options are the items of the array, in order. The answers will be spaced accordingly, wrapping onto a new line as needed. Answers across lines may not be perfectly aligned if they are too long.

No matter the case, there is a hard maximum of 26 options to any one MCQ. If you consider creating a question with that many options, I daresay that is bad question design and you should simply not. (More than even eight options is bad enough.)

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #mcq(
  ("Red", "Green", "Blue", "Magenta"),
  3
)```
#mcq(
  ("Red", "Green", "Blue", "Magenta"),
  3
)
#v(0.8em) // This #v() merely for beauty. In actual documents it wouldn't be needed.
]

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #mcq(
  ("Red", "Orange", "Yellow", "Green", "Blue", "Violet",
      "Purple", "Indigo", "Black", "White", "Maroon", "Mauve"),
  3
)```
#mcq(
  ("Red", "Orange", "Yellow", "Green", "Blue", "Violet", "Purple", "Indigo", "Black", "White", "Maroon", "Mauve"),
  3
)
#v(0.8em) // This #v() merely for beauty. In actual documents it wouldn't be needed.
]

Question text is provided using the `label` argument. If question text is provided, the answers are split onto the next line.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #mcq(
  ("Red", "Green", "Blue", "Magenta"),
  3,
  label: [What color is the ocean?]
)```
#mcq(
  ("Red", "Green", "Blue", "Magenta"),
  3,
  label: [What color is the ocean?]
)
]

Solutions may be provided to MCQs as an integer (one-indexed), representing the index of the correct answer. (The default of zero means no correct answer is displayed.)

For ease of use, every letter is defined as a variable representing that solution. So, you could pass `1` to `solution` to specify that the first answer is correct, or you could pass `A`.

#context {should-show-solutions.update(true)}
#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #show-solutions()
#mcq(
  ("Red", "Green", "Blue", "Magenta"),
  3,
  label: [What color is the ocean?],
  solution: C
)```
#mcq(
  ("Red", "Green", "Blue", "Magenta"),
  3,
  label: [What color is the ocean?],
  solution: C
)
]

You may also pass a string, and the matching option will be correct. (If an array of contents is used to specify the option set, then a string may not be used to specify the solution.)

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #show-solutions()
#mcq(
  ("Red", "Green", "Blue", "Magenta"),
  3,
  label: [What color is the ocean?],
  solution: "Blue"
)```
#mcq(
  ("Red", "Green", "Blue", "Magenta"),
  3,
  label: [What color is the ocean?],
  solution: "Blue"
)
]
#context {should-show-solutions.update(false)}

By default, all options are aligned horizontally in the same line (breaks notwithstanding). If you pass `false` to `oneline`, each option will be put on its own line.

In a two-column document, `oneline` is always `false` and may not be changed. The margins are way too small for them to look good.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #mcq(
  ("Red", "Green", "Blue", "Magenta"),
  3,
  label: [What color is the ocean?],
  oneline: false
)```
#mcq(
  ("Red", "Green", "Blue", "Magenta"),
  3,
  label: [What color is the ocean?],
  oneline: false
)
]

You may also call ```typst #mcq-always-multiline()``` at the top of the document to make MCQ answers split over multiple lines by default.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #mcq-always-multiline()
#mcq(4,3)```
#mcq(4,3, oneline: false)
]

#subheader[Factory Multiple Choice]
If you are making an answer sheet with many, many identical MCQs, there is a utility function to help you, ```typst #mcqs()```. This function creates many simple multiple choice questions with no question text.
```typst
#let mcqs(
  options,                 // The multiple options
  pts,                     // Point value
  solution,                // Solutions
)
```

All three arguments are required. `options` is the same argument as ```typst #mcq()``` and takes all the same formats and types. `pts` is the same as all before as well.

The `solution` argument takes an array of solutions. For each item in the array, an MCQ will be generated with that as the answer.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #mcqs(
  4,
  3,
  (A,B,C,D,A,B,C,D,A)
)```
#mcqs(
  4,
  3,
  (A,B,C,D,A,B,C,D,A)
)
#v(0.8em) // This #v() merely for beauty. In actual documents it wouldn't be needed.
]

And, as a demonstration, with solution shown.

#context {should-show-solutions.update(true)}
#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #show-solutions()
#mcqs(
  4,
  3,
  (A,B,C,D,A,B,C,D,A)
)```
#mcqs(
  4,
  3,
  (A,B,C,D,A,B,C,D,A)
)
#v(0.8em) // This #v() merely for beauty. In actual documents it wouldn't be needed.
]
#context {should-show-solutions.update(false)}

#subheader[Text-Only Question]

The final, smallest explicit function is ```typst #textonly()```.

```typst
#let textonly(
  label,                   // Question text
  pts,                     // Point value
  solution: [],            // Solution information
)
```

This is the simplest function. All arguments behave identically to how has been described for the functions above.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #textonly(
  [Write the formula for the moment of inertia.],
  4,
  solution: [$ I = integral_V r^2 "d"m $]
)```
#textonly(
  [Write the formula for the moment of inertia.],
  4,
  solution: [$ I = integral_V r^2 "d"m $]
)
]

#context {should-show-solutions.update(true)}
#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #show-solutions()
#textonly(
  [Write the formula for the moment of inertia.],
  4,
  solution: [$ I = integral_V r^2 "d"m $]
)```
#textonly(
  [Write the formula for the moment of inertia.],
  4,
  solution: [$ I = integral_V r^2 "d"m $]
)
]

#header[Headers and Subheaders]
The ```typst #header()``` function may be used to insert headers into the document to provide layout and organization.

```typst
#let header(
  label,                               // Header text
  show-total-points: true,             // Should show point count for section
  reset-question-numbers: true         // Should questions numbers restart
)
```

The `label` is of type content and is the name of the header.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #header[Chemical Equilibrium]```
#header[Chemical Equilibrium]
]

By default, the header displays the number of points in the section. This may be disabled by passing `false` to `show-total-points`.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #header([Chemical Equilibrium], show-total-points: false)```
#header([Chemical Equilibrium], show-total-points: false)
]

Additionally, the question number resets by default when a new header is created. Any questions inserted now will start back at number 1:
#mcq(4,3)
#v(0.7em)
This resetting may be disabled by passing `false` to `reset-question-numbers`.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #mcq(4,3)
#header([Chemical Equilibrium], reset-question-numbers: false)
#mcq(4,3)```
#mcq(4,3)
#header([Chemical Equilibrium], reset-question-numbers: false)
#mcq(4,3)
#v(0.7em)
]

There are also subheaders, accessed through the ```typst #subheader()``` function. Subheaders do not show point totals and do not reset question numbers. It takes one argument, the subheader title as content.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #subheader[Solubility Equlibrium]```
#subheader[Solubility Equlibrium]
]

#header[`dh-sheets` Configuration]
There are many options available to configure the front page and other document-wide properties. There are also several preset configurations for more common uses of the library.

```typst
#dh-sheets(
	paper-size: "us-letter",
	fonts: none,
	language: "EN",
	exam-name: none,
	header-text-size: 25pt,
	page-bottom-label: none,
	exam-subtitle: none,
	date: none,
	good-luck: none,
	end-of-exam: none,
	upper-left-label: none,
	show-total-points: true,
	show-per-page-points: true,
	per-page-point-label: [Scorers only],
	question-formats: ("1", "a", "(i)"),
	problem-prefix: "",
	page-count-label: "Pg. 1 of 1",
	instructions: none,
	student-fields: none,
	two-columns: false,
	separate-first-page: true,
	show-bottom-line: true
)
```

#subheader[`paper-size` (default: ```typst "us-letter"```)]
The size of the paper to use. Follows the #link("https://typst.app/docs/reference/layout/page/#parameters-paper", [Typst defaults]).

#subheader[`fonts` (default: `"libertinus serif"`)]
The default font to use across the document. The Libertinus Serif is the default typst font.

#subheader[`language` (default: `"EN"`)]
The document language. Is only set in metadata.

#subheader[`header-text-size` (default: `25pt`)]
The size of the title text displayed on the first page. The labels provided in `exam-name` and `exam-subtitle` are displayed at the given size. The date provided in `date` is displayed at 60\% the size, and the total points count is displayed at 75\% the size.

#subheader[`page-bottom-label` (default: `none`)]
Any text to display at the bottom of each page, surrounded in diamonds (#sym.diamond.filled). In this document, the `page-bottom-label` is `"DH Sheets - Documentation"`.

#subheader[`exam-subtitle` (default: `none`)]
A line of text to be displayed on the front page under the main document name. At the start of this document, `exam-subtitle` is `"Documentation / Example"`. It is displayed at the size given in `header-text-size`.

#subheader[`date` (default: `none`)]
The date of which the exam or assignment takes place. It is displayed on the front page and in the bottom-left corner of each page thereafter. In this document, `date` is `"Last Updated: 24 Dec 2026"`.

#subheader[`good-luck` (default: `none`)]
A line of text to be displayed under the instructions on the first page, intended to be used to say something similar to "Good luck!" On the first page of this document, the `good-luck` was set as `"Enjoy!"`.

#subheader[`end-of-exam` (default: `none`)]
A line of text to be displayed at the end of the document, after all the questions and content. It is intended to say something along the lines of "End of exam." At the end of this document, the `end-of-exam` is `"End of documentation."`

#subheader[`upper-left-label` (default: `none`)]
Content to be displayed at the top-left corner of each page after the first. There is not one intended use-case for this one, really. If content is passed, it will be uniformly displayed on every non-title page.

You may also pass `HEADERS` into the function, in which case the most recent header will be displayed instead. This is what this document does.

#subheader[`show-total-points` (default: `true`)]
With this true, the title page will contain a figure of the total number of points in the entire document. In the first page of this document, it displays as "#context total-points.final().at(0) points total".

#subheader[`show-per-page-points` (default: `true`)]
Determines whether there should be a box in the top-right corner showing how many points there are on the current page. It is intended to be used to ease in grading. This document uses the default settings for these per-page score boxes, which have been on every page after the first.

The point count is hidden if a page contains no questions (like this one).

#subheader[`per-page-point-label` (default: `"Scorers only"`)]
The label above the per-page point tally. This document uses the default.

#subheader[`question-formats` (default: `("1", "a", "(i)")`)]
This details how to number questions and subquestions. For each subpart level further down, the next format is used. If a question goes more levels down than items in the provided array, it loops back and forces parentheses.

In this example, notice how the styles loop back around in sublevel 3 to use `(1)`, and how parentheses are forced onto it.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst #q(2) Main question
#parts[
  #q(2) Subpart level 1, question 1
  #q(2) Subpart level 1, question 2
  #parts[
    #q(2) Subpart level 2, question 1
    #q(2) Subpart level 2, question 2
    #parts[
      #q(2) Subpart level 3, question 1
      #q(2) Subpart level 3, question 2
      #parts[
        #q(2) Subpart level 4, question 1
        #q(2) Subpart level 4, question 2
        #parts[
          #q(2) Subpart level 5, question 1
          #q(2) Subpart level 5, question 2
        ]
      ]
    ]
  ]
]```
#q(2) Main question
#parts[
  #q(2) Subpart level 1, question 1
  #q(2) Subpart level 1, question 2
  #parts[
    #q(2) Subpart level 2, question 1
    #q(2) Subpart level 2, question 2
    #parts[
      #q(2) Subpart level 3, question 1
      #q(2) Subpart level 3, question 2
      #parts[
        #q(2) Subpart level 4, question 1
        #q(2) Subpart level 4, question 2
        #parts[
          #q(2) Subpart level 5, question 1
          #q(2) Subpart level 5, question 2
        ]
      ]
    ]
  ]
]
]

All labels are used to display Typst counters, so all configuration there is available for use in question numbers. See the #link("https://typst.app/docs/reference/model/numbering/", [Typst documentation for numbering]) for more details.

There is no practical or code-enforced limit to the depth of labels.

#subheader[`problem-prefix` (default: `none`)]
A string or content to be displayed in front of every question number. For example, if you would like every question to be displayed as `"P1"` or `"P25a"`, you would pass `"P"` to `problem-prefix`.

#subheader[`page-count-label` (default" `"Pg. 1 of 1"`)]
The style to list the current page in the bottom-right corner of every page. To disable page numberings, pass an empty string. The page count is formatted as Typst formats page numbers. See the #link("https://typst.app/docs/reference/model/numbering/", [Typst documentation for numbering]) for more details.

#subheader[`instructions` (default: `none`)]
Some body-text-sized text to be displayed on the cover page, intended to be used for instructions to an assignment or exam. It has horizontal bars above and below it. On this document's first page, the instructions are the `"DH Sheets is a ... file for this.` sentences.

#subheader[`student-fields` (default: `none`)]
Content displayed below the title and subtitle, intended to be for fields of student info. For example, a line for the student to write their name could go here.

The ```typst #hline()``` function is provided as a utility to create lines. It takes one optional argument, the width of the line; if none is specified, it will be of length `1fr`.

Some manual adjustments with ```typst #h()``` may be necessary. A handful of examples are provided to illustrate usage.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst *Name* #hline()```

*Name* #hline()
]

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst *Name* #hline() #h(0.5em) *Date* #hline(0.2fr)```

*Name* #hline() #h(0.5em) *Date* #hline(0.3fr)
]

And a slightly more complex example.

#block(width: 7in, inset: 8pt, stroke: black + 0.5pt)[
```typst *Name* #hline() #h(0.4em) *Date* #hline(0.3fr)
#v(0.5em)
*Student ID* #hline(1fr)#h(2fr)
#v(0.5em)
*Honor Code*: Please sign your name below to affirm the following before taking this exam.

#align(center)[_On my honor as a student, I have neither given nor received aid on this examination._]

#v(1.5em)
#h(3em)#hline()#h(0.5fr) \
#v(-0.85em)#h(3.4em)#text(size: 10pt, [_Sign here_])```

*Name* #hline() #h(0.4em) *Date* #hline(0.3fr)
#v(0.5em)
*Student ID* #hline(1fr)#h(2fr)
#v(0.5em)
*Honor Code*: Please sign your name below to affirm the following before taking this exam.

#align(center)[_On my honor as a student, I have neither given nor received aid on this examination._]

#v(1.5em)
#h(3em)#hline()#h(0.5fr) \
#v(-0.85em)#h(3.4em)#text(size: 10pt, [_Sign here_])
]

For these examples, you would pass the content into `student-fields` to have it on the cover page.

#subheader[`two-columns` (default: `false`)]
Determines whether the document after the cover page should be formatted in two columns. All content, including headers, is put into headers.

In a two-column document, there are a few formatting options forced.
- All MCQs are on multiple lines.
- Subquestions will not indent.
- Open-ended questions will not be on one line and will ignore the `oneline` argument.

#subheader[`separate-first-page` (default: `true`)]
Determines whether to place the document and exam information on a page of its own. If `false`, there may be some extra formatting required to make everything fit and look well. See the ```typst #dh-assignment()``` preset for an example of how one might do this.

#subheader[`show-bottom-line` (default: `true`)]
Determines whether to show the horizontal line above the footer.

#subheader[Labelled Cover Page Example]
The next page is a sample cover page, with each piece of text labelling the argument that defines it.

#dh-sheets(
  exam-name: `exam-name`,
  page-bottom-label: `page-bottom-label`,
  exam-subtitle: `exam-subtitle`,
  date: `date`,
  good-luck: `good-luck`,
  per-page-point-label: `per-page-point-label`,
  instructions: `instructions`,
  student-fields: `student-fields`
)[]

#header([Preset Configurations], show-total-points: false)

The ```typst #dh-sheets()``` command provides empty or null defaults for essentially all parameters. To make it so that you do not need to specify many configuration variables every time, there are two helper commands that provide defaults targeted towards specific use cases of the `dh-sheets` library.

The presets do not decrease configurability; they only provide defaults that may be more apt to specific uses.

To use the presets, substitute them in for ```typst #dh-sheets()``` at the top of your document. No other changes are necessary.

#subheader[```typst #dh-exam()```]
The ```typst #dh-exam()``` command provides defaults that may be commonly used when creating exams or answer sheets. For example, it enables point counts and adds a good luck and end of exam message.

#subheader[```typst #dh-assignment()```]
The ```typst #dh-assignment()``` command creates a minimal document. The document info is not on its own page, and is in a smaller type. Per-page point counts are disabled and the footer is hidden. In essence, all non-necessary components are hidden.

#header([Information and Contact], show-total-points: false)

#subheader[License]
This library is licensed under the #link("https://www.gnu.org/licenses/gpl-3.0.en.html", [GPLv3]) license. This documentation and other examples provided by me are also licensed under GPLv3.

#subheader[Credits]
This library is inspired by the #link("https://ctan.org/pkg/exam", [incredible LaTeX exam class]) by Philip S. Hirschhorn, #link("https://ctan.org/license/lppl1.3",[LPPL 1.3]). The code for DH Sheets was originally based on the #link("https://typst.app/universe/package/examify", [Examify]) library by #link("https://tarunjana.in/", [Tarun Kumar Jana]), MIT License (but has since far outgrew it).

#subheader[Contact]
You may contact me, Alex Seltzer, the creator of this library, with feedback or anything else at #link("mailto:alexseltzer@cmu.edu").

// Disable solutions at the end so that "End of exam." displays
#context {should-show-solutions.update(false)}

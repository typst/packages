// This file contains exhaustive documentation and examples of all features.

#import "@preview/dh-sheets:0.1.0": *

// Uncomment to show any specified solutions.
// Open-ended questions are condensed when showing answers
//#show-solutions()

#show: dh-sheets.with(
  // Paper size. Default `us-letter`.
  paper-size: "us-letter",
  
  // Font to display the document in. Default New Computer Modern.
  fonts: "New Computer Modern",
  
  // Language of document. Only used in metadata. Default "EN".
  language: "EN",
  
  // Name of the primary exam name, placed in double chevron brackets.
  exam-name: "Exam Name Here",
  
  // Name of the exam / document, subtitle to the above.
  exam-subtitle: "Answer Sheet",
  
  // Name(s) of the author(s). Displayed in the footer, placed in filled diamonds.
  author: "Name here",
  
  // Date of the exam
  date: [20 Feb 2027],
  
  // Message placed on the first page after the instructions. Default is shown. Vertical spacing is to better vertically align the first page, edit to your liking.
  good-luck: [Best of luck!#v(3em)],
  
  // Message placed after the final question. Default is shown.
  end-of-exam: [End of exam.],
  
  // Insert placed in the top-left of every page after the first. Here, used to identify the team even if pages are separated.
  upper-left-label: [*Team Number \_\_\_\_\_\_*],
  
  // Whether the total number of points is shown on the first page. Default true.
  show-total-points: true,
  
  // Whether there is a per-page score count to assist grading. Also adds a total score box on the first page. Default true.
  show-per-page-points: true,
  
  // Message in the first row of the box containing per-page score counts for graders. Default is shown.
  per-page-point-label: [Scorers only],
  
  // Whether to show the current page in the bottom right of every page after the first. Default true.
  show-page-count: true,
  
  // Formatting for page count. Default is shown.
  page-count-label: "Pg. 1 of 1",
  
  // Formatting for questions and subquestions. Each consequtive element is one more subquestion-level deeper.
  // Should there be more levels than the array has, it loops to the first and always includes parentheses.
  // Default is shown.
  question-formats: ("1", ".i", "(a)"),
  
  // Prefix before each question number. Default empty string
  problem-prefix: "P",
  
  // Instructions for test-takers on first page. Default is empty.
  instructions: [It may be beneficial to use pencil, in the case you must edit any answers. Extra scrap paper is available, however it will not be graded and your final answers must be marked here.
    #v(0.7em)
    Please make sure to clearly mark your final answer by, for example, boxing it.],
  
  // Any fields that the test-taker must fill out, for example for identification. Default empty.
  student-fields: [
    *Competitor Names* #box(stroke: (bottom: 0.4pt), width: 1fr)
    #v(1em)
    *Team Name* #box(stroke: (bottom: 0.4pt), width: 1fr)
    #v(1em)
    *Team Number* #box(stroke: (bottom: 0.4pt), width: (20%))
  ],
)

// Creates a bolded, H1-style header with the number of points in this section. To remove that sum, set `show-total-points` to false.
// All score counts, in headers and in the top right (if enabled), are generated automatically. Just about killed me, but they're generated automatically.
#header([MCQ and Subquestions], show-total-points: true)

// Multiple choice question.
// First argument gives number of available choices.
// Second argument gives point value. Displays point value, if the question is worth anything. Only integers are allowed.
#mcq(5, 2)

// You may also pass in an array of strings as the labels, which forces the question to be multi-line
#mcq(
  ("Contenent","Nation","State","City"),
  2,
  label: [Chicago is which of the following?],
  solution: D
)

// Number of options is really just limited by space. Don't go more than about seven or eight, for best formatting. If you have more than eight choices for an MCQ, I beg that you reconsider lol.
// If there's a label but default answer labels, it'll split onto a new line as follows
#mcq(16, 4, solution: L, label: [See how the answers split onto the next line if there's a label?])

// Set the solution. Capital letters from A to S are defined as solutions. Hidden unless deliberately shown with `#show-solutions()`.
#mcq(5, 3, solution: C)

// Custom spacings are of course always available
#v(2em)

// To have subparts to a question, wrap all parts in a #question block
#question[
  #mcq(5, 2, solution: A)
  #mcq(5, 2, solution: B)
  #mcq(5, 2, solution: C)
]

#v(2em)

// You can also have subsubquestions and even subsubsubquestionse
#question[
  #mcq(5, 2, solution: A)
  #mcq(5, 2, solution: B)
  #question[
    #mcq(5, 2, solution: C)
    #mcq(5, 2, solution: D)
    #question[
      #mcq(5, 2, solution: E)
      #mcq(5, 2, solution: D)
    ]
  ]
]

#v(2em)

// If you have many multiple choices of the same config (number options, point value), you may use `#mcqs()` to construct them all at one. The third parameter is an array of answers.
#mcqs(4, 3, (A, B, C, A))

// Headers may be done formatted like this if you don't need any options.
// Also note that question count resets on a new header.
#header([Open-Ended Questions], show-total-points: true)
Open-ended questions leave room for anything from short phrasal answers to long, full-sentence responses to full-page computations.

// Generic open-ended question.
// First argument specifies the height of the answer box.
// Second argument specifies the point value.
#openended(5em, 5, label: [If you of in the cold food of out hot eat the food, then why would the red card transmogrify under asomorphic conditions?], solution: [Moscow])

// If a question calls for single-line answers, pass `oneline: true`
// oneline forces the box height to be 25pt.
#openended(3em, 4, oneline: true, solution: [#lorem(20)], label: [This is a one-line question. Why?])

// Open-endeds can also have / be sub-parts
#question[
  #openended(3em, 3, label: [This is a subquestion. What is it called when you suddenly change the topic?], solution: [Non-sequitur])
  #openended(3em, 3, label: [How many typos have there been in this exam so far?], solution: [Too many])
]

#openended(3em, 3, label: [Prove that $a^2+b^2=c^2$, using Hilbert's Arrow and Gauss's Operator.], solution: [Include a long and detailed mathematical derivation here, if it suits your fancy.])
#openended(3em, 3, label: [If $a=b$ and $b=c$, show that $b=c$ is not necessarily true])

// Full-page questions, in us-letter, are generally about 50em tall.
#openended(50em, 5, label: [Over the river and through the wood, where are we going? Prove it.], solution: [To the recruiting station.])

// Solutions may be specified, as content, with the same `solution` argument.
#openended(5em, 5, solution: [This is the solution! Also accept mathematically equivalent answers.

$ (partial S)/(partial E) = 1/T $])

// If you need only text, and no method of input, use #textonly
// The solution field is also available
#textonly([The mass of a neutron is $1.9 times 10^24 mu"E"$. Over the stoichastic time interval, calculate the action over a closed loop in Euclidian 3-space.], 0, solution: [This is the solution, and it's simply content. Type whatever you feel should be included in the solution.
$ integral.triple_E (nabla dot arrow(F)) "d"V = integral.surf_(partial E) arrow(F) dot "d"S $])

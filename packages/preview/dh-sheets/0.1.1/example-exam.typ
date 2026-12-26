// A very simple, short example of what an exam might look like.
// Not a comprehensive example

#import "@preview/dh-sheets:0.1.1": *

// Uncomment for solution doc.
// #show-solutions()

#show: dh-sheets.with(
  paper-size: "us-letter",
  
  language: "EN",
  
  exam-name: "Introductory Astrophysics",
  
  exam-subtitle: "Final Examination",
  
  page-bottom-label: [Introductory Astrophysics - Final Exam],
  
  date: [12 Dec 2026],
  
  good-luck: [Best of luck!#v(3em)],
  
  end-of-exam: [End of exam.],
  
  upper-left-label: [],
  
  question-formats: ("1", ".i", "(a)"),
  
  instructions: [It may be beneficial to use pencil, in the case you must edit any answers. Extra scrap paper is available, however it will not be graded and your final answers must be marked here.
    #v(0.7em)
    Please make sure to clearly mark your final answer to computational questions by, for example, boxing.],
  
  student-fields: [
    *Name* #hline() #h(0.4em) *Date* #hline(0.3fr)
    #v(1em)
    *Student ID* #hline(1fr)#h(2fr)
    #v(0.5em)
    *Honor Code*: Please sign your name below to affirm the following before taking this exam.
    
    #align(center)[_On my honor as a student, I have neither given nor received aid on this examination._]
    
    #v(1.5em)
    #h(3em)#hline()#h(0.5fr) \
    #v(-0.85em)#h(3.4em)#text(size: 10pt, [_Sign here_])
  ],
)

#mcq(
  ("O","A","G","K"),
  3,
  label: [Which Harvard classification does the Sun fall under?],
  solution: 3
)

#openended(
  2em,
  3,
  oneline: true,
  label: [If a blackbody triples in temperature, by what factor does its flux change?],
  solution: [81]
)

#openended(
  7em,
  6,
  label: [Write the three component reactions for the proton-proton chain.],
  solution: [
    $ p^+ + p^+ --> #h(0em)^2"H" + e^+ + nu_e $
    $ #h(0em)^2"H" + #h(0em)^1"H" --> #h(0em)^3"He" + gamma $
    $ #h(0em)^3"He" + #h(0em)^3"He" --> #h(0em)^4"He" +2#h(0.2em)^1"H" $
  ]
)

#openended(
  10em,
  6,
  label: [Explain the CNO cycle and identify the sizes of star for which it is the predominant pathway of fusion.]
)

#openended(
  10em,
  6,
  label: [Calculate the speed required to escape the Sun's gravitational field from the Earth's position.]
)

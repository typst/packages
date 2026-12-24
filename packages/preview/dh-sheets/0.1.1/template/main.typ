#import "@preview/dh-sheets:0.1.1": *

#show: dh-sheets.with(
  exam-name: "Document Name Here",
  exam-subtitle: "Subtitle",
  date: [1 Jan 2027],
  student-fields: [
    *Name* #hline() #h(0.3em) *Student ID* #hline(0.3fr)
  ],
  instructions: [Instructions here. Please write clearly and circle your final answer.]
)

#header[Section Name]

// Questions here

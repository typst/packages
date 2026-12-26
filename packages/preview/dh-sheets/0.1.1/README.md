# DH Sheets

DH Sheets is a Typst template to create exams, assignments, and answer sheets. It provides outlines and functions to create questions and spaces to answer those questions. It keeps track of point totals and allows for deeply configurable labels and layouts. This template was originally built for Carnegie Mellon Science Olympiad, but is generally applicable.

## Configuration

A sample configuration for an academic exam could look similar to the following:

```typst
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
```

A full, exhaustive documentation of all functions and options is available in `dh-sheets-docs.pdf`.

## Credit

This template is originally based on [https://typst.app/universe/package/examify](https://typst.app/universe/package/examify), MIT License. All props to them for the foundation of this template.

## Contact

This template was created by Alex Seltzer. He may be reached for any quesions or concerns at [alexseltzer@cmu.edu](mailto:alexseltzer@cmu.edu).

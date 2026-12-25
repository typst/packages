# semestra

Typeset grade tables with a credit-weighted GPA for each semester and a cumulative GPA (CGPA) at the end. Useful for transcripts, marksheets, scholarship applications and study plans.

![Two semester tables with codes, credits, grades and points. Fall 2025 has a GPA of 3.64, Spring 2026 has 3.43, and the cumulative GPA is 3.56.](example.png)

```typ
#import "@preview/semestra:0.1.0": course, semester, transcript

#transcript(
  semester(
    "Fall 2025",
    course("Calculus I", 4, "A-", code: "MATH 101"),
    course("General Chemistry", 4, "B+", code: "CHEM 110"),
    course("Academic Writing", 3, "A", code: "ENGL 105"),
    course("First-Year Seminar", 1, "P", code: "UNIV 100"),
  ),
  semester(
    "Spring 2026",
    course("Calculus II", 4, "B", code: "MATH 102"),
    course("World History", 3, "A", code: "HIST 120"),
  ),
)
```

## Functions

- `course(title, credits, grade, code: none)`: one course. `grade` is a letter from the scale, a number of grade points, or `none` if there is no grade yet.
- `semester(name, ..courses)`: a named group of courses.
- `transcript(..semesters, scale: scales.us, digits: 2, labels: (:), show-cumulative: true)`: typesets the tables. The code column appears only if a course in that semester has a code. `labels` replaces any of `code`, `course`, `credits`, `grade`, `points`, `gpa` and `cumulative`, for example to translate them.
- `gpa(courses, scale: scales.us)`: the credit-weighted average of an array of courses, unrounded, or `none` if no course counts.
- `cumulative(semesters, scale: scales.us)`: the same over several semesters. It weights by credits, so it can differ from the plain average of the semester GPAs.

## Grade scales

A scale is a dictionary from letter to grade points. Two are included:

- `scales.us`: the common 4.0 scale, from `A` (4.0) to `F` (0.0). Here `A+` is 4.0.
- `scales.ten-point`: a 10-point scale common at Indian universities, from `O` (10) to `F` (0).

A letter whose value is `none` is shown but left out of the average, as with `P` (pass) and `W` (withdrawn) in `scales.us`. Schools differ, so check your own rules and pass your own scale if needed:

```typ
#import "@preview/semestra:0.1.0": course, gpa

#let my-scale = ("A": 4.33, "B": 3.33, "Pass": none)
#gpa((course("Logic", 3, "A"), course("Ethics", 3, "B")), scale: my-scale)
```

A letter that is not in the scale stops the compilation with an error, so a typing mistake cannot change a GPA unnoticed.

## License

MIT, see [LICENSE](LICENSE). Maintained by [Knwdle](https://knwdle.com).

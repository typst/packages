# Homeschool high school transcript

A one-page transcript for homeschooling parents. Type the courses, grades and credits; each year's GPA, the total credits and the cumulative GPA are worked out for you.

```sh
typst init @preview/yearbound-transcript:0.1.0
```

In the web app, choose "Start from template" and search for `yearbound-transcript`.

```typ
#import "@preview/yearbound-transcript:0.1.0": transcript

#show: transcript.with(
  student: "Avery Example",
  school: "Example Family Homeschool",
  years: (
    (grade: "Grade 9", years: "2023–24", courses: (
      ("English 9", "A", 1),
      ("Algebra I", "B+", 1),
      ("Art", "P", 0.5),
    )),
  ),
)
```

Other fields: `born`, `graduation`, `address`, `contact`, `statement`, `scale-note`, `paper` (try `"a4"`), `font` and `points` (your own grade scale). A grade of `P` earns credit and stays out of the GPA. An `F` counts in the GPA and earns no credit.

A homeschool transcript is issued by the parent, so sign and date it yourself. Colleges can ask for more, so check with each one.

Prefer a form in the browser? Use the free [transcript maker](https://yearbound.org/homeschool-transcript).

By [Yearbound](https://yearbound.org). License: MIT-0.

// Change the details and the courses. Credits and GPA are worked out for you.
// Everything on this sample is made up.
#import "@preview/yearbound-transcript:0.1.0": transcript

#show: transcript.with(
  student: "Avery Example",
  born: "May 14, 2009",
  graduation: "June 5, 2027",
  school: "Example Family Homeschool",
  address: "100 Sample Street, Springfield, OH 45501",
  contact: "parent@example.com, (555) 010-0100",
  years: (
    (grade: "Grade 9", years: "2023–24", courses: (
      ("English 9", "A", 1),
      ("Algebra I", "B", 1),
      ("Biology with Lab", "A", 1),
      ("World History", "A", 1),
      ("Spanish I", "A", 1),
      ("Physical Education", "A", 1),
    )),
    (grade: "Grade 10", years: "2024–25", courses: (
      ("English 10", "A", 1),
      ("Geometry", "B", 1),
      ("Chemistry with Lab", "B", 1),
      ("US History", "A", 1),
      ("Spanish II", "A", 1),
      ("Studio Art", "A", 1),
    )),
    (grade: "Grade 11", years: "2025–26", courses: (
      ("American Literature", "A", 1),
      ("Algebra II", "B", 1),
      ("Physics with Lab", "A", 1),
      ("Government", "A", 0.5),
      ("Economics", "A", 0.5),
      ("Spanish III", "A", 1),
      ("Computer Science", "A", 1),
    )),
    (grade: "Grade 12", years: "2026–27", courses: (
      ("British Literature", "A", 1),
      ("Precalculus", "B", 1),
      ("Environmental Science", "A", 1),
      ("Psychology", "A", 1),
      ("Statistics", "A", 1),
      ("Music Theory", "A", 0.5),
      ("Health", "A", 0.5),
    )),
  ),
)

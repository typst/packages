// Imports
#import "@preview/brilliant-cv:4.2.0": cv-entry, cv-section, h-bar


#cv-section("Education")

#cv-entry(
  title: [Master of Data Science],
  society: [Aurora State University],
  date: [2015 - 2017],
  location: [Aurora, WA],
  logo: image(
    "../assets/logos/aurora_state.png",
    alt: "Aurora State University logo",
  ),
  description: list(
    [Thesis: Predicting Customer Churn in Telecommunications Industry using Machine Learning Algorithms and Network Analysis],
    [Course: Big Data Systems and Technologies #h-bar() Data Mining and Exploration #h-bar() Natural Language Processing],
  ),
)

#cv-entry(
  title: [Bachelor of Science in Computer Science],
  society: [Aurora State University],
  date: [2011 - 2015],
  location: [Aurora, WA],
  logo: image(
    "../assets/logos/aurora_state.png",
    alt: "Aurora State University logo",
  ),
  description: list(
    [Thesis: Exploring the Use of Machine Learning Algorithms for Predicting Stock Prices: A Comparative Study of Regression and Time-Series Models],
    [Course: Database Systems #h-bar() Computer Networks #h-bar() Software Engineering #h-bar() Artificial Intelligence],
    [GPA: 3.8/4.0, Magna Cum Laude],
  ),
  tags: ("Computer Science", "Machine Learning", "Statistics"),
)

// Example with multiple date periods (study abroad program)
#cv-entry(
  title: [Exchange Student Program],
  society: [Technical University of Munich],
  date: list(
    [Fall 2016],
    [Spring 2017],
  ),
  location: [Germany],
  description: list(
    [Specialized courses in Advanced Algorithms and Data Structures],
    [Research project on Distributed Computing Systems],
  ),
)

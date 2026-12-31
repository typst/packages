#import "@preview/neat-cv:2.0.0": (
  contact-info, cv, cv-thin-side, cv-with-side, email-link, entry, item-pills,
  publications, reference, skill, social-links, thin-label, thin-metrics,
)
#import "profile.typ": profile

#set text(lang: "en")  // Change to display date in your language

#show: cv.with(..profile)


// Pages 1–2: full sidebar with profile, contact, skills, and main CV content
#cv-with-side[
  = About me
  Visionary inventor and theoretical physicist, renowned for pioneering work in time travel, flux capacitor technology, and unconventional scientific research.
  Adept at creative problem-solving, interdisciplinary collaboration, and pushing the boundaries of known science.

  = Interests
  - Temporal Mechanics
  - Quantum Physics
  - Invention & Engineering
  - DeLorean Restoration
  - Science Education

  = Contact
  #contact-info()

  = Personal
  Nationality: American

  Date of birth: 22.03.1920

  #v(1fr)
  #social-links()

  // Use #colbreak() to continue on the next page within the same layout.
  // In cv-with-side, colbreak() in the sidebar only affects sidebar content
  // (and vice versa for body content) — both columns are independent.
  #colbreak()

  = Languages
  #skill("English", level: 1, note: "Native")
  #skill("German", level: 0.6, note: "Intermediate")
  #skill("French", level: 0.4, note: "Basic")

  = Physics & Engineering
  #skill("Temporal Mechanics", level: 1)
  #skill("Quantum Theory", level: 0.8)
  #skill("Nuclear Physics", level: 0.8)
  #skill("Mechanical Engineering", level: 1)
  #skill("Electrical Engineering", level: 0.8)
  #skill("Automotive Restoration", level: 0.7)

  = Technology
  #skill("Flux Capacitor Design", level: 1)
  #skill("Time Machine Construction", level: 1)
  #skill("Robotics", level: 0.6)
  #skill("Computer Programming", level: 0.6)

  = Other Skills
  #item-pills((
    "Creative Problem Solving",
    "Scientific Communication",
    "Workshop Safety",
    "Mentoring Young Scientists",
    "Improvisation",
    "Experimental Design",
  ))
][
  = Education

  #entry(
    title: "PhD in Physics",
    date: "1951",
    institution: "California Institute of Technology",
    location: "Pasadena, CA, USA",
    [Dissertation: _"Theoretical Approaches to Temporal Displacement and Causality"_.],
  )

  #entry(
    title: "BSc in Engineering",
    date: "1943",
    institution: "MIT",
    location: "Cambridge, MA, USA",
    [Thesis: _"Practical Applications of High-Voltage Circuits in Experimental Physics"_.],
  )

  = Professional Experience

  #entry(
    title: "Independent Inventor & Research Scientist",
    date: "1955 – present",
    institution: "Hill Valley Laboratory",
    location: "Hill Valley, CA, USA",
  )[
    - Invented the Flux Capacitor, enabling practical time travel.
    - Designed and constructed the DeLorean Time Machine and related temporal devices.
    - Conducted groundbreaking experiments in temporal mechanics and quantum theory.
    - Provided scientific mentorship to aspiring inventors and students.
    - Published theoretical work on paradoxes, causality, and energy transfer.
  ]

  #entry(
    title: "Science Educator & Public Speaker",
    date: "1960 – present",
    institution: "Various Institutions",
    location: "USA & Europe",
  )[
    - Delivered lectures and demonstrations on physics, engineering, and the ethics of scientific discovery.
    - Organized science fairs and educational outreach for young students.
  ]

  #entry(
    title: "Lead Research Physicist",
    date: "1955 – 1972",
    institution: "Pacific Science Institute",
    location: "San Francisco, CA, USA",
  )[
    - Led a team of six researchers investigating applied electromagnetism and high-energy particle interactions.
    - Designed experimental apparatus for controlled plasma discharge studies.
    - Co-authored seven peer-reviewed articles on electromagnetic field theory.
  ]

  = Academic Experience

  #entry(
    title: "Visiting Professor: Temporal Physics",
    date: "1985",
    institution: "Hill Valley University",
    location: "Hill Valley, CA, USA",
  )[
    - Developed and taught courses on time travel theory and paradox management.
    - Supervised student projects on experimental physics and invention.
  ]

  #entry(
    title: "Adjunct Lecturer: Quantum Theory and Paradoxes",
    date: "1978 – 1984",
    institution: "California Institute of Technology",
    location: "Pasadena, CA, USA",
  )[
    - Lectured on advanced quantum mechanics and paradoxes in theoretical physics.
    - Organized interdisciplinary seminars on causality and time.
  ]

  #entry(
    title: "Research Fellow: High-Energy Particle Physics",
    date: "1952 – 1955",
    institution: "MIT",
    location: "Cambridge, MA, USA",
  )[
    - Conducted research on high-voltage circuits and early particle acceleration experiments.
  ]

  #colbreak() // Move remaining body content to page 2

  = Grants and Awards

  #entry(
    title: "Lifetime Achievement in Innovation",
    date: "1990",
    institution: "International Society of Inventors",
    location: "Geneva, Switzerland",
    "Recognized for a lifetime of inventive contributions to science and engineering.",
  )

  #entry(
    title: "Best Experimental Demonstration",
    date: "1986",
    institution: "World Science Congress",
    location: "London, UK",
    "Awarded for the live demonstration of the DeLorean Time Machine prototype.",
  )

  #entry(
    title: "Hill Valley Science Achievement Award",
    date: "1985",
    institution: "Hill Valley Science Society",
    location: "Hill Valley, CA, USA",
    "Awarded for outstanding contributions to science and innovation in the community.",
  )

  #entry(
    title: "National Science Foundation Research Grant",
    date: "1979",
    institution: "National Science Foundation",
    location: "Washington, D.C., USA",
    "Awarded $340,000 for research into practical applications of electromagnetic flux in high-energy temporal systems.",
  )

  #entry(
    title: "CalTech Outstanding Alumni Award",
    date: "1972",
    institution: "California Institute of Technology",
    location: "Pasadena, CA, USA",
    "Recognized for exceptional contributions to applied physics and interdisciplinary innovation.",
  )

  = Talks

  #entry(
    title: "From DeLorean to Locomotive: Engineering Time Machines",
    date: "1991",
    institution: "Society of Inventors Annual Meeting",
    location: "San Francisco, CA, USA",
    "Panelist on the evolution of time travel technology.",
  )

  #entry(
    title: "Paradoxes and Causality: Lessons from Time Travel",
    date: "1986",
    institution: "World Science Congress",
    location: "London, UK",
    "Invited talk on managing paradoxes and causality in theoretical physics.",
  )

  #entry(
    title: "The Flux Capacitor: A New Era in Temporal Mechanics",
    date: "1985",
    institution: "International Physics Symposium",
    location: "Geneva, Switzerland",
    "Keynote on the invention and implications of the flux capacitor.",
  )

  = References

  #reference(
    name: "Marty McFly",
    role: "Musician & Time Traveler",
    location: "Hill Valley, CA, USA",
    [
      Long-term collaborator and field assistant in temporal experiments.\
      Contact: #email-link("marty.mcfly@hillvalley.com")
    ],
  )

  #reference(
    name: "Clara Clayton",
    role: "Science Educator",
    location: "Hill Valley, CA, USA",
    [
      Advisor on science communication and educational outreach.\
      Contact: #email-link("clara.clayton@hillvalley.edu")
    ],
  )
]


// Use #pagebreak() to switch to a different layout (e.g. cv-with-side → cv-thin-side).
// Page 3: thin sidebar
#pagebreak()

#cv-thin-side[
  #thin-label("Bibliography")
  #v(1em)
  #thin-metrics((
    (label: "i10-index", value: "12"),
    (label: "h-index", value: "18"),
    (label: "Citations", value: "423"),
  ))
][
  = Publications

  #publications(
    yaml("publications.yml"),
    highlight-authors: (
      "Brown, Emmett",
      "Brown, Emmett Lathrop",
    ),
    max-authors: 5,
  )
]

// Inline: every section is written where it is printed, top to bottom.
#import "@preview/pepe-resume:0.1.0": kit
#import "settings.typ": settings // sizes, spacing, colors and links

// The parts used below:
// `to("url")[words]` is a link anywhere in text, `links(("url", "label"))` one after a line.
#let (setup, header, section, entry, school, highlights, skills, to, links) = kit(..settings)
#show: setup.with(name: "Alex Morgan")

#header("Alex Morgan", contact: (
  (label: "+1 555 010 0199", href: "tel:+15550100199"),
  (label: "alex@example.com", href: "mailto:alex@example.com"),
  (label: "alexmorgan.example.com", href: "https://alexmorgan.example.com"),
  (label: "linkedin.com/in/example", href: "https://linkedin.com/in/example"),
  (label: "github.com/example", href: "https://github.com/example"),
))

// `heading: false` hides the title and its line, `visible: false` the whole section.
#section("Highlights", heading: true, visible: true)[
  #highlights("Final year Computer Science", "*9 merges* in an open-source RTOS", "Rust / C", "Backend & Cloud")
]

#section("Education")[
  #school("Example Institute of Technology", degree: "B.Tech. in Computer Science", score: "CGPA - 8.9/10", from: "2023-08", to: "2027-05", last: true)
]

#section("Experience")[
  #entry(
    "Backend Intern @ Acme Cloud",
    href: "https://example.com/acme",
    subtitle: "Usage metering for a multi-tenant storage product",
    from: "2026-05",
    links: (("https://example.com/case-study", "Case study"),),
    tech: ("Go", "PostgreSQL", "Kafka"),
  )[
    - Built a *metering pipeline* on *Kafka* that counts storage use per tenant and replaces a nightly batch job.
    - Reduced *p99 query time* from *840 ms* to *95 ms* by partitioning the `usage_events` table by month.
  ]
]

#section("Open Source")[
  #entry(
    "Example RTOS",
    href: "https://example.com/rtos",
    from: "2026-01",
    links: (("https://github.com/example/rtos/commits", "Commits"), ("https://gitlab.com/example/rtos", "Merges")),
    tech: ("Embedded C", "GDB", "QEMU"),
  )[
    - Fixed a *stack checker fault* on *x86_64* by separating section flags from optimization flags, see #to("example.com/issue/42")[the report].
    - Replaced *four copies* of the interrupt controller definitions with one *shared header*.
  ]
]

#section("Projects")[
  #entry(
    "TinyEdit",
    subtitle: "A terminal text editor with incremental rendering.",
    links: (("https://github.com/example/tinyedit", "GitHub"),),
    tech: ("Rust", "Crossterm"),
  )[
    - Implemented *incremental rendering* that redraws only changed lines, removing visible flicker.
    - Added *wrap-around search* with live highlighting and correct handling of *Unicode graphemes*.
  ]
  #entry(
    "Ledgerline",
    subtitle: "A double-entry ledger service with role-based access.",
    links: (("https://github.com/example/ledgerline", "GitHub"), ("https://ledgerline.example.com", "Live")),
    tech: ("Axum", "Tokio", "PostgreSQL"),
  )[
    - Built *transaction APIs* with filtering and pagination, protected by *JWT* and *three roles*.
    - Hashed passwords with `Argon2` and checked every balance change inside one database transaction.
  ]
]

#section("Achievements")[
  - *First place* in the *Example Hackathon 2025* among 45 teams.
  - Solved *300+ problems* on LeetCode and other platforms.
]

#section("Positions of Responsibility")[
  - *Technical Lead*, Student Developer Club - Ran a two-day *Rust workshop* for *60 students*.#links(("https://example.com/workshop", "Slides"))
  - *Mentor*, Winter of Code 2025.
]

#section("Technical Skills")[
  #skills(
    ("Languages", ("Rust", "C", "Go", "Python", "SQL")),
    ("Backend", ("Axum", "Tokio", "PostgreSQL", "Kafka", "Redis")),
    ("Tools", ("Git", "Docker", "GDB", "QEMU", "CMake", "Linux")),
  )
]

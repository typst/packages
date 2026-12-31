// Data + renderer: content in one Typst value, printed by the last line.
#import "@preview/pepe-resume:0.1.0": cv, sde
#import "settings.typ": settings // sizes, spacing, colors and links

#let resume-data = (
  name: "Alex Morgan",
  contact: (
    (label: "+1 555 010 0199", href: "tel:+15550100199"),
    (label: "alex@example.com", href: "mailto:alex@example.com"),
    (label: "alexmorgan.example.com", href: "https://alexmorgan.example.com"),
    (label: "linkedin.com/in/example", href: "https://linkedin.com/in/example"),
    (label: "github.com/example", href: "https://github.com/example"),
  ),
  highlights: ("Final year Computer Science", "*9 merges* in an open-source RTOS", "Rust / C", "Backend & Cloud"),
  summary: "A *systems programmer* with *3 years* of experience in *C and Rust*, focusing on *performance* and *memory safety*. Writes about it at [alexmorgan.example.com](https://alexmorgan.example.com).",
  education: (
    (institution: "Example Institute of Technology", degree: "B.Tech. in Computer Science", score: "CGPA - 8.9/10", from: (8, 2023), to: (5, 2027)),
    (institution: "Example High School", degree: "Higher Secondary Certificate", score: "93%", from: (6, 2021), to: (5, 2023)),
  ),
  experience: (
    (
      title: "Backend Intern @ Acme Cloud",
      href: "https://example.com/acme",
      subtitle: "Usage metering for a multi-tenant storage product",
      from: (5, 2026), // no `to`: prints "Present"
      links: (("https://example.com/case-study", "Case study"),),
      tech: ("Go", "PostgreSQL", "Kafka"),
      bullets: (
        "Built a *metering pipeline* on *Kafka* that counts storage use per tenant and replaces a nightly batch job.",
        "Reduced *p99 query time* from *840 ms* to *95 ms* by partitioning the `usage_events` table by month.",
      ),
    ),
  ),
  open_source: (
    (
      title: "Example RTOS",
      href: "https://example.com/rtos",
      from: (1, 2026), // no `to`: prints "Present"
      links: (("https://github.com/example/rtos/commits", "Commits"), ("https://gitlab.com/example/rtos", "Merges")),
      tech: ("Embedded C", "GDB", "QEMU"),
      bullets: (
        "Fixed a *stack checker fault* on *x86_64* by separating section flags from optimization flags, see [the report](https://example.com/issue/42).",
        "Replaced *four copies* of the interrupt controller definitions with one *shared header*.",
      ),
    ),
  ),
  projects: (
    (
      type: "Rust",
      title: "TinyEdit",
      subtitle: "A terminal text editor with incremental rendering.",
      from: (2, 2025), to: (8, 2025),
      links: (("https://github.com/example/tinyedit", "GitHub"),),
      tech: ("Rust", "Crossterm"),
      bullets: (
        "Implemented *incremental rendering* that redraws only changed lines, removing visible flicker.",
        "Added *wrap-around search* with live highlighting and correct handling of *Unicode graphemes*.",
      ),
    ),
    (
      type: "Backend",
      title: "Ledgerline",
      subtitle: "A double-entry ledger service with role-based access.",
      from: (3, 2026), to: (3, 2026),
      links: (("https://github.com/example/ledgerline", "GitHub"), ("https://ledgerline.example.com", "Live")),
      tech: ("Axum", "Tokio", "PostgreSQL"),
      bullets: (
        "Built *transaction APIs* with filtering and pagination, protected by *JWT* and *three roles*.",
        "Hashed passwords with `Argon2` and checked every balance change inside one database transaction.",
      ),
    ),
  ),
  achievements: (
    "*First place* in the *Example Hackathon 2025* among 45 teams.",
    "Solved *300+ problems* on LeetCode and other platforms.",
  ),
  positions: (
    (text: "*Technical Lead*, Student Developer Club - Ran a two-day *Rust workshop* for *60 students*.", href: "https://example.com/workshop", label: "Slides"),
    (text: "*Mentor*, Winter of Code 2025."),
  ),
  skills: (
    (category: "Languages", items: ("Rust", "C", "Go", "Python", "SQL")),
    (category: "Backend", items: ("Axum", "Tokio", "PostgreSQL", "Kafka", "Redis")),
    (category: "Tools", items: ("Git", "Docker", "GDB", "QEMU", "CMake", "Linux")),
  ),
)

#sde(resume-data, ..settings)

// Guide spacing counts lines of 12 pt Times New Roman. One line is 13.8 pt.
#let preset = (
  meta: (
    name: "unmul-fkip-2025",
    status: "guide-based",
    guide-url: "https://mucm.unmul.ac.id/file/loadimage/77/files/Pedoman-Tugas-Akhir.pdf",
    guide-year: 2025,
    contributor: "shuretokki",
    min-version: "0.2.0",
  ),
  options: (
    paper: "a4",
    margin: (top: 4cm, bottom: 3cm, left: 4cm, right: 3cm),
    university: "Universitas Mulawarman",
    faculty: "Fakultas Keguruan dan Ilmu Pendidikan",
    text: (font: "Times New Roman", size: 12pt),
    paragraph: (indent: 0.75cm, leading: 1.06em, spacing: 1.06em),
    chapter: (size: 14pt, above: 0pt, below: 33pt),
    section: (numbering: "1.1", size: 12pt, above: 1.32em, below: 1.32em),
    subsection: (numbering: "1.1.1", size: 12pt, above: 1.32em, below: 1.32em),
    subsubsection: (
      numbering: "1.1.1.1",
      size: 12pt,
      above: 1.32em,
      below: 1.32em,
    ),
    page-numbers: (
      front: bottom + center,
      body: top + right,
      chapter-start: bottom + center,
      edge: 2cm,
    ),
    table: (size: 11pt, lines: "horizontal", above: 1.64em, below: 1.64em),
    figure: (above: 1.64em, below: 1.64em),
    caption: (
      size: 12pt,
      render: it => {
        set par(leading: 0.49em)
        strong[#it.supplement #it.number \ #it.body]
      },
    ),
    references: (leading: 0.49em, spacing: 1.06em),
    outlines: (
      contents: (leading: 0.49em, spacing: 0.66em),
      tables: (leading: 0.49em, spacing: 1.06em),
      figures: (leading: 0.49em, spacing: 1.06em),
      appendices: (leading: 0.49em, spacing: 1.06em),
    ),
    cover: (
      order: (
        "title",
        "subtitle",
        "kind",
        "logo",
        "students",
        "program",
        "faculty",
        "university",
        strong[SAMARINDA],
        "year",
      ),
      title: (size: 16pt),
      kind: (size: 12pt),
      logo: (width: 3cm),
      students: (
        label: [Oleh:],
        id-label: "NIM",
        id-pos: "below",
        weight: "bold",
        upper: true,
        underline: true,
      ),
      program: (label: none),
    ),
  ),
  locks: (
    "paper": (reason: "Reports use A4 paper", page: 10),
    "margin": (
      reason: "Margins are 4 cm at the top and left, 3 cm at the bottom and right",
      page: 10,
    ),
    "text.font": (reason: "Body text uses Times New Roman", page: 10),
    "text.size": (reason: "Body text is 12 pt", page: 10),
    "chapter.size": (reason: "Chapter titles are 14 pt", page: 11),
    "section.size": (reason: "Section titles are 12 pt", page: 11),
    "subsection.size": (reason: "Subsection titles are 12 pt", page: 11),
    "table.size": (reason: "Table text is 11 pt", page: 13),
    "caption.size": (reason: "Table and figure titles are 12 pt", page: 13),
    "page-numbers.front": (
      reason: "Front page numbers are at the bottom center",
      page: 12,
    ),
    "page-numbers.body": (
      reason: "Page numbers are at the top right",
      page: 13,
    ),
    "page-numbers.chapter-start": (
      reason: "Pages that open a chapter have a number at the bottom center",
      page: 13,
    ),
    "page-numbers.edge": (
      reason: "Page numbers are 2 cm from the page edge",
      page: 13,
    ),
  ),
)

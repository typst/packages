# kit-poster

Bilingual (Traditional Chinese & English) A0 / A1 / A2 / A3 academic conference poster with Bootswatch Brite styling, pure APA 7th three-line tables, optical CJK–Latin typography calibration, and 4 built-in pure-vector background themes (`clean`, `wave`, `grid`, `split`) across 4 color presets (`kit`, `navy`, `crimson`, `sienna`).

## Quick Start

```bash
typst init @preview/kit-poster:1.0.0
```

Or import directly in a new document:

```typst
#import "@preview/kit-poster:1.0.0": *

#show: sciposter.with(
  title: [Your Research Poster Title],
  authors: ("Author A¹", "Author B²"),
  institute: ("¹Department of Education, University A", "²Research Center, University B"),
  email: "author@example.org",
  left-logo: demo-lab-logo(),
  right-logo: demo-univ-logo(),
  takeaways: (
    [*Key Finding 1:* Highlight numbers or phrases with #metric[+1.25 _SD_].],
    [*Key Finding 2:* Concise quantitative or qualitative takeaway.],
    [*Key Finding 3:* Practical implication.],
  ),
  paper: "a0",
  columns: 3,        // 2 or 3
  lang: "en",        // "en" or "zh"
  preset: "kit",     // "kit" | "navy" | "crimson" | "sienna"
  bg-theme: "wave",  // "clean" | "wave" | "grid" | "split"
)

= Introduction

#poster-box(title: [Background])[
  Write concise research questions and hypotheses inside unified Brite cards.
]
```

## Public API

| Function | Purpose |
| :--- | :--- |
| `sciposter(...)` | Main document show rule (`paper`, `orientation`, `columns`, `lang`, `preset`, `bg-theme`, `font`, `takeaways`, `qrcodes`, `footline`). |
| `poster-box(title: ..., note: ...)[...]` | Unified card container for prose, figures, APA 7th tables, and equations. |
| `step-row(("1", [Label], [Detail]), ...)` | Horizontal step pipeline inside a `poster-box`. |
| `metric[...]` | Soft highlight wash for key metrics or phrases inside takeaways and prose. |
| `sig("0.28***")` / `sig-head[Slope _b_]` | Align APA table numeric columns while hanging significance stars to the right. |
| `references[...]` | Hanging-indent APA 7th reference list. |
| `circle-badge(height: auto)[...]` | Wrap any custom SVG/PNG logo in a crisp circular Brite badge. |
| `demo-lab-logo()` / `demo-univ-logo()` | Built-in MIT-licensed circular vector badges. |

## Full Repository (Quarto & PowerPoint)

For the **Quarto extension** (`quarto use template jiewenTsai/kitPoster`), **editable A0 PowerPoint (`.pptx`) converter**, and optional decorative image packs, see the GitHub repository: https://github.com/jiewenTsai/kitPoster.

## License

The core library (`lib.typ`, `src/`, and `assets/`) is licensed under the **MIT License** (see `LICENSE`). All starter files inside `template/` are licensed under **MIT-0** (MIT No Attribution), so you may freely use, modify, and distribute posters created from the template without attribution.
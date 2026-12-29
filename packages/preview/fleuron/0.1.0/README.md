# fleuron

Components for Typst documents: charts, code figures, callouts, cards, steps and stats. One import, one theme line, and plain Typst starts to look like a well-designed product page.

A *fleuron* (❦) is the printer's flower, the ornament typesetters have used to decorate pages for 500 years.

Docs and live previews of every component: [fleuron.achintyakj.tech](https://fleuron.achintyakj.tech).

## Usage

```typ
#import "@preview/fleuron:0.1.0": *
#show: setup.with(theme: "zinc")

#callout(kind: "tip")[Everything is just a function.]

#card-grid(columns: 3,
  stat("Active users", "12,480", delta: 8.2, trend: (3, 4, 6, 5, 8, 9)),
  stat("Churn", "2.1%", delta: -0.4, invert: true),
  stat("p95 latency", "184ms", delta: 12, unit: "ms", invert: true),
)
```

`setup` styles the whole document (page, type scale, headings, links, code, tables, quotes, lists) and sets the theme every component follows. Charts take plain arrays of label and value pairs:

```typ
#import "@preview/fleuron:0.1.0": *
#show: setup.with(theme: "paper")

#steps(
  step("Install")[Import fleuron at the top of your file.],
  step("Pick a theme")[Pass it to `setup`.],
  step("Write")[Use components like any other function.],
)

#column-chart(
  title: "Signups per month",
  (("Jan", 320), ("Feb", 410), ("Mar", 380), ("Apr", 520), ("May", 610), ("Jun", 940)),
  highlight: "Jun",
)
```

## Components

| Group | Components |
|---|---|
| Setup | `setup` |
| Text | `callout` (note / tip / important / warning / caution), `badge`, `kbd`, `keys`, `separator` |
| Surfaces | `card`, `card-grid` |
| Sequence | `steps` + `step`, `timeline` + `event`, `terminal` |
| Data | `stat`, `kpi`, `sparkline`, `bar-chart`, `meter`, `compare` |
| Charts | `column-chart`, `line-chart`, `donut`, `waffle`, `stack-bar`, `heatmap`, `activity`, `funnel`, `slope`, `uptime`, `gantt` |
| Code | `tree`, `diff`, `endpoint` |

Every component's parameters, with a copyable example and a rendered preview in each theme, are on [fleuron.achintyakj.tech](https://fleuron.achintyakj.tech).

## Themes

Each theme has one of two looks, and every component follows it:

- **clean** (`zinc`, `stone`, `midnight`): soft cards, rounded corners, sans type.
- **editorial** (`paper`, `ink`): monospace labels, dashed hairline frames and a single accent colour.

`midnight` and `ink` are dark.

## Fonts

For the intended look, install **Inter** and **JetBrains Mono** (both free). Packages can't ship fonts, so without them fleuron falls back to fonts bundled with Typst (Libertinus Serif, DejaVu Sans Mono). Typst prints an "unknown font family" warning in that case. The warning is harmless.

## Use with AI agents

The repository has an [agent skill](https://github.com/Ciatel-Arlanta/fleuron/tree/v0.1.0/skills/fleuron) that tells a coding agent when to use each component (and what to use instead), how to start a document, and the rules that keep output compiling. Give it to your agent and ask for "a quarterly report with fleuron".

## License

MIT

# autotouch-brief

Official B2B account research dossier and outbound sales brief template by [Autotouch AI](https://www.autotouch.ai).

Designed for sales, RevOps, and go-to-market teams who want crisp, repeatable one-page or multi-page account briefs covering firmographics, buying signals, stakeholder maps, and multi-touch outreach plans.

## Usage

Initialize a new project from the template:

```sh
typst init @preview/autotouch-brief:0.1.0 my-brief
cd my-brief
typst compile main.typ
```

Or import the helpers directly into an existing document:

```typst
#import "@preview/autotouch-brief:0.1.0": (
  account-brief,
  metric-card,
  metric-grid,
  signal-box,
  stakeholder-table,
  touch-step,
)

#show: account-brief.with(
  account: "Northstar Logistics",
  domain: "northstarlogistics.example",
  prepared-by: "Enterprise Outbound Team",
  date: "December 2026",
  fit-score: "92 / 100",
)
```

## Components

- `account-brief(...)`: Page geometry, header/footer pagination, dark executive title banner, ICP fit badge, and summary block.
- `metric-grid(..cards, columns: 3)` & `metric-card(label, value, detail: none)`: Responsive KPI summary tiles.
- `signal-box(title, body, tag: "Signal")`: Accent-bordered buying signal / trigger callout.
- `stakeholder-table(rows)`: Striped 4-column stakeholder map (`Name`, `Role`, `Priority`, `Outreach Angle`).
- `touch-step(day, channel, objective, message)`: Structured multi-channel outbound sequence step card.

## Links

- Website: https://www.autotouch.ai
- Source Repository: https://github.com/Autotouch-AI/autotouch-brief

## License

MIT

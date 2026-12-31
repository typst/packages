# skip-the-rest

Shows what online software costs a team, in a budget, a proposal or a comparison. Each price comes with the page of the maker that shows it and the day it was seen there.

```typ
#import "@preview/skip-the-rest:0.1.0": cost-table

#cost-table(
  people: 10,
  "Calendly",
  "Help Scout",
  "Clockify",
  (tool: "Our own wiki", amount: 12),
)
```

![A table with four tools for ten people: what each costs a month, its plan, the page and day of the price, and the sum.](docs/table.png)

The data is one dated file: 184 tools for teams of 1, 5, 10, 25 and 50 people, prices read between 24 and 29 December 2026. It covers booking, CRM, help desks, forms, invoicing, newsletters, e-signing, time tracking and more. A document that you compile next year gives the same sums, and its reader sees how old they are. For the prices of today: [skiptherest.com/guides/free-plans](https://skiptherest.com/guides/free-plans).

## Functions

### `cost-table`

A table with a row for each tool, and their sum.

- `..tools`: names from the data, or dictionaries. `(tool: "Calendly", people: 2)` gives one tool a team size of its own. `(tool: "Our own wiki", amount: 12)` is a row of your own: `amount` is for a month, and `currency` (`"USD"`), `plan`, `source` and `seen` are optional.
- `people` (`1`): the size of the team, for every tool without its own.
- `total` (`true`): add the sums up. Dollars and euros are never converted, so they stay two sums.
- `credit` (`true`): the line under the table that names the data and its date.

### `cost-text`

The price in a sentence, with its source in a footnote.

```typ
#import "@preview/skip-the-rest:0.1.0": cost-text

Calendly is #cost-text("Calendly", people: 10).
```

### `cost`

The same as a dictionary, to build something of your own: `tool`, `people`, `answer`, `amount`, `currency`, `plan`, `source`, `seen` and `says`.

```typ
#import "@preview/skip-the-rest:0.1.0": cost

#let clockify = cost("Clockify", people: 25)
Clockify asks #clockify.says, on the plan #clockify.plan.
```

`answer` is one of these:

- `sum`: the cheapest plan that covers that many people, paid by the month. For a few tools only a price for a year at once was found, and then it is a twelfth of that
- `at most`: the sum is right, but a cheaper plan of the same maker may do as well
- `free`: a plan that costs nothing covers that many people. A trial doesn't count
- `by use`, `on request`, `not known`, `not sold`: there is no sum, and `amount` is `none`

A team size between those in the data gets the answer of the next size up: 7 people get that of 10, and `people` says so.

### `tool-names`

All names in the data.

```typ
#import "@preview/skip-the-rest:0.1.0": tool-names

#tool-names().sorted(key: lower).join(", ")
```

## What a sum leaves out

It covers people only: no extra use, add-ons, taxes or discounts. A plan that covers the people may lack a feature that you need. [How the prices are read and checked](https://skiptherest.com/how-we-check).

## License

The code is under the MIT license. The data, `team-costs-2026-12.csv`, is under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): name Skip The Rest when you use it. The line under the table does that. An AI agent helped to write this package.

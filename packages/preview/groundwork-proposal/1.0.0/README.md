# groundwork-proposal

A research proposal for undergraduate and master's projects. It gives you a title block, a table that ties each research question to its data and analysis, and a simple bar timeline.

## Use

Start a project from the web app, or run:

```sh
typst init @preview/groundwork-proposal:1.0.0
```

```typ
#import "@preview/groundwork-proposal:1.0.0": alignment-table, proposal, timeline

#show: proposal.with(
  title: "Your working title",
  author: "Your name",
  programme: "MSc Your Programme",
)

#alignment-table(
  (question: [Your question?], data: [12 interviews], analysis: [Thematic analysis]),
)

#timeline(periods: 8, unit: "Week", ("Reading", 1, 3), ("Interviews", 4, 6))
```

## Functions

- `proposal(title, author, programme, supervisor, date, accent)`: page setup and title block. Every field except the title can be left out.
- `alignment-table(accent, ..rows)`: one dictionary for each question, with the keys `question`, `data` and `analysis`.
- `timeline(periods, unit, accent, ..tasks)`: each task is `(name, first, last)`. An error is shown if a task falls outside the timeline.

Your department's own format always comes first. For help with what goes in each section, see this [research proposal guide](https://www.theacademicpapers.co.uk/blog/research-proposal-writing/).

## Licence

The package is under the MIT licence (see `LICENSE`). The files in the `template` directory are under [MIT-0](https://spdx.org/licenses/MIT-0.html), so you can use, change and share your own proposal without crediting anyone.

Made by Jonathan Naylor.

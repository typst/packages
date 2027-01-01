// fleuron: beautiful, readable components for Typst documents.
//
//   #import "@preview/fleuron:0.1.0": *
//   #show: setup.with(theme: "zinc")

#import "src/theme.typ": themes, theme-state, resolve-theme, tint
#import "src/setup.typ": setup
#import "src/components/callout.typ": callout
#import "src/components/card.typ": card, card-grid
#import "src/components/inline.typ": badge, kbd, keys, separator
#import "src/components/sequence.typ": step, steps, event, timeline, terminal
#import "src/components/data.typ": sparkline, stat, bar-chart, meter, compare
#import "src/components/charts.typ": column-chart, line-chart, donut, waffle, stack-bar, heatmap, activity, funnel, slope, uptime, gantt
#import "src/components/code.typ": tree, diff, endpoint, kpi

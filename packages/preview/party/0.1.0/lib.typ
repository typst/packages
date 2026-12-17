#import "src/parts.typ": items, list, part-label, part-ref, rules

/// Install after ctheorems' thm-rules.
#let ctheorems = rules.with(figure.where(kind: "thm-env"))

/// Install after great-theorems' great-theorems-init.
#let great-theorems = rules.with(figure.where(kind: "great-theorem-counted"))

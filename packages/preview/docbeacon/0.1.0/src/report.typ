#import "checks.typ": collect-findings

/// Renders a visual preflight scorecard summarizing accessibility findings.
#let audit-banner(
  title: "Document Accessibility Preflight",
  show-when-clean: true,
  ..options,
) = context {
  let items = collect-findings(..options.named())
  let errors = items.filter(i => i.severity == "error")
  let warnings = items.filter(i => i.severity == "warning")

  if items.len() == 0 and not show-when-clean {
    return none
  }

  let border-color = if errors.len() > 0 {
    rgb("#dc2626")
  } else if warnings.len() > 0 {
    rgb("#d97706")
  } else {
    rgb("#16a34a")
  }

  let bg-color = if errors.len() > 0 {
    rgb("#fef2f2")
  } else if warnings.len() > 0 {
    rgb("#fffbeb")
  } else {
    rgb("#f0fdf4")
  }

  let status-label = if errors.len() > 0 {
    "FAIL (" + str(errors.len()) + " errors, " + str(warnings.len()) + " warnings)"
  } else if warnings.len() > 0 {
    "WARN (" + str(warnings.len()) + " warnings)"
  } else {
    "PASS (0 issues)"
  }

  block(
    width: 100%,
    inset: 10pt,
    radius: 4pt,
    stroke: 1pt + border-color,
    fill: bg-color,
    breakable: true,
  )[
    #set text(size: 9pt)
    #grid(
      columns: (1fr, auto),
      align: (left + horizon, right + horizon),
      strong(title),
      text(fill: border-color, weight: "bold", status-label),
    )
    #if items.len() > 0 [
      #v(6pt)
      #table(
        columns: (auto, auto, auto, 1fr),
        inset: 5pt,
        stroke: 0.4pt + luma(200),
        align: (left, center, left, left),
        table.header(
          [*Rule*], [*Page*], [*Severity*], [*Details*],
        ),
        ..items.map(item => (
          raw(item.rule),
          str(item.page),
          item.severity,
          [#emph(item.element): #item.message],
        )).flatten()
      )
    ]
  ]
}

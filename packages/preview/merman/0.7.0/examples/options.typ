#import "@preview/merman:0.7.0": analyze-mermaid, mermaid, mermaid-result, mermaid-svg

= merman Typst Options Example

#let source = "flowchart LR
  Start([Start]) --> Parse[Parse]
  Parse --> Render[Render SVG]
  Render --> Done([Done])
"

#let analysis = analyze-mermaid(source)
#let render-result = mermaid-result(
  source,
  pipeline: "readable",
  text-measurement: "deterministic",
  math-renderer: "none",
)
#let failed-result = mermaid-result("flowchart TD\n  A -->")

Analysis schema: #raw(str(analysis.version))

Analysis valid: #raw(repr(analysis.valid))

Render result: #raw(render-result.code_name)

Failed render result: #raw(failed-result.code_name)

#mermaid(
  source,
  width: 95%,
  id: "typst-options-demo",
  scale: 1.05,
  background: rgb("#f8fafc"),
  theme: "base",
  site-config: (themeVariables: (
      primaryColor: "#0f172a",
      primaryTextColor: "#f8fafc",
      primaryBorderColor: "#38bdf8",
      lineColor: "#475569",
  )),
)

#let svg = mermaid-svg(source, pipeline: "readable")

SVG starts with:

#raw(svg.slice(0, 80), block: true)

Diagram errors can stay visible in drafts:

#mermaid(
  "flowchart TD\n  A -->",
  width: 95%,
  error-mode: "placeholder",
)

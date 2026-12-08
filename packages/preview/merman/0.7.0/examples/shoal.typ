#import "@preview/merman:0.7.0": mermaid, mermaid-profile, show-mermaid-blocks

= Shoal layout

#let shoal = mermaid-profile(site-config: (layout: "shoal"))
#show raw.where(lang: "mermaid"): show-mermaid-blocks(profile: shoal)

#mermaid(
  "flowchart LR\n  Source --> Layout\n  Layout --> SVG\n  Layout --> Details",
  profile: shoal,
  width: 95%,
  alt: "A flowchart rendered with the Shoal layout backend",
)

```mermaid
flowchart LR
  Source --> Profile
  Profile --> RawBlock
```

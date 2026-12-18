#import "@preview/autotouch-brief:0.1.0": account-brief, metric-card, metric-grid, signal-box, stakeholder-table, touch-step

#show: account-brief.with(
  account: "Northstar Logistics",
  domain: "northstarlogistics.example",
  prepared-by: "Enterprise Outbound Team",
  date: "December 2026",
  fit-score: "92 / 100",
  summary: [
    Northstar Logistics recently closed a \$42M Series B and opened four regional distribution hubs across the Midwest. Rapid outbound hiring and new RevOps leadership create an immediate window to consolidate prospecting and multi-channel sequencing.
  ],
)

= Account Snapshot

#metric-grid(
  metric-card("Employees", "380", detail: "+28% YoY growth"),
  metric-card("Funding", "\$42M", detail: "Series B (Q4)"),
  metric-card("Sales Team", "34 reps", detail: "8 open BDR roles"),
)

= Buying Signals

#signal-box(
  "Regional Expansion & Outbound Hiring Surge",
  tag: "High Intent",
)[
  Job postings highlight a transition from founder-led sales to structured multi-channel outbound across four new territories, with explicit requirements for automated account research and CRM hygiene.
]

#v(4pt)

#signal-box(
  "New VP of Revenue Operations Joined Last Month",
  tag: "Leadership",
)[
  Incoming RevOps leadership typically audits outbound tooling within the first 60 days to eliminate fragmented data vendors and manual rep prep.
]

= Key Stakeholders

#stakeholder-table((
  ("Elena Morales", "VP of Revenue Operations", "Primary", "Consolidate enrichment, research, and sequencing into one workflow"),
  ("David Chen", "Head of Sales Development", "Champion", "Cut pre-call account research from 15 minutes to under 1 minute"),
  ("Priya Nair", "Chief Revenue Officer", "Executive", "Increase qualified pipeline per BDR during Midwest expansion"),
))

= Recommended Outbound Sequence

#touch-step(
  1,
  "Email",
  "Tie Midwest hub launch to outbound ramp speed",
  [Reference the four new regional hubs and 8 open BDR roles; share a concise benchmark on cutting rep research time while keeping human approval on every send.],
)

#v(4pt)

#touch-step(
  3,
  "Phone + LinkedIn",
  "Connect with VP RevOps on tool consolidation",
  [Follow up with a short call focused on replacing disconnected enrichment + dialer workflows with verified contacts and approved AI-drafted touches.],
)

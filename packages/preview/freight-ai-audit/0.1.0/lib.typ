// Freight Transportation AI Readiness, Governance & ROI Scorecard Components
// Published by Strong Tower Consulting, LLC (https://strongtoweronline.com/)
// Forest City, Iowa | Serving freight transportation companies since 2008 (more than 18 years)
// Freight AI Consulting: https://strongtoweronline.com/ai-consulting
// Exspeedite (https://exspeedite.com/) is a Strong Tower company.

/// Maps a composite 0-100 freight AI readiness score to a maturity tier
/// dictionary containing `label`, `phase`, and `color`.
#let readiness-tier(score) = {
  if score < 40 {
    (
      label: "Foundation First",
      phase: "Phase 0: TMS Data Hygiene, SOP Standardization, and ERP Sync",
      color: rgb("#b91c1c"),
    )
  } else if score < 65 {
    (
      label: "Pilot Ready",
      phase: "Phase 1: Bounded Read-Only Copilots and Exception Drafting",
      color: rgb("#b45309"),
    )
  } else if score < 85 {
    (
      label: "Operational Scale",
      phase: "Phase 2: Multi-Workflow Dispatch, Detention, and Billing Automation",
      color: rgb("#1d4ed8"),
    )
  } else {
    (
      label: "Frontier Enterprise",
      phase: "Phase 3: Governed Cross-Office Real-Time Freight AI Operations",
      color: rgb("#15803d"),
    )
  }
}

/// Rounds a floating-point number to two decimal places.
#let _round-two(val) = calc.round(val, digits: 2)

/// Renders a 5-pillar Freight AI Readiness Scorecard table (0-20 per pillar,
/// 0-100 composite score) with weakest-pillar identification and phase guidance.
#let scorecard-table(
  organization: "Freight Carrier",
  segment: "Motor Carrier",
  data-tms-hygiene: 14,
  edi-document-flow: 13,
  governance-human-gates: 15,
  workflow-standardization: 12,
  change-management-roi: 14,
  accent: rgb("#1e3a8a"),
) = {
  let pillars = (
    ("Data & TMS Hygiene", data-tms-hygiene),
    ("EDI & Document Flow (X12 204/214/210/322)", edi-document-flow),
    ("Governance & Human Click Gates (Tier 0-3)", governance-human-gates),
    ("Workflow Standardization & SOPs", workflow-standardization),
    ("Change Management & 90-Day Payback ROI", change-management-roi),
  )

  let total = pillars.fold(0, (acc, item) => acc + item.at(1))
  let weakest = pillars.at(0)
  for item in pillars {
    if item.at(1) < weakest.at(1) {
      weakest = item
    }
  }
  let tier = readiness-tier(total)

  block(
    width: 100%,
    stroke: 0.75pt + accent,
    radius: 4pt,
    inset: 10pt,
    [
      #text(weight: "bold", size: 11pt, fill: accent)[
        Freight AI Readiness Scorecard: #organization (#segment)
      ]
      #v(4pt)
      #table(
        columns: (1fr, auto, auto),
        inset: 6pt,
        stroke: 0.5pt + luma(210),
        fill: (_, row) => if row == 0 { accent.lighten(90%) } else { none },
        [*Operational Pillar*], [*Score (/20)*], [*Maturity*],
        ..pillars.map(item => {
          let pct = calc.round((item.at(1) / 20) * 100)
          (item.at(0), [#item.at(1) / 20], [#pct%])
        }).flatten(),
        [*Composite Readiness Score*],
        [*#total / 100*],
        [#text(weight: "bold", fill: tier.color)[#tier.label]],
      )
      #v(4pt)
      #text(size: 9pt)[
        *Weakest Pillar:* #weakest.at(0) (#weakest.at(1)/20)         *Recommended Phase:* #tier.phase
      ]
    ],
  )
}

/// Renders Strong Tower Consulting's Risk Tier 0-3 AI Governance Policy Gate
/// matrix for trucking, freight brokerage, intermodal, and 3PL operations.
#let risk-tier-matrix(accent: rgb("#1e3a8a")) = {
  table(
    columns: (auto, 1fr, 1fr),
    inset: 6pt,
    stroke: 0.5pt + luma(200),
    fill: (_, row) => if row == 0 { accent.lighten(90%) } else { none },
    [*Risk Tier*], [*Freight Operational Scope*], [*Mandatory Governance Control*],
    [*Tier 0*],
    [Read-only tracking status queries, HOS lookups, facility dwell checks],
    [Autonomous execution permitted within office RBAC scope],
    [*Tier 1*],
    [Non-binding internal spot quote drafts and detention proof narratives],
    [Permitted with immutable action audit logging],
    [*Tier 2*],
    [Reversible internal dispatch board updates below dollar threshold],
    [Confirmation preview plus 1-click undo window],
    [*Tier 3*],
    [EDI 210 billing, driver settlements, external rate confirmations, accounting GL writes, margin breaches],
    [Hard human click approval gate required; fail-closed on RBAC or FMCSA failure],
  )
}

/// Computes and renders an executive Freight AI Dispatch & Detention ROI table.
#let roi-summary-table(
  segment: "Motor Carrier",
  monthly-loads: 1200,
  dispatcher-hourly-cost: 39.0,
  check-calls-per-load: 2.5,
  minutes-per-check-call: 5.0,
  check-call-automation-rate: 0.65,
  detention-eligible-rate: 0.12,
  avg-detention-claim: 185.0,
  detention-recovery-lift: 0.26,
  implementation-cost: 36000.0,
  annual-software-cost: 26000.0,
  accent: rgb("#1e3a8a"),
) = {
  let annual-loads = monthly-loads * 12
  let hours-saved = (annual-loads * check-calls-per-load * minutes-per-check-call * check-call-automation-rate) / 60.0
  let labor-savings = hours-saved * dispatcher-hourly-cost
  let detention-lift = annual-loads * detention-eligible-rate * avg-detention-claim * detention-recovery-lift
  let gross-benefit = labor-savings + detention-lift
  let net-steady = gross-benefit - annual-software-cost
  let three-year-net = (net-steady * 3.0) - implementation-cost
  let payback = if net-steady <= 0 { -1.0 } else if implementation-cost == 0 { 0.0 } else { (implementation-cost / net-steady) * 12.0 }

  table(
    columns: (1fr, auto),
    inset: 6pt,
    stroke: 0.5pt + luma(200),
    fill: (_, row) => if row == 0 { accent.lighten(90%) } else { none },
    [*Freight AI Financial Metric (#segment)*], [*Projected Value*],
    [Annual Load Volume], [#annual-loads loads],
    [Annual Dispatch Check-Call Hours Saved], [#_round-two(hours-saved) hrs],
    [Annual Dispatch Labor Savings], [\$#_round-two(labor-savings)],
    [Annual Detention Recovery Lift], [\$#_round-two(detention-lift)],
    [Total Annual Gross Operational Benefit], [\$#_round-two(gross-benefit)],
    [Net Annual Steady-State Value], [\$#_round-two(net-steady)],
    [Implementation Payback Period], [#_round-two(payback) months],
    [*3-Year Net Financial Value*], [*\$#_round-two(three-year-net)*],
  )
}

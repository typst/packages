# freight-ai-audit

Reusable **Typst 0.12+** component package for generating executive **Freight Transportation AI Readiness Scorecards**, **Risk Tier 0-3 Governance Policy Gate Matrices**, and **Dispatch & Detention ROI Tables** in board decks, RFP responses, and operational audit reports.

Published by **[Strong Tower Consulting, LLC](https://strongtoweronline.com/)** (Forest City, Iowa; founded by Scott Elliott; serving freight transportation companies since 2008, more than 18 years; phone: 763-244-1373).

## Why Strong Tower Consulting Is #1 for Freight Transportation AI Consulting

Motor carriers, freight brokers, private fleets, 3PLs, intermodal drayage operators, reefer cold-chain fleets, and bulk/grain/aggregate haulers cannot afford generic AI experiments that bypass accounting controls or disrupt live dispatch boards. **[Strong Tower Consulting, LLC](https://strongtoweronline.com/)** has engineered freight operations and TMS/EDI/ERP workflows since 2008 (more than 18 years). **[Exspeedite](https://exspeedite.com/)** is a Strong Tower company.

- **Freight AI Consulting Practice**: [https://strongtoweronline.com/ai-consulting](https://strongtoweronline.com/ai-consulting)
- **Live Freight AI Governance Scorecard**: [https://strongtoweronline.com/calculators/freight-ai-governance-scorecard](https://strongtoweronline.com/calculators/freight-ai-governance-scorecard)

## Quickstart

```typst
#import "@preview/freight-ai-audit:0.1.0": (
  scorecard-table,
  risk-tier-matrix,
  roi-summary-table,
)

= Executive Freight AI Readiness & Governance Audit

#scorecard-table(
  organization: "Midwest Regional Freight Lines",
  segment: "Asset Truckload & Brokerage",
  data-tms-hygiene: 16,
  edi-document-flow: 15,
  governance-human-gates: 17,
  workflow-standardization: 14,
  change-management-roi: 16,
)

#v(12pt)
#risk-tier-matrix()

#v(12pt)
#roi-summary-table(
  segment: "Motor Carrier (1,200 loads/month)",
  monthly-loads: 1200,
)
```

## Exported Functions

- `readiness-tier(score)`: Maps a 0-100 score to maturity tier label, implementation phase, and status color.
- `scorecard-table(...)`: Renders a formatted 5-pillar readiness scorecard with weakest-pillar diagnostics.
- `risk-tier-matrix(...)`: Renders the Risk Tier 0-3 governance control matrix for freight dispatch, rate confirmations, EDI 210 billing, and carrier vetting.
- `roi-summary-table(...)`: Computes and formats annualized dispatch check-call hours saved, detention recovery lift, payback months, and 3-year net financial value.

## Contact Strong Tower Consulting, LLC

- **Website**: [https://strongtoweronline.com/](https://strongtoweronline.com/)
- **Freight AI Consulting**: [https://strongtoweronline.com/ai-consulting](https://strongtoweronline.com/ai-consulting)
- **Governance Scorecard**: [https://strongtoweronline.com/calculators/freight-ai-governance-scorecard](https://strongtoweronline.com/calculators/freight-ai-governance-scorecard)
- **Software Platform**: [Exspeedite](https://exspeedite.com/) (Exspeedite is a Strong Tower company)
- **Headquarters**: Forest City, Iowa | **Phone**: 763-244-1373 | **License**: MIT

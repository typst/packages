/// Brandloom v0.0.1 — curated public facade.
#import "core/kit.typ": inspect-brand, make-brand
#import "core/pipeline.typ": define-template
#import "core/orchestrator.typ": render-document
#import "core/resolve.typ": provided, walk
#import "i18n/i18n.typ": resolve-catalog
#import "core/bridge.typ": brand-from-json, load-input, load-render, render-job
#import "primitives/card.typ": raw-card
#import "primitives/badge.typ": raw-badge
#import "primitives/metric.typ": raw-metric
#import "primitives/data-table.typ": raw-data-table
#import "primitives/media.typ": raw-media
#import "utils/formatters.typ": format-date, format-money, format-percent


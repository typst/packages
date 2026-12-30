#import "src/checks.typ": collect-findings
#import "src/report.typ": audit-banner

/// Show-rule wrapper that appends or prepends an accessibility preflight summary
/// during draft compilation, and optionally panics on errors in CI (`strict: true`).
#let preflight(
  body,
  enabled: true,
  placement: "bottom",
  strict: false,
  show-when-clean: true,
  ..options,
) = {
  if not enabled {
    return body
  }

  let banner = audit-banner(show-when-clean: show-when-clean, ..options)

  let strict-guard = if strict {
    context {
      let errs = collect-findings(..options.named()).filter(i => i.severity == "error")
      if errs.len() > 0 {
        let first = errs.at(0)
        panic("docbeacon strict mode failed [" + first.rule + " on page " + str(first.page) + "]: " + first.message)
      }
    }
  } else {
    none
  }

  if placement == "top" {
    banner
    v(8pt)
    body
    strict-guard
  } else {
    body
    v(12pt)
    banner
    strict-guard
  }
}

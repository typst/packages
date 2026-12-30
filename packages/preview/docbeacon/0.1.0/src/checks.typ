// Core semantic accessibility checks aligned with WCAG 2.2 & ISO 14289-1 (PDF/UA-1).

#let _plain-text(it) = {
  if it == none {
    ""
  } else if type(it) == str {
    it
  } else if it.has("text") {
    it.text
  } else if it.has("children") {
    it.children.map(_plain-text).join("")
  } else if it.has("body") {
    _plain-text(it.body)
  } else if it == [ ] {
    " "
  } else {
    ""
  }
}

#let _default-vague-labels = (
  "click here",
  "here",
  "read more",
  "more",
  "link",
  "url",
  "website",
)

/// Collects structural accessibility findings across the current document.
/// Must be called inside a `context` block.
#let collect-findings(
  check-headings: true,
  require-h1-start: true,
  check-figures: true,
  check-links: true,
  check-tables: true,
  vague-link-labels: _default-vague-labels,
) = {
  let findings = ()

  if check-headings {
    let headings = query(heading)
    let prev-level = 0
    for (idx, h) in headings.enumerate() {
      let page-num = h.location().page()
      let title-txt = _plain-text(h.body).trim()

      if title-txt.len() == 0 {
        findings.push((
          rule: "UA-HDG-EMPTY",
          severity: "error",
          page: page-num,
          element: "heading (level " + str(h.level) + ")",
          message: "Heading has empty visible text (WCAG 2.4.6 / Matterhorn 14-007).",
        ))
      }

      if idx == 0 and require-h1-start and h.level > 1 {
        findings.push((
          rule: "UA-HDG-START",
          severity: "warning",
          page: page-num,
          element: "heading (level " + str(h.level) + ")",
          message: "First document heading starts at level " + str(h.level) + " instead of level 1.",
        ))
      } else if prev-level > 0 and h.level > prev-level + 1 {
        findings.push((
          rule: "UA-HDG-SKIP",
          severity: "error",
          page: page-num,
          element: "heading \"" + title-txt + "\"",
          message: "Skipped heading level from H" + str(prev-level) + " directly to H" + str(h.level) + " (Matterhorn 14-003).",
        ))
      }
      prev-level = h.level
    }
  }

  if check-figures {
    for fig in query(figure) {
      let page-num = fig.location().page()
      let has-alt = fig.alt != none and fig.alt.trim().len() > 0
      if not has-alt {
        let cap-txt = if fig.caption != none { _plain-text(fig.caption.body).trim() } else { "uncaptioned" }
        findings.push((
          rule: "UA-FIG-ALT",
          severity: "error",
          page: page-num,
          element: "figure (" + cap-txt + ")",
          message: "Figure is missing `alt` description for assistive technology (WCAG 1.1.1 / Matterhorn 13-004).",
        ))
      }
    }
  }

  if check-links {
    let lowered-vague = vague-link-labels.map(s => lower(s.trim()))
    for lnk in query(link) {
      let page-num = lnk.location().page()
      let body-txt = _plain-text(lnk.body).trim()
      let lower-body = lower(body-txt)
      let dest-str = if type(lnk.dest) == str { lnk.dest } else { "" }

      if body-txt.len() == 0 {
        findings.push((
          rule: "UA-LNK-EMPTY",
          severity: "error",
          page: page-num,
          element: "link",
          message: "Link has no accessible label text (WCAG 2.4.4).",
        ))
      } else if lower-body in lowered-vague {
        findings.push((
          rule: "UA-LNK-VAGUE",
          severity: "warning",
          page: page-num,
          element: "link \"" + body-txt + "\"",
          message: "Ambiguous link text \"" + body-txt + "\"; describe the destination instead (WCAG 2.4.4).",
        ))
      } else if dest-str.len() > 0 and body-txt == dest-str and (dest-str.starts-with("http://") or dest-str.starts-with("https://")) {
        findings.push((
          rule: "UA-LNK-RAWURL",
          severity: "warning",
          page: page-num,
          element: "link",
          message: "Raw URL exposed as link text (\"" + dest-str + "\"); prefer descriptive anchor text.",
        ))
      }
    }
  }

  if check-tables {
    for tbl in query(table) {
      let page-num = tbl.location().page()
      let has-header = tbl.children.any(c => c.func() == table.header)
      if not has-header {
        findings.push((
          rule: "UA-TBL-HDR",
          severity: "warning",
          page: page-num,
          element: "table",
          message: "Table does not declare `table.header(...)` cells for screen-reader column context (Matterhorn 15-005).",
        ))
      }
    }
  }

  findings
}

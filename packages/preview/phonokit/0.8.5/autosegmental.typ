#import "@preview/cetz:0.5.3"
#import "ipa.typ": ipa, tone-letters, tone-runs
#import "_config.typ": phonokit-font

#let autoseg(
  segments,
  features: (),
  links: (),
  delinks: (),
  spacing: 1.5,
  arrow: false,
  tone: false,
  highlight: (),
  float: (),
  multilinks: (),
  baseline: 40%,
  gloss: "",
  dash: "dashed",
) = {
  // Positions are 0-based. A position outside the segments used to fail with
  // a CeTZ message ("Unknown element 'n9'") or, in delinks, highlight, float
  // and multilinks, to be ignored silently.
  let n = segments.len()
  if features.len() > n {
    panic(
      "autoseg(): " + str(features.len()) + " features but " + str(n)
        + " segments. Give at most one feature per segment (\"\" for none).",
    )
  }
  let pos-ok(p) = type(p) == int and p >= 0 and p < n
  let check-pos(arg, p) = {
    if not pos-ok(p) {
      panic(
        "autoseg(): " + arg + " refers to position " + repr(p) + ", but there are " + str(n)
          + " segments (positions 0 to " + str(n - 1) + ").",
      )
    }
  }
  // A feature position, optionally with a branch: 2 or (2, 1)
  let check-feat(arg, idx) = {
    let (p, sub) = if type(idx) == array { (idx.at(0), idx.at(1, default: none)) } else { (idx, none) }
    check-pos(arg, p)
    // A link from an empty slot drew a line that started from nothing
    if features.at(p, default: "") in ("", ()) {
      panic(
        "autoseg(): " + arg + " refers to position " + str(p)
          + ", which has no feature. Give it one in `features`, or use another position.",
      )
    }
    if sub != none {
      let f = features.at(p, default: "")
      let branches = if type(f) == array { f.len() } else { 1 }
      if type(sub) != int or sub < 0 or sub >= branches {
        panic(
          "autoseg(): " + arg + " refers to " + repr(idx) + ", but position " + str(p) + " has "
            + str(branches) + " feature(s) (branches 0 to " + str(branches - 1) + ").",
        )
      }
    }
  }
  for link in links {
    let (src, dest) = if type(link) == dictionary {
      (link.at("from", default: 0), link.at("to", default: 0))
    } else { (link.at(0), link.at(1)) }
    check-feat("links", src)
    check-pos("links", if type(dest) == array { dest.at(0) } else { dest })
  }
  for d in delinks {
    check-feat("delinks", d.at(0))
    check-pos("delinks", if type(d.at(1)) == array { d.at(1).at(0) } else { d.at(1) })
  }
  for h in highlight { check-feat("highlight", h) }
  for f in float { check-pos("float", f) }
  for entry in multilinks {
    check-feat("multilinks", entry.at(0))
    for p in entry.at(1) { check-pos("multilinks", p) }
  }

  // Tier labels are plain text, but tone commands give Chao letters: "\tone{51}" → ˥˩
  let to-label(f) = if type(f) == str { tone-letters(f) } else { f }
  let features = features.map(f => if type(f) == array { f.map(to-label) } else { to-label(f) })

  box(inset: 1.2em, baseline: baseline, cetz.canvas({
    import cetz.draw: *

    // Coordinate positions depend on whether we're drawing tones or features
    let seg-y = if tone { 0 } else { 0.8 }
    let feat-y = if tone { 0.8 } else { 0 }
    let gloss-y = if tone { -0.8 } else { 1.6 }
    let seg-anchor-dir = if tone { "north" } else { "south" }
    let feat-anchor-dir = if tone { "south" } else { "north" }
    let gloss-anchor-dir = if tone { "north" } else { "south" }

    for (i, seg) in segments.enumerate() {
      let feat = features.at(i, default: "")
      let x = i * spacing

      // Check if this position is part of a multilink (skip normal drawing if so)
      let is-multilinked = multilinks.any(entry => {
        let tone-spec = entry.at(0)
        let tone-pos = if type(tone-spec) == array { tone-spec.at(0) } else { tone-spec }
        tone-pos == i
      })

      // Handle multiple tones/features as an array (for branching)
      let feat-array = if type(feat) == array { feat } else { (feat,) }
      let num-feats = feat-array.len()

      group(name: "n" + str(i), {
        // 3. Labels (segment)
        // Use horizon alignment to ensure consistent baseline across all segments
        content((x, seg-y), padding: 0.1, anchor: seg-anchor-dir, box(height: 1em, align(horizon, context text(
          font: phonokit-font.get(),
          ipa(seg),
        ))))

        // Process each tone/feature (creates branching for multiple tones)
        // Skip if this position is multilinked (will be drawn by multilink code)
        for (j, f) in feat-array.enumerate() {
          if f != "" and not is-multilinked {
            // Calculate horizontal offset for multiple tones
            let x-offset = if num-feats > 1 { (j - (num-feats - 1) / 2) * 0.6 } else { 0 }
            let feat-x = x + x-offset

            // 1. Draw the vertical stem if not floating
            if i not in float {
              line((feat-x, feat-y), (x, seg-y), stroke: 0.05em, name: "stem" + str(j))
            }

            // 2. Feature/tone label with optional circle highlight
            // Check if this specific tone should be highlighted
            let should-highlight = tone and (i in highlight or (i, j) in highlight)
            let box-stroke = if should-highlight { 0.05em + black } else { none }
            content((feat-x, feat-y), padding: 0.1, anchor: feat-anchor-dir, box(
              stroke: box-stroke,
              inset: 0.15em,
              radius: 100%,
              width: 1.2em,
              height: 1.2em,
              align(center + horizon, context tone-runs(text(font: phonokit-font.get(), f))),
            ))

            // Create anchor for this specific tone (for sub-indexing in links)
            anchor("feat" + str(j), (feat-x, feat-y))
          }
        }

        // 3. Anchors for association lines (center position and segment)
        anchor("seg", (x, seg-y))
        anchor("feat", (x, feat-y))
      })
    }

    // 4. Draw the spreading links
    for link in links {
      // A link is either a (src, dest) tuple, which uses the global `arrow` and
      // `dash`, or a dictionary (from:, to:, arrow:, dash:) that overrides them
      let (src, dest, link-arrow, link-dash) = if type(link) == dictionary {
        let unknown = link.keys().filter(k => k not in ("from", "to", "arrow", "dash"))
        assert(unknown.len() == 0, message: "autoseg: unknown key(s) in link: " + unknown.join(", "))
        assert("from" in link and "to" in link, message: "autoseg: a link dictionary needs `from` and `to`")
        (link.from, link.to, link.at("arrow", default: arrow), link.at("dash", default: dash))
      } else {
        (link.at(0), link.at(1), arrow, dash)
      }

      // Parse src and dest - can be int or (pos, sub) tuple for targeting specific tones
      let parse-index = idx => {
        if type(idx) == array {
          (pos: idx.at(0), sub: idx.at(1))
        } else {
          (pos: idx, sub: none)
        }
      }

      let src-parsed = parse-index(src)
      let dest-parsed = parse-index(dest)

      // Build anchor names with optional sub-index
      let get-anchor = (parsed, tier) => {
        let base = "n" + str(parsed.pos)
        if tier == "feat" and parsed.sub != none {
          base + ".feat" + str(parsed.sub)
        } else if tier == "feat" {
          base + ".feat"
        } else {
          base + ".seg"
        }
      }

      // A multilinked tone is drawn at the midpoint of its segments, not in its
      // own column, so a link from it must start there too
      let src-multilink = multilinks.find(entry => {
        let tone-spec = entry.at(0)
        let tone-pos = if type(tone-spec) == array { tone-spec.at(0) } else { tone-spec }
        tone-pos == src-parsed.pos
      })

      // Both modes: link from feature/tone[src] to segment[dest]
      let start-anchor = if src-multilink != none {
        let seg-positions = src-multilink.at(1)
        (((calc.min(..seg-positions) + calc.max(..seg-positions)) / 2) * spacing, feat-y)
      } else {
        get-anchor(src-parsed, "feat")
      }
      let end-anchor = get-anchor(dest-parsed, "seg")

      // Draw the association line
      let link-stroke = if link-dash == "solid" { (thickness: 0.05em) } else { (dash: link-dash, thickness: 0.05em) }
      line(start-anchor, end-anchor, stroke: link-stroke)

      if link-arrow {
        // Arrow points from feature/tone toward segment
        line(start-anchor, end-anchor, stroke: (thickness: 0em), mark: (end: "stealth"), fill: black)
      }
    }

    // 5. Draw multi-linked tones (shared tones positioned between segments)
    for entry in multilinks {
      let (tone-spec, seg-positions) = entry

      // Parse tone specification (can be index or (pos, sub))
      let tone-parsed = if type(tone-spec) == array {
        (pos: tone-spec.at(0), sub: tone-spec.at(1))
      } else {
        (pos: tone-spec, sub: none)
      }

      // Calculate midpoint position for the tone
      let min-seg = calc.min(..seg-positions)
      let max-seg = calc.max(..seg-positions)
      let mid-x = ((min-seg + max-seg) / 2) * spacing

      // Get the tone text
      let tone-feat = features.at(tone-parsed.pos, default: "")
      let tone-array = if type(tone-feat) == array { tone-feat } else { (tone-feat,) }
      let tone-text = if tone-parsed.sub != none {
        tone-array.at(tone-parsed.sub)
      } else {
        if type(tone-feat) == array { tone-feat.join(" ") } else { tone-feat }
      }

      // Draw the tone at midpoint
      let box-stroke = if tone and (tone-parsed.pos in highlight or (tone-parsed.pos, tone-parsed.sub) in highlight) {
        0.05em + black
      } else {
        none
      }
      content((mid-x, feat-y), padding: 0.1, anchor: feat-anchor-dir, box(
        stroke: box-stroke,
        inset: 0.15em,
        radius: 100%,
        width: 1.2em,
        height: 1.2em,
        align(center + horizon, context tone-runs(text(font: phonokit-font.get(), tone-text))),
      ))

      // Draw solid lines to each segment (no arrows, no dashes)
      for seg-pos in seg-positions {
        let seg-x = seg-pos * spacing
        line((mid-x, feat-y), (seg-x, seg-y), stroke: 0.05em)
      }
    }

    // 6. Draw delinks on association lines (drawn after multilinks to be on top)
    for (src, dest) in delinks {
      // Parse src and dest - can be int or (pos, sub) tuple
      let parse-index = idx => {
        if type(idx) == array {
          (pos: idx.at(0), sub: idx.at(1))
        } else {
          (pos: idx, sub: none)
        }
      }

      let src-parsed = parse-index(src)
      let dest-parsed = parse-index(dest)

      // Calculate dest position
      let dest-x = dest-parsed.pos * spacing

      // Check if source is multilinked
      let is-multilinked = multilinks.any(entry => {
        let tone-spec = entry.at(0)
        let tone-pos = if type(tone-spec) == array { tone-spec.at(0) } else { tone-spec }
        tone-pos == src-parsed.pos
      })

      let src-feat-x = if is-multilinked {
        // Find the multilink entry for this source
        let multilink-entry = multilinks.find(entry => {
          let tone-spec = entry.at(0)
          let tone-pos = if type(tone-spec) == array { tone-spec.at(0) } else { tone-spec }
          tone-pos == src-parsed.pos
        })
        let seg-positions = multilink-entry.at(1)
        let min-seg = calc.min(..seg-positions)
        let max-seg = calc.max(..seg-positions)
        ((min-seg + max-seg) / 2) * spacing
      } else {
        // Regular tone or branching tone
        let src-x = src-parsed.pos * spacing
        let src-feat = features.at(src-parsed.pos, default: "")
        let src-feat-array = if type(src-feat) == array { src-feat } else { (src-feat,) }
        let num-src-feats = src-feat-array.len()

        let src-x-offset = if num-src-feats > 1 and src-parsed.sub != none {
          (src-parsed.sub - (num-src-feats - 1) / 2) * 0.6
        } else {
          0
        }
        src-x + src-x-offset
      }

      // Calculate midpoint for delink marks
      let mid-x = (src-feat-x + dest-x) / 2
      let mid-y = (seg-y + feat-y) / 2

      // Draw the delink marks (two parallel lines perpendicular to the association line)
      // Calculate the direction vector and its perpendicular
      let dx = dest-x - src-feat-x
      let dy = seg-y - feat-y
      let length = calc.sqrt(dx * dx + dy * dy)

      // Normalized direction
      let dir-x = dx / length
      let dir-y = dy / length

      // Perpendicular direction (rotate 90 degrees)
      let perp-x = -dir-y
      let perp-y = dir-x

      let offset = 0.15
      let spacing-offset = 0.06

      // First delink line (closer to tone)
      let p1-start = (
        mid-x - offset * perp-x - spacing-offset * dir-x,
        mid-y - offset * perp-y - spacing-offset * dir-y,
      )
      let p1-end = (mid-x + offset * perp-x - spacing-offset * dir-x, mid-y + offset * perp-y - spacing-offset * dir-y)

      // Second delink line (closer to segment)
      let p2-start = (
        mid-x - offset * perp-x + spacing-offset * dir-x,
        mid-y - offset * perp-y + spacing-offset * dir-y,
      )
      let p2-end = (mid-x + offset * perp-x + spacing-offset * dir-x, mid-y + offset * perp-y + spacing-offset * dir-y)

      line(p1-start, p1-end, stroke: 0.05em)
      line(p2-start, p2-end, stroke: 0.05em)
    }

    // 7. Draw gloss (if provided)
    if gloss != "" and gloss != () {
      // Calculate center of the entire representation
      let center-x = ((segments.len() - 1) / 2) * spacing
      // Use fixed-height box to ensure consistent baseline alignment across autoseg instances
      content((center-x, gloss-y), padding: 0.1, anchor: gloss-anchor-dir, box(height: 1em, align(horizon, context text(size: 0.9em, font: phonokit-font.get(), gloss))))
    }
  }))
}

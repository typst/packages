// Built-in presets and direct `liquid-glass-studio` JSON Preset importer (with v1 migrations).

/// Base defaults matching `liquid-glass-studio` (src/Controls.tsx).
#let default-style = (
  radius: 50%,
  smoothing: 100%,
  merge-rate: 0.05,
  blur: 1,
  blur-edge: true,
  ref-thickness: 20.0,
  ref-distance: 0.05,
  ref-factor: 1.4,
  dispersion: 7.0,
  tint: rgb(255, 255, 255, 0%),
  fresnel-range: 30.0,
  fresnel-hardness: 20%,
  fresnel-factor: 20%,
  glare-angle: 0deg,
  glare-range: 30.0,
  glare-hardness: 20%,
  glare-convergence: 50%,
  glare-opposite: 80%,
  glare-factor: 90%,
  dark-edge-width: 1.0,
  dark-edge-factor: 60%,
  dark-edge-softness: 0.0,
  dark-edge-fade: 67%,
  dark-edge-range: 75%,
  dark-edge-lighting: 25%,
  shadow-expand: 25.0,
  shadow-factor: 15%,
  shadow-offset: (0pt, 10pt),
)

/// Curated built-in presets for common Typst publication use-cases.
#let presets = (
  clear: (
    blur: 1,
    blur-edge: true,
    ref-thickness: 22.0,
    ref-distance: 0.055,
    ref-factor: 1.45,
    dispersion: 10.0,
    tint: rgb(255, 255, 255, 0%),
    glare-factor: 95%,
    dark-edge-factor: 55%,
  ),
  frosted: (
    blur: 16,
    blur-edge: true,
    ref-thickness: 18.0,
    ref-distance: 0.05,
    ref-factor: 1.4,
    dispersion: 7.0,
    tint: rgb(255, 255, 255, 16%),
    glare-factor: 85%,
    dark-edge-factor: 55%,
  ),
  dark-ios27: (
    blur: 14,
    blur-edge: true,
    ref-thickness: 20.0,
    ref-distance: 0.05,
    ref-factor: 1.42,
    dispersion: 8.0,
    tint: rgb(255, 255, 255, 8%),
    glare-factor: 90%,
    dark-edge-width: 1.2,
    dark-edge-factor: 80%,
    dark-edge-range: 78%,
    dark-edge-fade: 62%,
  ),
  subtle: (
    blur: 22,
    blur-edge: true,
    ref-thickness: 14.0,
    ref-distance: 0.035,
    ref-factor: 1.32,
    dispersion: 4.0,
    tint: rgb(255, 255, 255, 24%),
    glare-factor: 65%,
    fresnel-factor: 15%,
    dark-edge-factor: 38%,
    shadow-factor: 12%,
  ),
  // Proportionally scaled optics for compact Apple HIG UI chrome (24-44pt pills, toolbars, circular buttons).
  control: (
    blur: 2,
    blur-edge: true,
    ref-thickness: 12.0,
    ref-distance: 0.036,
    ref-factor: 1.42,
    dispersion: 9.0,
    tint: rgb(255, 255, 255, 8%),
    fresnel-range: 20.0,
    fresnel-factor: 28%,
    glare-angle: -35deg,
    glare-range: 20.0,
    glare-factor: 90%,
    dark-edge-width: 0.7,
    dark-edge-factor: 22%,
    dark-edge-range: 48%,
    dark-edge-fade: 70%,
    shadow-expand: 12.0,
    shadow-factor: 13%,
    shadow-offset: (0pt, 4pt),
  ),
)

/// Normalize either a Typst preset dictionary OR a raw JSON dictionary exported by
/// `liquid-glass-studio` (`{ version, timestamp, controls: { ... } }`), applying the
/// exact backward-compatibility migrations from `src/utils/presetUtils.ts`.
#let normalize-preset(raw) = {
  if raw == none {
    return (:)
  }
  // Detect liquid-glass-studio export envelope `{ version, controls }`
  if type(raw) == dictionary and "controls" in raw and type(raw.controls) == dictionary {
    let c = raw.controls
    let out = (:)

    if "shapeRadius" in c { out.radius = c.shapeRadius * 1% }
    if "shapeSmoothing" in c { out.smoothing = c.shapeSmoothing * 1% } else { out.smoothing = 100% }
    if "mergeRate" in c { out.merge-rate = float(c.mergeRate) }
    if "blurRadius" in c { out.blur = int(c.blurRadius) }
    if "blurEdge" in c { out.blur-edge = c.blurEdge == true }
    if "refThickness" in c { out.ref-thickness = float(c.refThickness) }
    if "refDistance" in c { out.ref-distance = float(c.refDistance) }
    if "refFactor" in c { out.ref-factor = float(c.refFactor) }
    if "refDispersion" in c { out.dispersion = float(c.refDispersion) }

    if "tint" in c and type(c.tint) == dictionary {
      let t = c.tint
      let r = calc.clamp(int(t.at("r", default: 255)), 0, 255)
      let g = calc.clamp(int(t.at("g", default: 255)), 0, 255)
      let b = calc.clamp(int(t.at("b", default: 255)), 0, 255)
      let a = calc.clamp(float(t.at("a", default: 0.0)), 0.0, 1.0)
      out.tint = rgb(r, g, b, int(calc.round(a * 100)) * 1%)
    }

    if "refFresnelRange" in c { out.fresnel-range = float(c.refFresnelRange) }
    if "refFresnelHardness" in c { out.fresnel-hardness = float(c.refFresnelHardness) * 1% }
    if "refFresnelFactor" in c { out.fresnel-factor = float(c.refFresnelFactor) * 1% }

    if "glareAngle" in c { out.glare-angle = float(c.glareAngle) * 1deg }
    if "glareRange" in c { out.glare-range = float(c.glareRange) }
    if "glareHardness" in c { out.glare-hardness = float(c.glareHardness) * 1% }
    if "glareConvergence" in c { out.glare-convergence = float(c.glareConvergence) * 1% }
    if "glareOppositeFactor" in c { out.glare-opposite = float(c.glareOppositeFactor) * 1% }
    if "glareFactor" in c { out.glare-factor = float(c.glareFactor) * 1% }

    // Legacy migration: darkEdgeTransition -> darkEdgeRange + darkEdgeFade
    let transition = float(c.at("darkEdgeTransition", default: 50.0))
    let coverage = float(c.at("darkEdgeRange", default: 50.0 + transition / 2.0))
    let fade = float(c.at(
      "darkEdgeFade",
      default: calc.min(100.0, transition / calc.max(coverage, 0.0001) * 100.0),
    ))
    out.dark-edge-width = float(c.at("darkEdgeWidth", default: 1.0))
    out.dark-edge-factor = float(c.at("darkEdgeFactor", default: 0.0)) * 1%
    out.dark-edge-softness = float(c.at("darkEdgeSoftness", default: 0.0))
    out.dark-edge-range = coverage * 1%
    out.dark-edge-fade = fade * 1%
    out.dark-edge-lighting = float(c.at("darkEdgeLighting", default: 25.0)) * 1%

    if "shadowExpand" in c { out.shadow-expand = float(c.shadowExpand) }
    if "shadowFactor" in c { out.shadow-factor = float(c.shadowFactor) * 1% }
    if "shadowPosition" in c and type(c.shadowPosition) == dictionary {
      // Studio uses Y-up for shadowPosition (default y=-10 means shadow shifts down by 10).
      // Convert to Typst Y-down offset (+dy shifts down).
      let sx = float(c.shadowPosition.at("x", default: 0.0))
      let sy = float(c.shadowPosition.at("y", default: -10.0))
      out.shadow-offset = (sx * 1pt, (-sy) * 1pt)
    }
    return out
  }
  raw
}

/// Merge defaults -> preset -> explicit user overrides (skipping `auto` / `none` overrides).
#let resolve-style(preset, overrides) = {
  let merged = default-style
  let p = normalize-preset(preset)
  for (k, v) in p {
    merged.insert(k, v)
  }
  for (k, v) in overrides {
    if v != auto {
      merged.insert(k, v)
    }
  }
  merged
}

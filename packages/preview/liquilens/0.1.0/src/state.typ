// Canvas / container backdrop state, WASM `plugin.transition` snapshots, and 2-Pass protocol.

#import "protocol.typ": encode-procedural-backdrop, fit-to-id

#let lg-plugin = plugin("../assets/liquid-glass.wasm")

/// Page-level canvas state set by `#show: glass-canvas(...)`.
#let lg-canvas-state = state("lg-canvas", none)

/// Scoped local container state set by `#glass-box(...)`.
#let lg-box-state = state("lg-box", none)

/// Parse optional CLI overrides:
/// - `--input lg-pass=bg`        -> Pass 1 (hide glass overlays to capture real page backdrop)
/// - `--input lg-bg=path-{p}.png`-> Pass 2 (load captured page PNG per page via `loader`)
/// - `--input lg-ppi=300`        -> Global PPI override (draft vs print)
#let cli-pass-mode() = sys.inputs.at("lg-pass", default: none)
#let cli-bg-pattern() = sys.inputs.at("lg-bg", default: none)
#let cli-ppi-override() = {
  let raw = sys.inputs.at("lg-ppi", default: none)
  if raw == none { none } else { float(raw) }
}

/// Build a transitioned WASM plugin handle holding the decoded backdrop in linear memory.
/// Because `plugin.transition` is pure, Typst's `comemo` caches the snapshot across cards.
#let transition-backdrop(background, fit: "cover") = {
  if background == none {
    none
  } else if type(background) == bytes {
    plugin.transition(lg-plugin.load_backdrop, background, bytes((fit-to-id(fit),)))
  } else {
    plugin.transition(lg-plugin.load_procedural, encode-procedural-backdrop(background))
  }
}

/// Render a Typst-native visual backdrop matching `background` for the page/container background layer.
#let render-typst-backdrop(background, fit: "cover", width: 100%, height: 100%) = {
  if background == none {
    none
  } else if type(background) == bytes {
    pdf.artifact(image(background, width: width, height: height, fit: fit))
  } else if type(background) == color or type(background) == gradient {
    rect(width: width, height: height, fill: background, stroke: none)
  } else if background == "grid" {
    // 20pt checkerboard matching liquid-glass-studio bgType=0 (bottom-up origin)
    let pat = tiling(size: (40pt, 40pt), relative: "self")[
      #place(rect(width: 40pt, height: 40pt, fill: white, stroke: none))
      #place(dx: 20pt, dy: 0pt, rect(width: 20pt, height: 20pt, fill: luma(191), stroke: none))
      #place(dx: 0pt, dy: 20pt, rect(width: 20pt, height: 20pt, fill: luma(191), stroke: none))
    ]
    scale(y: -100%, reflow: true, rect(width: width, height: height, fill: pat, stroke: none))
  } else if background == "half" {
    box(width: width, height: height)[
      #place(top + left, rect(width: 100%, height: 50%, fill: luma(230), stroke: none))
      #place(bottom + left, rect(width: 100%, height: 50%, fill: luma(77), stroke: none))
    ]
  } else if background == "bars" {
    // 10pt stripes matching liquid-glass-studio bgType=1 (bottom-up global origin: 0..10 black, 10..20 white)
    let hbars = tiling(size: (20pt, 20pt), relative: "self")[
      #place(rect(width: 20pt, height: 10pt, fill: black, stroke: none))
      #place(dy: 10pt, rect(width: 20pt, height: 10pt, fill: white, stroke: none))
    ]
    let vbars = tiling(size: (20pt, 20pt), relative: "self")[
      #place(rect(width: 10pt, height: 20pt, fill: black, stroke: none))
      #place(dx: 10pt, rect(width: 10pt, height: 20pt, fill: white, stroke: none))
    ]
    box(width: width, height: height, clip: true)[
      #place(top + left, scale(y: -100%, reflow: true, rect(width: width, height: height, fill: hbars, stroke: none)))
      #place(bottom + right, box(width: 50%, height: 50%, clip: true)[
        #place(top + left, dx: -100%, rect(width: 200%, height: 100%, fill: vbars, stroke: none))
      ])
      #place(top + right, rect(width: 50%, height: 50%, fill: white, stroke: none))
      #place(bottom + left, rect(width: 50%, height: 50%, fill: black, stroke: none))
    ]
  } else {
    none
  }
}

/// Page-level Liquid Glass canvas show-rule.
///
/// ```typst
/// #show: glass-canvas(
///   background: read("wallpaper.webp", encoding: none),
///   fit: "cover",
///   ppi: 144,
/// )
/// ```
/// For Tier 2 (2-Pass arbitrary Typst text/math backdrop):
/// pass `loader: p => read(p, encoding: none)`.
#let glass-canvas(
  background: none,
  fit: "cover",
  ppi: 144,
  loader: none,
) = body => {
  let pass-mode = cli-pass-mode()
  let bg-pattern = cli-bg-pattern()
  let effective-ppi = {
    let ov = cli-ppi-override()
    if ov != none { ov } else { float(ppi) }
  }
  let handle = if bg-pattern == none and background != none {
    transition-backdrop(background, fit: fit)
  } else {
    none
  }

  let canvas-bg = if background != none {
    render-typst-backdrop(background, fit: fit)
  } else {
    auto
  }

  set page(background: canvas-bg) if canvas-bg != auto
  lg-canvas-state.update((
    handle: handle,
    ppi: effective-ppi,
    pass-mode: pass-mode,
    bg-pattern: bg-pattern,
    loader: loader,
    fit: fit,
    has-backdrop: handle != none or (bg-pattern != none and loader != none),
  ))
  body
}

/// Scoped local container with its own backdrop (image bytes, gradient, color, or procedural).
/// Nested `#liquid-glass` / `#glass-group` automatically align to the box's origin & dimensions.
#let glass-box(
  width: 100%,
  height: auto,
  radius: 0pt,
  inset: 0pt,
  background: none,
  fit: "cover",
  ppi: auto,
  body,
) = {
  let handle = transition-backdrop(background, fit: fit)
  layout(avail => context {
    let canvas = lg-canvas-state.get()
    let prev-box = lg-box-state.get()
    let resolved-ppi = if ppi != auto {
      float(ppi)
    } else if cli-ppi-override() != none {
      cli-ppi-override()
    } else if canvas != none {
      canvas.ppi
    } else {
      144.0
    }
    let w = if width == auto {
      avail.width
    } else if type(width) == ratio {
      avail.width * (width / 100%)
    } else {
      width.to-absolute()
    }
    let inner-sz = if height == auto {
      measure(width: w - 2 * inset.to-absolute(), body)
    } else {
      none
    }
    let h = if height == auto {
      inner-sz.height + 2 * inset.to-absolute()
    } else if type(height) == ratio {
      avail.height * (height / 100%)
    } else {
      height.to-absolute()
    }

    box(width: w, height: h, radius: radius, clip: radius > 0pt)[
      #if background != none {
        place(top + left, render-typst-backdrop(background, fit: fit, width: w, height: h))
      }
      #context {
        let origin = here().position()
        lg-box-state.update((
          handle: handle,
          ppi: resolved-ppi,
          origin-x: origin.x.pt(),
          origin-y: origin.y.pt(),
          width: w.pt(),
          height: h.pt(),
          has-backdrop: handle != none,
        ))
        place(top + left, box(width: w, height: h, inset: inset, body))
        lg-box-state.update(prev-box)
      }
    ]
  })
}

/// Resolve the active backdrop handle, coordinate space, and effective PPI inside `context`.
#let resolve-backdrop-context(ppi-override: auto) = {
  let box-ctx = lg-box-state.get()
  let canvas-ctx = lg-canvas-state.get()
  let pass-mode = cli-pass-mode()
  let bg-pattern = cli-bg-pattern()
  let cli-ppi = cli-ppi-override()

  let effective-ppi = if ppi-override != auto {
    float(ppi-override)
  } else if cli-ppi != none {
    cli-ppi
  } else if box-ctx != none {
    box-ctx.ppi
  } else if canvas-ctx != none {
    canvas-ctx.ppi
  } else {
    144.0
  }

  // Scoped glass-box takes precedence over page canvas (unless 2-pass page capture is explicitly requested)
  if box-ctx != none and box-ctx.has-backdrop and bg-pattern == none {
    return (
      pass-mode: pass-mode,
      has-backdrop: true,
      handle: box-ctx.handle,
      origin-x: box-ctx.origin-x,
      origin-y: box-ctx.origin-y,
      space-w: box-ctx.width,
      space-h: box-ctx.height,
      ppi: effective-ppi,
    )
  }

  // Tier 2: 2-Pass captured page PNG via user loader closure
  if bg-pattern != none and canvas-ctx != none and canvas-ctx.loader != none {
    let pg = here().page()
    let path = bg-pattern.replace("{p}", str(pg))
    let img-bytes = (canvas-ctx.loader)(path)
    let handle = plugin.transition(lg-plugin.load_backdrop, img-bytes, bytes((0,)))
    let pw = if page.width == auto { 0.0 } else { page.width.to-absolute().pt() }
    let ph = if page.height == auto { 0.0 } else { page.height.to-absolute().pt() }
    return (
      pass-mode: pass-mode,
      has-backdrop: true,
      handle: handle,
      origin-x: 0.0,
      origin-y: 0.0,
      space-w: pw,
      space-h: ph,
      ppi: effective-ppi,
    )
  }

  // Tier 1: Page-level glass-canvas
  if canvas-ctx != none and canvas-ctx.has-backdrop {
    let pw = if page.width == auto { 0.0 } else { page.width.to-absolute().pt() }
    let ph = if page.height == auto { 0.0 } else { page.height.to-absolute().pt() }
    return (
      pass-mode: pass-mode,
      has-backdrop: true,
      handle: canvas-ctx.handle,
      origin-x: 0.0,
      origin-y: 0.0,
      space-w: pw,
      space-h: ph,
      ppi: effective-ppi,
    )
  }

  // Tier 3: No declared backdrop -> pure vector fallback
  (
    pass-mode: pass-mode,
    has-backdrop: false,
    handle: none,
    origin-x: 0.0,
    origin-y: 0.0,
    space-w: 0.0,
    space-h: 0.0,
    ppi: effective-ppi,
  )
}

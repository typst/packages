#import "logic.typ": eval-premises, parse-prop, regions2, validate-step
#import "render.typ": (
  build-label, build-mark, cetz, fmt-prop, maybe-hide, maybe-hide-draw, render-canvas, resolve-shade, venn-args,
  venn2, with-locale,
)

#let render-proposition(
  parsed,
  shaded,
  marks,
  name: none,
  hidden: false,
  shade: auto,
  mark: $crossmark$,
  mark-bg: none,
  label-offset: 0.8,
  frame: auto,
  venn-style: (:),
  label-style: (:),
  mark-style: (:),
) = {
  import cetz.draw: content, copy-anchors, get-ctx, group
  get-ctx(ctx => {
    let unit = ctx.length
    let shade-paint = resolve-shade(shade, ctx)
    let fills = shaded.map(k => (k + "-fill", shade-paint)).to-dict()
    let args = venn-args(venn-style, fills, frame: frame, frame-key: "not-ab-stroke")
    let mark-body = build-mark(mark, unit, mark-style, mark-bg)

    group(name: name, {
      maybe-hide-draw(hidden, {
        venn2(name: "venn", ..args)
        content((rel: (-label-offset, 0), to: "venn.a"), anchor: "east", build-label(parsed.subj, unit, label-style))
        content((rel: (label-offset, 0), to: "venn.b"), anchor: "west", build-label(parsed.pred, unit, label-style))
        for m in marks { content("venn." + m.at(0), mark-body) }
      })
      copy-anchors("venn")
    })
  })
}

/// Draw a categorical proposition directly inside a CeTZ canvas.
///
/// This is the CeTZ-level drawing primitive behind `proposition`, useful when
/// composing Venn diagrams with custom CeTZ annotations, arrows, or layouts.
/// Text sizes scale with the enclosing canvas's `length`, and `shade: auto`
/// inherits the active CeTZ stroke paint. Passing `name` forwards all `venn2`
/// region anchors (e.g. `"v.a"`, `"v.b"`, `"v.ab"`).
///
/// ```example
/// #cetz.canvas({
///   draw-proposition("MAP", name: "p")
///   cetz.draw.line((0, 2), "p.a")
/// })
/// ```
///
/// - prop (str): Proposition code matching `^[A-Z][AEIO][A-Z]$`, e.g. `"MAP"`.
/// - name (str, none): Optional CeTZ element name exposing `venn2` anchors.
/// - step (int, none): Animation step (`none` for complete, `0` for empty circles, `1` for shading/marks, `< 0` hidden with preserved bounds).
/// - shade (auto, color, gradient, tiling, none): Fill for regions asserted to be empty. `auto` inherits the active CeTZ stroke paint.
/// - mark (content): Content marking a non-empty region.
/// - mark-bg (color, gradient, tiling, none): Optional background behind `mark`.
/// - label-offset (number): Offset of term labels from their region anchors, in canvas units.
/// - frame (auto, bool, stroke, none): Outer rectangle border.
/// - venn-style (dictionary): Style attributes forwarded to `venn2`.
/// - label-style (dictionary): Text style for term labels.
/// - mark-style (dictionary): Text style for `mark`.
#let draw-proposition(
  prop,
  name: none,
  step: none,
  shade: auto,
  mark: $crossmark$,
  mark-bg: none,
  label-offset: 0.8,
  frame: auto,
  venn-style: (:),
  label-style: (:),
  mark-style: (:),
) = {
  validate-step(step)
  let hidden(min-step) = step != none and step < min-step
  let parsed = parse-prop(prop)
  let slot-of(term) = if term == parsed.subj { "a" } else { "b" }

  let active-premises = if not hidden(1) { (parsed,) } else { () }
  let (shaded, marks) = eval-premises(active-premises, regions2, slot-of)

  render-proposition(
    parsed,
    shaded,
    marks,
    name: name,
    hidden: hidden(0),
    shade: shade,
    mark: mark,
    mark-bg: mark-bg,
    label-offset: label-offset,
    frame: frame,
    venn-style: venn-style,
    label-style: label-style,
    mark-style: mark-style,
  )
}

/// Draw a categorical proposition as a two-circle Venn diagram.
///
/// The proposition is written as a three-letter code such as `"MAP"` or
/// `"SIP"`: subject term, copula (`A`, `E`, `I`, or `O`), and predicate term.
/// Universal propositions (`A`, `E`) shade the regions asserted to be empty;
/// particular propositions (`I`, `O`) place `mark` in the region asserted to
/// be non-empty.
///
/// Returns a dictionary `(diagram: content, formula: content)`: the Venn
/// diagram and the proposition typeset as a formula. Access fields by name or
/// destructure to place them independently.
///
/// ```example
/// #let (diagram, formula) = proposition("MAP")
/// ```
///
/// - prop (str): Proposition code matching `^[A-Z][AEIO][A-Z]$`, e.g. `"MAP"`.
/// - labels (dictionary): Content replacing term letters in the formula, e.g. `(M: [mammals])`. Only affects the formula, not the diagram.
/// - lang (str, dictionary, auto): Formula language: any built-in language tag (e.g. `"en"`, `"zh"`, `"zh-TW"`, `"ja"`, `"de"`, `"fr"`, …), a custom locale dictionary (keys `A`, `E`, `I`, `O`), or `auto` to follow `text.lang` and `text.region`.
/// - step (int, none): Animation step. `none` shows the complete proposition; `0` shows empty circles only; `1` adds shading or marks and the formula. Negative values hide content while keeping its space.
/// - length (length): Base canvas unit. Circle geometry, label offset, and internal font sizes all scale with it.
/// - shade (auto, color, gradient, tiling, none): Fill for regions asserted to be empty. `auto` (default) follows `text.fill`.
/// - mark (content): Content marking a region asserted to be non-empty.
/// - mark-bg (color, gradient, tiling, none): Optional background behind `mark`.
/// - label-offset (number): Offset of term labels from their region anchors, in canvas units.
/// - frame (auto, bool, stroke, none): Outer rectangle border. `auto` (default) or `true` follows `venn-style.stroke`; `none` or `false` hides the border; a stroke customizes it directly.
/// - venn-style (dictionary): Style attributes passed through to `venn2` (e.g. `stroke`, `fill`, `padding`). Unshaded regions and the frame are transparent by default; set `fill` or any `*-fill` key to override.
/// - label-style (dictionary): Text style for term labels.
/// - mark-style (dictionary): Text style for `mark`.
/// -> dictionary
#let proposition(
  prop,
  labels: (:),
  lang: auto,
  step: none,
  length: 1cm,
  shade: auto,
  mark: $crossmark$,
  mark-bg: none,
  label-offset: 0.8,
  frame: auto,
  venn-style: (:),
  label-style: (:),
  mark-style: (:),
) = {
  validate-step(step)
  let hidden(min-step) = step != none and step < min-step
  let parsed = parse-prop(prop)
  let slot-of(term) = if term == parsed.subj { "a" } else { "b" }

  // Step 0 shows empty circles; step 1 reveals the shading or marks.
  let active-premises = if not hidden(1) { (parsed,) } else { () }
  let (shaded, marks) = eval-premises(active-premises, regions2, slot-of)

  let diagram = render-canvas(
    length,
    hidden(0),
    render-proposition(
      parsed,
      shaded,
      marks,
      shade: shade,
      mark: mark,
      mark-bg: mark-bg,
      label-offset: label-offset,
      frame: frame,
      venn-style: venn-style,
      label-style: label-style,
      mark-style: mark-style,
    ),
  )

  let formula = with-locale(lang, locale => {
    maybe-hide(hidden(1), fmt-prop(parsed, locale, labels: labels))
  })

  (diagram: diagram, formula: formula)
}

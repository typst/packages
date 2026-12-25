#import "logic.typ": (
  check-validity, eval-import-marks, eval-premises, parse-prop, regions3, validate-step, validate-syllogism,
)
#import "render.typ": (
  build-label, build-mark, cetz, fmt-prop, maybe-hide, maybe-hide-draw, render-canvas, resolve-shade, venn-args,
  venn3, with-locale,
)

#let circle-angles = (a: 150deg, b: 30deg, c: 270deg)

// Draw position of a mark covering one or two regions. For a single region, use
// its anchor directly; for two adjacent regions, project their midpoint onto
// the dividing circle's arc so the mark sits squarely on the boundary line.
#let mark-position(regions, ctx, args, flip) = {
  if regions.len() == 1 {
    return "venn." + regions.at(0)
  }
  let (r1, r2) = regions
  let mid = ("venn." + r1, 50%, "venn." + r2)
  let k = ("a", "b", "c").find(c => (c in r1) != (c in r2))
  let style = cetz.styles.resolve(ctx.style, base: (distance: 0.75, radius: 1), root: "venn", merge: args)
  let dist = cetz.util.resolve-number(ctx, args.at(k + "-distance", default: style.distance))
  let radius = cetz.util.resolve-number(ctx, args.at(k + "-radius", default: style.radius))
  let angle = if flip { -circle-angles.at(k) } else { circle-angles.at(k) }
  ((rel: (angle, dist), to: "venn.abc"), radius, mid)
}

#let active-premises(p1, p2, step) = {
  // Step 0: no premises; step 1: major premise; step 2 and later: both.
  if step == none or step >= 2 {
    (p1, p2)
  } else if step == 1 {
    (p1,)
  } else {
    ()
  }
}

// Resolves circle term assignment and triangle orientation from `layout`.
// - `bottom` (default) / `top`: conclusion subject on the left, conclusion
//   predicate on the right, and middle term at the bottom or top.
// - `dictionary`: 2 or 3 keys from `(left, right, top)` or `(left, right, bottom)`
//   mapped to distinct terms of the syllogism (a missing 3rd slot is inferred).
#let resolve-layout(default-terms, layout) = {
  if layout in (bottom, top) {
    return (
      term-a: default-terms.term-a,
      term-b: default-terms.term-b,
      term-c: default-terms.term-c,
      flip: layout == top,
    )
  }
  assert(
    type(layout) == dictionary,
    message: "Unsupported layout "
      + repr(layout)
      + ": expected bottom, top, or a dictionary mapping (left, right, top/bottom) to terms.",
  )
  let keys = layout.keys()
  let allowed = ("left", "right", "top", "bottom")
  assert(
    keys.all(k => k in allowed) and not ("top" in layout and "bottom" in layout) and keys.len() in (2, 3),
    message: "Invalid layout keys "
      + repr(keys)
      + ": expected 2 or 3 keys from (left, right, top) or (left, right, bottom).",
  )
  let expected = (default-terms.term-a, default-terms.term-b, default-terms.term-c)
  let values = layout.values()
  assert(
    values.all(v => type(v) == str and v in expected) and values.dedup().len() == values.len(),
    message: "Invalid layout terms "
      + repr(values)
      + ": expected distinct terms from "
      + expected.sorted().join(", ")
      + ".",
  )
  let is-top = "top" in layout
  let apex = if is-top { "top" } else { "bottom" }
  let resolved = layout
  if resolved.len() == 2 {
    let missing-key = ("left", "right", apex).find(k => k not in resolved)
    let missing-term = expected.find(t => t not in values)
    resolved.insert(missing-key, missing-term)
  }
  (
    term-a: resolved.left,
    term-b: resolved.right,
    term-c: resolved.at(apex),
    flip: is-top,
  )
}

#let prepare-syllogism(major, minor, conclusion, step, layout, existential-import, import-mark) = {
  validate-step(step)
  let hidden(min-step) = step != none and step < min-step

  let p1 = parse-prop(major)
  let p2 = parse-prop(minor)
  let conc = parse-prop(conclusion)
  let (term-a, term-b, term-c, flip) = resolve-layout(validate-syllogism(p1, p2, conc), layout)
  let slots = ((term-a): "a", (term-b): "b", (term-c): "c")

  let active = active-premises(p1, p2, step)
  let (shaded, marks) = eval-premises(active, regions3, slots)
  let import-regions = if existential-import and import-mark != none {
    eval-import-marks(shaded, marks)
  } else {
    ()
  }

  (
    p1: p1,
    p2: p2,
    conc: conc,
    term-a: term-a,
    term-b: term-b,
    term-c: term-c,
    flip: flip,
    slots: slots,
    active: active,
    shaded: shaded,
    marks: marks,
    import-regions: import-regions,
    hidden: hidden,
  )
}

#let render-syllogism(
  state,
  name: none,
  shade: auto,
  mark: $crossmark$,
  import-mark: $times.o$,
  mark-bg: none,
  label-offset: 0.8,
  frame: auto,
  venn-style: (:),
  label-style: (:),
  mark-style: (:),
) = {
  import cetz.draw: content, copy-anchors, get-ctx, group, scale
  get-ctx(ctx => {
    let unit = ctx.length
    let shade-paint = resolve-shade(shade, ctx)
    let fills = state.shaded.map(k => (k + "-fill", shade-paint)).to-dict()
    let args = venn-args(venn-style, fills, frame: frame, frame-key: "not-abc-stroke")
    let mark-body = build-mark(mark, unit, mark-style, mark-bg)
    let import-body = if state.import-regions.len() > 0 and import-mark != none {
      build-mark(import-mark, unit, mark-style, mark-bg)
    }
    let c-offset = if state.flip { (0, label-offset) } else { (0, -label-offset) }
    let c-anchor = if state.flip { "south" } else { "north" }

    group(name: name, {
      maybe-hide-draw((state.hidden)(0), {
        if state.flip {
          group(name: "venn", {
            scale(y: -1)
            venn3(name: "inner", ..args)
            copy-anchors("inner")
          })
        } else {
          venn3(name: "venn", ..args)
        }
        content((rel: (-label-offset, 0), to: "venn.a"), anchor: "east", build-label(state.term-a, unit, label-style))
        content((rel: (label-offset, 0), to: "venn.b"), anchor: "west", build-label(state.term-b, unit, label-style))
        content((rel: c-offset, to: "venn.c"), anchor: c-anchor, build-label(state.term-c, unit, label-style))

        for m in state.marks {
          content(mark-position(m, ctx, args, state.flip), mark-body)
        }
        if import-body != none {
          for r in state.import-regions {
            content("venn." + r, import-body)
          }
        }
      })
      copy-anchors("venn")
    })
  })
}

/// Draw a categorical syllogism directly inside a CeTZ canvas.
///
/// This is the CeTZ-level drawing primitive behind `syllogism`, useful when
/// composing Venn diagrams with custom CeTZ annotations, arrows, or layouts.
/// Text sizes scale with the enclosing canvas's `length`, and `shade: auto`
/// inherits the active CeTZ stroke paint. Passing `name` forwards all `venn3`
/// region anchors (e.g. `"s.a"`, `"s.b"`, `"s.c"`, `"s.abc"`).
///
/// ```example
/// #cetz.canvas({
///   draw-syllogism(..forms.darii, name: "s")
///   cetz.draw.line((2, 2), "s.abc")
/// })
/// ```
///
/// - major (str): Major premise, e.g. `"MAP"`.
/// - minor (str): Minor premise, e.g. `"SIM"`.
/// - conclusion (str): Conclusion, e.g. `"SIP"`.
/// - name (str, none): Optional CeTZ element name exposing `venn3` anchors.
/// - existential-import (bool): Whether to assume every term denotes something (the Aristotelian standpoint), placing `import-mark` in any circle left with a single unshaded region.
/// - step (int, none): Animation step (`none` for complete, `0` for empty circles, `1` for major premise, `2+` for both, `< 0` hidden with preserved bounds).
/// - layout (alignment, dictionary): Circle layout: `bottom` (default) or `top` places the conclusion subject on the left, conclusion predicate on the right, and middle term at the bottom or top; or pass a dictionary with 2 or 3 keys from `(left, right, top)` or `(left, right, bottom)`, e.g. `(top: "H", left: "D", right: "F")`.
/// - shade (auto, color, gradient, tiling, none): Fill for regions asserted to be empty. `auto` inherits the active CeTZ stroke paint.
/// - mark (content): Content marking a non-empty region or boundary.
/// - import-mark (content, none): Content marking a region inferred to be non-empty under `existential-import: true` (default `$times.o$`, a circled ×). Pass `$crossmark$` for Gensler's style or `none` to omit.
/// - mark-bg (color, gradient, tiling, none): Optional background behind `mark`.
/// - label-offset (number): Offset of term labels from their region anchors, in canvas units.
/// - frame (auto, bool, stroke, none): Outer rectangle border.
/// - venn-style (dictionary): Style attributes forwarded to `venn3`.
/// - label-style (dictionary): Text style for term labels.
/// - mark-style (dictionary): Text style for `mark`.
#let draw-syllogism(
  major,
  minor,
  conclusion,
  name: none,
  existential-import: false,
  step: none,
  layout: bottom,
  shade: auto,
  mark: $crossmark$,
  import-mark: $times.o$,
  mark-bg: none,
  label-offset: 0.8,
  frame: auto,
  venn-style: (:),
  label-style: (:),
  mark-style: (:),
) = {
  render-syllogism(
    prepare-syllogism(major, minor, conclusion, step, layout, existential-import, import-mark),
    name: name,
    shade: shade,
    mark: mark,
    import-mark: import-mark,
    mark-bg: mark-bg,
    label-offset: label-offset,
    frame: frame,
    venn-style: venn-style,
    label-style: label-style,
    mark-style: mark-style,
  )
}

/// Draw a categorical syllogism as a three-circle Venn diagram.
///
/// `major`, `minor`, and `conclusion` are three-letter proposition codes such
/// as `"MAP"` (see `proposition`). The subject and predicate of the conclusion
/// label the left (`a`) and right (`b`) circles; the remaining term is the
/// middle term and labels the bottom (`c`) circle.
///
/// Universal premises shade the regions they rule out. Particular premises
/// then place `mark` in their witness regions; a witness with two open regions
/// is marked on the border between them, meaning "at least one of the two".
/// The diagram is checked against the conclusion, and the verdict is returned
/// as a boolean.
///
/// Returns a dictionary `(diagram: content, formula: content, valid: bool)`:
/// the Venn diagram, the argument typeset as a formula (major premise, minor
/// premise, therefore conclusion), and a boolean that is `true` when the
/// syllogism is valid. `valid` always reflects both premises, even when `step`
/// hides them.
///
/// ```example
/// #let (diagram, formula, valid) = syllogism("MAP", "SIM", "SIP")
/// ```
///
/// - major (str): Major premise, e.g. `"MAP"`.
/// - minor (str): Minor premise, e.g. `"SIM"`.
/// - conclusion (str): Conclusion, e.g. `"SIP"`.
/// - labels (dictionary): Content replacing term letters in the formula, e.g. `(M: [mammals])`. Only affects the formula, not the diagram.
/// - lang (str, dictionary, auto): Formula language: any built-in language tag (e.g. `"en"`, `"zh"`, `"zh-TW"`, `"ja"`, `"de"`, `"fr"`, …), a custom locale dictionary (keys `A`, `E`, `I`, `O`), or `auto` to follow `text.lang` and `text.region`.
/// - stars (bool): Off by default. Whether to mark terms with `*` following the star test from Harry J. Gensler's "Introduction to Logic" (premises star distributed terms, the conclusion stars terms that are not distributed). Purely notational: the stars are drawn but never counted, so `valid` does not depend on them.
/// - existential-import (bool): Whether to assume every term denotes something (the Aristotelian standpoint). Affects `valid` for particular conclusions and places `import-mark` in any circle left with a single unshaded region.
/// - step (int, none): Animation step. `none` shows the complete syllogism; `0` shows empty circles; `1` adds the major premise; `2` adds the minor premise; `3` adds the conclusion. Negative values hide content while keeping its space. `valid` is independent of `step`.
/// - layout (alignment, dictionary): Circle layout: `bottom` (default) or `top` places the conclusion subject on the left, conclusion predicate on the right, and middle term at the bottom or top; or pass a dictionary with 2 or 3 keys from `(left, right, top)` or `(left, right, bottom)`, e.g. `(top: "H", left: "D", right: "F")`.
/// - length (length): Base canvas unit. Circle geometry, label offset, and internal font sizes all scale with it.
/// - shade (auto, color, gradient, tiling, none): Fill for regions asserted to be empty. `auto` (default) follows `text.fill`.
/// - mark (content): Content marking a region (or a border between two regions) asserted to be non-empty.
/// - import-mark (content, none): Content marking a region inferred to be non-empty under `existential-import: true` (default `$times.o$`, a circled ×). Pass `$crossmark$` for Gensler's style or `none` to omit.
/// - mark-bg (color, gradient, tiling, none): Optional background behind `mark`.
/// - label-offset (number): Offset of term labels from their region anchors, in canvas units.
/// - frame (auto, bool, stroke, none): Outer rectangle border. `auto` (default) or `true` follows `venn-style.stroke`; `none` or `false` hides the border; a stroke customizes it directly.
/// - venn-style (dictionary): Style attributes passed through to `venn3` (e.g. `stroke`, `fill`, `padding`). Unshaded regions and the frame are transparent by default; set `fill` or any `*-fill` key to override.
/// - label-style (dictionary): Text style for term labels.
/// - mark-style (dictionary): Text style for `mark`.
/// -> dictionary
#let syllogism(
  major,
  minor,
  conclusion,
  labels: (:),
  lang: auto,
  stars: false,
  existential-import: false,
  step: none,
  layout: bottom,
  length: 1cm,
  shade: auto,
  mark: $crossmark$,
  import-mark: $times.o$,
  mark-bg: none,
  label-offset: 0.8,
  frame: auto,
  venn-style: (:),
  label-style: (:),
  mark-style: (:),
) = {
  let state = prepare-syllogism(major, minor, conclusion, step, layout, existential-import, import-mark)
  // Once both premises are visible, the drawing already reflects them; before
  // that, the verdict is still computed from the full set of premises so that
  // `valid` does not depend on the animation step.
  let full = if state.active.len() == 2 {
    (shaded: state.shaded, marks: state.marks)
  } else {
    eval-premises((state.p1, state.p2), regions3, state.slots)
  }

  let valid = check-validity(full, state.conc, state.slots, existential-import: existential-import)

  let diagram = render-canvas(
    length,
    (state.hidden)(0),
    render-syllogism(
      state,
      shade: shade,
      mark: mark,
      import-mark: import-mark,
      mark-bg: mark-bg,
      label-offset: label-offset,
      frame: frame,
      venn-style: venn-style,
      label-style: label-style,
      mark-style: mark-style,
    ),
  )

  let formula = with-locale(lang, locale => {
    grid(
      columns: 2,
      column-gutter: 0.35em,
      row-gutter: 0.45em,
      align: (end + horizon, start + horizon),
      [], maybe-hide((state.hidden)(1), fmt-prop(state.p1, locale, labels: labels, stars: stars)),
      [], maybe-hide((state.hidden)(2), fmt-prop(state.p2, locale, labels: labels, stars: stars)),
      maybe-hide((state.hidden)(3), $therefore$),
      maybe-hide((state.hidden)(3), fmt-prop(state.conc, locale, labels: labels, stars: stars, is-conc: true)),
    )
  })

  (diagram: diagram, formula: formula, valid: valid)
}

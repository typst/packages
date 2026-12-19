#import "logic.typ": _check-validity, _eval-premises, _parse-prop, _regions3, _validate-step, _validate-syllogism
#import "render.typ": (
  _build-label, _build-mark, _fmt-prop, _maybe-hide, _maybe-hide-draw, _render-canvas, _resolve-shade, _venn-args,
  _with-locale, cetz, venn3,
)

// Draw position of a mark covering one or two regions: the region's anchor,
// or the midpoint between two anchors (on the border between the regions).
#let _mark-position(regions) = {
  if regions.len() == 1 {
    "venn." + regions.at(0)
  } else {
    ("venn." + regions.at(0), 50%, "venn." + regions.at(1))
  }
}

#let _active-premises(p1, p2, step) = {
  // Step 0: no premises; step 1: major premise; step 2 and later: both.
  if step == none or step >= 2 {
    (p1, p2)
  } else if step == 1 {
    (p1,)
  } else {
    ()
  }
}

#let _draw-syllogism(
  term-a,
  term-b,
  term-c,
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
    let shade-paint = _resolve-shade(shade, ctx)
    let fills = shaded.map(k => (k + "-fill", shade-paint)).to-dict()
    let venn-args = _venn-args(venn-style, fills, frame: frame, frame-key: "not-abc-stroke")
    let mark-body = _build-mark(mark, unit, mark-style, mark-bg)

    group(name: name, {
      _maybe-hide-draw(hidden, {
        venn3(name: "venn", ..venn-args)
        content((rel: (-label-offset, 0), to: "venn.a"), anchor: "east", _build-label(term-a, unit, label-style))
        content((rel: (label-offset, 0), to: "venn.b"), anchor: "west", _build-label(term-b, unit, label-style))
        content((rel: (0, -label-offset), to: "venn.c"), anchor: "north", _build-label(term-c, unit, label-style))

        for m in marks {
          content(_mark-position(m), mark-body)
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
/// - step (int, none): Animation step (`none` for complete, `0` for empty circles, `1` for major premise, `2+` for both, `< 0` hidden with preserved bounds).
/// - shade (auto, color, gradient, tiling, none): Fill for empty regions. `auto` inherits the active CeTZ stroke paint.
/// - mark (content): Content marking a non-empty region or boundary.
/// - mark-bg (color, gradient, tiling, none): Optional background behind `mark`.
/// - label-offset (number): Distance of term labels from the circles, in canvas units.
/// - frame (auto, bool, stroke, none): Outer rectangle border.
/// - venn-style (dictionary): Style attributes forwarded to `venn3`.
/// - label-style (dictionary): Text style for term labels.
/// - mark-style (dictionary): Text style for `mark`.
#let draw-syllogism(
  major,
  minor,
  conclusion,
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
  _validate-step(step)
  let hidden(min-step) = step != none and step < min-step

  let p1 = _parse-prop(major)
  let p2 = _parse-prop(minor)
  let conc = _parse-prop(conclusion)
  let (term-a, term-b, term-c) = _validate-syllogism(p1, p2, conc)
  let slot-of(term) = if term == term-a { "a" } else if term == term-b { "b" } else { "c" }

  let active = _active-premises(p1, p2, step)
  let (shaded, marks) = _eval-premises(active, _regions3, slot-of)

  _draw-syllogism(
    term-a,
    term-b,
    term-c,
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
/// - existential-import (bool): Whether to assume every term denotes something when checking validity (the Aristotelian standpoint). Affects `valid` for particular conclusions, never the drawing.
/// - step (int, none): Animation step. `none` shows the complete syllogism; `0` shows empty circles; `1` adds the major premise; `2` adds the minor premise; `3` adds the conclusion. Negative values hide content while keeping its space. `valid` is independent of `step`.
/// - length (length): Base canvas unit. Circle geometry, label offset, and internal font sizes all scale with it.
/// - shade (auto, color, gradient, tiling, none): Fill for regions asserted to be empty. `auto` (default) follows `text.fill`.
/// - mark (content): Content marking a region (or a border between two regions) asserted to be non-empty.
/// - mark-bg (color, gradient, tiling, none): Optional background behind `mark`.
/// - label-offset (number): Distance of term labels from the circles, in canvas units.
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
  _validate-step(step)
  let hidden(min-step) = step != none and step < min-step

  let p1 = _parse-prop(major)
  let p2 = _parse-prop(minor)
  let conc = _parse-prop(conclusion)
  let (term-a, term-b, term-c) = _validate-syllogism(p1, p2, conc)
  let slot-of(term) = if term == term-a { "a" } else if term == term-b { "b" } else { "c" }

  let active = _active-premises(p1, p2, step)
  let (shaded, marks) = _eval-premises(active, _regions3, slot-of)
  // Once both premises are visible, the drawing already reflects them; before
  // that, the verdict is still computed from the full set of premises so that
  // `valid` does not depend on the animation step.
  let full = if active.len() == 2 {
    (shaded: shaded, marks: marks)
  } else {
    _eval-premises((p1, p2), _regions3, slot-of)
  }

  let valid = _check-validity(full, conc, slot-of, existential-import: existential-import)

  let diagram = _render-canvas(
    length,
    hidden(0),
    _draw-syllogism(
      term-a,
      term-b,
      term-c,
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

  let formula = _with-locale(lang, locale => {
    grid(
      columns: 2,
      column-gutter: 0.35em,
      row-gutter: 0.45em,
      align: (end + horizon, start + horizon),
      [], _maybe-hide(hidden(1), _fmt-prop(p1, locale, labels: labels, stars: stars)),
      [], _maybe-hide(hidden(2), _fmt-prop(p2, locale, labels: labels, stars: stars)),
      _maybe-hide(hidden(3), $therefore$),
      _maybe-hide(hidden(3), _fmt-prop(conc, locale, labels: labels, stars: stars, is-conc: true)),
    )
  })

  (diagram: diagram, formula: formula, valid: valid)
}

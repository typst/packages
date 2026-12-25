// Pure categorical logic for syllogize: region tables, proposition parsing,
// syllogism term validation, premise evaluation, and validity checking.

/* Regions */

// Regions of a two-circle diagram. Each entry lists which circles contain the
// region; `key` matches the anchor name that cetz-venn assigns to the region.
#let regions2 = (
  (key: "a", a: true, b: false),
  (key: "b", a: false, b: true),
  (key: "ab", a: true, b: true),
)

// Regions of a three-circle diagram.
#let regions3 = (
  (key: "a", a: true, b: false, c: false),
  (key: "b", a: false, b: true, c: false),
  (key: "c", a: false, b: false, c: true),
  (key: "ab", a: true, b: true, c: false),
  (key: "ac", a: true, b: false, c: true),
  (key: "bc", a: false, b: true, c: true),
  (key: "abc", a: true, b: true, c: true),
)

/* Parsing and validation */

// Splits a proposition code such as "MAP" into subject, copula kind, and
// predicate.
#let parse-prop(code) = {
  assert(
    type(code) == str and regex("^[A-Z][AEIO][A-Z]$") in code,
    message: "Invalid proposition "
      + repr(code)
      + ": expected 3 uppercase letters matching ^[A-Z][AEIO][A-Z]$ (e.g. \"MAP\", \"SEP\", \"SIP\", \"SOP\").",
  )
  let (subj, kind, pred) = code.clusters()
  assert(
    subj != pred,
    message: "Invalid proposition " + repr(code) + ": subject and predicate terms must be distinct.",
  )
  (subj: subj, kind: kind, pred: pred)
}

// Validates that three parsed propositions form a categorical syllogism and
// assigns circle slots: `term-a` (conclusion subject), `term-b` (conclusion
// predicate), and `term-c` (middle term).
//
// Each premise must connect the middle term with a different conclusion term,
// ensuring all three terms appear in exactly two propositions (major/minor
// premise order may be standard or swapped).
#let validate-syllogism(p1, p2, conc) = {
  let term-a = conc.subj
  let term-b = conc.pred
  let premise-terms = (p1.subj, p1.pred, p2.subj, p2.pred)
  let mids = premise-terms.filter(t => t != term-a and t != term-b).dedup()
  assert(
    mids.len() == 1,
    message: if mids.len() == 0 {
      "Invalid syllogism: missing middle term distinct from " + term-a + " and " + term-b + "."
    } else {
      "Invalid syllogism: expected exactly 3 distinct terms, found extra middle terms: " + mids.join(", ") + "."
    },
  )
  let term-c = mids.at(0)

  let p1-terms = (p1.subj, p1.pred)
  let p2-terms = (p2.subj, p2.pred)
  assert(
    term-c in p1-terms and term-c in p2-terms,
    message: "Invalid syllogism: middle term " + term-c + " must appear in both premises.",
  )
  assert(
    term-a in premise-terms and term-b in premise-terms,
    message: "Invalid syllogism: conclusion terms "
      + term-a
      + " and "
      + term-b
      + " must both appear in the premises.",
  )

  (term-a: term-a, term-b: term-b, term-c: term-c)
}

// The animation step is either disabled (`none`) or an integer. Negative
// values hide content while keeping its space; `0` and above reveal it.
#let validate-step(step) = {
  assert(
    step == none or type(step) == int,
    message: "Invalid step " + repr(step) + ": expected an integer or none.",
  )
}

/* Region evaluation and validity */

// Regions a proposition talks about:
// - for A and O, the regions where the subject holds and the predicate does not;
// - for E and I, the regions where both terms hold.
// For universal propositions (A, E) these are the regions to shade; for
// particular ones (I, O) they are the possible witness regions.
#let match-regions(regions, prop, slots) = {
  let subj = slots.at(prop.subj)
  let pred = slots.at(prop.pred)
  regions
    .filter(r => {
      if prop.kind in ("A", "O") { r.at(subj) and not r.at(pred) } else { r.at(subj) and r.at(pred) }
    })
    .map(r => r.key)
}

// Applies premises to a region table. Universal premises shade the regions
// they rule out; particular premises are then evaluated against the shaded
// result, so a witness only covers regions that are still open.
#let eval-premises(premises, regions, slots) = {
  let shaded = premises
    .filter(p => p.kind in ("A", "E"))
    .map(p => match-regions(regions, p, slots))
    .flatten()
    .dedup()
  let marks = premises
    .filter(p => p.kind in ("I", "O"))
    .map(p => match-regions(regions, p, slots).filter(k => k not in shaded))
    .filter(w => w.len() > 0)
  (shaded: shaded, marks: marks)
}

// Under the Aristotelian standpoint (existential import), if a circle has only
// one unshaded region left, that region must contain at least one member.
// Returns the deduplicated list of such region keys, skipping any region that
// already holds a single-region premise mark.
#let eval-import-marks(shaded, marks) = {
  ("a", "b", "c")
    .map(slot => regions3.filter(r => r.at(slot) and r.key not in shaded).map(r => r.key))
    .filter(open => open.len() == 1)
    .map(open => open.at(0))
    .dedup()
    .filter(k => (k,) not in marks)
}

// Checks whether `conc` follows from the evaluated premises `eval-result` on a
// three-circle diagram.
#let check-validity(eval-result, conc, slots, existential-import: false) = {
  let conc-target = match-regions(regions3, conc, slots)
  if conc.kind in ("A", "E") {
    // Universals must already shade every target region.
    conc-target.all(k => k in eval-result.shaded)
  } else {
    // A particular follows if one premise's witness lies entirely inside the
    // target. Under existential import it also follows if some term's
    // remaining open regions all lie inside the target.
    let by-premise = eval-result.marks.any(m => m.all(k => k in conc-target))
    let by-import = (
      existential-import
        and ("a", "b", "c").any(slot => {
          let open = regions3.filter(r => r.at(slot) and r.key not in eval-result.shaded).map(r => r.key)
          open.len() > 0 and open.all(k => k in conc-target)
        })
    )
    by-premise or by-import
  }
}

/// Check whether a categorical syllogism is valid without rendering a diagram.
///
/// Validates `major`, `minor`, and `conclusion` using the same rules as
/// `syllogism` and returns a boolean verdict. Useful for programmatic checks
/// or batch analysis without constructing a CeTZ canvas.
///
/// ```example
/// #is-valid("MAP", "SAM", "SAP")
/// #is-valid(..forms.darapti, existential-import: true)
/// ```
///
/// - major (str): Major premise, e.g. `"MAP"`.
/// - minor (str): Minor premise, e.g. `"SAM"`.
/// - conclusion (str): Conclusion, e.g. `"SAP"`.
/// - existential-import (bool): Whether to assume every term denotes something (the Aristotelian standpoint).
/// -> bool
#let is-valid(major, minor, conclusion, existential-import: false) = {
  let p1 = parse-prop(major)
  let p2 = parse-prop(minor)
  let conc = parse-prop(conclusion)
  let (term-a, term-b, term-c) = validate-syllogism(p1, p2, conc)
  let slots = ((term-a): "a", (term-b): "b", (term-c): "c")
  let evaluated = eval-premises((p1, p2), regions3, slots)
  check-validity(evaluated, conc, slots, existential-import: existential-import)
}

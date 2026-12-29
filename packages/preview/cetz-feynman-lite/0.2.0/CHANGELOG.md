# Changelog

## 0.2.0

### Added

- Automatically recognize open fermion lines and regular two- and four-leg
  ladders. Nested exchanges follow the order of their endpoints. Explicit
  coordinates, paths and layout constraints take precedence.
- Set `momentum.label-offset` to `auto` to measure the label and clear the
  arrow shaft and head at the current scale. The numeric default remains
  0.20 canvas units.

### Changed

- Layout inference is enabled by default. Use `layout: (infer: false)` to
  retain basic placement. Existing edge directions and particle flow are
  preserved.
- Update CeTZ from 0.5.2 to 0.5.3 throughout the library, examples and docs.
  The minimum supported Typst version remains 0.15.0.
- Use DejaVu Sans Mono for code in the English A4 manual to avoid a missing
  Cascadia Mono warning. The API chapter uses tidy 0.4.3.

### Performance

- Skip disjoint blocks of sampled wave segments during crossing checks,
  narrow vertex clearance checks and use binary search for arc-length lookup.
- Compiling the 18-graph benchmark took a median 1.66 s, down from 5.14 s at
  `4d235f5` on macOS arm64 with Typst 0.15.1. This 3.09× result includes
  the new layouts and CeTZ update. See the README for the timing method.

### Tests and examples

- Add reference, automatic-layout and momentum galleries for 18 QED, QCD,
  scalar φ⁴ and Yukawa diagrams from two through four loops.
- Check connectivity, loop counts, vertex content, fermion and ghost flow,
  stable routes under edge reordering, vertex clearance and crossing gaps.
  Inference reduced intersecting centerline pairs from 35 to 5 across the
  fixtures, preserving the intended photon crossings.
- Verify all 46 loop momentum labels against their arrows and check that the
  unmarked edges form a spanning tree in each diagram.
- Add a Python test runner alongside PowerShell. Both use the same 40
  invalid-input cases and compile 11 test documents and 17 examples.

## 0.1.0 — 2026-09-16

- Draw diagrams in a CeTZ canvas with inferred or explicit vertices, custom
  markers, labels, style registration and independent momentum arrows.
- Choose scalar, fermion, photon, gluon, ghost and double propagators.
  Layout supports main lines, parallel edges, self-loops and local gaps at
  arrowless photon crossings.
- Adjust momentum label spacing independently of the arrow position.
- Include an English A4 user guide and API reference generated with tidy.

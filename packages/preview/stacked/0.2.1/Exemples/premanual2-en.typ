/// Draws a convex polyhedron and its cross-section by a plane, in oblique projection (CeTZ).
/// The polyhedron is defined by the list of its vertices: faces are deduced automatically (convex hull). Hidden edges are dashed; the section is filled and its hidden parts are dashed. The plane is given by three points or by the four coefficients of its Cartesian equation.
/// Anchors: "0", "1", ... for the vertices (in the order of `vertices`), then the intersection points of the extensions (see `show-extensions` and `show-all`); `help: true` numbers them.
/// With `ocg-canvas` (PDF layers), `as-items: true` returns the list of CeTZ commands instead of a canvas, and `section-group` / `extensions-group` place the section, or the extensions, in an `ocg-group` with that name.
/// Since the canvas is then created by `ocg-canvas`, you must give it the same `x`, `y`, `z`, and `length` (for example with a dictionary `vue` passed to both via `..vue`); otherwise the canvas uses its default projection.
/// With `zone: ocg-zone`, one clickable zone per group (section, then extensions) is placed over the first vertices of the polyhedron (anchors "0", "1") to show or hide the group.
/// ```example
/// // Usage examples:
/// #polysection((-1, -1, 0), (1, 0, 1), (0, 1, -1))
/// ```
/// ```example
/// // Plane given by three named points, with extensions of the section's sides
/// #polysection((-1, -1, 0), (1, 0, 1), (0, 1, -1), plane-names: ($A$, $B$, $C$), show-extensions: true)
/// ```
/// ```example
/// // Regular pyramid (vertices computed by `regpyramid`) with vertex names
/// #polysection(0, 1, 0, -0.5, vertices: regpyramid(4, side: 2, height: 3),
///   vertices-names: ($A$, $B$, $C$, $D$, $S$))
/// ```
/// ```example
/// // Section and extensions in two layers (requires ocg.typ and ocg_postprocess.py); the same view is given to polysection and ocg-canvas
/// #import "@preview/millefeuille:0.1.0":ocgen
/// #import ocgen:*
/// #let vue = (x: (1, 0), y: (0, 1), z: (-0.5, -0.5), length: 1cm)
/// #ocg-canvas(cetz, polysection(1, 1, 1, 0, show-extensions: true, as-items: true, ..vue, section-group: "section", extensions-group: "prolongements"), ..vue, on: ("section",))
/// ```
/// ```example
/// // The same layers, with one clickable zone per group at vertices 0 and 1
/// #import "@preview/millefeuille:0.1.0":ocgen
/// #import ocgen:*
/// #let vue = (x: (1, 0), y: (0, 1), z: (-0.5, -0.5), length: 1cm)
/// #ocg-canvas(cetz, polysection(1, 1, 1, 0, show-extensions: true, as-items: true, ..vue, section-group: "section", extensions-group: "prolongements", zone: ocg-zone, zone-labels: ($S$, $P$)), ..vue, on: ("section",))
/// ```
/// -> content | array
#let polysection(
  /// Vertices of the convex polyhedron, as points (x, y, z); by default the cube [-1, 1]³. Functions from solidvertices (regpyramid, regprism, regpolyhedron...) provide some -> array
  vertices: (
    (-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1),
    (-1, -1,  1), (1, -1,  1), (1, 1,  1), (-1, 1,  1)
  ),
  /// Cutting plane: three points (A, B, C), or four coefficients a, b, c, d of the equation ax + by + cz + d = 0, or a single argument (dictionary (a:, b:, c:, d:), array of 4 numbers, or array of 3 points) -> array | dictionary
  ..plane-args,
  /// Names of the vertices, in the order of `vertices` -> none | array
  vertices-names: none,
  /// Names of the three points defining the plane, displayed in red (no effect if the plane is given by an equation) -> none | array
  plane-names: none,
  /// Distance of the labels to the points -> float
  distance:0.05,
  /// Color of the points defining the plane (and labels) -> color
  plane-points-color:blue,
  /// Computes and displays extensions of the section's sides and their intersection points -> bool
  show-extensions: false,
  /// Also displays intersections of the lines carrying the section's sides with the lines carrying the solid's edges -> bool
  show-all: false,
  /// Screen image of the unit vector of the x-axis (oblique projection) -> array
  x: (1, 0),
  /// Screen image of the unit vector of the y-axis (oblique projection) -> array
  y: (0, 1),
  /// Screen image of the unit vector of the z-axis, i.e., depth: by default (-0.5, -0.5), the z-axis points toward the viewer -> array
  z: (-0.5, -0.5),
  /// Numerical tolerance (distances) -> float
  eps: 1e-6,
  /// Additional CeTZ commands drawn in the same canvas (they can use the anchors) -> content
  more: (),
  /// Color of the section border -> color
  section-border: blue,
  /// Fill of the section (generally semi-transparent) -> color
  section-fill: rgb(0, 102, 255, 35),
  /// Style of hidden lines: `dash` value of a Typst stroke ("dashed", "dotted", ...) -> str | array | dictionary
  hidden-style:"dashed",
  /// Style of extension guide lines -> str | array | dictionary
  extensions-style:"dotted",
  /// Length of one coordinate unit (drawing scale) -> length
  length:1cm,
  /// Returns the list of CeTZ commands instead of a canvas, to place it in `ocg-canvas` (which creates the canvas itself: give it the same x, y, z, and length) -> bool
  as-items: false,
  /// Name of the ocg-group containing the section (fill and strokes); no effect if as-items is false -> none | str
  section-group: none,
  /// Name of the ocg-group containing the extensions and their points (show-extensions and show-all); no effect if as-items is false -> none | str
  extensions-group: none,
  /// Function (name, content) -> content that creates a clickable zone, generally `ocg-zone`: if given (with as-items), one zone per group (section, then extensions) is placed over the first vertices of the polyhedron (anchors "0", "1"), outside the solid, to show or hide the group -> none | function
  zone: none,
  /// Content of the zones, in order (section, extensions): array; auto: the group name in a small frame or the names of the first two points become the buttons -> auto | array
  zone-labels: auto,
) = {}

/// Point located at a fraction of the segment [A C], starting from A (in 2D or 3D).
/// `ratio` is a number between 0 and 1 or a percentage.
/// ```example
/// #point-ratio((0, 2, 2), 25%, (4, 0, 10))
/// ```
/// -> array
#let point-ratio(
  /// Starting point (x, y) or (x, y, z) -> array
  A,
  /// Fraction of the segment [A C]: number (0.25) or percentage (25%) -> int | float | ratio
  ratio,
  /// Ending point, of the same dimension as A -> array
  C,
) = {}

/// Draws a cylinder and its cross-section by a plane, in oblique projection (CeTZ).
/// The cylinder is defined by its radius, height, base center, and axis direction. The plane is given as for `polysection` (three points or four coefficients). Edges and hidden parts of the section are dashed. Special cases are handled: plane parallel to the axis (rectangle), perpendicular to the axis (circle); the ellipse can show its foci.
/// Anchors: "c0", "c1" (base centers), "i0", "i1", ... (endpoints of the section chords on the bases), "sc" (center of the section when it is a complete ellipse), "f0", "f1" (foci).
/// With `show-dims`, the section shows its dimensions: radius of a circle, semi-axes a and b of a complete ellipse (and c, distance from the center to a focus, with `show-foci`). `auto` values for `radius-label` and `dims-labels` display the true values (rounded, preceded by ≈ if needed; `label-unit`, `label-digits`, `label-decimal`).
/// With `ocg-canvas` (PDF layers; requires ocg.typ and ocg_postprocess.py), `as-items: true` returns the CeTZ commands instead of a canvas, and `section-group`, `cotes-group`, and `centers-group` place the section, dimensions (radius, section dimensions, and foci), and base and section centers each in an `ocg-group` with the given name. They overlap in this order: centers, section, dimensions; the solid remains in the background. Since `ocg-canvas` creates the canvas, you must give it the same `x`, `y`, `z`, and `length` as the function (for example with a dictionary `vue` passed to both with `..vue`); otherwise it uses its default projection. An empty group is not created. With `zone: ocg-zone`, one clickable zone per group is placed over anchors "c0" and "c1" (by default, in the right margin of the drawing); `zone-labels` gives their content. Labels from `point-labels` follow the group of the point they refer to (focus, center, vertex).
/// ```example
/// // Usage examples:
/// #cylsection((0, 0.5, 0.5), (1, 0.3, -0.2), (-0.6, 1.4, 0.1), plane-names: ($A$, $B$, $C$))
/// ```
/// ```example
/// // Plane parallel to the axis (rectangle)
/// #cylsection(1, 0, 0, -0.5, radius: 1, height: 2)
/// ```
/// ```example
/// // Complete ellipse with a radius, centers, and foci
/// #cylsection(0.6, 1, 0, -1, show-radius: true, show-centers: true, show-foci: true, point-labels: (c0: $O$, c1: $O'$, f0: $F$, f1: $F'$))
/// ```
/// ```example
/// // Ellipse dimensions (a, b, c) with their true values
/// #cylsection(0.6, 1, 0, -1, show-dims: true, show-foci: true, dims-labels: auto, label-unit: "cm")
/// ```
/// ```example
/// // Section, dimensions, and centers in three layers, with one clickable zone per group (requires ocg.typ and ocg_postprocess.py; the same view is given to the function and to ocg-canvas)
/// #import "@preview/millefeuille:0.1.0":ocgen
/// #import ocgen:*
/// #let vue = (x: (0.9, 0.1), y: (0, 1), z: (-0.5, -0.5), length: 1cm)
/// #ocg-canvas(cetz, cylsection(0.6, 1, 0, -1, show-dims: true, show-foci: true, show-centers: true, as-items: true, section-group: "section", cotes-group: "cotes", centers-group: "centres", zone: ocg-zone, ..vue), on: ("section",), ..vue)
/// ```
/// -> content | array
#let cylsection(
  /// Cutting plane: three points (A, B, C), or four coefficients a, b, c, d of the equation ax + by + cz + d = 0, or a single argument (dictionary (a:, b:, c:, d:), array of 4 numbers, or array of 3 points) -> array | dictionary
  ..plane-args,
  /// Radius of the cylinder -> int | float
  radius: 1,
  /// Height of the cylinder (distance between the two bases) -> int | float
  height: 2,
  /// Center of the "lower" base -> array
  base: (0, 0, 0),
  /// Direction of the axis, from the base toward the top face (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Names of the three points defining the plane, displayed in red (no effect if the plane is given by an equation) -> none | array
  plane-names: none,
  /// Draws the axis as a dash-dot line -> bool
  show-axis: false,
  /// Marks the foci of the section when they exist (ellipse, parabola, hyperbola) -> bool
  show-foci: false,
  /// Draws a radius, with its label, on the visible base -> bool
  show-radius: false,
  /// Radius label; auto: its numerical value; none for no label -> auto | none | content
  radius-label: $r$,
  /// Radius stroke -> stroke
  radius-stroke: black + 0.8pt,
  /// Marks the centers of the bases and the center of the section when obvious -> bool
  show-centers: false,
  /// Draws the dimensions of the section with their labels: radius of a circle, or semi-axes a and b of a complete ellipse (and c, distance from the center to a focus, with show-foci) -> bool
  show-dims: false,
  /// Labels for the section's dimensions: dictionary (r:, a:, b:, c:) whose values replace symbolic labels ($r'$, $a$, $b$, $c$) (auto gives the true value), or auto to replace all -> auto | dictionary
  dims-labels: (:),
  /// Labels placed on anchors (key = anchor name, value = content), e.g. (c0: $O$, s: $S$); they are placed outside the solid -> dictionary
  point-labels: (:),
  /// Unit added to lengths in auto mode, e.g. "cm" -> none | str
  label-unit: none,
  /// Number of decimal places in auto mode -> int
  label-digits: 2,
  /// Decimal separator in auto mode: "," or "." -> str
  label-decimal: ",",
  /// Screen image of the unit vector of the x-axis (oblique projection) -> array
  x: (1, 0),
  /// Screen image of the unit vector of the y-axis (oblique projection) -> array
  y: (0, 1),
  /// Screen image of the unit vector of the z-axis, i.e., depth: by default (-0.5, -0.5), the z-axis points toward the viewer -> array
  z: (-0.5, -0.5),
  /// Numerical tolerance (distances) -> float
  eps: 1e-6,
  /// Number of segments used to draw a full circle or ellipse -> int
  per-turn: 144,
  /// Additional CeTZ commands drawn in the same canvas (they can use the anchors) -> content
  more: (),
  /// Color of the section border -> color
  section-border: blue,
  /// Fill of the section (generally semi-transparent) -> color
  section-fill: rgb(0, 102, 255, 35),
  /// Style of hidden lines: `dash` value of a Typst stroke ("dashed", "dotted", ...) -> str | array | dictionary
  hidden-style: "dashed",
  /// Drawing scale: length of one coordinate unit -> length
  length: 1cm,
  /// Returns the list of CeTZ commands instead of a canvas, to place it in `ocg-canvas` (which creates the canvas itself: give it the same x, y, z, and length) -> bool
  as-items: false,
  /// Name of the ocg-group containing the section (fill, solid and dashed lines, plane point names); no effect if as-items is false -> none | str
  section-group: none,
  /// Name of the ocg-group containing the dimensions: radius (show-radius), section dimensions (show-dims), and foci (show-foci), with their labels; no effect if as-items is false -> none | str
  cotes-group: none,
  /// Name of the ocg-group containing the centers of the bases and of the section (show-centers); no effect if as-items is false -> none | str
  centers-group: none,
  /// Function (name, content) -> content that creates a clickable zone, generally `ocg-zone`: if given (with as-items), one zone per non-empty group is placed over anchors "c0" and "c1" (by default, in the right margin of the drawing), to show or hide the group -> none | function
  zone: none,
  /// Content of the zones, in stacking order of the groups: array; auto: the group name in a small frame -> auto | array
  zone-labels: auto,
) = {}

/// Draws a cone and its cross-section by a plane, in oblique projection (CeTZ).
/// The cone is defined by the radius and center of its base, its height, and its axis direction. The plane is given as for `polysection`. Depending on the plane, the section is a circle, an ellipse, a parabola, or part of a hyperbola; a plane passing through the apex gives a triangle. Foci are computed using Dandelin spheres. Hidden parts are dashed.
/// Anchors: "c0" (base center), "s" (apex), "i0", "i1", ... (endpoints of the chord on the base), "sc" (center of the section when it is a circle), "f0", "f1" (foci).
/// With `show-dims`, the section shows its dimensions: radius of a circle, semi-axes a and b of a complete ellipse (and c, distance from the center to a focus, with `show-foci`). `auto` values for `radius-label` and `dims-labels` display the true values (rounded, preceded by ≈ if needed; `label-unit`, `label-digits`, `label-decimal`).
/// With `ocg-canvas` (PDF layers; requires ocg.typ and ocg_postprocess.py), `as-items: true` returns the CeTZ commands instead of a canvas, and `section-group`, `cotes-group`, and `centers-group` place the section, dimensions (radius, section dimensions, and foci), and centers and apex each in an `ocg-group` with the given name. They overlap in this order: centers, section, dimensions; the solid remains in the background. Since `ocg-canvas` creates the canvas, you must give it the same `x`, `y`, `z`, and `length` as the function (for example with a dictionary `vue` passed to both with `..vue`); otherwise it uses its default projection. An empty group is not created. With `zone: ocg-zone`, one clickable zone per group is placed over anchors "c0" and "s" (by default, in the right margin of the drawing); `zone-labels` gives their content. Labels from `point-labels` follow the group of the point they refer to (focus, center, vertex).
/// ```example
/// // Usage examples:
/// #conesection((0.3, 0.2, 0.5), (0.6, 0.4, -0.7), (-0.6, 0.3, 0.1), plane-names: ($A$, $B$, $C$))
/// ```
/// ```example
/// // Plane containing the axis (triangle)
/// #conesection(1, 0, 0, 0, show-axis: true)
/// ```
/// ```example
/// // Ellipse with its foci
/// #conesection(0.3, 1, 0, -0.9, show-foci: true, point-labels: (f0: $F$, f1: $F'$))
/// ```
/// ```example
/// // Ellipse dimensions and base radius with their true values
/// #conesection(0.3, 1, 0, -0.9, show-dims: true, dims-labels: auto, show-radius: true, radius-label: auto)
/// ```
/// ```example
/// // Section, dimensions, and centers in three layers, with one clickable zone per group (requires ocg.typ and ocg_postprocess.py; the same view is given to the function and to ocg-canvas)
/// #import "@preview/millefeuille:0.1.0":ocgen
/// #import ocgen:*
/// #let vue = (x: (0.9, 0.1), y: (0, 1), z: (-0.5, -0.5), length: 1cm)
/// #ocg-canvas(cetz, conesection(0.3, 1, 0, -0.9, show-dims: true, show-foci: true, show-centers: true, show-apex: true,
///   as-items: true, section-group: "section", cotes-group: "cotes", centers-group: "centres", zone: ocg-zone, ..vue),
///   on: ("section",), ..vue)
/// ```
/// -> content | array
#let conesection(
  /// Cutting plane: three points (A, B, C), or four coefficients a, b, c, d of the equation ax + by +  cz + d = 0, or a single argument (dictionary (a:, b:, c:, d:), array of 4 numbers, or array of 3 points) -> array | dictionary
  ..plane-args,
  /// Base radius -> int | float
  radius: 1,
  /// Cone height (distance from base to apex) -> int | float
  height: 2,
  /// Base center -> array
  base: (0, 0, 0),
  /// Axis direction, from base toward apex (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Names of the three points defining the plane, displayed in red (no effect if the plane is given by an equation) -> none | array
  plane-names: none,
  /// Draws the axis as a dash-dot line -> bool
  show-axis: false,
  /// Marks the foci of the section when they exist (ellipse, parabola, hyperbola) -> bool
  show-foci: false,
  /// Draws a radius, with its label, on the base (dashed if hidden) -> bool
  show-radius: false,
  /// Radius label; auto: its numerical value; none for no label -> auto | none | content
  radius-label: $r$,
  /// Radius stroke -> stroke
  radius-stroke: black + 0.8pt,
  /// Marks the base center and the section center when it is a circle -> bool
  show-centers: false,
  /// Marks the apex -> bool
  show-apex: false,
  /// Draws the dimensions of the section with their labels: radius of a circle, or semi-axes a and b of a complete ellipse (and c, distance from the center to a focus, with show-foci) -> bool
  show-dims: false,
  /// Labels for the section's dimensions: dictionary (r:, a:, b:, c:) whose values replace symbolic labels ($r'$, $a$, $b$, $c$) (auto gives the true value), or auto to replace all -> auto | dictionary
  dims-labels: (:),
  /// Labels placed on anchors (key = anchor name, value = content), e.g. (c0: $O$, s: $S$); they are placed outside the solid -> dictionary
  point-labels: (:),
  /// Unit added to lengths in auto mode, e.g. "cm" -> none | str
  label-unit: none,
  /// Number of decimal places in auto mode -> int
  label-digits: 2,
  /// Decimal separator in auto mode: "," or "." -> str
  label-decimal: ",",
  /// Screen image of the unit vector of the x-axis (oblique projection) -> array
  x: (1, 0),
  /// Screen image of the unit vector of the y-axis (oblique projection) -> array
  y: (0, 1),
  /// Screen image of the unit vector of the z-axis, i.e., depth: by default (-0.5, -0.5), the z-axis points toward the viewer -> array
  z: (-0.5, -0.5),
  /// Numerical tolerance (distances) -> float
  eps: 1e-6,
  /// Number of segments used to draw a full circle or ellipse -> int
  per-turn: 144,
  /// Additional CeTZ commands drawn in the same canvas (they can use the anchors) -> content
  more: (),
  /// Color of the section border -> color
  section-border: blue,
  /// Fill of the section (generally semi-transparent) -> color
  section-fill: rgb(0, 102, 255, 35),
  /// Style of hidden lines: `dash` value of a Typst stroke ("dashed", "dotted", ...) -> str | array | dictionary
  hidden-style: "dashed",
  /// Drawing scale: length of one coordinate unit -> length
  length: 1cm,
  /// Returns the list of CeTZ commands instead of a canvas, to place it in `ocg-canvas` (which creates the canvas itself: give it the same x, y, z, and length) -> bool
  as-items: false,
  /// Name of the ocg-group containing the section (fill, solid and dashed lines, plane point names); no effect if as-items is false -> none | str
  section-group: none,
  /// Name of the ocg-group containing the dimensions: radius (show-radius), section dimensions (show-dims), and foci (show-foci), with their labels; no effect if as-items is false -> none | str
  cotes-group: none,
  /// Name of the ocg-group containing the centers (show-centers) and the apex (show-apex); no effect if as-items is false -> none | str
  centers-group: none,
  /// Function (name, content) -> content that creates a clickable zone, generally `ocg-zone`: if given (with as-items), one zone per non-empty group is placed over anchors "c0" and "s" (by default, in the right margin of the drawing), to show or hide the group -> none | function
  zone: none,
  /// Content of the zones, in stacking order of the groups: array; auto: the group name in a small frame -> auto | array
  zone-labels: auto,
) = {}

/// Draws a double cone ("hourglass") and its cross-section by a plane, in oblique projection (CeTZ).
/// Two cones sharing the same apex and axis, opposite at the apex; each has height `height` and base radius `radius`. Possible sections: circle, ellipse, parabola, hyperbola (two branches, one per sheet), two intersecting lines (plane passing through the apex), point, or line.
/// Anchors: "s" (apex), "c0" (center of the bottom base), "c1" (center of the top base), "i0", "i1", ... (endpoints of the chords on the bases), "sc" (center of a circular section), "f0", "f1" (foci).
/// Limitation: drawing assumes the two sheets do not hide each other, which holds as long as the angle between the viewing direction and the axis exceeds the half-apex angle.
/// With `show-dims`, the section shows its dimensions: radius of a circle, semi-axes a and b of a complete ellipse (and c, distance from the center to a focus, with `show-foci`). `auto` values for `radius-label` and `dims-labels` display the true values (rounded, preceded by ≈ if needed; `label-unit`, `label-digits`, `label-decimal`).
/// With `ocg-canvas` (PDF layers; requires ocg.typ and ocg_postprocess.py), `as-items: true` returns the CeTZ commands instead of a canvas, and `section-group`, `cotes-group`, and `centers-group` place the section, dimensions (radius, section dimensions, and foci), and centers and apex each in an `ocg-group` with the given name. They overlap in this order: centers, section, dimensions; the solid remains in the background. Since `ocg-canvas` creates the canvas, you must give it the same `x`, `y`, `z`, and `length` as the function (for example with a dictionary `vue` passed to both with `..vue`); otherwise it uses its default projection. An empty group is not created. With `zone: ocg-zone`, one clickable zone per group is placed over anchors "s", "c0", and "c1" (by default, in the right margin of the drawing); `zone-labels` gives their content. Labels from `point-labels` follow the group of the point they refer to (focus, center, vertex).
/// ```example
/// // Usage examples:
/// #doubleconesection(1, 0, 0, -0.4, show-foci: true, show-apex: true,
///   point-labels: (s: $S$, f0: $F$, f1: $F'$))
/// ```
/// ```example
/// // Parabola (plane parallel to a generatrix)
/// #doubleconesection(0.894, -0.447, 0, 0.447, show-foci: true)
/// ```
/// ```example
/// // Plane passing through the apex
/// #doubleconesection(1, 0, 0, 0, show-axis: true, show-apex: true)
/// ```
/// ```example
/// // Radius of the section circle (plane perpendicular to the axis) with its true value
/// #doubleconesection(0, 1, 0, -1, show-dims: true, dims-labels: auto)
/// ```
/// ```example
/// // Section, dimensions, and centers in three layers, with one clickable zone per group (requires ocg.typ and ocg_postprocess.py; the same view is given to the function and to ocg-canvas)
/// #import "@preview/millefeuille:0.1.0":ocgen
/// #import ocgen:*
/// #let vue = (x: (0.9, 0.1), y: (0, 1), z: (-0.5, -0.5), length: 1cm)
/// #ocg-canvas(cetz, doubleconesection(0.3, 1, 0, -0.5, show-dims: true, show-foci: true, show-centers: true, show-apex: true, as-items: true, section-group: "section", cotes-group: "cotes", centers-group: "centres", zone: ocg-zone, ..vue), on: ("section",), ..vue)
/// ```
/// -> content | array
#let doubleconesection(
  /// Cutting plane: three points (A, B, C), or four coefficients a, b, c, d of the equation ax + by + cz + d = 0, or a single argument (dictionary (a:, b:, c:, d:), array of 4 numbers, or array of 3 points) -> array | dictionary
  ..plane-args,
  /// Base radius of each sheet -> int | float
  radius: 1,
  /// Height of each sheet (distance from apex to each base) -> int | float
  height: 2,
  /// Common apex of the two cones -> array
  apex: (0, 0, 0),
  /// Axis direction, from the bottom sheet toward the top sheet (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Names of the three points defining the plane, displayed in red (no effect if the plane is given by an equation) -> none | array
  plane-names: none,
  /// Draws the axis as a dash-dot line -> bool
  show-axis: false,
  /// Marks the foci of the section when they exist (ellipse, parabola, hyperbola) -> bool
  show-foci: false,
  /// Draws a radius, with its label, on the base facing the viewer -> bool
  show-radius: false,
  /// Radius label; auto: its numerical value; none for no label -> auto | none | content
  radius-label: $r$,
  /// Radius stroke -> stroke
  radius-stroke: black + 0.8pt,
  /// Marks the centers of both bases and the center of the section when it is a circle -> bool
  show-centers: false,
  /// Marks the apex -> bool
  show-apex: false,
  /// Draws the dimensions of the section with their labels: radius of a circle, or semi-axes a and b of a complete ellipse (and c, distance from the center to a focus, with show-foci) -> bool
  show-dims: false,
  /// Labels for the section's dimensions: dictionary (r:, a:, b:, c:) whose values replace symbolic labels ($r'$, $a$, $b$, $c$) (auto gives the true value), or auto to replace all -> auto | dictionary
  dims-labels: (:),
  /// Labels placed on anchors (key = anchor name, value = content), e.g. (c0: $O$, s: $S$); they are placed outside the solid -> dictionary
  point-labels: (:),
  /// Unit added to lengths in auto mode, e.g. "cm" -> none | str
  label-unit: none,
  /// Number of decimal places in auto mode -> int
  label-digits: 2,
  /// Decimal separator in auto mode: "," or "." -> str
  label-decimal: ",",
  /// Screen image of the unit vector of the x-axis (oblique projection) -> array
  x: (1, 0),
  /// Screen image of the unit vector of the y-axis (oblique projection) -> array
  y: (0, 1),
  /// Screen image of the unit vector of the z-axis, i.e., depth: by default (-0.5, -0.5), the z-axis points toward the viewer -> array
  z: (-0.5, -0.5),
  /// Numerical tolerance (distances) -> float
  eps: 1e-6,
  /// Number of segments used to draw a full circle or ellipse -> int
  per-turn: 144,
  /// Additional CeTZ commands drawn in the same canvas (they can use the anchors) -> content
  more: (),
  /// Color of the section border -> color
  section-border: blue,
  /// Fill of the section (generally semi-transparent) -> color
  section-fill: rgb(0, 102, 255, 35),
  /// Style of hidden lines: `dash` value of a Typst stroke ("dashed", "dotted", ...) -> str | array | dictionary
  hidden-style: "dashed",
  /// Drawing scale: length of one coordinate unit -> length
  length: 1cm,
  /// Returns the list of CeTZ commands instead of a canvas, to place it in `ocg-canvas` (which creates the canvas itself: give it the same x, y, z, and length) -> bool
  as-items: false,
  /// Name of the ocg-group containing the section (fill, solid and dashed lines, plane point names); no effect if as-items is false -> none | str
  section-group: none,
  /// Name of the ocg-group containing the dimensions: radius (show-radius), section dimensions (show-dims), and foci (show-foci), with their labels; no effect if as-items is false -> none | str
  cotes-group: none,
  /// Name of the ocg-group containing the centers (show-centers) and the apex (show-apex); no effect if as-items is false -> none | str
  centers-group: none,
  /// Function (name, content) -> content that creates a clickable zone, generally `ocg-zone`: if given (with as-items), one zone per non-empty group is placed over anchors "s", "c0", and "c1" (by default, in the right margin of the drawing), to show or hide the group -> none | function
  zone: none,
  /// Content of the zones, in stacking order of the groups: array; auto: the group name in a small frame -> auto | array
  zone-labels: auto,
) = {}

/// Draws a sphere and its cross-section by a plane, in oblique projection (CeTZ).
/// The apparent silhouette is computed exactly (it is an ellipse in oblique projection); an optional equator gives a sense of relief. The section is a circle whose hidden parts are dashed.
/// Anchors: "o" (center), "sc" (center of the section circle).
/// With `show-dims`, the radius of the section circle is drawn and labeled. `auto` values for `radius-label` and `dims-labels` display the true values (rounded, preceded by ≈ if needed; `label-unit`, `label-digits`, `label-decimal`).
/// With `ocg-canvas` (PDF layers; requires ocg.typ and ocg_postprocess.py), `as-items: true` returns the CeTZ commands instead of a canvas, and `section-group`, `cotes-group`, and `centers-group` place the section, dimensions (radius and radius of the section circle), and centers of the sphere and section each in an `ocg-group` with the given name. They overlap in this order: centers, section, dimensions; the solid remains in the background. Since `ocg-canvas` creates the canvas, you must give it the same `x`, `y`, `z`, and `length` as the function (for example with a dictionary `vue` passed to both with `..vue`); otherwise it uses its default projection. An empty group is not created. With `zone: ocg-zone`, one clickable zone per group is placed over anchor "o" (by default, in the right margin of the drawing); `zone-labels` gives their content. Labels from `point-labels` follow the group of the point they refer to (focus, center, vertex).
/// ```example
/// // Usage examples:
/// #spheresection(1, 1, 1, -0.5)
/// ```
/// ```example
/// // Horizontal plane with a radius, centers, and labels
/// #spheresection(0, 1, 0, -0.6, center: (0, 1, 0), show-radius: true, show-centers: true, point-labels: (o: $O$, sc: $I$))
/// ```
/// ```example
/// // Radius of the sphere and of the section circle with their true values
/// #spheresection(0, 1, 0, -0.6, center: (0, 1, 0), show-radius: true, radius-label: auto, show-dims: true, dims-labels: auto)
/// ```
/// ```example
/// // Section, dimensions, and centers in three layers, with one clickable zone per group (requires ocg.typ and ocg_postprocess.py; the same view is given to the function and to ocg-canvas)
/// #import "@preview/millefeuille:0.1.0":ocgen
/// #import ocgen:*
/// #let vue = (x: (0.9, 0.1), y: (0, 1), z: (-0.5, -0.5), length: 1cm)
/// #ocg-canvas(cetz, spheresection(0, 1, 0, -0.6, center: (0, 1, 0), show-radius: true, show-dims: true, show-centers: true, as-items: true, section-group: "section", cotes-group: "cotes", centers-group: "centres", zone: ocg-zone, ..vue), on: ("section",), ..vue)
/// ```
/// -> content | array
#let spheresection(
  /// Cutting plane: three points (A, B, C), or four coefficients a, b, c, d of the equation ax + by + cz + d = 0, or a single argument (dictionary (a:, b:, c:, d:), array of 4 numbers, or array of 3 points) -> array | dictionary
  ..plane-args,
  /// Radius of the sphere -> int | float
  radius: 1,
  /// Center of the sphere -> array
  center: (0, 0, 0),
  /// Pole direction (used only to draw the equator) -> array
  axis: (0, 1, 0),
  /// Draws the equator (circle perpendicular to the axis), giving relief -> bool
  show-equator: true,
  /// Names of the three points defining the plane, displayed in red (no effect if the plane is given by an equation) -> none | array
  plane-names: none,
  /// Draws a radius on the apparent silhouette, where it appears at true scale -> bool
  show-radius: false,
  /// Radius label; auto: its numerical value; none for no label -> auto | none | content
  radius-label: $r$,
  /// Radius stroke -> stroke
  radius-stroke: black + 0.8pt,
  /// Marks the center of the sphere and that of the section circle -> bool
  show-centers: false,
  /// Draws the dimensions of the section with their labels: the radius of the section circle -> bool
  show-dims: false,
  /// Labels for the section's dimensions: dictionary (r:, a:, b:, c:) whose values replace symbolic labels ($r'$, $a$, $b$, $c$) (auto gives the true value), or auto to replace all -> auto | dictionary
  dims-labels: (:),
  /// Labels placed on anchors (key = anchor name, value = content), e.g. (o: $O$, sc: $I$) -> dictionary
  point-labels: (:),
  /// Unit added to lengths in auto mode, e.g. "cm" -> none | str
  label-unit: none,
  /// Number of decimal places in auto mode -> int
  label-digits: 2,
  /// Decimal separator in auto mode: "," or "." -> str
  label-decimal: ",",
  /// Screen image of the unit vector of the x-axis (oblique projection) -> array
  x: (1, 0),
  /// Screen image of the unit vector of the y-axis (oblique projection) -> array
  y: (0, 1),
  /// Screen image of the unit vector of the z-axis, i.e., depth: by default (-0.5, -0.5), the z-axis points toward the viewer -> array
  z: (-0.5, -0.5),
  /// Numerical tolerance (distances) -> float
  eps: 1e-6,
  /// Number of segments used to draw a full circle or ellipse -> int
  per-turn: 144,
  /// Additional CeTZ commands drawn in the same canvas (they can use the anchors) -> content
  more: (),
  /// Color of the section border -> color
  section-border: blue,
  /// Fill of the section (generally semi-transparent) -> color
  section-fill: rgb(0, 102, 255, 35),
  /// Style of hidden lines: `dash` value of a Typst stroke ("dashed", "dotted", ...) -> str | array | dictionary
  hidden-style: "dashed",
  /// Drawing scale: length of one coordinate unit -> length
  length: 1cm,
  /// Returns the list of CeTZ commands instead of a canvas, to place it in `ocg-canvas` (which creates the canvas itself: give it the same x, y, z, and length) -> bool
  as-items: false,
  /// Name of the ocg-group containing the section (fill, solid and dashed lines, plane point names); no effect if as-items is false -> none | str
  section-group: none,
  /// Name of the ocg-group containing the dimensions: radius (show-radius) and radius of the section circle (show-dims), with their labels; no effect if as-items is false -> none | str
  cotes-group: none,
  /// Name of the ocg-group containing the centers of the sphere and of the section (show-centers); no effect if as-items is false -> none | str
  centers-group: none,
  /// Function (name, content) -> content that creates a clickable zone, generally `ocg-zone`: if given (with as-items), one zone per non-empty group is placed over anchor "o" (by default, in the right margin of the drawing), to show or hide the group -> none | function
  zone: none,
  /// Content of the zones, in stacking order of the groups: array; auto: the group name in a small frame -> auto | array
  zone-labels: auto,
) = {}

/// View parameters (x, y, z) for an orthographic projection centered on the point at longitude `lon` and latitude `lat`. The sphere then appears as a circle, with the south-north axis vertical. To be used with the default orientation of `globe` (axis (0, 1, 0), Greenwich (0, 0, 1)).
/// The larger `lat` is, the more the equator opens up (relief effect) and the farther the North Pole moves from the top edge of the drawing; between 10 and 20, it appears practically as the topmost point.
/// ```example
/// // Usage example:
/// #globe(..globe-view(lon: 0, lat: 15), show-axis: true)
/// ```
/// -> dictionary
#let globe-view(
  /// Longitude of the point at the center of the drawing, in degrees (east positive) -> int | float
  lon: 20,
  /// Latitude of the point at the center of the drawing, in degrees (north positive) -> int | float
  lat: 25,
) = {}

/// Draws a terrestrial globe (variant of `spheresection`) to explain geographic coordinates.
/// Latitude: angle from the equator, from -90° (south) to +90° (north). Longitude: angle from the Greenwich meridian, from -180° (west) to +180° (east). All angles are given in degrees.
/// You can display the equator, tropics, Greenwich meridian, parallels and meridians (individually or as a graticule), the south-north axis, cities (see `globe-cities`) or points with arbitrary coordinates, and, for a point, the construction of its coordinates: longitude angle in the equatorial plane and latitude angle in its meridian plane. A plane can also be given to draw a cross-section (a parallel is a plane perpendicular to the axis, a meridian a plane containing it).
/// Oblique projection deforms the sphere into an ellipse: `globe-view` gives an orthographic view.
/// Anchors: "o" (center), "n", "s" (poles), "g" (point with coordinates (0, 0)), "p0", "p1", ... and the name of each point, "sc" (center of the section).
/// With `angles: auto` for a point (or `lon-label: auto` / `lat-label: auto` for all), the construction angles display their values in degrees instead of θ and φ (`label-digits`, `label-decimal`).
/// With `ocg-canvas` (PDF layers; requires ocg.typ and ocg_postprocess.py), `as-items: true` returns the CeTZ commands instead of a canvas, and each element can go into an `ocg-group`: `axis-group` (the axis), `parallels-group` and `meridians-group` (all parallels and all meridians, including graticule), `tropics-group`, `equator-group`, `greenwich-group`, `centers-group`, `section-group` (fill, lines, and plane point names), `points-group` (cities and points with their labels), and `angles-group` (angle construction: with `auto`, one "angles-name" group per point; a point can set its own with `group:`). They overlap in this order: axis, parallels, meridians, tropics, equator, Greenwich, centers, section, points, angles; the sphere silhouette remains in the background. Since `ocg-canvas` creates the canvas, you must give it the same `x`, `y`, `z`, and `length` as `globe` (`..globe-view(...)` gives the first three). An empty group is not created. With `zone: ocg-zone`, one clickable zone per group is placed over anchors "n", "s", "g", and "o", then in the right margin of the drawing; `zone-labels` gives their content.
/// ```example
/// // Usage examples:
/// #globe(..globe-view(lon: 20, lat: 20), show-axis: true, show-tropics: true, graticule: 30, points: ("Paris", "Le Caire", "Dakar"))
/// ```
/// ```example
/// // Construction of a city's longitude and latitude
/// #globe(..globe-view(lon: 60, lat: 20), show-axis: true, show-centers: true,
///   points: (("city": "Tokyo", angles: true),), point-labels: (o: $O$, g: $G$))
/// ```
/// ```example
/// // Point with arbitrary coordinates
/// #globe(..globe-view(lon: 40, lat: 20), points: ((name: "M", lat: 35, lon: 60, angles: true),))
/// ```
/// ```example
/// // Construction with numerical values of longitude and latitude
/// #globe(..globe-view(lon: 60, lat: 20), points: (("city": "Tokyo", angles: auto),))
/// ```
/// ```example
/// // Globe layers: axis, graticule, cities, and Tokyo angle construction (requires ocg.typ and ocg_postprocess.py; the same view is given to globe and ocg-canvas)
/// #import "@preview/millefeuille:0.1.0":ocgen
/// #import ocgen:*
/// #let vue = globe-view(lon: 60, lat: 20) + (length: 1cm)
/// #ocg-canvas(cetz, globe(show-axis: true, graticule: 30, points: ("Paris", (city: "Tokyo", angles: true)), as-items: true, axis-group: "axe", parallels-group: "paralleles", meridians-group: "meridiens", points-group: "villes", angles-group: auto, zone: ocg-zone, ..vue), on: ("axe", "villes"), ..vue)
/// ```
/// -> content | array
#let globe(
  /// Cutting plane: three points (A, B, C), or four coefficients a, b, c, d of the equation ax + by + cz + d = 0, or a single argument (dictionary (a:, b:, c:, d:), array of 4 numbers, or array of 3 points) -> array | dictionary
  ..plane-args,
  /// Radius of the sphere -> int | float
  radius: 1,
  /// Center of the sphere -> array
  center: (0, 0, 0),
  /// Direction of the south-north axis, from South Pole to North Pole -> array
  axis: (0, 1, 0),
  /// Direction of the point at latitude 0 and longitude 0, projected perpendicular to the axis; with default values, the Greenwich meridian faces the viewer and east is to the right -> array
  greenwich: (0, 0, 1),
  /// Draws the equator -> bool
  show-equator: true,
  /// Draws the Greenwich meridian (semicircle from pole to pole) -> bool
  show-greenwich: true,
  /// Draws the Tropics of Cancer and Capricorn (latitudes ±23.44°) -> bool
  show-tropics: false,
  /// Additional latitudes to draw, in degrees, e.g. (30, -45) -> array
  parallels: (),
  /// Additional longitudes to draw, in degrees, e.g. (90, -120) -> array
  meridians: (),
  /// Step, in degrees, of a graticule of parallels and meridians (e.g. 30); none for none -> none | int | float
  graticule: none,
  /// Draws the south-north axis (dashed inside and behind the sphere) -> bool
  show-axis: false,
  /// Length by which the axis extends past each pole, as a fraction of the radius -> int | float
  axis-extension: 0.3,
  /// Marks the center of the sphere and that of the section -> bool
  show-centers: false,
  /// Points to place: city names from `globe-cities` or dictionaries (name:, lat:, lon:, color:, label:, angles:); `angles: true` adds the construction of the point's coordinates, `angles: auto` does it with numerical angle values -> array
  points: (),
  /// Longitude angle label; auto: its value in degrees -> auto | content
  lon-label: $theta$,
  /// Latitude angle label; auto: its value in degrees -> auto | content
  lat-label: $phi$,
  /// Number of decimal places for angles in auto mode -> int
  label-digits: 2,
  /// Decimal separator for angles in auto mode: "," or "." -> str
  label-decimal: ",",
  /// Color of the angle construction -> color
  angle-color: rgb("#8e44ad"),
  /// Equator stroke -> stroke
  equator-stroke: rgb("#c0392b") + 1pt,
  /// Greenwich meridian stroke -> stroke
  greenwich-stroke: rgb("#2a9d4a") + 1pt,
  /// Tropics stroke -> stroke
  tropics-stroke: rgb("#e67e22") + 0.8pt,
  /// Stroke of graticule parallels and meridians -> stroke
  grid-stroke: gray + 0.4pt,
  /// South-north axis stroke -> stroke
  axis-stroke: black + 0.8pt,
  /// Names of the three points defining the plane, displayed in red (no effect if the plane is given by an equation) -> none | array
  plane-names: none,
  /// Labels placed on anchors (key = anchor name, value = content), e.g. (o: $O$, n: $N$) -> dictionary
  point-labels: (:),
  /// Screen image of the unit vector of the x-axis (oblique projection) -> array
  x: (1, 0),
  /// Screen image of the unit vector of the y-axis (oblique projection) -> array
  y: (0, 1),
  /// Screen image of the unit vector of the z-axis, i.e., depth: by default (-0.5, -0.5), the z-axis points toward the viewer -> array
  z: (-0.5, -0.5),
  /// Numerical tolerance (distances) -> float
  eps: 1e-6,
  /// Number of segments used to draw a full circle or ellipse -> int
  per-turn: 144,
  /// Additional CeTZ commands drawn in the same canvas (they can use the anchors) -> content
  more: (),
  /// Color of the section border -> color
  section-border: blue,
  /// Fill of the section (generally semi-transparent) -> color
  section-fill: rgb(0, 102, 255, 35),
  /// Style of hidden lines: `dash` value of a Typst stroke ("dashed", "dotted", ...) -> str | array | dictionary
  hidden-style: "dashed",
  /// Drawing scale: length of one coordinate unit -> length
  length: 1cm,
  /// Returns the list of CeTZ commands instead of a canvas, to place it in `ocg-canvas` (which creates the canvas itself: give it the same x, y, z, and length; `..globe-view(...)` gives x, y, z) -> bool
  as-items: false,
  /// Name of the ocg-group containing the south-north axis (show-axis); no effect if as-items is false -> none | str
  axis-group: none,
  /// Name of the ocg-group containing all parallels (parallels and graticule parallels); no effect if as-items is false -> none | str
  parallels-group: none,
  /// Name of the ocg-group containing all meridians (meridians and graticule meridians, excluding Greenwich); no effect if as-items is false -> none | str
  meridians-group: none,
  /// Name of the ocg-group containing the tropics (show-tropics); no effect if as-items is false -> none | str
  tropics-group: none,
  /// Name of the ocg-group containing the equator (show-equator); no effect if as-items is false -> none | str
  equator-group: none,
  /// Name of the ocg-group containing the Greenwich meridian (show-greenwich); no effect if as-items is false -> none | str
  greenwich-group: none,
  /// Name of the ocg-group containing the centers (show-centers); no effect if as-items is false -> none | str
  centers-group: none,
  /// Name of the ocg-group containing the section (fill, lines, and plane point names); no effect if as-items is false -> none | str
  section-group: none,
  /// Name of the ocg-group containing the points (cities) and their labels; no effect if as-items is false -> none | str
  points-group: none,
  /// Name of the ocg-group containing the point angle construction; auto: one group per point, named "angles-name" (or "angles-i", i being the point index); a point can specify its own with `group:` in its dictionary; no effect if as-items is false -> none | auto | str
  angles-group: none,
  /// Function (name, content) -> content that creates a clickable zone, generally `ocg-zone`: if given (with as-items), one zone per non-empty group is placed over anchors "n", "s", "g", and "o", then in the right margin
  /// of the drawing, to show or hide the group -> none | function
  zone: none,
  /// Content of the zones, in stacking order of the groups: array; auto: the group name in a small frame -> auto | array
  zone-labels: auto,
) = {}

/// Displays a convex polyhedron, its net, and intermediate steps of its unfolding (CeTZ).
/// The progress parameter t goes from 0 (closed solid) to 1 (flat net). The requested steps (`steps`) are drawn side by side, at the same scale. The solid rests on its bottom face, which stays fixed: the other faces unfold around it. The net is chosen among several unfolding trees (breadth-first and depth-first traversal): the first one whose faces do not overlap is kept. Faces are opaque, shaded, and sorted from farthest to nearest; the closed solid is drawn without hidden edges.
/// Anchors, suffixed -1, -2, ... if there are multiple steps: "f0", "f1", ... (face centers) and "v0", "v1", ... (vertices, in the order of `vertices`; a vertex is taken from the first face in the tree that contains it).
/// With ocg.typ, `as-items: true` returns the commands in screen coordinates (2D) instead of a canvas, for `ocg-canvas` (which only needs the same `length`); `steps-group: "id"` puts step i in group "id-i", like the OCGs of `ocg-steps("id", n)`, and `overlay: true` overlaps the steps in the same place: one step per layer.
/// ```example
/// // Usage examples:
/// #polyunfold(steps: (0, 0.4, 0.75, 1), labels: ($t = 0$, $t = 0.4$, $t = 0.75$, $t = 1$))
/// ```
/// ```example
/// // Flat net, at true scale, of a pyramid
/// #polyunfold(vertices: regpyramid(5, side: 2, height: 3), view: "top")
/// ```
/// ```example
/// // One color per face and vertex numbers
/// #polyunfold(t: 0, length: 1.2cm,
///   palette: (red, green, blue, yellow, orange, purple).map(c => c.lighten(60%)),
///   more: {
///     import cetz.draw: *
///     for i in range(8) {
///       content("v" + str(i), text(size: 8pt, str(i)), anchor: "south-west", padding: 0.05)
///     }
///   })
/// ```
/// ```example
/// // One step per layer, with ocg-steps navigation (requires ocg.typ and ocg_postprocess.py)
/// #import "@preview/millefeuille:0.1.0":ocgen
/// #import ocgen:*
/// #ocg-steps("depl", 3)
/// #ocg-canvas(cetz, polyunfold(steps: (0, 0.5, 1), as-items: true, overlay: true, steps-group: "depl"), length: 0.8cm)
/// #ocg-steps-nav("depl", prev: true)
/// ```
/// -> content
#let polyunfold(
  /// Vertices of the convex polyhedron (by default the cube [-1, 1]³), as for polysection; solidvertices functions provide some -> array
  vertices: (
    (-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1),
    (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1),
  ),
  /// Values of the unfolding parameter t to display side by side, from 0 (closed solid) to 1 (flat net).
  /// By default (0, 0.5, 1), or (1,) with view: "top" -> auto | array
  steps: auto,
  /// Single value of t (takes precedence over steps) -> none | int | float
  t: none,
  /// Index of the face that stays fixed; auto: the bottom face -> auto | int
  root: auto,
  /// "Upward" direction, used to identify the bottom face -> array
  up: (0, 1, 0),
  /// "oblique": oblique projection x, y, z (by default); "top": flat net viewed from above, at true scale, oriented like the oblique view -> str
  view: "oblique",
  /// Number of figures per row; auto: all on a single row -> auto | int
  columns: auto,
  /// Spacing between figures (coordinate units) -> int | float
  gap: 0.8,
  /// Captions placed below the figures (one per step) -> none | array
  labels: none,
  /// Arrows between two consecutive figures in the same row -> bool
  arrows: true,
  /// Face color -> color
  fill: rgb("#a9cce3"),
  /// Color of the face that stays fixed (the base) -> color
  base-fill: rgb("#f5b7b1"),
  /// Face colors, repeated if needed; replaces fill and base-fill -> none | array
  palette: none,
  /// Edge stroke -> stroke
  edge-stroke: 0.7pt + black,
  /// Screen image of the unit vector of the x-axis (oblique view, as for polysection); no effect with view: "top" -> array
  x: (1, 0),
  /// Screen image of the unit vector of the y-axis (oblique view) -> array
  y: (0, 1),
  /// Screen image of the unit vector of the z-axis, i.e., depth (oblique view) -> array
  z: (-0.5, -0.5),
  /// Additional CeTZ commands drawn in the same canvas; the first figure keeps its original coordinates, anchors exist for all (with as-items, coordinates are screen coordinates: use anchors) -> content
  more: (),
  /// Drawing scale: length of one coordinate unit -> length
  length: 1cm,
  /// Rotation angle of the drawing in view:"top" -> angle
  angle: 0deg,
  /// Returns the list of CeTZ commands, in screen coordinates (2D), instead of a canvas, to place it in `ocg-canvas` (give it the same `length`) -> bool
  as-items: false,
  /// Prefix for step groups: step i is in ocg-group "prefix-i", like the OCGs of `ocg-steps("prefix", n)`; no effect if as-items is false -> none | str
  steps-group: none,
  /// Overlaps steps in the same place instead of placing them side by side (one step per layer); `columns`, `gap`, and `arrows` are then ignored -> bool
  overlay: false,
) = {}

/// Displays a cylinder, its net, and intermediate steps of its unfolding (CeTZ).
/// The progress parameter t goes from 0 (closed solid) to 1 (flat net). The base disk stays fixed; the lateral surface unrolls (preserving arc lengths) into a rectangle of length 2πr tangent to the disk, and the second disk tilts with it. Faces are opaque, shaded, and sorted from farthest to nearest.
/// With `cotes: true`, dimensions are added (r, h on the closed solid; 2πr, h, r on the net); labels are outside for heights and below the lines for the others.
/// Anchors, suffixed -1, -2, ... if there are multiple steps: "c0" (center of the fixed disk), "c1" (center of the second disk), "pc", "qc" (contact points, bottom and top), "cote-r", "cote-h", "cote-p" (midpoints of dimension lines).
/// With `base-ratio`, you choose where each disk touches the lateral surface of the net (ratio measured from the left end in top view): one number for both disks, or (bottom, top) to place them independently.
/// With ocg.typ, `as-items: true` returns the commands in screen coordinates (2D) instead of a canvas, for `ocg-canvas` (which only needs the same `length`); `steps-group: "id"` puts step i in group "id-i", like the OCGs of `ocg-steps("id", n)`, and `overlay: true` overlaps the steps in the same place: one step per layer.
/// `cotes-group: "name"` puts the dimensions of all steps into a separate group.
/// ```example
/// // Usage examples:
/// #cylunfold(steps: (0, 0.3, 0.6, 1))
/// ```
/// ```example
/// // Dimensions on the closed solid
/// #cylunfold(t: 0, cotes: true)
/// ```
/// ```example
/// // Flat net with true values
/// #cylunfold(view: "top", cotes: true, radius: 1.5, height: 2.5, cote-labels: auto, cote-unit: "cm")
/// ```
/// ```example
/// // Disks offset on the net (at 25% and 75% of the rectangle's length)
/// #cylunfold(view: "top", cotes: true, base-ratio: (0.25, 0.75))
/// ```
/// ```example
/// Unfolding in four layers, with one caption per step
/// #import "@preview/millefeuille:0.1.0":ocgen
/// #import ocgen:*
/// #ocg-steps("depl", 4)
/// #ocg-canvas(cetz, cylunfold(steps: (0, 0.3, 0.6, 1), as-items: true, overlay: true, steps-group: "depl", labels: ($t = 0$, $t = 0.3$, $t = 0.6$, $t = 1$)), length: 0.7cm)
/// #ocg-steps-nav("depl", prev: true)
/// ```
/// -> content
#let cylunfold(
  /// Cylinder radius -> int | float
  radius: 1,
  /// Cylinder height -> int | float
  height: 2,
  /// Center of the base disk, which stays fixed -> array
  base: (0, 0, 0),
  /// Axis direction, from the base disk toward the other disk (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Direction, in the base plane, of the point where the solid touches its net; auto: the side opposite to the viewer, so the net unfolds toward the back -> auto | array
  contact: auto,
  /// Position of the disk(s) along the lateral surface of the net: ratio between 0 and 1 measured from the left end of the rectangle in top view (0.5: in the middle); one number for both disks, or an array (bottom, top) to place them independently -> int | float | array
  base-ratio: 0.5,
  /// Values of the unfolding parameter t to display side by side, from 0 (closed solid) to 1 (flat net).
  /// By default (0, 0.5, 1), or (1,) with view: "top" -> auto | array
  steps: auto,
  /// Single value of t (takes precedence over steps) -> none | int | float
  t: none,
  /// "oblique": oblique projection x, y, z (by default); "top": flat net viewed from above, at true scale, oriented like the oblique view -> str
  view: "oblique",
  /// Number of figures per row; auto: all on a single row -> auto | int
  columns: auto,
  /// Spacing between figures (coordinate units) -> int | float
  gap: 0.8,
  /// Captions placed below the figures (one per step) -> none | array
  labels: none,
  /// Arrows between two consecutive figures in the same row -> bool
  arrows: true,
  /// Face color -> color
  fill: rgb("#a9cce3"),
  /// Color of the fixed disk -> color
  base-fill: rgb("#f5b7b1"),
  /// Color of the second disk -> color
  top-fill: rgb("#f9e79f"),
  /// Mesh resolution of the lateral surface (number of facets per turn) -> int
  segments: 60,
  /// Adds dimensions: r and h on the closed solid (t = 0, oblique view); 2πr, h, and r on the net (view: "top") -> bool
  cotes: false,
  /// Dimension labels: dictionary (r:, h:, g:, p:, a:) whose values replace symbolic labels (auto gives the true value), or auto to replace all -> auto | dictionary
  cote-labels: (:),
  /// Dimension color -> color
  cote-color: rgb("#7b241c"),
  /// Unit added to lengths in auto mode, e.g. "cm" -> none | str
  cote-unit: none,
  /// Number of decimal places in auto mode -> int
  cote-digits: 2,
  /// Decimal separator in auto mode: "," or "." -> str
  cote-decimal: ",",
  /// Edge stroke -> stroke
  edge-stroke: 0.7pt + black,
  /// Screen image of the unit vector of the x-axis (oblique view, as for polysection); no effect with view: "top" -> array
  x: (1, 0),
  /// Screen image of the unit vector of the y-axis (oblique view) -> array
  y: (0, 1),
  /// Screen image of the unit vector of the z-axis, i.e., depth (oblique view) -> array
  z: (-0.5, -0.5),
  /// Additional CeTZ commands drawn in the same canvas; the first figure keeps its original coordinates, anchors exist for all (with as-items, coordinates are screen coordinates: use anchors) -> content
  more: (),
  /// Drawing scale: length of one coordinate unit -> length
  length: 1cm,
  /// Rotation angle of the drawing in view:"top" -> angle
  angle: 0deg,
  /// Returns the list of CeTZ commands, in screen coordinates (2D), instead of a canvas, to place it in `ocg-canvas` (give it the same `length`) -> bool
  as-items: false,
  /// Prefix for step groups: step i is in ocg-group "prefix-i", like the OCGs of `ocg-steps("prefix", n)`; no effect if as-items is false -> none | str
  steps-group: none,
  /// Name of an ocg-group containing the dimensions of all steps, instead of leaving them in their step's group; no effect if as-items is false -> none | str
  cotes-group: none,
  /// Overlaps steps in the same place instead of placing them side by side (one step per layer); `columns`, `gap`, and `arrows` are then ignored -> bool
  overlay: false,
) = {}

/// Displays a cone, its net, and intermediate steps of its unfolding (CeTZ).
/// The progress parameter t goes from 0 (closed solid) to 1 (flat net). The base disk stays fixed; the lateral surface unrolls into a circular sector of radius equal to the slant height, tangent to the disk. Faces are opaque, shaded, and sorted from farthest to nearest.
/// With `cotes: true`, dimensions are added (r, h, g on the closed solid; g, 2πr, sector angle, and r on the net); labels are outside for slant heights and below the lines for the others.
/// Anchors, suffixed -1, -2, ... if there are multiple steps: "c0" (base center), "s" (apex), "pc" (contact point), "cote-r", "cote-h", "cote-g", "cote-p", "cote-a" (midpoints of dimension lines).
/// With `base-ratio`, you choose where the base disk touches the sector arc (ratio measured from the left end of the arc in top view).
/// With ocg.typ, `as-items: true` returns the commands in screen coordinates (2D) instead of a canvas, for `ocg-canvas` (which only needs the same `length`); `steps-group: "id"` puts step i in group "id-i", like the OCGs of `ocg-steps("id", n)`, and `overlay: true` overlaps the steps in the same place: one step per layer.
/// `cotes-group: "name"` puts the dimensions of all steps into a separate group.
/// ```example
/// // Usage examples:
/// #coneunfold(steps: (0, 0.3, 0.6, 1))
/// ```
/// ```example
/// // Dimensions on the closed solid, with true values
/// #coneunfold(t: 0, cotes: true, radius: 1.5, height: 2.5, cote-labels: auto, cote-unit: "cm")
/// ```
/// ```example
/// // Flat net: slant height, arc length 2πr, and sector angle
/// #coneunfold(view: "top", cotes: true, radius: 3, height: 4, cote-labels: auto, cote-unit: "cm", length: 0.6cm)
/// ```
/// ```example
/// // Base disk placed at 20% of the arc, from the left
/// #coneunfold(view: "top", cotes: true, base-ratio: 0.2)
/// ```
/// ```example
/// // Flat net whose dimensions form a layer, shown or hidden by a clickable zone
/// #import "@preview/millefeuille:0.1.0":ocgen
/// #import ocgen:*
/// #ocg-canvas(cetz, coneunfold(view: "top", cotes: true, as-items: true, cotes-group: "cotes"), length: 0.7cm)
/// #ocg-zone("cotes")[Cotes]
/// ```
/// -> content
#let coneunfold(
  /// Cone radius -> int | float
  radius: 1,
  /// Cone height -> int | float
  height: 2,
  /// Center of the base disk, which stays fixed -> array
  base: (0, 0, 0),
  /// Axis direction, from base toward apex (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Direction, in the base plane, of the point where the solid touches its net; auto: the side opposite to the viewer, so the net unfolds toward the back -> auto | array
  contact: auto,
  /// Position of the base disk along the sector arc: ratio between 0 and 1 measured from the left end of the arc in top view (0.5: in the middle) -> int | float
  base-ratio: 0.5,
  /// Values of the unfolding parameter t to display side by side, from 0 (closed solid) to 1 (flat net). By default (0, 0.5, 1), or (1,) with view: "top" -> auto | array
  steps: auto,
  /// Single value of t (takes precedence over steps) -> none | int | float
  t: none,
  /// "oblique": oblique projection x, y, z (by default); "top": flat net viewed from above, at true scale, oriented like the oblique view -> str
  view: "oblique",
  /// Number of figures per row; auto: all on a single row -> auto | int
  columns: auto,
  /// Spacing between figures (coordinate units) -> int | float
  gap: 0.8,
  /// Captions placed below the figures (one per step) -> none | array
  labels: none,
  /// Arrows between two consecutive figures in the same row -> bool
  arrows: true,
  /// Face color -> color
  fill: rgb("#a9cce3"),
  /// Base color -> color
  base-fill: rgb("#f5b7b1"),
  /// Mesh resolution of the lateral surface (number of facets per turn) -> int
  segments: 60,
  /// Adds dimensions: r, h, and g on the closed solid (t = 0, oblique view); g, 2πr, sector angle (key a), and r on the net (view: "top") -> bool
  cotes: false,
  /// Dimension labels: dictionary (r:, h:, g:, p:, a:) whose values replace symbolic labels (auto gives the true value), or auto to replace all -> auto | dictionary
  cote-labels: (:),
  /// Dimension color -> color
  cote-color: rgb("#7b241c"),
  /// Unit added to lengths in auto mode, e.g. "cm" -> none | str
  cote-unit: none,
  /// Number of decimal places in auto mode -> int
  cote-digits: 2,
  /// Decimal separator in auto mode: "," or "." -> str
  cote-decimal: ",",
  /// Edge stroke -> stroke
  edge-stroke: 0.7pt + black,
  /// Screen image of the unit vector of the x-axis (oblique view, as for polysection); no effect with view: "top" -> array
  x: (1, 0),
  /// Screen image of the unit vector of the y-axis (oblique view) -> array
  y: (0, 1),
  /// Screen image of the unit vector of the z-axis, i.e., depth (oblique view) -> array
  z: (-0.5, -0.5),
  /// Additional CeTZ commands drawn in the same canvas; the first figure keeps its original coordinates, anchors exist for all (with as-items, coordinates are screen coordinates: use anchors) -> content
  more: (),
  /// Drawing scale: length of one coordinate unit -> length
  length: 1cm,
  /// Rotation angle of the drawing in view:"top" -> angle
  angle: 0deg,
  /// Returns the list of CeTZ commands, in screen coordinates (2D), instead of a canvas, to place it in `ocg-canvas` (give it the same `length`) -> bool
  as-items: false,
  /// Prefix for step groups: step i is in ocg-group "prefix-i", like the OCGs of `ocg-steps("prefix", n)`; no effect if as-items is false -> none | str
  steps-group: none,
  /// Name of an ocg-group containing the dimensions of all steps, instead of leaving them in their step's group; no effect if as-items is false -> none | str
  cotes-group: none,
  /// Overlaps steps in the same place instead of placing them side by side (one step per layer); `columns`, `gap`, and `arrows` are then ignored -> bool
  overlay: false,
) = {}

/// Vertices of a regular polygon in the plane perpendicular to `axis`, counterclockwise around the axis.
/// The polygon is defined by its number of sides and by its circumradius or side length. Points are planar: they serve to draw the polygon, not as `vertices` for a solid.
/// ```example
/// // Usage example:
/// #cetz.canvas({
///   import cetz.draw: *
///   line(..regpolygon(5, side: 2, axis: (0, 0, 1)), close: true)
/// })
/// ```
/// -> array (of points (x, y, z))
#let regpolygon(
  /// Number of sides (at least 3) -> int
  n,
  /// Radius of the circumscribed circle (or sphere), i.e. distance from center to a vertex;
  /// give radius OR side, not both (default radius: 1) -> none | int | float
  radius: none,
  /// Length of one side (of an edge for a solid); give side OR radius -> none | int | float
  side: none,
  /// Polygon center -> array
  center: (0, 0, 0),
  /// Normal to the polygon's plane (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Additional rotation around the axis, in degrees, counterclockwise -> int | float
  phase: 0,
  /// "side": a side of the base polygon faces the viewer (+z direction of the oblique view);
  /// "vertex": a vertex faces the viewer -> str
  start: "side",
) = {}

/// Vertices of a regular pyramid: the n base vertices (counterclockwise around the axis), then the apex of the pyramid last. To be used as `vertices:` of `polysection` or `polyunfold`.
/// ```example
/// // Usage examples:
/// #polysection(1, 1, 0, -0.1, vertices: regpyramid(5, side: 2, height: 3))
/// ```
/// ```example
/// // Unfolding a square-based pyramid
/// #polyunfold(vertices: regpyramid(4, side: 2, height: 3), steps: (0, 0.5, 1), length: 0.5cm)
/// ```
/// -> array (of points (x, y, z))
#let regpyramid(
  /// Number of sides of the base (at least 3) -> int
  n,
  /// Radius of the circumscribed circle (or sphere), i.e. distance from center to a vertex;
  /// give radius OR side, not both (default radius: 1) -> none | int | float
  radius: none,
  /// Length of one side (of an edge for a solid); give side OR radius -> none | int | float
  side: none,
  /// Pyramid height -> int | float
  height: 1,
  /// Base center (or midpoint of height with centered: true) -> array
  center: (0, 0, 0),
  /// Axis direction, upward (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Additional rotation around the axis, in degrees, counterclockwise -> int | float
  phase: 0,
  /// "side": a side of the base polygon faces the viewer (+z direction of the oblique view);
  /// "vertex": a vertex faces the viewer -> str
  start: "side",
  /// true: `center` is the midpoint of the height instead of the base center -> bool
  centered: false,
) = {}

/// Vertices of a right regular prism: the n base vertices, then the n top-face vertices in the same order. To be used as `vertices:` of `polysection` or `polyunfold`.
/// ```example
/// // Usage examples:
/// #polysection(1, 0.4, 0, 0.2, vertices: regprism(6, radius: 1.2, height: 2.5))
/// ```
/// ```example
/// // Flat net of a triangular-based prism
/// #polyunfold(vertices: regprism(3, side: 1, height: 2), view: "top")
/// ```
/// -> array (of points (x, y, z))
#let regprism(
  /// Number of sides of the base (at least 3) -> int
  n,
  /// Radius of the circumscribed circle (or sphere), i.e. distance from center to a vertex; give radius OR side, not both (default radius: 1) -> none | int | float
  radius: none,
  /// Length of one side (of an edge for a solid); give side OR radius -> none | int | float
  side: none,
  /// Prism height -> int | float
  height: 1,
  /// Base center (or midpoint of height with centered: true) -> array
  center: (0, 0, 0),
  /// Axis direction, upward (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Additional rotation around the axis, in degrees, counterclockwise -> int | float
  phase: 0,
  /// "side": a side of the base polygon faces the viewer (+z direction of the oblique view); "vertex": a vertex faces the viewer -> str
  start: "side",
  /// true: `center` is the midpoint of the height instead of the base center -> bool
  centered: false,
) = {}

/// Vertices of an antiprism: like a prism, but the top face is rotated by 180°/n relative to the base, giving triangular lateral faces. Same conventions as `regprism`.
/// ```example
/// // Usage example:
/// #polyunfold(vertices: regantiprism(5, radius: 1.2, height: 1.2), view: "top")
/// ```
/// -> array (of points (x, y, z))
#let regantiprism(
  /// Number of sides of each base (at least 3) -> int
  n,
  /// Radius of the circumscribed circle (or sphere), i.e. distance from center to a vertex; give radius OR side, not both (default radius: 1) -> none | int | float
  radius: none,
  /// Length of one side (of an edge for a solid); give side OR radius -> none | int | float
  side: none,
  /// Distance between the planes of the two bases -> int | float
  height: 1,
  /// Base center (or midpoint of height with centered: true) -> array
  center: (0, 0, 0),
  /// Axis direction, upward (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Additional rotation around the axis, in degrees, counterclockwise -> int | float
  phase: 0,
  /// "side": a side of the base polygon faces the viewer (+z direction of the oblique view); "vertex": a vertex faces the viewer -> str
  start: "side",
  /// true: `center` is the midpoint of the height instead of the base center -> bool
  centered: false,
) = {}

/// Vertices of a bipyramid: the n vertices of the middle polygon, then the top vertex, then the bottom vertex.
/// ```example
/// // Usage example:
/// #polysection(0, 1, 0, -0.5, vertices: regbipyramid(5, side: 2, height: 3))
/// ```
/// -> array (of points (x, y, z))
#let regbipyramid(
  /// Number of sides of the middle polygon (at least 3) -> int
  n,
  /// Radius of the circumscribed circle (or sphere), i.e. distance from center to a vertex;
  /// give radius OR side, not both (default radius: 1) -> none | int | float
  radius: none,
  /// Length of one side (of an edge for a solid); give side OR radius -> none | int | float
  side: none,
  /// Height of each pyramid (distance from the middle polygon to each apex) -> int | float
  height: 1,
  /// Center of the middle polygon -> array
  center: (0, 0, 0),
  /// Axis direction, upward (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Additional rotation around the axis, in degrees, counterclockwise -> int | float
  phase: 0,
  /// "side": a side of the base polygon faces the viewer (+z direction of the oblique view);
  /// "vertex": a vertex faces the viewer -> str
  start: "side",
) = {}

/// Vertices of a regular polyhedron (Platonic solid): "tétraèdre", "cube", "octaèdre", "dodécaèdre", or "icosaèdre" (English names are accepted). The solid rests on one of its faces, with the axis pointing upward, and one side of that face faces the viewer; this is also the face that `polyunfold` leaves fixed by default.
/// ```example
/// // Usage examples:
/// #polysection(0.3, 1, 0.2, 0, vertices: regpolyhedron("dodécaèdre", side: 1))
/// ```
/// ```example
/// // Flat net of an icosahedron
/// #polyunfold(vertices: regpolyhedron("icosaèdre", side: 1.5), view: "top", length: 0.6cm)
/// ```
/// -> array (of points (x, y, z))
#let regpolyhedron(
  /// Polyhedron name: "tétraèdre", "cube", "octaèdre", "dodécaèdre", or "icosaèdre" -> str
  name,
  /// Radius of the circumscribed circle (or sphere), i.e. distance from center to a vertex;
  /// give radius OR side, not both (default radius: 1) -> none | int | float
  radius: none,
  /// Length of one side (of an edge for a solid); give side OR radius -> none | int | float
  side: none,
  /// Solid center -> array
  center: (0, 0, 0),
  /// Axis direction, upward (need not be unit length) -> array
  axis: (0, 1, 0),
  /// Additional rotation around the axis, in degrees, counterclockwise -> int | float
  phase: 0,
) = {}
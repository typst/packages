///! Restrict layers to the facet panels that match a filter.
///!
///! \@at-panel tags a layer record; the facet partition reads the tag
///! through `panel-matches` and leaves the layer out of the other panels.

#import "../utils/errors.typ": fail-enum, fail-type
#import "../utils/types.typ": level-key

/// Restrict a layer to the facet panels that match a filter.
///
/// The layer draws only in the panels that `where` selects, and its stat runs only on the data of those panels. Free scales fit only what the panels draw: under `facet-wrap` each panel fits its own layers, and under the grid of `facet-grid` an axis fits what any panel of its column (x) or row (y) draws. Fixed scales and legends train on the data of the selected panels. The panels themselves come from the data of every layer, so a level that only an excluded layer carries still lays out a panel, drawn without it. On a plot without facets, the layer draws as usual.
///
/// *Experimental.*
///
/// - layers: A layer, or an array of layers. An array comes back as an array: spread it into `layers:` with `..`.
/// - where: A dictionary of facet variable to value, or a function. A dictionary such as `(g: "a")` selects the panels whose facet variable `g` has the value `"a"`. An array value such as `(g: ("a", "b"))` selects any of the values, and `none` selects the panel of missing values. Values compare as text, so `(g: 1)` selects the level `1`. Each key must be a facet variable of the plot, every key must match, and the dictionary must select at least one panel. A function receives a dictionary of the panel's facet values, as text (`none` for the missing panel), and returns `true` to draw the layer.
///
/// Returns: The layer, or the array of layers, tagged with `where`.
///
/// See also: `facet-wrap`, `facet-grid`.
///
/// Draw a reference line in panel `a` only.
///
/// ```typst
/// #plot(
///   data: (
///     (x: 1, y: 1, g: "a"), (x: 2, y: 3, g: "a"),
///     (x: 1, y: 2, g: "b"), (x: 2, y: 1, g: "b"),
///   ),
///   mapping: aes(x: "x", y: "y"),
///   layers: (
///     geom-point(),
///     at-panel(geom-hline(yintercept: 2, linetype: "dashed"), (g: "a")),
///   ),
///   facet: facet-wrap("g"),
///   width: 10cm,
///   height: 5cm,
/// )
/// ```
#let at-panel(layers, where) = {
  let scope = "at-panel"
  if type(where) != dictionary and type(where) != function {
    fail-type(scope, "where", where, "a dictionary or a function")
  }
  let tag(layer) = {
    if type(layer) != dictionary or layer.at("kind", default: none) != "layer" {
      fail-type(scope, "layers", layer, "a layer or an array of layers")
    }
    layer.insert("at-panel", where)
    layer
  }
  if type(layers) == array { layers.map(tag) } else { tag(layers) }
}

/// Whether a layer draws in a panel.
///
/// - layer: Layer record, tagged or not by `at-panel`.
/// - values: Dictionary of facet variable to the panel's level, as text, or `none` for the missing panel.
///
/// Returns: `true` when the layer draws in the panel.
#let panel-matches(layer, values) = {
  let scope = "at-panel"
  let where = layer.at("at-panel", default: none)
  if where == none { return true }
  if type(where) == function {
    let drawn = where(values)
    if type(drawn) != bool {
      fail-type(scope, "where result", drawn, "a boolean")
    }
    return drawn
  }
  for (var, wanted) in where.pairs() {
    if var not in values {
      fail-enum(
        scope,
        "facet variable",
        var,
        values.keys(),
        hint: "Use the variables passed to facet-wrap() or facet-grid().",
      )
    }
    let wanted = if type(wanted) == array { wanted } else { (wanted,) }
    let got = level-key(values.at(var))
    if not wanted.any(w => level-key(w) == got) { return false }
  }
  true
}

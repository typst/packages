// ocg_en.typ — PDF layers (OCG) for Typst, to be used together with ocgpp_en.py
//
// Principle: each piece of content to be put in a layer is marked with a
// pdf.artifact (kind: "watermark") and registered by an invisible link
// "ocg-def:…" that carries its NAME. The post-processor then turns each
// marker into an OCG; two markers with the same name share the same OCG.
//
// Names must stay simple (letters, digits, - and _).
//
// Functions:
//   ocg-layer(name, content)      content placed in the OCG "name" (printocg, viewocg, exportocg: see _mode below)
//                                 parent: "A": layer "under" A (equivalent to a nested layer: visible only if A AND this layer
//                                 are active; filed under A in the Layers panel). The content stays written next to A's,
//                                 never inside it (Typst only keeps the outer layer's marker). Also: gap, gapinline,
//                                 correction-ocg, correction-flow; ocg-canvas / ocg-fletcher / ocg-passes: parents: (child: "parent")
//   ocg-link(dest, content)       link highlighted (colour, frame) on screen, normal when printed (ocgcolorlinks);
//                                 global rule: #show: ocg-colorlinks.with(color: blue, stroke: 0.5pt + blue)
//   ocg-link-inline(dest, content) BREAKABLE variant of ocg-link (the text wraps onto several lines): a single copy of the text;
//                                 frame, background and line drawn line by line by ocgpp_en.py; url-color, url-stroke...:
//                                 distinct look for links to an address (text) and internal links
//   ocg-sort-table(headers, rows)  table sortable by clicking on the headers (one OCG per possible sort); ▲ ▼ arrows with
//                                 toggle-order, small × to go back to the opening state with reset
//   ocg-scope(scope)[content]     namespace (active with ocgpp_en.py --scope, otherwise ignored)
//   ocg-zone(name, content)       clickable zone that toggles the OCG "name"
//   ocg-zone-all(content)         clickable zone acting on all OCGs (or on a list)
//   ocg-step-zone(names, content) sequential clickable zone: one more step each click (dir: "prev": one fewer)
//   ocg-stepper(names)            "Next step" and "Reset" buttons (and "Previous": prev: true)
//   ocg-goto(names, k, content)   clickable zone: shows the first k OCGs of the list, hides the others
//   ocg-when(expr, content)       content visible only if the expression on OCGs is true
//                                 (ocg-all, ocg-any, ocg-not to combine)
//   ocg-hover(names, content)     zone: the OCGs are shown AS LONG AS the mouse hovers over it
//   hover-word(content)           word revealed (or hidden) by hovering; hover-phrase(text): a sentence, word by word
//   ocg-steps(id, n)              declares n numbered steps (Beamer / Touying style);
//   ocg-uncover(id, spec, content), ocg-only(id, spec, content)   content visible at certain steps;
//   ocg-steps-nav(id), ocg-steps-zone(id, …), ocg-steps-goto(id, k, …)   navigation buttons
//   ocg-radio(names…, group:)     "radio button" group: only one OCG visible at a time
//   ocg-cycle(group, name, content)  clickable zone: shows "name", hides the rest of the group
//                                 (creates the group / adds "name" to it if needed)
//   ocg-group(name, elements…)    CeTZ / fletcher elements of the OCG "name"
//   ocg-canvas(cetz, body)        CeTZ canvas whose ocg-groups become layers
//   ocg-fletcher(fletcher, …)     fletcher diagram whose ocg-groups become layers
//   ocg-passes(names, render)     generic: any figure that can be "hidden"
//   gap(body)                     hideable answer, click on the dots
//   gapinline(body)               INLINE hideable answer, no box: can wrap onto the next line;
//                                 line (c:, stroke: any Typst stroke) visible when it is hidden
//                                 (cue: false or stroke: none to remove it; an up-to-date ocgpp_en.py is required)
//   ocg-zone-cue(name, content)   ocg-zone + dotted line under the zone when the OCG is hidden
//   ocg-hide-aware(doc)           show rule: layers written in hidden content (hide, Touying's #pause...) are not registered
//                                 (#show: ocg-hide-aware, needed with Touying)
//   code-gap(block) / code-gaps   gaps in a code block: "@@answer@@" becomes a gap
//   correction-ocg(body)          hideable content, click on the reserved area
//   correction-flow(body)         BREAKABLE hideable content (can be split by a page break), dotted line when hidden

#let _ocg-n = counter("ocg-n")

// Namespaces. Any name used in ocg-scope("ex1")[…] receives "@ex1"; the
// post-processor decides (--scope) whether "name@ex1" is an OCG distinct from "name".
// Without the option, scopes are ignored and nothing changes. Nested scopes: "ex1/q2".
// A name that already contains "@" is left as is ("name@ex2": another scope;
// "name@": global name).
#let _scope = state("ocg-scope", "")
#let _nm(name, scope) = if "@" in name or scope == "" { name } else { name + "@" + scope }
#let _nms(names, scope) = {
  let ns = if type(names) == str { (names,) } else { names }
  ns.map(n => _nm(n, scope)).join(",", default: "")
}
// Namespace: every OCG name used in `body` receives the suffix "@name" (nested scopes: "ex1/q2").
// With `ocgpp_en.py --scope`, "name@ex1" is an OCG distinct from "name"; without this option, scopes
// are ignored and nothing changes. A name that already contains "@" is left as is ("name@ex2": another scope;
// "name@": global name).
// ```example
// #ocg-scope("ex1")[Exercise 1: #gap[42]]
// #ocg-scope("ex2")[Exercise 2: #gap[17]]
// ```
// -> content
#let ocg-scope(
  // Name of the scope -> str
  name,
  // Content whose OCG names receive the scope -> content
  body,
) = context {
  let prev = _scope.get()
  _scope.update(if prev == "" { name } else { prev + "/" + name })
  body
  _scope.update(prev)
}

// Code of a usage mode (printocg, viewocg or exportocg) for the layer `name`: the "always" code, the "never" code, or "" (nothing is forced).
// See ocg-layer for the accepted values.
#let _mode(x, name, always, never, what) = {
  let v = if type(x) == dictionary { x.at(name, default: "ifvisible") } else { x }
  let v = if v == auto { "ifvisible" } else if v == true { "always" } else if v == false { "never" } else { v }
  assert(v in ("ifvisible", "always", "never"),
    message: what + ": \"ifvisible\", \"always\" or \"never\" (received: " + repr(v) + ")")
  if v == "always" { always } else if v == "never" { never } else { "" }
}
#let _um(name, printocg, viewocg, exportocg) = (
  _mode(printocg, name, "p", "n", "printocg") + _mode(viewocg, name, "v", "h", "viewocg")
  + _mode(exportocg, name, "e", "x", "exportocg")
)

// Hidden content. `hide` (and therefore Touying's `#pause`, `#uncover`...) keeps the counter and state updates of its
// content but drops its links and its pdf.artifact markers: a layer written in hidden content would step `_ocg-n`
// without leaving a definition or a marker in the PDF, which shifts the numbering of all the following layers.
// `ocg-hide-aware` records when we are inside a `hide`, and ocg-layer / ocg-when then just return their body.
#let _hidden = state("ocg-hidden", 0)

// Show rule that makes ocg_en.typ aware of `hide`: layers written in hidden content are not registered.
// Needed with Touying (#pause, #uncover, #only with the default "hide" cover); to be placed BEFORE the
// theme's show rule.
// ```example
// #show: ocg-hide-aware
// ```
// -> content
#let ocg-hide-aware(
  // The document (`show:` rule) -> content
  doc,
) = {
  show hide: it => {
    _hidden.update(n => n + 1)
    it
    _hidden.update(n => n - 1)
  }
  doc
}

#let _depth = state("ocg-depth", 0)
// Name (with its scope) of the layer we are inside, or none: an ocg-link-inline attaches its highlighting to it.
#let _enclosing = state("ocg-enclosing", none)
// Names of the layers encountered INSIDE another layer (see _wrap).
#let _nested = state("ocg-nested", ())
#let _nest-msg(name) = (
  "nested layer: \"" + name + "\" is used inside another "
  + "layer (ocg-layer, ocg-group, gap, correction-ocg, ocg-canvas or ocg-when). Layers must be "
  + "siblings, not nested: move it out of the other layer's body and declare the dependency with parent: \"A\"."
)

// Puts `body` in a pdf.artifact and checks that no EMITTED layer is nested inside it.
// Typst only keeps the marker of the OUTER layer: a nested layer would have no
// marker in the PDF and would shift all the following names.
// Detection is not done when entering the inner layer (it may only be MEASURED, never
// emitted: this is the case of a gap outside an ocg-group in an ocg-canvas, hidden by cetz.draw.hide in
// the passes of the other layers), but here, on exit: an inner layer that is really
// in the document has recorded its name in _nested; a layer that is only measured leaves nothing there.
// To be called inside a `context`.
#let _wrap(kind, body) = {
  let loc = here()
  _depth.update(1)
  pdf.artifact(kind: kind, body)
  // Sentinel: EMPTY artifact of kind "page", which closes the layer. A layer split by a
  // page break yields one marker per page; the post-processor puts in the same layer all the
  // markers located before the next sentinel. (Do not use pdf.artifact(kind: "page") elsewhere.)
  pdf.artifact(kind: "page")[]
  _depth.update(0)
  context {
    let found = _nested.get().slice(_nested.at(loc).len())
    if found.len() > 0 { assert(false, message: _nest-msg(found.first())) }
  }
}

// Puts `body` in the PDF layer (OCG) "name".
// The content is marked by a pdf.artifact and registered by an invisible link that carries its name; the post-processor
// `ocgpp_en.py` then turns each marker into an OCG, and two layers with the same name share the same OCG.
// Names must stay simple (letters, digits, - and _). The content stays in the document flow (its space is
// reserved when the layer is hidden); it must neither be split between two pages nor contain another layer: layers
// must be siblings, not nested, and the dependency is declared with `parent`.
// `printocg`, `viewocg` and `exportocg` (as in ocgx2) are usage states: the user can still toggle the layer.
// ```example
// Answer: #ocg-layer("sol")[$x = 3$]
// ```
// ```example
// //Layer visible when the document opens, with a child layer that is never printed
// #ocg-layer("a", on: true)[Layer A] #ocg-layer("b", parent: "a", printocg: "never")[Layer B, under A, not printed]
// ```
// -> content
#let ocg-layer(
  // Name of the OCG (letters, digits, - and _); two layers with the same name share the same OCG -> str
  name,
  // Content of the layer (neither split by a page break, nor containing another layer) -> content
  body,
  // Layer visible when the document opens -> bool
  on: false,
  // Kind of the pdf.artifact used as the marker -> str
  kind: "watermark",
  // Layer in the middle of a paragraph (a block-level place would split the paragraph) -> bool
  inline: false,
  // Name of a parent layer: the layer is only visible if the parent AND it are active, and it is
  // filed under the parent in the Layers panel; its content stays written next to the parent's,
  // never inside it -> none | str
  parent: none,
  // Layer when printing: "ifvisible" (nothing is forced: the layer follows its current state), "always"
  // (forced printed) or "never" (forced not printed); a dictionary gives one value per name, for example
  // (solution: "never"); true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Layer on screen, when the reader applies the view state (on opening): "ifvisible" (nothing
  // is forced: the layer follows its current state), "always" (forced visible) or "never" (forced hidden)
  // ; a dictionary gives one value per name, for example (solution: "never"); true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Layer on export (Acrobat: save as text or image): "ifvisible" (nothing is forced: the
  // layer follows its current state), "always" (forced exported) or "never" (forced not exported); a dictionary
  // gives one value per name, for example (solution: "never"); true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = context {
  if _hidden.get() > 0 {
    // Inside hidden content (hide, Touying's #pause): nothing is registered (see ocg-hide-aware).
    body
  } else if _depth.get() > 0 {
    // Inside another layer: neither marker nor registration. If this content ends up in the PDF,
    // the outer layer detects it (see _wrap); if it is only measured, nothing happens.
    _nested.update(a => a + (name,))
    body
  } else {
    assert(parent == none or parent != name, message: "ocg-layer: a layer cannot be its own parent (\"" + name + "\")")
    let n = _ocg-n.get().first()
    _ocg-n.step()
    // registration (invisible link, neutralised by the post-processor)
    let def = link(
      "ocg-def:" + str(n) + ":" + (if on { "1" } else { "0" }) + _um(name, printocg, viewocg, exportocg) + ":" + _nm(name, _scope.get())
        + (if parent != none { "^" + _nm(parent, _scope.get()) } else { "" }),
      box(width: 1pt, height: 1pt))
    // inline: true: layer in the middle of a paragraph (a block-level place would split the paragraph)
    if inline { box(width: 0pt, height: 0pt, place(top + left, def)) } else { place(top + left, def) }
    _enclosing.update(_nm(name, _scope.get()))
    _wrap(kind, body)
    _enclosing.update(none)
  }
}

// Clickable zone that toggles the OCG "name" (several zones are possible for the same name).
// ```example
// #ocg-zone("sol")[#box(stroke: 0.5pt, inset: 3pt)[Show the solution]] #ocg-layer("sol")[$x = 3$]
// ```
// -> content
#let ocg-zone(
  // Name of the OCG to toggle -> str
  name,
  // Content of the clickable zone -> content
  body,
) = context link("ocg-toggle:" + _nm(name, _scope.get()), body)
// Length in points, in the format expected by the post-processor (stroke of ocg-zone-cue).
#let _pt(x) = str(calc.round(x.to-absolute().pt(), digits: 3))
// Dots of `gap`: a row of full stops separated by narrow no-break spaces, in the current font. Their look is measured
// (ink height of the full stop, width of one unit, advance of the full stop) so that the line of `gapinline`,
// `correction-flow` and `ocg-zone-cue` can have the same dots. To be called inside a `context`.
#let _gap-dots() = {
  let dot = measure(text(top-edge: "bounds", bottom-edge: "bounds")[.])
  let pitch = measure([.#sym.space.nobreak.narrow]).width
  (
    thickness: dot.height,
    // zero-length dashes with round caps = round dots; the phase centres the first dot like the glyph
    dash: (array: (0.01pt, pitch - 0.01pt), phase: pitch - dot.width / 2),
    cap: "round",
  )
}
// `solid: true`: plain line by default (frames, backgrounds and underlines of breakable links) instead of the dots of `gap`.
#let _cue-spec(stroke, c, solid: false) = {
  let s = std.stroke(if stroke == auto { c } else { stroke })
  let paint = if s.paint == auto { c } else { s.paint }
  assert(type(paint) == color, message: "cue: the stroke colour must be a solid colour (no gradient or pattern)")
  // No dash given (stroke: auto, or a stroke without `dash`): the dots of `gap` (a plain line with `solid`)
  let gd = _gap-dots()
  let dots = s.dash == auto and not solid
  let w = if s.thickness != auto { s.thickness } else if dots { gd.thickness } else { 0.8pt }
  let wpt = w.to-absolute().pt()
  let dash = if dots { gd.dash } else if s.dash == auto { none } else { s.dash }
  // "dot" (Typst's "dotted" dashes) = dash as long as the line is thick
  let arr = if dash == none { () } else { dash.array.map(e => if e == "dot" { str(calc.round(wpt, digits: 3)) } else { _pt(e) }) }
  let phase = if dash == none { "0" } else { _pt(dash.phase) }
  let cap = if s.cap != auto { s.cap } else if dots { "round" } else { "butt" }
  rgb(paint).to-hex().slice(1, 7) + ";w=" + str(calc.round(wpt, digits: 3)) + ";d=" + arr.join(",") + ";p=" + phase + ";cap=" + cap
}
// Text percent-encoded (UTF-8), to write it in the address of a marker link.
#let _enc(t) = {
  let safe = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~"
  array(bytes(t)).map(b => if b < 128 and safe.contains(str.from-unicode(b)) { str.from-unicode(b) } else {
    "%" + (if b < 16 { "0" } else { "" }) + upper(str(b, base: 16))
  }).join("")
}
// Destination of a link, written for the post-processor: address (url=…) or position in the document (pg, x, y: in
// points from the top of the page), which Typst can resolve for a label or a location. To call inside a context.
#let _dest-spec(dest) = {
  if type(dest) == str { "url=" + _enc(dest) } else {
    let pos = if type(dest) == dictionary { dest } else if type(dest) == location { dest.position() } else { locate(dest).position() }
    "pg=" + str(pos.page) + "&x=" + _pt(pos.at("x", default: 0pt)) + "&y=" + _pt(pos.at("y", default: 0pt))
  }
}
#let _link-n = counter("ocg-link-n")

// Like `ocg-zone`, with a line under the zone, visible only when the OCG is hidden (requires the version
// of ocgpp_en.py that understands "ocg-cue").
// The line (`stroke`) is any Typst stroke: 1pt + red, (paint: blue, thickness: 1.2pt, dash: "dashed"),
// (dash: (array: (1pt, 4pt), phase: 0pt), cap: "round"), (dash: "dotted")... Anything not specified takes the default
// look: the dots of `gap` (round dots as thick and as spaced as its full stops, in the current font) when no `dash` is
// given; otherwise 0.8pt and flat caps. The colour must be a solid colour (no gradient or pattern);
// transparency is not carried over.
// ```example
// #ocg-zone-cue("sol", stroke: (paint: blue, thickness: 1pt, dash: "dashed"))[Click here] #ocg-layer("sol")[$x = 3$]
// ```
// -> content
#let ocg-zone-cue(
  // Name of the OCG to toggle -> str
  name,
  // Content of the clickable zone -> content
  body,
  // Colour of the line if `stroke` does not give one -> color
  c: gray,
  // Stroke of the line (see the description); auto: colour `c` and default look -> auto | stroke
  stroke: auto,
) = context link(
  "ocg-cue:" + _cue-spec(stroke, c) + ":" + _nm(name, _scope.get()), body)

// "Radio button" group: at most one of the named OCGs is visible at a time (showing one hides the others).
// To be declared once, anywhere; the OCGs must exist (ocg-layer, ocg-group, gap, correction-ocg...). At most
// one OCG of the group should be visible on opening (`on:`), otherwise only the first is kept. An `ocg-zone` targeting a
// member of the group SELECTS that member (it does not toggle).
// ```example
// #ocg-radio("step1", "step2", "step3", group: "steps")
// #ocg-layer("step1", on: true)[First step] #ocg-layer("step2")[Second] #ocg-layer("step3")[Third]
// ```
// ```example
// //With an array of names
// #ocg-radio(("a", "b"))
// ```
// -> content
#let ocg-radio(
  // Names of the OCGs of the group, as separate arguments or as arrays -> str | array
  ..names,
  // Identifier of the group, for `ocg-cycle` (letters, digits, - and _) -> none | str
  group: none,
) = {
  let ns = ()
  for n in names.pos() { if type(n) == array { ns += n } else { ns.push(n) } }
  context {
    let sc = _scope.get()
    let id = if group == none { "" } else { _nm(group, sc) }
    place(top + left, link("ocg-radio:" + id + ":" + _nms(ns, sc), box(width: 1pt, height: 1pt)))
  }
}

// Clickable zone tied to a radio group with identifier `group`: a click SHOWS the OCG "name" and explicitly HIDES
// all the other OCGs of the group (so the result does not depend on how the reader applies radio buttons).
// The group does not need to be declared: `ocg-cycle` CREATES it if it does not exist and ADDS "name" to it if it is not
// yet a member. The members are thus the union of the names of `ocg-radio(…, group:)` and of all `ocg-cycle`s with the same `group`.
// ```example
// #ocg-cycle("lines", "altitude")[Altitude] #ocg-cycle("lines", "median")[Median]   // group "lines" = altitude, median
// ```
// -> content
#let ocg-cycle(
  // Identifier of the group (created if it does not exist) -> str
  group,
  // Name of the OCG to show (added to the group if not a member) -> str
  name,
  // Content of the clickable zone -> content
  body,
) = context {
  let sc = _scope.get()
  link("ocg-cycle:" + _nm(group, sc) + ":" + _nm(name, sc), body)
}

// Clickable zone acting on SEVERAL OCGs at once.
// Warning: with "toggle", if the OCGs are not all in the same state, each one is inverted (a mixed state stays
// mixed); "on" and "off" always give a net result.
// ```example
// #ocg-zone-all(mode: "off")[Hide all] #ocg-zone-all(mode: "on", names: ("e1", "e2"))[Show e1 and e2]
// ```
// -> content
#let ocg-zone-all(
  // Content of the clickable zone -> content
  body,
  // "toggle" (inverts the state of each OCG), "on" (show all) or "off" (hide all) -> str
  mode: "toggle",
  // Targeted names (string or array); by default, all the OCGs of the document -> str | array
  names: (),
) = {
  assert(mode in ("toggle", "on", "off"), message: "mode: \"toggle\", \"on\" or \"off\"")
  context {
    let sc = _scope.get()
    let field = _nms(names, sc)
    if field == "" and sc != "" { field = "@" + sc }
    link("ocg-all:" + mode + ":" + field, body)
  }
}

// ------------------------------------------------- links coloured on screen (ocgcolorlinks)
// True while an ocg-link is being built: prevents the ocg-colorlinks rule from applying again to the resulting link.
#let _in-link = state("ocg-in-link", false)
// Link highlighted on screen (colour, frame) but printed with the normal look of the text: equivalent to the
// ocgcolorlinks option of hyperref / ocgx2. The text is written twice at the same place: a highlighted copy (shown,
// never printed) and a normal copy (hidden, always printed); the link stays clickable. Only two layers are
// created for all the links ("links-screen" and "links-print").
// Limits: the text does not break at the end of a line (for a breakable link, see `ocg-link-inline`), an `ocg-link`
// cannot be placed inside another layer, and copy-pasting from the PDF sees the text twice. For printing to apply the print state, a reader that handles it
// is needed (Acrobat); otherwise printing keeps the screen look.
// ```example
// #ocg-link("https://typst.app", stroke: 0.5pt + blue)[typst.app]
// ```
// ```example
// //Distinct look for links to an address (text) and for internal links (label, position)
// #ocg-link("https://typst.app", color: red, url-color: green)[address] and #ocg-link(<target>)[internal link] towards #box[the target] <target>
// ```
// -> content
#let ocg-link(
  // Destination of the link (address, label, position), as for `link` ->
  // str | label | location | dictionary
  dest,
  // Text of the link -> content
  body,
  // Colour of the text on screen; none: colour unchanged (for a frame only) -> none | color
  color: blue,
  // Frame around the link on screen, for example 0.5pt + blue (like hyperref frames) ->
  // none | stroke
  stroke: none,
  // Background of the link on screen -> none | color
  fill: none,
  // Outset of the frame (it does not enlarge the layout) -> length
  outset: 1pt,
  // Corner radius of the frame -> length
  radius: 0pt,
  // Optional frame in the printed version (none by default) -> none | stroke
  print-stroke: none,
  // Name of the layer of the version shown on screen -> str
  screen: "links-screen",
  // Name of the layer of the printed version -> str
  print: "links-print",
  // Colour of the text of a link to an address (destination of type string): the other links (label, position) are
  // "internal"; auto: that of `color` -> auto | none | color
  url-color: auto,
  // Frame of a link to an address; auto: that of `stroke` -> auto | none | stroke
  url-stroke: auto,
  // Background of a link to an address; auto: that of `fill` -> auto | none | color
  url-fill: auto,
  // Printed frame of a link to an address; auto: that of `print-stroke` -> auto | none | stroke
  url-print-stroke: auto,
) = {
  let url = type(dest) == str
  let color = if url and url-color != auto { url-color } else { color }
  let stroke = if url and url-stroke != auto { url-stroke } else { stroke }
  let fill = if url and url-fill != auto { url-fill } else { fill }
  let print-stroke = if url and url-print-stroke != auto { url-print-stroke } else { print-stroke }
  context {
  let m = measure(body)
  let shown = box(outset: outset, stroke: stroke, fill: fill, radius: radius,
    if color == none { body } else { text(fill: color, body) })
  let printed = box(outset: outset, stroke: print-stroke, radius: radius, body)
  // _in-link prevents the show rule of ocg-colorlinks from applying again to the link produced here
  _in-link.update(true)
  link(dest, box(width: m.width, height: m.height, {
    place(top + left, ocg-layer(screen, shown, on: true, printocg: "never"))
    place(top + left, ocg-layer(print, printed, on: false, printocg: "always"))
  }))
  _in-link.update(false)
  }
}

// BREAKABLE variant of `ocg-link`: the text stays in the flow, as a SINGLE copy, and can wrap onto several lines; the link,
// frame, background and line under the text are placed line by line by ocgpp_en.py (it replaces the marker link by
// real links, one per line, and draws the highlighting in two layers created if needed: `screen`, shown and never
// printed, and `print`, hidden on screen and always printed). A breakable link can therefore be placed inside another
// layer (`gap`, `gapinline`, `ocg-layer`): its highlighting is then visible only if that layer is.
// Limits: the colour of the text (`color`) applies on screen AND when printed, since there is only one copy (`color: none`
// leaves it unchanged); without the post-processor the link does nothing; an opaque background is drawn under the text
// (invisible if the page has a `page.fill` background: give a semi-transparent background instead, drawn on top).
// ```example
// See #ocg-link-inline("https://typst.app", stroke: 0.5pt + blue, radius: 2pt)[the Typst website, whose address is long enough to wrap onto the next line] for the rest.
// ```
// ```example
// //Link to an address underlined in green, internal link underlined in blue
// #ocg-link-inline("https://typst.app", line: 0.6pt + blue, url-line: 0.6pt + green, url-color: green)[address] and
// #ocg-link-inline(<target>, line: 0.6pt + blue)[internal link] towards #box[the target] <target>
// ```
// -> content
#let ocg-link-inline(
  // Destination of the link (address, label, position), as for `link` ->
  // str | label | location | dictionary
  dest,
  // Text of the link -> content
  body,
  // Colour of the text (screen AND print); none: colour unchanged -> none | color
  color: blue,
  // Frame around each line of the link on screen, for example 0.5pt + blue -> none | stroke
  stroke: none,
  // Background of each line of the link on screen (a colour with transparency is drawn on top of the text) ->
  // none | color
  fill: none,
  // Line under each line of the link on screen -> none | stroke
  line: none,
  // Outset of the frame and background (it does not enlarge the layout) -> length
  outset: 1pt,
  // Corner radius of the frame -> length
  radius: 0pt,
  // Optional frame in the printed version (none by default) -> none | stroke
  print-stroke: none,
  // Colour of the text of a link to an address (destination of type string): the other links (label, position) are
  // "internal"; auto: that of `color` -> auto | none | color
  url-color: auto,
  // Frame of a link to an address; auto: that of `stroke` -> auto | none | stroke
  url-stroke: auto,
  // Background of a link to an address; auto: that of `fill` -> auto | none | color
  url-fill: auto,
  // Line under a link to an address; auto: that of `line` -> auto | none | stroke
  url-line: auto,
  // Printed frame of a link to an address; auto: that of `print-stroke` -> auto | none | stroke
  url-print-stroke: auto,
  // Name of the layer of the highlighting shown on screen -> str
  screen: "links-screen",
  // Name of the layer of the printed highlighting -> str
  print: "links-print",
) = context {
  let url = type(dest) == str
  let pick(v, u) = if url and u != auto { u } else { v }
  let color = pick(color, url-color)
  let stroke = pick(stroke, url-stroke)
  let fill = pick(fill, url-fill)
  let line = pick(line, url-line)
  let print-stroke = pick(print-stroke, url-print-stroke)
  let n = _link-n.get().first() + 1
  _link-n.step()
  let inside = _enclosing.get()
  let c = if color == none { black } else { color }
  let parts = (
    "id=" + str(n),
    _dest-spec(dest),
    "sc=" + _enc(_nm(screen, _scope.get())),
    "pr=" + _enc(_nm(print, _scope.get())),
    "o=" + _pt(outset),
    "r=" + _pt(radius),
  )
  if inside != none { parts.push("in=" + _enc(inside)) }
  if stroke != none { parts.push("st=" + _cue-spec(stroke, c, solid: true)) }
  if line != none { parts.push("ln=" + _cue-spec(line, c, solid: true)) }
  if print-stroke != none { parts.push("ps=" + _cue-spec(print-stroke, c, solid: true)) }
  if fill != none {
    let comps = rgb(fill).components(alpha: true)
    parts.push("f=" + rgb(fill).to-hex().slice(1, 7) + "&fa=" + str(calc.round(comps.last() / 100%, digits: 3)))
  }
  link("ocg-linkdeco:" + parts.join("&"), if color == none { body } else { text(fill: color, body) })
}

// Show rule: all the links of the document become `ocg-link`s (or `ocg-link-inline`s with `inline: true`); the links of ocg_en.typ and annot_en.typ are spared.
// Links to an address (text) can have a different look from internal links (references, notes):
// `url-color` and `url-stroke` (auto: same values as the others).
// ```example
// #show: ocg-colorlinks.with(color: blue, stroke: 0.5pt + blue, url-color: red, url-stroke: 0.5pt + red)
// See #link("https://typst.app")[typst.app].
// ```
// ```example
// //Breakable links: green line under addresses, blue frame for internal links
// #show: ocg-colorlinks.with(inline: true, stroke: 0.5pt + blue, url-stroke: none, url-line: 0.6pt + green)
// See #link("https://typst.app")[the Typst website, whose address is long enough to wrap onto the next line].
// ```
// -> content
#let ocg-colorlinks(
  // The document (`show:` rule) -> content
  doc,
  // Colour of the link text on screen; none: colour unchanged -> none | color
  color: blue,
  // Frame of the links on screen -> none | stroke
  stroke: none,
  // Background of the links on screen -> none | color
  fill: none,
  // Outset of the frame -> length
  outset: 1pt,
  // Corner radius of the frame -> length
  radius: 0pt,
  // Optional frame in the printed version -> none | stroke
  print-stroke: none,
  // Colour of links to an address; auto: that of `color` -> auto | none | color
  url-color: auto,
  // Frame of links to an address; auto: that of `stroke` -> auto | none | stroke
  url-stroke: auto,
  // Background of links to an address; auto: that of `fill` -> auto | none | color
  url-fill: auto,
  // Printed frame of links to an address; auto: that of `print-stroke` -> auto | none | stroke
  url-print-stroke: auto,
  // Breakable links (`ocg-link-inline`, requires the up-to-date post-processor) instead of `ocg-link` -> bool
  inline: false,
  // Line under the links on screen, with `inline` -> none | stroke
  line: none,
  // Line under links to an address, with `inline`; auto: that of `line` -> auto | none | stroke
  url-line: auto,
) = {
  let starts(it, p) = type(it.dest) == str and it.dest.starts-with(p)
  show link: it => if starts(it, "ocg-") or starts(it, "annot-") { it } else {
    context if _in-link.get() { it } else if inline {
      ocg-link-inline(it.dest, it.body, color: color, stroke: stroke, fill: fill, line: line, outset: outset, radius: radius,
        print-stroke: print-stroke, url-color: url-color, url-stroke: url-stroke, url-fill: url-fill, url-line: url-line,
        url-print-stroke: url-print-stroke)
    } else {
      ocg-link(it.dest, it.body, color: color, stroke: stroke, fill: fill, outset: outset, radius: radius,
        print-stroke: print-stroke, url-color: url-color, url-stroke: url-stroke, url-fill: url-fill,
        url-print-stroke: url-print-stroke)
    }
  }
  doc
}

// ------------------------------------------------- conditional content (ocg-when)
// "And" expression on OCG names: true if all the expressions are true.
// An expression is an OCG name, or ("and", e…) | ("or", e…) | ("not", e); `ocg-all`, `ocg-any` and `ocg-not` are the shortcuts to build them, for use in `ocg-when`.
// ```example
// #ocg-when(ocg-all("a", ocg-not("b")))[Visible if a is shown and b is hidden]
// ```
// -> array
#let ocg-all(
  // Expressions (OCG names or compound expressions) -> str | array
  ..es,
) = ("and", ..es.pos())
// "Or" expression on OCG names: true if at least one expression is true.
// An expression is an OCG name, or ("and", e…) | ("or", e…) | ("not", e); `ocg-all`, `ocg-any` and `ocg-not` are the shortcuts to build them, for use in `ocg-when`.
// ```example
// #ocg-when(ocg-any("a", "b"))[Visible if a or b is shown]
// ```
// -> array
#let ocg-any(
  // Expressions (OCG names or compound expressions) -> str | array
  ..es,
) = ("or", ..es.pos())
// "Not" expression on an OCG name: true if the expression is false.
// An expression is an OCG name, or ("and", e…) | ("or", e…) | ("not", e); `ocg-all`, `ocg-any` and `ocg-not` are the shortcuts to build them, for use in `ocg-when`.
// ```example
// #ocg-when(ocg-not("sol"))[Visible while the solution is hidden]
// ```
// -> array
#let ocg-not(
  // Expression (OCG name or compound expression) -> str | array
  e,
) = ("not", e)

#let _ser(e, sc) = {
  if type(e) == str { _nm(e, sc) } else {
    let op = e.first()
    let args = e.slice(1)
    if op == "steps" {
      ("steps(" + _nm(args.at(0), sc) + "," + str(args.at(1)) + ","
        + (if args.at(2) == none { "*" } else { str(args.at(2)) }) + ")")
    } else {
      op + "(" + args.map(a => _ser(a, sc)).join(",") + ")"
    }
  }
}

// Content visible only if the expression on OCGs is true (the names must be those of existing OCGs).
// Like a layer: the space is reserved when it is hidden; the content is neither nested nor split by a page break.
// The state is evaluated continuously by the reader (visibility expression /VE; readers that ignore it apply
// an approximation). See `ocg-all`, `ocg-any` and `ocg-not` to combine expressions.
// ```example
// #ocg-when(ocg-all("a", ocg-not("b")))[Visible if a is shown and b is hidden]
// ```
// -> content
#let ocg-when(
  // Expression on OCG names: "name" | ("and", e…) | ("or", e…) | ("not", e) -> str | array
  expr,
  // Conditional content (neither nested nor split by a page break) -> content
  body,
) = context {
  if _hidden.get() > 0 {
    // Inside hidden content (hide, Touying's #pause): nothing is registered (see ocg-hide-aware).
    body
  } else if _depth.get() > 0 {
    _nested.update(a => a + ("ocg-when",))
    body
  } else {
    let n = _ocg-n.get().first()
    _ocg-n.step()
    place(top + left, link("ocg-cond:" + str(n) + ":" + _ser(expr, _scope.get()), box(width: 1pt, height: 1pt)))
    _wrap("watermark", body)
  }
}

// ------------------------------------------------- numbered steps (Beamer / Touying)
// Declares n numbered steps (Beamer / Touying style): only one is visible at a time (at the start: `start`), and
// content is attached to the steps WITHOUT naming layers, with `ocg-uncover` and `ocg-only`. The steps are OCGs
// "id-1" … "id-n" (visible in the Layers panel). The space of the content stays reserved when it is hidden
// (unlike Touying). Navigation buttons: `ocg-steps-nav`, `ocg-steps-zone`, `ocg-steps-goto`.
// ```example
// #ocg-steps("demo", 4)
// #ocg-uncover("demo", 2)[from step 2] #ocg-only("demo", 3)[only at step 3]
// #ocg-steps-nav("demo", prev: true)
// ```
// -> content
#let ocg-steps(
  // Identifier of the set of steps (the OCGs are named "id-1" … "id-n") -> str
  id,
  // Number of steps -> int
  n,
  // Step visible on opening (between 1 and n) -> int
  start: 1,
) = context {
  assert(1 <= start and start <= n, message: "ocg-steps: start must be between 1 and n")
  place(top + left, link("ocg-steps:" + _nm(id, _scope.get()) + ":" + str(n) + ":" + str(start),
    box(width: 1pt, height: 1pt)))
}

#let _spec(id, spec, exact) = {
  if type(spec) == array {
    spec.fold((), (acc, s) => acc + _spec(id, s, exact))
  } else if type(spec) == int {
    (("steps", id, spec, if exact { spec } else { none }),)
  } else {
    let parts = spec.split("-")
    if parts.len() == 1 {
      (("steps", id, int(parts.at(0)), int(parts.at(0))),)
    } else {
      (("steps", id, if parts.at(0) == "" { 1 } else { int(parts.at(0)) },
        if parts.at(1) == "" { none } else { int(parts.at(1)) }),)
    }
  }
}

// Content visible from certain steps of a set declared by `ocg-steps` (the space stays reserved).
// An integer means that step through to the end; otherwise ranges "a-b", "a-" (through to the end), "-b" (from the start),
// or an array of ranges (union).
// ```example
// #ocg-steps("demo", 4)
// #ocg-uncover("demo", 2)[from step 2] #ocg-uncover("demo", "2-3")[steps 2 to 3] #ocg-uncover("demo", (1, "4-"))[1, then 4 and beyond]
// ```
// -> content
#let ocg-uncover(
  // Identifier of the set of steps (see `ocg-steps`) -> str
  id,
  // Steps concerned: integer (from that step through to the end), range "a-b", "a-" or "-b", or
  // array of ranges -> int | str | array
  spec,
  // Content visible at the steps concerned -> content
  body,
) = ocg-when(("or", .._spec(id, spec, false)), body)

// Content visible only at certain steps of a set declared by `ocg-steps` (the space stays reserved).
// An integer means exactly that step; ranges "a-b", "a-", "-b" and arrays as for `ocg-uncover`.
// ```example
// #ocg-steps("demo", 4)
// #ocg-only("demo", 3)[only at step 3]
// ```
// -> content
#let ocg-only(
  // Identifier of the set of steps (see `ocg-steps`) -> str
  id,
  // Steps concerned: integer (exactly that step), range "a-b", "a-" or "-b", or array of
  // ranges -> int | str | array
  spec,
  // Content visible at the steps concerned -> content
  body,
) = ocg-when(("or", .._spec(id, spec, true)), body)

// Clickable zone: next step (dir: "next") or previous step (dir: "prev") of a set declared by `ocg-steps`.
// ```example
// #ocg-steps("demo", 4)
// #ocg-steps-zone("demo", dir: "prev")[◀] #ocg-steps-zone("demo")[▶]
// ```
// -> content
#let ocg-steps-zone(
  // Identifier of the set of steps (see `ocg-steps`) -> str
  id,
  // Content of the clickable zone -> content
  body,
  // "next" (next step) or "prev" (previous step) -> str
  dir: "next",
  // true: go back to the first step after the last one (and vice versa); false: stop ->
  // bool
  loop: true,
) = {
  assert(dir in ("next", "prev"), message: "dir: \"next\" or \"prev\"")
  context link("ocg-stepnav:" + dir + ":" + (if loop { "1" } else { "0" }) + ":" + _nm(id, _scope.get()), body)
}

// Clickable zone: goes directly to step k of a set declared by `ocg-steps`.
// ```example
// #ocg-steps("demo", 4)
// #ocg-steps-goto("demo", 3)[Go to step 3]
// ```
// -> content
#let ocg-steps-goto(
  // Identifier of the set of steps (see `ocg-steps`) -> str
  id,
  // Number of the step to show (between 1 and n) -> int
  k,
  // Content of the clickable zone -> content
  body,
) = context link("ocg-stepgo:" + _nm(id, _scope.get()) + ":" + str(k), body)

// Ready-made component: [◀ Previous] (if prev: true) and [Next step ▶] for a set declared by `ocg-steps`.
// ```example
// #ocg-steps("demo", 4)
// #ocg-steps-nav("demo", prev: true)
// ```
// -> content
#let ocg-steps-nav(
  // Identifier of the set of steps (see `ocg-steps`) -> str
  id,
  // true: go back to the first step after the last one (and vice versa); false: stop ->
  // bool
  loop: true,
  // Adds the "Previous" button -> bool
  prev: false,
  // Content of the "next" button -> content
  next-label: [Next step ▶],
  // Content of the "previous" button -> content
  prev-label: [◀ Previous],
) = {
  let btn(x) = box(inset: 4pt, stroke: 0.5pt, x)
  box({
    if prev {
      ocg-steps-zone(id, btn(prev-label), dir: "prev", loop: loop)
      h(0.5em)
    }
    ocg-steps-zone(id, btn(next-label), dir: "next", loop: loop)
  })
}

// ------------------------------------------------- hover
// Zone that shows the OCGs `names` AS LONG AS the mouse hovers over it ("show" mode), or hides them during
// hover ("hide" mode). The post-processor places on the zone a transparent form button carrying the "enter"
// and "exit" actions (like the LaTeX package ocg-p): Acrobat and Foxit run them; Firefox, Chrome, Edge and Sumatra do not
// (T16 of ocg_compat_test_en.py). The zone does not react to clicks.
// ```example
// #ocg-hover("help")[Hover over me] #ocg-layer("help")[Hint shown during hover]
// ```
// -> content
#let ocg-hover(
  // Names of the OCGs concerned (string or array) -> str | array
  names,
  // Content of the hovered zone -> content
  body,
  // "show" (show during hover) or "hide" (hide during hover) -> str
  mode: "show",
) = {
  assert(mode in ("show", "hide"), message: "mode: \"show\" or \"hide\"")
  context link("ocg-hover:" + mode + ":" + _nms(names, _scope.get()), body)
}

#let _hover-n = counter("ocg-hover-n")

// Word (or piece of text) revealed by hovering: the content is put in a layer hidden on opening, and the hovered zone is
// the content itself (its room is reserved even when hidden, so the layout does not move). With `mode: "hide"`, the content
// is visible on opening and disappears during hover. Each word has its own layer, named automatically "hw-n". Like
// `ocg-hover`, it only works in Acrobat and Foxit.
// ```example
// The hidden word is #hover-word[hovered].
// ```
// ```example
// //A word that disappears during hover, with a named layer
// This word #hover-word(mode: "hide", name: "visible-word")[disappears] when hovered.
// ```
// -> content
#let hover-word(
  // Content of the word -> content
  body,
  // Name of the layer; auto: "hw-n", n being the rank of the word in the document -> auto | str
  name: auto,
  // "show" (revealed during hover) or "hide" (hidden during hover) -> str
  mode: "show",
  // Visible on opening; auto: no with "show", yes with "hide" -> auto | bool
  on: auto,
  // Other `ocg-layer` options (printocg, viewocg, exportocg...) -> arguments
  ..args,
) = context {
  assert(mode in ("show", "hide"), message: "mode: \"show\" or \"hide\"")
  let id = if name == auto { "hw-" + str(_hover-n.get().first() + 1) } else { name }
  _hover-n.step()
  box(ocg-hover(id, mode: mode, ocg-layer(id, on: if on == auto { mode == "hide" } else { on }, body, ..args)))
}

// Sentence whose every word is revealed (or hidden) by hovering: one `hover-word` per word of `phrase`, separated by
// spaces; the sentence can wrap between two words.
// ```example
// #hover-phrase("This text is not visible.")
// ```
// ```example
// //A sentence that disappears word by word on hover
// #hover-phrase("Each word disappears when hovered.", mode: "hide")
// ```
// -> content
#let hover-phrase(
  // Text of the sentence, words separated by spaces -> str
  phrase,
  // "show" (revealed during hover) or "hide" (hidden during hover) -> str
  mode: "show",
  // Visible on opening; auto: no with "show", yes with "hide" -> auto | bool
  on: auto,
  // Other `ocg-layer` options (printocg, viewocg, exportocg...) -> arguments
  ..args,
) = {
  for (i, w) in phrase.split(" ").enumerate() {
    if i > 0 { [ ] }
    hover-word(w, mode: mode, on: on, ..args)
  }
}

// SEQUENTIAL clickable zone ("next step"): at each click on the SAME zone, the zone makes the next OCG of the
// list `names` appear. The OCGs of `names` must all be hidden on opening ("step 0" state).
// Principle: the script stacks one annotation per step at this spot; each is active only for the current state
// (/OC entry of the annotation), the state being read from the actual visibility of the layers.
// ```example
// #ocg-step-zone(("e1", "e2", "e3"))[Click: next step]
// #ocg-layer("e1")[Step 1] #ocg-layer("e2")[Step 2] #ocg-layer("e3")[Step 3]
// ```
// -> content
#let ocg-step-zone(
  // Names of the OCGs of the steps, in order (all hidden on opening) -> str | array
  names,
  // Content of the clickable zone -> content
  body,
  // "add" (cumulative: previous steps stay shown) or "replace" (exclusive: each
  // new step hides the previous one) -> str
  mode: "add",
  // true: after the last step, a click hides everything and starts again from zero; false: the last
  // step is final -> bool
  loop: true,
  // "next" (next step) or "prev" (goes back one step; with loop: true, "prev"
  // from the start jumps to the last step) -> str
  dir: "next",
) = {
  assert(mode in ("add", "replace"), message: "mode: \"add\" or \"replace\"")
  assert(dir in ("next", "prev"), message: "dir: \"next\" or \"prev\"")
  context link("ocg-step:" + mode + ":" + (if loop { "1" } else { "0" }) + ":" + dir + ":"
    + _nms(names, _scope.get()), body)
}

// Clickable "go to step k" zone: shows the first k OCGs of `names` and hides the following ones (cumulative;
// k = 0 hides everything).
// ```example
// #ocg-goto(("e1", "e2", "e3"), 2)[Steps 1 and 2]   #ocg-goto(("e1", "e2", "e3"), "e3")[All]
// ```
// -> content
#let ocg-goto(
  // Names of the OCGs of the steps, in order (string or array) -> str | array
  names,
  // An integer (number of steps to show) or the name of an OCG of the list (shows up to and
  // including that one) -> int | str
  upto,
  // Content of the clickable zone -> content
  body,
) = {
  let ns = if type(names) == str { (names,) } else { names }
  let k = if type(upto) == int { upto } else { ns.position(n => n == upto) }
  assert(k != none, message: "ocg-goto: \"" + repr(upto) + "\" is not in the list")
  let count = if type(upto) == int { k } else { k + 1 }
  context link("ocg-goto:" + str(count) + ":" + _nms(ns, _scope.get()), body)
}

// Ready-made component: [↺ Reset], [◀ Previous] (if prev: true) and [Next step ▶] for a list of OCGs
// (see `ocg-step-zone`).
// ```example
// #ocg-stepper(("e1", "e2", "e3"), prev: true)
// ```
// -> content
#let ocg-stepper(
  // Names of the OCGs of the steps, in order (all hidden on opening) -> str | array
  names,
  // "add" (cumulative) or "replace" (exclusive), as for `ocg-step-zone` -> str
  mode: "add",
  // true: go back to zero after the last step; false: the last step is final -> bool
  loop: true,
  // Adds the "Previous" button -> bool
  prev: false,
  // Content of the "next" button -> content
  next-label: [Next step ▶],
  // Content of the "reset" button -> content
  reset-label: [↺ Reset],
  // Content of the "previous" button -> content
  prev-label: [◀ Previous],
) = {
  let ns = if type(names) == str { (names,) } else { names }
  let btn(x) = box(inset: 4pt, stroke: 0.5pt, x)
  box({
    ocg-zone-all(mode: "off", names: ns, btn(reset-label))
    h(0.5em)
    if prev {
      ocg-step-zone(ns, btn(prev-label), mode: mode, loop: loop, dir: "prev")
      h(0.5em)
    }
    ocg-step-zone(ns, btn(next-label), mode: mode, loop: loop)
  })
}

// ------------------------------------------------- groups and multiple passes
//
// Principle shared by CeTZ, fletcher, etc.: the figure is built once per
// group; in each copy, everything that does not belong to the group is HIDDEN
// (but keeps its place, so all the copies have the same size), then the
// copies are superimposed. Only the way of "hiding" depends on the package.

// Elements (CeTZ or fletcher) belonging to the OCG "name". Several `ocg-group`s with the same name = a single OCG.
// With CeTZ: ocg-group("name", { … commands … }); with fletcher: ..ocg-group("name", node(…), edge(…)) (with the "..").
// To be used in `ocg-canvas` or `ocg-fletcher`.
// ```example
// #ocg-canvas(cetz, {
//   import cetz.draw: *
//   rect((0, 0), (3, 2))
//   ocg-group("diag", line((0, 0), (3, 2)))
// }, length: 0.8cm)
// ```
// -> array
#let ocg-group(
  // Name of the OCG (letters, digits, - and _) -> str
  name,
  // Elements of the group: CeTZ commands, fletcher nodes and edges, or arrays of these ->
  // content | array
  ..bodies,
) = {
  let items = ()
  for b in bodies.pos() {
    if type(b) == array { items += b } else if b != none { items.push(b) }
  }
  ((ocg-marker: ("begin", name)),) + items + ((ocg-marker: ("end", name)),)
}

#let _is-marker(it) = type(it) == dictionary and "ocg-marker" in it

// Names of the groups, in order of first appearance.
#let _group-names(items) = {
  let names = ()
  for it in items {
    if _is-marker(it) {
      let (kind, nm) = it.at("ocg-marker")
      if kind == "begin" and nm not in names { names.push(nm) }
    }
  }
  names
}

// For the pass `target` (none = background): list of (element, visible).
#let _pass-items(items, target) = {
  let current = none
  let out = ()
  for it in items {
    if _is-marker(it) {
      let (kind, nm) = it.at("ocg-marker")
      current = if kind == "begin" { nm } else { none }
    } else {
      out.push((it, current == target))
    }
  }
  out
}

// Generic: any figure that can be "hidden". `render(target)` builds the figure for the pass
// `target` (none = background, otherwise the name of a group); all the passes must have the same size. Each group
// is drawn once with everything that is not its own hidden (but keeping its place), then the copies are superimposed.
// ```example
// #ocg-passes(("a", "b"), target => {
//   let show-if(n, x) = if target == n { x } else { hide(x) }
//   stack(dir: ltr, spacing: 1em, show-if("a", [Layer A]), show-if("b", [Layer B]))
// })
// ```
// -> content
#let ocg-passes(
  // Names of the groups (layers) to create -> array
  names,
  // Function render(target) that builds the figure for the pass `target` (none: background; otherwise the name
  // of a group) -> function
  render,
  // Names of the groups visible on opening -> array
  on: (),
  // Dictionary (child: "parent") that files layers under other layers (see `parent` of ocg-layer)
  // -> dictionary
  parents: (:),
  // Layer when printing: "ifvisible" (nothing is forced: the layer follows its current state), "always"
  // (forced printed) or "never" (forced not printed); a dictionary gives one value per name, for example
  // (solution: "never"); true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Layer on screen, when the reader applies the view state (on opening): "ifvisible" (nothing
  // is forced: the layer follows its current state), "always" (forced visible) or "never" (forced hidden)
  // ; a dictionary gives one value per name, for example (solution: "never"); true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Layer on export (Acrobat: save as text or image): "ifvisible" (nothing is forced: the
  // layer follows its current state), "always" (forced exported) or "never" (forced not exported); a dictionary
  // gives one value per name, for example (solution: "never"); true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = context {
  let base = render(none)
  let m = measure(base)
  box(width: m.width, height: m.height, {
    place(top + left, base)
    for nm in names {
      place(top + left, ocg-layer(nm, render(nm), on: nm in on, parent: parents.at(nm, default: none), printocg: printocg, viewocg: viewocg, exportocg: exportocg))
    }
  })
}

// CeTZ canvas whose `ocg-group`s become layers.
// The body is written like that of cetz.canvas; whatever is outside an `ocg-group` always stays visible (background). In the
// copy of each layer, everything that is not its own is hidden with cetz.draw.hide (but keeps its place).
// ```example
// #ocg-canvas(cetz, {
//   import cetz.draw: *
//   rect((0, 0), (4, 3))
//   ocg-group("circle", circle((2, 1.5), radius: 1))
//   ocg-group("diagonal", line((0, 0), (4, 3)))
// }, length: 0.8cm, on: ("circle",))
// ```
// -> content
#let ocg-canvas(
  // The imported cetz module (#import "@preview/cetz:…") -> module
  cetz,
  // Body of the canvas, written like that of cetz.canvas, with `ocg-group`s -> array | content
  body,
  // Names of the groups visible on opening -> array
  on: (),
  // Dictionary (child: "parent") that files layers under other layers (see `parent` of ocg-layer)
  // -> dictionary
  parents: (:),
  // Layer when printing: "ifvisible" (nothing is forced: the layer follows its current state), "always"
  // (forced printed) or "never" (forced not printed); a dictionary gives one value per name, for example
  // (solution: "never"); true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Layer on screen, when the reader applies the view state (on opening): "ifvisible" (nothing
  // is forced: the layer follows its current state), "always" (forced visible) or "never" (forced hidden)
  // ; a dictionary gives one value per name, for example (solution: "never"); true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Layer on export (Acrobat: save as text or image): "ifvisible" (nothing is forced: the
  // layer follows its current state), "always" (forced exported) or "never" (forced not exported); a dictionary
  // gives one value per name, for example (solution: "never"); true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
  // Other arguments passed to cetz.canvas, for example length: 1cm -> arguments
  ..args,
) = {
  let render(target) = {
    let out = ()
    for (it, shown) in _pass-items(body, target) {
      out += if shown { (it,) } else { cetz.draw.hide((it,), bounds: true) }
    }
    cetz.canvas(..args, out)
  }
  ocg-passes(_group-names(body), render, on: on, parents: parents, printocg: printocg, viewocg: viewocg, exportocg: exportocg)
}

// Fletcher diagram whose `ocg-group`s become layers.
// The named arguments (spacing, node-stroke, …) go to fletcher.diagram. Elements outside the group are hidden with
// fletcher.hide(bounds: true): invisible, but with the same geometry (arrows still aim at the hidden nodes).
// ```example
// #ocg-fletcher(fletcher,
//   fletcher.node((0, 0), [A]),
//   ..ocg-group("b", fletcher.node((1, 0), [B]), fletcher.edge((0, 0), (1, 0), "->")),
//   spacing: 3em)
// ```
// -> content
#let ocg-fletcher(
  // The imported fletcher module (#import "@preview/fletcher:…") -> module
  fletcher,
  // Fletcher elements (node, edge, ..ocg-group("name", …)) and named arguments passed to
  // fletcher.diagram (spacing, node-stroke, …) -> arguments
  ..args,
  // Names of the groups visible on opening -> array
  on: (),
  // Dictionary (child: "parent") that files layers under other layers (see `parent` of ocg-layer)
  // -> dictionary
  parents: (:),
  // Layer when printing: "ifvisible" (nothing is forced: the layer follows its current state), "always"
  // (forced printed) or "never" (forced not printed); a dictionary gives one value per name, for example
  // (solution: "never"); true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Layer on screen, when the reader applies the view state (on opening): "ifvisible" (nothing
  // is forced: the layer follows its current state), "always" (forced visible) or "never" (forced hidden)
  // ; a dictionary gives one value per name, for example (solution: "never"); true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Layer on export (Acrobat: save as text or image): "ifvisible" (nothing is forced: the
  // layer follows its current state), "always" (forced exported) or "never" (forced not exported); a dictionary
  // gives one value per name, for example (solution: "never"); true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = {
  let items = args.pos()
  let render(target) = {
    let out = ()
    for (it, shown) in _pass-items(items, target) {
      // fletcher.hide: invisible objects with the same geometry and the same footprint
      out.push(if shown { it } else { fletcher.hide(it, bounds: true) })
    }
    fletcher.diagram(..out, ..args.named())
  }
  ocg-passes(_group-names(items), render, on: on, parents: parents, printocg: printocg, viewocg: viewocg, exportocg: exportocg)
}

// ------------------------------------------------- gap and correction-ocg

#let _gap = counter("ocg-gap")
#let _corr = counter("ocg-corr")

// Hideable answer: click on the dots to show or hide it.
// The answer is a layer (OCG) the size of its content, covered by clickable dots. With `maths: true`, it
// is typeset in math mode in a box of fixed height (`height`) and baseline `baseline`.
// ```example
// The result is #gap[42].
// ```
// ```example
// //Answer in math mode, coloured
// #gap(maths: true, color: blue, $x^2 + 1$)
// ```
// -> content
#let gap(
  // Answer to hide -> content
  body,
  // Name of the OCG; auto: gap-1, gap-2, ... in order of appearance (the same name = a single OCG) ->
  // auto | str
  name: auto,
  // Layer visible when the document opens -> bool
  on: false,
  // Colour of the clickable dots -> color
  c: gray,
  // Option to have the box filled with the `c` color for a redacted-like look -> bool
  redact:false,
  // Name of a parent layer: the layer is only visible if the parent AND it are active, and it is
  // filed under the parent in the Layers panel; its content stays written next to the parent's,
  // never inside it -> none | str
  parent: none,
  // Answer typeset in math mode (the body is inserted in an equation), in a box of
  // height `height` -> bool
  maths: false,
  // Colour of the answer; auto: colour of the current text -> auto | color
  color: auto,
  // Background colour of the answer; auto: page background colour -> auto | color
  fill-color: auto,
  // Height of the box in math mode -> length
  height: 1.4em,
  // Baseline of the box in math mode -> length
  baseline: 0.4em,
  // Layer when printing: "ifvisible" (nothing is forced: the layer follows its current state), "always"
  // (forced printed) or "never" (forced not printed); a dictionary gives one value per name, for example
  // (solution: "never"); true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Layer on screen, when the reader applies the view state (on opening): "ifvisible" (nothing
  // is forced: the layer follows its current state), "always" (forced visible) or "never" (forced hidden)
  // ; a dictionary gives one value per name, for example (solution: "never"); true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Layer on export (Acrobat: save as text or image): "ifvisible" (nothing is forced: the
  // layer follows its current state), "always" (forced exported) or "never" (forced not exported); a dictionary
  // gives one value per name, for example (solution: "never"); true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = context {
  let k = _gap.get().first() + 1
  _gap.step()
  let nm = if name == auto { "gap-" + str(k) } else { name }
  let answer = if maths {show math.equation:math.display; $body$ } else { body }
  let w = measure(answer).width
  let ht = height
  let m = measure(answer)
  let (w,ht) = (m.width, m.height)
  let ht = if maths {height} else {ht}
  box(width: w, height: ht, baseline: if maths {baseline} else {auto}, 
  {
    place(top + left,dy:-.01em, ocg-zone(nm,
      box(width: w, height: ht, fill:if redact {c}, outset:if redact {(bottom:3pt, top:1pt)} else {0pt}, align(horizon, text(c, repeat[.#sym.space.nobreak.narrow])))))
    place(top + left, ocg-layer(nm, //kind: "redaction",
      box(width: w, height: ht, fill: if fill-color!=auto {fill-color} else if page.fill!= auto {page.fill} else {white}, outset:if redact {(bottom:3pt, top:1.5pt)} else {0pt}, align(horizon, text(if color != auto {color} else {text.fill}, answer))), on: on, parent: parent, printocg: printocg, viewocg: viewocg, exportocg: exportocg))
  })
}

// INLINE hideable answer, no box: ONE SINGLE copy of the text, in the flow, in the layer; the toggle link
// surrounds it and gives one clickable zone per line, so the answer can wrap onto the next line. A line is visible
// when it is hidden (`cue: false` or `stroke: none` to remove it; requires the up-to-date version of ocgpp_en.py).
// ```example
// The answer #gapinline[is a text long enough to wrap onto the next line when it is too long] end of sentence.
// ```
// ```example
// //Custom line
// #gapinline(c: blue, stroke: (paint: red, thickness: 1pt, dash: "dashed"))[the answer]
// ```
// -> content
#let gapinline(
  // Answer to hide -> content
  body,
  // Name of the OCG; auto: gap-1, gap-2, ... in order of appearance (the same name = a single OCG) ->
  // auto | str
  name: auto,
  // Layer visible when the document opens -> bool
  on: false,
  // Colour of the line visible when the answer is hidden, if `stroke` does not give one -> color
  c: gray,
  // Line visible when the answer is hidden: any Typst stroke; auto: colour `c` and default
  // look -> auto | none | stroke
  stroke: auto,
  // Shows the line when the answer is hidden -> bool
  cue: true,
  // Name of a parent layer: the layer is only visible if the parent AND it are active, and it is
  // filed under the parent in the Layers panel; its content stays written next to the parent's,
  // never inside it -> none | str
  parent: none,
  // Answer typeset in math mode (the body is inserted in an equation) -> bool
  maths: false,
  // Colour of the answer; auto: colour of the current text -> auto | color
  color: auto,
  // Layer when printing: "ifvisible" (nothing is forced: the layer follows its current state), "always"
  // (forced printed) or "never" (forced not printed); a dictionary gives one value per name, for example
  // (solution: "never"); true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Layer on screen, when the reader applies the view state (on opening): "ifvisible" (nothing
  // is forced: the layer follows its current state), "always" (forced visible) or "never" (forced hidden)
  // ; a dictionary gives one value per name, for example (solution: "never"); true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Layer on export (Acrobat: save as text or image): "ifvisible" (nothing is forced: the
  // layer follows its current state), "always" (forced exported) or "never" (forced not exported); a dictionary
  // gives one value per name, for example (solution: "never"); true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = context {
  let k = _gap.get().first() + 1
  _gap.step()
  let nm = if name == auto { "gap-" + str(k) } else { name }
  let answer = if maths {show math.equation:math.display; $body$ } else { body }
  let answer = if color != auto { text(color, answer) } else { answer }
  let zone = if cue and stroke != none { ocg-zone-cue(nm, answer, c: c, stroke: stroke) } else { ocg-zone(nm, answer) }
  ocg-layer(nm, zone, on: on, inline: true, parent: parent, printocg: printocg, viewocg: viewocg, exportocg: exportocg)
}

// BREAKABLE hideable content (can run onto the next page): a single copy in the flow, in the layer, with the toggle
// link around it (one zone per line) and dots under each zone when hidden.
// ```example
// #correction-flow(stroke: (paint: blue, dash: "dotted"))[*Solution.* A long text that can be split by a page break and each line of which is clickable.]
// ```
// -> content
#let correction-flow(
  // Hideable content, possibly split by a page break -> content
  body,
  // Name of the OCG; auto: correction-1, correction-2, ... in order of appearance (the same name = a
  // single OCG) -> auto | str
  name: auto,
  // Layer visible when the document opens -> bool
  on: false,
  // Colour of the dots visible when the content is hidden, if `stroke` does not give one -> color
  c: gray,
  // Line visible when the content is hidden: any Typst stroke; auto: colour `c` and default
  // look -> auto | none | stroke
  stroke: auto,
  // Shows the line when the content is hidden -> bool
  cue: true,
  // Name of a parent layer: the layer is only visible if the parent AND it are active, and it is
  // filed under the parent in the Layers panel; its content stays written next to the parent's,
  // never inside it -> none | str
  parent: none,
  // Layer when printing: "ifvisible" (nothing is forced: the layer follows its current state), "always"
  // (forced printed) or "never" (forced not printed); a dictionary gives one value per name, for example
  // (solution: "never"); true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Layer on screen, when the reader applies the view state (on opening): "ifvisible" (nothing
  // is forced: the layer follows its current state), "always" (forced visible) or "never" (forced hidden)
  // ; a dictionary gives one value per name, for example (solution: "never"); true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Layer on export (Acrobat: save as text or image): "ifvisible" (nothing is forced: the
  // layer follows its current state), "always" (forced exported) or "never" (forced not exported); a dictionary
  // gives one value per name, for example (solution: "never"); true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = context {
  let k = _corr.get().first() + 1
  _corr.step()
  let nm = if name == auto { "correction-" + str(k) } else { name }
  let zone = if cue and stroke != none { ocg-zone-cue(nm, body, c: c, stroke: stroke) } else { ocg-zone(nm, body) }
  ocg-layer(nm, zone, on: on, parent: parent, printocg: printocg, viewocg: viewocg, exportocg: exportocg)
}

// ------------------------------------------------- gaps in a code block
// Gaps in a code block: each part marked "@@answer@@" becomes a `gap`.
// In a code block (raw), the text is literal: `gap()` cannot be called in it. So MARKERS are placed around the parts
// to hide; `code-gap` turns each marked part into a `gap`. Syntax highlighting is applied piece by piece
// (it ignores the context from one line to the next).
// ```example
// #code-gap(raw(block: true, lang: "python", "def square(x):\n    return @@x ** 2@@"))
// ```
// -> content
#let code-gap(
  // Code block (raw) containing "@@answer@@" markers -> content
  it,
  // Delimiter placed before and after each answer (the same string), to be chosen so it is absent from the code -> str
  marker: "@@",
  // Options passed to `gap`: name (same name = a single layer for all the gaps), on, c, printocg,
  // viewocg, exportocg, height, baseline -> arguments
  ..gap-args,
  // Options of the block in which the code is placed -> dictionary
  block-args:(fill: luma(246), inset: 7pt, radius: 3pt, width: 100%, stroke: 0.4pt + luma(220)),
  // To have numbered lines -> boolean
  numbers:false,
) = {
  // show raw:set par.line(numbering:"1.")
  let lines = it.text.split("\n")
  block(..block-args, {
    set par(justify: false, leading: 0.55em)
    set par.line(numbering:i => move(dx:1em)[#i.]) if numbers
    for (i, line) in lines.enumerate() {
      for (j, part) in line.split(marker).enumerate() {
        if part == "" { continue }
        if calc.odd(j) {
          gap(raw(part, lang: it.lang), maths: false, height: 1.25em, baseline: 0.25em, ..gap-args)
        } else {
          raw(part, lang: it.lang)
        }
      }
      if i < lines.len() - 1 { linebreak() }
    }
  })
}

// Show rule: automatically processes all the code blocks that contain the marker (see `code-gap`).
// ```example
// #show: code-gaps
// #raw(block: true, lang: "python", "def square(x):\n    return @@x ** 2@@")
// ```
// ```example
// //Custom marker and colour
// #show: code-gaps.with(marker: "§", c: blue)
// ```
// -> content
#let code-gaps(
  // The document (`show:` rule) -> content
  doc,
  // Delimiter placed before and after each answer (the same string), to be chosen so it is absent from the code -> str
  marker: "@@",
  // Options passed to `gap`: name, on, c, printocg, viewocg, exportocg, height, baseline ->
  // arguments
  ..gap-args,
) = {
  show raw.where(block: true): it => if it.text.contains(marker) { code-gap(it, marker: marker, ..gap-args) } else { it }
  doc
}

// --------------- New features

#let _corr-overlay = counter("ocg-corr-overlay")

// Draws at the end of the page (hence above the content that follows in the flow) the
// `correction-ocg`s declared with `overlay: true` on the current page.
// To be placed for example in `#set page(foreground: render-correction-overlays())`.
#let render-correction-overlays() = context {
  let current-page = here().page()
  for it in query(<ocg-corr-overlay>) {
    let d = it.value
    if d.page == current-page {
      let w = d.width
      let content-box = block(width: w, d.body)
      let ht = measure(content-box).height
      place(top + left, dx: d.x, dy: d.y)[
        #block(width: w, height: ht, breakable: false, {
          // 3 pt outset at the top and bottom: the zone is easier to aim at
          place(top + left, dy: -3pt, ocg-zone(d.nm, box(width: w, height: ht + 6pt)))
          place(top + left, ocg-layer(
            d.nm,
            block(width: w, fill: d.overlay-fill, d.body),
            on: d.on,
            parent: d.parent,
            printocg: d.printocg,
            viewocg: d.viewocg,
            exportocg: d.exportocg,
          ))
        })
      ]
    }
  }
}

// Hideable content: the reserved area (white space) is clickable, with a 3 pt outset at the top and bottom to make it easier
// to aim at. The content occupies an unbreakable block; for content that may run onto the next page, see `correction-flow`.
// If `overlay: true`, the block is positioned at the place it's called but rendered above the following content (via `render-correction-overlays()` given to page foreground).
// ```example
// #correction-ocg[*Solution.* $x^2 - 4 = (x - 2)(x + 2)$]
// ```
// -> content
#let correction-ocg(
  // Hideable content -> content
  body,
  // Name of the OCG; auto: correction-1, correction-2, ... in order of appearance (the same name = a
  // single OCG) -> auto | str
  name: auto,
  // Layer visible when the document opens -> bool
  on: false,
  // Name of a parent layer: the layer is only visible if the parent AND it are active, and it is
  // filed under the parent in the Layers panel; its content stays written next to the parent's,
  // never inside it -> none | str
  parent: none,
  // Layer when printing: "ifvisible" (nothing is forced: the layer follows its current state), "always"
  // (forced printed) or "never" (forced not printed); a dictionary gives one value per name, for example
  // (solution: "never"); true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Layer on screen, when the reader applies the view state (on opening): "ifvisible" (nothing
  // is forced: the layer follows its current state), "always" (forced visible) or "never" (forced hidden)
  // ; a dictionary gives one value per name, for example (solution: "never"); true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Layer on export (Acrobat: save as text or image): "ifvisible" (nothing is forced: the
  // layer follows its current state), "always" (forced exported) or "never" (forced not exported); a dictionary
  // gives one value per name, for example (solution: "never"); true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
  // if true, the ocg is rendered on top of the following content when active -> bool
  overlay: false,
  // Fill in `overlay: true` mode to mask the following content -> auto | color | none
  fill: auto,
  // Coefficient by which the width expected in overlay mode is multiplied -> float
  width-scale:1,
) = context {
  let k = _corr.get().first() + 1
  _corr.step()
  let nm = if name == auto { "correction-" + str(k) } else { name }

  if overlay {
    let idx = _corr-overlay.get().first() + 1
    _corr-overlay.step()
    let pos = here().position()
    layout(avail => {
      let w = measure(width: avail.width * width-scale, body).width + 0.1pt
      [#metadata((
        idx: idx,
        page: pos.page,
        x: pos.x,
        y: pos.y,
        width: w,
        nm: nm,
        on: on,
        parent: parent,
        printocg: printocg,
        viewocg: viewocg,
        exportocg: exportocg,
        overlay-fill: if page.fill != auto and fill == auto {page.fill} else if fill != auto {fill},
        body: body,
      )) <ocg-corr-overlay>]
    })
  } else {
    layout(avail => {
      let w = measure(width: avail.width, body).width + 0.1pt
      let ht = measure(block(width: w, body)).height
      block(width: w, height: ht, breakable: false, {
        // 3 pt outset at the top and bottom: the zone is easier to aim at
        place(top + left, dy: -3pt, ocg-zone(nm, box(width: w, height: ht + 6pt)))
        place(top + left, ocg-layer(nm, block(width: w, body), on: on, parent: parent, printocg: printocg, viewocg: viewocg, exportocg: exportocg))
      })
    })
  }
}

// To scroll through multiple contents (at least 2) by clicking on the same zone : the reserved space correspond to the
// biggest content, and each clic make it go to the next (with a return to the first in a cycle).
// ```example
// #ocg-switch([Cas 1 : $a > 0$], [Cas 2 : $a < 0$], [Cas 3 : $a = 0$])
// ```
// -> content
#let ocg-switch(
  // Contents to scroll through (at least 2) -> ..content
  ..bodies,
  // Prefix to the OCGs names ; auto : switch-1-a, switch-1-b, ... -> auto | str
  name: auto,
  // Parent OCG forwarded to each `ocg-layer` -> none | str
  parent: none,
  // Layer when printing: "ifvisible" (nothing is forced: the layer follows its current state), "always"
  // (forced printed) or "never" (forced not printed); a dictionary gives one value per name, for example
  // (solution: "never"); true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Layer on screen, when the reader applies the view state (on opening): "ifvisible" (nothing
  // is forced: the layer follows its current state), "always" (forced visible) or "never" (forced hidden)
  // ; a dictionary gives one value per name, for example (solution: "never"); true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Layer on export (Acrobat: save as text or image): "ifvisible" (nothing is forced: the
  // layer follows its current state), "always" (forced exported) or "never" (forced not exported); a dictionary
  // gives one value per name, for example (solution: "never"); true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
  // Fill of the OCG (useful to properly mask the content below) -> color | none
  fill: white,
) = context {
  let items = bodies.pos()
  assert(items.len() >= 2, message: "ocg-switch expects at least 2 contents.")

  let k = _corr.get().first() + 1
  _corr.step()
  let prefix = if name == auto { "switch-" + str(k) } else { name }

  let names = range(items.len()).map(i => prefix + "-" + str(i + 1))

  layout(avail => {
    let w = avail.width
    let max-ht = 0pt
    let rendered-blocks = ()

    for b in items {
      let mw = measure(width: w, b).width + 0.1pt
      let use-w = calc.min(w, mw)
      let blk = block(width: use-w, b)
      let ht = measure(blk).height
      if ht > max-ht { max-ht = ht }
      rendered-blocks.push((w: use-w, blk: blk))
    }

    let box-w = rendered-blocks.map(rb => rb.w).reduce((a, b) => calc.max(a, b))

    block(width: box-w, height: max-ht, breakable: false, {
      for (i, rb) in rendered-blocks.enumerate() {
        let nm = names.at(i)
        // First content visible on opening, the following ones hidden
        place(
          top + left,
          ocg-layer(
            nm,
            block(width: box-w, height: max-ht, fill: fill, rb.blk),
            on: i == 0,
            parent: parent,
            printocg: printocg,
            viewocg: viewocg,
            exportocg: exportocg,
          ),
        )
      }

      // Clickable zone covering the whole block (with a slight vertical outset like correction-ocg)
      place(
        top + left,
        dy: -3pt,
        ocg-step-zone(
          names,
          box(width: box-w, height: max-ht + 6pt),
          mode: "replace",
          loop: true,
        ),
      )
    })
  })
}

// ------------------------------------------------- sortable table (ocg-sort-table)

#let _sort-n = counter("ocg-sort-table-n")

// Table sortable by clicking on the headers (equivalent of `ocgtabular` of ocg-p). One variant of the table is drawn for
// each possible sort, each in an OCG, all stacked at the same place; a click on a header shows the variant sorted on that
// column and hides the others. The values of a column must be comparable with each other (numbers with numbers, text with
// text). Requires ocg_en.typ and ocgpp_en.py.
// Without `toggle-order`, the title of a column sorts in ascending order. With `toggle-order`, each header also carries two
// small arrows: ▲ (ascending) and ▼ (descending), the arrow of the active sort being highlighted. They are two separate
// zones, rather than a click that reverses the direction, because the variants are stacked and the links of a hidden
// variant stay clickable: the links must therefore be the same (same position, same target) in all variants, and the
// target cannot depend on the current sort. With `reset`, a small × added to the header of the last column brings back the
// table as it was when opened (initial order with `default: none`, otherwise sorted on the `default` column).
// ```example
// #ocg-sort-table(
//   ("First name", "Last name", "Grade"),
//   (("John", "Doe", 5), ("Alice", "Martin", 18), ("Zoe", "Bernard", 12), ("Mark", "Alvarez", 9)),
//   name: "notes",
// )
// ```
// ```example
// //Ascending and descending order, "Last name" column sorted when opened, aligned columns
// #ocg-sort-table(
//   ("First name", "Last name", "Grade"),
//   (("John", "Doe", 5), ("Alice", "Martin", 18), ("Zoe", "Bernard", 12), ("Mark", "Alvarez", 9)),
//   name: "notes-2", toggle-order: true, default: 1, align: (left, left, right), inset: 5pt,
// )
// ```
// ```example
// //Initial order when opened, with a × to go back to it
// #ocg-sort-table(
//   ("First name", "Last name", "Grade"),
//   (("John", "Doe", 5), ("Alice", "Martin", 18), ("Zoe", "Bernard", 12), ("Mark", "Alvarez", 9)),
//   name: "notes-3", default: none, reset: true,
// )
// ```
// -> content
#let ocg-sort-table(
  // Titles of the columns, for example ("First name", "Last name", "Grade") -> array
  headers,
  // Rows of the table: a list of values per row, for example (("John", "Doe", 5), ...) -> array
  rows,
  // Prefix of the names of the generated OCGs and group (letters, digits, - and _); auto: "sort-tbl-n", n being the rank
  // of the table in the document -> auto | str
  name: auto,
  // Indices (from 0) of the sortable columns; auto: all -> auto | array
  sortable: auto,
  // Index of the column sorted in ascending order when opened; none: the initial order of the rows -> none | int
  default: 0,
  // Adds to each sortable header the arrows ▲ (ascending) and ▼ (descending) to be able to sort in both directions ->
  // bool
  toggle-order: false,
  // Shows the direction of the sort: an arrow on the active column (without `toggle-order`), or the active arrow in a
  // darker colour (with `toggle-order`) -> bool
  sort-indicator: true,
  // Adds to the header of the last column a small × that brings back the table as it was when opened (initial order with
  // `default: none`, otherwise sorted on the `default` column); a content replaces the ×, for example [↺] -> bool | content
  reset: false,
  // Arguments passed to `table` (columns, align, stroke, fill, inset...): they replace the default values (one column per
  // title, top and bottom rules) -> arguments
  ..table-args,
) = context {
  let n-cols = headers.len()
  let sort-cols = if sortable == auto { range(n-cols) } else { sortable }
  assert(default == none or default in sort-cols,
    message: "ocg-sort-table: `default` must be a sortable column (or none)")
  assert(rows.all(r => r.len() == n-cols),
    message: "ocg-sort-table: each row must have as many values as there are titles")

  let base = if name == auto { "sort-tbl-" + str(_sort-n.get().first() + 1) } else { name }
  _sort-n.step()
  let grp = base + "-grp"
  let layer(c, dir) = base + "-" + str(c) + "-" + dir

  // Possible states: (column or none, direction "asc" or "desc"), in order of appearance
  let states = ()
  if default == none { states.push((col: none, dir: "none")) }
  for c in sort-cols {
    states.push((col: c, dir: "asc"))
    if toggle-order { states.push((col: c, dir: "desc")) }
  }
  let layer-of(s) = if s.col == none { base + "-none" } else { layer(s.col, s.dir) }
  let initial = if default == none { (col: none, dir: "none") } else { (col: default, dir: "asc") }

  let variant(s) = {
    let sorted-rows = if s.col == none { rows } else {
      let sorted = rows.sorted(key: r => r.at(s.col))
      if s.dir == "desc" { sorted.rev() } else { sorted }
    }

    let cell(c) = {
      let title = headers.at(c)
      if c not in sort-cols { return strong(title) }
      let active = s.col == c
      if not toggle-order {
        // a single direction: the link leads to "ascending" in all variants; the room of the ▲ is reserved (invisible when
        // the column is not active) so that the layout, hence the links, are identical in all variants
        let shown = if sort-indicator { [#title #text(size: 0.75em, if active { [▲] } else { hide[▲] })] } else { title }
        return ocg-cycle(grp, layer(c, "asc"), strong(shown))
      }
      // two fixed zones per header (same size and same target in all variants): the title and ▲ lead to "ascending",
      // ▼ to "descending"
      let arrow(glyph, dir) = box(width: 0.9em, align(center, text(
        size: 0.75em,
        fill: if sort-indicator and not (active and s.dir == dir) { luma(170) } else { black },
        glyph,
      )))
      [#ocg-cycle(grp, layer(c, "asc"), strong(title))#h(0.3em)#ocg-cycle(grp, layer(c, "asc"), arrow([▲], "asc"))#ocg-cycle(grp, layer(c, "desc"), arrow([▼], "desc"))]
    }

    // × to go back to the state at opening, in the header of the last column: same position and same target in all
    // variants; greyed out when already there
    let header(c) = if reset != false and c == n-cols - 1 {
      let at-start = s.col == initial.col and s.dir == initial.dir
      let mark = if reset == true { [×] } else { reset }
      [#cell(c)#h(0.4em)#ocg-cycle(grp, layer-of(initial), text(
        size: 0.9em,
        fill: if sort-indicator and at-start { luma(170) } else { black },
        mark,
      ))]
    } else { cell(c) }

    let args = (
      columns: n-cols,
      stroke: (x, y) => if y == 0 { (top: 1pt, bottom: 0.6pt) } else if y == sorted-rows.len() { (bottom: 1pt) } else { none },
    ) + table-args.named()
    table(
      ..args,
      ..range(n-cols).map(header),
      ..sorted-rows.flatten().map(v => [#v]),
    )
  }

  // all the variants have the same size: that of the largest, measured at the available width (fr columns)
  layout(size => {
    let variants = states.map(variant)
    let sizes = variants.map(v => measure(v, width: size.width))
    box(width: calc.max(..sizes.map(m => m.width)), height: calc.max(..sizes.map(m => m.height)), {
      // all the states in the group, including the initial order (`default: none`) that no header targets: without this
      // `ocg-cycle` would never hide it and it would stay stacked on the sorted table
      ocg-radio(..states.map(layer-of), group: grp)
      for (i, s) in states.enumerate() {
        let on = if default == none { s.col == none } else { s.col == default and s.dir == "asc" }
        place(top + left, ocg-layer(layer-of(s), on: on, variants.at(i)))
      }
    })
  })
}

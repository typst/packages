#let _mode = sys.inputs.at("calepin-mode", default: "render")
#let _target = sys.inputs.at("calepin-target", default: none)

#let _is-query() = _mode == "query"
#let _is-render() = _mode == "render"
// Calepin passes `calepin-mode` on every Typst run it drives; plain Typst
// tooling previewing a notebook between runs does not.
#let _is-managed() = "calepin-mode" in sys.inputs
// Calepin names the format. Otherwise Typst does, but only where there is a
// context. Code that can run without one uses `_by-target`.
#let _is-html() = if _target == none { target() == "html" } else { _target == "html" }
#let _is-paged() = not _is-html()
#let _by-target(render) = if _target == none { context render(_is-html()) } else { render(_is-html()) }

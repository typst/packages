#import "../theme/state.typ": get-theme
#import "../frames/backdrop.typ": backdrop-fill, backdrop-covered

// Renders the component `name` with the active theme.
// If the theme defines `theme.components.<name>`, that function is used;
// otherwise `default` is. Both are called as `f(theme, ..args)`, where `args`
// are the component arguments, already checked.
//
// A theme can therefore replace any component, e.g.
//   components: (read-aloud: (theme, body) => ...)
//
// `backdrop` (see frames/backdrop.typ): `auto` follows the theme's `backdrop`
// key. Framed components draw it themselves, in the shape of their frame: they
// receive its fill as `theme.backdrop-fill`. Other components (`framed: false`)
// are drawn over a backdrop slightly larger than them.
#let themed(name, default, args, backdrop: auto, framed: true) = context {
  let theme = get-theme()
  // Inside a gm-screen panel that already has a backdrop, `auto` adds none.
  let value = if backdrop != auto { backdrop }
    else if backdrop-covered.get() { none }
    else { theme.at("backdrop", default: none) }
  let fill = backdrop-fill(theme, value)
  let custom = theme.at("components", default: (:)).at(name, default: none)
  let render = if custom != none { custom } else { default }
  let body = render(theme + (backdrop-fill: if framed { fill }), ..args)
  if fill == none or framed { body } else {
    block(width: 100%, fill: fill, radius: 2pt, outset: (x: 5pt, y: 4pt), above: 1.2em, below: 1.2em, body)
  }
}

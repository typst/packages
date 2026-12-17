#import "@preview/alertoni:2.0.0" as alertoni: types
#import "imports.typ": *
#import "template.typ": template, raw-block


#show: template


#let package-name = "Alertoni"
#let typst-toml = toml("../typst.toml")


#let my-link(link, body) = {
  underline(offset: 0.15em, text(blue, std.link(link, body)))
}

#let func-link(link, body) = {
  underline(offset: 0.05em, evade: false, std.link(link, body), stroke: 3pt + blue.transparentize(70%))
}


/* -------------------------------------------------------------------------- */
/*                               Show/Set Rules                               */
/* -------------------------------------------------------------------------- */





#let my-style(title, _, body, paint, _, _) = {
  text(paint, strong[#title ]) + [#body]
}


/* -------------------------------------------------------------------------- */
/*                              Custom Raw Blocks                             */
/* -------------------------------------------------------------------------- */

#show raw: it => {
  show "<package-version>": typst-toml.package.version
  it
}





/* -------------------------------------------------------------------------- */
/*                                  Functions                                 */
/* -------------------------------------------------------------------------- */


#let typst-toml = toml("../typst.toml")

#let callout-types = (
  types.info,
  types.warning,
  types.important,
  types.caution,
  types.tip,
  types.correct,
  types.incorrect,
  types.example,
)

#let code-block = block.with(width: 100%, inset: 0.5em, stroke: gray.lighten(50%), radius: 0.3em)





/* -------------------------------------------------------------------------- */
/*                                   Content                                  */
/* -------------------------------------------------------------------------- */




#place(
  top + center,
  scope: "parent",
  float: true,
  {
    v(1cm)
    image("banner.svg")
  },
)
#v(2cm)

#divider()

#[
  #set heading(outlined: false)
  = About
]
#emph(package-name) is a package that introduces various callouts types with three different styles. In addition the package supports custom callout types, custom styling and switching icon sets.

#divider()

```horizontal-example
{deco}#import "@preview/alertoni:<package-version>" as at

#at.callout(
  type: at.types.important,
  title: [Kitty!],
  [
    #image("./images/little-kitty.jpg")
  ],
)
```

#pagebreak()

#outline()

#pagebreak()

#show ref: it => {
  if str(it.target).starts-with("alertoni:") {
    let label = str(it.target).trim("alertoni:")
    let e = label.split(".")

    if e.len() >= 2 {
      show e.first(): set text(gray)
      show e.last(): set text(purple)
      show ".": set text(black)
      set underline(stroke: 0.0pt)

      

      link(it.target, raw(label))

    } else {
      panic(str(it.target))
    }
  } else {
    it
  }
}

#include "sections/installation.typ"

#pagebreak()

#include "sections/usage.typ"

#pagebreak()

#include "sections/api_reference.typ"

#v(1fr)

#align(center,image(height: 7cm, "assets/Human_made_logo_by_Matt_Kindt.png"))
#v(1cm)


#pagebreak()

#include "sections/changelog.typ"


#v(1fr)

= Legalities

- https://tabler.io/icons $=>$ for the predefined types' icons.
- https://www.jetbrains.com/lp/mono/ $=>$ For the monospace font
- https://www.brailleinstitute.org/freefont/ $=>$ For the paragraph font

- Compiled using `typst` v#sys.version on the #datetime.today().display("[year]-[month]-[day]")
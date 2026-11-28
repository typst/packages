#import "../imports.typ": *
#import "@preview/alertoni:2.0.0" as at
#import "../template.typ": package-name, raw-block, tytyp

= Usage

== Callout Styles

_Styles_ in the context of _Alertoni_ is how the callout look, so the drawing style. The package comes with three predefined styles and allows for user defined styles.

=== Predefined Styles


#[#set raw(lang: "boxed-")
  The three predefined styles are `minimal`, `compact`, `quarto`. The last style `quarto` is inspired by (aka. almost identical copy of) Quarto's #link("https://quarto.org/docs/authoring/callouts.html")[callout blocks].

  To access these styles, #package-name comes with a submodule called #text(purple, `styles`).
]


```horizontal-example
{hide}#set raw(lang: "typc")
#at.callout(
  style: at.styles.minimal,
  [Style `"minimal"`]
)
```

```horizontal-example
{hide}#set raw(lang: "typc")
#at.callout(
  style: at.styles.quarto,
  [Style `"quarto"`]
)
```

```horizontal-example
{hide}#set raw(lang: "typc")
#at.callout(
style: at.styles.compact, [Style `"compact"`]
) -- it is also an inline style.
```

=== Creating & Using Custom Callout Styles

To allow for a more individual customization of the style, a custom callout style can be defined. To "assign" a custom style, a function in the shape of

#raw-block(```typc
(title, icon, content, paint, kind, supplement, numbering, ..args) => {...}
```)

is passed onto the @alertoni:callout.style parameter.


```horizontal-example
#let my(title,_,body,paint,_,..arg) = {
  text(paint, strong[#title ]) + [#body]
}

#at.callout(style: my, [
  about a new style!
])
```

#at.callout(type: at.types.caution, [The styles define how the callout is displayed/rendered. The `#callout` function handles value selection and filtering.], width: 80%)


#at.callout(type: at.types.important, [When creating custom styles, be sure to follow the behaviour set by @alertoni:callout.color, @alertoni:callout.title and @alertoni:callout.supplement (#set raw(lang: "boxed-typc")
  as in respect `none` values)], width: 80%)

Check out the predefined styles on how these can be used: #link("https://codeberg.org/joelvonrotz/typst-alertoni/src/branch/main/src/styles.typ")

#pagebreak()



== Callout Types

Callout types define the kind of callouts. As with the styles, the package comes with various predefined types and allows for user defined ones to be added.

=== Predefined Types

```horizontal-example
#at.callout(type: at.types.info, [])
#at.callout(type: at.types.warning, [])
#at.callout(type: at.types.important, [])
#at.callout(type: at.types.caution, [])
#at.callout(type: at.types.tip, [])
#at.callout(type: at.types.correct, [])
#at.callout(type: at.types.incorrect, [])
#at.callout(type: at.types.example, [])
```

=== Creating & Using Custom Callout Types <sec:callout:custom-types>

To add custom types, these can be created using dictionaries. These dictionaries require at least the first three entries in the list below.

#v(5mm)
#layout(size => {
  let content = [
    - *`color`* #h(1em) #tytyp.color #h(0.25em) #text(red, emph[*required*], 0.8em, baseline: -0.1em)\
      The color of the callout.

    - *`title`* #h(1em) #tytyp.string #tytyp.or #tytyp.content #tytyp.or #tytyp.dictionary #tytyp.or #tytyp.none #h(0.25em) #text(red, emph[*required*], 0.8em, baseline: -0.1em)\
      Title of the callout. Can be either a simple title or a dictionary with the language codes as key and the respective title as value. It is up to the style on how to handle this value.

    - *`icon`* #h(1em) #tytyp.content #tytyp.or #tytyp.none #h(0.25em) #text(red, emph[*required*], 0.8em, baseline: -0.1em)\
      The icon of the callout. Some styles use, some do not. It's up to the style how to handle the icon (use `none` to disable the icon)

    - *`ref`* #h(1em) #tytyp.string #h(0.25em) #text(blue, emph[*optional*], 0.8em, baseline: -0.1em)\
      In combination with `ref-format` is only needed when counters are desired (useful for adding counters to the callouts).
  ]

  let w = 6mm

  let h = measure(content, width: size.width - w)

  grid(
    columns: (w, 1fr),
    align: (horizon + center, horizon),
    text(gray, $stretch(\{, size: #(h.height + 0.5em))$), content,
  )
})
#v(5mm)

Here's an example with creating a new type called `pizza`.

```horizontal-example
#let pizza = (
  color: red,
  title: "Pizza Time!",
  icon: emoji.pizza,
  ref: "pizza"
)

#at.callout(type: pizza, [So much pizza!])
```

== Language Context

The predefined types and, if configured, user defined types can have language specific titles. These get automatically selected when setting the respective language via `#set text(lang: "...")`. All predefined types come with language support for German, English, French and Italian (English is used as fallback).

#at.callout(
  type: at.types.caution,
  width: 73%,
  [If no title is found, `#callout` will throw an error, unless a `fallback` entry exists!],
)

To expand on the `pizza` type, the `title` entry is replaced with a translation dictionary.

```horizontal-example
#let pizza = (
  color: red,
  title: (
    de: "Pizza Zeit!",
    en: "Pizza Time!",
    fallback: "Pizza Time?"
  ),
  icon: emoji.pizza,
  ref: "pizza"
)

#set text(lang: "de")
#at.callout(type: pizza, [Hier in Deutsch!])

#set text(lang: "en")
#at.callout(type: pizza, [Now in English!])

#set text(lang: "es")
#at.callout(type: pizza, [¡Y aquí en español!])
```

== Modifying Elements of a Type

Per default, #package-name uses integrated icons from #link("https://tabler.io/icons")[Tabler.io Icons]#footnote[You don't need the font, as the icons are integrated as SVGs.] for drawing the icons in the callout. These are assigned to each type inside the internal `types.typ` file of the package. There are two ways to change the icons:

1. Change the icon of existing types using #raw(lang: "typst", `#at.utility.copy-type`.text) and assign it to the new type.

```horizontal-example
#let my-info = at.utility.copy-type(
  at.types.info,
  color: purple,
  icon: strong[!]
)

#at.callout(type: my-info, lorem(10))
```


2. Set the icon using the `icon` parameter

```horizontal-example
#at.callout(icon: [🥞], lorem(10))
```

=== Overwriting Predefined Styles

The package was designed to use as few `#context` calls as possible and thus does not support global configuration (in the standard way). So for example, if you wish to replace all icons of the predefined styles, you have to use the `#at.utility.copy-type` function:

#let info = at.utility.copy-type(at.types.info, icon: [ℹ️])
#let warning = at.utility.copy-type(at.types.warning, icon: [⚠️])
#let important = at.utility.copy-type(at.types.important, icon: [⚡])
#let caution = at.utility.copy-type(at.types.caution, icon: [‼️])
#let tip = at.utility.copy-type(at.types.tip, icon: [💡])
#let correct = at.utility.copy-type(at.types.correct, icon: [✅])
#let incorrect = at.utility.copy-type(at.types.incorrect, icon: [❌])
#let example = at.utility.copy-type(at.types.example, icon: [📃])

#raw-block(```typst
#let info = at.utility.copy-type(at.types.info, icon: [ℹ️])
#let warning = at.utility.copy-type(at.types.warning, icon: [⚠️])
#let important = at.utility.copy-type(at.types.important, icon: [⚡])
#let caution = at.utility.copy-type(at.types.caution, icon: [‼️])
#let tip = at.utility.copy-type(at.types.tip, icon: [💡])
#let correct = at.utility.copy-type(at.types.correct, icon: [✅])
#let incorrect = at.utility.copy-type(at.types.incorrect, icon: [❌])
#let example = at.utility.copy-type(at.types.example, icon: [📃])
```, width: 95%)

#let types = (info,
warning,
caution,
important,
tip,
correct,
incorrect,
example)
#v(1cm)
#columns(2, [
  #for (i,t) in types.enumerate() {
    at.callout(type: t, lorem(2))
    if (i == 3) {
      colbreak()
    }
  }
])
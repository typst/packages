#import "utility.typ"
#import "styles.typ"
#import "types.typ"


///
/// -> content
#let callout(

  /// Type of callout. Can either be from the `#alertoni.types` collection or a custom dictionary.
  /// 
  /// For custom types checkout @sec:callout:custom-types #link(<sec:callout:custom-types>,[Creating & Using Custom Callout Types]).
  ///
  /// -> dictionary
  type: types.info,

  /// The overall look of the callout. Can either be from the `#alertoni.styles` collection or a custom function with the signature:
  /// 
  /// #show raw.where(block: true): set text(1.25em)
  /// 
  /// ```block-typc
  /// (title, icon, content, paint, kind, supplement, numbering, ..args) => {...}
  /// ```
  /// 
  /// #set raw(lang: "boxed-typc")
  /// 
  /// All the parameters are the "final" value after processing. For example the `auto` value of `title` or `icon` will be their processed values (so either `none` or some kind of `content` can be expected).
  /// \
  /// \
  /// 
  /// - / `kind`: is the figure reference for referencing callouts (if the style supports this). It's composition is `"alertoni:" +  type` per default (see @alertoni:callout.kind & @alertoni:callout.kind-prefix).
  /// 
  /// - / `supplement`: is the figure supplement used when referencing callouts.
  /// 
  /// - / `numbering`: is the figure numbering format.
  /// 
  /// #set raw(lang: "boxed-typst")
  /// 
  /// - / `..args`: all other *named* arguments that have been passed to `#callout`. For example the `minimal` and `quarto` styles support `width: [size]` and `height: [size]` parameters. 
  /// 
  /// \
  /// 
  /// #at.callout(type: at.types.caution, [The former three parameters are intended for use in a `#figure` element, but can be used for anything.])
  ///
  /// -> function
  style: styles.minimal,

  /// #set raw(lang: "boxed-typc")
  /// The title of the callout. If set to `auto`, uses the name of the given @alertoni:callout.type. If set to `none`, hides the title. Anything else overwrites the title.
  /// 
  ///
  /// -> content | auto | none
  title: auto,

  /// Icon of the callout. How and where the icon shows up is up to the @alertoni:callout.style parameter. Similar behaviour like @alertoni:callout.title.
  ///
  ///#v(1em)
  /// #at.callout(type: at.types.caution, width: 80%)[If a function is passed, the first argument will the color!
  /// 
  /// As an example, the predefined styles all use SVG icons in form of a function to allow coloring.
  /// ]
  /// 
  /// 
  ///#v(1em)
  /// 
  ///#example(```
  ///#at.callout([])
  /// 
  ///#at.callout([], icon: auto)
  /// 
  ///#at.callout([], icon: [Hello World])
  /// 
  ///#at.callout([], icon: (paint) => [🍕])
  ///```, scale-preview: 100%)
  /// 
  /// -> content | function | auto |  none
  icon: auto,

  /// The color/paint of the callout. Overrides the color given by the type for this callout. 
  /// 
  /// 
  ///#example(```
  ///#at.callout([])
  ///#at.callout([], color: red)
  /// 
  ///```, scale-preview: 100%)
  ///
  /// -> color
  color: auto,

  /// #set raw(lang: none)
  /// 
  /// Similar to the #link("https://typst.app/docs/reference/model/figure/#parameters-kind", `kind`) parameter of Typst's `#figure` element. #set raw(lang:"boxed-typc")
  /// This combination of @alertoni:callout.kind-prefix $+$ @alertoni:callout.kind is passed to the @alertoni:callout.style functions (#set raw(lang: "boxed-")
  /// @alertoni:callout.style)
  /// 
  /// #set raw(lang: "boxed-typc")
  /// 
  /// - / `auto`: (default)\  #v(1em, weak: true)
  ///   Type dependent value. Uses the @alertoni:callout.type's `ref` value.
  ///   If no such entry exist, the final `kind` value will be `none`.
  /// 
  /// - / #text(olive, `string`):\ Constant value that is type independent.
  /// 
  /// -> string | auto
  kind: auto,

  /// Prefix value for the @alertoni:callout.kind value.
  /// #v(5cm)
  /// 
  /// 
  /// -> string | none
  kind-prefix: "alertoni:",

  /// The supplement is used when referencing callouts (that support referencing). When set to
  /// 
  /// #set raw(lang: "boxed-typc")
  /// - / `auto` : Uses the `title` value of the respective @alertoni:callout.type.
  /// 
  /// - / others : overwrites the supplement of the current callout.
  /// 
  ///#example(```
  ///#let callout = at.callout.with(numbering: auto) 
  ///
  ///#callout([Hello]) <a>
  ///#callout([Hello], supplement: [*Hello*]) <b>
  /// 
  ///@a or @b
  ///```, scale-preview: 100%)
  ///
  /// -> content | auto
  supplement: auto,

  /// Sets the numbering format of this callout. Only supported by the styles `minimal` and `quarto` (as they use `#figure`) or custom types if utilized:
  /// 
  /// If the numbering is set to #raw(lang: "typc", `auto`.text), then the *current* `#figure`'s numbering scheme is used.
  /// 
  /// If set to #raw(lang: "typc", `none`.text), disables numbering *and* showing the supplement (if `utility.default-title-format` is used in the style).
  /// 
  ///#example(```
  ///{hide}#counter(figure.where(kind: "alertoni:info")).update(0)
  ///#set figure(numbering: "1")
  /// 
  ///#at.callout([Hello])
  ///#at.callout([Hello], numbering: auto)
  ///#at.callout([Hello], numbering: "a")
  ///
  ///#set figure(numbering: "I")
  /// 
  ///#at.callout([Hello], numbering: auto)
  ///```, scale-preview: 100%)
  /// 
  /// -> auto | none | function | content
  numbering: none,


  /// #set text(number-width: "tabular")
  /// / Positional Arguments:
  /// 
  /// Minimum of 1 and a maximum of 2 positional arguments can be passed along the function. These define the textual content of the callout (title and body)
  /// 
  /// - #underline(offset: 0.3em)[*1#sym.times* positional argument]: body only
  /// 
  /// - #underline(offset: 0.3em)[*2#sym.times* positional arguments]: *first* is title, *second* is body
  /// 
  /// 
  ///#example(```
  ///#at.callout([body])
  ///
  ///#at.callout([title],[body])
  ///
  ///#at.callout([title])[body]
  ///
  ///#at.callout[title][body]
  ///
  ///```, scale-preview: 100%)
  /// 
  /// \
  /// / Named Arguments:
  /// 
  /// Are passed along to the `style` function, in which these arguments can be used to add additional styling or other stuff.
  /// 
  /// For example the integrated `quarto` and `minimal` style both support the `width` and `height` argument for configuring their size.
  /// 
  ///#example(```
  ///#at.callout([body], width: 80%, height: 1.5cm)
  ///```, scale-preview: 100%)
  ///
  /// -> arguments
  ..content,
) = {
  /* -------------------------------- Assertion ------------------------------- */

  assert(
    (std.type(style) == function) or (std.type(style) == str and style in (callout-styles.keys())),
    message: "`style` is neither a function or of a valid string: \"minimal\", \"compact\", \"quarto\".",
  )

  assert(
    content.pos().len() <= 2,
    message: "Only one (for content only) or two (for [0] title and [1] content) positonal arguments are accepted!",
  )

  assert(std.type(type) == dictionary, message: "type must be a valid dictionary with ")

  assert(
    std.type(title) in (std.content,) or title == auto or title == none,
    message: "Parameter 'title' can only be `content`, a `function` or `auto`. It is '" + str(std.type(title)) + "'",
  )

  let color = if color == auto { type.at("color") } else { color }
  let icon = if icon == auto { type.at("icon") } else { icon }

  let title = if content.pos().len() == 2 {
    content.pos().first()
  } else if title == auto {
    if std.type(type.title) == dictionary {
      context {
        assert(
          text.lang in type.title or "fallback" in type.title,
          message: "No callout title for language '"
            + text.lang
            + "' found. Did you forget to add it or a 'fallback' entry?",
        )

        type.title.at(if text.lang not in type.title { "fallback" } else { text.lang }) // the user has to deal with the correct fallback on their own.
      }
    } else {
      type.title
    }
  } else {
    title
  }

  let body = if content.pos().len() == 2 {
    content.pos().last()
  } else {
    content.pos().first()
  }

  let ref = if kind == auto and "ref" in type {
    kind-prefix + type.ref
  } else if kind == auto and "ref" not in type{
    none
  } else {
    kind-prefix + kind
  }

  let supplement = if supplement == auto and "title" in type {
    if std.type(type.title) == dictionary {
      context type.title.at(text.lang, default: type.title.fallback)
    } else {
      type.title
    }
  } else { supplement }

  /* --------------------------- Render the Function -------------------------- */

  style(title, icon, body, color, ref, supplement, numbering, ..content.named())
}


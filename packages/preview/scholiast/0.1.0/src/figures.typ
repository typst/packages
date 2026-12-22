#import "@preview/marginalia:0.3.1"
#import "config.typ": config

/// Attach a label to content, if one was given.
///
/// The public figure functions are `context` blocks, so a trailing `<label>`
/// cannot reach the figure inside them; they take a `label` string instead.
#let _tag(body, name) = if name == none { body } else { [#body#std.label(name)] }

/// A figure set entirely in the margin, body and caption together.
///
/// LaTeX equivalent: the `marginfigure` environment.
/// -> content
#let margin-figure(
  /// -> content
  body,
  /// -> none | content
  caption: none,
  /// -> function
  kind: image,
  /// -> length
  dy: 0pt,
  /// -> auto | str
  side: auto,
  /// A label name, referenced as ```typ @name```.
  /// -> none | str
  label: none,
  /// Forwarded to `marginalia.notefigure`.
  ..args,
) = {
  let name = label
  context {
    let cfg = config.get()
    _tag(
      marginalia.notefigure(
        body,
        caption: caption,
        kind: kind,
        counter: none,
        side: side,
        dy: dy,
        text-style: cfg.text-style,
        par-style: cfg.par-style,
        ..args,
      ),
      name,
    )
  }
}

/// A table set entirely in the margin.
///
/// LaTeX equivalent: the `margintable` environment.
/// -> content
#let margin-table = margin-figure.with(kind: table)

/// A figure at text-block width whose caption is set in the margin.
///
/// The caption is intercepted by a scoped `show figure.caption` rule where it
/// would normally be typeset, and re-placed in the margin. It therefore carries
/// the real figure number, supplement and separator.
///
/// LaTeX equivalent: `\sidecaption[entry][offset]{text}` inside a float.
/// -> content
#let side-caption(
  /// -> content
  body,
  /// -> none | content
  caption: none,
  /// -> function
  kind: image,
  /// Vertical alignment of the caption against the figure. ```typc auto``` uses
  /// the value set by `set-caption-vpos` for this kind, defaulting to
  /// ```typc "bottom"```.
  /// -> auto | str
  vpos: auto,
  /// Additional vertical offset, applied after alignment.
  /// -> length
  dy: 0pt,
  /// -> auto | str
  side: auto,
  /// A label name, referenced as ```typ @name```.
  /// -> none | str
  label: none,
  /// Forwarded to `figure`.
  ..args,
) = {
  let name = label
  context {
    let cfg = config.get()
    let vpos = if vpos != auto { vpos } else {
      cfg.caption-vpos.at(repr(kind), default: "bottom")
    }

    layout(size => context {
      let figure-height = measure(body, width: size.width).height
      let column = if side == "left" { marginalia.get-left() } else { marginalia.get-right() }

      show figure.caption: it => context {
        // The caption is measured under the styles it will actually be set in,
        // not the ambient ones, or its height — and so the alignment — is wrong.
        let styled = {
          set text(..cfg.text-style)
          set par(..cfg.par-style)
          it
        }
        let caption-height = measure(styled, width: column.width).height
        // The caption is measured from just below the figure body, so every
        // offset is negative.
        let rise = if vpos == "top" {
          figure-height
        } else if vpos == "centre" {
          (figure-height + caption-height) / 2
        } else {
          caption-height
        }
        box(
          width: 0pt,
          height: 0pt,
          marginalia.note(
            counter: none,
            side: side,
            alignment: "top",
            dy: dy - rise,
            shift: "avoid",
            text-style: cfg.text-style,
            par-style: cfg.par-style,
            it,
          ),
        )
      }

      set figure(gap: 0pt)
      _tag(figure(body, caption: caption, kind: kind, ..args), name)
    })
  }
}

/// Content spanning the text block and one or both margins.
///
/// LaTeX equivalent: `\widetext`.
/// -> content
#let wide-block(
  /// -> content
  body,
  /// Which margin to grow into; ```typc "both"``` is also accepted.
  /// -> auto | str
  side: auto,
) = marginalia.wideblock(side: side, body)

/// A figure spanning the text block and the margin.
///
/// Unlike LaTeX's `figure*` this does not float: it is set where it is written.
/// -> content
#let wide-figure(
  /// -> content
  body,
  /// -> none | content
  caption: none,
  /// -> function
  kind: image,
  /// -> auto | str
  side: auto,
  /// A label name, referenced as ```typ @name```.
  /// -> none | str
  label: none,
  /// Forwarded to `figure`.
  ..args,
) = {
  let name = label
  wide-block(side: side, _tag(figure(body, caption: caption, kind: kind, ..args), name))
}

/// A table spanning the text block and the margin.
/// -> content
#let wide-table = wide-figure.with(kind: table)

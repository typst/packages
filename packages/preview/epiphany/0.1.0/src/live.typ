// Live figures: a figure that runs on the web and is a still picture in the PDF. In HTML an
// <ep-live> element that web/live.js turns into the widget registered under its name, holding the
// still picture until it does; in the PDF the still picture, with a link to the live version.

#import "theme.typ": picture-html, theme, web
#import "report.typ": url-state

/// A figure that runs on the web, `#live("solver", props: (moves: (3, 3)), caption: [...], still)`.
///
/// - `name`: the widget a page registers for it (web/live.js), and the anchor the PDF links to
///   (`#live-{name}`), so it must be unique in the document.
/// - `props`: a dictionary passed to the widget as JSON: where the example starts.
/// - `caption`: makes it a numbered figure.
/// - `fallback`: the still picture, shown in the PDF and on the web until the widget mounts (or
///   when scripts are off). Draw it from the same data as `props`, so it is the widget's first
///   frame.
#let live(name, props: (:), caption: none, fallback) = {
  // Built outside `context`, so that a label after the call attaches to the figure.
  let body = context if web() {
    html.elem("ep-live", attrs: (id: "live-" + name, name: name, props: json.encode(props, pretty: false)),
      html.elem("div", attrs: (class: "ep-live-still"), picture-html(fallback)))
  } else {
    let u = url-state.get()
    block(breakable: false, width: 100%, {
      align(center, fallback)
      v(-0.2em)
      align(right, text(8pt, fill: theme().muted)[
        #sym.triangle.filled.r Interactive on the web#if u != none [: #link(u + "#live-" + name)[#u.replace(regex("^https?://"), "")]]
      ])
    })
  }
  if caption == none { body } else { figure(body, kind: image, caption: caption) }
}

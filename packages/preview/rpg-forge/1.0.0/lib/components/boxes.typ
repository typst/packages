// Framed text components: callout, sidebar, read-aloud.
#import "themed.typ": themed
#import "../frames/frame.typ": frame
#import "../checks/tools.typ": check-type
#import "../frames/backdrop.typ": check-backdrop

// Accent colour of each callout kind.
#let callout-kinds = (
  note: "primary",
  tip: "secondary",
  warning: "accent",
  rule: "ink",
)

#let _callout(theme, title: none, kind: "note", body) = frame(
  theme, "callout", title: title, accent: theme.colors.at(callout-kinds.at(kind)), body,
)

// A framed box for a rule, a tip, a warning or a note to the game master.
//   #callout(title: "Optional rule", kind: "rule")[...]
#let callout(title: none, kind: "note", backdrop: auto, body) = {
  check-type("callout.title", title, (str, content), with-none: true)
  assert(kind in callout-kinds,
    message: "`callout.kind` must be one of " + callout-kinds.keys().join(", ") + ", received: " + repr(kind))
  check-backdrop("callout.backdrop", backdrop)
  themed("callout", _callout, arguments(title: title, kind: kind, body), backdrop: backdrop)
}

#let _sidebar(theme, title: none, body) = frame(theme, "sidebar", title: title, body)

// An aside or digression: background information, designer notes…
#let sidebar(title: none, backdrop: auto, body) = {
  check-type("sidebar.title", title, (str, content), with-none: true)
  check-backdrop("sidebar.backdrop", backdrop)
  themed("sidebar", _sidebar, arguments(title: title, body), backdrop: backdrop)
}

#let _read-aloud(theme, body) = frame(theme, "read-aloud", {
  set text(style: "italic")
  body
})

// Text the game master reads aloud to the players.
#let read-aloud(backdrop: auto, body) = {
  check-backdrop("read-aloud.backdrop", backdrop)
  themed("read-aloud", _read-aloud, arguments(body), backdrop: backdrop)
}

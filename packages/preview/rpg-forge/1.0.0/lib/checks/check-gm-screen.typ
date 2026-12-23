#import "tools.typ": check-type
#import "check-theme.typ": check-theme

#let check-gm-screen(theme, title, panels, lang, custom-i18n, margin, debug) = {
  check-theme(theme)
  check-type("title", title, (str, content), with-none: true)
  if panels != auto {
    check-type("panels", panels, (int,))
    assert(panels > 0, message: "`panels` must be positive, received: " + str(panels))
  }
  check-type("lang", lang, (str,), with-none: true)
  check-type("custom-i18n", custom-i18n, (dictionary,), with-none: true)
  if margin != auto { check-type("margin", margin, (length, relative, dictionary)) }
  check-type("debug", debug, (bool,))
}

#let _check-tracks(name, tracks) = {
  check-type(name, tracks, (int, array))
  if type(tracks) == int {
    assert(tracks > 0, message: "`" + name + "` must be positive, received: " + str(tracks))
  } else {
    assert(tracks.len() > 0, message: "`" + name + "` must not be empty")
  }
}

#let check-panel(columns, rows, title, items) = {
  _check-tracks("columns", columns)
  _check-tracks("rows", rows)
  check-type("title", title, (str, content), with-none: true)
  assert(items.named().len() == 0,
    message: "unknown panel parameter(s): " + items.named().keys().join(", "))
}

#let check-cell(colspan, rowspan, x, y, title) = {
  check-type("colspan", colspan, (int,))
  check-type("rowspan", rowspan, (int,))
  if x != auto { check-type("x", x, (int,)) }
  if y != auto { check-type("y", y, (int,)) }
  check-type("title", title, (str, content), with-none: true)
}

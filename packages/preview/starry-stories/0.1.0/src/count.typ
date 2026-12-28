// The words of a piece of content, and how long it takes to say them.

#let plain(it) = {
  if type(it) == str { it } else if type(it) == array { it.map(plain).join(" ") } else if type(it) != content { "" } else if it.func() == smartquote { "'" } else if it.func() in (linebreak, parbreak, h, v) { " " } else if it.has("text") { plain(it.text) } else if it.has("children") { it.children.map(plain).join("") } else if it.has("body") { plain(it.body) } else if it.has("child") { plain(it.child) } else if repr(it.func()) == "space" { " " } else { "" }
}

#let words(it) = {
  let text = plain(it)
  if text == none { () } else { text.matches(regex("[\p{L}\p{N}][\p{L}\p{N}'’.,:%-]*")).map(m => m.text) }
}

#let speaking-seconds(it, pace: 140) = words(it).len() / pace * 60

#let clock(seconds) = {
  let rounded = int(calc.round(seconds / 5)) * 5
  let rest = calc.rem(rounded, 60)
  str(calc.quo(rounded, 60)) + ":" + (if rest < 10 { "0" }) + str(rest)
}

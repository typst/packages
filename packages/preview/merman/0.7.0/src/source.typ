#let source-text-value(source) = {
  if type(source) == str {
    source
  } else if type(source) == content and source.func() == raw {
    source.text
  } else {
    panic("merman source must be a string or raw block; use `mermaid(\"...\")` or pass a fenced raw block, not a markup content block")
  }
}

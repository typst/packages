// Shared assertion helpers.

// NOTE: for accurately checking if the codepoint is an _assigned_ Unicode codepoint
// we need to query the Unicode database, which is not yet implemented
#let _is-valid-unicode(codepoint) = {
  (
    type(codepoint) == int
      and 0 <= codepoint
      and codepoint <= 0x10FFFF
      and not (0xD800 <= codepoint and codepoint <= 0xDFFF) // not a surrogate
  )
}

#let _assert-index(index) = assert(
  type(index) == int and 0 <= index and index < 0xFFFFFFFF,
  message: "index must be an integer between 0 and 2^32 - 1",
)

#let _assert-codepoints(codepoints) = assert(
  type(codepoints) == array and codepoints.all(_is-valid-unicode),
  message: "codepoints must be an array of valid Unicode codepoints.",
)

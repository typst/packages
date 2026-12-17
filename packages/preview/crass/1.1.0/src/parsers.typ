#import "types.typ": combined, err, expected, ok, z

/// Return the argument unchanged (the identity function).
///
/// *NOTE:* This is not a parser _or_ a combinator.
///
/// This function is useful in conjunction with @cmd:map-or for when you only want the `or` behaviour.
///
/// ```example
/// #map-or(rgx("^[a-z]+"), id, "a")("abc")
/// ```
///
/// ```example
/// #map-or(rgx("^[a-z]+"), id, "a")("123")
/// ```
#let id(x) = x

/// Match a regular expression.
///
/// *NOTE:* Your regular expression *must* match the start of the string, otherwise strange parsing behaviour will occur.
/// A best attempt is made to check this at parse time, but it is not perfect.
///
/// ```example
/// #rgx("^\d+")("123abd")
/// ```
///
/// ```example
/// #rgx("^\d+")("abc123")
/// ```
///
/// -> func
#let rgx(
  /// The regular expression to use.
  ///
  /// This should be a string, the regex will be defined immediately so there is no penalty when parsing.
  ///
  /// -> str
  expression,
  /// What you expect the regex to match.
  ///
  /// If empty, the regular expression itself is used.
  /// This is discouraged, however, as regular expressions may not be understood by your users.
  ///
  /// -> str
  ..one-of,
) = {
  let expression = z.parse(expression, z.string())
  let one-of = z
    .parse(
      one-of,
      z.sink(positional: z.array(z.string())),
    )
    .pos()

  let one-of = if one-of.len() == 0 {
    (expression,)
  } else {
    one-of
  }
  let expression = regex(expression)

  input => {
    let match = input.match(expression)
    if match == none {
      err(input, expected(input, ..one-of))
    } else {
      assert.eq(
        match.start,
        0,
        message: "parsers must match the start of the string",
      )
      ok(input.slice(match.end), match.text)
    }
  }
}

/// Match a run of whitespace.
///
/// ```example
/// #whitespace("   a")
/// ```
///
/// ```example
/// #whitespace("a")
/// ```
///
/// -> func
#let whitespace = rgx("^\s+", "whitespace")

/// Try a series of parsers until one succeeds.
///
/// @cmd:alt will always return the first match, so make sure that earlier parsers don't prevent later parsers from matching.
///
/// By default, the error value will consist of the error values from each attempted parser, you are strongly encouraged to pass your own value to `one-of` if your parsers are complex.
/// In particular, parsers which will return an error somewhere other than the current position (e.g. @cmd:seq) can lead to difficult to understand errors.
///
/// ```example
/// #alt(tag("a"), tag("z"))("zyx")
/// ```
///
/// ```example
/// #alt(
///   seq(tag("a"), tag("b")),
///   tag("c"),
/// )("acb")
/// ```
///
/// ```example
/// #alt(
///   seq(tag("a"), tag("b")),
///   tag("c"),
///   one-of: ("'ab'", "'c'"),
/// )("acb")
/// ```
///
/// -> func
#let alt(
  /// The parsers to try.
  /// -> func
  ..parsers,
  /// What is expected at the current position.
  ///
  /// If ```typ none``` then this will be constructed from the errors returned by @cmd:alt.parsers.
  ///
  /// -> array
  one-of: none,
) = {
  let parsers = z
    .parse(
      parsers,
      z.sink(positional: z.array(z.function())),
    )
    .pos()

  // Valkyrie doesn't handle nullable arrays---it returns an empty array on none---so we need to only test the argument if it's not none.
  let one-of = if one-of == none {
    none
  } else {
    z.parse(one-of, z.array(z.string()))
  }

  input => {
    let errors = ()
    for parser in parsers {
      let (success, input: advanced, output) = parser(input)

      if success {
        return ok(advanced, output)
      } else {
        errors.push(output)
      }
    }

    if one-of == none {
      err(input, combined(..errors))
    } else {
      err(input, expected(input, ..one-of))
    }
  }
}

/// Match a parser bracketed by two others.
///
/// This parser will match the first parser and discard it, match the second parser and keep its output, then match the third parser and discard it.
///
/// ```example
/// #brack(tag("["), rgx("^[A-Z][a-z]?"), tag("]"))("[He]")
/// ```
///
/// ```example
/// #brack(tag("["), rgx("^[A-Z][a-z]?"), tag("]"))("[2]")
/// ```
///
/// ```example
/// #brack(tag("["), rgx("^[A-Z][a-z]?"), tag("]"))("[He)")
/// ```
///
/// -> func
#let brack(
  /// The parser to use for the left bracket.
  ///
  /// The output from this parser is discarded.
  ///
  /// -> func
  left,
  /// The parser to use for the content.
  ///
  /// The output from this parser is kept.
  ///
  /// -> func
  bracketed,
  /// The parser to use for the right bracket.
  ///
  /// The output from this parser is discarded.
  ///
  /// -> func
  right,
) = {
  let left = z.parse(left, z.function())
  let bracketed = z.parse(bracketed, z.function())
  let right = z.parse(right, z.function())

  input => {
    let bookmark = input

    let (success, input, output) = left(input)
    if not success {
      return err(bookmark, output)
    }

    let (success, input, output: kept-output) = bracketed(input)
    if not success {
      return err(bookmark, kept-output)
    }

    let (success, input, output) = right(input)
    if success {
      ok(input, kept-output)
    } else {
      err(bookmark, output)
    }
  }
}

/// Match a series of elements, separated by a delimiter which is discarded.
///
/// This parser will _not_ match a trailing delimiter, you must parse it using @cmd:opt if you desire this behaviour.
///
/// *NOTE:* This parser will never fail.
// However, it will panic if the delimiter successfully matches zero bytes as this has no known use cases and can cause confusing parsing bugs.
///
/// ```example
/// #delim0(eat-ws(rgx("^[a-z]+")), tag(","))("foo, bar, baz,")
/// ```
///
/// -> func
#let delim0(
  /// The element that will be repeatedly matched.
  ///
  /// The output of this parser will be returned as output.
  ///
  /// -> func
  element,
  /// The delimiter between elements.
  ///
  /// The output of this parser will be discarded.
  ///
  /// -> func
  delimiter,
) = {
  let element = z.parse(element, z.function())
  let delimiter = z.parse(delimiter, z.function())

  input => {
    let outputs = ()

    let (success, input, output) = element(input)

    if success {
      outputs.push(output)
    } else {
      return ok(input, outputs)
    }

    let (success, input: advanced, output) = delimiter(input)
    if success and advanced == input {
      panic("delimiter successfully matched zero bytes")
    }

    while success {
      (success, input: advanced, output) = element(advanced)
      if not success {
        return ok(input, outputs)
      }

      outputs.push(output)
      input = advanced

      (success, input: advanced, output) = delimiter(input)
      if success and advanced == input {
        panic("delimiter successfully matched zero bytes")
      }
    }

    ok(advanced, outputs)
  }
}

/// Match a series of elements, separated by a delimiter which is discarded, ensuring at least one element is present.
///
/// Optionally you can supply a separate parser to be applied for the first element.
///
/// This parser will _not_ match a trailing delimiter, you must parse it using @cmd:opt if you desire this behaviour.
///
/// *NOTE:* This will panic if the delimiter successfully matches zero bytes as this is unsupported.
///
/// ```example
/// #delim1(eat-ws(rgx("^[a-z]+")), tag(","))("foo, bar, baz,")
/// ```
///
/// ```example
/// #delim1(eat-ws(rgx("^[a-z]+")), tag(","))(",")
/// ```
///
/// -> func
#let delim1(
  /// The element that will be repeatedly matched.
  ///
  /// The output of this parser will be returned as output.
  ///
  /// -> func
  element,
  /// The delimiter between elements.
  ///
  /// The output of this parser will be discarded.
  ///
  /// -> func
  delimiter,
  /// An optional parser to be used for the first element.
  /// -> func
  first: none,
) = {
  let element = z.parse(element, z.function())
  let delimiter = z.parse(delimiter, z.function())
  let first = if first == none {
    element
  } else {
    z.parse(first, z.function())
  }

  input => {
    let outputs = ()

    let (success, input, output) = first(input)
    if success {
      outputs.push(output)
    } else {
      return err(input, output)
    }

    let (success, input: advanced, output) = delimiter(input)
    if success and advanced == input {
      panic("delimiter successfully matched zero bytes")
    }

    while success {
      (success, input: advanced, output) = element(advanced)
      if not success {
        return ok(input, outputs)
      }

      outputs.push(output)
      input = advanced

      (success, input: advanced, output) = delimiter(input)
      if success and advanced == input {
        panic("delimiter successfully matched zero bytes")
      }
    }

    ok(advanced, outputs)
  }
}

/// Match a parser, discarding any preceding or succeeding whitespace.
///
/// ```example
/// #eat-ws(tag("a"))("  a  b")
/// ```
///
/// ```example
/// #eat-ws(tag("b"))("  a  b")
/// ```
///
/// -> func
#let eat-ws(
  /// The parser to wrap.
  /// -> func
  parser,
) = {
  let parser = z.parse(parser, z.function())

  input => {
    let bookmark = input

    let (input, ..) = whitespace(input)
    let (success, input, output) = parser(input)
    let (input, ..) = whitespace(input)

    if success {
      ok(input, output)
    } else {
      err(bookmark, output)
    }
  }
}

/// Match a parser, potentially with some escaped content.
///
/// The best way to think about this combinator is as a superpowered version of @cmd:delim0, where the escape sequence is essentially the delimiter.
/// Specifically, this combinator matches @cmd:esc.content then checks for @cmd:esc.escape and if it is present adds the output of @cmd:esc.escapable to the outputs and matches @cmd:esc.content again.
///
/// Importantly, this parser will *not* match the content parser multiple times in a row, so if you use something like @cmd:tag then only one of them will be matched.
///
/// ```example
/// #esc(rgx("^[^%]+"), tag("%"), value(tag("n"), "\n"))("hell%no")
/// ```
///
/// -> func
#let esc(
  /// The parser to match the main content.
  ///
  /// This parser *MUST NOT* match @cmd:esc.escape.
  ///
  /// -> func
  content,
  /// The parser to match the escape "character".
  /// -> func
  escape,
  /// The parser to match the escape sequences.
  /// -> func
  escapable,
) = {
  let content = z.parse(content, z.function())
  let escape = z.parse(escape, z.function())
  let escapable = z.parse(escapable, z.function())

  input => {
    let bookmark = input

    let outputs = ()

    while input.len() > 0 {
      let (success, input: advanced, output) = content(input)
      // We treat the content parser as optional so that multiple escapes in a row, or an escape at the start of the input, can be successfully parsed.
      if success {
        outputs.push(output)
      }

      let (success, input: advanced, output) = escape(advanced)
      if not success {
        return ok(advanced, outputs)
      }

      let (success, input: advanced, output) = escapable(advanced)
      if not success {
        return err(bookmark, output)
      }

      outputs.push(output)
      input = advanced
    }

    return ok(input, outputs)
  }
}

/// Apply a parser repeatedly until it fails.
///
/// *NOTE:* This parser will never fail, if there are no elements then the output will be an empty list.
/// However, it will panic if the parser matches zero bytes as this is unsupported.
///
/// ```example
/// #many0(tag("a"))("aab")
/// ```
///
/// ```example
/// #many0(tag("a"))("baa")
/// ```
///
/// -> func
#let many0(
  /// The parser to repeatedly apply.
  /// -> func
  parser,
) = {
  let parser = z.parse(parser, z.function())

  input => {
    let outputs = ()

    let previous-input = input
    let (success, input, output) = parser(input)
    if success and previous-input == input {
      panic("parser successfully matched zero bytes")
    }

    while success {
      outputs.push(output)

      let previous-input = input
      (success, input, output) = parser(input)
      if success and previous-input == input {
        panic("parser successfully matched zero bytes")
      }
    }

    ok(input, outputs)
  }
}

/// Apply a parser repeatedly until it fails, ensuring at least one element is present.
///
/// Optionally you can supply a separate parser to be applied for the first element.
///
/// *NOTE:* This combinator will panic if the parser matches zero bytes as this is unsupported.
///
/// ```example
/// #many1(tag("a"))("aab")
/// ```
///
/// ```example
/// #many1(tag("a"))("baa")
/// ```
///
/// ```example
/// #many1(tag("a"), first: tag("b"))("baab")
/// ```
///
/// -> func
#let many1(
  /// The parser to repeatedly apply.
  /// -> func
  parser,
  /// The parser to use for the first element.
  /// -> func
  first: none,
) = {
  let parser = z.parse(parser, z.function())
  let first = if first == none {
    parser
  } else {
    z.parse(first, z.function())
  }

  input => {
    let outputs = ()

    let previous-input = input
    let (success, input, output) = first(input)

    if not success {
      return err(input, output)
    } else if previous-input == input {
      panic("first parser successfully matched zero bytes")
    }

    while success {
      outputs.push(output)

      let previous-input = input
      (success, input, output) = parser(input)
      if success and previous-input == input {
        panic("parser successfully matched zero bytes")
      }
    }

    ok(input, outputs)
  }
}

/// Apply a function to the successful result of another parser.
///
/// ```example
/// #map(rgx("^\d+"), int)("123")
/// ```
///
/// ```example
/// #map(rgx("^\d+"), int)("a123")
/// ```
///
/// -> func
#let map(
  /// The parser to match.
  /// -> func
  parser,
  /// The function to apply.
  /// -> func
  transformer,
) = {
  let parser = z.parse(parser, z.function())
  // TODO: This wants to be either a function or a type :(
  let transformer = z.parse(transformer, z.any())

  input => {
    let (success, input, output) = parser(input)
    if success {
      ok(input, transformer(output))
    } else {
      err(input, output)
    }
  }
}

/// Apply a function to the successful result of another parser, or return a constant on failure.
///
/// *NOTE:* This parser will never fail.
///
/// See the @cmd:id function for when you don't need @cmd:map-or.transformer.
///
/// ```example
/// #map-or(rgx("^\d+"), int, 0)("123")
/// ```
///
/// ```example
/// #map-or(rgx("^\d+"), int, 0)("a123")
/// ```
///
/// -> func
#let map-or(
  /// The parser to match.
  /// -> func
  parser,
  /// The function to apply.
  /// -> func
  transformer,
  /// The constant to return on failure.
  /// -> any
  constant,
) = {
  let parser = z.parse(parser, z.function())
  // TODO: This wants to be either a function or a type :(
  let transformer = z.parse(transformer, z.any())

  input => {
    let (success, input, output) = parser(input)
    if success {
      ok(input, transformer(output))
    } else {
      ok(input, constant)
    }
  }
}

/// Apply a parser, if it fails return @cmd:ok with `none` as output.
///
/// *NOTE:* This parser will never fail.
///
/// ```example
/// #opt(tag("foo"))("foobar")
/// ```
///
/// ```example
/// #opt(tag("foo"))("barfoo")
/// ```
///
/// -> func
#let opt(
  /// The parser to apply.
  /// -> func
  parser,
) = {
  let parser = z.parse(parser, z.function())

  input => {
    let (success, input, output) = parser(input)
    if success {
      ok(input, output)
    } else {
      ok(input, none)
    }
  }
}

/// Apply a set of parsers one after the other.
///
/// This parser fails if any of the parsers fail.
///
/// ```example
/// #seq(tag("ab"), tag("12"), tag("cd"))("ab12cd")
/// ```
///
/// ```example
/// #seq(tag("ab"), tag("12"), tag("cd"))("abcd")
/// ```
///
/// -> func
#let seq(
  ..parsers,
) = {
  let parsers = z
    .parse(
      parsers,
      z.sink(positional: z.array(z.function())),
    )
    .pos()

  input => {
    let bookmark = input

    let outputs = ()
    for parser in parsers {
      let (success, input: advanced, output) = parser(input)

      if success {
        outputs.push(output)
        input = advanced
      } else {
        return err(bookmark, output)
      }
    }

    ok(input, outputs)
  }
}

/// Match a literal string.
///
/// ```example
/// #tag("foo")("foobar")
/// ```
///
/// ```example
/// #tag("foo")("bar")
/// ```
///
/// -> func
#let tag(
  /// The literal string that is expected.
  /// -> str
  exp,
) = {
  let exp = z.parse(exp, z.string())

  input => {
    if input.starts-with(exp) {
      ok(input.slice(exp.len()), exp)
    } else {
      err(input, expected(input, "'" + exp + "'"))
    }
  }
}

#let _error-msg(location, one-of) = {
  let clusters = location.clusters()
  let count = calc.min(clusters.len(), 20)

  let at = if count > 0 {
    "at '" + clusters.slice(0, count).join() + "'"
  } else {
    "at the end of input"
  }

  (
    at + ", expected: " + one-of.join(", ", last: " or ")
  )
}

#let _throw-error(error) = {
  let msgs = if error.error == "expected" {
    (_error-msg(error.location, error.one-of),)
  } else if error.error == "combined" {
    error.errors.pairs().map(p => _error-msg(..p))
  } else {
    panic("unknown error", error)
  }

  panic("parse error", ..msgs)
}

/// Apply a parser and panic if it returns an error.
///
/// This combinator is useful for cases where you know an input is wrong if a certain parser fails, for example you may want to use it on the @cmd:brack.right or @cmd:esc.escapable parsers.
///
/// -> func
#let throw(
  /// The parser to apply.
  /// -> func
  parser,
) = {
  let parser = z.parse(parser, z.function())

  input => {
    let (success, input, output) = parser(input)
    if success {
      ok(input, output)
    } else {
      _throw-error(output)
    }
  }
}

/// Use a constant value as output if the parser matches.
///
/// This is conceptually equivalent to @cmd:map, but with an anonymous function which returns a constant.
///
/// ```example
/// #value(tag("true"), true)("true")
/// ```
///
/// ```example
/// #value(tag("true"), true)("false")
/// ```
///
/// -> func
#let value(
  /// The parser to match.
  /// -> func
  parser,
  /// The constant to use as output.
  /// -> any
  const,
) = {
  let parser = z.parse(parser, z.function())

  input => {
    let (success, input, output) = parser(input)
    if success {
      ok(input, const)
    } else {
      err(input, output)
    }
  }
}

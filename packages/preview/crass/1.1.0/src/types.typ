#import "@preview/valkyrie:0.2.2" as z

#let result = z.dictionary((
  success: z.boolean(),
  input: z.string(),
  output: z.any(),
))

#let error-expected = z.dictionary((
  error: z.string(), // == "expected"
  location: z.string(),
  one-of: z.array(z.string()),
))

#let error-combined = z.dictionary((
  error: z.string(), // == "combined"
  errors: z.any(), // NOTE: This is actually `z.dictionary(key: z.string(), value: z.array(z.string()))`, but Valkyrie doesn't have that functionality.
))

#let error = z.either(error-combined, error-expected)

/// Construct an unsuccessful result.
/// -> dictionary
#let err(input, error) = (success: false, input: input, output: error)

/// Construct a successful result.
/// -> dictionary
#let ok(input, output) = (success: true, input: input, output: output)

/// Construct an expected error.
///
/// An expected error is not an error that you expected to happen, but rather an error that occurs when your parser receives input that it does not expect.
///
/// -> dictionary
#let expected(location, ..one-of) = {
  let location = z.parse(location, z.string())
  let one-of = z.parse(one-of, z.sink(positional: z.array(z.string())))

  (
    error: "expected",
    location: location,
    one-of: one-of.pos(),
  )
}

/// Construct a combined error.
///
/// A combined error is a list of several errors that might point to different locations.
///
/// @cmd:combined will coalesce all errors at a certain location into one, and if there is only one location it will use @cmd:expected.
///
/// In general this error should not come up often, you should use @cmd:throw to fail at points where there is no need to backtrack.
///
/// -> dictionary
#let combined(..errors) = {
  let coalesced = (:)

  for error in errors.pos() {
    let inner-coalesced = if error.error == "combined" {
      error.errors
    } else if error.error == "expected" {
      (error.location: error.one-of)
    } else {
      panic("unknown error type: ", error.error)
    }

    for (location, one-of) in inner-coalesced {
      if not location in coalesced {
        coalesced.insert(location, ())
      }

      for expected in one-of {
        coalesced.at(location).push(expected)
      }
    }
  }

  if coalesced.len() == 0 {
    panic("tried to construct a combined error out of no errors")
  } else if coalesced.len() == 1 {
    let ((location, one-of),) = coalesced.pairs()
    expected(location, ..one-of.dedup())
  } else {
    (error: "combined", errors: coalesced.map(one-of => one-of.dedup()))
  }
}

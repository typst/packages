#import "../utils.typ": tls
// 14/02/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// Possible `languages` data entries are as follows:
// 
// array: string
// none

// array: str. Shown as written, like 5etools: the data already has the case
// of the book ("Common", "Deep Speech", "telepathy 60 ft.", "understands
// Common but can't speak"), and its text isn't translated.
#let process-lang(body) = {
  if not body.keys().contains("languages") { return }
  if body.languages == none { return (proc: [--], amount: 1) }

  return (proc: body.languages.join(", "), amount: body.languages.len())
}

/// The 2024 Languages line: "None" when the data has no language ("--").
#let process-lang-2024(body) = {
  let langs = process-lang(body)
  let langs = if langs == none { none } else { langs.proc }
  if langs == [--] or langs == none and "languages" in body { tls("none-2024") } else { langs }
}

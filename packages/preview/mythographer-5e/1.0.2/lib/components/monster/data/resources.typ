// Homebrew `resource` (5etools brew schema): named pools shown over the
// stat lines, before Saving Throws, e.g. "Ki Points 12 (4d6)".
//
// array: dict
//    > `name`: str
//    > `value`: int - required
//    > `formula`: str (dice)

/// The resources as (name, value) pairs: "12 (4d6)", or "12". None without any.
#let process-resources(body) = {
  let res = body.at("resource", default: none)
  if res == none or res.len() == 0 { return none }
  res.map(r => (
    r.at("name", default: ""),
    if "formula" in r [#r.value (#r.formula)] else [#r.value],
  ))
}

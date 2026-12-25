#let author-keys = ("name", "affiliation", "email")

#let check-keys(option, val, keys) = {
  assert(
    type(val) == dictionary,
    message: "jilid-artikel: `" + option + "` expects a dictionary",
  )
  for key in val.keys() {
    assert(
      key in keys,
      message: "jilid-artikel: unknown option `"
        + option
        + "."
        + key
        + "`. Valid options here: "
        + keys.map(k => "`" + k + "`").join(", "),
    )
  }
}

#let check-group(option, val, defaults) = {
  check-keys(option, val, defaults.keys())
  defaults + val
}

#let check-authors(authors) = {
  let list = if type(authors) == dictionary { (authors,) } else {
    authors
  }
  assert(
    type(list) == array and list.len() > 0,
    message: "jilid-artikel: `authors` needs at least one author, "
      + "such as (name: \"Nama\", affiliation: [Universitas])",
  )
  for author in list {
    check-keys("authors", author, author-keys)
    for key in ("name", "affiliation") {
      assert(
        key in author,
        message: "jilid-artikel: each author needs `" + key + "`",
      )
    }
    assert(
      type(author.name) == str,
      message: "jilid-artikel: `authors.name` must be text in quotes",
    )
  }
  list
}

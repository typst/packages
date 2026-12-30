/*
 * Copyright (c) 2025 npikall
 *
 * This is free software: you can redistribute it and/or modify
 * it under the terms of the MIT License; see the LICENSE file for details.
 *
 * This file contains the internal helpers to display the authors of `maketitle`.
 */

#let author-name(author) = if type(author) == dictionary { author.name } else {
  author
}

// Strings and content are shown as they are.
#let format-author(author) = {
  if type(author) != dictionary { return author }
  let allowed = ("name", "affiliations", "email")
  for key in author.keys() {
    assert(
      key in allowed,
      message: "unknown author key `"
        + key
        + "`, expected one of "
        + repr(allowed),
    )
  }
  assert("name" in author, message: "author dictionary needs a `name` key")
  let affiliations = author.at("affiliations", default: none)
  if affiliations == none { affiliations = () }
  if type(affiliations) != array { affiliations = (affiliations,) }
  let email = author.at("email", default: none)
  if type(email) == str { email = link("mailto:" + email, raw(email)) }
  let details = affiliations + if email != none { (email,) }
  (author.name, ..details.map(text.with(size: 0.9em))).join(linebreak())
}

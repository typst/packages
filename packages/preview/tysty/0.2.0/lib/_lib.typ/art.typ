#import "doc.typ": _core_doc, current, documents
#import "types.typ": author, category, img
#import "tag.typ": tag
#import "util.typ": _match, to-str

// Declare a document. Most arguments map 1:1 onto `_Core_doc` fields and
#let meta(
  id: none,
  parent-id: auto,
  file-path: "(no link (uri))",
  //
  title: none,
  authors: none,
  //
  date: datetime.today(),
  lang: "en_US",
  version: "0.0.1",
  doi: "(none)",
  abstract: "",
  keywords: (),
  license: "apache-v2",
  //
  description: "",
  cover_image: img.null,
  category: category.null,
  tags: (),
  tlb: (:),
) = {
  context {
    let doc = (_core_doc.new)(
      id: id,
      parent-id: if parent-id == auto { id } else { parent-id },
      file-path: file-path,

      title: title,
      normalized-title: to-str(title),
      authors: authors,

      date: date,
      lang: lang,
      version: version,
      doi: doi,
      abstract: abstract,
      keywords: keywords,
      license: license,

      description: description,
      cover_image: cover_image,

      category: category,

      tags: tags,

      tlb: tlb,
    )

    for v in authors {
      assert(
        _match(str, v) or _match(author, v),
        message: "authors must contain strings or author records",
      )
    }
    for t in tags {
      assert(
        _match(tag, t),
        message: "tags must contain tag records",
      )
    }
    for keyword in keywords {
      assert(
        _match(str, keyword),
        message: "keywords must contain strings",
      )
    }

    // Publish the complete record for document queries.
    [#metadata(doc) <tysty-document>]
    (current.update)(
      doc,
    )
  }
  context {
    let matches = query(<tysty-document>).filter(x => x.value.id == id)
    assert(matches.len() <= 1, message: "ERROR: duplicate document id: `" + id + "`")
  }
}

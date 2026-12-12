#import "errors.typ": check, closed, object
#let validate-assets(assets) = {
  object(assets, "assets")
  for (id, entry) in assets {
    check(
      id.match(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$")) != none,
      "BRAND_INVALID_ASSET",
      "assets." + id,
      "invalid asset ID",
    )
    closed(entry, ("path", "mime_type"), "assets." + id)
    check(
      "path" in entry and "mime_type" in entry,
      "BRAND_INVALID_ASSET",
      "assets." + id,
      "path and MIME type are required",
    )
    let source = entry.path
    check(
      type(source) in (str, path),
      "BRAND_INVALID_ASSET",
      "assets." + id + ".path",
      "expected a path or root-relative /assets/ string",
    )
    // A native path keeps the caller's file scope. Strings are manifest paths.
    if type(source) == str {
      check(
        source.starts-with("/assets/")
          and source.len() > 8
          and not source.contains("\\")
          and not source.contains("\u{0}")
          and not source.contains(":")
          and not source.ends-with("/"),
        "BRAND_INVALID_ASSET",
        "assets." + id + ".path",
        "expected root-relative /assets/ file",
      )
      check(
        source.split("/").slice(1).all(part => part not in ("", ".", "..")),
        "BRAND_INVALID_ASSET",
        "assets." + id + ".path",
        "invalid path segment",
      )
    }
    check(
      entry.mime_type in ("image/png", "image/jpeg", "image/webp"),
      "BRAND_INVALID_ASSET",
      "assets." + id + ".mime_type",
      "unsupported media type",
    )
  }
  assets
}
#let asset-path(assets, id) = {
  check(
    type(id) == str and id in assets,
    "BRAND_ASSET_MISSING",
    "assets." + str(id),
    "logical asset is not staged",
  )
  assets.at(id).path
}


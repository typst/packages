# Data Structures

This document specifies the layout of internal data structures used in this
Typst package.

There are two main layers:

- **Internal data types** -- designed for [performance](/docs/typst-performance.md#typst-performance)
  and code maintainability in hot paths.
- **API data types** (user-facing) -- designed for ease of use and converted
  into internal data types by the API.

# Internal object ID (OID)

Binary encoding this OID as `bytes`, without any additional metadata or
header.

# Internal object

Internally, objects are represented as a `dictionary`

```typst no-run
#(oid, type-code, content)
```

- `oid` (`bytes`) -- binary encoding of the complete OID of this object
- `type-code` (`int`) -- object type code: "commit" `1`, "tree", `2`,
  "blob" `3` or "tag" `4`
- `content` (`bytes`) -- binary encoding of this object.

# API object ID (OID)

The user-facing "user OID"/`user-oid` of this API is a two element `array`
tuple

```typst no-run
#(localread, loose-oid)
```

- `localread` (`function`) -- provides read access to the Git
  repository of this OID
- `loose-oid` (`bytes`) -- custom binary encoding containing a header and
  OID. The header identifies the hash algorithm and indicates whether the OID
  is a prefix or complete.

# API object

The user-facing "user object"/`user-object` of this API is a `dictionary`

```typst no-run
#(
    oid: user-oid,
    type: type,
    content: content,
)
```

- `oid` ("user OID" tuple/`array`) -- ["user oid" (`user-oid`)](#API-object-ID-(OID))
- `type` (`str`) -- object type: `"commit"`, `"tree"`, `"blob"` or `"tag"`
- `content` (`bytes`) -- binary encoding of this object.

#import "core/internal.typ"
#import "core/object.typ"

#let commit(localread, oid-version, oid-size, oid) = object.read(
    localread,
    oid-version,
    oid-size,
    oid,
    internal.OBJ-COMMIT,
)

#let commit-from-tree(
    localread,
    oid-version,
    oid-size,
    tree,
    path,
) = object.from-tree(
    localread,
    oid-version,
    oid-size,
    tree,
    path,
    internal.OBJ-COMMIT,
    object.read,
)

#let tree(localread, oid-version, oid-size, oid) = object.read(
    localread,
    oid-version,
    oid-size,
    oid,
    internal.OBJ-TREE,
)

#let tree-from-tree(
    localread,
    oid-version,
    oid-size,
    tree,
    path,
) = object.from-tree(
    localread,
    oid-version,
    oid-size,
    tree,
    path,
    internal.OBJ-TREE,
    object.read,
)

#let blob(localread, oid-version, oid-size, oid) = object.read(
    localread,
    oid-version,
    oid-size,
    oid,
    internal.OBJ-BLOB,
)

#let blob-from-tree(
    localread,
    oid-version,
    oid-size,
    tree,
    path,
) = object.from-tree(
    localread,
    oid-version,
    oid-size,
    tree,
    path,
    internal.OBJ-BLOB,
    object.read,
)

#let tag(localread, oid-version, oid-size, oid) = object.read(
    localread,
    oid-version,
    oid-size,
    oid,
    internal.OBJ-TAG,
)

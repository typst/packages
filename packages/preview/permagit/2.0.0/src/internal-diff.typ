#import "core/diff.typ"
#import "core/internal.typ"
#import "core/object.typ"
#import "core/plugin.typ"
#import "internal-tree.typ"

#let tree(
    source-localread,
    source-oid-version,
    source-oid-size,
    source-tree,
    source-object-read,
    target-localread,
    target-oid-version,
    target-oid-size,
    target-tree,
    target-object-read,
    depth,
) = diff.tree(
    internal-tree.entries(
        source-localread,
        source-oid-version,
        source-oid-size,
        source-tree,
        (),
        depth,
        source-object-read,
    ),
    internal-tree.entries(
        target-localread,
        target-oid-version,
        target-oid-size,
        target-tree,
        (),
        depth,
        target-object-read,
    ),
)

#let blob(blob1, blob2, algorithm) = plugin.diff-blob(
    blob1.at(internal.OBJ-CONTENT-OFFSET),
    blob2.at(internal.OBJ-CONTENT-OFFSET),
    algorithm,
)

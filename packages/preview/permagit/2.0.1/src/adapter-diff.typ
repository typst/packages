#import "core/adapter.typ"
#import "core/api.typ"
#import "core/internal.typ"
#import "core/object.typ"
#import "internal-diff.typ"

#let tree(tree1, tree2, depth: int.max) = {
    api.user-object-type-check-tree(tree1)
    api.user-object-type-check-tree(tree2)
    return internal-diff
        .tree(
            api.user-oid-localread(tree1.oid),
            api.user-oid-oid-version(tree1.oid),
            api.user-oid-oid-size(tree1.oid),
            adapter.internal-object-from-user-object(tree1),
            object.read,
            api.user-oid-localread(tree2.oid),
            api.user-oid-oid-version(tree2.oid),
            api.user-oid-oid-size(tree2.oid),
            adapter.internal-object-from-user-object(tree2),
            object.read,
            depth,
        )
        .map(change => internal.format-change(change))
        .join("\n")
}

#let blob(blob1, blob2, algorithm: "myers") = {
    api.user-object-type-check-blob(blob1)
    api.user-object-type-check-blob(blob2)
    return internal-diff.blob(
        adapter.internal-object-from-user-object(blob1),
        adapter.internal-object-from-user-object(blob2),
        algorithm,
    )
}

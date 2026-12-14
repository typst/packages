#import "core/adapter.typ"
#import "core/quote.typ"
#import "core/api.typ"
#import "core/internal.typ"
#import "core/object.typ"
#import "internal-tree.typ"

#let entries(tree, depth: 1) = {
    api.user-object-type-check-tree(tree)

    let localread = api.user-oid-localread(tree.oid)
    let oid-version = api.user-oid-oid-version(tree.oid)
    let oid-size = api.user-oid-oid-size(tree.oid)

    return internal-tree
        .entries(
            localread,
            oid-version,
            oid-size,
            adapter.internal-object-from-user-object(tree),
            (),
            depth,
            object.read,
        )
        .map(entry => (
            mode: entry.at(internal.TREE-ENTRY-MODE-OFFSET),
            type: internal.object-type-from-type-code(entry.at(
                internal.TREE-ENTRY-TYPE-CODE-OFFSET,
            )),
            oid: api.user-oid-from-complete-oid(
                localread,
                oid-version,
                entry.at(internal.TREE-ENTRY-OID-OFFSET),
            ),
            path: entry.at(internal.TREE-ENTRY-PATH-OFFSET),
        ))
}

#let list(tree, depth: 1) = {
    api.user-object-type-check-tree(tree)

    let localread = api.user-oid-localread(tree.oid)
    let oid-version = api.user-oid-oid-version(tree.oid)
    let oid-size = api.user-oid-oid-size(tree.oid)

    return internal-tree.list(
        localread,
        oid-version,
        oid-size,
        adapter.internal-object-from-user-object(tree),
        depth,
        object.read,
    )
}

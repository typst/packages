#import "core/adapter.typ"
#import "core/api.typ"
#import "internal-read.typ"

#let commit(oid) = {
    api.user-oid-type-check(oid)

    let localread = api.user-oid-localread(oid)
    let oid-size = api.user-oid-oid-size(oid)
    let oid-version = api.user-oid-oid-version(oid)

    return api.user-object(localread, oid-version, internal-read.commit(
        localread,
        oid-version,
        oid-size,
        api.user-oid-oid(oid),
    ))
}

/// read gitlink (submodule) from tree
#let commit-from-tree(tree, path) = {
    api.user-object-type-check-tree(tree)

    let localread = api.user-oid-localread(tree.oid)
    let oid-version = api.user-oid-oid-version(tree.oid)
    let oid-size = api.user-oid-oid-size(tree.oid)

    return api.user-object(
        localread,
        oid-version,
        internal-read.commit-from-tree(
            localread,
            oid-version,
            oid-size,
            adapter.internal-object-from-user-object(tree),
            adapter.normalize-path(path),
        ),
    )
}

#let tree(oid) = {
    api.user-oid-type-check(oid)

    let localread = api.user-oid-localread(oid)
    let oid-size = api.user-oid-oid-size(oid)
    let oid-version = api.user-oid-oid-version(oid)

    return api.user-object(localread, oid-version, internal-read.tree(
        localread,
        oid-version,
        oid-size,
        api.user-oid-oid(oid),
    ))
}

/// read subtree from tree
#let tree-from-tree(tree, path) = {
    api.user-object-type-check-tree(tree)

    let localread = api.user-oid-localread(tree.oid)
    let oid-version = api.user-oid-oid-version(tree.oid)
    let oid-size = api.user-oid-oid-size(tree.oid)

    return api.user-object(localread, oid-version, internal-read.tree-from-tree(
        localread,
        oid-version,
        oid-size,
        adapter.internal-object-from-user-object(tree),
        adapter.normalize-path(path),
    ))
}

#let blob(oid) = {
    api.user-oid-type-check(oid)

    let localread = api.user-oid-localread(oid)
    let oid-size = api.user-oid-oid-size(oid)
    let oid-version = api.user-oid-oid-version(oid)

    return api.user-object(localread, oid-version, internal-read.blob(
        localread,
        oid-version,
        oid-size,
        api.user-oid-oid(oid),
    ))
}

#let blob-from-tree(tree, path) = {
    api.user-object-type-check-tree(tree)

    let localread = api.user-oid-localread(tree.oid)
    let oid-version = api.user-oid-oid-version(tree.oid)
    let oid-size = api.user-oid-oid-size(tree.oid)

    return api.user-object(localread, oid-version, internal-read.blob-from-tree(
        localread,
        oid-version,
        oid-size,
        adapter.internal-object-from-user-object(tree),
        adapter.normalize-path(path),
    ))
}

#let tag(oid) = {
    api.user-oid-type-check(oid)

    let localread = api.user-oid-localread(oid)
    let oid-size = api.user-oid-oid-size(oid)
    let oid-version = api.user-oid-oid-version(oid)

    return api.user-object(localread, oid-version, internal-read.tag(
        localread,
        oid-version,
        oid-size,
        api.user-oid-oid(oid),
    ))
}

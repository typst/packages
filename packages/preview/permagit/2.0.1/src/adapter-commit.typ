#import "core/adapter.typ"
#import "core/api.typ"
#import "internal-commit.typ"

#let header(commit, key, nth: 0) = {
    api.user-object-type-check-commit(commit)
    return internal-commit.header(
        adapter.internal-object-from-user-object(commit),
        key,
        nth,
    )
}

#let tree(commit) = {
    api.user-object-type-check-commit(commit)

    let localread = api.user-oid-localread(commit.oid)
    let oid-version = api.user-oid-oid-version(commit.oid)
    let oid-size = api.user-oid-oid-size(commit.oid)

    return api.user-object(localread, oid-version, internal-commit.tree(
        localread,
        oid-version,
        oid-size,
        adapter.internal-object-from-user-object(commit),
    ))
}

#let parent(commit, nth: 0, ancestor: 1) = {
    api.user-object-type-check-commit(commit)

    let localread = api.user-oid-localread(commit.oid)
    let oid-version = api.user-oid-oid-version(commit.oid)
    let oid-size = api.user-oid-oid-size(commit.oid)

    return api.user-object(localread, oid-version, internal-commit.parent(
        localread,
        oid-version,
        oid-size,
        adapter.internal-object-from-user-object(commit),
        nth,
        ancestor,
    ))
}

#let parents(commit) = {
    api.user-object-type-check-commit(commit)

    let localread = api.user-oid-localread(commit.oid)
    let oid-version = api.user-oid-oid-version(commit.oid)
    let oid-size = api.user-oid-oid-size(commit.oid)

    return internal-commit
        .parents(
            localread,
            oid-version,
            oid-size,
            adapter.internal-object-from-user-object(commit),
        )
        .map(object => api.user-object(localread, oid-version, object))
}

#let author(commit) = {
    api.user-object-type-check-commit(commit)
    return internal-commit.author(
        adapter.internal-object-from-user-object(commit),
    )
}

#let committer(commit) = {
    api.user-object-type-check-commit(commit)
    return internal-commit.committer(
        adapter.internal-object-from-user-object(commit),
    )
}

#let message(commit) = {
    api.user-object-type-check-commit(commit)
    return internal-commit.message(
        adapter.internal-object-from-user-object(commit),
    )
}

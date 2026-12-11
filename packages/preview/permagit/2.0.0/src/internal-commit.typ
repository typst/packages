#import "core/internal.typ"
#import "core/object.typ"
#import "core/plugin.typ"

#let header(commit, key, nth) = plugin.commit-header(
    commit.at(internal.OBJ-CONTENT-OFFSET),
    key,
    nth,
)

#let tree(localread, oid-version, oid-size, commit) = {
    let tree-hash = plugin.commit-header(
        commit.at(internal.OBJ-CONTENT-OFFSET),
        "tree",
        0,
    )
    assert(
        tree-hash != none,
        message: "malformed commit object missing tree header",
    )
    let tree-oid = plugin.hex-to-oid(tree-hash)
    assert(
        tree-oid.len() == oid-size,
        message: "commit contains corrupt tree hash",
    )
    return object.read(
        localread,
        oid-version,
        oid-size,
        tree-oid,
        internal.OBJ-TREE,
    )
}

#let parent(localread, oid-version, oid-size, commit, nth, ancestor) = {
    assert(commit != none, message: "missing commit")
    if ancestor == 0 {
        return commit
    }

    let parent-hash = plugin.commit-header(
        commit.at(internal.OBJ-CONTENT-OFFSET),
        "parent",
        if ancestor == 1 { nth } else { 0 },
    )
    if parent-hash == none {
        return none
    }
    let parent-oid = plugin.hex-to-oid(parent-hash)
    assert(
        parent-oid.len() == oid-size,
        message: "commit contains corrupt parent hash",
    )

    return parent(
        localread,
        oid-version,
        oid-size,
        object.read(
            localread,
            oid-version,
            oid-size,
            parent-oid,
            internal.OBJ-COMMIT,
        ),
        nth,
        ancestor - 1,
    )
}

#let parents(localread, oid-version, oid-size, commit) = {
    let result = ()
    let nth = 0
    let nth-parent
    while true {
        nth-parent = parent(localread, oid-version, oid-size, commit, nth, 1)
        if nth-parent == none {
            break
        }
        result.push(nth-parent)
        nth += 1
    }
    return result
}

#let author(commit) = plugin.commit-header(
    commit.at(internal.OBJ-CONTENT-OFFSET),
    "author",
    0,
)

#let committer(commit) = plugin.commit-header(
    commit.at(internal.OBJ-CONTENT-OFFSET),
    "committer",
    0,
)

#let message(commit) = plugin.commit-message(commit.at(
    internal.OBJ-CONTENT-OFFSET,
))

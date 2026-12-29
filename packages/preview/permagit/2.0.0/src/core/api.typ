#import "plugin.typ": (
    loose-oid-from-complete-oid, loose-oid-is-complete, loose-oid-oid-size,
    loose-oid-oid-version, loose-oid-sha1,
    loose-oid-sha1-non-deterministic-prefix, loose-oid-sha256,
    loose-oid-sha256-non-deterministic-prefix, loose-oid-oid-size,
    loose-oid-type-check, loose-oid-type-check-accept-non-deterministic-prefix,
    loose-oid-oid, oid-to-hex,
)
#import "internal.typ"

#let USER-OID-LOCALREAD-OFFSET = 0
#let USER-OID-LOOSE-OID-OFFSET = 1
#let USER-OID-SIZE = 2

#let user-oid-type-check(user-oid) = {
    assert(type(user-oid) == array)
    assert(user-oid.len() == USER-OID-SIZE)
    assert(type(user-oid.at(USER-OID-LOCALREAD-OFFSET)) == function)
    loose-oid-type-check(user-oid.at(USER-OID-LOOSE-OID-OFFSET))
}

#let user-oid-type-check-accept-non-deterministic-prefix(user-oid) = {
    assert(type(user-oid) == array)
    assert(user-oid.len() == USER-OID-SIZE)
    assert(type(user-oid.at(USER-OID-LOCALREAD-OFFSET)) == function)
    loose-oid-type-check-accept-non-deterministic-prefix(
        user-oid.at(USER-OID-LOOSE-OID-OFFSET),
    )
}

#let user-object-type-check-commit(user-object) = {
    assert(type(user-object) == dictionary)
    user-oid-type-check(user-object.oid)
    assert(user-object.type == internal.TYPE-COMMIT)
    assert(type(user-object.content) == bytes)
}

#let user-object-type-check-tree(user-object) = {
    assert(type(user-object) == dictionary)
    user-oid-type-check(user-object.oid)
    assert(user-object.type == internal.TYPE-TREE)
    assert(type(user-object.content) == bytes)
}

#let user-object-type-check-blob(user-object) = {
    assert(type(user-object) == dictionary)
    user-oid-type-check(user-object.oid)
    assert(user-object.type == internal.TYPE-BLOB)
    assert(type(user-object.content) == bytes)
}

#let user-object-type-check-tag(user-object) = {
    assert(type(user-object) == dictionary)
    user-oid-type-check(user-object.oid)
    assert(user-object.type == internal.TYPE-TAG)
    assert(type(user-object.content) == bytes)
}

#let user-oid-localread(user-oid) = {
    return user-oid.at(USER-OID-LOCALREAD-OFFSET)
}

#let user-oid-oid(user-oid) = {
    return loose-oid-oid(user-oid.at(USER-OID-LOOSE-OID-OFFSET))
}

#let user-oid-hash(user-oid) = {
    return oid-to-hex(loose-oid-oid(user-oid.at(USER-OID-LOOSE-OID-OFFSET)))
}

#let user-oid-oid-version(user-oid) = {
    return loose-oid-oid-version(user-oid.at(USER-OID-LOOSE-OID-OFFSET))
}

#let user-oid-oid-size(user-oid) = {
    return loose-oid-oid-size(user-oid.at(USER-OID-LOOSE-OID-OFFSET))
}

#let user-oid-is-complete(user-oid) = {
    return loose-oid-is-complete(user-oid.at(USER-OID-LOOSE-OID-OFFSET))
}

#let user-oid-from-complete-oid(localread, oid-version, oid) = {
    return (
        localread,
        loose-oid-from-complete-oid(oid-version, oid),
    )
}

/// SHA-1 hash function
#let user-oid-sha1(localread, hash) = {
    assert(type(localread) == function)
    assert(type(hash) == str)
    return (
        localread,
        loose-oid-sha1(
            localread("objects/pack/multi-pack-index"),
            bytes(hash),
        ),
    )
}

/// SHA-1 hash function (non deterministic prefix)
#let user-oid-sha1-non-deterministic-prefix(
    localread,
    hex-prefix,
) = {
    assert(type(localread) == function)
    assert(type(hex-prefix) == str)
    return (
        localread,
        loose-oid-sha1-non-deterministic-prefix(
            localread("objects/pack/multi-pack-index"),
            bytes(hex-prefix),
        ),
    )
}

/// SHA-256 hash function
#let user-oid-sha256(localread, hash) = {
    assert(type(localread) == function)
    assert(type(hash) == str)
    return (
        localread,
        loose-oid-sha256(
            localread("objects/pack/multi-pack-index"),
            hash,
        ),
    )
}

/// SHA-256 hash function (non deterministic prefix)
#let user-oid-sha256-non-deterministic-prefix(
    localread,
    hex-prefix,
) = {
    assert(type(localread) == function)
    assert(type(hex-prefix) == str)
    return (
        localread,
        loose-oid-sha256-non-deterministic-prefix(
            localread("objects/pack/multi-pack-index"),
            hex-prefix,
        ),
    )
}

#let user-object(localread, oid-version, object) = {
    if object == none {
        return none
    }
    return (
        oid: user-oid-from-complete-oid(localread, oid-version, object.at(
            internal.OBJ-OID-OFFSET,
        )),
        type: internal.object-type-from-type-code(object.at(
            internal.OBJ-TYPE-CODE-OFFSET,
        )),
        content: object.at(internal.OBJ-CONTENT-OFFSET),
    )
}

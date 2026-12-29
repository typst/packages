#import "parse.typ"
#import "plugin.typ"
#import "internal.typ"

/// returns object data from a pack file using multi-pack-index
#let from-pack(localread, oid-version, oid-size, oid-prefix, type-code) = {
    let pack-deltas-stack = ()
    let pack-start-object
    let pack-deltas
    let oid

    let midx = localread("objects/pack/multi-pack-index")

    while true {
        pack-start-object = plugin.midx-lookup-pack(midx, oid-size, oid-prefix)
        if pack-start-object == none {
            if oid == none {
                return none
            } else {
                panic(
                    "multi-pack-index missing OBJ-REF-DELTA object: "
                        + "broken delta chain between packfiles and multi-pack-index",
                )
            }
        }
        if oid == none {
            oid = pack-start-object.at(plugin.MIDX-LOOKUP-PACK-OID-OFFSET)
        }

        pack-deltas = plugin.pack-stack-deltas(
            localread(
                "objects/pack/"
                    + pack-start-object.at(
                        plugin.MIDX-LOOKUP-PACK-PACK-ID-OFFSET,
                    )
                    + ".pack",
            ),
            pack-start-object.at(plugin.MIDX-LOOKUP-PACK-OFFSET-OFFSET),
            oid-version,
            oid-size,
        )
        if (
            pack-deltas.at(
                plugin.PACK-STACK-DELTAS-BASE-OBJECT-TYPE-CODE-OFFSET,
            )
                == internal.OBJ-OFS-DELTA
        ) {
            panic("unexpected termination with OBJ_OFS_DELTA base object")
        }

        pack-deltas-stack.push((
            pack-start-object.at(
                plugin.MIDX-LOOKUP-PACK-PACK-ID-OFFSET,
            ),
            pack-deltas.at(plugin.PACK-STACK-DELTAS-OFFSETS-OFFSET),
        ))

        if (
            pack-deltas.at(
                plugin.PACK-STACK-DELTAS-BASE-OBJECT-TYPE-CODE-OFFSET,
            )
                == internal.OBJ-REF-DELTA
        ) {
            oid-prefix = pack-deltas.at(
                plugin.PACK-STACK-DELTAS-BASE-OBJECT-OID-OFFSET,
            )
            continue
        } else {
            assert(
                pack-deltas.at(
                    plugin.PACK-STACK-DELTAS-BASE-OBJECT-TYPE-CODE-OFFSET,
                )
                    == type-code,
                message: "unexpected object type code: expected type code "
                    + str(type-code)
                    + " and got "
                    + str(pack-deltas.at(
                        plugin.PACK-STACK-DELTAS-BASE-OBJECT-TYPE-CODE-OFFSET,
                    )),
            )
            break
        }
    }

    pack-deltas = pack-deltas-stack.pop()
    let content = plugin.pack-unwind-deltas(
        localread("objects/pack/" + pack-deltas.at(0) + ".pack"),
        pack-deltas.at(1),
        oid-version,
    )
    while pack-deltas-stack.len() > 0 {
        pack-deltas = pack-deltas-stack.pop()
        content = plugin.pack-unwind-deltas-from-object(
            localread("objects/pack/" + pack-deltas.at(0) + ".pack"),
            pack-deltas.at(1),
            content,
            oid-version,
        )
    }

    return (oid, type-code, content)
}

/// returns object data from loose object after stripping and checking the loose prefix
#let from-loose(localread, oid-size, oid, type-code) = {
    if oid.len() != oid-size {
        panic("incomplete object ID")
    }
    let hash = plugin.oid-to-hex(oid)
    return (
        oid,
        type-code,
        parse.object-content-from-gitformat-loose(
            plugin.decode-zlib(localread(
                "objects/"
                    + hash.slice(0, 2)
                    + "/"
                    + hash.slice(2, oid-size * 2),
            )),
            type-code,
        ),
    )
}

/// returns object data either from pack file or from loose object
#let read(localread, oid-version, oid-size, oid, type-code) = {
    let object = from-pack(localread, oid-version, oid-size, oid, type-code)
    if object == none {
        if oid.len() != oid-size {
            // cannot resolve object ID prefix: no matching object in multi-pack-index
            return none
        }
        object = from-loose(localread, oid-size, oid, type-code)
    }
    return object
}

#let from-tree(
    localread,
    oid-version,
    oid-size,
    object,
    path,
    type-code,
    object-read,
) = {
    if object == none { return none }

    if path.len() == 0 {
        assert(
            object.at(internal.OBJ-TYPE-CODE-OFFSET) == type-code,
            message: "unexpected object type code: expected "
                + str(type-code)
                + " and got "
                + str(object.at(internal.OBJ-TYPE-CODE-OFFSET)),
        )

        return object
    }

    let entry = plugin.tree-lookup(
        object.at(internal.OBJ-CONTENT-OFFSET),
        path.at(0),
        oid-version,
        oid-size,
    )
    if entry == none {
        return none
    }

    let entry-type-code = internal.object-type-code-from-mode(entry.at(
        plugin.TREE-LOOKUP-MODE-OFFSET,
    ))

    if path.len() == 1 {
        if type-code != none {
            assert(
                entry-type-code == type-code,
                message: "unexpected object entry type code in tree: expected "
                    + str(type-code)
                    + " and got "
                    + str(entry-type-code),
            )
        }
    } else if entry-type-code != internal.OBJ-TREE {
        return none
    }

    return from-tree(
        localread,
        oid-version,
        oid-size,
        object-read(
            localread,
            oid-version,
            oid-size,
            entry.at(plugin.TREE-LOOKUP-OID-OFFSET),
            entry-type-code,
        ),
        path.slice(1),
        type-code,
        object-read,
    )
}

#import "core/internal.typ"
#import "core/object.typ"
#import "core/parse.typ"
#import "core/plugin.typ"

#let entries(
    localread,
    oid-version,
    oid-size,
    tree,
    path,
    depth,
    object-read,
) = {
    let result = ()

    if depth == 0 {
        return result
    }

    for entry in parse.array-from-tree-content(oid-size, tree.at(
        internal.OBJ-CONTENT-OFFSET,
    )) {
        if entry.mode == internal.MODE-040000 and depth > 1 {
            let tree = object-read(
                localread,
                oid-version,
                oid-size,
                entry.oid,
                internal.OBJ-TREE,
            )

            assert(tree != none, message: "tree object not found")

            result += entries(
                localread,
                oid-version,
                oid-size,
                tree,
                path + (entry.name,),
                depth - 1,
                object-read,
            )
        } else {
            result.push((
                entry.mode,
                internal.object-type-code-from-mode(entry.mode),
                entry.oid,
                path + (entry.name,),
            ))
        }
    }

    return result
}

#let list(
    localread,
    oid-version,
    oid-size,
    tree,
    depth,
    object-read,
) = (
    entries(localread, oid-version, oid-size, tree, (), depth, object-read)
        .map(
            entry => (
                "0" * (6 - entry.at(internal.TREE-ENTRY-MODE-OFFSET).len())
                    + str(entry.at(internal.TREE-ENTRY-MODE-OFFSET))
                    + " "
                    + internal.object-type-from-type-code(
                        entry.at(internal.TREE-ENTRY-TYPE-CODE-OFFSET),
                    )
                    + " "
                    + plugin.oid-to-hex(entry.at(
                        internal.TREE-ENTRY-OID-OFFSET,
                    ))
                    + " " * 4
                    + internal.tree-entry-path-quote(entry)
            ),
        )
        .join("\n")
)

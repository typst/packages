#import "byte.typ"
#import "plugin.typ"
#import "internal.typ"

/// returns object bytes from decoded gitformat-loose
#let object-content-from-gitformat-loose(loose-decoded, type-code) = {
    let prefix-end = byte.find-byte(loose-decoded, 0)
    let prefix = loose-decoded.slice(0, prefix-end)
    let prefix-delimiter = byte.find-byte(prefix, 32)
    assert(
        prefix.slice(0, prefix-delimiter)
            == bytes(internal.object-type-from-type-code(type-code)),
        message: "unexpected object type",
    )
    let result-start = prefix-end + 1
    return loose-decoded.slice(
        result-start,
        result-start + int(str(prefix.slice(prefix-delimiter + 1))),
    )
}

/// returns array serialization of tree object bytes
#let array-from-tree-content(oid-size, content) = {
    let (cursor, size, result) = (0, content.len(), ())

    let mode
    let mode-end
    let name
    let name-end
    let oid
    let oid-end

    while cursor < size {
        mode-end = byte.find-byte(content, 32, start: cursor)
        assert(mode-end != none, message: "missing mode terminator")
        mode = content.slice(cursor, mode-end)
        cursor = mode-end + 1

        name-end = byte.find-byte(content, 0, start: cursor)
        assert(name-end != none, message: "missing name terminator")
        name = content.slice(cursor, name-end)
        cursor = name-end + 1

        oid-end = cursor + oid-size
        assert(oid-end <= size, message: "truncated object ID")
        oid = content.slice(cursor, oid-end)
        cursor = oid-end

        result.push((mode: mode, oid: oid, name: name))
    }
    return result
}

#let unix-timestamp(timestamp) = plugin.parse-unix-timestamp(timestamp)

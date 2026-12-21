#import "byte.typ"
#import "plugin.typ"
#import "quote.typ"

#let OBJ-OID-OFFSET = 0
#let OBJ-TYPE-CODE-OFFSET = 1
#let OBJ-CONTENT-OFFSET = 2

/// binary detection using NUL-byte heuristic
#let is-binary(content) = (
    byte.find-byte(content.slice(0, calc.min(content.len(), 8000)), 0) != none
)

#let TYPE-COMMIT = "commit"
#let TYPE-TREE = "tree"
#let TYPE-BLOB = "blob"
#let TYPE-TAG = "tag"

#let OBJ-COMMIT = 1
#let OBJ-TREE = 2
#let OBJ-BLOB = 3
#let OBJ-TAG = 4
#let OBJ-OFS-DELTA = 6
#let OBJ-REF-DELTA = 7

#let object-type-code-type = (none, TYPE-COMMIT, TYPE-TREE, TYPE-BLOB, TYPE-TAG)

/// 100644 blob    regular file
#let MODE-100644 = bytes("100644")
/// 100755 blob    executable file
#let MODE-100755 = bytes("100755")
/// 120000 blob    symbolic link
#let MODE-120000 = bytes("120000")
/// 40000  tree    directory (visualised as 040000)
#let MODE-040000 = bytes("40000")
/// 160000 commit  gitlink
#let MODE-160000 = bytes("160000")

#let object-type-code-from-type(type) = (
    if type == TYPE-COMMIT {
        return OBJ-COMMIT
    } else if type == TYPE-TREE {
        return OBJ-TREE
    } else if type == TYPE-BLOB {
        return OBJ-BLOB
    } else if type == TYPE-TAG {
        return OBJ-TAG
    } else {
        panic("invalid object type: " + str(type))
    }
)

#let object-type-from-type-code(code) = {
    assert(
        code >= 1 and code <= 4,
        message: "invalid or unnamed object type code: " + str(code),
    )
    object-type-code-type.at(code)
}

#let object-type-code-from-mode(mode) = {
    if mode == MODE-160000 {
        return OBJ-COMMIT
    }
    if mode == MODE-040000 {
        return OBJ-TREE
    }
    if mode == MODE-100644 or mode == MODE-100755 or mode == MODE-120000 {
        return OBJ-BLOB
    }
    panic("invalid mode: " + str(mode))
}

#let TREE-ENTRY-MODE-OFFSET = 0
#let TREE-ENTRY-TYPE-CODE-OFFSET = 1
#let TREE-ENTRY-OID-OFFSET = 2
#let TREE-ENTRY-PATH-OFFSET = 3

/// Compare two tree entries, taking into account only path and mode
#let base-name-compare(path1, mode1, path2, mode2) = {
    let len1 = path1.len()
    let len2 = path2.len()
    let common-len = calc.min(len1, len2)

    let prefix1 = path1.slice(0, common-len).join()
    let prefix2 = path2.slice(0, common-len).join()

    if plugin.bytes-less-than(prefix1, prefix2) {
        return -1
    } else if plugin.bytes-greater-than(prefix1, prefix2) {
        return 1
    }

    let next1 = if len1 == common-len {
        if mode1 == MODE-040000 { 47 } else { 0 }
    } else {
        path1.at(common-len)
    }

    let next2 = if len2 == common-len {
        if mode2 == MODE-040000 { 47 } else { 0 }
    } else {
        path2.at(common-len)
    }

    return if next1 < next2 {
        -1
    } else if next1 > next2 {
        1
    } else {
        0
    }
}

/// Compare two tree entries, taking into account only path and mode
#let tree-entry-path-compare(entry1, entry2) = base-name-compare(
    entry1.at(TREE-ENTRY-PATH-OFFSET),
    entry1.at(TREE-ENTRY-MODE-OFFSET),
    entry2.at(TREE-ENTRY-PATH-OFFSET),
    entry2.at(TREE-ENTRY-MODE-OFFSET),
)

#let tree-entry-path-quote(entry) = {
    let result = quote.path(entry.at(TREE-ENTRY-PATH-OFFSET))
    if entry.at(TREE-ENTRY-MODE-OFFSET) == MODE-040000 {
        result += "/"
    }
    return result
}

/// maximum similarity score 60000 as u16
#let MAX-SCORE = bytes((0xEA, 0x60))

#let CHANGE-STATUS-OFFSET = 0

#let STATUS-MODIFICATION = 0
#let STATUS-DELETION = 1
#let STATUS-ADDITION = 2
#let STATUS-RENAME = 3

#let CHANGE-ADDITION-ENTRY-OFFSET = 1
#let CHANGE-DELETION-ENTRY-OFFSET = 1
#let CHANGE-MODIFICATION-SOURCE-ENTRY-OFFSET = 1
#let CHANGE-MODIFICATION-TARGET-ENTRY-OFFSET = 2
#let CHANGE-RENAME-SOURCE-ENTRY-OFFSET = 1
#let CHANGE-RENAME-TARGET-OFFSET = 2

#let format-change(change) = {
    let status = change.at(CHANGE-STATUS-OFFSET)

    if status == STATUS-MODIFICATION {
        (
            "M "
                + tree-entry-path-quote(
                    change.at(CHANGE-MODIFICATION-TARGET-ENTRY-OFFSET),
                )
        )
    } else if status == STATUS-DELETION {
        "D " + tree-entry-path-quote(change.at(CHANGE-DELETION-ENTRY-OFFSET))
    } else if status == STATUS-ADDITION {
        "A " + tree-entry-path-quote(change.at(CHANGE-ADDITION-ENTRY-OFFSET))
    } else if status == STATUS-RENAME {
        (
            "R "
                + tree-entry-path-quote(
                    change.at(CHANGE-RENAME-SOURCE-ENTRY-OFFSET),
                )
                + " -> "
                + tree-entry-path-quote(change.at(CHANGE-RENAME-TARGET-OFFSET))
        )
    } else {
        panic("invalid change status: " + str(status))
    }
}

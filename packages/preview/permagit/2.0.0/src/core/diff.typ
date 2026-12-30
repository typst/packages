#import "internal.typ"

#let tree(source-entries, target-entries) = {
    /// sorted list of all changes (modification, deletion, addition, rename)
    let changes = ()

    let i = 0
    let j = 0
    let source-entry
    let target-entry

    while i < source-entries.len() and j < target-entries.len() {
        source-entry = source-entries.at(i)
        target-entry = target-entries.at(j)

        let path-cmp = internal.tree-entry-path-compare(
            source-entry,
            target-entry,
        )

        if path-cmp < 0 {
            changes.push((internal.STATUS-DELETION, source-entry))
            i += 1
        } else if path-cmp > 0 {
            changes.push((internal.STATUS-ADDITION, target-entry))
            j += 1
        } else {
            if (
                source-entry.at(internal.TREE-ENTRY-MODE-OFFSET)
                    != target-entry.at(internal.TREE-ENTRY-MODE-OFFSET)
                    or source-entry.at(internal.TREE-ENTRY-OID-OFFSET)
                        != target-entry.at(internal.TREE-ENTRY-OID-OFFSET)
            ) {
                changes.push(
                    (internal.STATUS-MODIFICATION, source-entry, target-entry),
                )
            }
            i += 1
            j += 1
        }
    }

    // remaining deleted
    while i < source-entries.len() {
        source-entry = source-entries.at(i)
        changes.push((internal.STATUS-DELETION, source-entry))
        i += 1
    }

    // remaining added
    while j < target-entries.len() {
        target-entry = target-entries.at(j)
        changes.push((internal.STATUS-ADDITION, target-entry))
        j += 1
    }

    return changes
}

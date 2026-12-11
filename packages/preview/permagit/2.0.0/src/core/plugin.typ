#import "byte.typ"
#let plug = plugin("wasm_git.wasm")

#let WASM-NONE = bytes(())
#let WASM-TRUE = 1
#let WASM-FALSE = 0

#let decode-zlib(endoded) = plug.decode_zlib(endoded)

#let hex-to-oid(hex) = plug.hex_to_oid(bytes(hex))

#let oid-to-hex(oid) = str(plug.oid_to_hex(oid))

/// returns string value of commit header key or `none` if header not found
#let commit-header(commit-content, key, nth) = {
    let result = plug.commit_header(commit-content, bytes(key), bytes((nth,)))
    if result == WASM-NONE {
        return none
    }
    return str(result)
}

/// returns string commit message
#let commit-message(commit) = str(plug.commit_message(commit))

#let loose-oid-type-check(loose-oid) = plug.loose_oid_type_check(loose-oid)

#let loose-oid-type-check-accept-non-deterministic-prefix(
    loose-oid,
) = plug.loose_oid_type_check_accept_non_deterministic_prefix(loose-oid)

#let loose-oid-oid(loose-oid) = plug.loose_oid_oid(loose-oid)

#let loose-oid-oid-version(loose-oid) = plug.loose_oid_oid_version(loose-oid)

#let loose-oid-oid-size(loose-oid) = plug.loose_oid_oid_size(loose-oid).at(0)

#let loose-oid-is-complete(loose-oid) = {
    let result = plug.loose_oid_is_complete(loose-oid).at(0)
    if result == WASM-FALSE {
        return false
    } else if result == WASM-TRUE {
        return true
    } else {
        panic("corrupt oid complete byte in oid")
    }
}

#let loose-oid-from-complete-oid(
    oid-version,
    oid,
) = plug.loose_oid_from_complete_oid(oid-version, oid)

#let loose-oid-sha1(midx, hash) = plug.loose_oid_sha1(midx, hash)

#let loose-oid-sha1-non-deterministic-prefix(
    midx,
    hex-prefix,
) = plug.loose_oid_sha1_non_deterministic_prefix(midx, hex-prefix)

#let loose-oid-sha256(midx, hash) = plug.loose_oid_sha256(midx, hash)

#let loose-oid-sha256-non-deterministic-prefix(
    midx,
    hex-prefix,
) = plug.loose_oid_sha256_non_deterministic_prefix(midx, hex-prefix)

#let MIDX-LOOKUP-PACK-OID-OFFSET = 0
#let MIDX-LOOKUP-PACK-OFFSET-OFFSET = 1
#let MIDX-LOOKUP-PACK-PACK-ID-OFFSET = 2
#let midx-lookup-pack(midx, oid-size, oid-prefix) = {
    let result = plug.midx_lookup_pack(midx, oid-prefix)
    if result == WASM-NONE {
        return none
    }
    return (
        result.slice(0, oid-size), // oid
        result.slice(oid-size, oid-size + 4), // offset
        str(result.slice(oid-size + 4)), // pack-id
    )
}

#let PACK-STACK-DELTAS-BASE-OBJECT-TYPE-CODE-OFFSET = 0
#let PACK-STACK-DELTAS-BASE-OBJECT-OID-OFFSET = 1
#let PACK-STACK-DELTAS-OFFSETS-OFFSET = 2
#let pack-stack-deltas(packfile, offset, oid-version, oid-size) = {
    let result = plug.pack_stack_deltas(packfile, offset, oid-version)
    return (
        result.at(0),
        result.slice(1, 1 + oid-size),
        result.slice(1 + oid-size),
    )
}

#let pack-unwind-deltas(
    packfile,
    offsets,
    oid-version,
) = plug.pack_unwind_deltas(packfile, offsets, oid-version)

#let pack-unwind-deltas-from-object(
    packfile,
    offsets,
    base-object,
    oid-version,
) = plug.pack_unwind_deltas_from_object(
    packfile,
    offsets,
    base-object,
    oid-version,
)

#let TREE-LOOKUP-OID-OFFSET = 0
#let TREE-LOOKUP-MODE-OFFSET = 1
#let tree-lookup(tree-content, needle, oid-version, oid-size) = {
    let result = plug.tree_lookup(tree-content, bytes(needle), oid-version)
    if result == WASM-NONE {
        return none
    }
    return (result.slice(0, oid-size), result.slice(oid-size))
}

#let diff-blob(blob1-content, blob2-content, algorithm) = str(plug.diff_blob(
    blob1-content,
    blob2-content,
    bytes(algorithm),
))

#let bytes-less-than(a, b) = (
    plug.bytes_less_than(a, b).at(0) == WASM-TRUE
)

#let bytes-greater-than(a, b) = (
    plug.bytes_greater_than(a, b).at(0) == WASM-TRUE
)

#let diff-blob-similarity-score(a, b, is-binary) = (
    plug.diff_blob_similarity_score(
        a,
        b,
        bytes((if is-binary == true { WASM-TRUE } else { WASM-FALSE },)),
    )
)

#let diff-blob-similarity-score-is-rename(score) = (
    plug.diff_blob_similarity_score_is_rename(score) == WASM-TRUE
)

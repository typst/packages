#import "api.typ"
#import "internal.typ"

#let internal-object-from-user-object(user-object) = (
    api.user-oid-oid(user-object.oid),
    internal.object-type-code-from-type(user-object.type),
    user-object.content,
)

/// convert string/array[bytes]/array[string] paths into array[bytes]
#let normalize-path(path) = (
    if type(path) == str {
        return path.split("/").map(component => bytes(component))
    } else if type(path) == array {
        return path.map(component => bytes(component))
    } else {
        panic("path must be a string or an array of bytes")
    }
)

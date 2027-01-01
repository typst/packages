#let find-byte(bytes, needle, start: 0) = {
    let size = bytes.len()
    for i in range(start, size) {
        if bytes.at(i) == needle {
            return i
        }
    }
    return none
}

#let u16-greater-than(a, b) = (
    a.at(0) > b.at(0)
        or (
            a.at(0) == b.at(0) and a.at(1) > b.at(1)
        )
)

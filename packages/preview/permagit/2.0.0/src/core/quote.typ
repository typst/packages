#let path(path) = {
    let raw = path.join(bytes("/"))

    let needs-quote = false

    for b in raw {
        if b < 32 or b == 34 or b == 92 or b >= 127 {
            needs-quote = true
        }
    }

    if not needs-quote {
        return str(raw)
    }

    let result = bytes("\"")

    for b in raw {
        if b == 7 {
            result += bytes("\\a")
        } else if b == 8 {
            result += bytes("\\b")
        } else if b == 9 {
            result += bytes("\\t")
        } else if b == 10 {
            result += bytes("\\n")
        } else if b == 11 {
            result += bytes("\\v")
        } else if b == 12 {
            result += bytes("\\f")
        } else if b == 13 {
            result += bytes("\\r")
        } else if b == 34 {
            result += bytes("\\\"")
        } else if b == 92 {
            result += bytes("\\\\")
        } else if b < 32 or b >= 127 {
            result += (
                bytes("\\")
                    + bytes((
                        calc.div(b, 64) + 48,
                        calc.rem(calc.div(b, 8), 8) + 48,
                        calc.rem(b, 8) + 48,
                    ))
            )
        } else {
            result += bytes((b,))
        }
    }

    result += bytes("\"")

    return str(result)
}

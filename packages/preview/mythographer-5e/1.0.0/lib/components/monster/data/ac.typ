// 14/02/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// Possible `ac` data entries are as follows:
//
// int
// dict:
//    > `ac`: int - required
//    > `from` : array
//        > string
//    > `condition`: string
//    > `braces`: bool
// dict:
//    > `special`: string - required



#let process-ac-entry(body) = {
  // Case 1: (int)
  if type(body) == int {
    return [#body]
  }

  // Case 2: {ac, from?, condition?, braces?}
  if type(body) == dictionary and body.keys().contains("ac") {
    let ac = [#body.ac]

    let from = body.at("from", default: none)
    if from != none {
      ac = [#ac (#if type(from) == array { from.join(", ") } else { from })]
    }

    let condition = body.at("condition", default: none)
    if condition != none {
      ac = [#ac #condition]
    }

    if body.at("braces", default: false) == true {
      ac = [(#ac)]
    }

    return ac
  }

  // Case 3:
  if type(body) == dictionary and body.keys().contains("special") {
    return body.special
  }

  panic("unsupported `ac` entry: " + repr(body))
}

/// The AC value(s): "16 (natural armor)", "12 (15 with mage armor)".
#let process-ac(raw) = {
  if type(raw) == array {
    // a `braces` entry qualifies the one before it: "12 (15 with mage armor)"
    let parts = raw.map(ac => (process-ac-entry(ac), type(ac) == dictionary and ac.at("braces", default: false) == true))
    parts.enumerate().map(((i, (text, braces))) => if i == 0 { text } else if braces { [ #text] } else { [, #text] }).join()
  } else {
    process-ac-entry(raw)
  }
}

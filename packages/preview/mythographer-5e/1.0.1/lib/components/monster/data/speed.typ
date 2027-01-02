// 14/02/2026
// https://github.com/TheGiddyLimit/5etools-utils/blob/master/schema/site/bestiary/bestiary.json
// Possible `speed` data entries are as follows:
//
// dict:
//    > `walk`: _speedVal
//    > `burrow`: _speedVal
//    > `climb`: _speedVal
//    > `fly`: _speedVal
//    > `canHover`: _speedVal
//    > `swim`: _speedVal
//    > dict
//        > `from`: array
//            > _speedMode
//        > `amount`: int
//        > `note`: string
//    > `alternate`: dict
//      > `walk`: array: _speedVal
//      > `burrow`: array: _speedVal
//      > `climb`: array: _speedVal
//      > `fly`: array: _speedVal
//      > `canHover`: array: _speedVal
//      > `swim`: array: _speedVal

// _speedVal
// dict:
//    > number: int - required
//    > condition: string - required
// int


// _speedMode
// enum:string : "walk", "burrow", "climb", "fly", "swim"

#import "../../../external.typ": get, transl
#import "../utils.typ": tl, tls

// // speedVal
// 1. dict:
//      number: int
//      condition: str
// 2. int
// Requires context.
#let process-speed-val(name, speedVal, title: false) = {
  let speed = none
  let condition = none

  if type(speedVal) == int {
    speed = speedVal
  } else if type(speedVal) == dictionary and speedVal.keys().contains("number") {
    speed = speedVal.number
    condition = speedVal.at("condition", default: none)
  } else {
    panic("unsupported speed value for `" + name + "`: " + repr(speedVal))
  }

  let out = [#speed ft.]
  if name != "walk" {
    let mode = tls("stype", stype: name)
    if title and mode != "" { mode = upper(mode.first()) + mode.slice(mode.first().len()) }
    out = [#mode #out]
  }
  if condition != none {
    out = [#out #condition]
  }
  out
}

// dict:
//   <mode>: speedVal
//   canHover: bool          -> not shown (the "(hover)" is in the fly condition)
//   alternate: dict
//     <mode>: array: speedVal -> shown after the mode's main value
#let process-speed(body, title: false) = {
  if not body.keys().contains("speed") { return }
  if body.speed == none { return }

  if type(body.speed) != dictionary {
    panic("Speed must be a dictionary of speed values, got " + str(type(body.speed)))
  }

  let alternate = body.speed.at("alternate", default: (:))
  let parts = ()
  for (name, value) in body.speed {
    if name in ("canHover", "alternate", "choose") { continue }
    parts.push(process-speed-val(name, value, title: title))
    for alt in alternate.at(name, default: ()) {
      parts.push(process-speed-val(name, alt, title: title))
    }
  }
  parts.join(", ")
}


// "speed": {
// 		"walk": 40,
// 		"burrow": 20,
// 		"climb": 30
// 	},
//
// 	"speed": {
// 	"walk": 30,
// 	"fly": {
// 		"number": 30,
// 		"condition": "(hover)"
// 	},
// 	"canHover": true
// },
// "speed": {
// 	"walk": {
// 		"number": 40,
// 		"condition": "(wolf form only)"
// 	},
// 	"burrow": {
// 		"number": 5,
// 		"condition": "(fox form only)"
// 	},
// 	"climb": {
// 		"number": 30,
// 		"condition": "(goat form only)"
// 	},
// 	"fly": {
// 		"number": 60,
// 		"condition": "(owl form only)"
// 	}
// },

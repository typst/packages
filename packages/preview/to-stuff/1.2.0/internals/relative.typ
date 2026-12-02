
#import	"/internals/units.typ"		:   rx-quantity, length, ratio
#import	"/internals/utils.typ"		:   *

#let	rx-units			=  "(pt|mm|cm|in|em|%)"

#let	rx-relative			=   regex( "^(" + rx-quantity + rx-units + ")")
#let	rx-relatives			=   regex( "^(" + rx-quantity + rx-units + ")+$")

#let	relative(
	default				:   auto,
	value,
) = {
	let	types				= (
		std.relative,
		std.ratio,
		std.length,
	)

	if type(value) in types {
		return value + 0pt + 0%
	}

	if type(default) in types {
		default				+=   0pt + 0%
	}

	if type(value) == dictionary and value.len() > 0 {
		let	original			=   repr(value)
		let	keys_this			=   value.keys()
		let	keys_valid			= (
			ratio				:   ratio,
			length				:   length,
		)

		if not keys_this.all(x => x in keys_valid.keys()) {
			return mild-panic(
				default				:   default,
				types				:   types,
				message-unexpected-keys(
					found				:   keys_this,
					valid				:   keys_valid.keys(),
					repr(value),
				),
			)
		}

		for (field, func) in keys_valid {
			if field in value {
				value.insert(field, func(default : none, value.at(field)))

				if none == value.at(field) {
					return mild-panic(
						default				:   default,
						types				:   types,
						str-format("could not convert “{field}” component to {field}: {val}", (
							field				:   field,
							val				:   original,
						)),
					)
				}
			}
		}

		return value.values().sum()
	}


	if type(value) == std.str and rx-relatives in value.trim() {
		let	value				=   value.trim()
		let	parts				= (
			ratio				:   0%,
			length				:   0pt,
		)

		while value.len() > 0 {
			let	match				=   value.match(rx-relative)

			if none == match {
				break
			}

			if match.captures.at(3) == "%" {
				parts.ratio			+=   ratio(default : 0%, match.text)
			} else {
				parts.length			+=   length(default : 0pt, match.text)
			}

			value				=   value.slice(match.end)
		}

		return relative(parts)
	}


	mild-panic(
		default				:   default,
		types				:   types,
		"could not convert to relative: " + repr(value),
	)
}


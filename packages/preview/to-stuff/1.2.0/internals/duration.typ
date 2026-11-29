
#import	"/internals/numbers.typ"	:   int
#import	"/internals/utils.typ"		: (
	mild-panic,
	message-component-out-of-bounds,
	message-unexpected-keys,
	str-format,
)

#let	rx-match			=   regex(`(?x)
^
	(?: (?<weeks>	-?[[:digit:]]+) [[:space:]]* w(?:(?:ee)?ks?)?	(?: ,[[:space:]]* | [[:space:]]+ | $))?
	(?: (?<days>	-?[[:digit:]]+) [[:space:]]* d(?:ays?)?		(?: ,[[:space:]]* | [[:space:]]+ | $))?
	(?: (?<hours>	-?[[:digit:]]+) [[:space:]]* h(?:(?:ou)?rs?)?	(?: ,[[:space:]]* | [[:space:]]+ | $))?
	(?: (?<minutes>	-?[[:digit:]]+) [[:space:]]* m(?:in(?:ute)?s?)?	(?: ,[[:space:]]* | [[:space:]]+ | $))?
	(?: (?<seconds>	-?[[:digit:]]+) [[:space:]]* s(?:ec(?:ond)?s?)?	(?: ,[[:space:]]* | [[:space:]]+ | $))?
$
`.text)


#let	duration(
	default				:   auto,
	value,
) = {
	let	types				= (
		std.duration,
	)

	if type(value) in types {
		return value
	}


	let	parts				= (
		weeks				:   none,
		days				:   none,
		hours				:   none,
		minutes				:   none,
		seconds				:   none,
	)


	let	panic-message			=  "could not convert to duration: " + repr(value)

	if type(value) == dictionary and value.len() > 0 {
		let	original			=   repr(value)
		let	keys_this			=   value.keys()
		let	keys_valid			=   parts.keys()

		if not keys_this.all(x => x in keys_valid) {
			return mild-panic(
				default				:   default,
				types				:   types,
				message-unexpected-keys(
					found				:   keys_this,
					valid				:   keys_valid,
					repr(value),
				),
			)
		}

		for field in keys_valid {
			if field not in value {
				let	_				=   parts.remove(field)
				continue
			}

			parts.insert(field, int(default : none, value.at(field)))

			if none == parts.at(field) {
				return mild-panic(
					default				:   default,
					types				:   types,
					str-format("could not convert “{field}” component to integer: {val}", (
						field				:   field,
						val				:   original,
					)),
				)
			}
		}

		return std.duration(..parts)
	}


	if type(value) == str {
		let	value				=   value.trim()

		if rx-match not in value {
			return mild-panic(
				default				:   default,
				types				:   types,
				panic-message,
			)
		}

		let	captures			=   value.match(rx-match).captures

		// Typst sadly doesn’t preserve capturing group names
		for (x, component) in parts.keys().enumerate() {
			if none == captures.at(x) {
				parts.remove(component)
			} else {
				parts.at(component)		=   int(captures.at(x))
			}
		}

		if parts.len() > 0 {
			return std.duration(..parts)
		}
	}


	mild-panic(
		default				:   default,
		types				:   types,
		panic-message,
	)
}


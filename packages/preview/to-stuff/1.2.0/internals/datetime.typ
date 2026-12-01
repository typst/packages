
#import	"/internals/numbers.typ"	:   int
#import	"/internals/utils.typ"		: (
	mild-panic,
	message-component-out-of-bounds,
	message-unexpected-keys,
	str-format,
)

#let	rx-date				=  "-?[[:digit:]]{4}\-[[:digit:]]{2}\-[[:digit:]]{2}"
#let	rx-time				=  "[[:digit:]]{2}:[[:digit:]]{2}:[[:digit:]]{2}"
#let	rx-zone				=  "[+-][[:digit:]]{2}:[[:digit:]]{2}"

#let	rx-partdate			=   regex(rx-date)
#let	rx-parttime			=   regex(rx-time)
#let	rx-timezone			=   regex(rx-time + "[+-][[:digit:]]{2}:[[:digit:]]{2}")
#let	rx-matchdate			=   regex("^" + rx-date + "$")
#let	rx-matchtime			=   regex("^" + rx-time + "(Z|" + rx-zone + ")?$")
#let	rx-matchboth			=   regex("^" + rx-date + "(T| )" + rx-time + "(Z|" + rx-zone + ")?$")


#let	month-days(year, month)		= (
	// Typst’s `datetime` type only handles Gregorian dates
	none, 31,
	if calc.rem(year, 100) == 0 and calc.rem(year, 400) == 0 {
		29
	} else if calc.rem(year, 100) != 0 and calc.rem(year, 4) == 0 {
		29
	} else {
		28
	},
	31, 30, 31, 30, 31, 31, 30, 31, 30, 31,
).at(month)


#let	datetime(
	default				:   auto,
	value,
) = {
	let	types				= (
		std.datetime,
	)

	if type(value) in types {
		return value
	}


	let	parts				= (
		year				:   none,
		month				:   none,
		day				:   none,
		hour				:   none,
		minute				:   none,
		second				:   none,
	)

	let	bounds				= (
		year				: (min : -9999, max : 9999),
		month				: (min :     1, max :   12),
		day				: (min :     1, max :   31),
		hour				: (min :     0, max :   23),
		minute				: (min :     0, max :   59),
		second				: (min :     0, max :   59),
		timezone			: (min :     1, max :   -1),
	)

	let	needed				= (
		time				: ("hour", "minute", "second"),
		date				: ("year", "month",  "day"),
	)


	let	panic-message			=  "could not convert to datetime: " + repr(value)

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

		// Verify complete date and/or time structures.
		for (group, need) in needed {
			let	missing				=   need.filter(x => x not in keys_this)

			if missing.len() > 0 and missing.len() != need.len() {
				return mild-panic(
					default				:   default,
					types				:   types,
					panic-message + str-format("; {group} missing “{components}” component/s", (
						group				:   group,
						components			:   missing.join(
							last				:  "”, and “",
							"”, “",
						)
					))
				)
			}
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


			let	(min, max)			=   bounds.at(field)

			if field == "day" and "month" in parts and "year" in parts {
				max				=   month-days(parts.year, parts.month)
			}

			if min > parts.at(field) or parts.at(field) > max {
				return mild-panic(
					default				:   default,
					types				:   types,
					message-component-out-of-bounds(field, min, max),
				)
			}
		}

		return std.datetime(..parts)
	}


	if type(value) == str {
		let	value				=   value.trim()

		if rx-matchdate not in value and rx-matchtime not in value and rx-matchboth not in value {
			return mild-panic(
				default				:   default,
				types				:   types,
				panic-message,
			)
		}

		if rx-timezone in value {
			return mild-panic(
				default				:   default,
				types				:   types,
				str-format("timezone component is not supported: {val}", (
					val				:   repr(value),
				)),
			)
		}


		if rx-partdate not in value {
			value				=  "T" + value

			let	_				=   parts.remove("year")
			let	_				=   parts.remove("month")
			let	_				=   parts.remove("day")
		}

		if rx-parttime not in value {
			value				=   value + "T"

			let	_				=   parts.remove("hour")
			let	_				=   parts.remove("minute")
			let	_				=   parts.remove("second")
		}


		let	(date, time)			=   value.replace(" ", "T").replace("Z", "").split("T")

		if date != "" {
			let	(y, m, d)			=   date.trim("-").split("-").map(int)

			if date.at(0) == "-" {
				y				=  -y
			}

			parts.year			=   y
			parts.month			=   m
			parts.day			=   d
		}

		if time != "" {
			let	(h, m, s)			=   time.split(":").map(int)

			parts.hour			=   h
			parts.minute			=   m
			parts.second			=   s
		}


		for (part, (min, max)) in bounds {
			if part not in parts {
				continue;
			}

			if part == "day" {
				max				=   month-days(parts.year, parts.month)
			}

			if min > parts.at(part) or parts.at(part) > max {
				return mild-panic(
					default				:   default,
					types				:   types,
					message-component-out-of-bounds(part, min, max),
				)
			}
		}

		return std.datetime(..parts)
	}


	mild-panic(
		default				:   default,
		types				:   types,
		panic-message,
	)
}


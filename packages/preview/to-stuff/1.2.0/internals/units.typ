
#import	"/internals/utils.typ"		:   mild-panic, neg

#let	rx-quantity			=  `(?x)
(?:
	([-+[[:space:]]]*)
	(
		[[:digit:]]*
		\.?
		[[:digit:]]+
		(?:
			e[+-]?
			[[:digit:]]+
		)?
	)
)
`.text

#let	units(
	units				: (:),
	pattern				:  "",
	default				:   auto,
	types				: ( ),
	value,
) = {
	if type(value) in types {
		return value
	}

	if type(value) == std.str {
		let	value				=   value.trim()

		if pattern in value {
			let	(signs, num, unit)		=   value.matches(pattern).first().captures

			return std.float(num) * units.at(unit) * neg(signs)
		}
	}


	mild-panic(
		default				:   default,
		types				:   types,
		"could not convert to " + repr(types.first()) + ": " + repr(value),
	)
}


#let	length(
	default				:   auto,
	value,
) = units(
	units				: (
		"pt"				:   1pt,
		"mm"				:   1mm,
		"cm"				:   1cm,
		"in"				:   1in,
		"em"				:   1em,
	),
	pattern				:   regex("^" + rx-quantity + "(pt|mm|cm|in|em)$"),
	default				:   default,
	types				:  (std.length,),
	value,
)


#let	fraction(
	default				:   auto,
	value,
) = units(
	units				: (
		"fr"				:   1fr,
	),
	pattern				:   regex("^" + rx-quantity + "(fr)$"),
	default				:   default,
	types				:  (std.fraction,),
	value,
)


#let	ratio(
	default				:   auto,
	value,
) = units(
	units				: (
		"%"				:   1%,
	),
	pattern				:   regex("^" + rx-quantity + "(%)$"),
	default				:   default,
	types				:  (std.ratio,),
	value,
)


#let	angle(
	default				:   auto,
	value,
) = units(
	units				: (
		"deg"				:   1deg,
		"rad"				:   1rad,
	),
	pattern				:   regex("^" + rx-quantity + "(deg|rad)$"),
	default				:   default,
	types				:  (std.angle,),
	value,
)



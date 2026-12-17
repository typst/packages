
#import	"/internals/numbers.typ"	:   int, number
#import	"/internals/units.typ"		:   angle, ratio
#import	"/internals/utils.typ"		:   *

#let	constants			=   list-predefined(std.color)
#let	constructors			= (
	rgb				: (
		constructor			:  std.color.rgb,
		args				: (
			red				: (optional: false,	types: (ratio, int)),
			green				: (optional: false,	types: (ratio, int)),
			blue				: (optional: false,	types: (ratio, int)),
			alpha				: (optional: true,	types: (ratio, int)),
		),
	),
	linear-rgb			: (
		constructor			:  std.color.linear-rgb,
		args				: (
			red				: (optional: false,	types: (ratio, int)),
			green				: (optional: false,	types: (ratio, int)),
			blue				: (optional: false,	types: (ratio, int)),
			alpha				: (optional: true,	types: (ratio, int)),
		),
	),
	luma				: (
		constructor			:  std.color.luma,
		args				: (
			lightness			: (optional: false,	types: (ratio, int)),
			alpha				: (optional: true,	types: (ratio,)),
		),
	),
	cmyk				: (
		constructor			:  std.color.cmyk,
		args				: (
			cyan				: (optional: false,	types: (ratio,)),
			magenta				: (optional: false,	types: (ratio,)),
			yellow				: (optional: false,	types: (ratio,)),
			black				: (optional: false,	types: (ratio,)),
		),
	),
	hsl				: (
		constructor			:  std.color.hsl,
		args				: (
			hue				: (optional: false,	types: (angle,)),
			saturation			: (optional: false,	types: (ratio, int)),
			lightness			: (optional: false,	types: (ratio, int)),
			alpha				: (optional: true,	types: (ratio, int)),
		),
	),
	hsv				: (
		constructor			:  std.color.hsv,
		args				: (
			hue				: (optional: false,	types: (angle,)),
			saturation			: (optional: false,	types: (ratio, int)),
			value				: (optional: false,	types: (ratio, int)),
			alpha				: (optional: true,	types: (ratio, int)),
		),
	),
	oklab				: (
		constructor			:  std.color.oklab,
		args				: (
			lightness			: (optional: false,	types: (ratio,)),
			A				: (optional: false,	types: (ratio, number),	clamp: false),
			B				: (optional: false,	types: (ratio, number),	clamp: false),
			alpha				: (optional: true,	types: (ratio,)),
		),
	),
	oklch				: (
		constructor			:  std.color.oklch,
		args				: (
			lightness			: (optional: false,	types: (ratio,)),
			chroma				: (optional: false,	types: (ratio, number), clamp: false),
			hue				: (optional: false,	types: (angle,)),
			alpha				: (optional: true,	types: (ratio,)),
		),
	),
)

#let	bounds				= (
	int 				: (
		min				:   0,
		max				:   255,
	),
	ratio				: (
		min				:   0%,
		max				:   100%,
	),
)

#let	rx-hex				=   regex("^#?([[:xdigit:]]{3,4}|[[:xdigit:]]{6}|[[:xdigit:]]{8})$")
#let	rx-funcs			=   regex( "^(" + constructors.keys().join("|") + ")\(([^)]*)\)$")


#let	color(
	default				:   auto,
	value,
) = {
	let	types				= (
		std.color,
	)

	if type(value) in types {
		return value
	}


	let	panic-message			=  "could not convert to color: " + repr(value)

	if type(value) != std.str {
		return mild-panic(
			default				:   default,
			types				:   types,
			panic-message,
		)
	}


	let	value				=   value.trim()

	if value in constants {
		return constants.at(value)
	}

	if rx-hex in value {
		return std.color.rgb(value)
	}

	if rx-funcs in value {
		let	(func, args)			=   value.match(rx-funcs).captures

		if func not in constructors {
			return mild-panic(
				default				:   default,
				types				:   types,
				panic-message,
			)
		}

		let	allowed				=   constructors.at(func).args.pairs()
		let	required			=   allowed.filter(x => not x.last().optional)
		let	args				=   args
			.split(",")
			.map(str.trim)
			.filter(x => "" != x)
			.enumerate()
			.map(((offset, arg)) => {
				if offset >= allowed.len() {
					return ("panic", "unexpected argument " + repr(arg))
				}

				let	(name, rules)			=   allowed.at(offset)

				for	parse in rules.types {
					let	parsed				=   parse(
						default				:   none,
						arg,
					)

					if none == parsed {
						continue;
					}


					let	clamp				=   rules.at(
						default				:   true,
						"clamp",
					)
					let	bounds				=   bounds.at(
						default				:   none,
						repr(parse),
					)

					if clamp and none != bounds and (bounds.min > parsed or parsed > bounds.max) {
						return ("panic", message-component-out-of-bounds(name, bounds.min, bounds.max))
					}

					return (name, parsed)
				}

				return ("panic", message-component-bad-type(name, rules.types))
			})
			.to-dict()

		if "panic" in args {
			return mild-panic(
				default				:   default,
				types				:   types,
				panic-message + "; " + args.panic,
			)
		}

		if args.len() < required.len() {
			return mild-panic(
				default				:   default,
				types				:   types,
				panic-message + "; missing " + required.at(args.len()).first() + " component",
			)
		}

		return	constructors.at(func).at("constructor")(..args.values())
	}


	mild-panic(
		default				:   default,
		types				:   types,
		panic-message,
	)
}


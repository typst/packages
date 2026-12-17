
#import	"/internals/numbers.typ"	as  n
#import	"/internals/units.typ"		as  u
#import	"/internals/alignment.typ"	as  a
#import	"/internals/bool.typ"		as  b
#import	"/internals/color.typ"		as  c
#import	"/internals/datetime.typ"	as  t
#import	"/internals/direction.typ"	as  d
#import	"/internals/duration.typ"	as  i
#import	"/internals/relative.typ"	as  r
#import	"/internals/stroke.typ"		as  s
#import	"/internals/version.typ"	as  v
#import	"/internals/utils.typ"		:   debug-value, str-format

#let	debug-types(
	types,
	also				:   none,
) = {
	let	list				=   types.map(x => "std." + x).sorted() + (also,)

	list.filter(x => none != x).join(
		last				:  ", or ",
		", ",
	)
}


#let	to-stuff(
	recursive			:   false,
	arguments-collapse		:   false,
	numbers-as			:   auto,
	none-from			: ( ),
	funcs-string			: ( ),
	funcs-dictionary		: ( ),
	value,
) = {
	let	defaults			= (
		default				:   none,
	)

	let	args				= (
		recursive			:   recursive,
		arguments-collapse		:   arguments-collapse,
		numbers-as			:   numbers-as,
		none-from			:   none-from,
		funcs-string			:   funcs-string,
		funcs-dictionary		:   funcs-dictionary,
	)


	if type(value) == arguments and recursive {
		if arguments-collapse {
			if 0 == value.named().len() {
				return to-stuff(..args, value.pos())
			}

			// Process value.named() as a unit in case the dictionary as a whole
			// is a valid conversion target, e.g. stroke or relative.
			if 0 == value.pos().len() {
				return to-stuff(..args, value.named())
			}
		}


		// Processing value.named() as a collection of values to avoid mistaking it for
		// a valid dictionary conversion target when we have not enabled argument-collapsing.
		let	to-named			= (:)

		for (k, v) in value.named() {
			to-named.insert(k, to-stuff(..args, v))
		}

		return arguments(
			..to-stuff(..args, value.pos()),
			..to-named,
		)
	}


	if type(value) == array {
		// Prioritise recursing into arrays over assuming they’re versions
		if recursive {
			return value.map(to-stuff.with(..args))
		}

		let	native				=   v.version(..defaults, value)
		if none != native {
			return native
		}
	}


	if type(value) == dictionary {
		// Prioritise assuming dictionaries are type structures over recursing into them
		for func in funcs-dictionary.values() {
			let	native				=   func(..defaults, value)
			if none != native {
				return native
			}
		}

		if recursive {
			return value.keys().zip(to-stuff(..args, value.values())).to-dict()
		}
	}


	if type(value) == std.str {
		let	trimmed				=   value.trim()

		if trimmed == "auto" {
			return auto
		}

		if lower(trimmed) in none-from.map(lower) {
			return none
		}
	}


	for func in funcs-string.values() {
		let	native				=   func(..defaults, value)
		if none != native {
			return native
		}
	}


	value
}


#let	stuff(
	recursive			:   false,
	arguments-collapse		:   false,
	numbers-as			:   auto,
	none-from			: ( ),
	skip-strings			: ( ),
	skip-dictionaries		: ( ),
	value,
) = {
	assert.eq(
		message				:   str-format("to-stuff: “recursive” argument expected boolean, found {value}", (
			value				:   debug-value(recursive),
		)),
		type(recursive),
		std.bool,
	)

	assert.eq(
		message				:   str-format("to-stuff: “arguments-collapse” argument expected boolean, found {value}", (
			value				:   debug-value(arguments-collapse),
		)),
		type(arguments-collapse),
		std.bool,
	)

	let	types-number			= (
		int				:   n.int,
		float				:   n.float,
		decimal				:   n.decimal,
		version				:   v.version,
	)

	assert(
		message				:   str-format("to-stuff: “numbers-as” argument expected {types}, found {value}", (
			value				:   debug-value(numbers-as),
			types				:   debug-types(types-number.keys(),
				also				:  "auto",
			),
		)),
		auto == numbers-as or repr(numbers-as) in types-number,
	)

	assert(
		message				:   str-format("to-stuff: “none-from” argument expected string or array of strings, found {value}", (
			value				:   debug-value(none-from),
		)),
		type(none-from) == array or type(none-from) == std.str,
	)

	let	none-from			= ( none-from, ).flatten()
	for test in none-from {
		assert.eq(
			message				:  str-format("to-stuff: “none-from” values expected strings, found {val}", (
				val				:   debug-value(test),
			)),
			type(test),
			std.str,
		)
	}

	let	funcs-dictionary		= (
		alignment			:   a.alignment,
		relative			:   r.relative,
		datetime			:   t.datetime,
		duration			:   i.duration,
		stroke				:   s.stroke,
	)

	assert(
		message				:   str-format("to-stuff: “skip-dictionaries” argument expected type or array of types, found {value}", (
			value				:   debug-value(skip-dictionaries),
		)),
		type(skip-dictionaries) == array or type(skip-dictionaries) == std.type,
	)

	let	types				=   debug-types(funcs-dictionary.keys())
	for test in (skip-dictionaries,).flatten() {
		assert(
			message				:   str-format("to-stuff: “skip-dictionaries” values expected {types}, found {value}", (
				types				:   types,
				value				:   debug-value(test),
			)),
			repr(test) in funcs-dictionary,
		)

		let	_				=   funcs-dictionary.remove(repr(test))
	}


	let	funcs-string			= (
		bool				:   b.bool,
		alignment			:   a.alignment,
		direction			:   d.direction,
		number				:   types-number.at(
			default				:   n.number,
			repr(numbers-as),
		),
		version				:   v.version,
		angle				:   u.angle,
		fraction			:   u.fraction,
		length				:   u.length,
		ratio				:   u.ratio,
		relative			:   r.relative,
		datetime			:   t.datetime,
		duration			:   i.duration,
		color				:   c.color,
		stroke				:   s.stroke,
	)

	assert(
		message				:   str-format("to-stuff: “skip-strings” argument expected type or array of types, found {value}", (
			value				:   debug-value(skip-strings),
		)),
		type(skip-strings) == array or type(skip-strings) == std.type,
	)

	let	types				=   debug-types(funcs-string.keys().filter(x => x != "number"))
	for test in (skip-strings,).flatten() {
		assert(
			message				:   str-format("to-stuff: “skip-strings” values expected {types}, found {value}", (
				types				:   types,
				value				:   debug-value(test),
			)),
			repr(test) in funcs-string,
		)

		let	_				=   funcs-string.remove(repr(test))
	}


	to-stuff(
		recursive			:   recursive,
		arguments-collapse		:   arguments-collapse,
		numbers-as			:   numbers-as,
		none-from			:   none-from,

		// We could pass these through `.values()` here and save a few microseconds on
		// deeper recursive operations, but at the cost of losing microseconds to
		// large quantities of non-recursive operations. Balancing acts, and so on…
		funcs-string			:   funcs-string,
		funcs-dictionary		:   funcs-dictionary,

		value,
	)
}


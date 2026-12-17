
#let	neg(signs)			=   signs.split("").filter(x => x == "-").map(x => -1).product(default : 1)

#let	list-predefined(type)		=   dictionary(std).pairs().filter(
						x => std.type(x.last()) == type
					).to-dict()

#let	str-format(string, args)	= {
	for (find, replace) in args.pairs() {
		string				=   string.replace("{" + find + "}", replace)
	}

	string
}

#let	type-unabbreviate(value)	= {
	let	type-str			=   type(value)

	if type-str == std.type {
		type-str			=   repr(value)
	} else {
		type-str			=   repr(type-str)
	}

	(
		bool				:  "boolean",
		int				:  "integer",
		str				:  "string",
	).at(
		default				:   type-str,
		type-str,
	)
}

#let	debug-value(value)		= {
	if value in (none, auto, true, false) or type(value) in (array, dictionary) {
		return repr(value)
	}

	str-format("{type} {value}", (
		value				:   repr(value),
		type				:   if type(value) == std.type {
			"type name"
		} else {
			type-unabbreviate(value)
		},
	))
}

#let	message-component-out-of-bounds(
	name,
	min,
	max,
) = str-format("{name} component must be between {min} and {max}", (
	name				:   name,
	min				:   repr(min),
	max				:   repr(max),
))

#let	message-component-bad-type(
	name,
	types,
) = str-format("{name} component expected {types}", (
	name				:   name,
	types				:   types.map(repr).join(
		last				:  ", or ",
		", ",
	).replace("number", "float"),
))

#let	message-unexpected-keys(
	found				: ( ),
	valid				: ( ),
	value,
) = str-format("unexpected key/s “{found}”; valid keys are “{valid}” in {value}", (
	found				:   found.filter(x => x not in valid).join(
		last				:  "”, and “",
		"”, “",
	),
	valid				:   valid.join(
		last				:  "”, and “",
		"”, “",
	),
	value				:   value,
))

#let	mild-panic(
	default				:   auto,
	types				: ( ),
	message,
) = {
	if auto == default {
		panic(message)
	}

	assert(
		message				:   str-format("to-stuff: “default” argument expected {types}, or none, found {value}", (
			types				:   types.map(type-unabbreviate).join(", "),
			value				:   debug-value(default),
		)),
		none == default or type(default) in types,
	)

	default
}


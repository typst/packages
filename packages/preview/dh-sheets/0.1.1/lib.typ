// Based on Examify by tarunjana, MIT License
// Source: https://github.com/tarunjana/examify
// Typst Universe: https://typst.app/universe/package/examify

// ---------------- INTERNAL CONSTANTS -------------------
#let PAGE-MARGINS = 0.7in

// ---------------- BASIC FUNCTION DEF -------------------
#let hline(..width) = {
	let width-int = 1fr
	if width.len() > 0 {
		if type(width.at(0)) != length and type(width.at(0)) != fraction {
			panic("#hline() must be passed an argument of type length or fraction")
		}
		width-int = width.at(0)
	}
	if width.len() > 1 {
		panic("#hline() only takes one argument")
	}
	box(width: width-int, height: auto, stroke: (bottom: black + 0.5pt))
}

// ---------------- VARIABLE DEFS -------------------
#let total-points = counter("total-points")
#let current-page-points = counter("current-page-points")
#let qnumber = state("qnumberlist", (counter("qnumber1"),))

#let headercount = state("headercount", counter("headercount"))
#let subheadercount = state("subheadercount", counter("subheadercount"))

#let page-point-counts = state("page-point-counts", (counter( "page-count" ),))
#let header-point-counts = state("header-point-counts", (counter( "header-count" ),))

#let last-header-added = state("last-header-added", "")

#let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
#let lalphabet = "abcdefghijklmnopqrstuvwxyz"

#let should-show-solutions = state("should-show-solutions", false)

#let should-indent-subparts = state("should-indent-subparts", true)

// Use the -int suffix to differentiate from the arguments passed in by the user
#let question-formats-int = state("question-formats-int", ("1", "a", "(i)"))

#let problem-prefix-int = state("problem-prefix-int", "")

#let mcq-always-multiline-int = state("mcq-always-multiline", false)

#let mcq-always-multiline() = context {
	mcq-always-multiline-int.update(true)
}

#let two-columns-int = state("two-columns-int", false)
//   ^ stored using state so that the constructor can edit it and it will be universally readable

#let show-solutions() = {
	context {should-show-solutions.update(true)}
}

#let no-subpart-indents() = {
	context {should-indent-subparts.update(false)}
}

#let A = 1
#let B = 2
#let C = 3
#let D = 4
#let E = 5
#let F = 6
#let G = 7
#let H = 8
#let I = 9
#let J = 10
#let K = 11
#let L = 12
#let M = 13
#let N = 14
#let O = 15
#let P = 16
#let Q = 17
#let R = 18
#let S = 19

#let HEADERS = "UPPER-LEFT-USE-HEADERS"

#let dh-sheets(
	paper-size: "us-letter",
	fonts: none,
	language: "EN",
	exam-name: none,
	header-text-size: 25pt,
	page-bottom-label: none,
	exam-subtitle: none,
	date: none,
	good-luck: none,
	end-of-exam: none,
	upper-left-label: none,
	show-total-points: true,
	show-per-page-points: true,
	per-page-point-label: [Scorers only],
	question-formats: ("1", "a", "(i)"),
	problem-prefix: "",
	page-count-label: "Pg. 1 of 1",
	instructions: none,
	student-fields: none,
	two-columns: false,
	separate-first-page: true,
	show-bottom-line: true,
	content,
) = {
	// ------------------- VARIABLE SETUP -----------------------
	two-columns-int.update(t => two-columns)

	// Automatically show bottom line only if unset and there is something specified to be there
	if show-bottom-line == none {
		show-bottom-line = page-bottom-label != none or date != none or page-count-label != ""
	}

	if date == none {
		date = []
	}

	// ------------------- DOCUMENT SETUP -----------------------
	set document(
		title: [#exam-name - #exam-subtitle],
		date: auto,
	)

	set page(
		paper: paper-size,
		
		
		
		footer: {
			context {
				let tt = here().position().page
				page-point-counts.update(old => (old, (counter( "page-count" + str(tt) ))).flatten())
			}

			
			
			context {
				let date-width = calc.max(70pt, measure(date).width)
				[
					#if show-bottom-line { hline() }
					// Name, Contact Details & Page Number at footer
					#if counter(page).get().first() == 1 and separate-first-page [
						#if page-bottom-label != none { 
							align(center)[
								#grid(columns: 3, [#v(-0.07em)#sym.diamond.filled],
									[#h(0.3em)#page-bottom-label#h(0.3em)],
									[#v(-0.07em)#sym.diamond.filled])
							]
						}
					] else [
						#grid(
							columns: (date-width, 1fr, date-width),
							align: (left, center, right),
							date,
							if page-bottom-label != none {
								grid(columns: 3, [#v(-0.07em)#sym.diamond.filled],
								[#h(0.3em)#page-bottom-label#h(0.3em)], [#v(-0.07em)#sym.diamond.filled])
							},
							if page-count-label != "" and page-count-label != none {
								counter(page).display(
									page-count-label,
									both: true,
								)
							},
						)
					]
				]
			}
		},
		
		
		
		header: [
			#context if counter(page).get().at(0) > 1 [
				#grid(columns: (20em, 1fr, 20em), align: (left, center, right),
				if upper-left-label == HEADERS { [*#context last-header-added.get()*] } else { [#upper-left-label #v(1.3em)] },
				[],
				[
					#if show-per-page-points {
						let point-count = page-point-counts.get().at(here().position().page -1).final().first()
						if point-count > 0 {
							grid(
								columns: (10em),
								stroke: 0.5pt,
								inset: 0.3em,
								align: center,
								per-page-point-label,
								[#v(0.5em)Points: #h(3em)/ #point-count #v(0.5em)]
							)
						}
					}
				])
			] else if show-per-page-points [
				#align(right)[
					#grid(
						columns: (13em),
						stroke: 0.5pt,
						inset: 0.5em,
						align: center,
						per-page-point-label,
						[#v(0.5em)Total points: #h(3em) / #total-points.final().at(0)#v(0.5em)]
					)
				]
			]
		],
		margin: (
			top: if not separate-first-page and not show-per-page-points { 1.5cm } else { 3.5cm },
			left: PAGE-MARGINS,
			right: PAGE-MARGINS,
			bottom: PAGE-MARGINS + 0.3in,
		)
	)
	
	set text(
		font: if fonts != none { fonts } else { "libertinus serif" },
		size: 12pt,
		lang: language,
	)

	if type(question-formats) == str {
		question-formats-int.update(e => (question-formats, e.slice(1, e.len())).flatten())
	} else if type(question-formats) != array {
		panic("`question-formats` must be an array")
	} else {
		question-formats-int.update(e => question-formats)
	}

	if type(problem-prefix) != str {
		panic("`problem-prefix` must be a string")
	}
	problem-prefix-int.update(e => problem-prefix)

	let prefix-align = if separate-first-page { horizon } else { left }

	align(prefix-align)[

		// Numbered list style
		#set enum(numbering: "1.i)")

		// Paragraph settings
		#set par(justify: true)

		// Exam name
		#if exam-name != none {
			align(center)[#text(weight: "extrabold", size: header-text-size, [#sym.chevron.l.double #exam-name #sym.chevron.r.double])]
		}

		// Exam name
		#if exam-subtitle != none {
			grid(
				columns: 1fr,
				align: (center),
				text(weight: "bold", size: header-text-size, exam-subtitle),
			)
			v(1.5em)
			if separate-first-page {
				v(1.5em)
			}
		}
		#context if should-show-solutions.final() {
			grid(
				columns: 1fr,
				align: (center),
				text(weight: "bold", size: 24pt, [SOLUTIONS]),
			)
			v(1em)
		}

		#if date != none {
			align(center)[
				#text(weight: "bold", size: header-text-size * 0.6, context [#date])
			]
		}
		#if show-total-points {
			align(center)[
				#text(weight: "bold", size: header-text-size * 0.75, context [#total-points.final().at(0) points total])
			]
		}
		
		#context if not should-show-solutions.get() and student-fields != none {
			v(1em)
			student-fields
			v(1em)
		}

		#context if instructions != none and not should-show-solutions.get() {
			hline()
			
			v(-4.5em)
			box(inset: 5em, instructions)
			
			v(-4.5em)
			hline()
		}
		
		#context if good-luck != none and not should-show-solutions.get() {
			v(3em)
			align(center)[#good-luck]
		}
	]

	if separate-first-page {
		pagebreak()
	}

	// Main content
	if two-columns {
		columns(2, gutter: 0.5cm)[#content]
	} else {
		content
	}

	context if not should-show-solutions.get() {
		v(3em, weak: false)
		align(center)[#end-of-exam]
	}
}



// Preset for simple assignments
// Only defaults changed; no decrease in functionality
#let dh-assignment(
	paper-size: "us-letter",
	fonts: none,
	language: "EN",
	exam-name: "Assignment Name",
	header-text-size: 20pt,
	page-bottom-label: none,
	exam-subtitle: none,
	date: none,
	good-luck: none,
	end-of-exam: none,
	upper-left-label: none,
	show-total-points: true,
	show-per-page-points: false,
	per-page-point-label: "",
	question-formats: ("1", "a", "(i)"),
	problem-prefix: "",
	page-count-label: "",
	instructions: none,
	student-fields: [*Name* #hline()],
	two-columns: false,
	separate-first-page: false,
	show-bottom-line: none,
	content,
) = {
	dh-sheets(
		paper-size: paper-size,
		fonts: fonts,
		language: language,
		exam-name: exam-name,
		header-text-size: header-text-size,
		page-bottom-label: page-bottom-label,
		exam-subtitle: exam-subtitle,
		date: date,
		good-luck: good-luck,
		end-of-exam: end-of-exam,
		upper-left-label: upper-left-label,
		show-total-points: show-total-points,
		show-per-page-points: show-per-page-points,
		per-page-point-label: per-page-point-label,
		question-formats: question-formats,
		problem-prefix: problem-prefix,
		page-count-label: page-count-label,
		instructions: instructions,
		student-fields: student-fields,
		two-columns: two-columns,
		separate-first-page: separate-first-page,
		show-bottom-line: show-bottom-line,
		content,
	)
}

#let dh-exam(
	paper-size: "us-letter",
	fonts: none,
	language: "EN",
	exam-name: "",
	header-text-size: 25pt,
	page-bottom-label: none,
	exam-subtitle: "",
	date: [],
	good-luck: [Best of luck!#v(3em)],
	end-of-exam: [End of exam.],
	upper-left-label: [],
	show-total-points: true,
	show-per-page-points: true,
	per-page-point-label: [Scorers only],
	question-formats: ("1", "a", "(i)"),
	problem-prefix: "",
	page-count-label: "Pg. 1 of 1",
	instructions: none,
	student-fields: [],
	two-columns: false,
	separate-first-page: true,
	show-bottom-line: true,
	content,
) = {
	// Automatically show bottom line only if unset and there is something specified to be there
	if show-bottom-line == none {
		show-bottom-line = page-bottom-label != none or date != none or page-count-label != ""
	}

	dh-sheets(
		paper-size: paper-size,
		fonts: fonts,
		language: language,
		exam-name: exam-name,
		header-text-size: header-text-size,
		page-bottom-label: page-bottom-label,
		exam-subtitle: exam-subtitle,
		date: date,
		good-luck: good-luck,
		end-of-exam: end-of-exam,
		upper-left-label: upper-left-label,
		show-total-points: show-total-points,
		show-per-page-points: show-per-page-points,
		per-page-point-label: per-page-point-label,
		question-formats: question-formats,
		problem-prefix: problem-prefix,
		page-count-label: page-count-label,
		instructions: instructions,
		student-fields: student-fields,
		two-columns: two-columns,
		separate-first-page: separate-first-page,
		show-bottom-line: show-bottom-line,
		content,
	)
}

// -------------------------------- FUNCTION DEFS -----------------------------------

// Count and log points to the appropriate counters, without affecting page content.
#let points(pts) = {
	if type(pts) == int {
		total-points.update(p => p + pts)
		
		context page-point-counts.get().last().update(p => p + pts)
		context header-point-counts.get().last().update(p => p + pts)
	}
}

// Internal function to display the question number trunk, for example "2(a)."
#let addqnumber(pts) = {
	// context if not is-sub-question or (is-sub-question and subqnumber.get().at(0) == 1) {
	// 	context qnumber.update(t => t+1)
	// }

	context {
		problem-prefix-int.get()
	}
	context qnumber.get().last().step()

	context if not two-columns-int.get() and should-indent-subparts.get() {
		for _i in range(qnumber.get().len()-1) {
			h(1em)
		}
	}
	
	context for i in range(qnumber.get().len()) {
		let qpart = qnumber.get().at(i)

		if i >= question-formats-int.get().len() and not question-formats-int.get().at(calc.rem(i, question-formats-int.get().len())).contains("(") { [(] }

		[#qpart.display(question-formats-int.get().at(calc.rem(i, question-formats-int.get().len())))]

		if i >= question-formats-int.get().len() and not question-formats-int.get().at(calc.rem(i, question-formats-int.get().len())).contains("(") { [)] }
	}

	points(pts)

	if type(pts) == int {
		if pts > 0 {[. (#pts pts)]}
	} else if type(pts) == str or type(pts) == content {
		[. (#pts)]
	} else {
		panic("Invalid type for pts: " + type(pts))
	}
}

#let parts(..parts-arg) = {
	if parts-arg.len() == 0 {
		panic("Must pass an argument in")
	}
	if parts-arg.len() > 2 {
		panic("Cannot pass more than two arguments")
	}
	let parts = parts-arg.at(parts-arg.len()-1)
	context if parts-arg.len() > 1 and type(parts-arg.at(0)) == bool and not parts-arg.at(0) {
		context qnumber.get().last().step()
	}

	context {
		qnumber.update(l => (l, counter( "qnumber" + str(l.len()+1) )).flatten())
		
		[#parts]
		
		context qnumber.get().last().update(l => 0)
		qnumber.update(l => l.slice(0, l.len()-1))
	}
}

// Displays a multiple choice question.
#let mcq(options-input, pts, solution: 0, label: [], oneline: none) = context {
	let oneline-int = if oneline != none { oneline } else { not mcq-always-multiline-int.get() }

	let options = 0
	if type(options-input) == int {
		options = options-input
	} else if type(options-input) == array {
		options = options-input.len()
	} else {
		panic("Invalid type provided for `options-input`")
	}

	if options > 26 {
		panic("A maximum of 26 options is supported")
	}

	let solution-int = 0
	if type(solution) == int {
		solution-int = solution
	} else if type(solution) == str {
		if type(options-input) != array {
			panic("String solution provided but options are not")
		}
		if options-input.contains(solution) {
			solution-int = options-input.position(i => i == solution)+1
		} else {
			panic("Solution string not found in solution set")
		}
	} else {
		panic("Invalid solution type provided")
	}

	let get-letter-display(i) = {
		if type(options-input) == int {
			alphabet.at(i)
		} else if type(options-input) == array {
			options-input.at(i)
		}
	}

	context if two-columns-int.get() {
		oneline-int = false
	}

	context {
		let con = addqnumber(pts)
		let trunk-width = measure(con)

		let options = for i in range(options) {
			context {
				let option-text = get-letter-display(i)
				let option-text-width = if not oneline-int {1fr} else { calc.max(40pt, measure(option-text).width + 15pt) }
				box([
					#box(width: 0.8em, baseline: -0.07em, [
						#align(horizon)[#context if i+1 == solution-int and should-show-solutions.get() {$square.filled$} else {$square.stroked$}]
					])
					#box(width: option-text-width, inset: (top: 0.2em), [
						#option-text
					])
				])
				if not oneline-int {
					linebreak()
					v(-0.5em)
				}
			}
		}

		context if label == [] {
			grid(
				columns: (calc.max(100pt, trunk-width.width+20pt), 1fr),
				con,
				options
			)
			v(-1.7em)
		} else {
			block(breakable: false)[
				#con#if label != [] { [:#h(0.4em) #label] }
				#grid(
					columns: (100pt, 1fr),
					[],
					options
				)
				#v(-1.3em)
			]
		}
	}
	if oneline-int { v(-0.6em) } else { v(0.5em) }
	[\ ]
}

// Displays many multiple choice questions, with solutions given in `solutions`, but with far reduced configurability
#let mcqs(options, pts, solutions) = {
	for solution in solutions {
		mcq(options, pts, solution: solution)
	}
}

// Displays an open-ended question.
#let openended(height, pts, oneline: false, label: [], solution: [], oneline-box-width: 1fr, show-box: true) = {
	// v(0.1in)

	let box-style = if show-box { black + 0.5pt } else { 0pt }

	context if oneline and not two-columns-int.get() {
		let solution-body = if should-show-solutions.get() [*Solution:* #solution] else []
		let solution-height = calc.max(25pt, measure(solution-body).height)
		let trunk = [#addqnumber(pts)]
		
		if label != [] {
			trunk = [#trunk: #label#h(10pt)]
		}

		let og-page-width = page.width - page.margin.left - page.margin.right 
		let page-width = og-page-width

		page-width -= 1in
		//            ^^^^^ so there are no really really small answer boxes

		// If the trunk and label are longer than the page width, ignore `oneline` being false and rerender
		if measure(trunk).width > page-width and not should-show-solutions.get() {
			grid(
				columns: (1fr, oneline-box-width),
				[#align(horizon)[#v(-0.3em)#trunk]],
				[#v(-0.4em)#box(width: 1fr, stroke: box-style, height: height, inset: 8pt, solution-body)]
			)
			return
		}
		


		if should-show-solutions.get() {
			grid(
				columns: (calc.max(100pt, measure(trunk).width), 1fr),
				[#align(horizon)[#v(-0.3em)#trunk]],
				[#box(width: 1fr, stroke: box-style, height: auto, inset: 8pt, solution-body)]
			)
		} else {
			grid(
				columns: (calc.max(100pt, measure(trunk).width), 1fr),
				[#align(horizon)[#v(-0.3em)#trunk]],
				[#box(width: 1fr, stroke: box-style, height: 23pt, inset: 8pt, solution-body)]
			)
		}
	} else {
		if should-show-solutions.get() {
			block(breakable: false,
				grid([
					#addqnumber(pts)#if label != [] {[:]}
					#if label != [] {
						h(0.5em)
						label
					}
					#v(1em)
				],[
					#box(width: 1fr, height: auto, stroke: box-style, inset: 0.8em,)[#context {if should-show-solutions.get() [*Solution:* #solution]}]
				])
			)
		} else {
			block(breakable: false,
				grid([
					#addqnumber(pts)#if label != [] {[:]}
					#if label != [] {
						h(1em)
						label
					}
					#v(0.7em)
				],[
					#box(width: 1fr, height: if not oneline {height} else {23pt}, stroke: box-style, inset: 0.8em,)[#context {if should-show-solutions.get() [*Solution:* \ 
					#solution]}]
				])
			)
		}
	}
}

// Displays many lines, for writing sentences and such.
#let openended-lines(pts, number-of-lines, line-height: 8pt, label: [], solution: []) = {
	addqnumber(pts)
	if label != [] {
		[:]
		h(1em)
		label
	}
	linebreak()
	context if should-show-solutions.get() {
		box(width: 1fr, height: auto, stroke: black + 0.5pt, inset: 0.8em,)[*Solution:* #solution]
	} else {
		v(3pt)
		for i in range(number-of-lines) {
			v(line-height)
			hline()
		}
	}
}

#let header(label, show-total-points: true, reset-question-numbers: true) = {
	context {
		headercount.get().update(t => t+1)
		subheadercount.get().update(t => 1)
		
		let tt = header-point-counts.get().len()+1
		header-point-counts.update(old => (old, (counter( "header-count" + str(tt) ))).flatten())

		last-header-added.update(label)
	}
	context if reset-question-numbers {
		qnumber.get().at(0).update(0)
	}
	context {
		let points-to-display = header-point-counts.get().last().final().at(0)
		align(center)[= $section$#{headercount.get().display("A")}: #label #{if show-total-points and points-to-display > 0 {[(#points-to-display points)]}}]
	}
	context qnumber.update(t => (counter("qnumber1"),))
	
	v(1em)
}

#let subheader(label) = {
	context {
		subheadercount.get().step()
		[== $section$#{headercount.get().display("A")}#{subheadercount.get().display("1")}: #label]
	}
	
	v(0.5em)
}

#let textonly(label, pts, solution: []) = {
	[#addqnumber(pts):  #label]
	context if solution != [] and should-show-solutions.get() {
		linebreak()
		box(width: 1fr, height: auto, stroke: black + 0.5pt, inset: 0.8em)[*Solution:* #solution]
	}
}

#let q(..pts) = {
	linebreak()
	let pts-int = if pts.len() > 0 { pts.at(0) } else { 0 }
	if pts.len() > 1 {
		panic("Can only pass one argument into #q()")
	}
	textonly(none, pts-int)
}

#let solution(soln-data) = {
	context if should-show-solutions.get() {
		linebreak()
		box(width: 1fr, height: auto, stroke: black + 0.5pt, inset: 0.8em)[*Solution:* #soln-data]
	}
}

#let answerbox(height) = {
	context if not should-show-solutions.get() {
		linebreak()
		box(width: 1fr, stroke: black + 0.5pt, height: height, inset: 8pt)
	}
}

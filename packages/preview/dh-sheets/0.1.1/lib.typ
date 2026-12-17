// Based on Examify by tarunjana, MIT License
// Source: https://github.com/tarunjana/examify
// Typst Universe: https://typst.app/universe/package/examify

// ---------------- VARIABLE DEFS
#let points = counter("points")
#let current-page-points = counter("current-page-points")
#let qnumber = state("qnumberlist", (counter("qnumber1"),))

//#let headercount = state("headercount", counter("headercount"))
#let headercount = state("headercount", counter("headercount"))

#let page-point-counts = state("page-point-counts", (counter( "page-count" )))
#let header-point-counts = state("header-point-counts", (counter( "header-count" )))

#let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
#let lalphabet = "abcdefghijklmnopqrstuvwxyz"

#let should-show-solutions = state("should-show-solutions", false)

// Use the -int suffix to differentiate from the arguments passed in by the user
#let question-formats-int = state("question-formats-int", ("1", "a", "(i)"))

#let problem-prefix-int = state("problem-prefix-int", "")

#let show-solutions() = {
	context {should-show-solutions.update(true)}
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

#let dh-sheets(
	paper-size: "us-letter",
	fonts: "New Computer Modern",
	language: "EN",
	exam-name: none,
	author: none,
	exam-subtitle: none,
	date: [],
	good-luck: [Best of luck!#v(3em)],
	end-of-exam: [End of exam.],
	upper-left-label: [],
	show-total-points: true,
	show-per-page-points: true,
	per-page-point-label: [Scorers only],
	show-page-count: true,
	question-formats: ("1", "a", "(i)"),
	problem-prefix: "",
	page-count-label: "Pg. 1 of 1",
	instructions: [],
	student-fields: [],
	content,
) = {
	// ------------------- DOCUMENT SETUP
	set document(
		title: [#exam-subtitle - #exam-name],
		author: author,
		date: auto,
	)

	set page(
		paper: paper-size,
		
		
		
		footer: {
			context [
				#let tt = here().position().page
				#page-point-counts.update(old => (old, (counter( "page-count" + str(tt) ))).flatten())
			]

			
			context [
				#line(length: 100%)
				// Name, Contact Details & Page Number at footer
				#if counter(page).get().first() == 1 [
					#align(center)[
						#grid(columns: 3, [#v(-0.07em)#sym.diamond.filled],
							[#h(0.3em)This exam written by #author#h(0.3em)],
							[#v(-0.07em)#sym.diamond.filled])
					]
				] else [
					#grid(
						columns: (7em, 1fr, 6em),
						align: (left, center, right),
						date,
						if author != none {
							grid(columns: 3, [#v(-0.07em)#sym.diamond.filled],
							[#h(0.3em)#author#h(0.3em)], [#v(-0.07em)#sym.diamond.filled])
						},
						if show-page-count {
							counter(page).display(
								page-count-label,
								both: true,
							)
						},
					)
				]
			]
		},
		
		
		
		header: [
			#context if counter(page).get().at(0) > 1 [
				#grid(columns: (20em, 1fr, 20em), align: (left, center, right),
				[#upper-left-label#v(1.3em)],
				[],
				[
					#if show-per-page-points {
						grid(
							columns: (10em),
							stroke: 0.5pt,
							inset: 0.3em,
							align: center,
							per-page-point-label,
							[#v(0.5em)Points: #h(3em)/ #page-point-counts.get().at(here().position().page -1).final().first() #v(0.5em)]
						)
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
						[#v(0.5em)Total points: #h(3em) /#points.final().at(0)#v(0.5em)]
					)
				]
			]
		],
		margin: (
			top: 3.5cm
		)
	)
	
	set text(
		font: fonts,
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

	align(horizon)[

		// Numbered list style
		#set enum(numbering: "1.i)")

		// Paragraph settings
		#set par(justify: true)

		// Institute name
		#if exam-name != none {
			grid(
				columns: 1fr,
				align: (center),
				text(weight: "extrabold", size: 25pt, [#sym.chevron.l.double #exam-name #sym.chevron.r.double]),
			)
			v(2em)
		}

		// Exam name
		#if exam-subtitle != none {
			grid(
				columns: 1fr,
				align: (center),
				text(weight: "bold", size: 20pt, exam-subtitle),
			)
			v(1em)
		}
		#context if should-show-solutions.final() {
			grid(
				columns: 1fr,
				align: (center),
				text(weight: "bold", size: 24pt, [SOLUTIONS]),
			)
			v(1em)
		}

			#align(center)[
				#text(weight: "bold", size: 12pt, context [Feb 20 2027])
			]
			#if show-total-points {
				align(center)[
					#text(weight: "bold", size: 16pt, context [#points.final().at(0) points total])
				]
			}
		
		#context if not should-show-solutions.get() {
			v(1em)
			student-fields
			v(1em)
		}

		// Horizontal line
		#line(length: 100%)
		
		#v(-4.5em)
		#box(inset: 5em, instructions)
		
		#v(-4em)
		#line(length: 100%)
		
		#v(3em)
		#align(center)[#good-luck]
	]

	pagebreak()

	// Main content
	content

	context if not should-show-solutions.get() {
		v(5em, weak: false)
		align(center)[#end-of-exam]
	}
}

// -------------------------------- FUNCTION DEFS -----------------------------------

// Internal function to display the question number trunk, for example "2(a)."
#let addqnumber(pts) = {
	// context if not is-sub-question or (is-sub-question and subqnumber.get().at(0) == 1) {
	// 	context qnumber.update(t => t+1)
	// }

	context {
		problem-prefix-int.get()
	}
	context qnumber.get().last().step()
	// context { [#qnumber.get().last().display()] }
	
	context for i in range(qnumber.get().len()) {
		let qpart = qnumber.get().at(i)

		if i >= question-formats-int.get().len() and not question-formats-int.get().at(calc.rem(i, question-formats-int.get().len())).contains("(") { [(] }

		[#qpart.display(question-formats-int.get().at(calc.rem(i, question-formats-int.get().len())))]

		if i >= question-formats-int.get().len() and not question-formats-int.get().at(calc.rem(i, question-formats-int.get().len())).contains("(") { [)] }
	}

	if pts > 0 {[. (#pts pts)]}
	
	points.update(p => p + pts)
	// current-page-points.update(p => p + pts)
	context page-point-counts.get().last().update(p => p + pts)
	context header-point-counts.get().last().update(p => p + pts)
}

#let question(parts) = {
	context {
		context qnumber.get().last().step()
		qnumber.update(l => (l, counter( "qnumber" + str(l.len()+1) )).flatten())
		
		[#parts]
		
		context qnumber.get().last().update(l => 0)
		qnumber.update(l => l.slice(0, l.len()-1))
	}
}

// Displays a multiple choice question.
#let mcq(options-input, pts, solution: 0, label: []) = {
	let options = 0
	if type(options-input) == int {
		options = options-input
	} else if type(options-input) == array {
		options = options-input.len()
	} else {
		panic("Invalid type provided for `options-input`")
	}

	let get-letter-display(i) = {
		if type(options-input) == int {
			alphabet.at(i)
		} else if type(options-input) == array {
			options-input.at(i)
		}
	}

	context {
		let con = addqnumber(pts)
		let trunk-width = measure(con)

		let options = for i in range(options) {
			context {
				box([
					#box(width: 0.8em, baseline: -0.07em, [
						#align(horizon)[#context if i+1 == solution and should-show-solutions.get() {$square.filled$} else {$square.stroked$}]
					])
					#box(width: if label != [] and type(options-input) != int {1fr} else {3em}, inset: (top: 0.2em), [
						#get-letter-display(i)
					])
				])
				if type(options-input) != int {
					linebreak()
					v(-0.5em)
				}
			}
		}

		if label == [] {
			grid(
				columns: (calc.max(100pt, trunk-width.width+20pt), 1fr),
				con,
				options
			)
			v(-1.7em)
		} else {
			[#con:#h(0.4em) #label]
			grid(
				columns: (51pt, 1fr),
				[],
				options
			)
			v(-1em)
		}
	}
	[\ ]
}

// Displays many multiple choice questions, with solutions given in `solutions`, but with far reduced options
#let mcqs(options, pts, solutions) = {
	for solution in solutions {
		mcq(options, pts, solution: solution)
	}
}

// Displays an open-ended question.
#let openended(height, pts, oneline: false, label: [], solution: []) = {
	// [#(context qnumber.get().at(0)+1). (#pts pts)]
	if oneline and label == [] {
		context {
			let solution-body = if should-show-solutions.get() [*Solution:* #solution] else []
			let solution-height = calc.max(25pt, measure(solution-body).height)
			let trunk = addqnumber(pts)
			if should-show-solutions.get() {
				grid(
					columns: (calc.max(100pt, measure(trunk).width), 1fr),
					[#align(horizon)[#v(-0.3em)#trunk:]],
					[#box(width: 1fr, stroke: black + 0.6pt, height: auto, inset: 8pt, solution-body)]
				)
			} else {
				grid(
					columns: (calc.max(100pt, measure(trunk).width), 1fr),
					[#align(horizon)[#v(-0.3em)#trunk]],
					[#box(width: 1fr, stroke: black + 0.6pt, height: 23pt, inset: 8pt, solution-body)]
				)
			}
		}
	} else {
		context if should-show-solutions.get() {
			block(breakable: false,
				grid([
					#addqnumber(pts)#if label != [] {[:]}
					#if label != [] {
						h(0.5em)
						label
					}
					#v(1em)
				],[
					#box(width: 1fr, height: auto, stroke: black + 0.6pt, inset: 0.8em,)[#context {if should-show-solutions.get() [*Solution:* #solution]}]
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
					#v(1em)
				],[
					#box(width: 1fr, height: if not oneline {height} else {23pt}, stroke: black + 0.6pt, inset: 0.8em,)[#context {if should-show-solutions.get() [*Solution:* \ 
					#solution]}]
				])
			)
		}
	}
}

#let header(label, show-total-points: false) = {
	context {
		headercount.get().update(t => t+1)
		
		let tt = here().position().page
		header-point-counts.update(old => (old, (counter( "header-count" + str(tt) ))).flatten())
	}
	context {
		[= $section$#{headercount.get().display("A")}: #label #{if true {[(#{header-point-counts.get().last().final().at(0)} points)]}}]
	}
	context qnumber.update(t => (counter("qnumber1"),))
	
	v(1em)
}

#let textonly(label, pts, solution: []) = {
	[#addqnumber(pts):  #label]
	context if solution != [] and should-show-solutions.get() {
		linebreak()
		box(width: 1fr, height: auto, stroke: black + 0.6pt, inset: 0.8em)[*Solution:* #solution]
	}
}
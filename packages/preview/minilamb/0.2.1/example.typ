#import "lib.typ" as lamb

= minilamb in Typst

== Stateless evaluation
- Result: #lamb.eval("add 2 3")
- Unicode: #lamb.eval("S K K", notation: "unicode")
- Math: #lamb.math-eval("add 2 n")
- Large numeral (`fact 20`): #lamb.eval("fact 20", defs: "fact = \\n. if (iszero n) 1 (mul n (fact (pred n)))")
- Aliases & stats:
  #let d = lamb.eval("eq 3 3", format: "data")
  #assert.eq(d.aliases, ("K", "const", "true"))
  output = #raw(d.output), aliases = #d.aliases.join(", "), beta steps = #d.stats.beta_steps

== Step-by-step derivations (Named vs Canonical)
=== Named mode with redex highlighting
#lamb.derivation("(\\x y. x) (f z) b", mode: "named", highlight: true)

=== Canonical mode without numeral collapsing
#lamb.derivation("(\\n f x. f (n f x)) 1 a", mode: "canonical", numerals: false)

== Stateful session (`plugin.transition`)
#let s = lamb.session()
#let s = lamb.define(s, (
  "fact = \\n. if (iszero n) 1 (mul n (fact (pred n)))",
  "fib = \\n. if (lt n 2) n (add (fib (pred n)) (fib (sub n 2)))",
))
- `fact 10`: #lamb.eval(s, "fact 10")
- `fib 12`: #lamb.eval(s, "fib 12")
- User definitions: #lamb.env(s).map(e => e.name).join(", ")

== REPL transcript
#lamb.repl(```lc
sq = \n. mul n n
sq 12
sum (range 1 6)
```, stats: true)

== Structured AST
#let tree = lamb.ast("\\x y. y x")
#assert.eq(tree.kind, "abs")
#assert.eq(lamb.ast("\\f x. f x").kind, "num")
AST root kind: #raw(tree.kind) (level #tree.level)

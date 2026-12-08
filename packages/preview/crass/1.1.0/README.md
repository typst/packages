# Crass

Parse text in [Typst](https://typst.app/) with parser combinators! `crass` provides common parsers, common combinators, and a framework for creating your own in a simple and robust fashion.

Simply import the package with

```typ
#import "@preview/crass:1.1.0" as p
```

and start creating your own parsers:

```typ
#let integer = p.map(
  p.rgx("^\d+", "integer"),
  int,
)

#let factor(expression, input) = p.alt(
  integer,
  p.map(
    p.seq(p.tag("("), expression, p.tag(")")),
    t => t.at(1),
  )
)(input)

#let term(expression, input) = {
  let factor = p.eat-ws(factor.with(expression))

  p.seq(
    factor,
    p.many0(
      p.seq(
        p.alt(p.tag("*"), p.tag("/")),
        factor,
      ),
    ),
  )(input)
}

#let expression(input) = {
  let term = p.eat-ws(term.with(expression))

  p.seq(
    term,
    p.many0(
      p.seq(
        p.alt(p.tag("+"), p.tag("-")),
        term,
      ),
    ),
  )(input)
}

#let ast = expression("1 + 2 * (3 - 4) / 5")
```

See the [user documentation](docs/Users.pdf) for more in-depth guidance, and the [GitLab repo](https://gitlab.com/seamsay-xyz/crass/-/tree/32ad252ed62438243de3d6a695a85d7a9041ecdc/) for [extra examples](https://gitlab.com/seamsay-xyz/crass/-/tree/32ad252ed62438243de3d6a695a85d7a9041ecdc/tests/examples).

# dTheorems / typst-theorems

An implementation of numbered theorem environments in
[typst](https://github.com/typst/typst).
Import with

```typst
#import "@preview/dtheorems:0.1.0": *
#show: thm-rules        // Must include!
```

A standard set of theorem environments in the AMS style is available using
```typst
#import thm-themes.ams: *
```


### Features 
A _theorem environment_ combines content with automatically updated _numbering_
information.
Theorem environments can
- share the same counter (_Theorems_ and _Lemmas_ often do so)
- have their counters attached to headings or other environments (_Corollaries_
  are often numbered based upon the parent _Theorem_)
- be `<label>`-ed and `@reference`-d
- be restated or deferred to later in the document.

This package also introduces a few miscellaneous features related to
mathematical writing.
- Proof environments, with _QED_ symbols.
- Predefined sets of commonly used theorem environments, and a few themes.

## Manual and Examples
Get acquainted with `dtheorems` by checking out the minimal example below!

You can read the [manual](assets/manual.pdf) for a full walkthrough of functionality
offered by this module.

![basic example](./assets/basic.png)

### Preamble
```typst
#import "@preview/dtheorems:0.1.0": *
#import thm-themes.ams: *
#show: thm-rules.with(qed-symbol: $square$)

#set document(title: "Basic")
#set page(width: 16cm, height: auto, margin: 1.5cm)
#set heading(numbering: "1.")
#show heading: set block(below: 1em)

#let theorem = theorem.with(
  outset: 1em,
  spacing: 2em,
  fill: rgb("#eeffee"),
)
```

### Document
```typst
= Random variables

#definition[Expectation][
  The expectation of a random variable $X$ on a probability space $(Omega, cal(E), PP)$ is $ EE[X] = integral X dif PP, $ whenever well-defined.
] <expectation>

#remark[
  We require at least one of $EE[X^+], EE[X^-]$ to be finite.
]

#proposition[
  For any $A in cal(B)(RR)$, $ PP(X in A) = EE[bold(1)_A (X)]. $
] <prob-exp>

#theorem[Markov][
  Let $X >= 0$. @prob-exp For all $a > 0$, $ PP(X > a) <= EE[X] / a. $
] <markov>

#proof([of @markov], defer: <proof-markov>)[
  $
    PP(X > a) & = EE[bold(1)_((a, oo))(X)]          & wide(#[@prob-exp]) \
              & <= EE[(X / a) bold(1)_((a, oo))(X)] \
              & <= EE[X] + a. #qedhere
  $
]

#corollary[Chebyshev][
  Let $EE[X] = mu$, $"var"[X] = sigma^2$. Then, $ PP(|X - mu| >= k sigma) <= 1 / k^2. $
] <chebyshev>


#counter(heading).update(0)
#set heading(numbering: "A.")
= Appendix

#restate(<proof-markov>)
```

## Dependencies

- [`pinit` v0.2.2](https://typst.app/universe/package/pinit)
- [`tidy` v0.4.3](https://typst.app/universe/package/tidy)

## Acknowledgements

Thanks to [sahasatvik](https://github.com/sahasatvik) for creating cTheorems and thanks to everyone that contirbuted to it.

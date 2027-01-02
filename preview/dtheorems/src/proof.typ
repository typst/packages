#import "fmt.typ": *
#import "thm.typ": *
#import "utils.typ": *

/// The qed symbol used in the document. Can be customized using @thm-rules.
#let qed-symbol = metadata("thm-qed-symbol")
/// The same symbol, flushed to the right.
#let qed-symbol-flushed = [#h(1fr) #qed-symbol]
/// The defaut position for a qed symbol.
/// Is only displayed in a theorem block where there is no `qedhere`.
/// Can be used in the proof formatter function.
#let qed-default = metadata("thm-qed-default")
/// The qed symbol is displayed here and no at the defaut position `qed-default`.
/// `qedhere` is flushed. `qedhere-noflush` is a non-flushed variant.
/// #example(```
/// >>> #show: thm-rules
/// #proof[
///   #lorem(3)
///   $ x^2 + y^2 = z^2. #qedhere $
/// ]
///
/// #proof[
///   + #lorem(4)
///   + #lorem(5) #qedhere-noflush
/// ]
///
/// #proof[
///   $
///     (a + b)^2 &= (a + b)(a + b) \
///               &= a^2 + 2 a b + b^2. #qedhere
///   $
/// ]
/// ```,
/// mode: "markup",
/// )
#let qedhere-noflush = [#metadata("thm-qed-here")]
/// See @qedhere-noflush.
#let qedhere = [#h(1fr) #qedhere-noflush]

#let has-qedhere(it) = (
  query(
    metadata.where(value: "thm-qed-here").within(it.location()),
  ).len()
    != 0
)


/// Used as @thm-fmt-block.body-fmt by @proof, for properly styling proofs
/// with a `qed` symbol inserted at the end of the body.
/// Also see @qedhere.
/// #example(```
/// #show: thm-rules.with(qed-symbol: $"QED"$)
///
/// #proof-body-fmt[#lorem(3)]
///
/// #proof-body-fmt[
///   $
///     phi.alt(x) = 1/sqrt(2 pi) e^(-x^2\/2) #qedhere
///   $
/// ]
/// ```,
/// mode: "markup",
/// )
///
/// -> content
#let proof-body-fmt(
  /// Proof body.
  /// -> content
  body,
  /// How to display qed symbols.
  /// If `auto` displays one at the end only if there is no `qed-here`.
  /// If `true` always displays one at the end.
  /// If `false` never displays one at the end.
  /// If `content` displays the argument instead of the qed symbol.
  /// -> auto | bool | content
  qed: auto,
) = {
  body
  if qed == auto {
    qed-default
  } else if qed == true {
    [#h(1fr) #qed-symbol]
  } else if qed == false {
    none
  } else {
    h(1fr)
    qed
  }
}

/// Proof environment.
/// Identical to @thm, with different defaults.
/// Uses the @thm-fmt-block formatting function (for @thm.fmt), with
/// @proof-body-fmt (for @thm-fmt-block.body-fmt).
/// #example(```
/// >>> #show: thm-rules
/// #thm(base: none)[
///   #lorem(6)
/// ]
/// #proof[
///   #lorem(3)
/// ]
/// ```,
/// mode: "markup",
/// )
///
/// -> function
#let proof(..args, qed: auto) = thm(
  supplement: "Proof",
  numbering: none,
  name-fmt: emph,
  title-fmt: emph,
  body-fmt: proof-body-fmt.with(qed: qed),
  separator: [. ],
  ..args,
)


// Show rule that checks if there is a `qedhere` in the proof
// to know wether or not to display the `qed-default`.
#let show-qed-default(fig: none, it) = {
  show metadata.where(value: "thm-qed-default"): context {
    if has-qedhere(fig) {
      none
    } else {
      qed-symbol-flushed
    }
  }
  it
}

// Counter for qed-here pins id
#let qed-here-counter = state("qed-here-counter", 0)
#let qed-here-counter-next() = {
  qed-here-counter.update(x => x + 1)
}

// Show rule for the qed symbol
#let show-qed(qed: $qed$, it) = {
  show math.equation.where(block: true): it => {
    // In a block equation, extract the qed symbol from the equation and place it in the parent so that it can be flushed properly
    if has-qedhere(it) {
      // let eq-no-qed = {
      //   show metadata.where(value: "thm-qed-symbol"): none
      //   it
      // }
      // if it.numbering != none {
      //   [#eq-no-qed #qed-flushed]
      // } else {
      //   [#eq-no-qed #place(qed-flushed, dy:-1em)]
      // }
      let id = qed-here-counter.get()
      let pinid-here = "thm-qed-pin-here-" + str(id)
      let pinid-y = "thm-qed-pin-y-" + str(id)
      let eq-no-qed = {
        show metadata.where(value: "thm-qed-here"): {
          pin(pinid-here)
          qed-here-counter-next()
        }
        it
      }
      [#hide(place[#h(1fr) #pin(pinid-y) #qed])
        #pinit(pinid-here, pinid-y, callback: (
          h,
          y,
        ) => place(
          dy: h.y - y.y,
          qed-symbol-flushed,
        )) #eq-no-qed]
    } else {
      it
    }
  }

  show metadata.where(value: "thm-qed-symbol"): qed

  show metadata.where(value: "thm-qed-here"): qed

  it
}

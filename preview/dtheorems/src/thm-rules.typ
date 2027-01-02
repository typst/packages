#import "ref.typ": *
#import "counter.typ": *
#import "proof.typ": *

#let resolve-numbers(body) = {
  show metadata: filter-metadata.with(kind: "thm-number-new", f: v => {
    context thm-counter-step(
      v.info.counter,
      base: v.info.base,
      base-level: v.info.base-level,
    )
    context _numbering(v.info.numbering, ..thm-counter-get(v.info.counter))
  })

  show metadata: filter-metadata.with(kind: "thm-number-restate", f: v => {
    context _numbering(
      v.info.numbering,
      ..thm-counters
        .final()
        .at("all")
        .at(
          int(
            counter(figure.where(kind: "thm")).at(v.label).first(),
          )
            - 1,
        ),
    )
  })

  body
}

/// Rules for styling theorem environments, references, proofs, etc.
/// _Must appear at the beginning of the document._
///
/// -> content
#let thm-rules(
  body,
  /// Symbol displayed at the end of proofs.
  /// See @qedhere.
  /// Use as
  /// #example(```
  /// #show: thm-rules.with(
  ///   qed-symbol: $square$
  /// )
  ///
  /// #proof[
  ///   #lorem(5)
  ///   $ integral_0^oo sin(x)/x thin d x = pi/2. #qedhere $
  /// ]
  ///
  /// ```,
  /// mode: "markup",
  /// )
  /// -> content
  qed-symbol: $qed$,
) = {
  show: resolve-numbers

  show figure.where(kind: "thm"): it => {
    set block(breakable: true)
    set align(left)
    show: show-qed-default.with(fig: it)
    it.body
  }

  show ref: show-ref

  show: show-qed.with(qed: qed-symbol)

  body
}

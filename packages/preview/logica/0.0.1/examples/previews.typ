#import "@preview/logica:0.0.1": *
#set page(width: auto, height: auto, margin: 4pt, fill: none)
#set text(size: 16pt)

#let previews = (
  quick-start: [
    $ Box phi -> Diamond phi $
    $ corner(phi -> psi) $
    $ Gamma turnstile(horizontal: 2, above: x comma y comma z comma w, below: "LC") phi $

    #show: logica-shorthands
    $ [] phi -> <> phi quad Gamma |- phi $
  ],
  modal: $Box quad Diamond$,
  truth: $verum quad falsum$,
  nand-nor: $nand quad nor$,
  strictif: $strictif$,
  counterfactuals: $Boxright quad Diamondright$,
  oldneg: $oldneg$,
  corner: $corner(x)$,
  turnstile: $turnstile()$,
  cornerquotes: [
    $ corner(2^2) quad corner(phi -> psi) $
    $ X_(corner(phi)) $
  ],
  turnstiles: [
    $ Gamma turnstile(below: L) phi $
    $ Gamma turnstile(horizontal: 2, above: x comma y comma z comma w, below: "LC") phi $
    $ Gamma turnstile(left: 2) phi $
    $ A turnstile(left: 0, right: 1) B $
  ],
  shorthands: logica-shorthands($
    Gamma |- phi quad Gamma |!- psi \
    Gamma |= phi quad Gamma |!= psi \
    Gamma ||- phi quad Gamma ||!- psi \
    Gamma ||= phi quad Gamma ||!= psi \
    Gamma |||- phi \
    [] phi -> <> phi \
    Gamma |-_L phi quad Gamma |=^n psi \
    frac(Gamma |- phi, Delta |= psi)
  $),
  shorthand-box: logica-shorthands($[]$),
  shorthand-diamond: logica-shorthands($<>$),
  shorthand-tack-r: logica-shorthands($|-$),
  shorthand-tack-r-not: logica-shorthands($|!-$),
  shorthand-tack-rr: logica-shorthands($|=$),
  shorthand-tack-rr-not: logica-shorthands($|!=$),
  shorthand-forces: logica-shorthands($||-$),
  shorthand-forces-not: logica-shorthands($||!-$),
  shorthand-u22ab: logica-shorthands($||=$),
  shorthand-u22af: logica-shorthands($||!=$),
  shorthand-u22aa: logica-shorthands($|||-$),
)

#metadata(previews.keys()) <previews>
#let preview = sys.inputs.at("preview", default: "shorthands")
#previews.at(preview)

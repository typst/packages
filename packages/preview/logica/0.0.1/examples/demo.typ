#import "@preview/logica:0.0.1": *
#set page(width: 180mm, height: auto, margin: 15mm)

= logica 0.0.1

Symbols:

$ Box phi -> Diamond phi quad phi strictif psi $
$ verum quad falsum $
$ oldneg phi quad oldneg oldneg phi $
$ phi nand psi quad phi nor psi $

Counterfactuals:
$ A Boxright B quad A Diamondright B $
$ X_(A Boxright B) quad scripts(Boxright)_"PC" $

Corner quotes:
$ corner(2^2) quad corner(phi -> psi) $
$ op("Prov")_T (corner(phi)) quad corner(corner(phi)) $
$ X_(corner(phi)) quad X_(Y_(corner(phi))) $

Drawn turnstiles:
$ Gamma turnstile(below: L) phi quad Gamma turnstile(horizontal: 2, below: "LC", above: x comma y comma z comma w) phi $
$ Gamma turnstile(left: 2) phi quad A turnstile(right: 1) B $
$ X_(A turnstile() B) quad X_(Y_(A turnstile() B)) $

Scoped shorthands:
#logica-shorthands[
  $ Gamma |- phi quad Gamma |!- psi $
  $ Gamma |= phi quad Gamma |!= psi $
  $ Gamma ||- phi quad Gamma ||!- psi $
  $ Gamma ||= phi quad Gamma ||!= psi $
  $ Gamma |||- phi $
  $ Gamma |-_L phi quad Gamma |=^n psi $
  $ [] phi -> <> phi quad [] (phi -> <> psi) $
  $ frac(Gamma |- phi, Gamma |= phi) $
]

Outside shorthand scope:
$ [] quad <> quad Gamma |- phi $

Show-rule scope:
#[
  #show: logica-shorthands
  $ [] phi -> <> phi quad Gamma |- phi $
  $ || -x || quad ||x|| = 1 quad |x| - y quad A || B $
]

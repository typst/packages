#set page(width: 24cm, height: auto, margin: 1cm, fill: white)
#import "@preview/cetz:0.5.3": canvas
#import "@preview/plcetz:0.1.0": ladder as l

#set text(size: 14pt)

= Ladder diagrams

== Contact and coil symbols

#canvas(length: 1cm, {
  l.place((0, 0), l.contact([NO], kind: "no"))
  l.place((2.5, 0), l.contact([NC], kind: "nc"))
  l.place((5, 0), l.contact([P], kind: "rising"))
  l.place((7.5, 0), l.contact([N], kind: "falling"))
  l.place((10, 0), l.contact([GE], kind: "ge"))
  l.place((12.5, 0), l.contact([NE], kind: "ne"))

  l.place((16, 0), l.coil([Q], kind: "coil"))
  l.place((18.5, 0), l.coil([Q], kind: "set"))
  l.place((21, 0), l.coil([Q], kind: "reset"))
})

== A single rung

#canvas(length: 1cm, {
  l.rails(0, 12, 0.9, -0.9)
  l.rung(0, (l.contact([Start]), l.coil([Motor])))
})

== Contacts in series (AND)

#canvas(length: 1cm, {
  l.rails(0, 12, 0.9, -0.9)
  l.rung(0, (l.contact([Contact A]), l.contact([Contact B]), l.coil([Coil])))
})

== Contacts in parallel (OR)

#canvas(length: 1cm, {
  l.rails(0, 12, 0.9, -2.4)
  l.rung(0, (
    l.branch((l.contact([Contact A]), l.contact([Contact B]))),
    l.coil([Coil]),
  ))
})

== Function block

#canvas(length: 1cm, {
  l.block((0, 0), [TON / TOF / TP], inputs: ([IN], [PT]), outputs: ([Q], [ET]), w: 4.4)
})

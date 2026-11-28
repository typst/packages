#import "../template.typ": raw-block
#import "@preview/tidy:0.4.3"
#import "../tidy-style/style.typ" as tidy-style
#import "../../exports.typ" as alertoni
= API Reference




#let docs = tidy.parse-module(read("../../src/callouts.typ"), label-prefix: "alertoni:", scope: (
  at: alertoni,
  alertoni: alertoni,
  raw-block: raw-block
))

#tidy.show-module(docs, style: tidy-style, show-outline: false)

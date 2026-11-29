#import "@preview/obelisk-estudos:0.1.1": *

#show: init.with(
  theme: "flexoki-dark",
  paper: (width: 21.6cm, height: 27.9cm),
  margin: (t: 2cm, f: 2cm, e: 5cm, s: 2cm),
  side: (margin: 0.7cm, half-gutter: 0.3cm),
  fonts: (
    body: "Noto Serif",
    math: "New Computer Modern Math",
    sans: "Noto Sans",
    mono: "DejaVu Sans Mono",
  ),
)

#capa(titulo: [Teste da capa], autor: [Ada], rotulo-autor: "autor")
#outline()

= Capítulo um

== Assunto um

#conceito[Primeiro bloco][Teste de numeração.] <block:first>

#norma[Segundo bloco][Outro ambiente no mesmo assunto.] <block:second>

== Assunto dois

#dica[Bloco do segundo assunto][O contador deve reiniciar neste subtítulo.] <block:third>

= Capítulo dois

== Assunto um

#questao[Bloco do segundo capítulo][A numeração deve reiniciar no capítulo.] <block:fourth>

Consulte as referências: @block:first, @block:second, @block:third e @block:fourth.

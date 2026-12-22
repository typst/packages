#import "@preview/tatras-ieee:0.2.0": ieee

#show: ieee.with(
  title: [Názov článku na konferenciu vo formáte IEEE],
  abstract: [
    Link na #link("https://typst.app/")[Typst.app].
    #lorem(60)
  ],
  authors: (
    (
      name: "Janko Mrkvička",
      department: [Fakulta],
      organization: [Univerzita],
      location: [Bratislava, Slovensko],
      email: "janko@mrkvicka.sk",
      orcid: "0000-0002-1825-0097",  // optional, links to orcid.org
    ),
    (
      // name can also be content, e.g. with a mark explained in `thanks`
      name: [Peter Milan#super[\*]],
      department: [Fakulta],
      organization: [Univerzita],
      location: [Bratislava, Slovensko],
      email: "peter@milan.sk",
      orcid: "0000-0002-1825-0097",
    ),
  ),
  index-terms: ("Kľúčové", "slová", "článku"),
  bibliography: bibliography("refs.bib"),
  // Unmarked note at the bottom of the first column (like \thanks in LaTeX).
  thanks: [
    Táto práca bola podporená grantom XXX-0000.

    \*Korešpondenčný autor.
  ],
  // Publication ID / copyright line at the bottom of the first page.
  pubid: [XXX-X-XXXX-XXXX-X/XX/\$XX.00 ©20XX IEEE],
  lang: "sk",  // default, or "en" for English labels
  paper-size: "a4",  // default, or "us-letter"
  underline-links: 2,  // default
  // Labels default to auto (follow `lang`); set them to override, e.g.:
  // abstract-name: [Súhrn],
  // index-terms-name: [Kľúčové slová],
  // bib-name: [Referencie],
  // figure-reference-supplement: [Obrázok],
  // table-reference-supplement: [Tabuľka],
  // section-reference-supplement: [Kapitola],
)

= Nadpis 1 úrovne
#lorem(60)
== Link na webstránku
Link na #link("https://typst.app/")[Typst.app] je alebo nie je podčiarknutý.
== Citovanie
Citácia zdroja @example.

== Nadpis 2 úrovne <sec:heading2>
#lorem(60)

=== Referencia na obrázok
@fig:circle zobrazuje kružnicu.

#figure(
  placement: none,
  circle(radius: 15pt),
  caption: [Kružnica]
) <fig:circle>

#lorem(60)

== Referencia na sekciu
@sec:heading2 nám hovorí o nadpise druhej úrovne.

== Citát
#quote(block: true, attribution: [Autor citátu])[
  #lorem(20)
]

== Referencia na rovnicu
Nižšie vidíme rovnicu @eq:com, ktorá nám hovorí o komutatívnosti.

$ a #sym.times b = b #sym.times a $ <eq:com>

=== Nadpis 3 úrovne
#lorem(30)

=== Druhý nadpis 3 úrovne
#lorem(30)


#figure(
  caption: [Mená a vek ľudí],
  placement: top,
  table(
    // Table styling is not mandated by the IEEE. Feel free to adjust these
    // settings and potentially move them into a set rule.
    columns: (6em, auto),
    align: (left, right),
    inset: (x: 8pt, y: 4pt),
    // stroke: (x, y) => if y <= 1 { (top: 0.5pt) },
    fill: (x, y) => if y > 0 and calc.rem(y, 2) == 0  { rgb("#efefef") },

    table.header[*Meno*][*Vek*],
    [Ján], [25],
    [Eva], [30],
    [Peter], [45],
    [Mária], [35],
    [Tomáš], [50],
    [Anna], [40],
    [Michal], [55],
    [Zuzana], [60],
  )
) <tab:name_ages>

#lorem(60)

@tab:name_ages zobrazuje mená a vek ľudí.

= Záver
#lorem(60)

= Poďakovanie
#lorem(30)
  
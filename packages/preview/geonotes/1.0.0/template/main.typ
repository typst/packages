// Documento iniziale GeoNotes: questo file viene copiato nel nuovo progetto.
#import "@preview/geonotes:1.0.0": *

#show: geonotes.with(
  titolo: "Titolo della dispensa",
  sottotitolo: "Appunti delle lezioni",
  corso: "Corso di Laurea in Scienze Geologiche",
  autore: "Nome studente",
  anno: "2026/2027",
  tema: "Blu",
  indice: "completo",
  copertina: true,
)

= Introduzione

Questo documento usa GeoNotes come pacchetto riutilizzabile.

#definizione(titolo: "Geologia")[
  La geologia è la scienza che studia la Terra, i materiali di cui è composta
  e i processi che ne modificano la struttura nel tempo.
]

== Un primo modello

#formula(nome: [Legge di Hooke], etichetta: <legge-hooke>)[
  $ sigma = E dot epsilon $
]

La formula è richiamabile con #rif-formula(<legge-hooke>).

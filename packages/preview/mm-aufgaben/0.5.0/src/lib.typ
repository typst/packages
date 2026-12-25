// Einstiegsdatei von @preview/mm-aufgaben: bindet nur Eigenes, und nur namentlich.
#import "aufgaben.typ": (
  aufgabe, teilaufgabe, teilaufgaben, loesung, erwartung, material,
  set-options, reset-tasks,
  show-solutions, show-materials, show-expectations, show-points-table,
  get-points, format-points, has-solutions, is-print,
)
// Interne Schnittstelle für abhängige Pakete (mm-aufgaben.internal.…);
// Beschreibung am Kopf von internal.typ. Dokumente benutzen sie nicht.
#import "internal.typ"

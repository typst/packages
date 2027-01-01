#import "icons.typ"

/* ----------------------------- Quarto Callouts ---------------------------- */

#let info = (
    color: rgb("#2780e3"),
    title: (de: "Information", en: "Information", it: "Informazioni", fr: "Information", fallback: "Information"),
    icon: icons.info-circle,
    ref: "info",
)

#let warning = (
    color: rgb("#ff7518"),
    title: (de: "Warnung", en: "Warning", it: "Avviso", fr: "Avertissement", fallback: "Warning"),
    icon: icons.alert-triangle,
    ref: "warning"
)

#let important = (
    color: rgb("#ff0039"),
    title: (de: "Wichtig", en: "Important", it: "Importante", fr: "Important", fallback: "Important"),
    icon: icons.exclamation-circle,
    ref: "important"
)

#let tip = (
    color: rgb("#3fb618"),
    title: (de: "Tipp", en: "Tip", it: "Suggerimento", fr: "Conseil", fallback: "Tip"),
    icon: icons.bulb,
    ref: "tip"
)

#let caution = (
    color: rgb("#f0ad4e"),
    title: (de: "Vorsicht", en: "Caution", it: "Attenzione", fr: "Attention", fallback: "Caution"),
    icon: icons.traffic-cone,
    ref: "caution"
)

/* ------------------------------- My Callouts ------------------------------ */
#let correct = (
    color: green.darken(5%),
    title: (de: "Korrekt", en: "Correct", it: "Corretto", fr: "Correct", fallback: "Correct"),
    icon: icons.check,
    ref: "correct"
)

#let incorrect = (
    color: red.darken(5%),
    title: (de: "Inkorrekt", en: "Incorrect", it: "Errato", fr: "Incorrect", fallback: "Incorrect"),
    icon: icons.x,
    ref: "incorrect"
)

#let example = (
    color: rgb("#966FD6"),
    title: (de: "Beispiel", en: "Example", it: "Esempio", fr: "Exemple", fallback: "Example"),
    icon: icons.tools,
    ref: "example"
)
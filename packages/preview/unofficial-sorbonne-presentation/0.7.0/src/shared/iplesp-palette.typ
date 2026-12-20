// Table de couleurs Laboratory (le paramètre `theme:` de iplesp-template) —
// donnée pure, partagée entre les moteurs presentate et typstage. Pas de
// "faculté" ici (contrairement à faculties.typ) : Laboratory choisit une seule
// couleur d'accent parmi huit, chacune associée à une couleur d'alerte fixe.

#let iplesp-red = rgb("#EA4328")
#let iplesp-blue = rgb("#262C66")
#let iplesp-lightblue = rgb("#B0B0C5")
#let iplesp-yellow = rgb("#F7B618")
#let iplesp-green = rgb("#2E7D32")
#let iplesp-teal = rgb("#00796B")
#let iplesp-purple = rgb("#6A1B9A")
#let iplesp-orange = rgb("#EF6C00")
#let iplesp-slate = rgb("#455A64")
#let iplesp-text = rgb("#262C66")

#let iplesp-darkbg = rgb("#1d1d1d")
#let iplesp-darktext = rgb("#eeeeee")

// Reproduit exactement le branchement historique de iplesp-template : le
// thème "blue" (et tout défaut non reconnu, y compris "blue" lui-même) vaut
// (accent: iplesp-blue, alert: iplesp-red) ; chaque autre thème nommé pointe
// sa propre couleur d'accent, avec iplesp-blue comme alerte dans tous les
// autres cas.
#let resolve-theme(theme) = {
  if theme == "red" { (primary: iplesp-red, alert: iplesp-blue) }
  else if theme == "yellow" { (primary: iplesp-yellow, alert: iplesp-blue) }
  else if theme == "green" { (primary: iplesp-green, alert: iplesp-blue) }
  else if theme == "teal" { (primary: iplesp-teal, alert: iplesp-blue) }
  else if theme == "purple" { (primary: iplesp-purple, alert: iplesp-blue) }
  else if theme == "orange" { (primary: iplesp-orange, alert: iplesp-blue) }
  else if theme == "slate" { (primary: iplesp-slate, alert: iplesp-blue) }
  else { (primary: iplesp-blue, alert: iplesp-red) }
}

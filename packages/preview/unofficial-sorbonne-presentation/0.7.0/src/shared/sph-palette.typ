// Table de couleurs SPH (Example Public Health Institute, ex-Laboratory) — le
// paramètre `theme:` de sph-template. Donnée pure, partagée entre les
// moteurs presentate et typstage. Pas de "faculté" ici (contrairement à
// faculties.typ) : SPH choisit une seule couleur d'accent parmi huit,
// chacune associée à une couleur d'alerte fixe.
//
// Copie de src/shared/iplesp-palette.typ (mêmes valeurs de couleur — seul
// l'institut a changé de nom, pas son identité visuelle) sous des noms
// sph-*, en vue de la dépréciation prochaine du thème iplesp : voir ce
// fichier pour le commentaire d'origine sur resolve-theme.

#let sph-red = rgb("#EA4328")
#let sph-blue = rgb("#262C66")
#let sph-lightblue = rgb("#B0B0C5")
#let sph-yellow = rgb("#F7B618")
#let sph-green = rgb("#2E7D32")
#let sph-teal = rgb("#00796B")
#let sph-purple = rgb("#6A1B9A")
#let sph-orange = rgb("#EF6C00")
#let sph-slate = rgb("#455A64")
#let sph-text = rgb("#262C66")

#let sph-darkbg = rgb("#1d1d1d")
#let sph-darktext = rgb("#eeeeee")

// Reproduit exactement le branchement historique de iplesp-template : le
// thème "blue" (et tout défaut non reconnu, y compris "blue" lui-même) vaut
// (accent: sph-blue, alert: sph-red) ; chaque autre thème nommé pointe sa
// propre couleur d'accent, avec sph-blue comme alerte dans tous les autres
// cas.
#let resolve-theme(theme) = {
  if theme == "red" { (primary: sph-red, alert: sph-blue) }
  else if theme == "yellow" { (primary: sph-yellow, alert: sph-blue) }
  else if theme == "green" { (primary: sph-green, alert: sph-blue) }
  else if theme == "teal" { (primary: sph-teal, alert: sph-blue) }
  else if theme == "purple" { (primary: sph-purple, alert: sph-blue) }
  else if theme == "orange" { (primary: sph-orange, alert: sph-blue) }
  else if theme == "slate" { (primary: sph-slate, alert: sph-blue) }
  else { (primary: sph-blue, alert: sph-red) }
}

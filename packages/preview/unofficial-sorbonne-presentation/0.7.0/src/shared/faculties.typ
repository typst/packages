// Table de couleurs et logos par faculté Example — donnée pure, partagée
// entre les moteurs presentate et typstage. Chemins de logo relatifs à ce
// fichier (src/shared/), donc `../../assets/...` == même profondeur que
// l'ancien src/themes/sorbonne.typ.

#let sorbonne-red = rgb("#AC182E")
#let sorbonne-blue = rgb("#1D2769")
#let sorbonne-lightblue = rgb("#52B5E5")
#let sorbonne-yellow = rgb("#FFB700")
#let sorbonne-text = rgb("#263068")

// `*-metrics` : géométrie de l'encre dans chaque PNG (les marges transparentes
// ou blanches diffèrent d'un fichier à l'autre), en fractions de la largeur de
// l'image. `left`/`top`/`bottom` : bords de l'encre ; `s-width` : largeur du
// « S » stylisé. À remesurer si un fichier est remplacé.
#let faculty-table = (
  sciences: (
    primary: sorbonne-lightblue,
    alert: sorbonne-lightblue.darken(40%),
    logo-transition: "../../assets/sorbonne/sorbonne-sciences-white.png",
    logo-transition-metrics: (left: 0.0289, top: 0.0578, bottom: 0.4047, s-width: 0.3469),
    logo-slide: "../../assets/sorbonne/sorbonne-sciences.png",
    logo-slide-metrics: (left: 0.0289, top: 0.0578, bottom: 0.4047, s-width: 0.3469),
  ),
  lettres: (
    primary: sorbonne-yellow,
    alert: sorbonne-yellow.darken(45%),
    logo-transition: "../../assets/sorbonne/sorbonne-lettres-white.png",
    logo-transition-metrics: (left: 0.0289, top: 0.0578, bottom: 0.4047, s-width: 0.3469),
    logo-slide: "../../assets/sorbonne/sorbonne-lettres.png",
    logo-slide-metrics: (left: 0.0289, top: 0.0578, bottom: 0.4047, s-width: 0.3469),
  ),
  univ: (
    primary: sorbonne-blue,
    alert: sorbonne-blue.darken(20%),
    logo-transition: "../../assets/sorbonne/sorbonne-univ-white.png",
    logo-transition-metrics: (left: 0.0289, top: 0.0578, bottom: 0.4047, s-width: 0.3469),
    logo-slide: "../../assets/sorbonne/sorbonne-univ.png",
    logo-slide-metrics: (left: 0.0289, top: 0.0578, bottom: 0.4047, s-width: 0.3469),
  ),
  sante: (
    primary: sorbonne-red,
    alert: sorbonne-red.darken(15%),
    logo-transition: "../../assets/sorbonne/sorbonne-sante-white.png",
    logo-transition-metrics: (left: 0.0289, top: 0.0578, bottom: 0.4047, s-width: 0.3469),
    logo-slide: "../../assets/sorbonne/sorbonne-sante.png",
    logo-slide-metrics: (left: 0.0289, top: 0.0578, bottom: 0.4047, s-width: 0.3469),
  ),
)

// Reproduit exactement le branchement historique de sorbonne-template :
// "univ" est aussi le repli explicite pour `faculty == none`, tandis que
// toute autre valeur non reconnue (y compris "sante" lui-même) retombe sur
// "sante" par la branche finale.
#let resolve-faculty(faculty) = {
  if faculty == "sciences" { faculty-table.sciences }
  else if faculty == "lettres" { faculty-table.lettres }
  else if faculty == "univ" or faculty == none { faculty-table.univ }
  else { faculty-table.sante }
}

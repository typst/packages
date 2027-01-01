// ocg.typ — calques PDF (OCG) pour Typst, à combiner avec ocgpp.py
//
// Principe : chaque contenu à mettre dans un calque est marqué par un
// pdf.artifact (kind: "watermark") et enregistré par un lien invisible
// « ocg-def:… » qui porte son NOM. Le post-processeur transforme ensuite chaque
// marqueur en OCG ; deux marqueurs de même nom partagent la même OCG.
//
// Les noms doivent rester simples (lettres, chiffres, - et _).
//
// Fonctions :
//   ocg-layer(nom, contenu)       contenu placé dans l'OCG « nom » (printocg, viewocg, exportocg : voir _mode plus bas)
//                                 parent: "A" : calque « sous » A (équivalent d'un calque imbriqué : visible seulement si A ET lui
//                                 sont actifs ; rangé sous A dans le panneau Calques). Le contenu reste écrit à côté de celui de A,
//                                 jamais dedans (Typst ne garde que le marqueur du calque extérieur). Aussi : gap, gapinline,
//                                 correction-ocg, correction-flow ; ocg-canvas / ocg-fletcher / ocg-passes : parents: (enfant: "parent")
//   ocg-link(dest, contenu)       lien mis en valeur (couleur, cadre) à l'écran, normal à l'impression (ocgcolorlinks) ;
//                                 règle globale : #show: ocg-colorlinks.with(color: blue, stroke: 0.5pt + blue)
//   ocg-link-inline(dest, contenu) variante SÉCABLE d'ocg-link (le texte passe à la ligne) : une seule copie du texte, cadre,
//                                 fond et trait dessinés ligne par ligne par ocgpp.py ; url-color, url-stroke... :
//                                 aspect distinct des liens vers une adresse (texte) et des liens internes
//   ocg-sort-table(en-têtes, lignes) tableau triable par clic sur les en-têtes (une OCG par tri possible) ; flèches ▲ ▼ avec
//                                 toggle-order, petit × de retour à l'ouverture avec reset
//   ocg-scope(portée)[contenu]    espace de noms (actif avec ocgpp.py --scope, sinon ignoré)
//   ocg-zone(nom, contenu)        zone cliquable qui bascule l'OCG « nom »
//   ocg-zone-all(contenu)         zone cliquable agissant sur toutes les OCG (ou une liste)
//   ocg-step-zone(noms, contenu)  zone cliquable séquentielle : une étape de plus (dir: "prev" : de moins)
//   ocg-stepper(noms)             boutons « Étape suivante », « Réinitialiser » (et « Précédent » : prev: true)
//   ocg-goto(noms, k, contenu)    zone cliquable : affiche les k premières OCG de la liste, masque les autres
//   ocg-when(expr, contenu)       contenu visible seulement si l'expression sur des OCG est vraie
//                                 (ocg-all, ocg-any, ocg-not pour combiner)
//   ocg-hover(noms, contenu)      zone : les OCG s'affichent TANT QUE la souris la survole
//   hover-word(contenu)           mot révélé (ou masqué) par le survol ; hover-phrase(texte) : une phrase, mot à mot
//   ocg-steps(id, n)              déclare n étapes numérotées (style Beamer / Touying) ;
//   ocg-uncover(id, spec, contenu), ocg-only(id, spec, contenu)   contenu visible à certaines étapes ;
//   ocg-steps-nav(id), ocg-steps-zone(id, …), ocg-steps-goto(id, k, …)   boutons de navigation
//   ocg-radio(noms…, group:)      groupe « boutons radio » : une seule OCG visible à la fois
//   ocg-cycle(groupe, nom, contenu)  zone cliquable : affiche « nom », masque le reste du groupe
//                                 (crée le groupe / y ajoute « nom » au besoin)
//   ocg-group(nom, éléments…)     éléments CeTZ / fletcher de l'OCG « nom »
//   ocg-canvas(cetz, corps)       canvas CeTZ dont les ocg-group deviennent des calques
//   ocg-fletcher(fletcher, …)     diagramme fletcher dont les ocg-group deviennent des calques
//   ocg-passes(noms, render)      générique : n'importe quelle figure qu'on sait « cacher »
//   gap(corps)                    réponse masquable, clic sur les pointillés
//   gapinline(corps)             réponse masquable EN LIGNE, sans box : peut passer à la ligne ;
//                                 trait (c:, stroke: n'importe quel trait Typst) visible quand elle est masquée
//                                 (cue: false ou stroke: none pour le retirer ; ocgpp.py à jour requis)
//   ocg-zone-cue(nom, contenu)    ocg-zone + ligne pointillée sous la zone quand l'OCG est masquée
//   ocg-hide-aware(doc)           show rule: les ocg écrits dans du contenu caché (hide, #pause de Touying...) ne sont pas pris en compte
//                                 (#show: ocg-hide-aware, nécessaire avec Touying...)
//   code-gap(bloc) / code-gaps    trous dans un bloc de code : « @@réponse@@ » devient un gap
//   correction-ocg(corps)         contenu masquable, clic sur la zone réservée
//   correction-flow(corps)        contenu masquable SÉCABLE (peut être coupé par un saut de page), pointillés quand masqué

#let _ocg-n = counter("ocg-n")

// Espaces de noms. Tout nom utilisé dans ocg-scope("ex1")[…] reçoit « @ex1 » ; le
// post-processeur décide (--scope) si « nom@ex1 » est une OCG distincte de « nom ».
// Sans option, les portées sont ignorées et rien ne change. Portées imbriquées : « ex1/q2 ».
// Un nom contenant déjà « @ » est laissé tel quel (« nom@ex2 » : autre portée ;
// « nom@ » : nom global).
#let _scope = state("ocg-scope", "")
#let _nm(name, scope) = if "@" in name or scope == "" { name } else { name + "@" + scope }
#let _nms(names, scope) = {
  let ns = if type(names) == str { (names,) } else { names }
  ns.map(n => _nm(n, scope)).join(",", default: "")
}
// Espace de noms : tout nom d'OCG utilisé dans `body` reçoit le suffixe « @name » (portées imbriquées : « ex1/q2 »).
// Avec `ocgpp.py --scope`, « nom@ex1 » est une OCG distincte de « nom » ; sans cette option, les portées
// sont ignorées et rien ne change. Un nom contenant déjà « @ » est laissé tel quel (« nom@ex2 » : autre portée ;
// « nom@ » : nom global).
// ```example
// #ocg-scope("ex1")[Exercice 1 : #gap[42]]
// #ocg-scope("ex2")[Exercice 2 : #gap[17]]
// ```
// -> content
#let ocg-scope(
  // Nom de la portée -> str
  name,
  // Contenu dont les noms d'OCG reçoivent la portée -> content
  body,
) = context {
  let prev = _scope.get()
  _scope.update(if prev == "" { name } else { prev + "/" + name })
  body
  _scope.update(prev)
}

// Code d'un mode d'usage (printocg, viewocg ou exportocg) pour le calque `name` : le code « toujours », le code « jamais » ou "" (rien n'est forcé).
// Voir ocg-layer pour les valeurs acceptées.
#let _mode(x, name, always, never, what) = {
  let v = if type(x) == dictionary { x.at(name, default: "ifvisible") } else { x }
  let v = if v == auto { "ifvisible" } else if v == true { "always" } else if v == false { "never" } else { v }
  assert(v in ("ifvisible", "always", "never"),
    message: what + " : \"ifvisible\", \"always\" ou \"never\" (reçu : " + repr(v) + ")")
  if v == "always" { always } else if v == "never" { never } else { "" }
}
#let _um(name, printocg, viewocg, exportocg) = (
  _mode(printocg, name, "p", "n", "printocg") + _mode(viewocg, name, "v", "h", "viewocg")
  + _mode(exportocg, name, "e", "x", "exportocg")
)

// Contenu caché. `hide` (et donc les fonctions  `#pause`, `#uncover`... de Touying) garde le compteur et les mises à jour d'état de son contenu mais
// supprime ses liens et ses marqueurs pdf.artifact : une couche écrite dans du contenu caché incrémenterait `_ocg-n`
// sans laisser de définition ou de marquer dans le PDF, ce qui décale la numérotation de tous les ocg suivants.
// `ocg-hide-aware` enregistre quand on est dans un `hide`, et ocg-layer / ocg-when retourne alors seulement le contenu.
#let _hidden = state("ocg-hidden", 0)

// Show rule qui rend ocg.typ au courant de `hide`: les ocg écrit dans du contenu caché ne sont pas pris en compte.
// Nécessaire avec Touying (#pause, #uncover, #only avec la fonction "hide" pour cacher par défaut); à placer AVANT la show rule du thème.
// ```example
// #show: ocg-hide-aware
// ```
// -> content
#let ocg-hide-aware(
  // le document (`show:` rule) -> content
  doc,
) = {
  show hide: it => {
    _hidden.update(n => n + 1)
    it
    _hidden.update(n => n - 1)
  }
  doc
}

#let _depth = state("ocg-depth", 0)
// Nom (avec sa portée) du calque dans lequel on se trouve, ou none : un ocg-link-inline y rattache sa mise en valeur.
#let _enclosing = state("ocg-enclosing", none)
// Noms des calques rencontrés À L'INTÉRIEUR d'un autre calque (voir _wrap).
#let _nested = state("ocg-nested", ())
#let _nest-msg(name) = (
  "calque imbriqué : « " + name + " » est utilisé à l'intérieur d'un autre "
  + "calque (ocg-layer, ocg-group, gap, correction-ocg, ocg-canvas ou ocg-when). Les calques doivent être "
  + "frères, pas imbriqués : sortez-le du corps de l'autre calque et déclarez la dépendance avec parent: \"A\"."
)

// Place `body` dans un pdf.artifact et vérifie qu'aucun calque ÉMIS n'est imbriqué dedans.
// Typst ne garde que le marqueur du calque EXTÉRIEUR : un calque imbriqué n'aurait aucun
// marqueur dans le PDF et décalerait tous les noms suivants.
// La détection ne se fait pas à l'entrée du calque intérieur (il peut n'être que MESURÉ, jamais
// émis : c'est le cas d'un gap hors ocg-group dans un ocg-canvas, caché par cetz.draw.hide dans
// les passes des autres calques), mais ici, à la sortie : un calque intérieur qui est réellement
// dans le document y a enregistré son nom dans _nested ; un calque seulement mesuré n'y laisse rien.
// À appeler dans un `context`.
#let _wrap(kind, body) = {
  let loc = here()
  _depth.update(1)
  pdf.artifact(kind: kind, body)
  // Sentinelle : artefact VIDE de type « page », qui ferme le calque. Un calque coupé par un saut de
  // page donne un marqueur par page ; le post-processeur range dans le même calque tous les
  // marqueurs situés avant la sentinelle suivante. (Ne pas utiliser pdf.artifact(kind: "page") ailleurs.)
  pdf.artifact(kind: "page")[]
  _depth.update(0)
  context {
    let found = _nested.get().slice(_nested.at(loc).len())
    if found.len() > 0 { assert(false, message: _nest-msg(found.first())) }
  }
}

// Place `body` dans le calque PDF (OCG) « name ».
// Le contenu est marqué par un pdf.artifact et enregistré par un lien invisible qui porte son nom ; le post-processeur
// `ocgpp.py` transforme ensuite chaque marqueur en OCG, et deux calques de même nom partagent la même OCG.
// Les noms doivent rester simples (lettres, chiffres, - et _). Le contenu reste dans le flux du document (son espace est
// réservé quand le calque est masqué) ; il ne doit ni se couper entre deux pages ni contenir un autre calque : les calques
// doivent être frères, pas imbriqués, la dépendance se déclarant avec `parent`.
// `printocg`, `viewocg` et `exportocg` (comme dans ocgx2) sont des états d'usage : l'utilisateur peut encore basculer le calque.
// ```example
// Réponse : #ocg-layer("sol")[$x = 3$]
// ```
// ```example
// //Calque visible à l'ouverture, avec un calque enfant jamais imprimé
// #ocg-layer("a", on: true)[Calque A] #ocg-layer("b", parent: "a", printocg: "never")[Calque B, sous A, non imprimé]
// ```
// -> content
#let ocg-layer(
  // Nom de l'OCG (lettres, chiffres, - et _) ; deux calques de même nom partagent la même OCG -> str
  name,
  // Contenu du calque (ni coupé par un saut de page, ni contenant un autre calque) -> content
  body,
  // Calque visible à l'ouverture du document -> bool
  on: false,
  // Type du pdf.artifact qui sert de marqueur -> str
  kind: "watermark",
  // Calque au milieu d'un paragraphe (un place de niveau bloc couperait le paragraphe) -> bool
  inline: false,
  // Nom d'un calque parent : le calque n'est visible que si le parent ET lui sont actifs, et il est
  // rangé sous le parent dans le panneau Calques ; son contenu reste écrit à côté de celui du parent,
  // jamais dedans -> none | str
  parent: none,
  // Calque à l'impression : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always"
  // (forcé imprimé) ou "never" (forcé non imprimé) ; une table donne une valeur par nom, par exemple
  // (solution: "never") ; true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Calque à l'écran, quand le lecteur applique l'état d'affichage (à l'ouverture) : "ifvisible" (rien
  // n'est forcé : le calque suit son état courant), "always" (forcé visible) ou "never" (forcé masqué)
  // ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Calque à l'export (Acrobat : enregistrer en texte ou en image) : "ifvisible" (rien n'est forcé : le
  // calque suit son état courant), "always" (forcé exporté) ou "never" (forcé non exporté) ; une table
  // donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = context {
  if _hidden.get() > 0 {
    body
  } else if _depth.get() > 0 {
    // Dans un autre calque : ni marqueur ni enregistrement. Si ce contenu finit dans le PDF,
    // le calque extérieur le détecte (voir _wrap) ; s'il est seulement mesuré, rien ne se passe.
    _nested.update(a => a + (name,))
    body
  } else {
    assert(parent == none or parent != name, message: "ocg-layer : un calque ne peut pas être son propre parent (« " + name + " »)")
    let n = _ocg-n.get().first()
    _ocg-n.step()
    // enregistrement (lien invisible, neutralisé par le post-processeur)
    let def = link(
      "ocg-def:" + str(n) + ":" + (if on { "1" } else { "0" }) + _um(name, printocg, viewocg, exportocg) + ":" + _nm(name, _scope.get())
        + (if parent != none { "^" + _nm(parent, _scope.get()) } else { "" }),
      box(width: 1pt, height: 1pt))
    // inline: true : calque au milieu d'un paragraphe (un place de niveau bloc couperait le paragraphe)
    if inline { box(width: 0pt, height: 0pt, place(top + left, def)) } else { place(top + left, def) }
    _enclosing.update(_nm(name, _scope.get()))
    _wrap(kind, body)
    _enclosing.update(none)
  }
}

// Zone cliquable qui bascule l'OCG « name » (plusieurs zones possibles pour un même nom).
// ```example
// #ocg-zone("sol")[#box(stroke: 0.5pt, inset: 3pt)[Afficher la solution]] #ocg-layer("sol")[$x = 3$]
// ```
// -> content
#let ocg-zone(
  // Nom de l'OCG à basculer -> str
  name,
  // Contenu de la zone cliquable -> content
  body,
) = context link("ocg-toggle:" + _nm(name, _scope.get()), body)
// Longueur en points, au format attendu par le post-processeur (trait de ocg-zone-cue).
#let _pt(x) = str(calc.round(x.to-absolute().pt(), digits: 3))
// Pointillés de `gap`: une ligne de point final séparés par des espaces insécables fins, dans la police actuelle. Leur apparence est mesurée
// (taille du point, largeur d'une unité, espacement entre les points) pour que les pointillés de `gapinline`,
// `correction-flow` et `ocg-zone-cue` soient les mêmes que ceux de `gap`. A appeler dans un `context`.
#let _gap-dots() = {
  let dot = measure(text(top-edge: "bounds", bottom-edge: "bounds")[.])
  let pitch = measure([.#sym.space.nobreak.narrow]).width
  (
    thickness: dot.height,
    // zero-length dashes with round caps = round dots; the phase centres the first dot like the glyph
    dash: (array: (0.01pt, pitch - 0.01pt), phase: pitch - dot.width / 2),
    cap: "round",
  )
}
// `solid: true` : trait plein par défaut (cadres, fonds et soulignements des liens sécables) au lieu des points de `gap`.
#let _cue-spec(stroke, c, solid: false) = {
  let s = std.stroke(if stroke == auto { c } else { stroke })
  let paint = if s.paint == auto { c } else { s.paint }
  assert(type(paint) == color, message: "cue: the stroke colour must be a solid colour (no gradient or pattern)")
  // No dash given (stroke: auto, or a stroke without `dash`): the dots of `gap` (a plain line with `solid`)
  let gd = _gap-dots()
  let dots = s.dash == auto and not solid
  let w = if s.thickness != auto { s.thickness } else if dots { gd.thickness } else { 0.8pt }
  let wpt = w.to-absolute().pt()
  let dash = if dots { gd.dash } else if s.dash == auto { none } else { s.dash }
  // "dot" (Typst's "dotted" dashes) = dash as long as the line is thick
  let arr = if dash == none { () } else { dash.array.map(e => if e == "dot" { str(calc.round(wpt, digits: 3)) } else { _pt(e) }) }
  let phase = if dash == none { "0" } else { _pt(dash.phase) }
  let cap = if s.cap != auto { s.cap } else if dots { "round" } else { "butt" }
  rgb(paint).to-hex().slice(1, 7) + ";w=" + str(calc.round(wpt, digits: 3)) + ";d=" + arr.join(",") + ";p=" + phase + ";cap=" + cap
}
// Texte encodé en pourcentage (UTF-8), pour l'écrire dans l'adresse d'un lien marqueur.
#let _enc(t) = {
  let safe = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~"
  array(bytes(t)).map(b => if b < 128 and safe.contains(str.from-unicode(b)) { str.from-unicode(b) } else {
    "%" + (if b < 16 { "0" } else { "" }) + upper(str(b, base: 16))
  }).join("")
}
// Destination d'un lien, écrite pour le post-processeur : adresse (url=…) ou position dans le document (pg, x, y : en
// points depuis le haut de la page), que Typst sait résoudre pour une étiquette ou un emplacement. À appeler dans un context.
#let _dest-spec(dest) = {
  if type(dest) == str { "url=" + _enc(dest) } else {
    let pos = if type(dest) == dictionary { dest } else if type(dest) == location { dest.position() } else { locate(dest).position() }
    "pg=" + str(pos.page) + "&x=" + _pt(pos.at("x", default: 0pt)) + "&y=" + _pt(pos.at("y", default: 0pt))
  }
}
#let _link-n = counter("ocg-link-n")

// Comme `ocg-zone`, avec une ligne sous la zone, visible seulement quand l'OCG est masquée (nécessite la version
// d'ocgpp.py qui comprend « ocg-cue »).
// Le trait (`stroke`) est n'importe quel trait Typst : 1pt + red, (paint: blue, thickness: 1.2pt, dash: "dashed"),
// (dash: (array: (1pt, 4pt), phase: 0pt), cap: "round"), (dash: "dotted")... Ce qui n'est pas précisé prend un aspect similaire aux points de gap (points ronds de même épaisseur et même écart que ses pointillés, dans la police courante) si aucun dash n’est donné ; sinon 0.8 pt et extrémités plates. La couleur doit être unie (ni dégradé ni motif) ; la
// transparence n'est pas reprise.
// ```example
// #ocg-zone-cue("sol", stroke: (paint: blue, thickness: 1pt, dash: "dashed"))[Cliquer ici] #ocg-layer("sol")[$x = 3$]
// ```
// -> content
#let ocg-zone-cue(
  // Nom de l'OCG à basculer -> str
  name,
  // Contenu de la zone cliquable -> content
  body,
  // Couleur de la ligne si `stroke` n'en donne pas -> color
  c: gray,
  // Trait de la ligne (voir la description) ; auto : couleur `c` et aspect par défaut -> auto | stroke
  stroke: auto,
) = context link(
  "ocg-cue:" + _cue-spec(stroke, c) + ":" + _nm(name, _scope.get()), body)

// Groupe « boutons radio » : au plus une des OCG nommées est visible à la fois (afficher l'une masque les autres).
// À déclarer une fois, n'importe où ; les OCG doivent exister (ocg-layer, ocg-group, gap, correction-ocg...). Au plus
// une OCG du groupe doit être visible à l'ouverture (`on:`), sinon seule la première est gardée. Une `ocg-zone` visant un
// membre du groupe SÉLECTIONNE ce membre (elle ne bascule pas).
// ```example
// #ocg-radio("etape1", "etape2", "etape3", group: "etapes")
// #ocg-layer("etape1", on: true)[Première étape] #ocg-layer("etape2")[Deuxième] #ocg-layer("etape3")[Troisième]
// ```
// ```example
// //Avec un tableau de noms
// #ocg-radio(("a", "b"))
// ```
// -> content
#let ocg-radio(
  // Noms des OCG du groupe, en arguments séparés ou en tableaux -> str | array
  ..names,
  // Identifiant du groupe, pour `ocg-cycle` (lettres, chiffres, - et _) -> none | str
  group: none,
) = {
  let ns = ()
  for n in names.pos() { if type(n) == array { ns += n } else { ns.push(n) } }
  context {
    let sc = _scope.get()
    let id = if group == none { "" } else { _nm(group, sc) }
    place(top + left, link("ocg-radio:" + id + ":" + _nms(ns, sc), box(width: 1pt, height: 1pt)))
  }
}

// Zone cliquable liée à un groupe radio d'identifiant `group` : un clic AFFICHE l'OCG « name » et MASQUE explicitement
// toutes les autres OCG du groupe (le résultat ne dépend donc pas de la façon dont le lecteur applique les boutons radio).
// Le groupe n'a pas besoin d'être déclaré : `ocg-cycle` le CRÉE s'il n'existe pas et y AJOUTE « name » s'il n'en fait pas
// encore partie. Les membres sont donc la réunion des noms de `ocg-radio(…, group:)` et de tous les `ocg-cycle` de même `group`.
// ```example
// #ocg-cycle("droites", "hauteur")[Hauteur] #ocg-cycle("droites", "mediane")[Médiane]   // groupe « droites » = hauteur, mediane
// ```
// -> content
#let ocg-cycle(
  // Identifiant du groupe (créé s'il n'existe pas) -> str
  group,
  // Nom de l'OCG à afficher (ajouté au groupe s'il n'en fait pas partie) -> str
  name,
  // Contenu de la zone cliquable -> content
  body,
) = context {
  let sc = _scope.get()
  link("ocg-cycle:" + _nm(group, sc) + ":" + _nm(name, sc), body)
}

// Zone cliquable agissant sur PLUSIEURS OCG à la fois.
// Attention : avec « toggle », si les OCG ne sont pas toutes dans le même état, chacune est inversée (l'état mixte reste
// mixte) ; « on » et « off » donnent toujours un résultat net.
// ```example
// #ocg-zone-all(mode: "off")[Tout masquer] #ocg-zone-all(mode: "on", names: ("e1", "e2"))[Afficher e1 et e2]
// ```
// -> content
#let ocg-zone-all(
  // Contenu de la zone cliquable -> content
  body,
  // "toggle" (inverse l'état de chaque OCG), "on" (tout afficher) ou "off" (tout masquer) -> str
  mode: "toggle",
  // Noms visés (chaîne ou tableau) ; par défaut, toutes les OCG du document -> str | array
  names: (),
) = {
  assert(mode in ("toggle", "on", "off"), message: "mode : \"toggle\", \"on\" ou \"off\"")
  context {
    let sc = _scope.get()
    let field = _nms(names, sc)
    if field == "" and sc != "" { field = "@" + sc }
    link("ocg-all:" + mode + ":" + field, body)
  }
}

// ------------------------------------------------- liens colorés à l'écran (ocgcolorlinks)
// Vrai pendant la construction d'un ocg-link : évite que la règle de ocg-colorlinks s'applique de nouveau au lien produit.
#let _in-link = state("ocg-in-link", false)
// Lien mis en valeur à l'écran (couleur, cadre) mais imprimé dans l'aspect normal du texte : équivalent de l'option
// ocgcolorlinks de hyperref / ocgx2. Le texte est écrit deux fois au même endroit : une copie mise en valeur (affichée,
// jamais imprimée) et une copie normale (masquée, toujours imprimée) ; le lien reste cliquable. Seuls deux calques sont
// créés pour tous les liens (« links-screen » et « links-print »).
// Limites : le texte ne se coupe pas en fin de ligne (pour un lien sécable, voir `ocg-link-inline`), un `ocg-link` ne peut pas
// être placé dans un autre calque, et un copier-coller du PDF voit le texte deux fois. Pour que l'impression applique l'état d'impression, il faut un lecteur qui
// le gère (Acrobat) ; sinon l'impression garde l'aspect de l'écran.
// ```example
// #ocg-link("https://typst.app", stroke: 0.5pt + blue)[typst.app]
// ```
// ```example
// //Aspect distinct pour les liens vers une adresse (texte) et pour les liens internes (étiquette, position)
// #ocg-link("https://typst.app", color: red, url-color: green)[adresse] et #ocg-link(<cible>)[lien interne] vers #box[la cible] <cible>
// ```
// -> content
#let ocg-link(
  // Destination du lien (adresse, étiquette, position), comme pour `link` ->
  // str | label | location | dictionary
  dest,
  // Texte du lien -> content
  body,
  // Couleur du texte à l'écran ; none : couleur inchangée (pour un cadre seul) -> none | color
  color: blue,
  // Cadre autour du lien à l'écran, par exemple 0.5pt + blue (comme les cadres de hyperref) ->
  // none | stroke
  stroke: none,
  // Fond du lien à l'écran -> none | color
  fill: none,
  // Débord du cadre (il n'agrandit pas la mise en page) -> length
  outset: 1pt,
  // Rayon des coins arrondis du cadre -> length
  radius: 0pt,
  // Cadre éventuel dans la version imprimée (par défaut aucun) -> none | stroke
  print-stroke: none,
  // Nom du calque de la version affichée à l'écran -> str
  screen: "links-screen",
  // Nom du calque de la version imprimée -> str
  print: "links-print",
  // Couleur du texte d'un lien vers une adresse (destination de type texte) : les autres liens (étiquette, position) sont
  // « internes » ; auto : celle de `color` -> auto | none | color
  url-color: auto,
  // Cadre d'un lien vers une adresse ; auto : celui de `stroke` -> auto | none | stroke
  url-stroke: auto,
  // Fond d'un lien vers une adresse ; auto : celui de `fill` -> auto | none | color
  url-fill: auto,
  // Cadre imprimé d'un lien vers une adresse ; auto : celui de `print-stroke` -> auto | none | stroke
  url-print-stroke: auto,
) = {
  let url = type(dest) == str
  let color = if url and url-color != auto { url-color } else { color }
  let stroke = if url and url-stroke != auto { url-stroke } else { stroke }
  let fill = if url and url-fill != auto { url-fill } else { fill }
  let print-stroke = if url and url-print-stroke != auto { url-print-stroke } else { print-stroke }
  context {
  let m = measure(body)
  let shown = box(outset: outset, stroke: stroke, fill: fill, radius: radius,
    if color == none { body } else { text(fill: color, body) })
  let printed = box(outset: outset, stroke: print-stroke, radius: radius, body)
  // _in-link empêche la règle d'affichage d'ocg-colorlinks de s'appliquer de nouveau au lien produit ici
  _in-link.update(true)
  link(dest, box(width: m.width, height: m.height, {
    place(top + left, ocg-layer(screen, shown, on: true, printocg: "never"))
    place(top + left, ocg-layer(print, printed, on: false, printocg: "always"))
  }))
  _in-link.update(false)
  }
}

// Variante SÉCABLE d'`ocg-link` : le texte reste dans le flux, en UNE SEULE copie, et peut passer à la ligne ; le lien, le
// cadre, le fond et le trait sous le texte sont posés ligne par ligne par ocgpp.py (il remplace le lien marqueur par
// de vrais liens, un par ligne, et dessine la mise en valeur dans deux calques créés au besoin : `screen`, affiché et jamais
// imprimé, et `print`, masqué à l'écran et toujours imprimé). Un lien sécable peut donc se trouver dans un autre calque
// (`gap`, `gapinline`, `ocg-layer`) : sa mise en valeur n'est alors visible que si ce calque l'est.
// Limites : la couleur du texte (`color`) s'applique à l'écran ET à l'impression, puisqu'il n'y a qu'une copie (`color: none`
// la laisse inchangée) ; sans le post-processeur le lien ne fait rien ; un fond opaque est dessiné sous le texte (invisible si
// la page a un fond `page.fill` : donner alors un fond semi-transparent, dessiné par-dessus).
// ```example
// Voir #ocg-link-inline("https://typst.app", stroke: 0.5pt + blue, radius: 2pt)[le site de Typst, dont l'adresse est assez longue pour passer à la ligne] pour la suite.
// ```
// ```example
// //Lien vers une adresse souligné en vert, lien interne souligné en bleu
// #ocg-link-inline("https://typst.app", line: 0.6pt + blue, url-line: 0.6pt + green, url-color: green)[adresse] et
// #ocg-link-inline(<cible>, line: 0.6pt + blue)[lien interne] vers #box[la cible] <cible>
// ```
// -> content
#let ocg-link-inline(
  // Destination du lien (adresse, étiquette, position), comme pour `link` ->
  // str | label | location | dictionary
  dest,
  // Texte du lien -> content
  body,
  // Couleur du texte (écran ET impression) ; none : couleur inchangée -> none | color
  color: blue,
  // Cadre autour de chaque ligne du lien à l'écran, par exemple 0.5pt + blue -> none | stroke
  stroke: none,
  // Fond de chaque ligne du lien à l'écran (une couleur avec transparence est dessinée par-dessus le texte) ->
  // none | color
  fill: none,
  // Trait sous chaque ligne du lien à l'écran -> none | stroke
  line: none,
  // Débord du cadre et du fond (il n'agrandit pas la mise en page) -> length
  outset: 1pt,
  // Rayon des coins arrondis du cadre -> length
  radius: 0pt,
  // Cadre éventuel dans la version imprimée (par défaut aucun) -> none | stroke
  print-stroke: none,
  // Couleur du texte d'un lien vers une adresse (destination de type texte) : les autres liens (étiquette, position) sont
  // « internes » ; auto : celle de `color` -> auto | none | color
  url-color: auto,
  // Cadre d'un lien vers une adresse ; auto : celui de `stroke` -> auto | none | stroke
  url-stroke: auto,
  // Fond d'un lien vers une adresse ; auto : celui de `fill` -> auto | none | color
  url-fill: auto,
  // Trait sous un lien vers une adresse ; auto : celui de `line` -> auto | none | stroke
  url-line: auto,
  // Cadre imprimé d'un lien vers une adresse ; auto : celui de `print-stroke` -> auto | none | stroke
  url-print-stroke: auto,
  // Nom du calque de la mise en valeur affichée à l'écran -> str
  screen: "links-screen",
  // Nom du calque de la mise en valeur imprimée -> str
  print: "links-print",
) = context {
  let url = type(dest) == str
  let pick(v, u) = if url and u != auto { u } else { v }
  let color = pick(color, url-color)
  let stroke = pick(stroke, url-stroke)
  let fill = pick(fill, url-fill)
  let line = pick(line, url-line)
  let print-stroke = pick(print-stroke, url-print-stroke)
  let n = _link-n.get().first() + 1
  _link-n.step()
  let inside = _enclosing.get()
  let c = if color == none { black } else { color }
  let parts = (
    "id=" + str(n),
    _dest-spec(dest),
    "sc=" + _enc(_nm(screen, _scope.get())),
    "pr=" + _enc(_nm(print, _scope.get())),
    "o=" + _pt(outset),
    "r=" + _pt(radius),
  )
  if inside != none { parts.push("in=" + _enc(inside)) }
  if stroke != none { parts.push("st=" + _cue-spec(stroke, c, solid: true)) }
  if line != none { parts.push("ln=" + _cue-spec(line, c, solid: true)) }
  if print-stroke != none { parts.push("ps=" + _cue-spec(print-stroke, c, solid: true)) }
  if fill != none {
    let comps = rgb(fill).components(alpha: true)
    parts.push("f=" + rgb(fill).to-hex().slice(1, 7) + "&fa=" + str(calc.round(comps.last() / 100%, digits: 3)))
  }
  link("ocg-linkdeco:" + parts.join("&"), if color == none { body } else { text(fill: color, body) })
}

// Règle d'affichage : tous les liens du document deviennent des `ocg-link` (ou des `ocg-link-inline` avec `inline: true`) ; les liens de ocg.typ et d'annot.typ sont épargnés.
// Les liens vers une adresse (texte) peuvent avoir un autre aspect que les liens internes (références, notes) :
// `url-color` et `url-stroke` (auto : mêmes valeurs que les autres).
// ```example
// #show: ocg-colorlinks.with(color: blue, stroke: 0.5pt + blue, url-color: red, url-stroke: 0.5pt + red)
// Voir #link("https://typst.app")[typst.app].
// ```
// ```example
// //Liens sécables : trait vert sous les adresses, cadre bleu pour les liens internes
// #show: ocg-colorlinks.with(inline: true, stroke: 0.5pt + blue, url-stroke: none, url-line: 0.6pt + green)
// Voir #link("https://typst.app")[le site de Typst, dont l'adresse est assez longue pour passer à la ligne].
// ```
// -> content
#let ocg-colorlinks(
  // Le document (règle `show:`) -> content
  doc,
  // Couleur du texte des liens à l'écran ; none : couleur inchangée -> none | color
  color: blue,
  // Cadre des liens à l'écran -> none | stroke
  stroke: none,
  // Fond des liens à l'écran -> none | color
  fill: none,
  // Débord du cadre -> length
  outset: 1pt,
  // Rayon des coins arrondis du cadre -> length
  radius: 0pt,
  // Cadre éventuel dans la version imprimée -> none | stroke
  print-stroke: none,
  // Couleur des liens vers une adresse ; auto : celle de `color` -> auto | none | color
  url-color: auto,
  // Cadre des liens vers une adresse ; auto : celui de `stroke` -> auto | none | stroke
  url-stroke: auto,
  // Fond des liens vers une adresse ; auto : celui de `fill` -> auto | none | color
  url-fill: auto,
  // Cadre imprimé des liens vers une adresse ; auto : celui de `print-stroke` -> auto | none | stroke
  url-print-stroke: auto,
  // Liens sécables (`ocg-link-inline`, nécessite le post-processeur à jour) au lieu d'`ocg-link` -> bool
  inline: false,
  // Trait sous les liens à l'écran, avec `inline` -> none | stroke
  line: none,
  // Trait sous les liens vers une adresse, avec `inline` ; auto : celui de `line` -> auto | none | stroke
  url-line: auto,
) = {
  let starts(it, p) = type(it.dest) == str and it.dest.starts-with(p)
  show link: it => if starts(it, "ocg-") or starts(it, "annot-") { it } else {
    context if _in-link.get() { it } else if inline {
      ocg-link-inline(it.dest, it.body, color: color, stroke: stroke, fill: fill, line: line, outset: outset, radius: radius,
        print-stroke: print-stroke, url-color: url-color, url-stroke: url-stroke, url-fill: url-fill, url-line: url-line,
        url-print-stroke: url-print-stroke)
    } else {
      ocg-link(it.dest, it.body, color: color, stroke: stroke, fill: fill, outset: outset, radius: radius,
        print-stroke: print-stroke, url-color: url-color, url-stroke: url-stroke, url-fill: url-fill,
        url-print-stroke: url-print-stroke)
    }
  }
  doc
}

// ------------------------------------------------- contenu conditionnel (ocg-when)
// Expression « et » sur des noms d'OCG : vraie si toutes les expressions sont vraies.
// Une expression est un nom d'OCG, ou ("and", e…) | ("or", e…) | ("not", e) ; `ocg-all`, `ocg-any` et `ocg-not` sont les raccourcis pour les construire, à utiliser dans `ocg-when`.
// ```example
// #ocg-when(ocg-all("a", ocg-not("b")))[Visible si a est affichée et b masquée]
// ```
// -> array
#let ocg-all(
  // Expressions (noms d'OCG ou expressions composées) -> str | array
  ..es,
) = ("and", ..es.pos())
// Expression « ou » sur des noms d'OCG : vraie si au moins une expression est vraie.
// Une expression est un nom d'OCG, ou ("and", e…) | ("or", e…) | ("not", e) ; `ocg-all`, `ocg-any` et `ocg-not` sont les raccourcis pour les construire, à utiliser dans `ocg-when`.
// ```example
// #ocg-when(ocg-any("a", "b"))[Visible si a ou b est affichée]
// ```
// -> array
#let ocg-any(
  // Expressions (noms d'OCG ou expressions composées) -> str | array
  ..es,
) = ("or", ..es.pos())
// Expression « non » sur un nom d'OCG : vraie si l'expression est fausse.
// Une expression est un nom d'OCG, ou ("and", e…) | ("or", e…) | ("not", e) ; `ocg-all`, `ocg-any` et `ocg-not` sont les raccourcis pour les construire, à utiliser dans `ocg-when`.
// ```example
// #ocg-when(ocg-not("sol"))[Visible tant que la solution est masquée]
// ```
// -> array
#let ocg-not(
  // Expression (nom d'OCG ou expression composée) -> str | array
  e,
) = ("not", e)

#let _ser(e, sc) = {
  if type(e) == str { _nm(e, sc) } else {
    let op = e.first()
    let args = e.slice(1)
    if op == "steps" {
      ("steps(" + _nm(args.at(0), sc) + "," + str(args.at(1)) + ","
        + (if args.at(2) == none { "*" } else { str(args.at(2)) }) + ")")
    } else {
      op + "(" + args.map(a => _ser(a, sc)).join(",") + ")"
    }
  }
}

// Contenu visible seulement si l'expression sur des OCG est vraie (les noms doivent être ceux d'OCG qui existent).
// Comme un calque : l'espace est réservé quand il est masqué ; le contenu n'est ni imbriqué ni coupé par un saut de page.
// L'état est évalué en continu par le lecteur (expression de visibilité /VE ; les lecteurs qui l'ignorent appliquent
// une approximation). Voir `ocg-all`, `ocg-any` et `ocg-not` pour combiner des expressions.
// ```example
// #ocg-when(ocg-all("a", ocg-not("b")))[Visible si a est affichée et b masquée]
// ```
// -> content
#let ocg-when(
  // Expression sur des noms d'OCG : "nom" | ("and", e…) | ("or", e…) | ("not", e) -> str | array
  expr,
  // Contenu conditionnel (ni imbriqué ni coupé par un saut de page) -> content
  body,
) = context {
  if _hidden.get() > 0 {
    body
  } else if _depth.get() > 0 {
    _nested.update(a => a + ("ocg-when",))
    body
  } else {
    let n = _ocg-n.get().first()
    _ocg-n.step()
    place(top + left, link("ocg-cond:" + str(n) + ":" + _ser(expr, _scope.get()), box(width: 1pt, height: 1pt)))
    _wrap("watermark", body)
  }
}

// ------------------------------------------------- étapes numérotées (Beamer / Touying)
// Déclare n étapes numérotées (style Beamer / Touying) : une seule est visible à la fois (au début : `start`), et le
// contenu se rattache aux étapes SANS nommer de calques, avec `ocg-uncover` et `ocg-only`. Les étapes sont des OCG
// « id-1 » … « id-n » (visibles dans le panneau Calques). L'espace du contenu reste réservé quand il est masqué
// (contrairement à Touying). Boutons de navigation : `ocg-steps-nav`, `ocg-steps-zone`, `ocg-steps-goto`.
// ```example
// #ocg-steps("demo", 4)
// #ocg-uncover("demo", 2)[dès l'étape 2] #ocg-only("demo", 3)[seulement l'étape 3]
// #ocg-steps-nav("demo", prev: true)
// ```
// -> content
#let ocg-steps(
  // Identifiant du jeu d'étapes (les OCG s'appellent « id-1 » … « id-n ») -> str
  id,
  // Nombre d'étapes -> int
  n,
  // Étape visible à l'ouverture (entre 1 et n) -> int
  start: 1,
) = context {
  assert(1 <= start and start <= n, message: "ocg-steps : start doit être entre 1 et n")
  place(top + left, link("ocg-steps:" + _nm(id, _scope.get()) + ":" + str(n) + ":" + str(start),
    box(width: 1pt, height: 1pt)))
}

#let _spec(id, spec, exact) = {
  if type(spec) == array {
    spec.fold((), (acc, s) => acc + _spec(id, s, exact))
  } else if type(spec) == int {
    (("steps", id, spec, if exact { spec } else { none }),)
  } else {
    let parts = spec.split("-")
    if parts.len() == 1 {
      (("steps", id, int(parts.at(0)), int(parts.at(0))),)
    } else {
      (("steps", id, if parts.at(0) == "" { 1 } else { int(parts.at(0)) },
        if parts.at(1) == "" { none } else { int(parts.at(1)) }),)
    }
  }
}

// Contenu visible à partir de certaines étapes d'un jeu déclaré par `ocg-steps` (l'espace reste réservé).
// Un entier désigne cette étape jusqu'à la fin ; sinon plages « a-b », « a- » (jusqu'à la fin), « -b » (depuis le début),
// ou tableau de plages (union).
// ```example
// #ocg-steps("demo", 4)
// #ocg-uncover("demo", 2)[dès l'étape 2] #ocg-uncover("demo", "2-3")[étapes 2 à 3] #ocg-uncover("demo", (1, "4-"))[1, puis 4 et plus]
// ```
// -> content
#let ocg-uncover(
  // Identifiant du jeu d'étapes (voir `ocg-steps`) -> str
  id,
  // Étapes concernées : entier (de cette étape jusqu'à la fin), plage « a-b », « a- » ou « -b », ou
  // tableau de plages -> int | str | array
  spec,
  // Contenu visible aux étapes concernées -> content
  body,
) = ocg-when(("or", .._spec(id, spec, false)), body)

// Contenu visible seulement à certaines étapes d'un jeu déclaré par `ocg-steps` (l'espace reste réservé).
// Un entier désigne cette étape exactement ; plages « a-b », « a- », « -b » et tableaux comme pour `ocg-uncover`.
// ```example
// #ocg-steps("demo", 4)
// #ocg-only("demo", 3)[seulement l'étape 3]
// ```
// -> content
#let ocg-only(
  // Identifiant du jeu d'étapes (voir `ocg-steps`) -> str
  id,
  // Étapes concernées : entier (cette étape exactement), plage « a-b », « a- » ou « -b », ou tableau de
  // plages -> int | str | array
  spec,
  // Contenu visible aux étapes concernées -> content
  body,
) = ocg-when(("or", .._spec(id, spec, true)), body)

// Zone cliquable : étape suivante (dir: "next") ou précédente (dir: "prev") d'un jeu déclaré par `ocg-steps`.
// ```example
// #ocg-steps("demo", 4)
// #ocg-steps-zone("demo", dir: "prev")[◀] #ocg-steps-zone("demo")[▶]
// ```
// -> content
#let ocg-steps-zone(
  // Identifiant du jeu d'étapes (voir `ocg-steps`) -> str
  id,
  // Contenu de la zone cliquable -> content
  body,
  // "next" (étape suivante) ou "prev" (étape précédente) -> str
  dir: "next",
  // true : on revient à la première étape après la dernière (et inversement) ; false : on s'arrête ->
  // bool
  loop: true,
) = {
  assert(dir in ("next", "prev"), message: "dir : \"next\" ou \"prev\"")
  context link("ocg-stepnav:" + dir + ":" + (if loop { "1" } else { "0" }) + ":" + _nm(id, _scope.get()), body)
}

// Zone cliquable : va directement à l'étape k d'un jeu déclaré par `ocg-steps`.
// ```example
// #ocg-steps("demo", 4)
// #ocg-steps-goto("demo", 3)[Aller à l'étape 3]
// ```
// -> content
#let ocg-steps-goto(
  // Identifiant du jeu d'étapes (voir `ocg-steps`) -> str
  id,
  // Numéro de l'étape à afficher (entre 1 et n) -> int
  k,
  // Contenu de la zone cliquable -> content
  body,
) = context link("ocg-stepgo:" + _nm(id, _scope.get()) + ":" + str(k), body)

// Composant prêt à l'emploi : [◀ Précédent] (si prev: true) et [Étape suivante ▶] pour un jeu déclaré par `ocg-steps`.
// ```example
// #ocg-steps("demo", 4)
// #ocg-steps-nav("demo", prev: true)
// ```
// -> content
#let ocg-steps-nav(
  // Identifiant du jeu d'étapes (voir `ocg-steps`) -> str
  id,
  // true : on revient à la première étape après la dernière (et inversement) ; false : on s'arrête ->
  // bool
  loop: true,
  // Ajoute le bouton « Précédent » -> bool
  prev: false,
  // Contenu du bouton « suivant » -> content
  next-label: [Étape suivante ▶],
  // Contenu du bouton « précédent » -> content
  prev-label: [◀ Précédent],
) = {
  let btn(x) = box(inset: 4pt, stroke: 0.5pt, x)
  box({
    if prev {
      ocg-steps-zone(id, btn(prev-label), dir: "prev", loop: loop)
      h(0.5em)
    }
    ocg-steps-zone(id, btn(next-label), dir: "next", loop: loop)
  })
}

// ------------------------------------------------- survol
// Zone qui affiche les OCG `names` TANT QUE la souris la survole (mode "show"), ou qui les masque pendant le survol
// (mode "hide"). Le post-processeur place sur la zone un bouton de formulaire transparent portant les actions « entrée »
// et « sortie » (comme le paquet LaTeX ocg-p) : Acrobat et Foxit les exécutent ; Firefox, Chrome, Edge et Sumatra non
// (T16 de ocg_compat_test.py). La zone ne réagit pas au clic.
// ```example
// #ocg-hover("aide")[Survolez-moi] #ocg-layer("aide")[Indice affiché pendant le survol]
// ```
// -> content
#let ocg-hover(
  // Noms des OCG concernées (chaîne ou tableau) -> str | array
  names,
  // Contenu de la zone survolée -> content
  body,
  // "show" (afficher pendant le survol) ou "hide" (masquer pendant le survol) -> str
  mode: "show",
) = {
  assert(mode in ("show", "hide"), message: "mode : \"show\" ou \"hide\"")
  context link("ocg-hover:" + mode + ":" + _nms(names, _scope.get()), body)
}

#let _hover-n = counter("ocg-hover-n")

// Mot (ou morceau de texte) révélé par le survol : le contenu est mis dans un calque masqué à l'ouverture, et la zone
// survolée est ce contenu lui-même (sa place est réservée même masqué, donc la mise en page ne bouge pas). Avec
// `mode: "hide"`, le contenu est visible à l'ouverture et disparaît pendant le survol. Chaque mot a son propre calque, nommé
// automatiquement « hw-n ». Comme `ocg-hover`, ne fonctionne que dans Acrobat et Foxit.
// ```example
// Le mot caché est #hover-word[survolé].
// ```
// ```example
// //Un mot qui disparaît pendant le survol, avec un calque nommé
// Ce mot #hover-word(mode: "hide", name: "mot-visible")[disparaît] quand on le survole.
// ```
// -> content
#let hover-word(
  // Contenu du mot -> content
  body,
  // Nom du calque ; auto : « hw-n », n étant le rang du mot dans le document -> auto | str
  name: auto,
  // "show" (révélé pendant le survol) ou "hide" (masqué pendant le survol) -> str
  mode: "show",
  // Visible à l'ouverture ; auto : non avec "show", oui avec "hide" -> auto | bool
  on: auto,
  // Autres options d'`ocg-layer` (printocg, viewocg, exportocg...) -> arguments
  ..args,
) = context {
  assert(mode in ("show", "hide"), message: "mode : \"show\" ou \"hide\"")
  let id = if name == auto { "hw-" + str(_hover-n.get().first() + 1) } else { name }
  _hover-n.step()
  box(ocg-hover(id, mode: mode, ocg-layer(id, on: if on == auto { mode == "hide" } else { on }, body, ..args)))
}

// Phrase dont chaque mot est révélé (ou masqué) par le survol : un `hover-word` par mot de `phrase`, séparés par des
// espaces ; la phrase peut passer à la ligne entre deux mots.
// ```example
// #hover-phrase("Ce texte n'est pas visible.")
// ```
// ```example
// //Une phrase qui disparaît mot à mot au survol
// #hover-phrase("Chaque mot disparaît quand on le survole.", mode: "hide")
// ```
// -> content
#let hover-phrase(
  // Texte de la phrase, mots séparés par des espaces -> str
  phrase,
  // "show" (révélé pendant le survol) ou "hide" (masqué pendant le survol) -> str
  mode: "show",
  // Visible à l'ouverture ; auto : non avec "show", oui avec "hide" -> auto | bool
  on: auto,
  // Autres options d'`ocg-layer` (printocg, viewocg, exportocg...) -> arguments
  ..args,
) = {
  for (i, w) in phrase.split(" ").enumerate() {
    if i > 0 { [ ] }
    hover-word(w, mode: mode, on: on, ..args)
  }
}

// Zone cliquable SÉQUENTIELLE (« étape suivante ») : à chaque clic sur la MÊME zone, la zone fait apparaître l'OCG suivante
// de la liste `names`. Les OCG de `names` doivent toutes être masquées à l'ouverture (état « étape 0 »).
// Principe : le script empile à cet endroit une annotation par étape ; chacune n'est active que pour l'état courant
// (entrée /OC de l'annotation), l'état étant lu dans la visibilité réelle des calques.
// ```example
// #ocg-step-zone(("e1", "e2", "e3"))[Clic : étape suivante]
// #ocg-layer("e1")[Étape 1] #ocg-layer("e2")[Étape 2] #ocg-layer("e3")[Étape 3]
// ```
// -> content
#let ocg-step-zone(
  // Noms des OCG des étapes, dans l'ordre (toutes masquées à l'ouverture) -> str | array
  names,
  // Contenu de la zone cliquable -> content
  body,
  // "add" (cumulatif : les étapes précédentes restent affichées) ou "replace" (exclusif : chaque
  // nouvelle étape masque la précédente) -> str
  mode: "add",
  // true : après la dernière étape, un clic masque tout et on repart de zéro ; false : la dernière
  // étape est définitive -> bool
  loop: true,
  // "next" (étape suivante) ou "prev" (revient d'une étape en arrière ; avec loop: true, « prev »
  // depuis le début saute à la dernière étape) -> str
  dir: "next",
) = {
  assert(mode in ("add", "replace"), message: "mode : \"add\" ou \"replace\"")
  assert(dir in ("next", "prev"), message: "dir : \"next\" ou \"prev\"")
  context link("ocg-step:" + mode + ":" + (if loop { "1" } else { "0" }) + ":" + dir + ":"
    + _nms(names, _scope.get()), body)
}

// Zone cliquable « aller à l'étape k » : affiche les k premières OCG de `names` et masque les suivantes (cumulatif ;
// k = 0 masque tout).
// ```example
// #ocg-goto(("e1", "e2", "e3"), 2)[Étapes 1 et 2]   #ocg-goto(("e1", "e2", "e3"), "e3")[Tout]
// ```
// -> content
#let ocg-goto(
  // Noms des OCG des étapes, dans l'ordre (chaîne ou tableau) -> str | array
  names,
  // Un entier (nombre d'étapes à afficher) ou le nom d'une OCG de la liste (affiche jusqu'à celle-ci
  // incluse) -> int | str
  upto,
  // Contenu de la zone cliquable -> content
  body,
) = {
  let ns = if type(names) == str { (names,) } else { names }
  let k = if type(upto) == int { upto } else { ns.position(n => n == upto) }
  assert(k != none, message: "ocg-goto : « " + repr(upto) + " » n'est pas dans la liste")
  let count = if type(upto) == int { k } else { k + 1 }
  context link("ocg-goto:" + str(count) + ":" + _nms(ns, _scope.get()), body)
}

// Composant prêt à l'emploi : [↺ Réinitialiser], [◀ Précédent] (si prev: true) et [Étape suivante ▶] pour une liste d'OCG
// (voir `ocg-step-zone`).
// ```example
// #ocg-stepper(("e1", "e2", "e3"), prev: true)
// ```
// -> content
#let ocg-stepper(
  // Noms des OCG des étapes, dans l'ordre (toutes masquées à l'ouverture) -> str | array
  names,
  // "add" (cumulatif) ou "replace" (exclusif), comme pour `ocg-step-zone` -> str
  mode: "add",
  // true : on revient à zéro après la dernière étape ; false : la dernière étape est définitive -> bool
  loop: true,
  // Ajoute le bouton « Précédent » -> bool
  prev: false,
  // Contenu du bouton « suivant » -> content
  next-label: [Étape suivante ▶],
  // Contenu du bouton « réinitialiser » -> content
  reset-label: [↺ Réinitialiser],
  // Contenu du bouton « précédent » -> content
  prev-label: [◀ Précédent],
) = {
  let ns = if type(names) == str { (names,) } else { names }
  let btn(x) = box(inset: 4pt, stroke: 0.5pt, x)
  box({
    ocg-zone-all(mode: "off", names: ns, btn(reset-label))
    h(0.5em)
    if prev {
      ocg-step-zone(ns, btn(prev-label), mode: mode, loop: loop, dir: "prev")
      h(0.5em)
    }
    ocg-step-zone(ns, btn(next-label), mode: mode, loop: loop)
  })
}

// ------------------------------------------------- groupes et passes multiples
//
// Principe commun à CeTZ, fletcher, etc. : la figure est construite une fois par
// groupe ; dans chaque copie, tout ce qui n'appartient pas au groupe est CACHÉ
// (mais garde sa place, donc toutes les copies ont la même taille), puis les
// copies sont superposées. Seule la façon de « cacher » dépend du paquet.

// Éléments (CeTZ ou fletcher) appartenant à l'OCG « name ». Plusieurs `ocg-group` de même nom = une seule OCG.
// Avec CeTZ : ocg-group("nom", { … commandes … }) ; avec fletcher : ..ocg-group("nom", node(…), edge(…)) (avec le « .. »).
// À utiliser dans `ocg-canvas` ou `ocg-fletcher`.
// ```example
// #ocg-canvas(cetz, {
//   import cetz.draw: *
//   rect((0, 0), (3, 2))
//   ocg-group("diag", line((0, 0), (3, 2)))
// }, length: 0.8cm)
// ```
// -> array
#let ocg-group(
  // Nom de l'OCG (lettres, chiffres, - et _) -> str
  name,
  // Éléments du groupe : commandes CeTZ, nœuds et arêtes fletcher, ou tableaux de ceux-ci ->
  // content | array
  ..bodies,
) = {
  let items = ()
  for b in bodies.pos() {
    if type(b) == array { items += b } else if b != none { items.push(b) }
  }
  ((ocg-marker: ("begin", name)),) + items + ((ocg-marker: ("end", name)),)
}

#let _is-marker(it) = type(it) == dictionary and "ocg-marker" in it

// Noms des groupes, dans l'ordre de première apparition.
#let _group-names(items) = {
  let names = ()
  for it in items {
    if _is-marker(it) {
      let (kind, nm) = it.at("ocg-marker")
      if kind == "begin" and nm not in names { names.push(nm) }
    }
  }
  names
}

// Pour la passe `target` (none = fond) : liste de (élément, visible).
#let _pass-items(items, target) = {
  let current = none
  let out = ()
  for it in items {
    if _is-marker(it) {
      let (kind, nm) = it.at("ocg-marker")
      current = if kind == "begin" { nm } else { none }
    } else {
      out.push((it, current == target))
    }
  }
  out
}

// Générique : n'importe quelle figure qu'on sait « cacher ». `render(target)` construit la figure pour la passe
// `target` (none = fond, sinon le nom d'un groupe) ; toutes les passes doivent avoir la même taille. Chaque groupe
// est dessiné une fois avec tout ce qui n'est pas à lui caché (mais gardant sa place), puis les copies sont superposées.
// ```example
// #ocg-passes(("a", "b"), target => {
//   let show-if(n, x) = if target == n { x } else { hide(x) }
//   stack(dir: ltr, spacing: 1em, show-if("a", [Calque A]), show-if("b", [Calque B]))
// })
// ```
// -> content
#let ocg-passes(
  // Noms des groupes (calques) à créer -> array
  names,
  // Fonction render(target) qui construit la figure pour la passe `target` (none : fond ; sinon le nom
  // d'un groupe) -> function
  render,
  // Noms des groupes visibles à l'ouverture -> array
  on: (),
  // Table (enfant: "parent") qui range des calques sous d'autres calques (voir `parent` de ocg-layer)
  // -> dictionary
  parents: (:),
  // Calque à l'impression : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always"
  // (forcé imprimé) ou "never" (forcé non imprimé) ; une table donne une valeur par nom, par exemple
  // (solution: "never") ; true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Calque à l'écran, quand le lecteur applique l'état d'affichage (à l'ouverture) : "ifvisible" (rien
  // n'est forcé : le calque suit son état courant), "always" (forcé visible) ou "never" (forcé masqué)
  // ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Calque à l'export (Acrobat : enregistrer en texte ou en image) : "ifvisible" (rien n'est forcé : le
  // calque suit son état courant), "always" (forcé exporté) ou "never" (forcé non exporté) ; une table
  // donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = context {
  let base = render(none)
  let m = measure(base)
  box(width: m.width, height: m.height, {
    place(top + left, base)
    for nm in names {
      place(top + left, ocg-layer(nm, render(nm), on: nm in on, parent: parents.at(nm, default: none), printocg: printocg, viewocg: viewocg, exportocg: exportocg))
    }
  })
}

// Canevas CeTZ dont les `ocg-group` deviennent des calques.
// Le corps s'écrit comme celui de cetz.canvas ; ce qui est hors d'un `ocg-group` reste toujours visible (fond). Dans la
// copie de chaque calque, tout ce qui n'est pas à lui est caché avec cetz.draw.hide (mais garde sa place).
// ```example
// #ocg-canvas(cetz, {
//   import cetz.draw: *
//   rect((0, 0), (4, 3))
//   ocg-group("cercle", circle((2, 1.5), radius: 1))
//   ocg-group("diagonale", line((0, 0), (4, 3)))
// }, length: 0.8cm, on: ("cercle",))
// ```
// -> content
#let ocg-canvas(
  // Le module cetz importé (#import "@preview/cetz:…") -> module
  cetz,
  // Corps du canevas, écrit comme celui de cetz.canvas, avec des `ocg-group` -> array | content
  body,
  // Noms des groupes visibles à l'ouverture -> array
  on: (),
  // Table (enfant: "parent") qui range des calques sous d'autres calques (voir `parent` de ocg-layer)
  // -> dictionary
  parents: (:),
  // Calque à l'impression : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always"
  // (forcé imprimé) ou "never" (forcé non imprimé) ; une table donne une valeur par nom, par exemple
  // (solution: "never") ; true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Calque à l'écran, quand le lecteur applique l'état d'affichage (à l'ouverture) : "ifvisible" (rien
  // n'est forcé : le calque suit son état courant), "always" (forcé visible) ou "never" (forcé masqué)
  // ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Calque à l'export (Acrobat : enregistrer en texte ou en image) : "ifvisible" (rien n'est forcé : le
  // calque suit son état courant), "always" (forcé exporté) ou "never" (forcé non exporté) ; une table
  // donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
  // Autres arguments transmis à cetz.canvas, par exemple length: 1cm -> arguments
  ..args,
) = {
  let render(target) = {
    let out = ()
    for (it, shown) in _pass-items(body, target) {
      out += if shown { (it,) } else { cetz.draw.hide((it,), bounds: true) }
    }
    cetz.canvas(..args, out)
  }
  ocg-passes(_group-names(body), render, on: on, parents: parents, printocg: printocg, viewocg: viewocg, exportocg: exportocg)
}

// Diagramme fletcher dont les `ocg-group` deviennent des calques.
// Les arguments nommés (spacing, node-stroke, …) vont à fletcher.diagram. Les éléments hors du groupe sont cachés avec
// fletcher.hide(bounds: true) : invisibles, mais avec la même géométrie (les flèches visent toujours les nœuds cachés).
// ```example
// #ocg-fletcher(fletcher,
//   fletcher.node((0, 0), [A]),
//   ..ocg-group("b", fletcher.node((1, 0), [B]), fletcher.edge((0, 0), (1, 0), "->")),
//   spacing: 3em)
// ```
// -> content
#let ocg-fletcher(
  // Le module fletcher importé (#import "@preview/fletcher:…") -> module
  fletcher,
  // Éléments fletcher (node, edge, ..ocg-group("nom", …)) et arguments nommés transmis à
  // fletcher.diagram (spacing, node-stroke, …) -> arguments
  ..args,
  // Noms des groupes visibles à l'ouverture -> array
  on: (),
  // Table (enfant: "parent") qui range des calques sous d'autres calques (voir `parent` de ocg-layer)
  // -> dictionary
  parents: (:),
  // Calque à l'impression : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always"
  // (forcé imprimé) ou "never" (forcé non imprimé) ; une table donne une valeur par nom, par exemple
  // (solution: "never") ; true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Calque à l'écran, quand le lecteur applique l'état d'affichage (à l'ouverture) : "ifvisible" (rien
  // n'est forcé : le calque suit son état courant), "always" (forcé visible) ou "never" (forcé masqué)
  // ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Calque à l'export (Acrobat : enregistrer en texte ou en image) : "ifvisible" (rien n'est forcé : le
  // calque suit son état courant), "always" (forcé exporté) ou "never" (forcé non exporté) ; une table
  // donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = {
  let items = args.pos()
  let render(target) = {
    let out = ()
    for (it, shown) in _pass-items(items, target) {
      // fletcher.hide : objets invisibles mais de même géométrie et même encombrement
      out.push(if shown { it } else { fletcher.hide(it, bounds: true) })
    }
    fletcher.diagram(..out, ..args.named())
  }
  ocg-passes(_group-names(items), render, on: on, parents: parents, printocg: printocg, viewocg: viewocg, exportocg: exportocg)
}

// ------------------------------------------------- gap et correction-ocg

#let _gap = counter("ocg-gap")
#let _corr = counter("ocg-corr")

// Réponse masquable : on clique sur les pointillés pour l'afficher ou la masquer.
// La réponse est un calque (OCG) de la taille de son contenu, recouvert de pointillés cliquables. Avec `maths: true`, elle
// est composée en mode mathématique dans une case de hauteur fixe (`height`) et de ligne de base `baseline`.
// ```example
// Le résultat est #gap[42].
// ```
// ```example
// //Réponse en mode mathématique, colorée
// #gap(maths: true, color: blue, $x^2 + 1$)
// ```
// -> content
#let gap(
  // Réponse à masquer -> content
  body,
  // Nom de l'OCG ; auto : gap-1, gap-2, ... dans l'ordre d'apparition (un même nom = une seule OCG) ->
  // auto | str
  name: auto,
  // Calque visible à l'ouverture du document -> bool
  on: false,
  // Couleur des pointillés cliquables -> color
  c: gray,
  // Option pour avoir la boite remplie en couleur `c` pour une apparence texte censuré -> bool
  redact:false,
  // Nom d'un calque parent : le calque n'est visible que si le parent ET lui sont actifs, et il est
  // rangé sous le parent dans le panneau Calques ; son contenu reste écrit à côté de celui du parent,
  // jamais dedans -> none | str
  parent: none,
  // Réponse composée en mode mathématique (le corps est inséré dans une formule), dans une case de
  // hauteur `height` -> bool
  maths: false,
  // Couleur de la réponse ; auto : couleur du texte courant -> auto | color
  color: auto,
  // Couleur du fond de la réponse ; auto : couleur du fond de page -> auto | color
  fill-color: auto,
  // Hauteur de la case en mode mathématique -> length
  height: 1.4em,
  // Ligne de base de la case en mode mathématique -> length
  baseline: 0.4em,
  // Calque à l'impression : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always"
  // (forcé imprimé) ou "never" (forcé non imprimé) ; une table donne une valeur par nom, par exemple
  // (solution: "never") ; true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Calque à l'écran, quand le lecteur applique l'état d'affichage (à l'ouverture) : "ifvisible" (rien
  // n'est forcé : le calque suit son état courant), "always" (forcé visible) ou "never" (forcé masqué)
  // ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Calque à l'export (Acrobat : enregistrer en texte ou en image) : "ifvisible" (rien n'est forcé : le
  // calque suit son état courant), "always" (forcé exporté) ou "never" (forcé non exporté) ; une table
  // donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = context {
  let k = _gap.get().first() + 1
  _gap.step()
  let nm = if name == auto { "gap-" + str(k) } else { name }
  let answer = if maths {show math.equation:math.display; $body$ } else { body }
  let w = measure(answer).width
  let ht = height
  let m = measure(answer)
  let (w,ht) = (m.width, m.height)
  let ht = if maths {height} else {ht}
  box(width: w, height: ht, baseline: if maths {baseline} else {auto}, 
  {
    place(top + left,dy:-.01em, ocg-zone(nm,
      box(width: w, height: ht, fill:if redact {c}, outset:if redact {(bottom:3pt, top:1pt)} else {0pt}, align(horizon, text(c, repeat[.#sym.space.nobreak.narrow])))))
    place(top + left, ocg-layer(nm, //kind: "redaction",
      box(width: w, height: ht, fill: if fill-color!=auto {fill-color} else if page.fill!= auto {page.fill} else {white}, outset:if redact {(bottom:3pt, top:1.5pt)} else {0pt}, align(horizon, text(if color != auto {color} else {text.fill}, answer))), on: on, parent: parent, printocg: printocg, viewocg: viewocg, exportocg: exportocg))
  })
}

// Réponse masquable EN LIGNE, sans box : UNE SEULE copie du texte, dans le flux, dans le calque ; le lien de bascule
// l'entoure et donne une zone cliquable par ligne, de sorte que la réponse peut passer à la ligne. Un trait est visible
// quand elle est masquée (`cue: false` ou `stroke: none` pour le retirer ; nécessite la version à jour de ocgpp.py).
// ```example
// La réponse #gapinline[est un texte assez long pour passer à la ligne quand il est trop long] fin de phrase.
// ```
// ```example
// //Trait personnalisé
// #gapinline(c: blue, stroke: (paint: red, thickness: 1pt, dash: "dashed"))[la réponse]
// ```
// -> content
#let gapinline(
  // Réponse à masquer -> content
  body,
  // Nom de l'OCG ; auto : gap-1, gap-2, ... dans l'ordre d'apparition (un même nom = une seule OCG) ->
  // auto | str
  name: auto,
  // Calque visible à l'ouverture du document -> bool
  on: false,
  // Couleur du trait visible quand la réponse est masquée, si `stroke` n'en donne pas -> color
  c: gray,
  // Trait visible quand la réponse est masquée : n'importe quel trait Typst ; auto : couleur `c` et
  // aspect par défaut -> auto | none | stroke
  stroke: auto,
  // Affiche le trait quand la réponse est masquée -> bool
  cue: true,
  // Nom d'un calque parent : le calque n'est visible que si le parent ET lui sont actifs, et il est
  // rangé sous le parent dans le panneau Calques ; son contenu reste écrit à côté de celui du parent,
  // jamais dedans -> none | str
  parent: none,
  // Réponse composée en mode mathématique (le corps est inséré dans une formule) -> bool
  maths: false,
  // Couleur de la réponse ; auto : couleur du texte courant -> auto | color
  color: auto,
  // Calque à l'impression : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always"
  // (forcé imprimé) ou "never" (forcé non imprimé) ; une table donne une valeur par nom, par exemple
  // (solution: "never") ; true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Calque à l'écran, quand le lecteur applique l'état d'affichage (à l'ouverture) : "ifvisible" (rien
  // n'est forcé : le calque suit son état courant), "always" (forcé visible) ou "never" (forcé masqué)
  // ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Calque à l'export (Acrobat : enregistrer en texte ou en image) : "ifvisible" (rien n'est forcé : le
  // calque suit son état courant), "always" (forcé exporté) ou "never" (forcé non exporté) ; une table
  // donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = context {
  let k = _gap.get().first() + 1
  _gap.step()
  let nm = if name == auto { "gap-" + str(k) } else { name }
  let answer = if maths {show math.equation:math.display; $body$ } else { body }
  let answer = if color != auto { text(color, answer) } else { answer }
  let zone = if cue and stroke != none { ocg-zone-cue(nm, answer, c: c, stroke: stroke) } else { ocg-zone(nm, answer) }
  ocg-layer(nm, zone, on: on, inline: true, parent: parent, printocg: printocg, viewocg: viewocg, exportocg: exportocg)
}

// Contenu masquable SÉCABLE (peut passer à la page suivante) : une seule copie dans le flux, dans le calque, avec le lien de
// bascule autour (une zone par ligne) et des pointillés sous chaque zone quand c'est masqué.
// ```example
// #correction-flow(stroke: (paint: blue, dash: "dotted"))[*Correction.* Un long texte qui peut être coupé par un saut de page et dont chaque ligne est cliquable.]
// ```
// -> content
#let correction-flow(
  // Contenu masquable, éventuellement coupé par un saut de page -> content
  body,
  // Nom de l'OCG ; auto : correction-1, correction-2, ... dans l'ordre d'apparition (un même nom = une
  // seule OCG) -> auto | str
  name: auto,
  // Calque visible à l'ouverture du document -> bool
  on: false,
  // Couleur des pointillés visibles quand le contenu est masqué, si `stroke` n'en donne pas -> color
  c: gray,
  // Trait visible quand le contenu est masqué : n'importe quel trait Typst ; auto : couleur `c` et
  // aspect par défaut -> auto | none | stroke
  stroke: auto,
  // Affiche le trait quand le contenu est masqué -> bool
  cue: true,
  // Nom d'un calque parent : le calque n'est visible que si le parent ET lui sont actifs, et il est
  // rangé sous le parent dans le panneau Calques ; son contenu reste écrit à côté de celui du parent,
  // jamais dedans -> none | str
  parent: none,
  // Calque à l'impression : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always"
  // (forcé imprimé) ou "never" (forcé non imprimé) ; une table donne une valeur par nom, par exemple
  // (solution: "never") ; true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Calque à l'écran, quand le lecteur applique l'état d'affichage (à l'ouverture) : "ifvisible" (rien
  // n'est forcé : le calque suit son état courant), "always" (forcé visible) ou "never" (forcé masqué)
  // ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Calque à l'export (Acrobat : enregistrer en texte ou en image) : "ifvisible" (rien n'est forcé : le
  // calque suit son état courant), "always" (forcé exporté) ou "never" (forcé non exporté) ; une table
  // donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
) = context {
  let k = _corr.get().first() + 1
  _corr.step()
  let nm = if name == auto { "correction-" + str(k) } else { name }
  let zone = if cue and stroke != none { ocg-zone-cue(nm, body, c: c, stroke: stroke) } else { ocg-zone(nm, body) }
  ocg-layer(nm, zone, on: on, parent: parent, printocg: printocg, viewocg: viewocg, exportocg: exportocg)
}

// ------------------------------------------------- trous dans un bloc de code
// Trous dans un bloc de code : chaque partie marquée « @@réponse@@ » devient un `gap`.
// Dans un bloc de code (raw), le texte est littéral : on ne peut pas y appeler `gap()`. On y place donc des MARQUEURS
// autour des parties à cacher ; `code-gap` transforme chaque partie marquée en `gap`. La coloration syntaxique est
// appliquée morceau par morceau (elle ignore le contexte d'une ligne à l'autre).
// ```example
// #code-gap(raw(block: true, lang: "python", "def carre(x):\n    return @@x ** 2@@"))
// ```
// -> content
#let code-gap(
  // Bloc de code (raw) contenant des marqueurs « @@réponse@@ » -> content
  it,
  // Délimiteur placé avant et après chaque réponse (la même chaîne), à choisir absent du code -> str
  marker: "@@",
  // Options transmises à `gap` : name (même nom = un seul calque pour tous les trous), on, c, printocg,
  // viewocg, exportocg, height, baseline -> arguments
  ..gap-args,
  // Options du block dans lequel est placé le code -> dictionary
  block-args:(fill: luma(246), inset: 7pt, radius: 3pt, width: 100%, stroke: 0.4pt + luma(220)),
  // Pour avoir les lignes numérotées -> boolean
  numbers:false,
) = {
  // show raw:set par.line(numbering:"1.")
  let lines = it.text.split("\n")
  block(..block-args, {
    set par(justify: false, leading: 0.55em)
    set par.line(numbering:i => move(dx:1em)[#i.]) if numbers
    for (i, line) in lines.enumerate() {
      for (j, part) in line.split(marker).enumerate() {
        if part == "" { continue }
        if calc.odd(j) {
          gap(raw(part, lang: it.lang), maths: false, height: 1.25em, baseline: 0.25em, ..gap-args)
        } else {
          raw(part, lang: it.lang)
        }
      }
      if i < lines.len() - 1 { linebreak() }
    }
  })
}

// Règle d'affichage : traite automatiquement tous les blocs de code qui contiennent le marqueur (voir `code-gap`).
// ```example
// #show: code-gaps
// #raw(block: true, lang: "python", "def carre(x):\n    return @@x ** 2@@")
// ```
// ```example
// //Marqueur et couleur personnalisés
// #show: code-gaps.with(marker: "§", c: blue)
// ```
// -> content
#let code-gaps(
  // Le document (règle `show:`) -> content
  doc,
  // Délimiteur placé avant et après chaque réponse (la même chaîne), à choisir absent du code -> str
  marker: "@@",
  // Options transmises à `gap` : name, on, c, printocg, viewocg, exportocg, height, baseline ->
  // arguments
  ..gap-args,
) = {
  show raw.where(block: true): it => if it.text.contains(marker) { code-gap(it, marker: marker, ..gap-args) } else { it }
  doc
}

// --------------- Nouveautés

#let _corr-overlay = counter("ocg-corr-overlay")

// Dessine en fin de page (et donc au-dessus du contenu qui suit dans le flux) les
// `correction-ocg` déclarées avec `overlay: true` sur la page courante.
// À placer par exemple dans `#set page(foreground: render-correction-overlays())`.
#let render-correction-overlays() = context {
  let current-page = here().page()
  for it in query(<ocg-corr-overlay>) {
    let d = it.value
    if d.page == current-page {
      let w = d.width
      let content-box = block(width: w, d.body)
      let ht = measure(content-box).height
      place(top + left, dx: d.x, dy: d.y)[
        #block(width: w, height: ht, breakable: false, {
          // débordement de 3 pt en haut et en bas : zone plus facile à viser
          place(top + left, dy: -3pt, ocg-zone(d.nm, box(width: w, height: ht + 6pt)))
          place(top + left, ocg-layer(
            d.nm,
            block(width: w, fill: d.overlay-fill, d.body),
            on: d.on,
            parent: d.parent,
            printocg: d.printocg,
            viewocg: d.viewocg,
            exportocg: d.exportocg,
          ))
        })
      ]
    }
  }
}

// Contenu masquable : la zone réservée (espace blanc) est cliquable, avec un débord de 3 pt en haut et en bas pour la viser
// plus facilement. Le contenu occupe un bloc non sécable ; pour un contenu qui peut passer à la page suivante, voir `correction-flow`.
// Si `overlay: true`, le bloc est positionné à l'endroit de son appel mais rendu au-dessus du texte suivant (via `render-correction-overlays()`).
// ```example
// #correction-ocg[*Correction.* $x^2 - 4 = (x - 2)(x + 2)$]
// ```
// -> content
#let correction-ocg(
  // Contenu masquable -> content
  body,
  // Nom de l'OCG ; auto : correction-1, correction-2, ... dans l'ordre d'apparition (un même nom = une
  // seule OCG) -> auto | str
  name: auto,
  // Calque visible à l'ouverture du document -> bool
  on: false,
  // Nom d'un calque parent : le calque n'est visible que si le parent ET lui sont actifs, et il est
  // rangé sous le parent dans le panneau Calques ; son contenu reste écrit à côté de celui du parent,
  // jamais dedans -> none | str
  parent: none,
  // Calque à l'impression : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always"
  // (forcé imprimé) ou "never" (forcé non imprimé) ; une table donne une valeur par nom, par exemple
  // (solution: "never") ; true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Calque à l'écran, quand le lecteur applique l'état d'affichage (à l'ouverture) : "ifvisible" (rien
  // n'est forcé : le calque suit son état courant), "always" (forcé visible) ou "never" (forcé masqué)
  // ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always /
  // never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Calque à l'export (Acrobat : enregistrer en texte ou en image) : "ifvisible" (rien n'est forcé : le
  // calque suit son état courant), "always" (forcé exporté) ou "never" (forcé non exporté) ; une table
  // donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never ->
  // str | bool | dictionary
  exportocg: "ifvisible",
  // Si true, la correction s'affiche par-dessus le contenu qui suit dans le flux lorsqu'elle est active -> bool
  overlay: false,
  // Couleur de fond utilisée en mode `overlay: true` pour masquer le contenu sous-jacent -> auto | color | none
  fill: auto,
  // coefficient par lequel multiplier la largeur prévue en mode overlay -> float
  width-scale:1,
) = context {
  let k = _corr.get().first() + 1
  _corr.step()
  let nm = if name == auto { "correction-" + str(k) } else { name }

  if overlay {
    let idx = _corr-overlay.get().first() + 1
    _corr-overlay.step()
    let pos = here().position()
    layout(avail => {
      let w = measure(width: avail.width * width-scale, body).width + 0.1pt
      [#metadata((
        idx: idx,
        page: pos.page,
        x: pos.x,
        y: pos.y,
        width: w,
        nm: nm,
        on: on,
        parent: parent,
        printocg: printocg,
        viewocg: viewocg,
        exportocg: exportocg,
        overlay-fill: if page.fill != auto and fill == auto {page.fill} else if fill != auto {fill},
        body: body,
      )) <ocg-corr-overlay>]
    })
  } else {
    layout(avail => {
      let w = measure(width: avail.width, body).width + 0.1pt
      let ht = measure(block(width: w, body)).height
      block(width: w, height: ht, breakable: false, {
        // débordement de 3 pt en haut et en bas : zone plus facile à viser
        place(top + left, dy: -3pt, ocg-zone(nm, box(width: w, height: ht + 6pt)))
        place(top + left, ocg-layer(nm, block(width: w, body), on: on, parent: parent, printocg: printocg, viewocg: viewocg, exportocg: exportocg))
      })
    })
  }
}

// Fait défiler plusieurs contenus (au moins 2) au clic sur la zone : l'espace réservé correspond au plus
// grand bloc, et chaque clic passe au contenu suivant (avec retour au premier en boucle).
// ```example
// #ocg-switch([Cas 1 : $a > 0$], [Cas 2 : $a < 0$], [Cas 3 : $a = 0$])
// ```
// -> content
#let ocg-switch(
  // Contenus à faire défiler (au moins 2) -> ..content
  ..bodies,
  // Préfixe du nom des OCG ; auto : switch-1-a, switch-1-b, ... -> auto | str
  name: auto,
  // Calque parent éventuel transmis à chaque `ocg-layer` -> none | str
  parent: none,
  // Calque à l'impression : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always" (forcé imprimé) ou "never" (forcé non imprimé) ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never -> str | bool | dictionary
  printocg: "ifvisible",
  // Calque à l'écran, quand le lecteur applique l'état d'affichage (à l'ouverture) : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always" (forcé visible) ou "never" (forcé masqué) ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never -> str | bool | dictionary
  viewocg: "ifvisible",
  // Calque à l'export (Acrobat : enregistrer en texte ou en image) : "ifvisible" (rien n'est forcé : le calque suit son état courant), "always" (forcé exporté) ou "never" (forcé non exporté) ; une table donne une valeur par nom, par exemple (solution: "never") ; true / false = always / never -> str | bool | dictionary
  exportocg: "ifvisible",
  // Couleur de fond de chaque calque (utile pour masquer proprement le contenu dessous) -> color | none
  fill: white,
) = context {
  let items = bodies.pos()
  assert(items.len() >= 2, message: "ocg-switch attend au moins 2 contenus.")

  let k = _corr.get().first() + 1
  _corr.step()
  let prefix = if name == auto { "switch-" + str(k) } else { name }

  let names = range(items.len()).map(i => prefix + "-" + str(i + 1))

  layout(avail => {
    let w = avail.width
    let max-ht = 0pt
    let rendered-blocks = ()

    for b in items {
      let mw = measure(width: w, b).width + 0.1pt
      let use-w = calc.min(w, mw)
      let blk = block(width: use-w, b)
      let ht = measure(blk).height
      if ht > max-ht { max-ht = ht }
      rendered-blocks.push((w: use-w, blk: blk))
    }

    let box-w = rendered-blocks.map(rb => rb.w).reduce((a, b) => calc.max(a, b))

    block(width: box-w, height: max-ht, breakable: false, {
      for (i, rb) in rendered-blocks.enumerate() {
        let nm = names.at(i)
        // Premier contenu visible à l'ouverture, suivants masqués
        place(
          top + left,
          ocg-layer(
            nm,
            block(width: box-w, height: max-ht, fill: fill, rb.blk),
            on: i == 0,
            parent: parent,
            printocg: printocg,
            viewocg: viewocg,
            exportocg: exportocg,
          ),
        )
      }

      // Zone cliquable couvrant tout le bloc (avec léger débordement vertical comme correction-ocg)
      place(
        top + left,
        dy: -3pt,
        ocg-step-zone(
          names,
          box(width: box-w, height: max-ht + 6pt),
          mode: "replace",
          loop: true,
        ),
      )
    })
  })
}

// ------------------------------------------------- tableau triable (ocg-sort-table)

#let _sort-n = counter("ocg-sort-table-n")

// Tableau triable par clic sur les en-têtes (équivalent de `ocgtabular` de ocg-p). Une variante du tableau est dessinée
// pour chaque tri possible, chacune dans une OCG, toutes empilées au même endroit ; un clic sur un en-tête affiche la
// variante triée sur cette colonne et masque les autres. Les valeurs d'une même colonne doivent être comparables entre elles
// (nombres avec nombres, textes avec textes). Nécessite ocg.typ et ocgpp.py.
// Sans `toggle-order`, le titre d'une colonne trie par ordre croissant. Avec `toggle-order`, chaque en-tête porte en plus
// deux petites flèches : ▲ (croissant) et ▼ (décroissant), la flèche du tri actif étant mise en évidence. Ce sont deux zones
// distinctes, et non un clic qui inverse le sens, parce que les variantes sont superposées et que les liens d'une variante
// masquée restent cliquables : les liens doivent donc être les mêmes (même position, même cible) dans toutes les variantes, et
// la cible ne peut pas dépendre du tri courant. Avec `reset`, un petit × ajouté à l'en-tête de la dernière colonne ramène au
// tableau tel qu'il était à l'ouverture (ordre initial avec `default: none`, sinon tri par la colonne `default`).
// ```example
// #ocg-sort-table(
//   ("Prénom", "Nom", "Note"),
//   (("Jean", "Dupont", 5), ("Alice", "Martin", 18), ("Zoé", "Bernard", 12), ("Marc", "Alvarez", 9)),
//   name: "notes",
// )
// ```
// ```example
// //Ordre croissant et décroissant, colonne « Nom » triée à l'ouverture, colonnes alignées
// #ocg-sort-table(
//   ("Prénom", "Nom", "Note"),
//   (("Jean", "Dupont", 5), ("Alice", "Martin", 18), ("Zoé", "Bernard", 12), ("Marc", "Alvarez", 9)),
//   name: "notes-2", toggle-order: true, default: 1, align: (left, left, right), inset: 5pt,
// )
// ```
// ```example
// //Ordre initial à l'ouverture, avec un × pour y revenir
// #ocg-sort-table(
//   ("Prénom", "Nom", "Note"),
//   (("Jean", "Dupont", 5), ("Alice", "Martin", 18), ("Zoé", "Bernard", 12), ("Marc", "Alvarez", 9)),
//   name: "notes-3", default: none, reset: true,
// )
// ```
// -> content
#let ocg-sort-table(
  // Titres des colonnes, par exemple ("Prénom", "Nom", "Note") -> array
  headers,
  // Lignes du tableau : une liste de valeurs par ligne, par exemple (("Jean", "Dupont", 5), ...) -> array
  rows,
  // Préfixe des noms des OCG et du groupe générés (lettres, chiffres, - et _) ; auto : « sort-tbl-n », n étant le rang du
  // tableau dans le document -> auto | str
  name: auto,
  // Indices (à partir de 0) des colonnes triables ; auto : toutes -> auto | array
  sortable: auto,
  // Indice de la colonne triée par ordre croissant à l'ouverture ; none : l'ordre initial des lignes -> none | int
  default: 0,
  // Ajoute à chaque en-tête triable les flèches ▲ (croissant) et ▼ (décroissant) pour pouvoir trier dans les deux sens ->
  // bool
  toggle-order: false,
  // Affiche le sens du tri : une flèche sur la colonne active (sans `toggle-order`), ou la flèche active en plus foncé
  // (avec `toggle-order`) -> bool
  sort-indicator: true,
  // Ajoute à l'en-tête de la dernière colonne un petit × qui ramène au tableau tel qu'il était à l'ouverture (ordre initial
  // avec `default: none`, sinon tri par la colonne `default`) ; un contenu remplace le ×, par exemple [↺] -> bool | content
  reset: false,
  // Arguments transmis à `table` (columns, align, stroke, fill, inset...) : ils remplacent les valeurs par défaut (une colonne
  // par titre, filets haut et bas) -> arguments
  ..table-args,
) = context {
  let n-cols = headers.len()
  let sort-cols = if sortable == auto { range(n-cols) } else { sortable }
  assert(default == none or default in sort-cols,
    message: "ocg-sort-table : `default` doit être une colonne triable (ou none)")
  assert(rows.all(r => r.len() == n-cols),
    message: "ocg-sort-table : chaque ligne doit avoir autant de valeurs que de titres")

  let base = if name == auto { "sort-tbl-" + str(_sort-n.get().first() + 1) } else { name }
  _sort-n.step()
  let grp = base + "-grp"
  let layer(c, dir) = base + "-" + str(c) + "-" + dir

  // États possibles : (colonne ou none, sens "asc" ou "desc"), dans l'ordre d'apparition
  let states = ()
  if default == none { states.push((col: none, dir: "none")) }
  for c in sort-cols {
    states.push((col: c, dir: "asc"))
    if toggle-order { states.push((col: c, dir: "desc")) }
  }
  let layer-of(s) = if s.col == none { base + "-none" } else { layer(s.col, s.dir) }
  let initial = if default == none { (col: none, dir: "none") } else { (col: default, dir: "asc") }

  let variant(s) = {
    let sorted-rows = if s.col == none { rows } else {
      let sorted = rows.sorted(key: r => r.at(s.col))
      if s.dir == "desc" { sorted.rev() } else { sorted }
    }

    let cell(c) = {
      let title = headers.at(c)
      if c not in sort-cols { return strong(title) }
      let active = s.col == c
      if not toggle-order {
        // un seul sens : le lien mène à « croissant » dans toutes les variantes ; la place du ▲ est réservée (invisible quand
        // la colonne n'est pas active) pour que la mise en page, donc les liens, soient identiques dans toutes les variantes
        let shown = if sort-indicator { [#title #text(size: 0.75em, if active { [▲] } else { hide[▲] })] } else { title }
        return ocg-cycle(grp, layer(c, "asc"), strong(shown))
      }
      // deux zones fixes par en-tête (même taille et même cible dans toutes les variantes) : le titre et ▲ mènent à
      // « croissant », ▼ à « décroissant »
      let arrow(glyph, dir) = box(width: 0.9em, align(center, text(
        size: 0.75em,
        fill: if sort-indicator and not (active and s.dir == dir) { luma(170) } else { black },
        glyph,
      )))
      [#ocg-cycle(grp, layer(c, "asc"), strong(title))#h(0.3em)#ocg-cycle(grp, layer(c, "asc"), arrow([▲], "asc"))#ocg-cycle(grp, layer(c, "desc"), arrow([▼], "desc"))]
    }

    // × de retour à l'état d'ouverture dans l'en-tête de la dernière colonne : même position et même cible dans toutes les
    // variantes ; grisé quand on y est déjà
    let header(c) = if reset != false and c == n-cols - 1 {
      let at-start = s.col == initial.col and s.dir == initial.dir
      let mark = if reset == true { [×] } else { reset }
      [#cell(c)#h(0.4em)#ocg-cycle(grp, layer-of(initial), text(
        size: 0.9em,
        fill: if sort-indicator and at-start { luma(170) } else { black },
        mark,
      ))]
    } else { cell(c) }

    let args = (
      columns: n-cols,
      stroke: (x, y) => if y == 0 { (top: 1pt, bottom: 0.6pt) } else if y == sorted-rows.len() { (bottom: 1pt) } else { none },
    ) + table-args.named()
    table(
      ..args,
      ..range(n-cols).map(header),
      ..sorted-rows.flatten().map(v => [#v]),
    )
  }

  // toutes les variantes ont la même taille : celle de la plus grande, mesurée à la largeur disponible (colonnes en fr)
  layout(size => {
    let variants = states.map(variant)
    let sizes = variants.map(v => measure(v, width: size.width))
    box(width: calc.max(..sizes.map(m => m.width)), height: calc.max(..sizes.map(m => m.height)), {
      // tous les états dans le groupe, y compris l'ordre initial (`default: none`) qu'aucun en-tête ne vise : sans cela
      // `ocg-cycle` ne le masquerait jamais et il resterait superposé au tableau trié
      ocg-radio(..states.map(layer-of), group: grp)
      for (i, s) in states.enumerate() {
        let on = if default == none { s.col == none } else { s.col == default and s.dir == "asc" }
        place(top + left, ocg-layer(layer-of(s), on: on, variants.at(i)))
      }
    })
  })
}

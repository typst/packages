// annot.typ — annotations PDF pour Typst, à combiner avec ocgpp.py (paquet millefeuille)
//
// Principe : comme ocg.typ, chaque annotation est écrite par un lien « marqueur » (adresse « annot-… ») posé sur un contenu
// ; ocgpp.py remplace ensuite ce lien, à la même position, par une vraie annotation PDF. Typst n'écrit nativement
// que des annotations de lien : sans le post-processeur, les marqueurs ne font rien.
//
// Fonctions :
//   annot-note(texte)             note (bulle) : icône « Note » dont le texte s'ouvre au clic, à la position du texte ou
//                                 attachée à un contenu (body:) ; side: "left" | "right" la range dans la marge
//   annot-highlight(contenu)      surlignage, soulignement, barré ou ondulé du contenu (kind:), avec commentaire facultatif
//                                 (note:) ; le contenu peut passer à la ligne
//   annot-attach(chemin)          joint un fichier au PDF (pdf.attach) ET crée dans le corps du document un bouton qui y donne
//                                 accès (annotation « pièce jointe » posée sur le bouton)
//
// Le texte des notes est du texte brut (pas de mise en forme ni de formule). Les notes et marquages sont de vraies annotations :
// le lecteur peut les lire, les modifier ou les supprimer, et les voit dans son panneau de commentaires.

#let _annot-n = counter("annot-n")

// Texte encodé en pourcentage (UTF-8), pour l'écrire dans l'adresse d'un lien marqueur.
#let _enc(t) = {
  let safe = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~"
  array(bytes(t)).map(b => if b < 128 and safe.contains(str.from-unicode(b)) { str.from-unicode(b) } else {
    "%" + (if b < 16 { "0" } else { "" }) + upper(str(b, base: 16))
  }).join("")
}

// Couleur au format RRGGBB.
#let _hex(c) = rgb(c).to-hex().slice(1, 7)

// Lien marqueur « annot-<genre>:clé=valeur&… » (les valeurs sont encodées) posé sur `body`.
#let _marker(kind, params, body) = context {
  let n = _annot-n.get().first() + 1
  _annot-n.step()
  let pairs = params.pairs().filter(((k, v)) => v != none).map(((k, v)) => k + "=" + _enc(str(v)))
  link("annot-" + kind + ":id=" + str(n) + if pairs.len() > 0 { "&" + pairs.join("&") } else { "" }, body)
}

// Note (bulle) : une icône que le lecteur ouvre pour lire le texte. Sans `body`, l'icône est posée au point d'insertion ;
// avec `body`, elle est posée au début de ce contenu (qui reste affiché tel quel). Le texte est du texte brut.
// Nécessite annot.typ et ocgpp.py.
// ```example
// Vérifier ce calcul. #annot-note("Refaire le calcul avec la valeur exacte.", title: "Prof")
// ```
// ```example
// //Note attachée à un contenu, rangée dans la marge de droite et ouverte à l'ouverture du document
// #annot-note("Attention au signe !", body: [$x = -3$], side: "right", icon: "Comment", color: red, open: true)
// ```
// -> content
#let annot-note(
  // Texte de la note (texte brut) -> str
  message,
  // Contenu auquel la note est attachée ; none : la note est posée au point d'insertion -> none | content
  body: none,
  // Titre de la note (auteur affiché par le lecteur) -> none | str
  title: none,
  // Icône : "Note", "Comment", "Help", "Insert", "Key", "NewParagraph" ou "Paragraph" -> str
  icon: "Note",
  // Couleur de l'icône -> color
  color: yellow,
  // Note ouverte à l'ouverture du document -> bool
  open: false,
  // Rangée dans la marge (l'icône garde la hauteur du texte) : none (au point d'insertion), "left" ou "right" ->
  // none | str
  side: none,
  // Note imprimée avec la page (par défaut non : une note est un commentaire) -> bool
  print: false,
) = {
  assert(side in (none, "left", "right"), message: "annot-note : side doit valoir none, \"left\" ou \"right\"")
  _marker("note", (
    msg: message, title: title, icon: icon, c: _hex(color), open: if open { 1 } else { 0 },
    side: side, print: if print { 1 } else { 0 },
  ), if body == none { box(width: 1pt, height: 1pt) } else { body })
}

// Surlignage, soulignement, barré ou ondulé du contenu. Le contenu peut passer à la ligne (une zone par ligne). Avec
// `note`, le commentaire s'ouvre au clic sur le texte marqué. Nécessite annot.typ et ocgpp.py.
// ```example
// Le résultat est #annot-highlight(note: "À justifier.")[un nombre entier] positif.
// ```
// ```example
// //Soulignement rouge et trait ondulé
// #annot-highlight(kind: "underline", color: red)[souligné] et #annot-highlight(kind: "squiggly", color: blue)[ondulé]
// ```
// -> content
#let annot-highlight(
  // Contenu à marquer -> content
  body,
  // Commentaire affiché par le lecteur (texte brut) -> none | str
  note: none,
  // Genre : "highlight" (surlignage), "underline", "strikeout" (barré) ou "squiggly" (ondulé) -> str
  kind: "highlight",
  // Couleur du marquage -> color
  color: yellow,
  // Titre du commentaire (auteur affiché par le lecteur) -> none | str
  title: none,
  // Opacité du marquage, de 0 à 1 ; auto : celle du lecteur -> auto | float
  opacity: auto,
  // Marquage imprimé avec la page -> bool
  print: true,
) = {
  assert(kind in ("highlight", "underline", "strikeout", "squiggly"),
    message: "annot-highlight : kind doit valoir \"highlight\", \"underline\", \"strikeout\" ou \"squiggly\"")
  _marker("hl", (
    kind: kind, msg: note, title: title, c: _hex(color), op: if opacity == auto { none } else { opacity },
    print: if print { 1 } else { 0 },
  ), body)
}

// Joint un fichier au PDF (comme `pdf.attach`) et crée dans le corps du document un bouton qui y donne accès : une
// annotation « pièce jointe » est posée exactement sur le bouton, sans icône propre ; le fichier n'est écrit qu'une fois.
// Selon le lecteur, un clic (ou un double-clic) sur le bouton propose d'ouvrir ou d'enregistrer le fichier.
// Le bouton par défaut est un petit cadre gris « ↓ nom du fichier » ; `label` change son texte, `fill`, `stroke`, `inset` et
// `radius` son aspect, et `body` le remplace entièrement (n'importe quel contenu : image, texte...). Nécessite annot.typ
// et ocgpp.py ; le fichier doit exister dans le projet.
// ```example
// Les données : #annot-attach("data.csv", description: "Mesures")
// ```
// ```example
// //Bouton personnalisé, et deuxième bouton vers le même fichier
// #annot-attach("data.csv", label: [Télécharger les mesures], fill: blue.lighten(85%), stroke: 0.6pt + blue, radius: 4pt)
// #annot-attach("data.csv", embed: false, body: underline[ou ici])
// ```
// -> content
#let annot-attach(
  // Chemin du fichier (comme pour `pdf.attach`) ; Typst le range dans le PDF sous son chemin depuis la racine du projet,
  // par exemple « dossier/data.csv », et le post-processeur le retrouve par la fin du chemin -> str
  path,
  // Contenu du fichier ; auto : lu depuis `path` -> auto | bytes
  data: auto,
  // Contenu du bouton ; auto : le bouton par défaut -> auto | content
  body: auto,
  // Texte du bouton par défaut ; auto : le nom du fichier -> auto | content
  label: auto,
  // Description du fichier joint -> none | str
  description: none,
  // Relation du fichier avec le document (voir pdf.attach) ; auto : celle de Typst -> auto | none | str
  relationship: auto,
  // Type MIME du fichier ; auto : celui de Typst -> auto | none | str
  mime-type: auto,
  // Joint le fichier ; false : bouton seul vers un fichier déjà joint (par un autre bouton ou par pdf.attach) -> bool
  embed: true,
  // Fond du bouton par défaut -> none | color
  fill: luma(245),
  // Cadre du bouton par défaut -> none | stroke
  stroke: 0.5pt + luma(130),
  // Marges intérieures du bouton par défaut -> length | dictionary
  inset: (x: 5pt, y: 2.5pt),
  // Rayon des coins du bouton par défaut -> length
  radius: 3pt,
) = {
  if embed {
    let opts = (:)
    if relationship != auto { opts.insert("relationship", relationship) }
    if mime-type != auto { opts.insert("mime-type", mime-type) }
    if description != none { opts.insert("description", description) }
    if data == auto { pdf.attach(path, ..opts) } else { pdf.attach(path, data, ..opts) }
  }
  let shown = if body != auto { body } else {
    let name = path.split("/").last()
    box(fill: fill, stroke: stroke, inset: inset, radius: radius, outset: (y: 0.5pt),
      [#sym.arrow.b #h(0.25em) #if label == auto { name } else { label }])
  }
  _marker("attach", (name: path, msg: description), shown)
}

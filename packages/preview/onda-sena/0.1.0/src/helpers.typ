// Helpers internos (privados) para onda-sena

#let sena-verde = rgb("#39A900")
#let sena-gris-icono = rgb("#595959")

#let default-logo-verde = image("assets/sena-logo-verde.svg", height: 55pt)
#let default-logo-blanco = image("assets/sena-logo-blanco.svg", height: 55pt)
#let default-escudo = image("assets/escudo-colombia.png", height: 42pt)

#let render-marca(marca, max-w: 155pt, max-h: 58pt) = {
  if marca == none { none } else {
    set image(width: auto, height: max-h, fit: "contain")
    box(width: max-w, height: max-h, align(right + bottom, marca))
  }
}

#let render-logo(logo, height) = {
  set image(width: auto, height: height, fit: "contain")
  logo
}

#let redes-sena(
  blanco: false,
  web: "www.sena.edu.co",
  usuario: "@SENAComunica",
  usa-x: false,
  separacion-web: 20pt,
) = {
  let carpeta = if blanco { "assets/icons/white" } else { "assets/icons/gray" }
  let color-txt = if blanco { white } else { sena-gris-icono }
  let color-web = if blanco { white } else { sena-verde }
  let icono-tw = if usa-x { "x" } else { "twitter" }
  let tam = 14pt

  grid(
    columns: (auto, auto),
    column-gutter: separacion-web,
    align: (left + horizon, left + horizon),
    stack(
      dir: ttb,
      spacing: 4.5pt,
      stack(
        dir: ltr,
        spacing: 8pt,
        image(carpeta + "/instagram.svg", width: tam, height: tam),
        image(carpeta + "/facebook.svg", width: tam, height: tam),
        image(carpeta + "/" + icono-tw + ".svg", width: tam, height: tam),
        image(carpeta + "/youtube.svg", width: tam, height: tam),
        image(carpeta + "/linkedin.svg", width: tam, height: tam),
      ),
      text(
        size: 8.5pt,
        weight: "semibold",
        fill: color-txt,
        tracking: 0.9pt,
        usuario,
      ),
    ),
    text(
      size: 9.5pt,
      weight: "semibold",
      fill: color-web,
      tracking: 0.8pt,
      web,
    ),
  )
}

#let icono-imagen(color: rgb("#7A7A7A"), size: 32pt) = {
  box(
    width: size,
    height: size * 0.8,
    stroke: 1.5pt + color,
    radius: 3pt,
    inset: 0pt,
    place(top + left, dx: size * 0.18, dy: size * 0.16, circle(radius: size * 0.08, fill: color)) +
    place(
      bottom + left,
      polygon(
        fill: color,
        (size * 0.08, size * 0.72),
        (size * 0.34, size * 0.38),
        (size * 0.56, size * 0.62),
        (size * 0.72, size * 0.44),
        (size * 0.92, size * 0.72),
      ),
    ),
  )
}

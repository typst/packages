// =============================================================================
// onda-sena — Plantilla de Diapositivas SENA (GC-F-004v.08)
// Formato panorámico 16:9 (960 × 540 pt) — 100 % vectorial
// Tipografía recomendada: Work Sans (integrada en typst.app)
// =============================================================================

// --- Paleta oficial y de plantilla -------------------------------------------
#let sena-verde = rgb("#39A900")
#let sena-verde-oscuro = rgb("#2E8700")
#let sena-gris-oscuro = rgb("#4D4D4D")
#let sena-titulo-oscuro = rgb("#3F3F3F")
#let sena-barra-gris = rgb("#D9D9D9")
#let sena-gris-borde = rgb("#D9D9D9")
#let sena-gris-icono = rgb("#595959")
#let sena-gris-suave = rgb("#7A7A7A")
#let sena-tab-claro = rgb("#F2F2F2")
#let sena-texto = rgb("#141414")
#let sena-placeholder-bg = rgb("#F4F5F3")
#let sena-placeholder-borde = rgb("#B9C4B3")

// --- Dimensiones 16:9 --------------------------------------------------------
#let slide-w = 960pt
#let slide-h = 540pt

// --- Assets por defecto (resueltos dentro del paquete) -----------------------
#let _default-logo-verde = image("assets/sena-logo-verde.svg", height: 55pt)
#let _default-logo-blanco = image("assets/sena-logo-blanco.svg", height: 55pt)
#let _default-escudo = image("assets/escudo-colombia.png", height: 42pt)

// --- Helpers internos --------------------------------------------------------
#let _render-marca(marca, max-w: 155pt, max-h: 58pt) = {
  if marca == none { none } else {
    set image(width: auto, height: max-h, fit: "contain")
    box(width: max-w, height: max-h, align(right + bottom, marca))
  }
}

#let _render-logo(logo, height) = {
  set image(width: auto, height: height, fit: "contain")
  logo
}

#let _redes-sena(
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

#let _icono-imagen(color: sena-gris-suave, size: 32pt) = {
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

// =============================================================================
// Helpers públicos reutilizables
// =============================================================================

/// Recuadro limpio para indicar un espacio de imagen en cualquier diapositiva.
#let placeholder-imagen(
  etiqueta: "Espacio para imagen",
  subetiqueta: none,
  ancho: 100%,
  alto: 100%,
  oscuro: false,
) = {
  let bg = if oscuro { rgb(255, 255, 255, 18%) } else { sena-placeholder-bg }
  let brd = if oscuro { rgb(255, 255, 255, 55%) } else { sena-placeholder-borde }
  let fg = if oscuro { white } else { sena-gris-suave }

  rect(
    width: ancho,
    height: alto,
    fill: bg,
    stroke: (paint: brd, thickness: 1.1pt, dash: "dashed"),
    inset: 18pt,
    align(center + horizon)[
      #stack(
        dir: ttb,
        spacing: 10pt,
        align(center, _icono-imagen(color: fg, size: 34pt)),
        text(size: 13pt, weight: "medium", fill: fg, etiqueta),
        ..if subetiqueta != none {
          (text(size: 10pt, fill: fg.transparentize(25%), subetiqueta),)
        } else { () },
      )
    ],
  )
}

/// Recuadro guía para indicar la ubicación de una marca externa (≤ tamaño SENA).
#let placeholder-marca(etiqueta: "Marca externa", blanco: false) = {
  let fg = if blanco { white } else { sena-texto }
  rect(
    width: 155pt,
    height: 54pt,
    fill: none,
    stroke: 0.9pt + fg,
    align(center + horizon, text(size: 11pt, weight: "regular", fill: fg, etiqueta)),
  )
}

// =============================================================================
// Inicialización del mazo (`#show: sena-deck.with(...)`)
// =============================================================================
#let sena-deck(
  titulo: "Presentación SENA",
  autor: "",
  fuente: ("Work Sans", "Liberation Sans", "DejaVu Sans"),
  tamano-base: 16pt,
  doc,
) = {
  set document(title: titulo, author: autor)
  set page(
    width: slide-w,
    height: slide-h,
    margin: 0pt,
    fill: white,
  )
  set text(
    font: fuente,
    size: tamano-base,
    fill: sena-texto,
    lang: "es",
    region: "CO",
  )
  set par(leading: 0.62em, spacing: 0.85em)
  set list(
    marker: text(fill: sena-verde, weight: "bold", "▸"),
    indent: 2pt,
    body-indent: 9pt,
    spacing: 0.7em,
  )
  set enum(
    numbering: n => text(fill: sena-verde, weight: "bold", [#n.]),
    indent: 2pt,
    body-indent: 9pt,
    spacing: 0.7em,
  )
  doc
}

// =============================================================================
// 1. PORTADA ESTÁNDAR (Diapositiva 1 / 17)
// =============================================================================
#let portada(
  titulo: none,
  subtitulo: none,
  metadatos: none,
  codigo-formato: "GC-F-004v.08",
  mostrar-codigo: true,
  mostrar-redes: true,
  web: "www.sena.edu.co",
  usuario-redes: "@SENAComunica",
  usa-x: false,
  marca-externa: none,
  logo: _default-logo-verde,
  primera: false,
) = {
  if not primera { pagebreak() }

  place(top + left, image("assets/bg-frame.svg", width: slide-w, height: slide-h, fit: "cover"))

  if mostrar-codigo and codigo-formato != none {
    place(
      top + right,
      dx: -12pt,
      dy: 46pt,
      rotate(
        -90deg,
        origin: top + right,
        text(size: 8.5pt, fill: sena-gris-suave, tracking: 0.4pt, codigo-formato),
      ),
    )
  }

  let card-x = 60pt
  let card-y = 59pt
  let card-w = slide-w - 2 * card-x
  let card-h = slide-h - 2 * card-y

  place(
    top + left,
    dx: card-x,
    dy: card-y,
    rect(width: card-w, height: card-h, fill: white, inset: 0pt)[
      #place(top + left, dx: 30pt, dy: 28pt, _render-logo(logo, 76pt))

      #if titulo != none or subtitulo != none or metadatos != none {
        place(
          top + left,
          dx: 30pt,
          dy: 136pt,
          box(width: if marca-externa != none { 520pt } else { 730pt })[
            #if titulo != none {
              text(
                size: 40pt,
                weight: "bold",
                fill: sena-titulo-oscuro,
                hyphenate: false,
                {
                  set par(leading: 0.28em)
                  titulo
                },
              )
            }
            #if subtitulo != none {
              v(14pt)
              line(length: 68pt, stroke: 2pt + sena-verde)
              v(10pt)
              text(size: 16pt, weight: "regular", fill: sena-gris-oscuro, subtitulo)
            }
            #if metadatos != none {
              v(14pt)
              text(size: 11.5pt, fill: sena-gris-suave, metadatos)
            }
          ],
        )
      }

      #if mostrar-redes {
        place(
          bottom + left,
          dx: 30pt,
          dy: -24pt,
          _redes-sena(blanco: false, web: web, usuario: usuario-redes, usa-x: usa-x),
        )
      }

      #if marca-externa != none {
        place(
          bottom + right,
          dx: -30pt,
          dy: -24pt,
          _render-marca(marca-externa, max-w: 170pt, max-h: 64pt),
        )
      }
    ],
  )
}

// =============================================================================
// 2. PORTADA CON GOBIERNO NACIONAL / MINISTERIO DEL TRABAJO (Diapositiva 9)
// =============================================================================
#let portada-mintrabajo(
  titulo: [Título\ presentación],
  subtitulo: none,
  metadatos: none,
  entidad: "MINISTERIO DEL TRABAJO",
  codigo-formato: "GC-F-004v.08",
  mostrar-codigo: true,
  mostrar-redes: true,
  web: "www.sena.edu.co",
  usuario-redes: "@SENAComunica",
  usa-x: false,
  escudo: _default-escudo,
  logo: _default-logo-verde,
  primera: false,
) = {
  if not primera { pagebreak() }

  place(top + left, image("assets/bg-frame.svg", width: slide-w, height: slide-h, fit: "cover"))

  if mostrar-codigo and codigo-formato != none {
    place(
      top + right,
      dx: -12pt,
      dy: 46pt,
      rotate(
        -90deg,
        origin: top + right,
        text(size: 8.5pt, fill: sena-gris-suave, tracking: 0.4pt, codigo-formato),
      ),
    )
  }

  let card-x = 60pt
  let card-y = 59pt
  let card-w = slide-w - 2 * card-x
  let card-h = slide-h - 2 * card-y

  place(
    top + left,
    dx: card-x,
    dy: card-y,
    rect(width: card-w, height: card-h, fill: white, inset: 0pt)[
      #place(
        top + left,
        dx: 30pt,
        dy: 158pt,
        box(width: 610pt)[
          #text(
            size: 46pt,
            weight: "bold",
            fill: sena-titulo-oscuro,
            hyphenate: false,
            {
              set par(leading: 0.24em)
              titulo
            },
          )
          #if subtitulo != none {
            v(14pt)
            text(size: 16pt, fill: sena-gris-oscuro, subtitulo)
          }
          #if metadatos != none {
            v(10pt)
            text(size: 11.5pt, fill: sena-gris-suave, metadatos)
          }
        ],
      )

      #if mostrar-redes {
        place(
          bottom + left,
          dx: 30pt,
          dy: -24pt,
          _redes-sena(blanco: false, web: web, usuario: usuario-redes, usa-x: usa-x),
        )
      }

      #place(bottom + right, dx: -30pt, dy: -22pt, _render-logo(logo, 76pt))
    ],
  )

  place(
    top + left,
    dx: 0pt,
    dy: 98pt,
    rect(
      width: 325pt,
      height: 57pt,
      fill: sena-tab-claro,
      inset: (left: 14pt, right: 18pt, y: 6pt),
      align(left + horizon)[
        #grid(
          columns: (auto, 1fr),
          column-gutter: 12pt,
          align: (center + horizon, left + horizon),
          _render-logo(escudo, 42pt),
          text(
            size: 13pt,
            weight: "bold",
            fill: sena-gris-oscuro,
            tracking: 0.3pt,
            entidad,
          ),
        )
      ],
    ),
  )
}

// =============================================================================
// 3. SEPARADOR DE SECCIÓN / TÍTULO CENTRADO (Diapositiva 2 / 10)
// =============================================================================
#let separador(
  titulo,
  descripcion: none,
  logo: _default-logo-verde,
) = {
  pagebreak()
  place(top + left, image("assets/bg-light.svg", width: slide-w, height: slide-h, fit: "cover"))
  place(top + right, dx: -32pt, dy: 28pt, _render-logo(logo, 55pt))

  place(
    center + horizon,
    box(width: 700pt)[
      #align(center)[
        #text(size: 52pt, weight: "regular", fill: black, hyphenate: false, {
          set par(leading: 0.28em)
          titulo
        })
        #v(14pt)
        #line(length: 76pt, stroke: 1.5pt + sena-verde)
        #if descripcion != none {
          v(14pt)
          box(width: 440pt, text(size: 16pt, weight: "regular", fill: sena-texto, par(leading: 0.65em, descripcion)))
        }
      ]
    ],
  )
}

// =============================================================================
// 4. SPLIT: TEXTO + IMAGEN 50/50 (Diapositiva 3 / 11 / 18)
// =============================================================================
/// `imagen` recibe contenido (por ejemplo `image("foto.jpg")`) o `none` para mostrar
/// el marcador limpio. No se aceptan rutas como texto porque los paquetes Typst
/// solo acceden a archivos dentro de su propio directorio.
#let split-imagen(
  titulo,
  cuerpo,
  imagen: none,
  placeholder-texto: "Espacio para imagen",
  placeholder-subtexto: "Pasa imagen: image(\"tu-foto.jpg\")",
  ancho-imagen: 50%,
  fit-imagen: "cover",
  pie-imagen: none,
) = {
  pagebreak()
  let ancho-izq = 100% - ancho-imagen
  let w-izq = slide-w * (ancho-izq / 100%)
  let w-der = slide-w - w-izq

  place(top + left, image("assets/bg-light-half.svg", width: w-izq, height: slide-h, fit: "cover"))

  place(
    top + left,
    dx: 0pt,
    dy: 0pt,
    box(width: w-izq, height: slide-h)[
      #let title-y = 196pt
      #place(
        top + left,
        dx: 44pt,
        dy: title-y + 9pt,
        rect(width: w-izq - 140pt, height: 26pt, fill: sena-barra-gris),
      )
      #place(
        top + left,
        dx: 48pt,
        dy: title-y - 12pt,
        box(width: w-izq - 84pt)[
          #text(
            size: 38pt,
            weight: "regular",
            fill: sena-verde,
            hyphenate: false,
            {
              set par(leading: 0.30em)
              titulo
            },
          )
        ],
      )
      #place(
        top + left,
        dx: 48pt,
        dy: title-y + 62pt,
        box(width: w-izq - 96pt)[
          #set text(size: 14.5pt, fill: sena-texto)
          #set par(leading: 0.65em, spacing: 0.75em)
          #cuerpo
        ],
      )
    ],
  )

  place(
    top + right,
    dx: 0pt,
    dy: 0pt,
    box(width: w-der, height: slide-h)[
      #if imagen == none {
        rect(
          width: 100%,
          height: 100%,
          fill: sena-placeholder-bg,
          inset: 22pt,
          placeholder-imagen(
            etiqueta: placeholder-texto,
            subetiqueta: placeholder-subtexto,
            ancho: 100%,
            alto: 100%,
          ),
        )
      } else {
        set image(width: 100%, height: 100%, fit: fit-imagen)
        imagen
      }
      #if pie-imagen != none {
        place(
          bottom + left,
          rect(
            width: 100%,
            fill: rgb(0, 0, 0, 52%),
            inset: (x: 16pt, y: 8pt),
            text(size: 9.5pt, fill: white, pie-imagen),
          ),
        )
      }
    ],
  )
}

// =============================================================================
// 5. CONTENIDO EN FONDO BLANCO (Diapositiva 4 / 12 / 19)
// =============================================================================
#let contenido(
  titulo,
  cuerpo,
  tamano-titulo: 36pt,
  tamano-texto: 16pt,
  marca-externa: none,
  margen-x: 45pt,
  pie: none,
  logo: _default-logo-verde,
) = {
  pagebreak()
  place(top + left, image("assets/bg-light.svg", width: slide-w, height: slide-h, fit: "cover"))
  place(top + right, dx: -32pt, dy: 28pt, _render-logo(logo, 55pt))

  place(
    top + left,
    dx: margen-x,
    dy: 38pt,
    box(width: slide-w - margen-x - 130pt)[
      #text(size: tamano-titulo, weight: "regular", fill: black, hyphenate: false, titulo)
    ],
  )

  let bottom-reserve = if marca-externa != none { 96pt } else if pie != none { 48pt } else { 36pt }
  place(
    top + left,
    dx: margen-x,
    dy: 108pt,
    box(width: slide-w - 2 * margen-x, height: slide-h - 108pt - bottom-reserve)[
      #set text(size: tamano-texto, fill: sena-texto)
      #cuerpo
    ],
  )

  if pie != none {
    place(
      bottom + left,
      dx: margen-x,
      dy: -20pt,
      text(size: 9.5pt, fill: sena-gris-suave, pie),
    )
  }

  if marca-externa != none {
    place(bottom + right, dx: -margen-x, dy: -28pt, _render-marca(marca-externa))
  }
}

// =============================================================================
// 6. TABLA CON CABECERA VERDE (Diapositiva 5 / 13 / 20)
// =============================================================================
#let tabla-sena(
  titulo,
  encabezados,
  filas,
  col-widths: auto,
  align-cols: center,
  tamano-tabla: 11.5pt,
  padding-celda: (x: 8pt, y: 9pt),
  nota: none,
  marca-externa: none,
  logo: _default-logo-blanco,
) = {
  pagebreak()
  let band-h = 114pt

  place(top + left, rect(width: slide-w, height: band-h, fill: sena-verde))
  place(top + right, dx: -32pt, dy: 28pt, _render-logo(logo, 55pt))
  place(
    top + left,
    dx: 45pt,
    dy: 38pt,
    box(width: slide-w - 175pt)[
      #text(size: 36pt, weight: "regular", fill: white, hyphenate: false, titulo)
    ],
  )

  let table-w = if marca-externa != none { 615pt } else { 710pt }
  let table-x = if marca-externa != none { 64pt } else { (slide-w - table-w) / 2 }
  let table-y = if marca-externa != none { 160pt } else { 172pt }
  let n-cols = encabezados.len()
  let widths = if col-widths == auto { (1fr,) * n-cols } else { col-widths }

  place(
    top + left,
    dx: table-x,
    dy: table-y,
    box(width: table-w)[
      #set text(size: tamano-tabla)
      #table(
        columns: widths,
        align: align-cols + horizon,
        inset: padding-celda,
        stroke: 0.6pt + sena-gris-borde,
        fill: (_, y) => if y == 0 { sena-gris-oscuro } else { white },
        table.header(
          ..encabezados.map(h => text(weight: "bold", fill: white, h)),
        ),
        ..filas.flatten().map(c => text(fill: sena-gris-oscuro, c)),
      )
      #if nota != none {
        v(8pt)
        text(size: 9.5pt, fill: sena-gris-suave, nota)
      }
    ],
  )

  if marca-externa != none {
    place(bottom + right, dx: -45pt, dy: -28pt, _render-marca(marca-externa))
  }
}

// =============================================================================
// 7. CONTENIDO EN FONDO VERDE (Diapositiva 6 / 14 / 21)
// =============================================================================
#let contenido-verde(
  titulo,
  cuerpo,
  tamano-titulo: 36pt,
  tamano-texto: 16.5pt,
  marca-externa: none,
  margen-x: 45pt,
  logo: _default-logo-blanco,
) = {
  pagebreak()
  place(top + left, image("assets/bg-green.svg", width: slide-w, height: slide-h, fit: "cover"))
  place(top + right, dx: -32pt, dy: 28pt, _render-logo(logo, 55pt))

  place(
    top + left,
    dx: margen-x,
    dy: 38pt,
    box(width: slide-w - margen-x - 130pt)[
      #text(size: tamano-titulo, weight: "regular", fill: white, hyphenate: false, titulo)
    ],
  )

  let bottom-reserve = if marca-externa != none { 100pt } else { 42pt }
  place(
    top + left,
    dx: margen-x,
    dy: 116pt,
    box(width: slide-w - 2 * margen-x, height: slide-h - 116pt - bottom-reserve)[
      #set text(size: tamano-texto, fill: white)
      #set list(marker: text(fill: white, weight: "bold", "▸"))
      #set enum(numbering: n => text(fill: white, weight: "bold", [#n.]))
      #cuerpo
    ],
  )

  if marca-externa != none {
    place(bottom + right, dx: -margen-x, dy: -28pt, _render-marca(marca-externa))
  }
}

// =============================================================================
// 8. DIAPOSITIVA DE CIERRE / GRACIAS (Diapositiva 7 / 15 / 22)
// =============================================================================
#let gracias(
  texto: "GRACIAS",
  linea-ciudadano: "01 8000 910270",
  linea-empresario: "01 8000 910682",
  web: "www.sena.edu.co",
  usuario-redes: "@SENAComunica",
  mostrar-lineas: true,
  mostrar-redes: true,
  usa-x: false,
  mensaje-extra: none,
  logo: _default-logo-blanco,
) = {
  pagebreak()
  place(top + left, image("assets/bg-green.svg", width: slide-w, height: slide-h, fit: "cover"))

  place(
    center + horizon,
    dy: -16pt,
    stack(
      dir: ttb,
      spacing: 42pt,
      align(center, _render-logo(logo, 74pt)),
      align(
        center,
        text(
          size: 38pt,
          weight: "semibold",
          fill: white,
          tracking: 12pt,
          texto,
        ),
      ),
      ..if mensaje-extra != none {
        (align(center, text(size: 13pt, fill: rgb(255, 255, 255, 88%), mensaje-extra)),)
      } else { () },
    ),
  )

  if mostrar-lineas {
    place(
      bottom + left,
      dx: 92pt,
      dy: -74pt,
      stack(
        dir: ttb,
        spacing: 5pt,
        text(size: 10.5pt, fill: white, tracking: 0.35pt)[Línea de atención al ciudadano: #linea-ciudadano],
        text(size: 10.5pt, fill: white, tracking: 0.35pt)[Línea de atención al empresario: #linea-empresario],
      ),
    )
  }

  if mostrar-redes {
    place(
      bottom + right,
      dx: -92pt,
      dy: -70pt,
      _redes-sena(blanco: true, web: web, usuario: usuario-redes, usa-x: usa-x),
    )
  }
}

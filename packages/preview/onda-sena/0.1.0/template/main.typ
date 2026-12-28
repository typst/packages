#import "@preview/onda-sena:0.1.0": *

#show: sena-deck.with(
  titulo: "Presentación SENA",
  autor: "Tu nombre",
)

// 1. Portada estándar (GC-F-004v.08)
#portada(
  primera: true,
  titulo: [Título de la presentación],
  subtitulo: [Subtítulo o descripción breve del proyecto],
  metadatos: [Centro de Formación · Programa de Formación · 2026],
)

// 2. Separador de sección
#separador(
  [Introducción],
  descripcion: [Texto corto descriptivo de 2 o 3 líneas para contextualizar la sección.],
)

// 3. Texto + imagen (o marcador vacío por defecto)
// Para insertar una foto real: `imagen: image("mi-foto.jpg")`
#split-imagen(
  [Panorama general],
  [
    Este diseño divide la diapositiva en dos mitades exactas: la izquierda presenta el título en verde corporativo sobre la barra gris y el cuerpo de texto; la derecha admite una fotografía a sangre completa.

    Para reemplazar el recuadro, pasa `imagen: image("tu-foto.jpg")`.
  ],
)

// 4. Contenido en fondo blanco
#contenido(
  [Contenido principal],
  [
    Espacio amplio sobre textura sutil blanca con el logosímbolo en la esquina superior derecha.

    #v(10pt)
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 32pt,
      [
        #text(size: 17pt, weight: "semibold", fill: sena-verde)[Puntos clave]
        #v(6pt)
        - Color verde corporativo `#39A900`.
        - Tipografía oficial *Work Sans*.
        - Gráficos e íconos 100 % vectoriales.
      ],
      [
        #placeholder-imagen(
          etiqueta: "Diagrama o gráfico",
          ancho: 100%,
          alto: 210pt,
        )
      ],
    )
  ],
  pie: [Nota opcional al pie · Formato GC-F-004v.08],
)

// 5. Tabla con cabecera verde
#tabla-sena(
  [Resumen comparativo],
  ("Categoría", "Indicador", "Meta", "Resultado", "Estado"),
  (
    ("Formación", "Cobertura", "95 %", "97 %", "Cumplido"),
    ("Prácticas", "Empresas", "12", "14", "Cumplido"),
    ("Proyecto", "Entregables", "6", "5", "En proceso"),
    ("Calidad", "Satisfacción", "4,5 / 5", "4,8 / 5", "Cumplido"),
  ),
  nota: [Puedes ajustar anchos de columna con `col-widths` y alineación con `align-cols`.],
)

// 6. Contenido en fondo verde
#contenido-verde(
  [Conclusiones],
  [
    Diapositiva de alto contraste sobre el verde corporativo *SENA* (`#39A900`).

    #v(12pt)
    - Resume las ideas clave o siguientes pasos.
    - Usa `placeholder-imagen(..., oscuro: true)` si necesitas un espacio gráfico aquí.
    - Para añadir una marca aliada, pasa `marca-externa: image("aliado-blanco.svg")`.
  ],
)

// 7. Cierre institucional
#gracias()

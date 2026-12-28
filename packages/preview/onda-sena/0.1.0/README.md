# onda-sena

Widescreen (16:9) presentation slides replicating the official visual identity of Colombia's **SENA** (*Servicio Nacional de Aprendizaje*, format `GC-F-004v.08`) in crisp, scalable vector graphics.

> **Disclaimer:** This is an **unofficial**, community-created package and is not affiliated with or endorsed by SENA or the Colombian Ministry of Labor.

## Preview

| Cover | Split + Image Slot |
| :---: | :---: |
| ![Cover slide](docs/preview-01.png) | ![Split slide](docs/preview-03.png) |

| Green Table | Closing Slide |
| :---: | :---: |
| ![Table slide](docs/preview-05.png) | ![Closing slide](docs/preview-07.png) |

## Quick Start

Initialize a new project from the Typst CLI or web app:

```sh
typst init @preview/onda-sena:0.1.0 my-slides
cd my-slides
typst compile main.typ
```

### Minimal example

```typst
#import "@preview/onda-sena:0.1.0": *

#show: sena-deck.with(
  titulo: "Energía Solar Fotovoltaica",
  autor: "Jane Doe",
)

#portada(
  primera: true,
  titulo: [Energía Solar Fotovoltaica],
  subtitulo: [Instalación y mantenimiento básico],
  metadatos: [Ficha 2984512 · 2026],
)

#separador([Introducción], descripcion: [Contexto y objetivos del proyecto.])

#split-imagen(
  [Panorama actual],
  [Descripción breve acompañada de una fotografía vertical.],
  imagen: image("mi-foto.jpg"), // omit or set to `none` for a placeholder
)

#contenido(
  [Componentes],
  [
    - Paneles fotovoltaicos monocristalinos.
    - Inversor DC/AC con protecciones integradas.
  ],
)

#tabla-sena(
  [Presupuesto],
  ("Componente", "Cantidad", "Valor"),
  (
    ("Panel 550 W", "6", "$3.900.000"),
    ("Inversor 3 kW", "1", "$2.400.000"),
  ),
)

#contenido-verde(
  [Conclusiones],
  [Resultados principales del proyecto.],
)

#gracias()
```

## Available Slide Functions

All public function and parameter names are in Spanish, matching the institutional format `GC-F-004v.08`.

| Function | Description | Key arguments |
| :--- | :--- | :--- |
| `sena-deck(...)` | Deck setup rule (16:9 `960×540 pt`, `es-CO`, Work Sans) | `titulo`, `autor`, `fuente`, `tamano-base` |
| `portada(...)` | Framed white cover with green SENA logo, `GC-F-004v.08` code, social icons, and URL | `primera`, `titulo`, `subtitulo`, `metadatos`, `codigo-formato`, `mostrar-codigo`, `mostrar-redes`, `usa-x`, `marca-externa`, `logo` |
| `portada-mintrabajo(...)` | Alternative cover with Colombian Coat of Arms and *Ministerio del Trabajo* tab | `primera`, `titulo`, `subtitulo`, `metadatos`, `entidad`, `escudo`, `logo`, `usa-x` |
| `separador(titulo, ...)` | Centered section divider with green rule | `titulo`, `descripcion`, `logo` |
| `split-imagen(titulo, cuerpo, ...)` | 50/50 split: green title over gray `#D9D9D9` bar + full-bleed image or placeholder | `imagen` (content or `none`), `placeholder-texto`, `placeholder-subtexto`, `ancho-imagen`, `fit-imagen`, `pie-imagen` |
| `contenido(titulo, cuerpo, ...)` | Open white slide with subtle wave background | `tamano-titulo`, `tamano-texto`, `marca-externa`, `margen-x`, `pie`, `logo` |
| `tabla-sena(titulo, encabezados, filas, ...)` | Green header band with dark-header (`#4D4D4D`) data table | `col-widths`, `align-cols`, `tamano-tabla`, `padding-celda`, `nota`, `marca-externa`, `logo` |
| `contenido-verde(titulo, cuerpo, ...)` | Full SENA green (`#39A900`) slide with white typography | `tamano-titulo`, `tamano-texto`, `marca-externa`, `margen-x`, `logo` |
| `gracias(...)` | Closing slide with service lines, social icons, and URL | `texto`, `linea-ciudadano`, `linea-empresario`, `web`, `usuario-redes`, `mostrar-lineas`, `mostrar-redes`, `usa-x`, `mensaje-extra`, `logo` |

### Helper Functions & Colors

- `placeholder-imagen(etiqueta: ..., subetiqueta: none, ancho: 100%, alto: 100%, oscuro: false)` — clean dashed placeholder frame for empty image slots.
- `placeholder-marca(etiqueta: "Marca externa", blanco: false)` — sizing guide for partner logos (must not exceed the SENA logo footprint).
- Color constants: `sena-verde` (`#39A900`), `sena-verde-oscuro` (`#2E8700`), `sena-gris-oscuro` (`#4D4D4D`), `sena-titulo-oscuro` (`#3F3F3F`), `sena-barra-gris` (`#D9D9D9`), `sena-texto` (`#141414`).

## User-Provided Images

Because Typst packages cannot read user files via string paths, pass images directly as content (e.g., `imagen: image("photo.jpg")`, `marca-externa: image("partner.svg")`, or `logo: image("custom-logo.svg")`).

## Fonts

The official corporate typeface is **Work Sans**.

- **Typst web app (`typst.app`):** Work Sans is available out of the box—no setup required.
- **Local CLI:** Font files are not bundled in this package (per Typst Universe policy). Install [Work Sans from Google Fonts](https://fonts.google.com/specimen/Work+Sans) on your system or pass its folder via `--font-path`:

  ```sh
  typst compile --font-path /path/to/work-sans main.typ
  ```

  If Work Sans is unavailable, the deck falls back gracefully to `Liberation Sans` / `DejaVu Sans`.

## Social Media Icon Variant

By default, the footer uses the classic Twitter bird icon matching the original `GC-F-004v.08` layout. Pass `usa-x: true` to `portada(...)`, `portada-mintrabajo(...)`, or `gracias(...)` to display the **X** icon instead.

## Licensing & Third-Party Assets

- **Template & package code** (`src/lib.typ`, `template/main.typ`, `src/assets/bg-*.svg`): licensed under **MIT-0** (see [`LICENSE`](LICENSE)).
- **Social media icons** (`src/assets/icons/`): sourced from [Simple Icons](https://simpleicons.org/) under **CC0 1.0 Universal**; respective brand marks remain the property of their owners.
- **Colombian Coat of Arms** (`src/assets/escudo-colombia.png`): rendered from Wikimedia Commons (*Coat of arms of Colombia (Regular use).svg*), national emblem / public domain.
- **SENA logos** (`src/assets/sena-logo-*.svg`): **NOT covered by MIT-0.** The SENA *logosímbolo* is the institutional trademark of the *Servicio Nacional de Aprendizaje (SENA)* of Colombia and is included solely for institutional, educational, and academic presentations complying with SENA's official corporate identity guidelines ([manual de identidad corporativa](https://www.sena.edu.co)). All logo parameters (`logo`, `escudo`) can also be overridden with your own image content.

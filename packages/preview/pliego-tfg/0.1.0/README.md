# pliego-tfg

A Spanish-language template for bachelor's (TFG) and master's (TFM) theses in
Spain. It isn't tied to one university: you can change the cover details,
margins, fonts and fixed text to match your own rules. The rest of this README
is in Spanish.

Plantilla para el trabajo fin de grado (TFG) o fin de máster (TFM) en
español. No está hecha para una universidad concreta: trae la estructura que
piden casi todas las normativas (portada, resumen y abstract, índices,
capítulos, referencias y anexos) y deja que cambies los datos, los márgenes,
la letra y los textos fijos para ajustarla a la tuya.

![Portada, índice y dos páginas de capítulo de la memoria de ejemplo](docs/paginas.png)

## Empezar

En typst.app, crea un proyecto nuevo con *Start from template* y busca
`pliego-tfg`. En tu ordenador:

```sh
typst init @preview/pliego-tfg:0.1.0 mi-tfg
cd mi-tfg
typst watch main.typ
```

El proyecto que se crea tiene dos archivos: `main.typ`, con una memoria de
ejemplo que muestra las piezas principales de la plantilla, y `referencias.bib`, con las
obras que cita. Lo más rápido es cambiar los datos de la portada, borrar los
capítulos de ejemplo y empezar a escribir encima.

## Qué hace

- **Portada** con universidad, centro, titulación, tipo de trabajo, título y
  subtítulo, autoría, tutores, curso académico, lugar y fecha. Si tu
  universidad impone su propia portada, la pasas entera con `portada:`.
- **Páginas previas** opcionales: declaración de autoría, agradecimientos,
  resumen con palabras clave y abstract con *keywords*. El abstract se compone
  en inglés, así que la separación de palabras al final de línea es la
  correcta.
- **Numeración de páginas** en romanos (i, ii, iii...) en las páginas previas y
  en arábigos desde 1 a partir del primer capítulo. La portada no lleva número.
- **Índice general**, y también **índice de figuras** e **índice de tablas**,
  que solo aparecen si el trabajo tiene alguna.
- **Capítulos** que empiezan en página nueva, con «Capítulo 1» encima del
  título, y una cabecera con el capítulo en curso en el resto de páginas.
- **Figuras, tablas, listados de código y ecuaciones numerados por
  capítulo** (Figura 2.1, Tabla 3.2, ecuación 3.1). Las tablas llevan el
  título encima y tres rayas horizontales, sin líneas verticales.
- **Referencias en APA 7** por defecto, con «y» en lugar de «&» entre autores,
  como se hace en español; el «&» que forme parte de un título o de una
  editorial se respeta. Se puede usar cualquier otro estilo que admita Typst,
  por ejemplo IEEE.
- **Anexos** numerados con letras (Anexo A, Anexo B...), también en las
  referencias cruzadas y en la cabecera.
- **Impresión a doble cara**: cada capítulo empieza en página impar, los
  márgenes interior y exterior se distinguen y las páginas que quedan en
  blanco no llevan cabecera ni número.

## Uso

```typ no-run
#import "@preview/pliego-tfg:0.1.0": tfg, anexos

#show: tfg.with(
  titulo: [Movilidad en bicicleta en ciudades medianas],
  autor: "Lucía Martín Herrero",
  tutores: ("Dra. Carmen Ruiz Prieto",),
  titulacion: [Grado en Geografía y Ordenación del Territorio],
  centro: [Facultad de Filosofía y Letras],
  universidad: [Universidad de Ejemplo],
  curso: "2025-2026",
  lugar: "Valladolid",
  resumen: [...],
  palabras-clave: ("movilidad", "bicicleta", "ciudad media"),
  abstract: [...],
  keywords: ("mobility", "cycling", "mid-sized cities"),
)

= Introducción
...

= Conclusiones
...

#bibliography("referencias.bib")

#show: anexos

= Cuestionario utilizado
...
```

El cuerpo tiene que empezar por el primer capítulo: la numeración en
arábigos arranca en 1 justo después del índice, así que un párrafo suelto
antes del primer `=` quedaría en la página 1 y el capítulo pasaría a la 2.

Todo lo que va después de `#show: anexos` se numera como anexo. Colócalo
después de la bibliografía, que es el orden habitual.

Para citar se usa la sintaxis normal de Typst: `@cochran1977` da
«(Cochran, 1977)» y `#cite(<eco1982>, form: "prose")` da «Eco (1982)». Para
remitir a un capítulo, una figura o un anexo, se les pone una etiqueta
(`= Metodología <cap-metodologia>`) y se escribe `@cap-metodologia`.

Si el trabajo es largo, puedes llevar cada capítulo a su propio archivo y
traerlo con `#include "capitulos/introduccion.typ"` en `main.typ`.

## Parámetros

Todos son opcionales.

| Parámetro | Por defecto | Para qué sirve |
| --- | --- | --- |
| `titulo` | `[Título del trabajo]` | Título en la portada y en los metadatos del PDF. |
| `subtitulo` | `none` | Subtítulo, en cursiva bajo el título. |
| `autor` | `none` | Nombre, o lista de nombres si el trabajo es de varias personas. Conviene que sea texto (entre comillas) para que pase a los metadatos del PDF. |
| `tutores` | `()` | Lista de tutores o directores. |
| `tipo` | `"Trabajo Fin de Grado"` | Por ejemplo, `"Trabajo Fin de Máster"`. |
| `titulacion`, `centro`, `universidad`, `departamento` | `none` | Datos de la portada. Los que dejes en `none` no se muestran. |
| `logo` | `none` | Imagen para la parte superior de la portada, por ejemplo `image("logo.png", height: 2.4cm)`. |
| `curso` | `none` | Curso académico, por ejemplo `"2025-2026"`. |
| `lugar` | `none` | Ciudad de la portada. |
| `fecha` | `datetime.today()` | Fecha de la portada. Con un `datetime` se escribe «junio de 2026»; también acepta texto libre. |
| `portada` | `auto` | Contenido que sustituye por completo a la portada generada. |
| `declaracion`, `agradecimientos` | `none` | Contenido de esas páginas. Si es `none`, la página no aparece. |
| `resumen`, `abstract` | `none` | Resumen en español y en inglés, cada uno en su página. |
| `palabras-clave`, `keywords` | `()` | Listas que se escriben bajo cada resumen. |
| `indice-figuras`, `indice-tablas` | `auto` | `auto`: solo si hay figuras o tablas. `true` o `false` para forzarlo. |
| `numerar-titulos` | `true` | Con `false`, los capítulos y secciones no llevan número, las figuras se numeran de forma corrida (1, 2, 3...) y una referencia a un capítulo muestra su título: Capítulo «Metodología». Los anexos conservan su letra. |
| `doble-cara` | `false` | Composición para imprimir a doble cara. |
| `fuente` | `"Libertinus Serif"` | Tipo de letra del texto. |
| `tamano-letra` | `12pt` | Tamaño del texto. |
| `interlineado` | `1.5` | Interlineado aproximado al de un procesador de texto: `1`, `1.5` o `2`. |
| `margenes` | `auto` | 2,5 cm arriba, abajo y a la derecha, y 3 cm a la izquierda (o en el lado interior a doble cara). Acepta lo mismo que `margin` en `page`. |
| `idioma`, `region` | `"es"`, `"es"` | Idioma del texto. Con `region: "mx"`, `"ar"`, `"co"`... se adapta a otras variantes. |
| `estilo-referencias` | `auto` | APA 7 con «y» entre autores, editores y traductores. Acepta cualquier estilo de Typst: `"apa"` (con «&»), `"ieee"`, `"chicago-author-date"`... Para un archivo CSL de tu proyecto, `path("mi-estilo.csl")`. |
| `etiquetas` | `(:)` | Cambia los textos fijos, uno a uno (ver abajo). |

### Textos fijos

Cada universidad llama a las cosas a su manera: «Índice» o «Tabla de
contenido», «Tutor» o «Director». Con `etiquetas` cambias solo los textos que
necesites y el resto se queda como está:

```typ no-run
#show: tfg.with(
  // ...
  etiquetas: (
    tutores: "Directora",
    indice: "Tabla de contenido",
    referencias: "Bibliografía",
  ),
)
```

Las claves disponibles son `autor`, `tutores`, `curso`, `resumen`,
`palabras-clave`, `abstract`, `keywords`, `agradecimientos`, `declaracion`,
`indice`, `indice-figuras`, `indice-tablas`, `capitulo`, `seccion`, `anexo` y
`referencias`. Por defecto, `autor` es «Autor/a» y `tutores` es «Tutor/a» con
una persona y «Tutores» con varias.

## Ajustarla a tu normativa

- **Tipo de letra.** Muchas normativas piden Times New Roman o Arial. En tu
  ordenador basta con `fuente: "Times New Roman"` si la tienes instalada. En
  typst.app hay que subir el archivo de la fuente al proyecto, porque el
  editor web solo incluye unas pocas.
- **Logotipo.** El de la universidad suele estar protegido. Úsalo solo si tu
  centro lo permite en los trabajos de estudiantes; la plantilla no incluye
  ninguno.
- **Interlineado.** Typst no mide el interlineado igual que Word o LibreOffice.
  Los valores `1`, `1.5` y `2` dan un resultado muy parecido, pero si la
  normativa es estricta, compara una página con la de un compañero.

## Antes de entregar

- Compila el PDF desde la última versión y repásalo página a página por si
  alguna tabla o figura ha quedado mal cortada o hay una página en blanco
  donde no toca.
- Si el repositorio de tu universidad pide PDF/A, genera el archivo con
  `typst compile --pdf-standard a-2b main.typ`.
- Comprueba que no quede ninguna cita escrita a mano, sin `@clave`, y que
  los datos de `referencias.bib` (años, tildes, páginas, DOI) estén
  completos. Typst ya avisa si citas una clave que no existe y solo incluye
  en la lista las obras citadas.
- Haz una última lectura en voz alta de la introducción y las conclusiones,
  que es donde el tribunal se fija más. Si usaste IA generativa en algún
  borrador, decláralo como pida tu centro. Si hay apartados que te suenan
  mecánicos, pásalos de uno en uno por un
  [detector de IA](https://aicheckerhumanizer.com/es/detector-de-ia) y
  reescribe los que saquen una puntuación alta.
- El anexo de la memoria de ejemplo tiene una lista de comprobación más
  completa que puedes copiar a tu trabajo.

## Licencia

La plantilla es MIT-0: puedes usar, modificar y entregar la memoria generada
sin citar la plantilla ni conservar ningún aviso. La excepción es
`apa-es.csl`, el estilo de citas, que es una adaptación del estilo APA del
proyecto Citation Style Language y mantiene su licencia CC BY-SA 3.0. Ese
archivo se queda dentro del paquete y no se copia a tu proyecto. Los detalles
están en el archivo `LICENSE`.

# Visillos Excelencia

An unofficial Typst template for Excellence Baccalaureate research projects at IES Carmen Martín Gaite (Spain).

Plantilla no oficial para la redacción y formateo de los Proyectos del Bachillerato de Excelencia, diseñada específicamente para el IES Carmen Martín Gaite (Navalcarnero).

![Portada de la plantilla](https://github.com/13Stokes31/visillos-excelencia/raw/v0.4.0/thumbnail.png)

Esta plantilla automatiza la creación de la portada, los índices (general, de figuras y de tablas), el formato de página, los márgenes, la numeración de ecuaciones, la bibliografía y los documentos que acompañan a la memoria (visto bueno del tutor y compromiso de integridad), permitiendo a los alumnos centrarse exclusivamente en el contenido de su investigación.

Desde la 0.4.0 sigue las *Pautas para realizar la memoria y la exposición oral* del centro: Times New Roman de 12 pt, A4 con márgenes de 2,54 cm, doble espacio, texto justificado, sangría de 1,27 cm, notas al pie de 10 pt con interlineado sencillo y la estructura de capítulos que piden.

## Uso

Para crear un proyecto con esta versión, ejecuta:

```bash
typst init @preview/visillos-excelencia:0.4.0 mi-proyecto
```

Esto creará una nueva carpeta llamada `mi-proyecto` con la estructura de archivos necesaria y un archivo `main.typ` listo para ser editado.

Si usas la Typst Web App, simplemente dale a "Start from template" y busca `visillos-excelencia`.

## Compilar el documento

Para generar el PDF final, navega a la carpeta de tu proyecto en la terminal y ejecuta:

```bash
typst compile main.typ
```

## Estructura generada

Al inicializar la plantilla, obtendrás una estructura de carpetas lista para trabajar:

- `main.typ`: El archivo principal donde configuras los datos de tu proyecto y llamas al resto de capítulos.
- `Logo.svg`: El logo del instituto para la portada.
- `referencias.yaml`: Archivo donde guardarás tu bibliografía en formato YAML o BibTeX.
- `Archivos/`: Una carpeta pre-organizada con las páginas iniciales y los capítulos que piden las pautas (Introducción, Antecedentes, Hipótesis y objetivos de la investigación, Materiales y métodos, Resultados y discusión, Conclusiones), los anexos y el glosario, una subcarpeta para tus imágenes y otra, `Datos/`, con el CSV de las medidas.

Los capítulos traen un **trabajo de ejemplo inventado** («¿Cuánto tarda en enfriarse un café?») que usa casi todo lo que se puede hacer: citas bibliográficas, notas al pie, listas, recuadros, ecuaciones numeradas y citadas, tablas, imágenes, gráficas con `lilaq` leídas de un CSV, anexos y glosario. Cada fichero explica en comentarios cómo se hace cada cosa. Sustitúyelo por tu trabajo.

Los capítulos **no necesitan importar la plantilla**: basta con el `#import` del `main.typ`. Así, para pasar el proyecto a otra versión (o a otra plantilla con la misma configuración) solo se cambia esa línea. Si en un capítulo quieres usar una función del paquete, como `insertar-imagen`, impórtala en ese capítulo.

## Configuración del proyecto

En el archivo `main.typ`, encontrarás la función `proyecto` que configura todo el documento. Puedes modificar los siguientes parámetros:

- `titulo`: El título de tu investigación.
- `autor`: Tu nombre completo.
- `supervisor`: El nombre de tu tutor/a del proyecto.
- `instituto`: Por defecto, "IES Carmen Martín Gaite".
- `lugar`: Por defecto, "Navalcarnero".
- `fecha`: La fecha de entrega o defensa.
- `logo`: La imagen del logo para la portada (por defecto `image("Logo.svg", width: 30%)`).
- `convocatoria`: Texto opcional al pie de la portada, por ejemplo el premio al que se presenta el proyecto.
- `fuente`: La tipografía del documento. Por defecto, Times New Roman, como piden las pautas; si no está instalada, Libertinus Serif (incluida en Typst) y un aviso al compilar. En la Typst Web App, sube los ficheros `.ttf` de Times New Roman al proyecto.
- `fuente-portada`: Tipografía solo para la portada (por defecto, la misma que `fuente`).
- `tamano-fuente`: Tamaño del texto (por defecto `12pt`). Los títulos y las notas al pie escalan con él.
- `margen`: Los cuatro márgenes (por defecto `2.54cm`).
- `interlineado`: Distancia entre líneas (por defecto `2em`, doble espacio; `1.15em` es el sencillo). **Cambió en la 0.4.0**: antes era el hueco entre líneas y valía `1em`; si lo tenías escrito en tu `main.typ`, bórralo o ponle el valor nuevo.
- `sangria`: Sangría de la primera línea de cada párrafo (por defecto `1.27cm`; `0pt` la quita).
- `salto-de-pagina-en-capitulo`: Por defecto `true`, cada capítulo empieza en página nueva. Con `false`, los capítulos siguen en la misma página; las páginas iniciales, la bibliografía, los anexos, el glosario y las listas siempre empiezan página.
- `color-acento`: Color de los títulos de capítulo (por defecto `rgb("#279985")`).
- `agradecimientos`, `resumen`, `abstract`: Las páginas iniciales, en ese orden. La plantilla les pone título, página propia, numeración romana y entrada en el índice.
- `bibliografia`: La bibliografía, p. ej. `bibliography("referencias.yaml", style: "american-psychological-association", title: "Referencias bibliográficas")`. Va detrás de las conclusiones y antes de los anexos (o al final, si no hay anexos).
- `lista-figuras`, `lista-tablas`: Las listas van al final, después de los anexos y el glosario. Por defecto (`auto`) cada una aparece solo si el documento tiene figuras/tablas; con `true` aparece siempre y con `false` nunca.

Cualquier pieza opcional (abstract, resumen, agradecimientos, bibliografía y listas) se quita igual: con `false` o `none`.
- `doble-cara`: Por defecto `false`. Ponlo a `true` si vas a imprimir a doble cara: cada capítulo abrirá en página impar (insertando páginas en blanco donde haga falta) y los números de página irán en el lado exterior.
- `contar-palabras`: Por defecto `false`. Con `true`, debajo del índice aparece la extensión de la memoria, con un aviso si no está entre 6.000 y 8.000 palabras o si el resumen pasa de 250. Cuenta el índice (la palabra «Índice» y el texto de cada entrada, sin números de apartado ni de página) y los capítulos desde la introducción hasta las conclusiones. No cuenta la portada, las páginas iniciales, la bibliografía, los anexos, el glosario, las listas, las figuras y tablas (con sus títulos), las notas al pie y de figura, las ecuaciones ni las citas. Una palabra es una secuencia seguida de letras o cifras: «1923» o «6.000» cuentan como una.
- `carta-tutor`, `declaracion-integridad`: Por defecto `false`. Con `true` añaden al final el informe de visto bueno del tutor y el compromiso de integridad académica (ver más abajo).
- `curso`: El curso académico del visto bueno, p. ej. `"2026-2027"`. Sin él, queda una línea para rellenarlo a mano.
- `logos-documentos`: Los logos de la cabecera de esos dos documentos, p. ej. `(image("Logos/centro.png"), image("Logos/excelencia.png"))`. Salen todos a la misma altura.

## Anexos

Escribe `#show: anexos` en el `main.typ` justo antes de incluir los anexos. A partir de ahí:

- el título `= Anexos` sale sin número;
- cada `==` es un anexo numerado: «Anexo I. Título», «Anexo II. Título»…;
- las figuras, tablas y ecuaciones se numeran con el anexo: Figura I.1, Tabla II.3…;
- si pones una etiqueta al anexo (`== Fotografías <anexo-fotos>`), `@anexo-fotos` escribe «Anexo II» con enlace.

Además, la plantilla numera figuras, tablas y ecuaciones **por capítulo** (Figura 2.1, ecuación (3.1)…), rellena el título y el autor en las propiedades del PDF, y muestra el capítulo actual en la cabecera de cada página.

## Visto bueno del tutor y compromiso de integridad

Con `carta-tutor: true` y `declaracion-integridad: true`, la plantilla añade al final de la memoria los dos documentos que pide el programa, con el texto de los modelos de la coordinación. Toman el título, el alumno, el tutor, el instituto, el lugar y la fecha de la portada, de modo que no hay que escribirlos otra vez. Cada uno ocupa una cara, con interlineado sencillo, sin cabecera ni número de página y sin entrada en el índice. Se firman a mano después de imprimir.

Los logos oficiales no vienen en el paquete: súbelos a tu proyecto y pásalos con `logos-documentos`.

## Imprimir

Imprime la memoria al **tamaño real (100 %)**, nunca con «Ajustar a página» o «Ajustar al área imprimible»: esas opciones reducen la hoja un 3–4 % y los márgenes pasan de 2,54 cm a unos 2,8 cm. En Linux, CUPS puede reducirla por su cuenta aunque el programa diga 100 %; se evita con `lp -o print-scaling=none` o, de forma permanente, con `lpoptions -p <impresora> -o print-scaling=none`.

## Figuras: borde y nota

La plantilla trae en `Archivos/funciones.typ` una función `figura` para poner
borde y nota con un argumento. Se importa al principio del capítulo que la use:

```typst no-run
#import "funciones.typ": figura

#figura(
  "Imágenes/foto.png",          // ruta desde la carpeta Archivos
  titulo: [Título de la figura],
  ancho: 80%,                   // opcional
  borde: true,                  // opcional: true (borde negro) o false
  nota: [Elaboración propia.],  // opcional: «Nota. Elaboración propia.», estilo APA
) <fig-foto>
```

En lugar de la ruta puede ir una tabla o una gráfica: `#figura(table(…), titulo: […], nota: […])`.
La nota sale debajo, en letra pequeña y con «*Nota.*» delante, y admite citas
(`@etiqueta`). El `#figure` normal de Typst sigue funcionando igual.

`funciones.typ` no depende de la plantilla: el cambio de una plantilla a otra sigue
siendo solo la línea del `#import` del `main.typ`.

## Ejemplo de main.typ

```typst no-run
#import "@preview/visillos-excelencia:0.4.0": *

#show: proyecto.with(
  titulo: "Impacto de la Inteligencia Artificial en la Educación",
  autor: "Nombre del Alumno",
  supervisor: "Nombre del Profesor",
  fecha: "Mayo de 2026",
  agradecimientos: include "Archivos/00_3_Agradecimientos.typ",
  resumen: include "Archivos/00_2_Resumen.typ",
  abstract: include "Archivos/00_1_Abstract.typ",
  bibliografia: bibliography(
    "referencias.yaml",
    style: "american-psychological-association",
    title: "Referencias bibliográficas",
  ),
  carta-tutor: true,
  declaracion-integridad: true,
  curso: "2025-2026",
)

#include "Archivos/01_Introducción.typ"
// Añade el resto de tus capítulos aquí...

#show: anexos
#include "Archivos/04_Anexos.typ"
```

## Plantilla hermana: luisito-u

[luisito-u](https://github.com/13Stokes31/luisito-u) comparte la configuración básica con otra portada (la de los premios de ciencia para Bachillerato). Un proyecto se pasa de una a otra cambiando la línea del `#import` y quitando los parámetros propios de visillos-excelencia 0.4.0 (`margen`, `sangria`, `salto-de-pagina-en-capitulo` y los de los documentos del programa).

## Licencia

Este proyecto está distribuido bajo la licencia MIT.

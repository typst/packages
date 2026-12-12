#import "@preview/pliego-tfg:0.1.0": tfg, anexos

#show: tfg.with(
  titulo: [Guía práctica para redactar el trabajo fin de grado],
  subtitulo: [Planificación, estructura y revisión de la memoria],
  autor: "Lucía Martín Herrero",
  tutores: ("Dra. Carmen Ruiz Prieto",),
  tipo: "Trabajo Fin de Grado", // o "Trabajo Fin de Máster"
  titulacion: [Grado en Pedagogía],
  centro: [Facultad de Educación],
  universidad: [Universidad de Ejemplo],
  // Si tienes permiso para usar el logotipo de tu universidad, súbelo al
  // proyecto y descomenta la línea siguiente.
  // logo: image("logo.png", height: 2.4cm),
  curso: "2025-2026",
  lugar: "Madrid",
  fecha: datetime(year: 2026, month: 6, day: 15), // o datetime.today()

  declaracion: [
    Declaro que este trabajo es original, que no lo he presentado antes en
    ninguna otra asignatura o titulación y que todas las ideas, datos y
    textos ajenos que utilizo aparecen citados en el lugar correspondiente y
    recogidos en la lista de referencias.

    Declaro también que he indicado en la memoria el uso que he hecho de
    herramientas de inteligencia artificial generativa, en los términos que
    establece la normativa de mi centro.

    #v(1.5cm)
    #align(right)[Madrid, 15 de junio de 2026 \ Lucía Martín Herrero]
  ],

  agradecimientos: [
    A Carmen Ruiz, por leer cada borrador con lápiz rojo y paciencia, y por
    recordarme en febrero que el calendario también forma parte del trabajo.

    A mis compañeras del seminario de los jueves, que probaron la lista de
    comprobación del anexo antes que nadie y encontraron casi todos sus
    huecos.
  ],

  resumen: [
    El trabajo fin de grado suele ser el primer texto largo que un
    estudiante escribe con estructura de investigación, y muchas de las
    dificultades que aparecen al final no tienen que ver con el contenido,
    sino con la forma: la portada, los índices, la numeración de figuras y
    tablas, las citas o los anexos. Esta memoria reúne esas decisiones en un
    solo documento y propone un calendario para que no se acumulen en la
    última semana antes del depósito. Se describe cómo repartir el trabajo
    en fases a lo largo de un cuatrimestre, qué extensión orientativa
    conviene dar a cada capítulo y cómo justificar el tamaño de la muestra
    cuando el estudio incluye un cuestionario. Cada capítulo sirve, además,
    de ejemplo de uso de la plantilla con la que está compuesto.
  ],
  palabras-clave: ("trabajo fin de grado", "escritura académica", "planificación", "normas APA"),

  abstract: [
    For many students, the bachelor's thesis is the first long text they
    write with a research structure, and many of the problems that show up
    at the end are about form rather than content: the title page, the
    tables of contents, figure and table numbering, citations and
    appendices. This report gathers those decisions in one document and
    proposes a schedule so that they do not pile up in the week before
    submission. It describes how to split the work into phases over one
    semester, how much space each chapter usually needs, and how to justify
    the sample size when the study includes a questionnaire. Each chapter
    also works as an example of the template it is typeset with.
  ],
  keywords: ("bachelor's thesis", "academic writing", "planning", "APA style"),
)

= Introducción <cap-introduccion>

== Motivación

Las normativas de trabajo fin de grado de las universidades españolas se
parecen bastante en lo esencial. Casi todas piden una portada con unos datos
concretos, un resumen en castellano y otro en inglés, un índice, un cuerpo
dividido en capítulos y una lista de referencias que siga un estilo
reconocido. Lo que cambia de un centro a otro son los detalles: los márgenes,
el tipo de letra, si la portada lleva el logotipo o si hay que firmar una
declaración de autoría.

Si esos detalles se dejan para el final, cuando el texto ya está escrito,
acaban saliendo figuras que cambian de número al insertar una nueva, un
índice desfasado o una bibliografía con tres formatos distintos. Aquí se
propone resolver la forma desde el principio para dejar las últimas semanas
al contenido y a la revisión.

== Objetivos

El objetivo general es ofrecer una guía breve y práctica para organizar la
redacción de un trabajo fin de grado. De él se derivan tres objetivos
específicos:

+ Proponer un calendario de trabajo por fases para un cuatrimestre.
+ Dar una extensión orientativa para cada parte de la memoria.
+ Mostrar cómo justificar el tamaño de la muestra en un estudio con
  cuestionario.

== Estructura del documento

El @cap-planificacion describe las fases del trabajo y el reparto de la
extensión entre capítulos. El @cap-metodologia trata la descripción del
método y el cálculo del tamaño de la muestra. El @cap-revision recoge las
comprobaciones previas a la entrega, que se resumen en forma de lista en el
@anexo-lista.

= Planificación del trabajo <cap-planificacion>

== Fases y calendario

Umberto #cite(<eco1982>, form: "prose") dedica un capítulo entero a la
elección del tema, y con razón, porque un tema demasiado amplio suele romper
el calendario a mitad de cuatrimestre. Conviene cerrar la propuesta con la persona que tutoriza el trabajo antes de empezar
a leer en serio, y dejar por escrito qué queda fuera.

La @fig-fases muestra un reparto posible en un cuatrimestre de quince
semanas.#footnote[La duración real depende del calendario de cada
universidad; basta con cambiar las semanas de la figura por las del tuyo.] Las fases se solapan a propósito: la revisión bibliográfica no
termina del todo cuando empieza el diseño del estudio, y la redacción debería
empezar antes de tener todos los resultados.

#let fases = (
  ([Elección del tema y propuesta], 1, 2),
  ([Revisión bibliográfica], 2, 5),
  ([Diseño del estudio], 4, 6),
  ([Trabajo de campo], 6, 10),
  ([Análisis y redacción], 9, 13),
  ([Revisión y depósito], 13, 15),
)

#figure(
  {
    set text(size: 0.75em)
    set par(justify: false)
    grid(
      columns: (auto,) + (1fr,) * 15,
      row-gutter: 5pt,
      align: horizon,
      inset: (x: 1pt),
      align(left)[_Semana_], ..range(1, 16).map(s => align(center, str(s))),
      ..fases
        .map(((nombre, inicio, fin)) => (
          pad(right: 0.8em, align(left, nombre)),
          ..range(1, inicio).map(_ => []),
          grid.cell(colspan: fin - inicio + 1, rect(width: 100%, height: 1em, fill: rgb("#5b7a99"), radius: 1.5pt)),
          ..range(fin + 1, 16).map(_ => []),
        ))
        .flatten(),
    )
  },
  caption: [Fases del trabajo en un cuatrimestre de quince semanas],
) <fig-fases>

== Extensión de cada parte

La extensión total la fija cada centro, y suele moverse entre las treinta y
las sesenta páginas sin contar los anexos. Dentro de ese margen, la
@tab-extension propone un reparto para una memoria de unas cuarenta páginas.
No es una norma: un trabajo de revisión bibliográfica dará más espacio al
marco teórico, y uno experimental, a los resultados.

#figure(
  table(
    columns: (1fr, auto, auto),
    align: (left, right, right),
    table.header[Parte][Porcentaje][Páginas],
    [Introducción], [10 %], [4],
    [Marco teórico], [25 %], [10],
    [Metodología], [15 %], [6],
    [Resultados], [25 %], [10],
    [Discusión y conclusiones], [15 %], [6],
    [Referencias], [10 %], [4],
  ),
  caption: [Reparto orientativo de una memoria de cuarenta páginas],
) <tab-extension>

= Metodología <cap-metodologia>

== Cómo describir el método

El capítulo de metodología tiene que permitir que otra persona repita el
estudio. Eso obliga a decir quién participó y cómo se eligió, qué
instrumento se usó, cuándo se recogieron los datos y cómo se analizaron.
Las normas de la #cite(<apa2020>, form: "prose") recomiendan, además,
separar con claridad lo que se planificó de lo que ocurrió en la práctica,
por ejemplo, cuántos cuestionarios se enviaron y cuántos se devolvieron
completos.

== Tamaño de la muestra

Cuando el trabajo incluye un cuestionario, el tribunal suele preguntar por
qué se encuestó a ese número de personas. Si se quiere estimar una
proporción, el tamaño mínimo de la muestra se calcula con la @eq-muestra
@cochran1977:

$ n_0 = (z^2 dot p (1 - p)) / e^2 $ <eq-muestra>

donde $z$ es el valor de la distribución normal para el nivel de confianza
elegido (1,96 para el 95 %), $p$ es la proporción esperada y $e$ es el
margen de error. Si no se tiene una estimación previa de $p$, se usa 0,5,
que es el caso más desfavorable. Con un margen de error del 5 %:

// En español el separador decimal es la coma. Dentro de una fórmula se
// escribe entre comillas, ",", para que no aparezca el espacio que Typst
// deja detrás de una coma normal.
$ n_0 = (1","96^2 dot 0","5 dot 0","5) / (0","05^2) = 384","16 $

Es decir, harían falta 385 respuestas. Cuando la población es pequeña, por
ejemplo, los 2000 estudiantes de una facultad, se aplica la corrección para
poblaciones finitas de la @eq-finita, y la cifra baja a 323.

$ n = n_0 / (1 + (n_0 - 1) / N) $ <eq-finita>

El @lst-muestra hace el mismo cálculo en R. Incluir el código en la memoria,
o en un anexo si es largo, ayuda a que el tribunal compruebe las cifras.

#figure(
  ```r
  tamano_muestra <- function(e = 0.05, z = 1.96, p = 0.5, N = Inf) {
    n0 <- z^2 * p * (1 - p) / e^2
    ceiling(n0 / (1 + (n0 - 1) / N))
  }

  tamano_muestra()          # 385
  tamano_muestra(N = 2000)  # 323
  ```,
  caption: [Cálculo del tamaño de la muestra en R],
) <lst-muestra>

= Revisión y entrega <cap-revision>

== Revisar en dos pasadas

La revisión funciona mejor en dos pasadas separadas. En la primera se lee el
trabajo entero de corrido, sin corregir nada, para comprobar que el
argumento se sostiene: que los objetivos de la introducción se responden en
las conclusiones y que ningún capítulo repite lo que ya dijo otro. En la
segunda se baja al detalle de la frase, la ortografía y las referencias.

Para las dudas de ortografía y de uso, la referencia es la _Ortografía de
la lengua española_ @rae-asale2010; para cuestiones de estilo, como la
escritura de cifras o el uso de la cursiva en los extranjerismos, el _Libro
de estilo de la lengua española_ @rae2018.

== Comprobaciones finales

Antes de generar el PDF definitivo conviene repasar una lista cerrada de
comprobaciones, porque en la última semana es fácil olvidar algo que se dio
por hecho. El @anexo-lista recoge la que se ha usado para este trabajo.

#bibliography("referencias.bib")

#show: anexos

= Lista de comprobación antes del depósito <anexo-lista>

*Portada y páginas previas*

- El título, el nombre y el de la persona que tutoriza coinciden con los de
  la solicitud de depósito.
- El resumen y el abstract dicen lo mismo y no superan la extensión que fija
  la normativa.
- La declaración de autoría está firmada, si el centro la pide.

*Cuerpo del trabajo*

- Cada objetivo de la introducción tiene respuesta en las conclusiones.
- Todas las figuras y tablas se citan en el texto antes de aparecer.
- Las cifras de las tablas coinciden con las del texto.

*Referencias*

- No queda ninguna cita escrita a mano fuera de `referencias.bib`, y los
  datos de cada entrada son correctos.
- Las direcciones web y los DOI abren la página correcta.

*Archivo final*

- El PDF se ha generado desde la última versión y no tiene tablas mal
  cortadas ni páginas en blanco inesperadas.
- El nombre del archivo sigue el formato que pide la secretaría.

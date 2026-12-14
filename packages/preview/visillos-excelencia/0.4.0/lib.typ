#import "@preview/wordometer:0.1.6": word-count-of

//// Funciones ////

// Extrae el texto plano de un contenido sencillo (para los metadatos del PDF).
#let a-texto(c) = {
  if type(c) == str { c }
  else if type(c) != content { str(c) }
  else if c == [ ] { " " }
  else if c.has("text") { c.text }
  else if c.has("children") { c.children.map(a-texto).join() }
  else if c.has("body") { a-texto(c.body) }
  else { "" }
}

// Lo que no cuenta para la extensión: figuras y tablas (con sus títulos), notas
// al pie y notas de figura. wordometer ya deja fuera ecuaciones, citas y referencias.
#let sin-contar = (figure, table, footnote, <nota>)

// ¿Está esta ubicación dentro de los anexos? (después de la marca que pone `anexos`)
#let en-anexos(ubicacion) = query(selector(<visillos-anexos>).before(ubicacion)).len() > 0

// Prefijo de la numeración por capítulo: el número del capítulo,
// o el del anexo en romanos si estamos en los anexos.
#let prefijo(ubicacion) = {
  let h = counter(heading).at(ubicacion)
  if en-anexos(ubicacion) and h.len() > 1 and h.at(1) > 0 {
    numbering("I", h.at(1))
  } else {
    str(h.first())
  }
}

// Número "capítulo.n" de una figura/tabla/ecuación, calculado en SU ubicación
// (así las referencias y las listas muestran el capítulo correcto).
#let numero-en-capitulo(contador, ubicacion, ecuacion: false) = {
  let n = prefijo(ubicacion) + "." + str(contador.at(ubicacion).first())
  if ecuacion { "(" + n + ")" } else { n }
}

#let insertar-imagen(
  anchura: auto,
  altura: auto,
  borde: none,
  ubicacion: none, // la imagen, p. ej. image("Imágenes/foto.png")
  descripcion: none,
) = {
  figure(
    box(stroke: borde, {
      // Aplica anchura/altura salvo que la imagen ya traiga los suyos
      set image(width: anchura, height: altura)
      ubicacion
    }),
    caption: descripcion
  )
}

// Anexos: se activa con `#show: anexos` antes de incluirlos. Cada `==` es un
// anexo ("Anexo I.", "Anexo II."…), con sus figuras numeradas I.1, I.2…
// y citable con @etiqueta ("Anexo I").
#let anexos(body) = {
  [#metadata(none) <visillos-anexos>]
  // El contador de palabras de `proyecto` resta lo que hay a partir de aquí
  state("visillos-palabras-anexos", 0).update(word-count-of(body, exclude: sin-contar).words)
  // Los títulos sin numerar no avanzan el contador: se avanza a mano para que
  // los anexos empiecen en I aunque el último capítulo tenga apartados.
  counter(heading).step(level: 1)
  set heading(numbering: (..n) => {
    let p = n.pos()
    if p.len() == 2 { "Anexo " + numbering("I", p.at(1)) + "." }
    else if p.len() > 2 { numbering("I.1.", ..p.slice(1)) }
  })
  show heading.where(level: 1): set heading(numbering: none)
  // Cada anexo reinicia la numeración de figuras, tablas y ecuaciones
  show heading.where(level: 2): it => {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    it
  }
  body
}

#let proyecto(
  titulo: [Título del proyecto],
  autor: [Nombre del Alumno],
  supervisor: [Nombre del Tutor],
  instituto: [IES Carmen Martín Gaite],
  lugar: [Navalcarnero],
  fecha: [Mayo 2026],
  logo: none,
  convocatoria: none,      // texto opcional al pie de la portada, p. ej. el premio al que se presenta
  // Times New Roman si está instalada (o subida al proyecto); si no, Libertinus Serif
  fuente: ("Times New Roman", "Libertinus Serif"),
  fuente-portada: none,    // fuente de la portada; con none, la misma del texto
  tamano-fuente: 12pt,
  margen: 2.54cm,          // los cuatro márgenes
  interlineado: 2em,       // distancia entre líneas: 2em, doble espacio; 1.15em, sencillo
  sangria: 1.27cm,         // primera línea de cada párrafo; 0pt la quita
  salto-de-pagina-en-capitulo: true, // false: los capítulos siguen en la misma página
  color-acento: rgb("#279985"),
  // Todas las piezas opcionales se quitan igual: con none o con false.
  agradecimientos: none,   // contenido para incluirlo
  resumen: none,           // contenido para incluirlo
  abstract: none,          // contenido para incluirlo
  bibliografia: none,      // p. ej. bibliography("referencias.yaml", style: "american-psychological-association")
  lista-figuras: auto,     // auto: solo si hay figuras · true: siempre · false/none: nunca
  lista-tablas: auto,      // auto: solo si hay tablas · true: siempre · false/none: nunca
  doble-cara: false,       // true: capítulos en página impar (para imprimir a doble cara)
  contar-palabras: false,  // true: muestra bajo el índice la extensión (índice y capítulos)
  // Documentos del programa, al final, sin número de página ni entrada en el índice
  carta-tutor: false,      // true: informe de visto bueno del tutor
  declaracion-integridad: false, // true: compromiso de integridad académica
  curso: none,             // curso académico del visto bueno, p. ej. "2026-2027"
  logos-documentos: (),    // logos de su cabecera, p. ej. (image("Logos/centro.png"),)
  body,
) = {
  // ¿Está apagada una pieza opcional? (none y false funcionan igual)
  let apagado(v) = v == none or v == false

  // Metadatos del PDF
  set document(title: a-texto(titulo), author: a-texto(autor))

  // Salto de sección: solo fuerza página impar si se imprime a doble cara
  let salto = () => pagebreak(weak: true, to: if doble-cara { "odd" } else { none })
  // El margen exterior depende de la página física aunque se reinicie el contador.
  let lado-de(pagina) = if doble-cara and calc.even(pagina) { left } else { right }

  // Configuración de página
  set page(paper: "a4", margin: margen)

  set text(tamano-fuente, font: fuente, lang: "es")

  // Numeración por capítulo: Figura 2.1, Tabla 3.2, ecuación (1.4)
  // (en los anexos, con el número del anexo: Figura I.1)
  set math.equation(numbering: n => context "(" + prefijo(here()) + "." + str(n) + ")")
  set figure(numbering: n => context prefijo(here()) + "." + str(n))

  // Referencias cruzadas: el capítulo se calcula en la ubicación del elemento
  show ref: it => {
    let el = it.element
    if el == none { return it }
    let ubi = el.location()
    if el.func() == math.equation {
      link(ubi, numero-en-capitulo(counter(math.equation), ubi, ecuacion: true))
    } else if el.func() == figure {
      link(ubi, [#el.supplement #numero-en-capitulo(counter(figure.where(kind: el.kind)), ubi)])
    } else if el.func() == heading and el.level == 2 and en-anexos(ubi) {
      link(ubi, [Anexo #numbering("I", counter(heading).at(ubi).at(1))])
    } else {
      it
    }
  }

  // Portada
  {
    set text(font: fuente-portada) if fuente-portada != none
    v(2fr)
    if logo != none {
      align(center, box(radius: 3pt, clip: true, logo))
    }
    v(1.6fr)
    align(center, text(14pt, "Proyecto de Investigación del Programa de Bachillerato de Excelencia"))
    v(1fr)
    align(center, text(30pt, hyphenate: false, weight: "bold", upper(titulo)))
    v(1.6fr)
    align(center, text(20pt, [Realizado por: ] + autor))
    v(1.6fr)
    align(center, text(14pt, instituto))
    v(0.6fr)
    align(center, text(14pt, smallcaps[Bachillerato de Excelencia]))
    v(1fr)
    align(center, text(14pt, lugar + [, ] + fecha))
    v(0.6fr)
    line(start: (25%, 0pt), end: (75%, 0pt))
    v(0.6fr)
    align(center, text(14pt, [Supervisado por: ] + supervisor))
    v(1.6fr)

    if not apagado(convocatoria) {
      v(1fr)
      align(center, text(12pt, convocatoria))
    }
  }
  salto()

  // Cada línea ocupa exactamente 1em, así que `interlineado` es la distancia
  // entre líneas: 2em a cuerpo 12 son 24 pt, el doble espacio de las normas.
  set text(top-edge: 0.8em, bottom-edge: -0.2em)
  set par(
    justify: true,
    leading: interlineado - 1em,
    spacing: interlineado - 1em,
    first-line-indent: (amount: sangria, all: true),
  )
  // Sin sangría fuera de los párrafos de texto
  show heading: set par(first-line-indent: 0pt)
  show outline: set par(first-line-indent: 0pt)
  show bibliography: set par(first-line-indent: 0pt)
  show figure: set par(first-line-indent: 0pt)
  show list: set par(first-line-indent: 0pt)
  show enum: set par(first-line-indent: 0pt)
  show terms: set par(first-line-indent: 0pt)
  // Notas al pie: dos puntos menos que el texto e interlineado sencillo
  show footnote.entry: set text(size: tamano-fuente - 2pt)
  show footnote.entry: set par(leading: 0.15em, spacing: 0.5em, first-line-indent: 0pt)

  // Numeración romana para las páginas iniciales y el índice
  counter(page).update(1)
  set page(numbering: "I", footer: context align(lado-de(here().page()), counter(page).display("I")))

  // Estilos de encabezado (capítulos, portadillas iniciales y títulos de índice)
  // Los títulos sin número (páginas iniciales, bibliografía, anexos, glosario,
  // listas) siempre empiezan página; los capítulos, según el parámetro.
  show heading.where(level: 1): it => [
    #if salto-de-pagina-en-capitulo or it.numbering == none { salto() }
    #counter(figure.where(kind: image)).update(0)
    #counter(figure.where(kind: table)).update(0)
    #counter(math.equation).update(0)
    #v(10pt)
    #set text(size: tamano-fuente + 4pt, fill: color-acento)
    #it
  ]

  show heading.where(level: 2): it => [
    #v(5pt)
    #set text(size: tamano-fuente + 2pt, weight: "bold", fill: rgb("#2a2a2a"))
    #it
  ]

  show heading.where(level: 3): it => [
    #set text(size: tamano-fuente, weight: "regular", style: "italic", fill: black)
    #it
  ]

  set heading(numbering: "1.")

  // Nota debajo de una figura o tabla, al estilo APA. En el cuerpo de la figura,
  // después de la imagen: #[Elaboración propia.] <nota>  →  «Nota. Elaboración propia.»
  show <nota>: it => block(width: 100%, above: 0.8em, align(left, {
    set par(first-line-indent: 0pt)
    text(size: tamano-fuente - 2pt)[_Nota._ #it]
  }))

  // Formato de las descripciones de figuras y tablas
  show figure.caption: set align(left)
  set figure.caption(position: top)

  show figure.caption: it => block(width: 100%)[
    #set text(size: tamano-fuente - 2pt)
    #set par(spacing: 1em)
    #strong[#it.supplement #context it.counter.display(it.numbering)]
    #emph[#it.body]
  ]

  // Páginas iniciales: cada una con su título, en su página y en el índice
  let portadilla(nombre, cuerpo) = {
    heading(level: 1, numbering: none, outlined: true, nombre)
    cuerpo
  }
  // En el orden de las pautas del centro
  if not apagado(agradecimientos) { portadilla([Agradecimientos], agradecimientos) }
  if not apagado(resumen) { portadilla([Resumen], resumen) }
  if not apagado(abstract) { portadilla([Abstract], text(lang: "en", abstract)) }

  // Índice general (capítulos en negrita)
  {
    show outline.entry.where(level: 1): it => {
      v(12pt, weak: true)
      strong(it)
    }
    outline(depth: 2, indent: auto)
  }

  // Extensión: el índice (la palabra «Índice» y el texto de cada entrada, sin
  // números de apartado ni de página) más los capítulos hasta las conclusiones.
  // No cuentan las páginas iniciales, la bibliografía, los anexos, el glosario,
  // las listas ni lo que hay en `sin-contar`.
  if contar-palabras {
    let total = word-count-of(body, exclude: sin-contar).words
    context {
      let cuerpo = total - state("visillos-palabras-anexos", 0).final()
      let entradas = query(heading.where(outlined: true)).filter(h => h.level <= 2)
      let indice = 1 + entradas.map(h => word-count-of(h.body, exclude: sin-contar).words).sum(default: 0)
      let palabras = indice + cuerpo
      v(1.5em)
      set par(first-line-indent: 0pt)
      let aviso(texto) = align(right, text(style: "italic", texto))
      aviso[Extensión: #palabras palabras (índice: #indice; capítulos: #cuerpo)]
      if palabras < 6000 or palabras > 8000 {
        aviso[La memoria debe tener entre 6.000 y 8.000 palabras.]
      }
      if not apagado(resumen) {
        let palabras-resumen = word-count-of(resumen, exclude: sin-contar).words
        if palabras-resumen > 250 {
          aviso[El resumen tiene #palabras-resumen palabras. Máximo: 250.]
        }
      }
    }
  }

  // Cuerpo del documento: numeración arábiga y cabecera con el capítulo actual
  set page(
    numbering: "1",
    header: context {
      let pagina = here().page()
      // En la página donde arranca un capítulo no hay cabecera
      if query(heading.where(level: 1)).any(h => h.location().page() == pagina) { return }
      let previos = query(selector(heading.where(level: 1)).before(here()))
      if previos.len() == 0 { return }
      let capitulo = previos.last()
      let numero = if capitulo.numbering == none { [] } else {
        [#numbering("1.", counter(heading).at(capitulo.location()).first()) ]
      }
      align(lado-de(pagina), text(tamano-fuente - 2pt, style: "italic", numero + capitulo.body))
    },
    footer: context align(lado-de(here().page()), counter(page).display("1")),
  )
  counter(page).update(1)

  // Bibliografía, antes de los anexos: sustituye a la marca que pone `anexos`.
  // Si el trabajo no tiene anexos, va detrás del último capítulo.
  let hay-bibliografia = not apagado(bibliografia)
  show <visillos-anexos>: it => {
    if hay-bibliografia { bibliografia }
    it
  }

  // AQUÍ SE VOLCARÁ EL TEXTO DEL ALUMNO
  body

  if hay-bibliografia {
    context if query(<visillos-anexos>).len() == 0 { bibliografia }
  }

  // Listas finales de figuras y tablas, con el número "capítulo.n" de cada una.
  // Con auto, la lista solo aparece si el documento tiene elementos de su tipo.
  let lista-de(nombre, tipo, modo) = context {
    if modo == true or (modo == auto and query(figure.where(kind: tipo)).len() > 0) {
      heading(level: 1, numbering: none, outlined: true, nombre)
      show outline.entry: it => context {
        let el = it.element
        v(12pt, weak: true)
        strong(it.indented(
          [#el.supplement #numero-en-capitulo(counter(figure.where(kind: tipo)), el.location())],
          it.inner(),
        ))
      }
      outline(title: none, target: figure.where(kind: tipo))
    }
  }
  lista-de([Lista de figuras], image, lista-figuras)
  lista-de([Lista de tablas], table, lista-tablas)

  // Documentos del programa: copian el texto de los modelos de la coordinación
  // y toman los datos de la portada. Cada uno en una cara, con interlineado
  // sencillo, sin cabecera ni número de página, y sin consumir ninguno.
  let documento(nombre, contenido) = {
    page(header: none, footer: none, {
      set par(leading: 0.15em, spacing: 0.9em)
      if logos-documentos.len() > 0 {
        grid(
          columns: logos-documentos.len(),
          column-gutter: 1fr,
          align: horizon,
          ..logos-documentos.map(logo => { set image(height: 1.5cm); logo }),
        )
      }
      align(right, text(tamano-fuente - 3pt, upper[Coordinación del Bachillerato de Excelencia]))
      v(1fr)
      align(center, text(tamano-fuente + 2pt, weight: "bold", smallcaps(nombre)))
      v(1fr)
      contenido
      v(2fr)
    })
    counter(page).update(n => n - 1)
  }
  let hueco(ancho) = box(width: ancho, stroke: (bottom: 0.5pt), height: 0.8em)
  let firma(quien) = {
    set par(first-line-indent: 0pt)
    align(right)[En #lugar, #lower(fecha).]
    if quien != none { v(1em); quien }
    v(2.5em)
    [Firma: #hueco(7cm)]
  }

  if carta-tutor == true {
    documento(
      [Informe de visto bueno y autorización \ para la presentación del proyecto de investigación],
      [
        #set par(first-line-indent: 0pt)
        #align(center)[Curso académico: #if curso == none { hueco(3cm) } else { curso }]

        *1. Datos del proyecto*

        #table(
          columns: (auto, 1fr),
          inset: 6pt,
          strong[Título del proyecto], titulo,
          strong[Alumno/a], autor,
          strong[Tutor/a], supervisor,
        )

        *2. Declaración del tutor/a*

        D./D.ª #supervisor, profesor/a del centro y tutor/a del proyecto de investigación anteriormente identificado,

        *HACE CONSTAR:*

        #set par(first-line-indent: (amount: sangria, all: true))
        Que ha realizado el seguimiento y la supervisión académica del proyecto de investigación durante su proceso de elaboración, de acuerdo con las funciones propias de la tutoría.

        Que ha tenido acceso a la versión final del trabajo y que, a su juicio, este reúne las condiciones académicas y formales necesarias para su presentación, de conformidad con las orientaciones y los requisitos establecidos para los proyectos de investigación del programa de Bachillerato de Excelencia.

        Que, en consecuencia, otorga su visto bueno y autoriza la presentación y exposición pública del citado proyecto ante la comisión evaluadora correspondiente.

        La presente autorización acredita la conformidad del tutor con la presentación del trabajo, sin que implique su aprobación definitiva ni sustituya la evaluación que corresponde a la comisión evaluadora.

        Y para que así conste, firma el presente documento.

        #firma[El/La tutor/a del proyecto]
      ],
    )
  }

  if declaracion-integridad == true {
    documento([Compromiso de integridad académica], [
      Yo, #autor, alumno/a de 2.º de Bachillerato de Excelencia del #instituto de #lugar, declaro que el Trabajo de Investigación con título «#titulo» que presento es fruto de mi propio esfuerzo y dedicación personal.

      Soy consciente de que es mi responsabilidad evitar cualquier forma de plagio, dando siempre el reconocimiento adecuado a las fuentes utilizadas.

      Entiendo que el plagio puede adoptar diversas formas, todas ellas constituyendo una falta grave contra la honestidad académica y la propiedad intelectual:

      - Presentar como propio el trabajo o parte del trabajo de otra persona.
      - Utilizar palabras, ideas, imágenes o resultados de otros sin la debida cita.
      - Manipular o falsear información con el fin de obtener ventajas académicas.
      - Copiar textos producidos por herramientas de Inteligencia Artificial.

      Declaro que asumo el compromiso de respetar los principios de honestidad, rigor e integridad académica, y acepto las consecuencias derivadas de su incumplimiento según lo establecido por mi centro educativo. Con mi firma, manifiesto que soy plenamente consciente de la importancia de la honestidad en la investigación y asumo la responsabilidad de la originalidad de mi trabajo.

      #firma(none)
    ])
  }
}

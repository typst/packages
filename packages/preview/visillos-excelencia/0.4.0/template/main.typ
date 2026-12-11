#import "@preview/visillos-excelencia:0.4.0": *

// Aquí configuras los datos de tu proyecto.
// (El trabajo de ejemplo es inventado: sustituye los capítulos por los tuyos.)
#show: proyecto.with(
  titulo: "¿Cuánto tarda en enfriarse un café?",
  autor: "Lucía Martín Ortega",
  supervisor: "Elena Gómez Prieto",
  instituto: "IES Carmen Martín Gaite",
  lugar: "Navalcarnero",
  fecha: "Mayo de 2026", // Mes y año de entrega
  logo: image("Logo.svg", width: 30%),

  // Formato de las pautas del centro: Times New Roman de 12 pt, márgenes de
  // 2,54 cm, doble espacio y sangría de 1,27 cm. Si Times New Roman no está
  // instalada (en typst.app, súbela al proyecto), se usa Libertinus Serif.
  // fuente: "Times New Roman",
  // tamano-fuente: 12pt,
  // margen: 2.54cm,
  // interlineado: 2em,      // 2em es doble espacio; 1.15em, sencillo
  // sangria: 1.27cm,        // 0pt para quitarla
  // salto-de-pagina-en-capitulo: true, // false: los capítulos siguen en la misma página
  // color-acento: rgb("#279985"), // Color de los títulos
  doble-cara: false, // Pon true si vas a imprimir a doble cara (capítulos en página impar)
  contar-palabras: false, // Pon true para ver bajo el índice la extensión (6.000 a 8.000 palabras)

  // Páginas iniciales: la plantilla les pone título, página propia y entrada en el índice.
  // Cualquier pieza opcional se quita poniendo false (o none), o borrando su línea.
  agradecimientos: include "Archivos/00_3_Agradecimientos.typ",
  resumen: include "Archivos/00_2_Resumen.typ", // Máximo 250 palabras
  abstract: include "Archivos/00_1_Abstract.typ",

  // Bibliografía: tus fuentes van en referencias.yaml. Va antes de los anexos.
  bibliografia: bibliography(
    "referencias.yaml",
    style: "american-psychological-association",
    title: "Referencias bibliográficas",
  ),

  // Listas de figuras y tablas (van al final). Por defecto salen solas si el
  // documento tiene figuras o tablas. Para forzarlas:
  // lista-figuras: true,  // o false para quitarla
  // lista-tablas: true,   // o false para quitarla

  // Visto bueno del tutor y compromiso de integridad: al final, sin número de
  // página ni entrada en el índice. Toman los datos de arriba; se firman a mano.
  carta-tutor: true,
  declaracion-integridad: true,
  curso: "2025-2026", // Curso académico; sale en el visto bueno
  // Logos de la cabecera de los dos documentos (súbelos a tu proyecto):
  // logos-documentos: (image("Logos/centro.png"), image("Logos/excelencia.png")),
)

// ==========================================
// INCLUYE AQUÍ LOS ARCHIVOS DE TU PROYECTO
// ==========================================

// Capítulos, con los apartados que piden las pautas
#include "Archivos/01_Introducción.typ"
#include "Archivos/02_Capítulo 1.typ" // Antecedentes
#include "Archivos/02_Capítulo 2.typ" // Hipótesis y objetivos de la investigación
#include "Archivos/02_Capítulo 3.typ" // Materiales y métodos
#include "Archivos/02_Capítulo 4.typ" // Resultados y discusión
// #include "Archivos/02_Capítulo 5.typ" // Quita las barras (//) para añadir más capítulos
#include "Archivos/03_Conclusión.typ"

// A partir de aquí, cada "==" es un anexo numerado (Anexo I, Anexo II…).
// La bibliografía se coloca sola justo antes.
#show: anexos
#include "Archivos/04_Anexos.typ"
#include "Archivos/05_Glosario.typ"

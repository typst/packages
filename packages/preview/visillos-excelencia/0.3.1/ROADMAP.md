# ROADMAP — visillos-excelencia

Lo que está por hacer o por decidir. Lo ya hecho pero sin comprobar está en
`TESTING.md`.

## Pendiente

### Mantener a la par con luisito-u
Estado: **abierto**. `luisito-u` es una copia de esta plantilla con otra portada y
otras fuentes, y comparte la misma configuración del `main.typ` (basta con cambiar
el import). Cualquier arreglo o parámetro nuevo de `lib.typ` hay que llevarlo
también a `luisito-u`.

### ¿Bibliografía antes de los anexos?
Estado: **por decidir**. Ahora el orden es: capítulos → anexos → glosario →
bibliografía → listas. En muchos trabajos académicos la bibliografía va antes de los
anexos. Cambiarlo moverá la bibliografía en los proyectos de los alumnos que
actualicen.

### Validar parámetros (menor)
Estado: **propuesta**. `lista-figuras`, `lista-tablas`, `doble-cara` y
`contar-palabras` aceptan cualquier valor sin avisar. Un `assert` con mensaje claro
ayudaría a los alumnos que se equivoquen al escribirlos.

### Pruebas automáticas (menor)
Estado: **propuesta**. Un documento de prueba en `tests/` con dos capítulos,
figuras, tablas, ecuaciones, referencias y anexos, compilado a una y doble cara.
De momento basta con `TESTING.md`.

## Comprobaciones cerradas

- La 0.3.0 está disponible en Typst Universe. El
  [PR de publicación](https://github.com/typst/packages/pull/6140)
  se integró el 21 de octubre de 2026.
- El ejemplo compila con Typst 0.13.0, el mínimo declarado. Esa versión
  muestra avisos de la dependencia transitiva Elembic 1.1.1.

## Descartado (no re-proponer)

- **`abstract: true` buscando solo su fichero.** Un paquete no puede abrir ficheros
  de la carpeta del alumno: las rutas tienen que escribirse en el `main.typ`.
- **Logo como tupla `("Logo.svg", 30%)`** y **bibliografía como
  `("apa", "Bibliografía")`**: mismo problema de rutas, quitan flexibilidad y
  cambiarían el `main.typ` de quien ya usa la plantilla.

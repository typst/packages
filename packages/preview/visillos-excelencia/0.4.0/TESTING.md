# TESTING — visillos-excelencia

Comprobaciones manuales: cosas ya hechas que falta verificar a mano. Se marcan al
comprobarlas.

## Cómo compilar el código del repositorio

Desde la raíz del repositorio, crea una carpeta de paquetes temporal que apunte
a esta copia y compila con ella:

```bash
ruta_prueba=$(mktemp -d)
mkdir -p "$ruta_prueba/preview/visillos-excelencia"
ln -s "$PWD" "$ruta_prueba/preview/visillos-excelencia/0.4.0"
typst compile --package-path "$ruta_prueba" --root template template/main.typ "$ruta_prueba/visillos.pdf"
```

## 0.4.0

Comprobado ya al prepararla (11-12-2026, Typst 0.15.1): el ejemplo compila sin
avisos; orden de páginas portada → agradecimientos → resumen → abstract → índice →
capítulos → referencias → anexos → glosario → listas → visto bueno → compromiso; el
contador da 1.471 palabras (índice 90 y capítulos 1.381, igual que contando cada
fichero por separado); sin anexos, la bibliografía va al final; con
`salto-de-pagina-en-capitulo: false` los capítulos siguen en la misma página; y el
`main.typ` de la 0.3.1 compila cambiando solo el import.

- [ ] **Formato impreso.** Imprimir una página de texto al 100 %: márgenes de
      2,54 cm, Times New Roman de 12 pt, doble espacio (24 pt entre líneas), sangría
      de 1,27 cm y notas al pie de 10 pt con interlineado sencillo.
- [ ] **Documentos del programa.** Con `carta-tutor: true`, `declaracion-integridad:
      true` y tres logos en `logos-documentos`: cada documento cabe en una cara, los
      logos salen a la misma altura, los datos coinciden con la portada, la fecha es
      la de la portada y no hay número de página ni entrada en el índice. La página
      siguiente a ellos (si la hubiera) no salta un número.
- [ ] **typst.app sin Times New Roman.** Crear un proyecto desde la plantilla 0.4.0:
      compila con Libertinus Serif y un aviso de fuente; al subir los `.ttf` de
      Times New Roman, el aviso desaparece.
- [ ] **Proyecto de un alumno con la 0.3.1.** Cambiar solo el import a la 0.4.0:
      compila, con el formato nuevo. Si su `main.typ` tenía `interlineado: 1em`,
      sale apretado: hay que borrarlo (ver README).
- [ ] **Resumen largo.** Con un resumen de más de 250 palabras y
      `contar-palabras: true`, sale el aviso bajo el índice.

## 0.3.1

- [x] **Margen de los pies.** Con `doble-cara: true`, compilar el ejemplo completo
      y un proyecto con dos capítulos breves y sin portadillas. Al pasar de
      romanos a arábigos, verificar que el número queda a la izquierda en las
      páginas físicas pares y a la derecha en las impares. Con `doble-cara: false`
      comprobar que todos quedan a la derecha.

## 0.3.0

- [ ] **Capítulos sin import.** Ningún fichero de `template/Archivos/` empieza por
      `#import "@preview/visillos-excelencia…"`, y la plantilla compila igual.
- [ ] **Anexos numerados.** En el PDF, tras la Conclusión: «Anexos» sin número y
      después «Anexo I. Tablas de medidas» y «Anexo II. Fotografías del experimento».
      El índice los muestra igual.
- [ ] **Figuras y tablas de los anexos.** La tabla del Anexo I es «Tabla I.1» y la
      figura del Anexo II es «Figura II.1», también en las listas finales.
- [ ] **Citas a anexos.** En el Capítulo 3, la frase de ejemplo dice «…en el Anexo I…
      en el Anexo II», y al pulsar cada una salta a su anexo.
- [ ] **Anexos tras un capítulo con apartados.** Si el último capítulo antes de
      `#show: anexos` tiene `==` apartados, el primer anexo sigue siendo «Anexo I»
      (no «Anexo III»).
- [x] **Contador de palabras.** Con `contar-palabras: true`, debajo del índice del
      ejemplo sale «Extensión del trabajo: 1653 palabras». Con `false`, no sale
      el recuento.
- [ ] **El recuento es razonable en un proyecto real.** Comparar el número con el
      recuento de un procesador de textos sobre el mismo texto (sin figuras ni tablas):
      debe salir parecido.
- [ ] **Doble cara.** Con `doble-cara: true` los capítulos y los anexos empiezan en
      página impar.
- [ ] **typst.app.** Con la 0.3.0 ya publicada, crear un proyecto desde la plantilla
      en typst.app y comprobar que compila (incluido el contador, que usa el paquete
      `wordometer`).
- [ ] **Proyecto de un alumno con la 0.2.0.** Cambiar solo el import a la 0.3.0:
      debe compilar igual (los parámetros nuevos son opcionales). Los capítulos que
      importaban la 0.2.0 siguen funcionando, aunque cargan las dos versiones;
      conviene quitarles el import.
- [ ] **Convocatoria y fuente de portada.** Con `convocatoria: [Proyecto presentado
      para el …]` el texto sale centrado al pie de la portada; con
      `fuente-portada: "New Computer Modern"` cambia solo la portada.
- [ ] **Intercambio con luisito-u.** Copiar `template/` de luisito-u, cambiar su
      import por `@preview/visillos-excelencia:0.3.0` y compilar: sale el
      documento con la portada de visillos, sin errores.
- [ ] **Trabajo de ejemplo.** Leer el PDF de la plantilla de principio a fin: que no
      haya «??» ni citas rotas, que las gráficas usen el mismo color para los puntos
      y su curva, y que los números del texto (k, tiempos, 10.3 °C) coincidan con
      las tablas.
- [ ] **Datos desde el CSV.** Cambiar un valor en `Archivos/Datos/enfriamiento.csv`:
      cambian a la vez la tabla del Anexo I y las dos gráficas.
- [ ] **figura con borde y nota.** En la Figura 4.1 (montaje), borde negro completo
      y debajo «*Nota.* Elaboración propia.» en letra pequeña; la Figura 5.1 y la
      Tabla 5.2 también llevan nota (numeración desde la 0.4.0). Con `borde: false` o sin `nota:`, desaparecen
      sin romper nada, y `@fig-montaje` sigue citando la figura.

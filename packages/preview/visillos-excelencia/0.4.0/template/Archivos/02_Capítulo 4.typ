// Las gráficas usan el paquete lilaq. Se importa en el capítulo que lo usa.
#import "@preview/lilaq:0.6.0" as lq
#import "funciones.typ": figura

// Los datos se leen del fichero CSV: si cambias un dato allí, cambian a la vez
// la tabla del Anexo I y las dos gráficas de este capítulo.
#let datos = csv("Datos/enfriamiento.csv", row-type: dictionary)
#let tiempo = datos.map(f => float(f.tiempo))
#let sin-tapa = datos.map(f => float(f.sin_tapa))
#let con-tapa = datos.map(f => float(f.con_tapa))

// Valores del ajuste (ver la tabla de resultados) y temperatura ambiente
#let t-amb = 22.0
#let k-sin = 0.0451
#let k-con = 0.0280
#let modelo(k) = t => t-amb + (85.0 - t-amb) * calc.exp(-k * t)

// Un color para cada taza: el mismo en los puntos y en su curva
#let azul = rgb("#3a7dc9")
#let naranja = rgb("#e08a1e")

= Resultados y discusión <resultados>

== Medidas

La @tab-resumen recoge las temperaturas cada 10 minutos. Todas las medidas, cada 2 minutos, están en el @anexo-datos.

#figure(
  table(
    columns: 3,
    table.header[*Tiempo (min)*][*Sin tapa (°C)*][*Con tapa (°C)*],
    [0], [85.0], [85.0],
    [10], [61.8], [69.6],
    [20], [47.7], [57.9],
    [30], [38.1], [49.3],
    [40], [32.3], [42.6],
  ),
  caption: [Temperatura del café cada 10 minutos],
) <tab-resumen>

A los 40 minutos, el café de la taza tapada está 10.3 °C más caliente que el de la taza sin tapa.

== Curvas de enfriamiento

La @fig-curvas representa todas las medidas junto con la curva del modelo de Newton, ecuación @eq-solucion, para cada taza.

// figura también vale para gráficas y tablas: van en lugar de la ruta.
#figura(
  lq.diagram(
    width: 12cm,
    height: 7cm,
    xlabel: [Tiempo (min)],
    ylabel: [Temperatura (°C)],
    lq.plot(tiempo, sin-tapa, stroke: none, mark: "o", color: azul, label: [Sin tapa]),
    lq.plot(tiempo, con-tapa, stroke: none, mark: "s", color: naranja, label: [Con tapa]),
    lq.plot(lq.linspace(0, 40), modelo(k-sin), mark: none, color: azul),
    lq.plot(lq.linspace(0, 40), modelo(k-con), mark: none, color: naranja),
  ),
  titulo: [Temperatura del café frente al tiempo],
  nota: [Los puntos son las medidas y las líneas, el modelo de Newton con los valores de $k$ de la @tab-ajuste.],
) <fig-curvas>

== Ajuste al modelo

Si el enfriamiento sigue la ley de Newton, al representar $ln(T - T_a)$ frente al tiempo los puntos deben quedar alineados, como indica la ecuación @eq-lineal. La @fig-lineal muestra que es así en las dos tazas.

#figure(
  lq.diagram(
    width: 12cm,
    height: 6cm,
    xlabel: [Tiempo (min)],
    ylabel: $ln(T - T_a)$,
    lq.plot(tiempo, sin-tapa.map(temp => calc.ln(temp - t-amb)), stroke: none, mark: "o", color: azul, label: [Sin tapa]),
    lq.plot(tiempo, con-tapa.map(temp => calc.ln(temp - t-amb)), stroke: none, mark: "s", color: naranja, label: [Con tapa]),
  ),
  caption: [Linealización de las medidas],
) <fig-lineal>

Los resultados del ajuste por mínimos cuadrados están en la @tab-ajuste. El tiempo de semienfriamiento se calcula con la ecuación @eq-tiempo-medio.

#figura(
  table(
    columns: 3,
    table.header[][*Sin tapa*][*Con tapa*],
    [Constante de enfriamiento $k$ (min#super[−1])], [0.0451], [0.0280],
    [Coeficiente de determinación $R^2$], [0.9997], [0.9997],
    [Tiempo de semienfriamiento $t_(1\/2)$ (min)], [15.4], [24.7],
    [Tiempo hasta bajar de 60 °C (min)], [11.2], [18.0],
  ),
  titulo: [Resultados del ajuste al modelo de Newton],
  nota: [Ajuste por mínimos cuadrados de $ln(T - T_a)$ frente a $t$, con $T_a = 22.0$ °C.],
) <tab-ajuste>

== ¿Se cumple la ley de Newton?

Sí, y con mucha precisión. En las dos tazas, los puntos de la @fig-lineal quedan prácticamente sobre una recta y el coeficiente de determinación es $R^2 = 0.9997$ (@tab-ajuste). Las curvas del modelo de la @fig-curvas pasan por todas las medidas, y la temperatura inicial que da el ajuste (84.9 °C) coincide casi exactamente con la medida (85.0 °C).

== El efecto de la tapa

La constante de enfriamiento de la taza sin tapa es $0.0451 \/ 0.0280 approx 1.6$ veces la de la taza tapada. Como la cerámica, el volumen de café y el ambiente eran iguales, la diferencia se debe a lo que ocurre en la superficie: con la tapa, el vapor no escapa y se pierde mucho menos calor por evaporación y por convección. Esto confirma nuestra hipótesis y coincide con lo que describe #cite(<vollmer2009>, form: "prose").

// #cite(<etiqueta>, form: "prose") escribe el autor dentro de la frase,
// por ejemplo «Vollmer (2009)», en lugar de «(Vollmer, 2009)».

== Fuentes de error

Las principales fuentes de error del experimento son:

- *La posición de la sonda.* El café no está a la misma temperatura en el centro que junto a las paredes.
- *La lectura del tiempo.* Leer el termómetro y el cronómetro a la vez introduce un retraso de uno o dos segundos.
- *La temperatura ambiente.* Supusimos que era constante, pero pudo variar unas décimas durante los 40 minutos.

Ninguna de ellas parece importante, porque el ajuste es casi perfecto.

== Limitaciones

La ley de Newton es una aproximación: supone que la pérdida de calor es proporcional a la diferencia de temperaturas, lo que deja de ser cierto cuando esa diferencia es muy grande o cuando la evaporación domina @vollmer2009. En el rango de temperaturas de una taza de café (de 85 °C a 30 °C) la aproximación funciona muy bien, como muestran nuestros datos, pero no conviene extrapolar el modelo a temperaturas mucho más altas.

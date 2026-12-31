// Every visible string, by language (`text.lang`). Unknown languages fall back to English.
// `decimal`: decimal mark. `sine`: "sin" or "sen". `open`: true writes open intervals as ]a, b[.
// Any entry can be replaced with the `terms` argument of `autoplot`.

#let _en = (
  decimal: ".", sine: "sin", open: false,
  va: "VA", ha: "HA", oa: "OA",
  domain: "Domain", per-period: "In each period:", one-period: "one period is studied",
  symmetry: "Symmetry", even: "Even", even-about: [symmetric about the $y$-axis],
  odd: "Odd", odd-about: "symmetric about the origin", neither: "Neither even nor odd.", periodic: "Periodic with period",
  intercepts: "Intercepts", x-axis: [$x$-axis], y-axis: [$y$-axis], no-cut: "none.", all-zero: "the function is zero on",
  asymptotes: "Asymptotes", vertical: "Vertical", horizontal: "Horizontal", oblique: "Oblique", as-x: "as", none-found: "None.",
  monotony: "Intervals of increase and relative extrema", increasing: "Increasing on", decreasing: "Decreasing on",
  max: "Max.", min: "Min.", inflection: "I. P.", rel-max: "Relative maximum at", rel-min: "Relative minimum at", no-extrema: "No relative extrema.",
  curvature: "Concavity and inflection points", convex: "Concave up", concave: "Concave down",
  no-inflections: "No inflection points.", inflections: "Inflection points:",
  crossings: "Intersections of the graphs", no-crossings: "They do not intersect.", graph: "Graph",
  oscillating: "Non-periodic oscillating function. Studied only between", and-word: "and",
  incomplete: "autoplot cannot guarantee that this result is complete. Check it before using it.",
)

#let _es = (
  decimal: ",", sine: "sen", open: false,
  va: "AV", ha: "AH", oa: "AO",
  domain: "Dominio", per-period: "En cada periodo:", one-period: "se estudia un periodo",
  symmetry: "Simetría", even: "Par", even-about: [simétrica respecto del eje $y$],
  odd: "Impar", odd-about: "simétrica respecto del origen", neither: "No es par ni impar.", periodic: "Periódica de periodo",
  intercepts: "Puntos de corte", x-axis: [Eje $x$], y-axis: [Eje $y$], no-cut: "no lo corta.", all-zero: "toda la función vale 0 en",
  asymptotes: "Asíntotas", vertical: "Vertical", horizontal: "Horizontal", oblique: "Oblicua", as-x: "cuando", none-found: "No tiene.",
  monotony: "Monotonía y extremos relativos", increasing: "Crece en", decreasing: "Decrece en",
  max: "Máx.", min: "Mín.", inflection: "P. I.", rel-max: "Máximo relativo en", rel-min: "Mínimo relativo en", no-extrema: "No tiene extremos relativos.",
  curvature: "Curvatura y puntos de inflexión", convex: "Es convexa", concave: "Es cóncava",
  no-inflections: "No tiene puntos de inflexión.", inflections: "Puntos de inflexión:",
  crossings: "Puntos de corte de las gráficas", no-crossings: "No se cortan.", graph: "Gráfica",
  oscillating: "Función oscilante no periódica. Solo se estudia entre", and-word: "y",
  incomplete: "autoplot no puede asegurar que este resultado esté completo. Revísalo antes de usarlo.",
)

#let _ca = (
  decimal: ",", sine: "sin", open: false,
  va: "AV", ha: "AH", oa: "AO",
  domain: "Domini", per-period: "En cada període:", one-period: "s'estudia un període",
  symmetry: "Simetria", even: "Parella", even-about: [simètrica respecte de l'eix $y$],
  odd: "Senar", odd-about: "simètrica respecte de l'origen", neither: "No és parella ni senar.", periodic: "Periòdica de període",
  intercepts: "Punts de tall", x-axis: [Eix $x$], y-axis: [Eix $y$], no-cut: "no el talla.", all-zero: "tota la funció val 0 en",
  asymptotes: "Asímptotes", vertical: "Vertical", horizontal: "Horitzontal", oblique: "Obliqua", as-x: "quan", none-found: "No en té.",
  monotony: "Monotonia i extrems relatius", increasing: "Creix en", decreasing: "Decreix en",
  max: "Màx.", min: "Mín.", inflection: "P. I.", rel-max: "Màxim relatiu en", rel-min: "Mínim relatiu en", no-extrema: "No té extrems relatius.",
  curvature: "Curvatura i punts d'inflexió", convex: "És convexa", concave: "És còncava",
  no-inflections: "No té punts d'inflexió.", inflections: "Punts d'inflexió:",
  crossings: "Punts de tall de les gràfiques", no-crossings: "No es tallen.", graph: "Gràfica",
  oscillating: "Funció oscil·lant no periòdica. Només s'estudia entre", and-word: "i",
  incomplete: "autoplot no pot assegurar que aquest resultat sigui complet. Revisa'l abans de fer-lo servir.",
)

#let _fr = (
  decimal: ",", sine: "sin", open: true,
  va: "AV", ha: "AH", oa: "AO",
  domain: "Ensemble de définition", per-period: "Sur chaque période :", one-period: "on étudie une période",
  symmetry: "Parité", even: "Paire", even-about: "symétrique par rapport à l'axe des ordonnées",
  odd: "Impaire", odd-about: "symétrique par rapport à l'origine", neither: "Ni paire ni impaire.", periodic: "Périodique de période",
  intercepts: "Intersections avec les axes", x-axis: "Axe des abscisses", y-axis: "Axe des ordonnées", no-cut: "aucune.", all-zero: "la fonction est nulle sur",
  asymptotes: "Asymptotes", vertical: "Verticale", horizontal: "Horizontale", oblique: "Oblique", as-x: "quand", none-found: "Aucune.",
  monotony: "Variations et extremums locaux", increasing: "Croissante sur", decreasing: "Décroissante sur",
  max: "Max.", min: "Min.", inflection: "P. I.", rel-max: "Maximum local en", rel-min: "Minimum local en", no-extrema: "Pas d'extremum local.",
  curvature: "Convexité et points d'inflexion", convex: "Convexe", concave: "Concave",
  no-inflections: "Pas de point d'inflexion.", inflections: "Points d'inflexion :",
  crossings: "Intersections des courbes", no-crossings: "Elles ne se coupent pas.", graph: "Courbe représentative",
  oscillating: "Fonction oscillante non périodique. Étude limitée à l'intervalle entre", and-word: "et",
  incomplete: "autoplot ne peut pas garantir que ce résultat soit complet. Vérifiez-le avant de l'utiliser.",
)

#let _pt = (
  decimal: ",", sine: "sen", open: true,
  va: "AV", ha: "AH", oa: "AO",
  domain: "Domínio", per-period: "Em cada período:", one-period: "estuda-se um período",
  symmetry: "Paridade", even: "Par", even-about: [simétrica em relação ao eixo $y$],
  odd: "Ímpar", odd-about: "simétrica em relação à origem", neither: "Não é par nem ímpar.", periodic: "Periódica de período",
  intercepts: "Interseções com os eixos", x-axis: [Eixo $x$], y-axis: [Eixo $y$], no-cut: "não o interseta.", all-zero: "a função é nula em",
  asymptotes: "Assíntotas", vertical: "Vertical", horizontal: "Horizontal", oblique: "Oblíqua", as-x: "quando", none-found: "Não tem.",
  monotony: "Monotonia e extremos relativos", increasing: "Crescente em", decreasing: "Decrescente em",
  max: "Máx.", min: "Mín.", inflection: "P. I.", rel-max: "Máximo relativo em", rel-min: "Mínimo relativo em", no-extrema: "Não tem extremos relativos.",
  curvature: "Concavidade e pontos de inflexão", convex: "Concavidade voltada para cima", concave: "Concavidade voltada para baixo",
  no-inflections: "Não tem pontos de inflexão.", inflections: "Pontos de inflexão:",
  crossings: "Interseções dos gráficos", no-crossings: "Não se intersetam.", graph: "Gráfico",
  oscillating: "Função oscilante não periódica. Só é estudada entre", and-word: "e",
  incomplete: "O autoplot não pode garantir que este resultado esteja completo. Verifique-o antes de o usar.",
)

#let _de = (
  decimal: ",", sine: "sin", open: false,
  va: "SA", ha: "WA", oa: "SchA",
  domain: "Definitionsbereich", per-period: "In jeder Periode:", one-period: "eine Periode wird untersucht",
  symmetry: "Symmetrie", even: "Gerade", even-about: [achsensymmetrisch zur $y$-Achse],
  odd: "Ungerade", odd-about: "punktsymmetrisch zum Ursprung", neither: "Weder gerade noch ungerade.", periodic: "Periodisch mit der Periode",
  intercepts: "Achsenschnittpunkte", x-axis: [$x$-Achse], y-axis: [$y$-Achse], no-cut: "keine.", all-zero: "die Funktion ist null auf",
  asymptotes: "Asymptoten", vertical: "Senkrecht", horizontal: "Waagerecht", oblique: "Schief", as-x: "für", none-found: "Keine.",
  monotony: "Monotonie und Extrempunkte", increasing: "Steigend auf", decreasing: "Fallend auf",
  max: "HP", min: "TP", inflection: "WP", rel-max: "Lokales Maximum bei", rel-min: "Lokales Minimum bei", no-extrema: "Keine Extrempunkte.",
  curvature: "Krümmung und Wendepunkte", convex: "Linksgekrümmt", concave: "Rechtsgekrümmt",
  no-inflections: "Keine Wendepunkte.", inflections: "Wendepunkte:",
  crossings: "Schnittpunkte der Graphen", no-crossings: "Sie schneiden sich nicht.", graph: "Graph",
  oscillating: "Nichtperiodisch schwingende Funktion. Untersucht nur zwischen", and-word: "und",
  incomplete: "autoplot kann nicht garantieren, dass dieses Ergebnis vollständig ist. Bitte vor der Verwendung prüfen.",
)

#let _it = (
  decimal: ",", sine: "sen", open: false,
  va: "AV", ha: "AOr", oa: "AOb",
  domain: "Dominio", per-period: "In ogni periodo:", one-period: "si studia un periodo",
  symmetry: "Simmetria", even: "Pari", even-about: [simmetrica rispetto all'asse $y$],
  odd: "Dispari", odd-about: "simmetrica rispetto all'origine", neither: "Né pari né dispari.", periodic: "Periodica di periodo",
  intercepts: "Intersezioni con gli assi", x-axis: [Asse $x$], y-axis: [Asse $y$], no-cut: "nessuna.", all-zero: "la funzione è nulla in",
  asymptotes: "Asintoti", vertical: "Verticale", horizontal: "Orizzontale", oblique: "Obliquo", as-x: "per", none-found: "Nessuno.",
  monotony: "Monotonia ed estremi relativi", increasing: "Crescente in", decreasing: "Decrescente in",
  max: "Max.", min: "Min.", inflection: "Fl.", rel-max: "Massimo relativo in", rel-min: "Minimo relativo in", no-extrema: "Nessun estremo relativo.",
  curvature: "Concavità e punti di flesso", convex: "Concavità verso l'alto", concave: "Concavità verso il basso",
  no-inflections: "Nessun punto di flesso.", inflections: "Punti di flesso:",
  crossings: "Intersezioni dei grafici", no-crossings: "Non si intersecano.", graph: "Grafico",
  oscillating: "Funzione oscillante non periodica. Studiata solo tra", and-word: "e",
  incomplete: "autoplot non può garantire che questo risultato sia completo. Controllalo prima di usarlo.",
)

#let _gl = (
  decimal: ",", sine: "sen", open: false,
  va: "AV", ha: "AH", oa: "AO",
  domain: "Dominio", per-period: "En cada período:", one-period: "estúdase un período",
  symmetry: "Simetría", even: "Par", even-about: [simétrica respecto do eixe $y$],
  odd: "Impar", odd-about: "simétrica respecto da orixe", neither: "Non é par nin impar.", periodic: "Periódica de período",
  intercepts: "Puntos de corte", x-axis: [Eixe $x$], y-axis: [Eixe $y$], no-cut: "non o corta.", all-zero: "toda a función vale 0 en",
  asymptotes: "Asíntotas", vertical: "Vertical", horizontal: "Horizontal", oblique: "Oblicua", as-x: "cando", none-found: "Non ten.",
  monotony: "Monotonía e extremos relativos", increasing: "Crece en", decreasing: "Decrece en",
  max: "Máx.", min: "Mín.", inflection: "P. I.", rel-max: "Máximo relativo en", rel-min: "Mínimo relativo en", no-extrema: "Non ten extremos relativos.",
  curvature: "Curvatura e puntos de inflexión", convex: "É convexa", concave: "É cóncava",
  no-inflections: "Non ten puntos de inflexión.", inflections: "Puntos de inflexión:",
  crossings: "Puntos de corte das gráficas", no-crossings: "Non se cortan.", graph: "Gráfica",
  oscillating: "Función oscilante non periódica. Só se estuda entre", and-word: "e",
  incomplete: "autoplot non pode asegurar que este resultado estea completo. Revísao antes de usalo.",
)

#let _eu = (
  decimal: ",", sine: "sin", open: false,
  va: "AB", ha: "AH", oa: "AZ",
  domain: "Definizio-eremua", per-period: "Periodo bakoitzean:", one-period: "periodo bat aztertzen da",
  symmetry: "Simetria", even: "Bikoitia", even-about: [$y$ ardatzarekiko simetrikoa],
  odd: "Bakoitia", odd-about: "jatorriarekiko simetrikoa", neither: "Ez da bikoitia ez bakoitia.", periodic: "Periodikoa, periodoa:",
  intercepts: "Ardatzekiko ebaki-puntuak", x-axis: [$x$ ardatza], y-axis: [$y$ ardatza], no-cut: "ez du ebakitzen.", all-zero: "funtzioa 0 da tarte honetan:",
  asymptotes: "Asintotak", vertical: "Bertikala", horizontal: "Horizontala", oblique: "Zeiharra", as-x: "non", none-found: "Ez du.",
  monotony: "Monotonia eta mutur erlatiboak", increasing: "Gorakorra:", decreasing: "Beherakorra:",
  max: "Max.", min: "Min.", inflection: "I. P.", rel-max: "Maximo erlatiboa:", rel-min: "Minimo erlatiboa:", no-extrema: "Ez du mutur erlatiborik.",
  curvature: "Kurbadura eta inflexio-puntuak", convex: "Ganbila", concave: "Ahurra",
  no-inflections: "Ez du inflexio-punturik.", inflections: "Inflexio-puntuak:",
  crossings: "Grafikoen ebaki-puntuak", no-crossings: "Ez dute elkar ebakitzen.", graph: "Grafikoa",
  oscillating: "Funtzio oszilakor ez-periodikoa. Tarte honetan bakarrik aztertzen da:", and-word: "eta",
  incomplete: "autoplot-ek ezin du bermatu emaitza hau osoa denik. Egiaztatu erabili aurretik.",
)

#let languages = (en: _en, es: _es, ca: _ca, fr: _fr, pt: _pt, de: _de, it: _it, gl: _gl, eu: _eu)

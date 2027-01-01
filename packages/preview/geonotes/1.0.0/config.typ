// ============================================================================
// GeoNotes — Configurazione centralizzata del template
// ============================================================================
// Tutte le opzioni tipografiche, cromatiche, di impaginazione, spaziatura,
// tabelle, note a piè di pagina e componenti didattici sono definite qui e
// possono essere sovrascritte globalmente oppure passate a `#show: geonotes.with(...)`.

#let geonotes-config = (
  // Metadati editoriali
  titolo: "Appunti di Scienze della Terra",
  sottotitolo: none,
  autore: none,
  docente: none,
  corso: none,
  anno: none,
  istituzione: none,
  descrizione: none,

  // Formato pagina e margini (fronte-retro A4)
  formato: "a4",
  margini: (
    inside: 25mm,
    outside: 20mm,
    top: 22mm,
    bottom: 23mm,
  ),

  // Paginazione e intestazioni
  // Sia pagine pari sia dispari mantengono il riferimento fisso al capitolo corrente
  numerazione: "outer", // "outer" | "inner" | "center" | "none"
  stile-numero-pagina: "1",
  intestazione-pari: "capitolo", // "capitolo" | "titolo" | "none"
  intestazione-dispari: "capitolo", // "capitolo" | "titolo" | "sezione" | "none"
  linea-intestazione: true,
  intestazione-capitolo: false,

  // Tipografia e localizzazione
  lingua: "it",
  regione: "IT",
  dimensione-testo: 11.5pt,
  font: (
    // Famiglie note come disponibili nell'ambiente Oleafly che ha prodotto
    // i log di partenza. Le famiglie mancanti non vengono elencate qui perché
    // Typst emette un warning per ogni nome sconosciuto anche se poi trova un
    // fallback. Chi dispone dei font preferiti può sostituire questi valori.
    testo: "Libertinus Serif",
    titoli: "Helvetica Neue",
    matematica: "New Computer Modern Math",
    codice: "Menlo",
  ),

  // Paragrafi e spaziatura generale
  interlinea: 1.3,
  spazio-paragrafi: 0.78em, // 0.7–0.8 em tra paragrafi consecutivi
  spazio-paragrafo-extra: 1.8em,
  allineamento: true,
  rientro: 0pt,

  // Architettura gerarchica e titoli
  // Soltanto i titoli di livello 1 (capitoli) sono numerati (profondita-numerazione: 1)
  stile-capitolo: "capitolo", // "capitolo" | "numerato" | "nessuno"
  nuova-pagina-capitolo: true, // true: nuova pagina (pari o dispari) | false: continua
  apertura-capitolo: "editoriale", // "editoriale" | "classica" | "compatta"
  numerazione-per-capitolo: true,
  profondita-numerazione: 1,
  spaziatura-titoli: (
    cap-sopra: 0pt,
    cap-sotto: 22pt,
    sez-sopra: 15pt, // 12–16 pt prima delle sezioni
    sez-sotto: 8pt,  // 6–9 pt dopo le sezioni
    sottosez-sopra: 12.5pt,
    sottosez-sotto: 6.5pt,
    par-sopra: 10.5pt,
    par-sotto: 5pt,
  ),

  // Copertina e indice
  copertina: true,
  retro-copertina-bianco: true,
  indice: "completo", // "completo" | "sintetico" | "nessuno"
  profondita-indice: 3, // Livelli 1, 2, 3 nell'indice; livello 4+ esclusi
  // Tipografia e respiro moderati per un indice leggibile anche su molti capitoli
  stile-indice: (
    capitolo-dimensione: 11.1pt,
    sezione-dimensione: 10.1pt,
    sottosezione-dimensione: 9.4pt,
    capitolo-sopra: 1.3em,
    capitolo-sotto: 0.45em,
    sezione-sopra: 0.56em,
    sezione-sotto: 0.2em,
    sottosezione-sopra: 0.28em,
    sottosezione-sotto: 0.16em,
  ),

  // Sistema cromatico centralizzato (vedi `modules/palette.typ`)
  tema: "Blu",
  monocromatico: false,
  colori: (
    definizione: "Blu",
    concetto: "Verde bosco",
    osservazione: "Arancio",
    attenzione: "Rosso",
    esempio: "Viola",
    approfondimento: "Magenta",
    riepilogo: "Porpora",
  ),

  // Riquadri didattici
  riquadri: (
    padding-x: 12pt,
    padding-y: 10pt,
    spessore-bordo: 2.5pt,
    raggio: 2.5pt,
    spazio-esterno: 12pt, // 10–14 pt tra callout consecutive e con il testo
    soglia-rottura: 11.5cm,
    numerazione-definizioni: true,
    numerazione-esempi: true,
  ),

  // Figure e formule
  spazio-figure: 1.3em,
  spazio-formule: 1.15em,

  // Tabelle
  tabelle: (
    righe-alternate: true,
    padding-x: 8pt,
    padding-y: 6.5pt,
  ),

  // Note a piè di pagina
  note-pie: (
    dimensione: 9.2pt, // 9–9.5 pt in EB Garamond / serif
    interlinea: 1.2,
    spazio-tra-note: 0.48em,
    distanza-testo: 1.25em,
    lunghezza-linea: 32%,
    spessore-linea: 0.5pt,
    colore-linea: auto, // auto usa una variante discreta del tema attivo
  ),

  // Bibliografia
  bibliografia: (
    titolo: "Bibliografia",
    stile: "chicago-author-date",
  ),
)

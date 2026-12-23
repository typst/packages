// Every label the package can display. Use these keys with `translate()`.
#let i18n-words = (
  author-and: "author-and",
  contents: "contents",
  page-numbering: "page-numbering",
  // Components
  npc: "npc",
  stats: "stats",
  traits: "traits",
  notes: "notes",
  location: "location",
  clue: "clue",
  handout: "handout",
  timeline: "timeline",
  scene: "scene",
  roll: "roll",
  result: "result",
  map: "map",
)

// Labels by language code (ISO 639-1). "en" is the fallback language.
// `page-numbering` is a template: see `format-numbering` in i18n.typ.
#let translations = state(
  "rpg-forge-translations",
  (
    en: (
      author-and: "and",
      contents: "Contents",
      page-numbering: "{page}",
      npc: "NPC",
      stats: "Stats",
      traits: "Traits",
      notes: "Notes",
      location: "Location",
      clue: "Clue",
      handout: "Handout",
      timeline: "Timeline",
      scene: "Scene",
      roll: "Roll",
      result: "Result",
      map: "Map",
    ),
    fr: (
      author-and: "et",
      contents: "Sommaire",
      page-numbering: "{page}",
      npc: "PNJ",
      stats: "Caractéristiques",
      traits: "Traits",
      notes: "Notes",
      location: "Lieu",
      clue: "Indice",
      handout: "Aide de jeu",
      timeline: "Chronologie",
      scene: "Scène",
      roll: "Jet",
      result: "Résultat",
      map: "Carte",
    ),
  ),
)

#import "@preview/rpg-forge:1.0.0": *

// This starter shows every component: keep what you need, delete the rest.
//
// Change the look of the whole document with `theme`. Available themes:
//   themes.plain            sober, no image, cheap to print
//   themes.fantasy          parchment, oxblood and gold
//   themes.cyberpunk        dark page, neon cyan and magenta
//   themes.cyberpunk-light  the same on white paper, for printing
//   themes.western          sun-faded paper, "wanted" posters
//   themes.pirates          sea chart, compass rose and doubloons
//   themes.pulp             1930s adventure, travel map
//   themes.cthulhu          cosmic horror, abyssal greens and tentacles
//   themes.verne            extraordinary voyages, brass and gears
//   themes.dark-sf          grey ruins, cold blue light
//   themes.steampunk        brass pipes, gauges and cogwheels
//
// Except for `plain`, install the fonts of the theme (all free, listed in the
// rpg-forge README), or upload them to your project on typst.app.
#show: book.with(
  theme: themes.fantasy,
  title: "The Lich King's Crypt",
  subtitle: "An adventure for 3 to 5 players",
  authors: ("Myself",),
  lang: "en",     // "fr" for French labels
  columns: 2,
  toc: true,
)

= Text

#drop-cap[Three hundred years ago, the lich king Morvane was sealed beneath the chapel of Saint Aude. Last week, the gravedigger found the seal *broken* and the crypt door ajar. The villagers are _frightened_, and the priest has sent for help.]

A plain paragraph follows, with *bold*, _italic_, `monospaced` text and a reference to @stairs. #lorem(25)

#separator()

#drop-cap(lines: 3)[A taller initial sinks into three lines of text. The rest of the paragraph wraps around the letter, then goes back to the full width of the column as soon as there is enough of it to go below the initial, as it does here at last.]

== Second-level heading

#lorem(25)

=== Third-level heading

#lorem(20)

== Lists

Bullets, on three levels:
- the gravedigger saw lights in the chapel;
- Velka buys candles and black wax;
  - the chandler finds it odd;
    - he told his wife;
  - the priest does not know;
- three graves were opened.

Numbers:
+ Let the players meet the priest.
+ Give them the letter (@letter).
  + He reads it aloud.
  + He asks for silence.
+ End on the bell tolling thirteen times.

Terms and descriptions:
/ Father Anselm: the old priest, who wrote the letter and fears for his flock.
/ Velka the Grey: a stranger who arrived last month and buys black wax.
/ Morvane: the lich king, sealed beneath the chapel three hundred years ago.

= Boxes

#read-aloud[A cold mist rises from the graveyard. Somewhere below, a bell tolls thirteen times.]

#callout(title: "Note")[Let the players find the crypt by themselves.]

#callout(title: "Tip", kind: "tip")[A bell can be rung at the table.]

#callout(title: "Warning", kind: "warning")[This scene can kill careless characters.]

#callout(title: "Optional rule", kind: "rule")[Players may spend a Fate point to reroll any die.]

#callout[A callout without a title.]

#callout(title: "With a list")[
  Choose one:
  - Fight
  - Flee
    - By the stairs
    - Through the well
]

#sidebar(title: "The lich king's legend")[#lorem(45)]

== With a backdrop

#timeline(title: "The night of the ritual", backdrop: true,
  ("Dusk", [The bell tolls.]),
  ("Midnight", [The dead rise.]),
  ("Dawn", [Morvane is free.]),
)

= Characters

#npc(
  name: "Velka the Grey",
  subtitle: "Necromancer",
  stats: (
    Attributes: (STR: 8, DEX: 12, CON: 10, INT: 17, WIS: 14, CHA: 11),
    Combat: (HP: 24, AC: 12, Initiative: "+1"),
  ),
)[
  / Traits: Cunning, Cowardly
  / Spells: Raise dead, Fear
][She never fights in melee and flees at the first wound.]

#stat-block(
  name: "Giant rat",
  subtitle: "Small beast",
  stats: (HP: 7, AC: 12, Speed: "30 ft"),
)[*Attack:* Bite, 1d4 + disease]

= Tables

#random-table(dice: "1d6", title: "Crypt encounters",
  ("2d4 giant rats", "A wandering skeleton", (2, "Nothing"), "A hungry ghoul", "The lich king himself"))

#random-table(dice: "d100", title: "Loot", (
  (50, "A few copper coins"),
  (30, "A silver ring"),
  (15, "A potion of healing"),
  (5, "The lich's phylactery"),
))

#reference-table(
  title: "Difficulties",
  columns: (auto, 1fr),
  header: ("DC", "Task"),
  [10], [Easy],
  [15], [Hard],
  [20], [Heroic],
)

A plain Typst table follows the theme too:

#table(columns: (1fr, auto),
  [Torch], [1 cp],
  [Rope, 50 ft], [1 gp],
  [Holy water], [25 gp],
)

// Across both columns, at the bottom of the page.
#full-width(placement: bottom)[
  #reference-table(
    title: "Across the page",
    columns: (auto, auto, 1fr),
    header: ("Cover", "Bonus", "Example"),
    [Half], [+2], [A low wall, a barrel, a creature.],
    [Three-quarters], [+5], [An arrow slit, a thick tree trunk.],
    [Total], [—], [Cannot be targeted directly.],
  )
]

= Scenario

#timeline(title: "Before the adventure",
  ("−300 years", [Morvane is sealed in the crypt.]),
  ("−20 years", [The chapel is abandoned after a fire.]),
  ("Last month", [Velka the Grey arrives in the village.]),
  ("Last week", [The seal is found broken (see @footprints).]),
)

#scene(title: "The frightened village", fields: (Where: [Saint Aude], Goal: [Gather rumours]))

#lorem(25)

#clue(title: "Bloody footprints", label: <footprints>)[They lead from the graveyard to Velka's house.]

#handout(title: "The priest's letter", label: <letter>)[
  #set text(style: "italic")
  To whom it may concern: our dead do not rest. Come quickly, and come armed.
  #align(end)[— Father Anselm]
]

#scene(title: "Into the crypt", fields: (Where: [Under the chapel], Goal: [Find the tomb]))

The players enter at @stairs.

#location(name: "Stairs", map: "A1", label: <stairs>)[#lorem(25)]

#location(name: "The ossuary", map: "B3")[#lorem(30)]

#location(name: "Morvane's tomb")[#lorem(20)]

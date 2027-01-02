// The Dark Typst: a tour of every feature of the template.
//
// License: MIT No Attribution (MIT-0), as everything in this folder: use,
// change and share this file without restriction, no notice to keep.
//
// The package's template: `typst init @preview/mythographer-5e` copies this
// folder (this file and its JSON data) into a new project. The fonts are in
// the repository's `fonts/` (see the docs, Getting started). In the
// repository, `python3 scripts/template-assets.py` renders it to
// examples/TheDarkTypst.pdf and thumbnail.png.
#import "@preview/mythographer-5e:1.0.2": *

// ---------------------------------------------------------------------------
// Document configuration
// ---------------------------------------------------------------------------
// `dnd-template` merges positional dictionaries over the defaults, in order;
// `default-config-24` (or `(style: 2024)`) picks the 2024 edition. The first
// parts of this document use the 2024 look; the last part switches to a
// whole new theme (see "A Whole New Look"). Nested blocks
// (`is-first: false`) start from the defaults (2024, not the document's
// style); each one here sets `(style: 2024)` anyway, to be explicit.
#show: dnd-template.with(
  default-config-24,
  (
    // PDF metadata
    title: "The Dark Typst",
    subtitle: "A Tour of the Mythographer Template",
    author: ((name: "Sa1g"),),
    date: datetime.today(),
    // the language of the template's labels: "en", "it" or "pt"
    lang: "en",
  ),
)

// Example data, next to this file (synthetic homebrew, the same as the docs').
#let ex = ""
#let wisp = json(ex + "lantern-wisp.json")

#title-page(
  title: [The Dark Typst],
  subtitle: [A Tour of the Mythographer Template],
  authors: (
    (name: [Sa1g], organization: [#link("https://github.com/mythographer-typ/mythographer-5e")[Mythographer]]),
    (name: [The Printer's Devil], organization: [Basement of the Dark Typst], location: [Below the Presses]),
  ),
  date: datetime.today().display(),
)

#credits-page(
  title: [The Dark Typst],
  credits: (
    ("Lead Developer", [Sa1g]),
    ("Contributors", [suderio]),
  ),
  disclaimer: [This document is a demonstration of the Mythographer template for Typst. It is not an official product of Wizards of the Coast, and it is not endorsed by them.],
  legal: ("fan-content", "srd-5.1", "srd-5.2.1"),
)

#show-outline(balance-columns: true)

// ===========================================================================
= The Basics

== #flex-heading[Headings, from Parts to Subparagraphs][Headings]

#columns(2)[
  #dnd-dropcap[T][his package is heavily inspired][ by the excellent work of the #link("https://github.com/rpgtex")[*rpgTeX*] team and their #link("https://github.com/rpgtex/DND-5e-LaTeX-Template")[*LaTeX D&D template*]. Like its predecessor, it helps you typeset beautiful documents for the fifth edition of the world's greatest roleplaying game, starting from the headings you already write in Typst.]

  The page before this one is a *part* (`=`): a page of its own, with "Part 1" above the title. This page starts a *chapter* (`==`), numbered again from 1 in each part.

  The chapter title is long, so it was given a short form with `flex-heading`: look at the outline and at the footer of this page.

  ```typst
  == #flex-heading[Headings, from Parts to Subparagraphs][Headings]
  ```

  === Section (`===`)
  Sections divide chapters into major thematic groups.

  ==== Subsection (`====`)
  Subsections further organize content, over a gold rule.

  ===== Subsubsection (`=====`)
  The deepest level that still has a heading on its own line. Deeper levels are inline.

  ====== Paragraph
  An inline heading at the start of a paragraph, written with `======`. It is rarely used in the core rulebooks.

  ======= Subparagraph
  Like a paragraph, with an indent, written with `=======`. It will likely feel more familiar to readers.

  === Columns
  Parts and chapters start a new page, so they go *before* `#columns(..)`: page breaks are not allowed inside containers. Everything else, including every `dnd-*` component, works inside columns.

  Typst fills a column before it starts the next one, so a short text in two columns leaves the second one nearly empty. The opening of the next chapter is wrapped in `columns-balance`, which splits it evenly.
]

== Text Boxes and Tables

#columns-balance(n-cols: 2)[
  #columns(2)[
    _This introduction is balanced with `columns-balance(n-cols: 2)`._ The template has three boxes to set text apart from the main flow, styles every table, and prints dice averages. Each box takes a `config:` argument, shown in the "Personalization" part. #lorem(25)
  ]
]

#columns(2)[
  The template has three boxes to set text apart from the main flow. The `dnd-readaloud` box holds passages the Game Master reads aloud:

  #dnd-readaloud[
    The presses fell silent a century ago, yet the smell of fresh ink still hangs in the air. Somewhere below, a single letter clicks into its tray.
  ]

  Read-aloud boxes break across columns and pages, as long passages need.

  #dnd-sidebar(float: bottom)[
    = Behold the Sidebar!
    The `dnd-sidebar` holds supplementary content. It does not break across columns. Written where it should appear, it stays there; with `float:` it floats while the text flows around it, as this one does: `float: bottom`.
  ]

  === Floating Sidebars
  `float` works like LaTeX's float specifiers: `top` ([t]), `bottom` ([b]), `auto` ([tb], the nearer of the two) or `false` ([h], where it's written). With `scope: "parent"`, the sidebar spans both columns, like LaTeX's `figure*`; the one at the bottom of this page is written here, in the left column. A float that doesn't fit moves to the next column or page; it can't move to an earlier column.

  #dnd-sidebar(float: bottom, scope: "parent")[
    = Across the Columns
    `#dnd-sidebar(float: bottom, scope: "parent")[..]`: a sidebar as wide as the page, at its bottom. Use `float: top` for the top of the page.
  ]

  === As an Aside
  The `dnd-comment` box is lighter than a sidebar, a short note inline in the text: in this 2024 style, a light box in a thin double frame. A note too tall for its column turns into a plain box that breaks across columns.

  #dnd-comment[
    = GM Note
    If the characters linger in the composing room for more than ten minutes, the type cases begin to rattle. See the table below.
  ]

  With `badge:`, comments become the numbered notes of an example of play, as in the 2024 books:

  #dnd-comment(badge: 1)[
    The GM knows something the players don't: the rattling type cases are mimics.
  ]
  #dnd-comment(badge: 2)[
    Asking who opens the cases first lets the GM pick the mimics' first target without saying why.
  ]

  === Tables
  Tables need no special function: the template styles every `table`, with a bold header and striped rows. Wrap one in a `figure` to give it a title.

  #figure(
    table(
      columns: (auto, 1fr),
      table.header[d6][Rumor],
      [1], [The last printer was bound into his own book.],
      [2], [The presses run by themselves on moonless nights.],
      [3], [Every book printed here has one extra page.],
      [4], [The ink is not ink.],
      [5], [The type foundry still casts letters in the basement.],
      [6], [Nobody who read the final proof ever left.],
    ),
    caption: [Rumors of the Dark Typst],
  )

  === Dice
  `dnd-dice` prints the average of a dice expression followed by the expression, as statblocks do: a falling type case deals #dnd-dice("2d6+3") bludgeoning damage, a paper cut #dnd-dice("d4"), and the press itself #dnd-dice([4d10 - 2]).

  === Footnotes
  Footnotes work as in any Typst document.#footnote[Even in two columns.]
]

== Map Regions

#columns(2)[
  `dnd-area` describes the areas of a map. Inside it, `=` headings are numbered areas and `==` headings their sub-areas. The numbering is automatic, and these headings stay out of the outline.

  #dnd-area[
    = The Shop Floor <shop>
    A dusty counter, and shelves of books nobody remembers ordering.

    == Front Door <front-door>
    The bell above it rings once for every visitor, and once more for something unseen.

    == Counter
    A ledger lies open on the counter. The last entry is today's date.

    = The Composing Room <composing>
    Type cases line every wall, from floor to ceiling.

    == Type Cases <cases>
    Each drawer holds a single letter of an alphabet no one speaks.

    == The Great Press <press>
    A press of black iron, still warm to the touch.
  ]

  === Links to Areas
  Put a label after an area heading and refer to it with `@label`: it prints the area's number as a link. The characters enter at @front-door, cross @shop, and find the press in @press. To start a sentence, give the word yourself: @cases[Area] hides the hidden lever.

  === A New Map
  Numbering starts again at 1 in each `dnd-area`. A `dnd-area` nested in another starts its own numbering, and the outer one continues after it.

  #dnd-area[
    = The Basement
    Stairs descend into the dark.

    == Ink Cistern
    A pool of black ink, perfectly still.

    #dnd-area(config: (heading: (level-1: (numbering: "A"), level-2: (numbering: "A.1"))))[
      = Inside the Cistern <cistern>
      A hidden chamber, with its own map key.
      == Drowned Archive
      Books that were never meant to be read.
    ]

    == Foundry
    The furnace still burns. The cistern hides @cistern.
  ]
]

// ===========================================================================
= Player Options

== Feats, Items and Spells

#columns(2)[
  #dnd-dropcap[N][ew player options][ have their own blocks: `dnd-feat` for feats, `dnd-item` for magic items and traps, and `dnd-spell` for spells. Each can be written by hand, as on this page, or generated from 5etools JSON, as on the next one.]

  === Feats
  The `=` heading is the feat's name, the `==` heading its prerequisite.

  #dnd-feat[
    = Typesetting Savant
    == Intelligence 13 or higher
    You have acquired a package that aids in typesetting source material for one of your favorite games. You have advantage on Intelligence checks to typeset new content. On a failed check, you can seek assistance online at the package's website.
  ]

  === Magic Items
  The `=` heading is the item's name, the `==` heading its type and rarity.

  #dnd-item[
    = Foo's Quill
    == Wondrous item, rare (requires attunement)
    The quill has 3 charges. While holding it, you can use an action to expend 1 charge, causing the quill to leap from your hand and draft a contract suited to your situation. The quill regains #dnd-dice("1d3") expended charges daily at dawn.
  ]

  #dnd-item[
    = Collapsing Shelf
    == Trap (level 1–4, nuisance)
    When a creature pulls the wrong book, the shelf tips forward. Each creature within 5 feet must succeed on a DC 12 Dexterity saving throw or take #dnd-dice("2d6") bludgeoning damage.
  ]

  === Spells
  The header fields are positional arguments: name, level, casting time, range, components and duration, then the description. Their labels follow the document language.

  #dnd-spell[Beautiful Typesetting][4th-level illusion][1 action][5 feet][S, M (a drop of ink)][Until dispelled][
    You transform a written message of any length into an exquisite scroll. Each creature within range that can see the scroll must succeed on a Wisdom saving throw or be charmed by you for the spell's duration.

    While charmed in this way, a creature cannot look away from the scroll or willingly move farther from it. A charmed creature can repeat the saving throw at the end of each of its turns, ending the effect on itself on a success.
  ]
]

== From 5etools JSON

#columns(2)[
  With `data:`, the same three blocks read an entry in the #link("https://github.com/5etools-mirror-3/5etools-src")[5etools] JSON format, from 5etools, a homebrew file or an editor that exports it. The template writes the header lines (spell level, casting time, prerequisites, item type and rarity) in the *2014* or the *2024* wording, and in the document language.

  #dnd-comment[
    = One Entry, Two Books
    ```typst
    #dnd-spell(data: json("lantern-call.json"))
    #dnd-spell(data: json("lantern-call.json"),
      style: 2024)
    ```
    The wording of a whole document is set with `(theme: (spell: (style: 2024)))`, and the same for `feat` and `item`.

    Items that copy another (`_copy`) take the original's file with `items:`, and generic magic variants ("+1 Weapon") can be applied to a base item with `base:`.
  ]

  === Spells
  #dnd-spell(data: json(ex + "lantern-call.json"))
  #dnd-spell(data: json(ex + "lantern-call.json"), style: 2024)

  === Feats
  #dnd-feat(data: json(ex + "marsh-walker.json"))
  #dnd-feat(data: json(ex + "marsh-walker.json"), style: 2024)

  === Items
  #dnd-item(data: json(ex + "bell-of-returning.json"))
  #dnd-item(data: json(ex + "bell-of-returning.json"), style: 2024)
]

// ===========================================================================
// Homebrew monsters for the bestiary, written as Typst dictionaries in the
// 5etools format (a JSON file works the same: `json("my-monster.json")`).

// A dragon with legendary actions, a lair (from a legendary group) and the
// generated "Dragons as Innate Spellcasters" variant.
#let ink-groups = (
  legendaryGroup: (
    (
      name: "Inkwyrm",
      source: "DarkTypst",
      lairActions: (
        "On initiative count 20 (losing initiative ties), the inkwyrm takes a lair action to cause one of the following effects:",
        (
          type: "list",
          items: (
            "Ink floods a 20-foot square the inkwyrm can see. The area is difficult terrain until initiative count 20 on the next round.",
            "Loose pages whirl around one creature, which must succeed on a {@dc 15} Wisdom saving throw or be {@condition blinded} until the end of its next turn.",
          ),
        ),
      ),
      regionalEffects: (
        "The region around the inkwyrm's lair is warped by its magic:",
        (
          type: "list",
          items: (
            "Written words within 1 mile of the lair rearrange themselves overnight.",
            "Candles burn with a black flame and give no light.",
          ),
        ),
        "If the inkwyrm dies, these effects fade over {@dice 1d10} days.",
      ),
    ),
  ),
)

#let inkwyrm = (
  name: "Adult Inkwyrm",
  source: "DarkTypst",
  size: ("H",),
  type: "dragon",
  alignment: ("L", "E"),
  ac: ((ac: 19, from: ("natural armor",)),),
  hp: (average: 195, formula: "17d12 + 85"),
  speed: (walk: 40, fly: 80, swim: 40),
  str: 23,
  dex: 12,
  con: 21,
  int: 18,
  wis: 15,
  cha: 19,
  save: (dex: "+7", con: "+11", wis: "+8", cha: "+10"),
  skill: (arcana: "+10", perception: "+14", stealth: "+7"),
  senses: ("blindsight 60 ft.", "darkvision 120 ft."),
  passive: 24,
  languages: ("Common", "Draconic"),
  immune: ("acid",),
  conditionImmune: ("blinded",),
  cr: (cr: "17", lair: "18"),
  trait: (
    (name: "Amphibious", entries: ("The inkwyrm can breathe air and ink.",)),
    (
      name: "Legendary Resistance (3/Day)",
      entries: ("If the inkwyrm fails a saving throw, it can choose to succeed instead.",),
    ),
    (name: "Blotted Form", entries: ("While in ink or darkness, the inkwyrm is {@condition invisible}.",)),
  ),
  action: (
    (
      name: "Multiattack",
      entries: (
        "The inkwyrm can use its Frightful Presence. It then makes three attacks: one with its bite and two with its claws.",
      ),
    ),
    (
      name: "Bite",
      entries: (
        "{@atk mw} {@hit 11} to hit, reach 10 ft., one target. {@h}17 ({@damage 2d10 + 6}) piercing damage plus 4 ({@damage 1d8}) acid damage.",
      ),
    ),
    (
      name: "Claw",
      entries: ("{@atk mw} {@hit 11} to hit, reach 5 ft., one target. {@h}13 ({@damage 2d6 + 6}) slashing damage.",),
    ),
    (
      name: "Frightful Presence",
      entries: (
        "Each creature of the inkwyrm's choice within 120 feet of it must succeed on a {@dc 18} Wisdom saving throw or become {@condition frightened} for 1 minute.",
      ),
    ),
    (
      name: "Ink Breath {@recharge 5}",
      entries: (
        "The inkwyrm exhales ink in a 60-foot line that is 5 feet wide. Each creature in that line must make a {@dc 19} Dexterity saving throw, taking 54 ({@damage 12d8}) acid damage on a failed save, or half as much damage on a successful one.",
      ),
    ),
  ),
  legendary: (
    (name: "Detect", entries: ("The inkwyrm makes a Wisdom ({@skill Perception}) check.",)),
    (name: "Tail Attack", entries: ("The inkwyrm makes a tail attack.",)),
    (
      name: "Wing Attack (Costs 2 Actions)",
      entries: (
        "The inkwyrm beats its wings, splattering ink. Each creature within 10 feet must succeed on a {@dc 19} Dexterity saving throw or take 13 ({@damage 2d6 + 6}) bludgeoning damage and be knocked {@condition prone}.",
      ),
    ),
  ),
  legendaryActions: 3,
  legendaryGroup: (name: "Inkwyrm", source: "DarkTypst"),
  dragonCastingColor: "black",
)

// A monster with `_versions`: three forms of the same familiar.
#let familiar = (
  name: "Quill Familiar",
  source: "DarkTypst",
  size: ("T",),
  type: "construct",
  alignment: ("N",),
  ac: (13,),
  hp: (average: 10, formula: "4d4"),
  speed: (walk: 20),
  str: 4,
  dex: 16,
  con: 10,
  int: 10,
  wis: 12,
  cha: 6,
  passive: 11,
  cr: "1/4",
  trait: (
    (
      name: "Flyby (Messenger Only)",
      entries: ("The familiar doesn't provoke opportunity attacks when it flies out of an enemy's reach.",),
    ),
    (name: "Inkbound", entries: ("The familiar can't be more than 1 mile from its master's inkwell.",)),
  ),
  action: (
    (
      name: "Nib",
      entries: ("{@atk mw} {@hit 5} to hit, reach 5 ft., one target. {@h}5 ({@damage 1d4 + 3}) piercing damage.",),
    ),
    (
      name: "Blot (Scribe Only)",
      entries: (
        "The familiar spits ink at a creature within 15 feet, which must succeed on a {@dc 11} Constitution saving throw or be {@condition blinded} until the end of its next turn.",
      ),
    ),
  ),
  _versions: (
    (
      name: "Quill Familiar (Messenger)",
      source: "DarkTypst",
      speed: (walk: 20, fly: 60),
      _mod: (action: (mode: "removeArr", names: ("Blot (Scribe Only)",))),
    ),
    (
      name: "Quill Familiar (Scribe)",
      source: "DarkTypst",
      _mod: (trait: (mode: "removeArr", names: ("Flyby (Messenger Only)",))),
    ),
  ),
)

// A small bestiary, and a monster that copies one of its entries (`_copy`).
#let imp = (
  name: "Ink Imp",
  source: "DarkTypst",
  size: ("T",),
  type: "fiend",
  alignment: ("L", "E"),
  ac: (13,),
  hp: (average: 10, formula: "3d4 + 3"),
  speed: (walk: 20, fly: 40),
  str: 6,
  dex: 17,
  con: 13,
  int: 11,
  wis: 12,
  cha: 14,
  skill: (stealth: "+5"),
  senses: ("darkvision 120 ft.",),
  passive: 11,
  languages: ("Infernal", "Common"),
  resist: ("cold",),
  immune: ("fire", "poison"),
  conditionImmune: ("poisoned",),
  cr: "1",
  trait: (
    (name: "Ink Sight", entries: ("Magical darkness doesn't impede the imp's darkvision.",)),
  ),
  action: (
    (
      name: "Sting",
      entries: (
        "{@atk mw} {@hit 5} to hit, reach 5 ft., one target. {@h}5 ({@damage 1d4 + 3}) piercing damage, and the target must make a {@dc 11} Constitution saving throw, taking 10 ({@damage 3d6}) poison damage on a failed save.",
      ),
    ),
  ),
  variant: (
    (
      type: "variant",
      name: "Familiar",
      entries: (
        "The imp can serve another creature as a familiar, forming a telepathic bond with its willing master.",
      ),
    ),
  ),
)
#let dark-bestiary = (monster: (imp,))
#let blotted-imp = (
  name: "Blotted Imp",
  source: "DarkTypst",
  _copy: (
    name: "Ink Imp",
    source: "DarkTypst",
    _mod: (
      "*": (mode: "replaceTxt", replace: "the imp", with: "the blotted imp", flags: "i"),
      action: (
        mode: "appendArr",
        items: (name: "Smudge", entries: ("The blotted imp erases one written word within 30 feet of it.",)),
      ),
    ),
  ),
  cr: "2",
)

// A spell summon, scaled with `summon-spell-level`.
#let glyph = (
  name: "Glyph Spirit",
  source: "DarkTypst",
  size: ("M",),
  type: "construct",
  alignment: ("U",),
  ac: ((special: "11 + the level of the spell (natural armor)"),),
  hp: (special: "30 + 10 for each spell level above 3rd"),
  speed: (walk: 30, fly: (number: 30, condition: "(hover)"), canHover: true),
  str: 14,
  dex: 14,
  con: 15,
  int: 8,
  wis: 12,
  cha: 10,
  senses: ("darkvision 60 ft.",),
  passive: 11,
  languages: ("understands the languages you speak",),
  pbNote: "equals your bonus",
  summonedBySpell: "Summon Glyph|DarkTypst",
  summonedBySpellLevel: 3,
  action: (
    (
      name: "Multiattack",
      entries: ("The spirit makes a number of attacks equal to half this spell's level (rounded down).",),
    ),
    (
      name: "Letter Strike",
      entries: (
        "{@atk rs} {@hitYourSpellAttack} to hit, range 60 ft., one target. {@h}{@damage 1d10 + 3 + summonSpellLevel} force damage.",
      ),
    ),
  ),
)

// ===========================================================================
= The Bestiary

== Statblocks

#columns(2)[
  #dnd-dropcap[M][onsters and NPCs][ are rendered by `dnd-monster` from one monster in the 5etools JSON format, official or homebrew, in 1 to 3 columns: `#dnd-monster(json("wisp.json"), columns: 1)`.]

  === Two Books, One File
  The same monster in the two looks: `style: 2014` (the default) and `style: 2024`, after the 2024 Monster Manual.

  #dnd-monster(wisp, style: 2014, columns: 1, correction-factor: 1.06)

  #colbreak()

  #dnd-monster(wisp, style: 2024, columns: 1, correction-factor: 1.04)
]

== Legends, Copies and Summons

#columns-balance(n-cols: 2, correction-factor: 1.3)[
  #columns(2)[
    // #set text(size: 0.3em)
    The template reads the 5etools format in depth. A monster's *legendary group* gives its lair actions, regional effects and mythic encounter: pass 5etools' `legendarygroups.json` with `legendary-groups:`. A dragon with a `dragonCastingColor` also gets the "Dragons as Innate Spellcasters" variant, generated from its stats. This inkwyrm is a homebrew monster written in this file, in three columns:
  ]
]
#dnd-monster(inkwyrm, columns: 2, legendary-groups: ink-groups, correction-factor: 1.04)

=== Copies
#columns-balance(correction-factor: 1.165)[
  #columns(2)[
    Many monsters are "another monster, with changes" (`_copy`). Give `dnd-monster` the file with the original in `bestiary:`. The blotted imp is the ink imp with one action more and "the imp" replaced in every entry.

    The variant sidebar ("Familiar") comes from the original. Turn variants off with `variants: false`, and lairs with `lair: false`, per call or for the whole document.
  ]]

#dnd-monster(blotted-imp, bestiary: (dark-bestiary,), columns: 2, correction-factor: 1.06)
#pagebreak()
#columns(2)[
  === Versions
  A monster with `_versions` renders one of them with `version:`, by name or index; `monster-versions(m)` returns them all, for loops:

  ```typst
  #for v in monster-versions(familiar) {
    dnd-monster(v, columns: 1)
  }
  ```

  #for v in monster-versions(familiar) {
    dnd-monster(v, columns: 1, correction-factor: 1.04)
  }

  === Summons
  A creature summoned by a spell reads "the level of the spell" until you give the level with `summon-spell-level:` (and `summon-class-level:` for class summons):

  #dnd-monster(glyph, summon-spell-level: 5, columns: 1, correction-factor: 1.12)
]

// The listing below is shown as code and then run, so the two never differ.
#let moth-src = ```typst
#dnd-monster(columns: 1, (
  name: "Paper Moth",
  size: ("T",),
  type: "beast",
  alignment: ("U",),
  ac: (12,),
  hp: (average: 3, formula: "1d4 + 1"),
  speed: (walk: 5, fly: 30),
  str: 2, dex: 15, con: 12,
  int: 2, wis: 10, cha: 3,
  passive: 10,
  cr: "0",
  trait: ((name: "Flammable", entries: (
    "The moth takes double fire damage.",
  )),),
  action: ((name: "Paper Cut", entries: (
    "{@atk mw} {@hit 4} to hit, reach 5 ft. {@h}1 slashing damage.",
  )),),
))
```

#columns(2)[
  === Written by Hand
  No JSON file is needed: a monster is a Typst dictionary with the fields of the 5etools format, so you can type it in your document. `json("..")` only reads the same dictionary from a file. You write the fields; the rest of the statblock (modifiers, XP, the labels in the document language) is computed.

  #eval(moth-src.text, mode: "markup", scope: (dnd-monster: dnd-monster))

  #colbreak()

  #moth-src
]

// ===========================================================================
// An image behind a part heading. Any content works as the image:
// `image("my-cover.jpg")` in a real document; a gradient here. The nested
// template recolors the part title (and its "Part 4") for the dark page.
#[
  #show: dnd-template.with(is-first: false, (style: 2024), (theme: (heading: (level-1: (text: (fill: rgb("e8d5b0")))))))
  #dnd-image-heading-part(
    rect(
      width: 100%,
      height: 100%,
      fill: gradient.radial(rgb("4a2a1a"), rgb("1a0f0a"), rgb("050302"), center: (50%, 40%), radius: 80%),
    ),
    [
      Personalization\
      #text(size: 0.45em)[An image behind the title: `dnd-image-heading-part`]
      #v(7em)
    ],
    title-unstyled: [Personalization],
  )
]

== One Component at a Time

#columns(2)[
  #dnd-dropcap(config: (
    dropcap: (height: 3, fill: rgb("7a1f12")),
    first-line-style: upper,
  ))[E][very color, font][, size and spacing of the template lives in one configuration dictionary, `default-config-14`. You never rewrite it: you write only the keys you want to change, and they are merged over the defaults. Even this drop cap has its own: `dnd-dropcap(config: (dropcap: (height: 3, fill: ..), first-line-style: upper))`.]

  A change can apply to *one component*, to *one section* of the document, or to the *whole document*. This chapter shows the first: every component takes a `config:` argument, merged over its own section of the theme, for that call only.

  #let ink = rgb("1f3a5f")

  #dnd-readaloud(config: (
    block: (fill: rgb("e8eef6"), stroke: (left: 1.2pt + ink, right: 1.2pt + ink)),
    corner: (draw: circle(fill: ink, radius: 2pt)),
    text: (font: "TeX Gyre Bonum", size: 1em, style: "italic"),
  ))[
    A read-aloud box with blue borders and corners, in italic serif type.
  ]

  #dnd-sidebar(config: (
    background: (fill: rgb("f3e6d0")),
    edge: (fill: rgb("7a1f12")),
    heading: (level-1: (text: (fill: rgb("7a1f12"), size: 11pt))),
  ))[
    = A Red Sidebar
    `background`, `edge` and the title's `heading.level-1` are all keys of `theme.sidebar`.
  ]

  #dnd-comment(config: (
    background: (fill: rgb("f6e3e0"), inset: 6pt, outset: 2pt, radius: 4pt),
    text: (style: "italic"),
  ))[
    = A Rounded Comment
    Any argument of Typst's `block` works in `background`.
  ]

  #dnd-area(config: (
    heading: (
      level-1: (numbering: "I", text: (fill: ink)),
      level-2: (numbering: "I.1", text: (fill: ink)),
    ),
    decorative-line: line(stroke: 0.6pt + ink, length: 100%),
  ))[
    = The Bindery
    Areas numbered with Roman numerals.
    == Glue Pots
    Still sticky.
  ]

  #colbreak()

  #dnd-feat(config: (
    heading: (
      level-1: (text: (fill: ink, size: 14pt)),
      level-2: (text: (fill: rgb("555555"))),
    ),
    decorative-line: line(stroke: 1.5pt + ink, length: 100%),
  ))[
    = Proofreader
    == Wisdom 13 or higher
    You notice every misplaced letter. You have advantage on checks to find forged documents.
  ]

  #dnd-item(config: (
    heading: (
      level-1: (text: (fill: rgb("7a1f12"), size: 12pt), text-style: upper),
      level-2: (text: (fill: rgb("555555"))),
    ),
  ))[
    = Inkwell of Plenty
    == Wondrous item, uncommon
    This inkwell never runs dry. Ink drawn from it can't be erased by nonmagical means.
  ]

  #dnd-spell(
    config: (
      title: (text: (fill: ink, size: 13pt), text-style: upper),
      level: (text: (style: "normal", fill: rgb("555555"))),
    ),
    [Erratum],
    [1st-level transmutation],
    [1 reaction],
    [30 feet],
    [V],
    [Instantaneous],
  )[
    When a creature you can see reads a written text, you change one word of it.
  ]

  === Inline Colors
  Setting the color of the part you care about is enough; the rest of the look is kept:

  #for c in (rgb("#409de0"), rgb("#7a9a2a"), rgb(100, 0, 60)) {
    dnd-sidebar(config: (text: (fill: white), heading: (level-1: (text: (fill: white))), background: (fill: c)))[
      = Behold the Color!
      Yes, you can apply colors inline. Have fun.
    ]
  }
]

#dnd-monster(
  wisp,
  correction-factor: 1.1,
  config: (
    ribbon: (fill: rgb("7d97b5")),
    bar: (fill: rgb("1f3a5f")),
    background: (fill: rgb("eef3f8")),
    heading: (
      level-1: (text: (fill: rgb("1f3a5f"))),
      level-2: (text: (fill: rgb("1f3a5f")), decorative-line: line(stroke: 0.7pt + rgb("1f3a5f"), length: 100%)),
      level-3: (text: (fill: rgb("1f3a5f"))),
      level-4: (text: (fill: rgb("1f3a5f"))),
    ),
  ),
)

// A nested template changes the look of its block only. `is-first: false`
// keeps the page, the footer and the page numbering of the document.
#[
  #show: dnd-template.with(
    is-first: false,
    (style: 2024),
    easy-colors(primary: rgb(60, 110, 30), secondary: rgb(220, 232, 196), tertiary: rgb(140, 180, 20)),
  )

  == One Section of the Document

  #columns(2)[
    #dnd-dropcap[T][his whole chapter][ has a green theme. It sits inside `#[ .. ]`, with a nested template of its own: everything in the block follows it, and the document goes back to its look after the block.]

    ```typst
    #[
      #show: dnd-template.with(
        is-first: false,
        (style: 2024),
        easy-colors(
          primary: rgb(60, 110, 30),
          secondary: rgb(220, 232, 196),
          tertiary: rgb(140, 180, 20),
        ),
      )
      == One Section of the Document
      ...
    ]
    ```

    === Quick Colors
    `easy-colors` builds a whole configuration from a few colors, keeping which elements share a color in the default theme. `primary` colors headings, titles and monster names; `secondary` the table stripes and box backgrounds; `tertiary` the rules under subsections, feats and areas.

    ==== Everything Follows
    #dnd-readaloud[
      The ivy has grown through the shutters, and the presses are green with moss.
    ]

    #dnd-comment[
      = A Green Comment
      Boxes, tables and statblocks pick up the new colors.
    ]

    #figure(
      table(
        columns: (auto, 1fr),
        table.header[d4][Overgrowth],
        [1], [Moss on the type cases.],
        [2], [Vines through the press.],
        [3], [A tree in the composing room.],
        [4], [Flowers that bloom in the shape of letters.],
      ),
      caption: [Green Pages],
    )

    #dnd-feat[
      = Green Thumb
      == Wisdom 13 or higher
      Plants grow toward any page you write.
    ]

    #dnd-area[
      = The Greenhouse
      Glass panes over the old drying racks.
      == Seed Drawers
      Labeled in a careful hand.
    ]

    #colbreak()

    #dnd-monster(wisp, columns: 1)
  ]
]

== Languages

#columns(2)[
  The template translates its own words: "Part" and "Chapter", the spell fields, and everything generated in statblocks (labels, sizes, types, alignments, the legendary actions text). Set the language for the whole document with `(lang: "it")`, or for one block with a nested template, e.g. for a bilingual handout. Your own text, and the text of a monster's JSON, stay as written.

  #dnd-spell[Lantern Call][2nd-level enchantment][1 action][120 feet][V, S][1 minute][
    The original spell, in English.
  ]
  #line(stroke: stroke(thickness: 0.5pt), length: 100%)

  #[
    #show: dnd-template.with(is-first: false, (style: 2024, lang: "it"))
    #dnd-spell[Richiamo della Lanterna][Ammaliamento di 2° livello][1 azione][36 metri][V, S][1 minuto][
      La traduzione, in italiano.
    ]
  ]
  #line(stroke: stroke(thickness: 0.5pt), length: 100%)
  #[
    #show: dnd-template.with(is-first: false, (style: 2024, lang: "pt"))
    #dnd-spell[Chamado da Lanterna][Encantamento de 2º círculo][1 ação][36 metros][V, S][1 minuto][
      A tradução, em português.
    ]
  ]

  #colbreak()

  #[
    #show: dnd-template.with(is-first: false, (style: 2024, lang: "it"))
    #dnd-monster(wisp, columns: 1)
  ]
]

// An image above a chapter heading, across the whole page width.
#dnd-image-heading-section(
  rect(width: 100%, height: 18em, fill: gradient.linear(rgb("1a0f0a"), rgb("7a1f12"), rgb("c9ad6a"), angle: 90deg)),
  2,
  [Images Over Headings],
)

#columns(2)[
  #dnd-dropcap[W][ith `dnd-image-heading-section`][, a chapter (`2`) or a lower heading starts under a picture as wide as the page; `dnd-image-heading-part` puts a part title over a full-page image, as on the "Personalization" page. Here too a gradient stands in for the image.]

  ```typst
  #dnd-image-heading-section(
    image("marsh.jpg", height: 18em),
    2,
    [Images Over Headings],
  )
  ```

  A full-page image needs a page of its own, so only parts get one. `offset`, `img-height`, `img-fit` and `alignment` place the heading and the picture.

  === Framed Pictures
  `dnd-image` sets a picture in the gold frame of the 2024 books, with a caption over it, in letter-spaced small caps under an arched ornament:

  #let night = rect(width: 100%, height: 100%, fill: gradient.radial(
    rgb("3f6b5c"),
    rgb("1b2b33"),
    rgb("0b1014"),
    center: (60%, 35%),
    radius: 90%,
  ))
  #let dusk = rect(width: 100%, height: 100%, fill: gradient.linear(
    rgb("1a0f0a"),
    rgb("7a1f12"),
    rgb("c9ad6a"),
    angle: 90deg,
  ))

  #dnd-image(night, height: 9em, caption: [Sinister shapes lurk near the press as the adventurers approach.])

  ```typst
  #dnd-image(image("cave.jpg"), height: 9em,
    caption: [Sinister shapes lurk ..])
  ```

  ==== Captions and Ornaments
  The caption goes over the picture (`position: "bottom"` or `"top"`) or outside the frame (`"below"`, `"above"`). `header:` and `footer:` put an ornament above and below it: any content, or `ornament(name)`, the named art of the configuration's `ornaments`. The template has one per use (`caption`, `chapter`, `footer-left`, `footer-right`); add yours (below, one drawn with Typst), or the ones of the themes package:

  #dnd-image(dusk, height: 5em, position: "top", align: left, header: none, caption: [The foundry chimney, at dusk.])

  // an ornament of your own: any content, here two gold rules and a diamond
  #let gold = colors.imagegold2024
  #let diamond = box(width: 100%, height: 6pt, {
    place(left + horizon, line(length: 44%, stroke: 0.6pt + gold))
    place(right + horizon, line(length: 44%, stroke: 0.6pt + gold))
    place(center + horizon, rotate(45deg, square(size: 4pt, fill: gold)))
  })
  #[
    #show: dnd-template.with(is-first: false, (style: 2024, ornaments: (caption-diamond: diamond)))
    #dnd-image(
      night,
      height: 5em,
      position: "below",
      header: ornament("caption-diamond", width: 45%),
      caption: [The composing room, from the gallery.],
    )
  ]

  #colbreak()

  ==== Frames
  The frame is `theme.image.frame`: the shape of its corners (`"square"`, `"concave"`, `"chamfer"`, `"step"`, or one per corner), its two lines and their colors. `frame: false` draws none, and `style: 2014` gives the 2014 frame for one picture:

  #dnd-image(dusk, height: 4.5em, style: 2014, position: "below", caption: [The 2014 frame and caption.])

  #dnd-image(
    night,
    height: 4.5em,
    config: (
      frame: (
        stroke: 1.6pt + rgb("6b635b"),
        shape: "chamfer",
        notch: 7pt,
        inner-shape: "chamfer",
        inner-notch: 9pt,
        inner: 0.5pt + rgb("6b635b"),
      ),
    ),
    caption: [A chamfered iron frame.],
  )

  ```typst
  #dnd-image(img, config: (frame: (
    stroke: 1.6pt + rgb("6b635b"),
    shape: "chamfer", notch: 7pt,
    inner-shape: "chamfer", inner-notch: 9pt,
    inner: 0.5pt + rgb("6b635b"),
  )), caption: [..])
  ```

  The captions are set in `font-family.caption`, Patrick Hand SC: hand-lettered small caps. For fonts without small caps, `faux-smallcaps` imitates them: #faux-smallcaps[Even This Sentence.]
]

// ===========================================================================
// A whole new look: a second top-level template (`is-first: true`, the
// default) sets the page and the footer again, so from here on the document
// has new paper, new footer art and a new palette.
// The look is written here in full: the settings of the ToA theme of the
// companion package mythographer-5e-themes, with footer vines drawn with
// Typst and a plain page color instead of its pictures (the template then
// needs no other package).
#let jungle = rgb("1e4a3a")
#let jungle-light = rgb("dfe8d5")
#let jungle-mid = rgb("6f9a7e")

// footer art: any content, as wide as the page; a hairline with leaves,
// kept clear of the page number and the label on the outer side
#let vines(left-page) = box(width: 100%, height: 16pt, {
  let leaf(x, up) = place(top + left, dx: x, dy: if up { 4.5pt } else { 9.5pt },
    rotate(if up { -28deg } else { 28deg }, ellipse(width: 8pt, height: 3pt, fill: jungle-mid)))
  place(top + left, dy: 11pt, line(length: 100%, stroke: 0.6pt + jungle-mid))
  // from the inner side (the spine) to past the middle of the page
  for i in range(16) {
    let x = 4% + i * 3.6%
    let x = if left-page { 100% - x - 8pt } else { x }
    leaf(x, calc.even(i))
  }
})

#let jungle-theme = merge-dicts(
  easy-colors(
    default: 2024,
    primary: jungle,
    secondary: jungle-light,
    tertiary: jungle-mid,
    readaloud-background: rgb("eef2e6"),
    monster-ribbon: jungle-mid,
    monster-background: rgb("f1f4ea"),
    monster-bar: jungle,
  ),
  (
    // no parts: `=` headings are the chapters
    use-part: false,
    show-part: false,
    show-chapter: false,
    page: (background: none, fill: rgb("eff1e6")),
    theme: (
      heading: (
        level-2: (text-style: smallcaps),
        level-3: (text-style: upper, text: (tracking: 0.05em)),
      ),
      outline: (
        heading: (
          level-1: (text-style: none, text: (size: font-size.normalsize, weight: font-weight.bold)),
          level-2: (text-style: none, text: (size: font-size.normalsize, weight: font-weight.bold)),
          level-3: (text: (size: 10pt, weight: font-weight.bold)),
        ),
      ),
      footer: (
        style: 2024,
        // the vines span the paper; the label 87pt from the outer side, the
        // number 15pt from it; the text sits on the hairline (69% down the art)
        edge: (number: 15pt, label: 87pt, bottom: 29pt, x: 0pt),
        rule-at: 69%,
        image: (left: vines(true), right: vines(false)),
        number: (text: (fill: jungle), dx: 0pt, dy: 4pt),
        chapter: (text: (fill: jungle), dx: 0pt, dy: 0pt),
      ),
      monster: (style: 2024),
      spell: (style: 2024),
      feat: (style: 2024),
      item: (style: 2024),
    ),
  ),
)

#show: dnd-template.with(jungle-theme)

= A Whole New Look

== The Jungle Press

#columns(2)[
  #dnd-dropcap[F][rom this part on][, the document has a new theme: new paper, new footer art, a green palette, upper-case part and section titles, dashed rules under subsections, and the 2024 wording and statblocks. It is set at the top level, with a second `dnd-template` that replaces the page and the footer.]

  It is written in this file, with the settings of the ToA theme of the companion package `mythographer-5e-themes` and footer vines drawn with Typst. With the package, a complete look is one line, with its colors as arguments:

  ```typst
  #import "@preview/mythographer-5e-themes:1.0.1": *

  #show: dnd-template.with(toa())
  #show: dnd-template.with(toa(primary: rgb("4a2a1a")))
  ```

  A theme is only a configuration: write your own the same way, as dictionaries merged in order, `easy-colors` first and the keys after it refining it:

  ```typst
  #show: dnd-template.with(
    easy-colors(primary: jungle, secondary: jungle-light,
      tertiary: jungle-mid, monster-bar: jungle),
    (
      show-chapter: false,
      page: (background: image("paper.jpg",
        width: 100%, height: 100%)),
      theme: (
        heading: (level-1: (text-style: upper)),
        footer: (image: (
          left: image("footer-l.png"),
          right: image("footer-r.png"),
        )),
        monster: (style: 2024),
      ),
    ),
  )
  ```

  === Document Options
  `show-chapter: false` drops "Chapter 1:" from this chapter's title and from the footer; `show-part: false` does the same for parts, and `use-part: false` removes parts altogether, moving every heading up one level. `page` takes any argument of Typst's `page` (`paper: "a4"`, `margin`, `background: none` for white pages), and `theme.heading.level-1.to: "odd"` opens parts and chapters on right-hand pages.

  The `colors`, `font-size`, `font-weight` and `font-family` dictionaries hold the values of the default theme, to reuse in yours: #text(fill: colors.titlered)[`colors.titlered`], #text(size: font-size.large)[`font-size.large`], #text(font: font-family.secondary)[`font-family.secondary`].

  #colbreak()

  ==== The Vine Gate
  #dnd-readaloud[
    Roots have split the stone steps. Beyond the gate, the old presses are wrapped in vines, and the ink in the trays has turned green.
  ]

  #dnd-sidebar[
    = Jungle Rules
    Every component follows the new theme without a single `config:` argument.
  ]

  #figure(
    table(
      columns: (auto, 1fr),
      table.header[d4][Encounter],
      [1], [A swarm of paper moths.],
      [2], [A lantern wisp in the canopy.],
      [3], [A vine that writes in the mud.],
      [4], [The printer's devil, lost.],
    ),
    caption: [Jungle Encounters],
  )

  #dnd-area[
    = The Overgrown Hall
    A hall of fallen shelves.
    == Canopy
    The roof is gone; branches arch over the presses.
  ]

  #dnd-spell(data: json(ex + "lantern-call.json"))

  #dnd-feat(data: json(ex + "marsh-walker.json"))

  #dnd-item(data: json(ex + "bell-of-returning.json"))
]

#dnd-monster(inkwyrm, legendary-groups: ink-groups, lair: false, variants: false, correction-factor: 1.04)

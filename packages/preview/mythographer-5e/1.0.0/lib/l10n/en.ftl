part = Part

chapter = { $t ->
  *[sing] Chapter
   [plur] Chapters
   [short] Ch.
}

## Front matter
credits = Credits
on-the-cover = On the Cover
disclaimer = Disclaimer

## Spell
casting-time = Casting Time
range = Range
component = { $t ->
  *[sing] Component
   [plur] Components
}
duration = Duration

## Feat
prerequisite = Prerequisite

## Map regions
# `@label` reference to an area: "area 1.b"
area-ref = area


###############################################
##### Spells, feats and items from 5etools JSON (`data:`)
## 2014 and 2024 wording. Data text (names, conditions, notes) isn't translated.

## Spell
# schools, lower case; $s: the 5etools code
spell-school = { $s ->
    [A] abjuration
    [C] conjuration
    [D] divination
    [E] enchantment
    [V] evocation
    [I] illusion
    [N] necromancy
    [T] transmutation
    [P] psionic
   *[other] { $s }
}
# $school: lower case, $school-cap: capitalized; $ordinal from `ordinal`
spell-cantrip-2014 = { $school-cap } cantrip
spell-level-2014 = { $ordinal }-level { $school }
spell-cantrip-2024 = { $school-cap } Cantrip
spell-level-2024 = Level { $level } { $school-cap }
spell-ritual = ritual
# casting time units; $n: the number
spell-time-unit = { $unit ->
    [action] { $n ->
        [1] action
       *[other] actions
    }
    [bonus] { $n ->
        [1] bonus action
       *[other] bonus actions
    }
    [reaction] { $n ->
        [1] reaction
       *[other] reactions
    }
    [round] { $n ->
        [1] round
       *[other] rounds
    }
    [minute] { $n ->
        [1] minute
       *[other] minutes
    }
    [hour] { $n ->
        [1] hour
       *[other] hours
    }
    [ritual] ritual
   *[other] { $unit }
}
# range without distance
spell-range = { $t ->
    [self] Self
    [touch] Touch
    [sight] Sight
    [unlimited] Unlimited
    [plane] Unlimited on the same plane
   *[special] Special
}
# distance units; $n: the amount
spell-unit = { $unit ->
    [feet] { $n ->
        [1] foot
       *[other] feet
    }
    [miles] { $n ->
        [1] mile
       *[other] miles
    }
    [yards] { $n ->
        [1] yard
       *[other] yards
    }
    [inches] { $n ->
        [1] inch
       *[other] inches
    }
   *[other] { $unit }
}
# area spells (2014): "Self (15-foot cone)"; $size, $unit: the size and its
# singular unit ("foot"); $shape: the 5etools area type
spell-area = { $shape ->
    [sphere] Self ({ $size }-{ $unit } radius)
    [radius] Self ({ $size }-{ $unit } radius)
    [hemisphere] Self ({ $size }-{ $unit }-radius hemisphere)
    [cylinder] Self ({ $size }-{ $unit }-radius cylinder)
    [cone] Self ({ $size }-{ $unit } cone)
    [cube] Self ({ $size }-{ $unit } cube)
    [line] Self ({ $size }-{ $unit } line)
    [emanation] Self ({ $size }-{ $unit } emanation)
   *[other] Self ({ $size }-{ $unit } { $shape })
}
spell-duration = { $t ->
    [instant] Instantaneous
    [permanent] Permanent
   *[special] Special
}
spell-duration-unit = { $unit ->
    [turn] { $n ->
        [1] turn
       *[other] turns
    }
    [round] { $n ->
        [1] round
       *[other] rounds
    }
    [minute] { $n ->
        [1] minute
       *[other] minutes
    }
    [hour] { $n ->
        [1] hour
       *[other] hours
    }
    [day] { $n ->
        [1] day
       *[other] days
    }
    [week] { $n ->
        [1] week
       *[other] weeks
    }
    [month] { $n ->
        [1] month
       *[other] months
    }
    [year] { $n ->
        [1] year
       *[other] years
    }
   *[other] { $unit }
}
spell-concentration = Concentration
spell-concentration-up-to = Concentration, up to { $time }
spell-up-to = Up to { $time }
spell-until = Until { $ends }
spell-end = { $e ->
    [dispel] dispelled
    [trigger] triggered
    [discharge] discharged
   *[other] { $e }
}
spell-see-below = (see below)
spell-none = None

## Feat
# the category line (2024): "Origin Feat"; $c: the category, with "FSP" /
# "FSR" for "FS:P" / "FS:R"
feat-category = { $c ->
    [O] Origin Feat
    [G] General Feat
    [FS] Fighting Style Feat
    [FSP] Fighting Style Replacement (Paladin)
    [FSR] Fighting Style Replacement (Ranger)
    [EB] Epic Boon Feat
    [D] Dragonmark Feat
    [DG] Dark Gift Feat
   *[other] { $c } Feat
}
prerequisites = { $n ->
    [1] Prerequisite
   *[other] Prerequisites
}
prereq-level-2014 = { $ordinal } level
prereq-level-2024 = Level { $level }+
prereq-ability-2014 = { $abilities } { $score } or higher
prereq-ability-2024 = { $abilities } { $score }+
prereq-spellcasting = The ability to cast at least one spell
prereq-spellcasting2020 = Spellcasting or Pact Magic feature
prereq-spellcasting-feature = Spellcasting Feature
prereq-spellcasting-prepared = Spellcasting feature from a class that prepares spells
prereq-feature-2024 = { $features } { $n ->
    [1] Feature
   *[other] Features
}
prereq-campaign = { $campaigns } Campaign
prereq-armor-2014 = Proficiency with { $armor ->
    [light] light armor
    [medium] medium armor
    [heavy] heavy armor
    [shield] shields
   *[other] { $armor } armor
}
prereq-armor-2024 = { $armor ->
    [light] Light Armor Training
    [medium] Medium Armor Training
    [heavy] Heavy Armor Training
    [shield] Shield Training
   *[other] { $armor } Armor Training
}
prereq-weapon = Proficiency with a { $weapon } weapon
prereq-skill = Proficiency in the { $skills } { $n ->
    [1] skill
   *[other] skills
}
prereq-tool = Proficiency with { $tools }
# $categories: feat-category lines ("Origin Feat")
prereq-feat-category = Any { $categories }
prereq-exclusive-feat-category = Can't Have Another { $categories }
# ability score increases merged into the text, like 5etools
feat-asi = Increase your { $ability } score by { $n }, to a maximum of { $max }.
feat-asi-any = Increase one ability score of your choice by { $n }, to a maximum of { $max }.
feat-asi-choose = Increase your { $abilities } by { $n }, to a maximum of { $max }.
feat-asi-name = Ability Score Increase
prereq-pact = { $pact ->
    [Chain] Pact of the Chain
    [Tome] Pact of the Tome
    [Blade] Pact of the Blade
    [Talisman] Pact of the Talisman
   *[other] { $pact }
}
prereq-patron = { $patron } patron
prereq-expertise-any = Expertise in a skill
prereq-expertise = Expertise in { $skills }
prereq-spellcasting-focus-any = Ability to use a spellcasting focus
prereq-spellcasting-focus = Ability to use { $foci } as a spellcasting focus
# $f: arcane, druid, holy, artisansTool
prereq-focus = { $f ->
    [arcane] an Arcane Focus
    [druid] a Druidic Focus
    [holy] a Holy Symbol
    [artisansTool] Artisan's Tools
   *[other] { $f }
}
prereq-psionics = Psionic Talent feature or Wild Talent feat
prereq-item-property = { $props } Property
prereq-no-item-property = No Other Properties
prereq-culture = { $cultures } Culture
prereq-membership = Membership in the { $groups }
prereq-group = { $groups } Group
# weighted choices: "Choose an ability score to increase by 2 and another ability score to increase by 1."
feat-asi-weight = { $first ->
    [yes] an ability score
   *[no] another ability score
} to { $dir ->
    [inc] increase
   *[dec] decrease
} by { $n }
feat-asi-weighted = Choose { $choices }.
feat-asi-weighted-from = Choose { $choices } from among { $abilities }.
# item properties; $p: the 5etools code ("2H" as "TwoH")
item-property = { $p ->
    [A] ammunition
    [AF] ammunition
    [BF] burst fire
    [F] finesse
    [H] heavy
    [L] light
    [LD] loading
    [R] reach
    [RLD] reload
    [S] special
    [T] thrown
    [TwoH] two-handed
    [V] versatile
   *[other] { $p }
}

## Item
# type names, lower case; $t: the 5etools code, with "$" spelled "treasure"
item-type = { $t ->
    [M] melee weapon
    [R] ranged weapon
    [A] ammunition
    [AF] ammunition
    [LA] light armor
    [MA] medium armor
    [HA] heavy armor
    [S] shield
    [P] potion
    [RG] ring
    [RD] rod
    [SC] scroll
    [ST] staff
    [WD] wand
    [G] adventuring gear
    [SCF] spellcasting focus
    [INS] instrument
    [AT] artisan's tools
    [T] tool
    [GS] gaming set
    [FD] food and drink
    [TG] trade good
    [TB] trade bar
    [MNT] mount
    [VEH] vehicle (land)
    [SHP] vehicle (water)
    [AIR] vehicle (air)
    [SPC] vehicle (space)
    [TAH] tack and harness
    [EXP] explosive
    [GV] generic variant
    [OTH] other
    [treasure] treasure
    [treasureA] treasure (art object)
    [treasureC] treasure (coinage)
    [treasureG] treasure (gemstone)
   *[other] { $t }
}
item-wondrous = wondrous item
item-weapon = weapon
item-armor = armor
# $r: the rarity, spaces as "-"
item-rarity = { $r ->
    [common] common
    [uncommon] uncommon
    [rare] rare
    [very-rare] very rare
    [legendary] legendary
    [artifact] artifact
   *[other] { $r }
}
# l10n: helper
# grammatical gender of a type, for the rarity adjective (English has none)
item-gender = { $t ->
   *[other] m
}
# generic magic variants ("+1 Weapon"): "Weapon (any)", "Armor (medium or heavy)"; $d: what the variant requires
item-variant = { $d ->
    [any] any
    [sword] any sword
    [axe] any axe
    [bow] any bow
    [martial] any martial
    [simple] any simple
    [melee] any melee
    [ranged] any ranged
    [light] light
    [medium] medium
    [heavy] heavy
    [shield] shield
    [arcane] arcane
    [druid] druidic
    [holy] holy
   *[other] { $d }
}
item-attunement = (requires attunement)
item-attunement-by = (requires attunement { $by })
item-attunement-optional = (attunement optional)

###############################################
##### Monster
## Contract (every locale must provide these messages):
##   gender   ($mtype)                            -> grammar token for the noun, passed back as $gender
##   creature ($mtype, $msize, $count, $gender)  -> "<size> <type>"
##   swarm    ($msize, $count, $gender, $inner)  -> "<size> swarm of <inner>"
##     $inner is a creature phrase the code already built (plural, with the swarm's creature size)
##     the code calls gender/swarm with mtype "swarm" and count 1
##   size-word      ($mtype, $msize, $count)     -> the size adjective alone, agreeing with the type
##   creature-sizes ($mtype, $count, $sizes)     -> "<sizes> <type>" for creatures with several sizes
##     $sizes is already joined by the code from size-word results ("Small or Medium")
## Helper messages (size, type, swarm-noun) may be restructured freely.

# English has no grammatical gender.
gender = n

## Size: F D T S M L H G C V
# l10n: helper
size =
    { $msize ->
        [F] Fine
        [D] Diminutive
        [T] Tiny
        [S] Small
        [M] Medium
        [L] Large
        [H] Huge
        [G] Gargantuan
        [C] Colossal
        [V] Varies
       *[other] Unknown
    }

## Type noun, singular/plural via $count
# l10n: helper
type =
    { $mtype ->
        [aberration]
            { $count ->
                [one] aberration
               *[other] aberrations
            }
        [beast]
            { $count ->
                [one] beast
               *[other] beasts
            }
        [celestial]
            { $count ->
                [one] celestial
               *[other] celestials
            }
        [construct]
            { $count ->
                [one] construct
               *[other] constructs
            }
        [dragon]
            { $count ->
                [one] dragon
               *[other] dragons
            }
        [elemental]
            { $count ->
                [one] elemental
               *[other] elementals
            }
        [fey]
            { $count ->
                [one] fey
               *[other] fey
            }
        [fiend]
            { $count ->
                [one] fiend
               *[other] fiends
            }
        [giant]
            { $count ->
                [one] giant
               *[other] giants
            }
        [humanoid]
            { $count ->
                [one] humanoid
               *[other] humanoids
            }
        [monstrosity]
            { $count ->
                [one] monstrosity
               *[other] monstrosities
            }
        [ooze]
            { $count ->
                [one] ooze
               *[other] oozes
            }
        [plant]
            { $count ->
                [one] plant
               *[other] plants
            }
        [undead]
            { $count ->
                [one] undead
               *[other] undead
            }
       *[other]
            { $count ->
                [one] creature
               *[other] creatures
            }
    }

# l10n: helper
swarm-noun =
    { $count ->
        [one] swarm
       *[other] swarms
    }

## Phrases: word order is decided here
creature = { size } { type }
size-word = { size }
creature-sizes = { $sizes } { type }
# the type noun alone ("celestial"), for lists of types
type-word = { type }
# $sizes and $types already built by the code: "Medium", "celestial, fey, or fiend"
creature-types = { $sizes } { $types }
# $level: an ordinal ("3rd"), $creature: the rest of the phrase
creature-level = { $level }-level { $creature }
swarm = { size } { swarm-noun } of { $inner }

### Alignment
L = Lawful
N = Neutral
NX = Neutral
NY = Neutral
C = Chaotic
G = Good
E = Evil
U = Unaligned
A = Any Alignment

CGNYE = Any Chaotic Alignment
LGNYE = Any Lawful Alignment
NXGNYE = Any Neutral Alignment
NXCGNYE = Any Non-Lawful Alignment
LNXGNYE = Any Non-Chaotic Alignment
LNXCNYE = Any Non-Good Alignment
LNXCG = Any Good Alignment
LNXCGNY = Any Non-Evil Alignment
LNXCE = Any Evil Alignment

### Speed
stype = 
   { $stype ->
      [walk] walk
      [burrow] burrow
      [climb] climb
      [fly] fly
      [swim] swim
      *[other] unknown
   }

### Misc
dc = DC
armor-class = Armor Class
hit-points = Hit Points
speed = Speed

### Ability Score
str = { $t ->
   *[short] str
   [long] strength
}
dex = { $t ->
   *[short] dex
   [long] dexterity
}
con = { $t ->
   *[short] con
   [long] constitution
}
int = { $t ->
   *[short] int
   [long] intelligence
}
wis = { $t ->
   *[short] wis
   [long] wisdom
}
cha = { $t ->
   *[short] cha
   [long] charisma
}

### Attacks
ms = Melee Spell Attack
rs = Ranged Spell Attack
msrs = Melee or Ranged Spell Attack
m = Melee Attack
r = Ranged Attack
mr = Melee or Ranged Attack
atkr-m = Melee Attack Roll
atkr-r = Ranged Attack Roll
atkr-mr = Melee or Ranged Attack Roll
# 2024 action tags; $ability: "Dexterity"
act-save = { $ability } Saving Throw:
act-save-fail = Failure:
act-save-fail-nth = { $n ->
    [1] First Failure:
    [2] Second Failure:
    [3] Third Failure:
   *[other] Failure { $n }:
}
act-save-fail-by = Failure by { $amount } or More:
act-save-success = Success:
act-save-success-or-fail = Failure or Success:
act-trigger = Trigger:
act-response = Response
act-miss = Miss:
act-hit-or-miss = Hit or Miss:
mw = Melee Weapon Attack
rw = Ranged Weapon Attack
mwrw = Melee or Ranged Weapon Attack

recharge = Recharge

### TRAITS
saving-throw = { $t ->
   [sing] Saving Throw
   *[plur] Saving Throws
}

skill = { $t ->
   *[sing] Skill
   [plur] Skills
   [acrobatics] acrobatics
   [animal] Animal Handling
   [arcana] arcana
   [athletics] athletics
   [deception] deception
   [history] history
   [insight] insight
   [intimidation] intimidation
   [investigation] investigation
   [medicine] medicine
   [nature] nature
   [perception] perception
   [performance] performance
   [persuasion] persuasion
   [religion] religion
   [sleightofhand] Sleight of Hand
   [stealth] stealth
   [survival] survival
}

tool = { $t ->
   *[sing] Tool
   [plur] Tools
}
skill-one-of = plus one of the following:
# unscaled summons: "1d8 + 3 + the spell's level"
# heading of a scaled summon: "Bestial Spirit (4th-Level Spell)", "Steel Defender (Level 7 Artificer)"
summon-spell-name = {$ordinal}-Level Spell
summon-class-name = Level {$level} {$class}
hit-your-spell-attack = your spell attack modifier
summon-spell-level = the spell's level
summon-class-level = your class level

senses = { $t ->
   *[sing] Sense
   [plur] Senses
   [blindsight] blindsight
   [darkvision] darkvision
   [tremorsense] tremorsense
   [truesight] truesight
   [passive] passive Perception
}

languages = { $t ->
   *[sing] Language
   [plur] Languages
   [X] Any (Choose)
   [XX] All
   [CS] Can't Speak Known Languages
   [LF] Languages Known in Life
   [TP] Telepathy
   [OTH] Other
   [AB] Abyssal
   [AQ] Aquan
   [AU] Auran
   [C] Common
   [CE] Celestial
   [CSL] Common Sign Language
   [D] Dwarvish
   [DR] Draconic
   [DS] Deep Speech
   [DU] Druidic
   [E] Elvish
   [G] Gnomish
   [GI] Giant
   [GO] Goblin
   [GTH] Gith
   [H] Halfling
   [I] Infernal
   [IG] Ignan
   [O] Orc
   [P] Primordial
   [S] Sylvan
   [T] Terran
   [TC] Thieves' Cant
   [U] Undercommon
}

damage-type = { $t ->
   [acid] acid
   [bludgeoning] bludgeoning
   [cold] cold
   [fire] fire
   [force] force
   [lightning] lightning
   [necrotic] necrotic
   [piercing] piercing
   [poison] poison
   [psychic] psychic
   [radiant] radiant
   [slashing] slashing
   [thunder] thunder
   *[other] other damage
}

vulnerable = { $t ->
  *[sing] Damage Vulnerability
   [plur] Damage Vulnerabilities
}

resist = { $t ->
  *[sing] Damage Resistance
   [plur] Damage Resistances
} 

immune = { $t ->
   *[sing] Damage Immunity
    [plur] Damage Immunities
}

data-condition = { $t -> 
   [blinded] blinded
   [charmed] charmed 
   [deafened] deafened 
   [exhaustion] exhaustion 
   [frightened] frightened 
   [grappled] grappled 
   [incapacitated] incapacitated 
   [invisible] invisible 
   [paralyzed] paralyzed
   [petrified] petrified 
   [poisoned] poisoned 
   [prone] prone
   [restrained] restrained 
   [stunned] stunned 
   [unconscious] unconscious 
   [disease] disease
   *[other] other condition
} 

condition-immune = { $t ->
  *[sing] Condition Immunity
   [plur] Condition Immunities
}

in-lair = or {$experience} XP when encountered in its lair

# 3 XP 700, or 1800 when part of a coven
coven = or {$cr} ({$exp} XP) when part of a coven
# digit grouping in XP values: 10,000
thousands-sep = {","}
xp = XP
cr = CR
proficiency-bonus = PB


################################################
#### Actions | Reactions | Bonus | Legendary
action = Actions
reaction = Reactions
bonus = Bonus Actions
legendary = Legendary Actions
mythic = Mythic Actions

### Variants
variant = Variant
summoned-by = Summoned By

# "Dragons as Innate Spellcasters" (generated for `dragonCastingColor`, from 5etools). The book texts are not
# shipped: they come from the user's non-srd file (docs/non-srd.example.json)
dragon-casting-name = Dragons as Innate Spellcasters
# $count: spells (Charisma modifier); $level: max spell level (0 = cantrips), $ordinal: "3rd"; $dc, $hit: numbers
dragon-casting-details = This dragon can innately cast { $count ->
    [1] one spell, once per day,
    [2] two spells, once per day each,
    [3] three spells, once per day each,
    [4] four spells, once per day each,
    [5] five spells, once per day each,
   *[other] { $count } spells, once per day each,
} requiring no material components. { $level ->
    [0] { $count ->
        [1] This spell is a cantrip.
       *[other] These spells are cantrips.
    }
   *[other] { $count ->
        [1] The spell's level can be no higher than { $ordinal }.
       *[other] Each spell's level can be no higher than { $ordinal }.
    }
} The dragon's spell save DC is { $dc }, and it has {"{"}@hit { $hit }{"}"} to hit with spell attacks.
dragon-casting-examples = A selection of examples are shown below:


### 2024 statblock labels
ac-2024 = AC
initiative-2024 = Initiative
hp-2024 = HP
mod-2024 = MOD
save-2024 = SAVE
saving-throws-2024 = Saving Throws
skills-2024 = Skills
tools-2024 = Tools
vulnerabilities-2024 = Vulnerabilities
resistances-2024 = Resistances
immunities-2024 = Immunities
gear-2024 = Gear
senses-2024 = Senses
languages-2024 = Languages
cr-2024 = CR
traits-2024 = Traits
none-2024 = None
# CR line: "CR 21 (XP 33,000, or 41,000 in lair; PB +7)"
in-lair-2024 = or {$xp} in lair

lair-actions = Lair Actions
regional-effects = Regional Effects
mythic-encounter = {$name} as a Mythic Encounter

# "the + short name" at the start of a sentence. $start: vowel / simpure / other
# (how the name begins, for languages whose article depends on it); $gender: m / f / n
short-name-the = { $named ->
    [yes] { $shortName }
   *[no] The { $shortName }
}
# 2014 Monster Manual wording. $shortName: the short name without article ("mummy lord"),
# $shortNameCap: the same, capitalized; $named: yes for named creatures (no article)
legendary-header-2014 = { $named ->
    [yes] {$shortName}
   *[no] The {$shortName}
} can take {$amount} { $amount ->
    [one] legendary action
   *[other] legendary actions
}, choosing from the options below. Only one legendary action can be used at a time and only at the end of another creature's turn. { $named ->
    [yes] {$shortName} regains spent legendary actions at the start of their turn.
   *[no] The {$shortName} regains spent legendary actions at the start of its turn.
}

# $lairAmount: uses in the lair; $lairCondition: when they apply ("in its lair" by default, see lair-condition)
legendary-header-lair-2014 = { $named ->
    [yes] {$shortName}
   *[no] The {$shortName}
} can take {$amount} { $amount ->
    [one] legendary action
   *[other] legendary actions
} (or {$lairAmount} when {$lairCondition}), choosing from the options below. Only one legendary action can be used at a time and only at the end of another creature's turn. { $named ->
    [yes] {$shortName} regains spent legendary actions at the start of their turn.
   *[no] The {$shortName} regains spent legendary actions at the start of its turn.
}
lair-condition = { $named ->
    [yes] in their lair
   *[no] in its lair
}

# 2024 wording. $theName: "The mummy lord" (sentence start), $theNameMid: "the mummy lord"; $named: yes for named creatures
legendary-header-2024 = Legendary Action Uses: {$amount}. Immediately after another creature's turn, {$theNameMid} can expend a use to take one of the following actions. {$theName} regains all expended uses at the start of each of { $named ->
    [yes] their
   *[no] its
} turns.

legendary-header-lair-2024 = Legendary Action Uses: {$amount} ({$lairAmount} in Lair). Immediately after another creature's turn, {$theNameMid} can expend a use to take one of the following actions. {$theName} regains all expended uses at the start of each of { $named ->
    [yes] their
   *[no] its
} turns.

attack = Attack
to-hit = to hit
hit = Hit
or = or
# joins the last item of a list: "a or b", "a, b, or c"
list-or = { $n ->
    [2] {" "}or{" "}
   *[other] {", "}or{" "}
}

# joins the last item of a list: "a and b", "a, b, and c"
list-and = { $n ->
    [2] {" "}and{" "}
   *[other] {", "}and{" "}
}
when = when

## Innate
innate-spellcasting = Innate Spellcasting
at-will = At will
day-each = each day
day = day

## Spellcasting
spellcasting = Spellcasting
cantrips = Cantrips (at will)

slot = { $t ->
  *[sing] slot
   [plur] slots
}

level = { $n ->
    [1] 1st level
    [2] 2nd level
    [3] 3rd level
   *[other] {$n}th level
}
ordinal = { $n ->
    [1] 1st
    [2] 2nd
    [3] 3rd
   *[other] {$n}th
}
# warlock-style slots; $lower, $upper: ordinals ("1st", "5th")
spell-level-range = {$lower}–{$upper} level ({$slots} {$upper}-level { $slots ->
    [one] slot
   *[other] slots
})

spell-type = { $t ->
   [constant] constant
   [will] At will
   [ritual] Ritual
   *[other] Translation Error in spell type
}

# $t: frequency key from the data, $n: how many uses (a number)
spell-frequency = { $t ->
   [rest] { $n }/rest
   [restLong] { $n }/long rest
   [daily] { $n }/day
   [weekly] { $n }/week
   [monthly] { $n }/month
   [yearly] { $n }/year
   [charges] { $n ->
      [one] { $n } charge
      *[other] { $n } charges
   }
   [legendary] { $n ->
      [one] { $n } legendary action
      *[other] { $n } legendary actions
   }
   *[other] Translation Error in spell frequency
}

# "1e", "2e", ...: the same frequency, applied to each listed spell ("1/day each")
spell-frequency-each = { spell-frequency } { each }

each = each

## Bonus Action
bonus-actions = Bonus Actions

## Legendary Action
legendary-actions = Legendary Actions
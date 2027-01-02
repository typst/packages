part = Parte

chapter = { $t ->
  *[sing] Capitolo
   [plur] Capitoli
   [short] Cap.
}

## Front matter
credits = Riconoscimenti
on-the-cover = In copertina
disclaimer = Avvertenza

## Spell
casting-time = Tempo di Lancio
range = Gittata
component = { $t ->
  *[sing] Componente
   [plur] Componenti
}
duration = Durata

## Feat
prerequisite = Prerequisito

## Map regions
# `@label` reference to an area: "area 1.b"
area-ref = area


###############################################
##### Incantesimi, talenti e oggetti da JSON di 5etools (`data:`)
## Diciture 2014 e 2024. Il testo dei dati (nomi, condizioni, note) non è tradotto.

## Incantesimo
spell-school = { $s ->
    [A] abiurazione
    [C] evocazione
    [D] divinazione
    [E] ammaliamento
    [V] invocazione
    [I] illusione
    [N] necromanzia
    [T] trasmutazione
    [P] psionica
   *[other] { $s }
}
spell-cantrip-2014 = Trucchetto di { $school }
spell-level-2014 = { $school-cap } di { $ordinal } livello
spell-cantrip-2024 = Trucchetto di { $school }
spell-level-2024 = { $school-cap } di livello { $level }
spell-ritual = rituale
spell-time-unit = { $unit ->
    [action] { $n ->
        [1] azione
       *[other] azioni
    }
    [bonus] { $n ->
        [1] azione bonus
       *[other] azioni bonus
    }
    [reaction] { $n ->
        [1] reazione
       *[other] reazioni
    }
    [round] round
    [minute] { $n ->
        [1] minuto
       *[other] minuti
    }
    [hour] { $n ->
        [1] ora
       *[other] ore
    }
    [ritual] rituale
   *[other] { $unit }
}
spell-range = { $t ->
    [self] Incantatore
    [touch] Contatto
    [sight] Vista
    [unlimited] Illimitata
    [plane] Illimitata sullo stesso piano
   *[special] Speciale
}
spell-unit = { $unit ->
    [feet] { $n ->
        [1] piede
       *[other] piedi
    }
    [miles] { $n ->
        [1] miglio
       *[other] miglia
    }
    [yards] { $n ->
        [1] iarda
       *[other] iarde
    }
    [inches] { $n ->
        [1] pollice
       *[other] pollici
    }
   *[other] { $unit }
}
# in italiano l'unità segue la misura al plurale: "cono di 15 piedi"
spell-area = { $shape ->
    [sphere] Incantatore (raggio di { $size } { $units })
    [radius] Incantatore (raggio di { $size } { $units })
    [hemisphere] Incantatore (emisfero di raggio { $size } { $units })
    [cylinder] Incantatore (cilindro di raggio { $size } { $units })
    [cone] Incantatore (cono di { $size } { $units })
    [cube] Incantatore (cubo di { $size } { $units })
    [line] Incantatore (linea di { $size } { $units })
    [emanation] Incantatore (emanazione di { $size } { $units })
   *[other] Incantatore ({ $shape } di { $size } { $units })
}
spell-duration = { $t ->
    [instant] Istantanea
    [permanent] Permanente
   *[special] Speciale
}
spell-duration-unit = { $unit ->
    [turn] { $n ->
        [1] turno
       *[other] turni
    }
    [round] round
    [minute] { $n ->
        [1] minuto
       *[other] minuti
    }
    [hour] { $n ->
        [1] ora
       *[other] ore
    }
    [day] { $n ->
        [1] giorno
       *[other] giorni
    }
    [week] { $n ->
        [1] settimana
       *[other] settimane
    }
    [month] { $n ->
        [1] mese
       *[other] mesi
    }
    [year] { $n ->
        [1] anno
       *[other] anni
    }
   *[other] { $unit }
}
spell-concentration = Concentrazione
spell-concentration-up-to = Concentrazione, fino a { $time }
spell-up-to = Fino a { $time }
spell-until = Finché non viene { $ends }
spell-end = { $e ->
    [dispel] dissolto
    [trigger] attivato
    [discharge] scaricato
   *[other] { $e }
}
spell-see-below = (vedi sotto)
spell-none = Nessuna

## Talento
feat-category = { $c ->
    [O] Talento di origine
    [G] Talento generale
    [FS] Talento di stile di combattimento
    [FSP] Sostituzione dello stile di combattimento (paladino)
    [FSR] Sostituzione dello stile di combattimento (ranger)
    [EB] Dono epico
    [D] Talento del marchio del drago
    [DG] Dono oscuro
   *[other] Talento { $c }
}
prerequisites = { $n ->
    [1] Prerequisito
   *[other] Prerequisiti
}
prereq-level-2014 = { $ordinal } livello
prereq-level-2024 = Livello { $level }+
prereq-ability-2014 = { $abilities } { $score } o superiore
prereq-ability-2024 = { $abilities } { $score }+
prereq-spellcasting = La capacità di lanciare almeno un incantesimo
prereq-spellcasting2020 = Privilegio Incantesimi o Magia del Patto
prereq-spellcasting-feature = Privilegio Incantesimi
prereq-spellcasting-prepared = Privilegio Incantesimi di una classe che prepara gli incantesimi
prereq-feature-2024 = { $n ->
    [1] Privilegio { $features }
   *[other] Privilegi { $features }
}
prereq-campaign = Campagna di { $campaigns }
prereq-armor-2014 = { $armor ->
    [light] Competenza nelle armature leggere
    [medium] Competenza nelle armature medie
    [heavy] Competenza nelle armature pesanti
    [shield] Competenza negli scudi
   *[other] Competenza nelle armature { $armor }
}
prereq-armor-2024 = { $armor ->
    [light] Addestramento nelle armature leggere
    [medium] Addestramento nelle armature medie
    [heavy] Addestramento nelle armature pesanti
    [shield] Addestramento negli scudi
   *[other] Addestramento nelle armature { $armor }
}
prereq-weapon = Competenza in un'arma { $weapon ->
    [simple] semplice
    [martial] da guerra
   *[other] { $weapon }
}
prereq-skill = Competenza { $n ->
    [1] nell'abilità
   *[other] nelle abilità
} { $skills }
prereq-tool = Competenza con { $tools }
prereq-feat-category = Qualsiasi { $categories }
prereq-exclusive-feat-category = Non avere un altro { $categories }
feat-asi = Aumenta il tuo punteggio di { $ability } di { $n }, fino a un massimo di { $max }.
feat-asi-any = Aumenta di { $n } un punteggio di caratteristica a tua scelta, fino a un massimo di { $max }.
feat-asi-choose = Aumenta il tuo punteggio di { $abilities } di { $n }, fino a un massimo di { $max }.
feat-asi-name = Aumento dei punteggi di caratteristica
prereq-pact = { $pact ->
    [Chain] Patto della Catena
    [Tome] Patto del Tomo
    [Blade] Patto della Lama
    [Talisman] Patto del Talismano
   *[other] { $pact }
}
prereq-patron = Patrono { $patron }
prereq-expertise-any = Maestria in un'abilità
prereq-expertise = Maestria in { $skills }
prereq-spellcasting-focus-any = Capacità di usare un focus da incantatore
prereq-spellcasting-focus = Capacità di usare { $foci } come focus da incantatore
prereq-focus = { $f ->
    [arcane] un focus arcano
    [druid] un focus druidico
    [holy] un simbolo sacro
    [artisansTool] strumenti da artigiano
   *[other] { $f }
}
prereq-psionics = Privilegio Talento psionico o talento Talento selvaggio
prereq-item-property = Proprietà { $props }
prereq-no-item-property = Nessun'altra proprietà
prereq-culture = Cultura { $cultures }
prereq-membership = Appartenenza a { $groups }
prereq-group = Gruppo { $groups }
feat-asi-weight = { $first ->
    [yes] un punteggio di caratteristica
   *[no] un altro punteggio di caratteristica
} da { $dir ->
    [inc] aumentare
   *[dec] diminuire
} di { $n }
feat-asi-weighted = Scegli { $choices }.
feat-asi-weighted-from = Scegli { $choices } tra { $abilities }.
item-property = { $p ->
    [A] munizioni
    [AF] munizioni
    [BF] fuoco a raffica
    [F] accurata
    [H] pesante
    [L] leggera
    [LD] ricarica
    [R] portata
    [RLD] ricaricare
    [S] speciale
    [T] da lancio
    [TwoH] a due mani
    [V] versatile
   *[other] { $p }
}

## Oggetto
item-type = { $t ->
    [M] arma da mischia
    [R] arma a distanza
    [A] munizioni
    [AF] munizioni
    [LA] armatura leggera
    [MA] armatura media
    [HA] armatura pesante
    [S] scudo
    [P] pozione
    [RG] anello
    [RD] verga
    [SC] pergamena
    [ST] bastone
    [WD] bacchetta
    [G] equipaggiamento da avventura
    [SCF] focus da incantatore
    [INS] strumento musicale
    [AT] strumenti da artigiano
    [T] strumento
    [GS] set da gioco
    [FD] cibo e bevande
    [TG] merce
    [TB] lingotto
    [MNT] cavalcatura
    [VEH] veicolo (terrestre)
    [SHP] veicolo (acquatico)
    [AIR] veicolo (aereo)
    [SPC] veicolo (spaziale)
    [TAH] finimenti e bardature
    [EXP] esplosivo
    [GV] variante generica
    [OTH] altro
    [treasure] tesoro
    [treasureA] tesoro (oggetto d'arte)
    [treasureC] tesoro (monete)
    [treasureG] tesoro (gemma)
   *[other] { $t }
}
item-wondrous = oggetto meraviglioso
item-weapon = arma
item-armor = armatura
item-rarity = { $r ->
    [common] { $gender ->
        [f] comune
        [mp] comuni
        [fp] comuni
       *[m] comune
    }
    [uncommon] { $gender ->
        [f] non comune
        [mp] non comuni
        [fp] non comuni
       *[m] non comune
    }
    [rare] { $gender ->
        [f] rara
        [mp] rari
        [fp] rare
       *[m] raro
    }
    [very-rare] { $gender ->
        [f] molto rara
        [mp] molto rari
        [fp] molto rare
       *[m] molto raro
    }
    [legendary] { $gender ->
        [f] leggendaria
        [mp] leggendari
        [fp] leggendarie
       *[m] leggendario
    }
    [artifact] { $gender ->
        [f] artefatto
        [mp] artefatti
        [fp] artefatti
       *[m] artefatto
    }
   *[other] { $r }
}
# l10n: helper
# grammatical gender of a type (m, f, mp, fp), for the rarity adjective; $t: as in item-type, or wondrous / weapon / armor
item-gender = { $t ->
    [M] f
    [R] f
    [A] fp
    [AF] fp
    [LA] f
    [MA] f
    [HA] f
    [S] m
    [P] f
    [RG] m
    [RD] f
    [SC] f
    [ST] m
    [WD] f
    [G] m
    [SCF] m
    [INS] m
    [AT] mp
    [T] m
    [GS] m
    [FD] mp
    [TG] f
    [TB] m
    [MNT] f
    [VEH] m
    [SHP] m
    [AIR] m
    [SPC] m
    [TAH] mp
    [EXP] m
    [GV] f
    [OTH] m
    [treasure] m
    [treasureA] m
    [treasureC] m
    [treasureG] m
    [wondrous] m
    [weapon] f
    [armor] f
   *[other] m
}
# generic magic variants ("+1 Weapon"): "Weapon (any)", "Armor (medium or heavy)"; $d: what the variant requires
item-variant = { $d ->
    [any] qualsiasi
    [sword] qualsiasi spada
    [axe] qualsiasi ascia
    [bow] qualsiasi arco
    [martial] qualsiasi da guerra
    [simple] qualsiasi semplice
    [melee] qualsiasi da mischia
    [ranged] qualsiasi a distanza
    [light] leggera
    [medium] media
    [heavy] pesante
    [shield] scudo
    [arcane] arcano
    [druid] druidico
    [holy] sacro
   *[other] { $d }
}
item-attunement = (richiede sintonia)
item-attunement-by = (richiede sintonia { $by })
item-attunement-optional = (sintonia facoltativa)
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

# Italian nouns are masculine (m) or feminine (f); the size adjective follows the noun
# and agrees with it in gender and number (Bestia Minuscola, Bestie Minuscole).

gender =
    { $mtype ->
        [aberration] f
        [beast] f
        [celestial] m
        [construct] m
        [dragon] m
        [elemental] m
        [fey] m
        [fiend] m
        [giant] m
        [humanoid] m
        [monstrosity] f
        [ooze] f
        [plant] f
        [undead] m
        [swarm] m
       *[other] f
    }

## Size: F D T S M L H G C V
# size-m / size-f: masculine / feminine adjective, singular/plural via $count

size-m =
    { $msize ->
        [F]
            { $count ->
                [one] Infinitesimale
               *[other] Infinitesimali
            }
        [D]
            { $count ->
                [one] Minuscolo
               *[other] Minuscoli
            }
        [T]
            { $count ->
                [one] Minuscolo
               *[other] Minuscoli
            }
        [S]
            { $count ->
                [one] Piccolo
               *[other] Piccoli
            }
        [M]
            { $count ->
                [one] Medio
               *[other] Medii
            }
        [L]
            { $count ->
                [one] Grande
               *[other] Grandi
            }
        [H]
            { $count ->
                [one] Enorme
               *[other] Enormi
            }
        [G]
            { $count ->
                [one] Mastodontico
               *[other] Mastodontici
            }
        [C]
            { $count ->
                [one] Colossale
               *[other] Colossali
            }
        [V]
            { $count ->
                [one] Variabile
               *[other] Variabili
            }
       *[other]
            { $count ->
                [one] Sconosciuto
               *[other] Sconosciuti
            }
    }

size-f =
    { $msize ->
        [F]
            { $count ->
                [one] Infinitesimale
               *[other] Infinitesimali
            }
        [D]
            { $count ->
                [one] Minuscola
               *[other] Minuscole
            }
        [T]
            { $count ->
                [one] Minuscola
               *[other] Minuscole
            }
        [S]
            { $count ->
                [one] Piccola
               *[other] Piccole
            }
        [M]
            { $count ->
                [one] Media
               *[other] Medie
            }
        [L]
            { $count ->
                [one] Grande
               *[other] Grandi
            }
        [H]
            { $count ->
                [one] Enorme
               *[other] Enormi
            }
        [G]
            { $count ->
                [one] Mastodontica
               *[other] Mastodontiche
            }
        [C]
            { $count ->
                [one] Colossale
               *[other] Colossali
            }
        [V]
            { $count ->
                [one] Variabile
               *[other] Variabili
            }
       *[other]
            { $count ->
                [one] Sconosciuta
               *[other] Sconosciute
            }
    }

## Type noun, singular/plural via $count

type =
    { $mtype ->
        [aberration]
            { $count ->
                [one] Aberrazione
               *[other] Aberrazioni
            }
        [beast]
            { $count ->
                [one] Bestia
               *[other] Bestie
            }
        [celestial]
            { $count ->
                [one] Celestiale
               *[other] Celestiali
            }
        [construct]
            { $count ->
                [one] Costrutto
               *[other] Costrutti
            }
        [dragon]
            { $count ->
                [one] Drago
               *[other] Draghi
            }
        [elemental]
            { $count ->
                [one] Elementale
               *[other] Elementali
            }
        [fey]
            { $count ->
                [one] Fatato
               *[other] Fatati
            }
        [fiend]
            { $count ->
                [one] Demone
               *[other] Demoni
            }
        [giant]
            { $count ->
                [one] Gigante
               *[other] Giganti
            }
        [humanoid]
            { $count ->
                [one] Umanoide
               *[other] Umanoidi
            }
        [monstrosity]
            { $count ->
                [one] Mostruosità
               *[other] Mostruosità
            }
        [ooze]
            { $count ->
                [one] Melma
               *[other] Melme
            }
        [plant]
            { $count ->
                [one] Pianta
               *[other] Piante
            }
        [undead]
            { $count ->
                [one] Non Morto
               *[other] Non Morti
            }
       *[other]
            { $count ->
                [one] Creatura
               *[other] Creature
            }
    }

swarm-noun =
    { $count ->
        [one] Sciame
       *[other] Sciami
    }

## Phrases: word order is decided here
# creature picks the adjective from $mtype, so it also works when $gender is not passed

creature = { type } { $mtype ->
        [aberration] { size-f }
        [beast] { size-f }
        [celestial] { size-m }
        [construct] { size-m }
        [dragon] { size-m }
        [elemental] { size-m }
        [fey] { size-m }
        [fiend] { size-m }
        [giant] { size-m }
        [humanoid] { size-m }
        [monstrosity] { size-f }
        [ooze] { size-f }
        [plant] { size-f }
        [undead] { size-m }
       *[other] { size-f }
    }

# size-word / creature-sizes: same agreement as creature, for monsters with several sizes
size-word = { $mtype ->
        [aberration] { size-f }
        [beast] { size-f }
        [celestial] { size-m }
        [construct] { size-m }
        [dragon] { size-m }
        [elemental] { size-m }
        [fey] { size-m }
        [fiend] { size-m }
        [giant] { size-m }
        [humanoid] { size-m }
        [monstrosity] { size-f }
        [ooze] { size-f }
        [plant] { size-f }
        [undead] { size-m }
       *[other] { size-f }
    }

creature-sizes = { type } { $sizes }
# solo il tipo ("celestiale"), per le liste di tipi
type-word = { type }
# $sizes e $types già composti dal codice: "Medio", "celestiale, folletto o immondo"
creature-types = { $types } { $sizes }
# $level: ordinale ("3°"), $creature: il resto della frase
creature-level = { $creature } di { $level } livello

swarm = { swarm-noun } { $gender ->
        [f] { size-f }
       *[m] { size-m }
    } di { $inner }

### Alignment
L = Legale
N = Neutrale
NX = Neutrale
NY = Neutrale
C = Caotico
G = Buono
E = Malvagio
U = Non Allineato
A = Qualsiasi Allineamento

CGNYE = Qualsiasi Allineamento Caotico
LGNYE = Qualsiasi Allineamento Legale
NXGNYE = Qualsiasi Allineamento Neutrale
NXCGNYE = Qualsiasi Allineamento Non Legale
LNXGNYE = Qualsiasi Allineamento Non Caotico
LNXCNYE = Qualsiasi Allineamento Non Buono
LNXCG = Qualsiasi Allineamento Buono
LNXCGNY = Qualsiasi Allineamento Non Malvagio
LNXCE = Qualsiasi Allineamento Malvagio

### Speed
stype = 
   { $stype ->
      [walk] camminare
      [burrow] scavare
      [climb] arrampicarsi
      [fly] volare
      [swim] nuotare
      *[other] sconosciuto
   }

### Misc
dc = CD
armor-class = Classe Armatura
hit-points = Punti Vita
speed = Velocità

### Ability Score
str = { $t ->
   *[short] for
   [long] forza
}
dex = { $t ->
   *[short] des
   [long] destrezza
}
con = { $t ->
   *[short] cos
   [long] costituzione
}
int = { $t ->
   *[short] int
   [long] intelligenza
}
wis = { $t ->
   *[short] sag
   [long] saggezza
}
cha = { $t ->
   *[short] car
   [long] carisma
}

### Attacks
ms = Attacco Magico da Mischia
rs = Attacco Magico a Distanza
mw = Attacco con Arma da Mischia
rw = Attacco con Arma a Distanza
mwrw = Attacco con Arma da Mischia o a Distanza
msrs = Attacco Magico da Mischia o a Distanza
m = Attacco in Mischia
r = Attacco a Distanza
mr = Attacco in Mischia o a Distanza
atkr-m = Tiro per Colpire in Mischia
atkr-r = Tiro per Colpire a Distanza
atkr-mr = Tiro per Colpire in Mischia o a Distanza
act-save = Tiro Salvezza su { $ability }:
act-save-fail = Fallimento:
act-save-fail-nth = { $n ->
    [1] Primo Fallimento:
    [2] Secondo Fallimento:
    [3] Terzo Fallimento:
   *[other] Fallimento { $n }:
}
act-save-fail-by = Fallimento di { $amount } o più:
act-save-success = Successo:
act-save-success-or-fail = Fallimento o Successo:
act-trigger = Innesco:
act-response = Risposta
act-miss = Mancato:
act-hit-or-miss = Colpito o Mancato:

recharge = Ricarica

### TRAITS
saving-throw = { $t ->
   [sing] Tiro Salvezza
   *[plur] Tiri Salvezza
}

skill = { $t ->
   *[sing] Abilità
   [plur] Abilità
   [acrobatics] acrobatica
   [animal] addestrare Animali
   [arcana] arcana
   [athletics] atletica
   [deception] inganno
   [history] storia
   [insight] intuito
   [intimidation] intimidire
   [investigation] indagare
   [medicine] medicina
   [nature] natura
   [perception] percezione
   [performance] intrattenere
   [persuasion] persuasione
   [religion] religione
   [sleightofhand] rapidità di mano
   [stealth] furtività
   [survival] sopravvivenza
}

tool = { $t ->
   *[sing] Strumento
   [plur] Strumenti
}
skill-one-of = più una delle seguenti:
# unscaled summons: "1d8 + 3 + the spell's level"
# heading of a scaled summon: "Bestial Spirit (4th-Level Spell)", "Steel Defender (Level 7 Artificer)"
summon-spell-name = incantesimo di {$ordinal} livello
summon-class-name = {$class} di livello {$level}
hit-your-spell-attack = il tuo modificatore di attacco con incantesimi
summon-spell-level = il livello dell'incantesimo
summon-class-level = il tuo livello di classe

senses = { $t ->
   *[sing] Senso
   [plur] Sensi
   [blindsight] vista cieca
   [darkvision] visione al buio
   [tremorsense] percezione tellurica
   [truesight] vista vera
   [passive] Percezione passiva
}

languages = { $t ->
   *[sing] Lingua
   [plur] Lingue
   [X] Qualsiasi (a scelta)
   [XX] Tutte
   [CS] Non Parla le Lingue Conosciute
   [LF] Lingue Conosciute in Vita
   [TP] Telepatia
   [OTH] Altro
   [AB] Abissale
   [AQ] Aquan
   [AU] Auran
   [C] Comune
   [CE] Celestiale
   [CSL] Linguaggio dei Segni Comune
   [D] Nanico
   [DR] Draconico
   [DS] Linguaggio delle Profondità
   [DU] Druidico
   [E] Elfico
   [G] Gnomesco
   [GI] Gigante
   [GO] Goblin
   [GTH] Gith
   [H] Halfling
   [I] Infernale
   [IG] Ignan
   [O] Orchesco
   [P] Primordiale
   [S] Silvano
   [T] Terran
   [TC] Gergo dei Ladri
   [U] Sottocomune
}

damage-type = { $t ->
   [acid] acido
   [bludgeoning] contundente
   [cold] freddo
   [fire] fuoco
   [force] forza
   [lightning] fulmine
   [necrotic] necrotico
   [piercing] perforante
   [poison] veleno
   [psychic] psichico
   [radiant] radiante
   [slashing] tagliente
   [thunder] tuono
   *[other] altro danno
}

vulnerable = { $t ->
  *[sing] Vulnerabilità ai Danni
   [plur] Vulnerabilità ai Danni
}

resist = { $t ->
  *[sing] Resistenza ai Danni
   [plur] Resistenza ai Danni
} 

immune = { $t ->
   *[sing] Immunità ai Danni
    [plur] Immunità ai Danni
}

data-condition = { $t -> 
   [blinded] accecato
   [charmed] affascinato
   [deafened] assordato
   [exhaustion] indebolimento
   [frightened] spaventato
   [grappled] afferrato
   [incapacitated] incapacitato
   [invisible] invisibile
   [paralyzed] paralizzato
   [petrified] pietrificato
   [poisoned] avvelenato
   [prone] prono
   [restrained] trattenuto
   [stunned] stordito
   [unconscious] privo di sensi
   [disease] malattia
   *[other] altra condizione
} 

condition-immune = { $t ->
  *[sing] Immunità alle Condizioni
   [plur] Immunità alle Condizioni
}

in-lair = o {$experience} PE nella sua tana

# 3 PE 700, o 1800 se parte di una congrega
coven = o {$cr} ({$exp} PE) se parte di una congrega
# digit grouping in XP values: 10.000
thousands-sep = {"."}
xp = PE
cr = Sfida
proficiency-bonus = BC

################################################
#### Actions | Reactions | Bonus | Legendary
action = Azioni
reaction = Reazioni
bonus = Azioni Bonus
legendary = Azioni Leggendarie
mythic = Azioni Mitiche
variant = Variante
summoned-by = Evocato da


### 2024 statblock labels
ac-2024 = CA
initiative-2024 = Iniziativa
hp-2024 = PF
mod-2024 = MOD
save-2024 = TS
saving-throws-2024 = Tiri Salvezza
skills-2024 = Abilità
tools-2024 = Strumenti
vulnerabilities-2024 = Vulnerabilità
resistances-2024 = Resistenze
immunities-2024 = Immunità
gear-2024 = Equipaggiamento
senses-2024 = Sensi
languages-2024 = Lingue
cr-2024 = GS
traits-2024 = Tratti
none-2024 = Nessuna
# CR line: "CR 21 (XP 33,000, or 41,000 in lair; PB +7)"
in-lair-2024 = o {$xp} nella tana

lair-actions = Azioni di Tana
regional-effects = Effetti Regionali
mythic-encounter = {$name} come Incontro Mitico

# "articolo + nome breve" a inizio frase. $start: vowel (a, e, i, o, u, h), simpure (s+consonante, z, gn, ps, x, y), other; $gender: m / f
short-name-the = { $named ->
    [yes] { $shortName }
   *[no] { $gender ->
        [f] { $start ->
            [vowel] L'{ $shortName }
           *[other] La { $shortName }
        }
       *[m] { $start ->
            [vowel] L'{ $shortName }
            [simpure] Lo { $shortName }
           *[other] Il { $shortName }
        }
    }
}
# 2014 Monster Manual wording. $shortName: the short name without article ("mummy lord"),
# $shortNameCap: the same, capitalized; $named: yes for named creatures (no article)
legendary-header-2014 = {$theName} può effettuare {$amount} { $amount ->
    [one] azione leggendaria
   *[other] azioni leggendarie
}, scegliendo tra le opzioni sottostanti. È possibile usare una sola azione leggendaria alla volta, e solo alla fine del turno di un'altra creatura. {$theName} recupera le azioni leggendarie spese all'inizio del proprio turno.

legendary-header-lair-2014 = {$theName} può effettuare {$amount} { $amount ->
    [one] azione leggendaria
   *[other] azioni leggendarie
} (o {$lairAmount} quando si trova {$lairCondition}), scegliendo tra le opzioni sottostanti. È possibile usare una sola azione leggendaria alla volta, e solo alla fine del turno di un'altra creatura. {$theName} recupera le azioni leggendarie spese all'inizio del proprio turno.

lair-condition = nella sua tana

# 2024 wording. $theName: "The mummy lord" (sentence start), $theNameMid: "the mummy lord"; $named: yes for named creatures
legendary-header-2024 = Usi di Azione Leggendaria: {$amount}. Subito dopo il turno di un'altra creatura, {$theNameMid} può spendere un uso per effettuare una delle azioni seguenti. {$theName} recupera tutti gli usi spesi all'inizio di ogni suo turno.

legendary-header-lair-2024 = Usi di Azione Leggendaria: {$amount} ({$lairAmount} nella Tana). Subito dopo il turno di un'altra creatura, {$theNameMid} può spendere un uso per effettuare una delle azioni seguenti. {$theName} recupera tutti gli usi spesi all'inizio di ogni suo turno.

attack = Attacco
to-hit = per colpire
hit = Colpito
or = o
# joins the last item of a list: "a e b", "a, b e c"
# unisce l'ultimo elemento di una lista: "a o b", "a, b o c"
list-or = {" "}o{" "}

list-and = {" "}e{" "}
when = quando

## Innate
innate-spellcasting = Incantesimi Innati
at-will = A volontà
day-each = ogni giorno
day = al Giorno

## Spellcasting
spellcasting = Incantesimi
cantrips = Trucchetti (a volontà)

slot = { $t ->
  *[sing] slot
   [plur] slot
}

level = { $n ->
   *[other] { $n }° livello
}
ordinal = {$n}°
# slot come quelli del warlock; $lower, $upper: ordinali ("1°", "5°")
spell-level-range = {$lower}–{$upper} livello ({$slots} slot di {$upper} livello)

spell-type = { $t ->
   [constant] costante
   [will] A volontà
   [ritual] Rituale
   *[other] Errore di traduzione nel tipo di incantesimo
}

# $t: frequency key from the data, $n: how many uses (a number)
spell-frequency = { $t ->
   [rest] { $n }/riposo
   [restLong] { $n }/riposo lungo
   [daily] { $n }/giorno
   [weekly] { $n }/settimana
   [monthly] { $n }/mese
   [yearly] { $n }/anno
   [charges] { $n ->
      [one] { $n } carica
      *[other] { $n } cariche
   }
   [legendary] { $n ->
      [one] { $n } azione leggendaria
      *[other] { $n } azioni leggendarie
   }
   *[other] Errore di traduzione nella frequenza dell'incantesimo
}

# "1e", "2e", ...: the same frequency, applied to each listed spell ("1/day each")
spell-frequency-each = { spell-frequency } { each }

each = ciascuno

## Bonus Action
bonus-actions = Azioni Bonus

## Legendary Action
legendary-actions = Azioni Leggendarie

## Untranslated: added by scripts/l10n-sync.py, translate and remove the marker

# l10n: untranslated
dragon-casting-name = Dragons as Innate Spellcasters

# l10n: untranslated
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

# l10n: untranslated
dragon-casting-examples = A selection of examples are shown below:

part = Parte

chapter = { $t ->
  *[sing] Capítulo
   [plur] Capítulos
   [short] Cap.
}

## Front matter
credits = Créditos
on-the-cover = Na capa
disclaimer = Aviso

## Spell
casting-time = Tempo de Conjuração
range = Alcance
component = { $t ->
  *[sing] Componente
   [plur] Componentes
}
duration = Duração

## Feat
prerequisite = Pré-requisito

## Map regions
# `@label` reference to an area: "area 1.b"
area-ref = área


###############################################
##### Magias, talentos e itens de JSON do 5etools (`data:`)
## Textos de 2014 e 2024. O texto dos dados (nomes, condições, notas) não é traduzido.

## Magia
spell-school = { $s ->
    [A] abjuração
    [C] conjuração
    [D] adivinhação
    [E] encantamento
    [V] evocação
    [I] ilusão
    [N] necromancia
    [T] transmutação
    [P] psiônica
   *[other] { $s }
}
spell-cantrip-2014 = Truque de { $school }
spell-level-2014 = { $school-cap } de { $ordinal } nível
spell-cantrip-2024 = Truque de { $school }
spell-level-2024 = { $school-cap } de nível { $level }
spell-ritual = ritual
spell-time-unit = { $unit ->
    [action] { $n ->
        [1] ação
       *[other] ações
    }
    [bonus] { $n ->
        [1] ação bônus
       *[other] ações bônus
    }
    [reaction] { $n ->
        [1] reação
       *[other] reações
    }
    [round] { $n ->
        [1] rodada
       *[other] rodadas
    }
    [minute] { $n ->
        [1] minuto
       *[other] minutos
    }
    [hour] { $n ->
        [1] hora
       *[other] horas
    }
    [ritual] ritual
   *[other] { $unit }
}
spell-range = { $t ->
    [self] Pessoal
    [touch] Toque
    [sight] Visão
    [unlimited] Ilimitado
    [plane] Ilimitado no mesmo plano
   *[special] Especial
}
spell-unit = { $unit ->
    [feet] { $n ->
        [1] pé
       *[other] pés
    }
    [miles] { $n ->
        [1] milha
       *[other] milhas
    }
    [yards] { $n ->
        [1] jarda
       *[other] jardas
    }
    [inches] { $n ->
        [1] polegada
       *[other] polegadas
    }
   *[other] { $unit }
}
spell-area = { $shape ->
    [sphere] Pessoal (raio de { $size } { $units })
    [radius] Pessoal (raio de { $size } { $units })
    [hemisphere] Pessoal (hemisfério de { $size } { $units } de raio)
    [cylinder] Pessoal (cilindro de { $size } { $units } de raio)
    [cone] Pessoal (cone de { $size } { $units })
    [cube] Pessoal (cubo de { $size } { $units })
    [line] Pessoal (linha de { $size } { $units })
    [emanation] Pessoal (emanação de { $size } { $units })
   *[other] Pessoal ({ $shape } de { $size } { $units })
}
spell-duration = { $t ->
    [instant] Instantânea
    [permanent] Permanente
   *[special] Especial
}
spell-duration-unit = { $unit ->
    [turn] { $n ->
        [1] turno
       *[other] turnos
    }
    [round] { $n ->
        [1] rodada
       *[other] rodadas
    }
    [minute] { $n ->
        [1] minuto
       *[other] minutos
    }
    [hour] { $n ->
        [1] hora
       *[other] horas
    }
    [day] { $n ->
        [1] dia
       *[other] dias
    }
    [week] { $n ->
        [1] semana
       *[other] semanas
    }
    [month] { $n ->
        [1] mês
       *[other] meses
    }
    [year] { $n ->
        [1] ano
       *[other] anos
    }
   *[other] { $unit }
}
spell-concentration = Concentração
spell-concentration-up-to = Concentração, até { $time }
spell-up-to = Até { $time }
spell-until = Até ser { $ends }
spell-end = { $e ->
    [dispel] dissipada
    [trigger] ativada
    [discharge] descarregada
   *[other] { $e }
}
spell-see-below = (veja abaixo)
spell-none = Nenhum

## Talento
feat-category = { $c ->
    [O] Talento de origem
    [G] Talento geral
    [FS] Talento de estilo de luta
    [FSP] Substituição de estilo de luta (paladino)
    [FSR] Substituição de estilo de luta (patrulheiro)
    [EB] Dádiva épica
    [D] Talento de marca do dragão
    [DG] Dádiva sombria
   *[other] Talento { $c }
}
prerequisites = { $n ->
    [1] Pré-requisito
   *[other] Pré-requisitos
}
prereq-level-2014 = { $ordinal } nível
prereq-level-2024 = Nível { $level }+
prereq-ability-2014 = { $abilities } { $score } ou mais
prereq-ability-2024 = { $abilities } { $score }+
prereq-spellcasting = A habilidade de conjurar pelo menos uma magia
prereq-spellcasting2020 = Característica Conjuração ou Magia de Pacto
prereq-spellcasting-feature = Característica Conjuração
prereq-spellcasting-prepared = Característica Conjuração de uma classe que prepara magias
prereq-feature-2024 = { $n ->
    [1] Característica { $features }
   *[other] Características { $features }
}
prereq-campaign = Campanha de { $campaigns }
prereq-armor-2014 = { $armor ->
    [light] Proficiência com armaduras leves
    [medium] Proficiência com armaduras médias
    [heavy] Proficiência com armaduras pesadas
    [shield] Proficiência com escudos
   *[other] Proficiência com armaduras { $armor }
}
prereq-armor-2024 = { $armor ->
    [light] Treinamento com armaduras leves
    [medium] Treinamento com armaduras médias
    [heavy] Treinamento com armaduras pesadas
    [shield] Treinamento com escudos
   *[other] Treinamento com armaduras { $armor }
}
prereq-weapon = Proficiência com uma arma { $weapon ->
    [simple] simples
    [martial] marcial
   *[other] { $weapon }
}
prereq-skill = Proficiência { $n ->
    [1] na perícia
   *[other] nas perícias
} { $skills }
prereq-tool = Proficiência com { $tools }
prereq-feat-category = Qualquer { $categories }
prereq-exclusive-feat-category = Não ter outro { $categories }
feat-asi = Aumente seu valor de { $ability } em { $n }, até um máximo de { $max }.
feat-asi-any = Aumente em { $n } um valor de atributo à sua escolha, até um máximo de { $max }.
feat-asi-choose = Aumente seu valor de { $abilities } em { $n }, até um máximo de { $max }.
feat-asi-name = Aumento no valor de atributo
prereq-pact = { $pact ->
    [Chain] Pacto da Corrente
    [Tome] Pacto do Tomo
    [Blade] Pacto da Lâmina
    [Talisman] Pacto do Talismã
   *[other] { $pact }
}
prereq-patron = Patrono { $patron }
prereq-expertise-any = Especialização em uma perícia
prereq-expertise = Especialização em { $skills }
prereq-spellcasting-focus-any = Capacidade de usar um foco de conjuração
prereq-spellcasting-focus = Capacidade de usar { $foci } como foco de conjuração
prereq-focus = { $f ->
    [arcane] um foco arcano
    [druid] um foco druídico
    [holy] um símbolo sagrado
    [artisansTool] ferramentas de artesão
   *[other] { $f }
}
prereq-psionics = Característica Talento Psiônico ou talento Talento Selvagem
prereq-item-property = Propriedade { $props }
prereq-no-item-property = Nenhuma outra propriedade
prereq-culture = Cultura { $cultures }
prereq-membership = Membro de { $groups }
prereq-group = Grupo { $groups }
feat-asi-weight = { $first ->
    [yes] um valor de atributo
   *[no] outro valor de atributo
} para { $dir ->
    [inc] aumentar
   *[dec] diminuir
} em { $n }
feat-asi-weighted = Escolha { $choices }.
feat-asi-weighted-from = Escolha { $choices } entre { $abilities }.
item-property = { $p ->
    [A] munição
    [AF] munição
    [BF] rajada
    [F] acuidade
    [H] pesada
    [L] leve
    [LD] recarga
    [R] alcance
    [RLD] recarregar
    [S] especial
    [T] arremesso
    [TwoH] duas mãos
    [V] versátil
   *[other] { $p }
}

## Item
item-type = { $t ->
    [M] arma corpo a corpo
    [R] arma à distância
    [A] munição
    [AF] munição
    [LA] armadura leve
    [MA] armadura média
    [HA] armadura pesada
    [S] escudo
    [P] poção
    [RG] anel
    [RD] bastão
    [SC] pergaminho
    [ST] cajado
    [WD] varinha
    [G] equipamento de aventura
    [SCF] foco de conjuração
    [INS] instrumento musical
    [AT] ferramentas de artesão
    [T] ferramenta
    [GS] kit de jogo
    [FD] comida e bebida
    [TG] mercadoria
    [TB] barra comercial
    [MNT] montaria
    [VEH] veículo (terrestre)
    [SHP] veículo (aquático)
    [AIR] veículo (aéreo)
    [SPC] veículo (espacial)
    [TAH] arreios e selas
    [EXP] explosivo
    [GV] variante genérica
    [OTH] outro
    [treasure] tesouro
    [treasureA] tesouro (objeto de arte)
    [treasureC] tesouro (moedas)
    [treasureG] tesouro (gema)
   *[other] { $t }
}
item-wondrous = item maravilhoso
item-weapon = arma
item-armor = armadura
item-rarity = { $r ->
    [common] { $gender ->
        [f] comum
        [mp] comuns
        [fp] comuns
       *[m] comum
    }
    [uncommon] { $gender ->
        [f] incomum
        [mp] incomuns
        [fp] incomuns
       *[m] incomum
    }
    [rare] { $gender ->
        [f] rara
        [mp] raros
        [fp] raras
       *[m] raro
    }
    [very-rare] { $gender ->
        [f] muito rara
        [mp] muito raros
        [fp] muito raras
       *[m] muito raro
    }
    [legendary] { $gender ->
        [f] lendária
        [mp] lendários
        [fp] lendárias
       *[m] lendário
    }
    [artifact] { $gender ->
        [f] artefato
        [mp] artefatos
        [fp] artefatos
       *[m] artefato
    }
   *[other] { $r }
}
# l10n: helper
# grammatical gender of a type (m, f, mp, fp), for the rarity adjective; $t: as in item-type, or wondrous / weapon / armor
item-gender = { $t ->
    [M] f
    [R] f
    [A] f
    [AF] f
    [LA] f
    [MA] f
    [HA] f
    [S] m
    [P] f
    [RG] m
    [RD] m
    [SC] m
    [ST] m
    [WD] f
    [G] m
    [SCF] m
    [INS] m
    [AT] fp
    [T] f
    [GS] m
    [FD] f
    [TG] f
    [TB] f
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
    [any] qualquer
    [sword] qualquer espada
    [axe] qualquer machado
    [bow] qualquer arco
    [martial] qualquer marcial
    [simple] qualquer simples
    [melee] qualquer corpo a corpo
    [ranged] qualquer à distância
    [light] leve
    [medium] média
    [heavy] pesada
    [shield] escudo
    [arcane] arcano
    [druid] druídico
    [holy] sagrado
   *[other] { $d }
}
item-attunement = (requer sintonização)
item-attunement-by = (requer sintonização { $by })
item-attunement-optional = (sintonização opcional)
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

# Portuguese nouns are masculine (m) or feminine (f); the size adjective follows the noun
# and agrees with it in gender and number (Besta Miúda, Bestas Miúdas).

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
                [one] Ínfimo
               *[other] Ínfimos
            }
        [D]
            { $count ->
                [one] Diminuto
               *[other] Diminutos
            }
        [T]
            { $count ->
                [one] Miúdo
               *[other] Miúdos
            }
        [S]
            { $count ->
                [one] Pequeno
               *[other] Pequenos
            }
        [M]
            { $count ->
                [one] Médio
               *[other] Médios
            }
        [L]
            { $count ->
                [one] Grande
               *[other] Grandes
            }
        [H]
            { $count ->
                [one] Enorme
               *[other] Enormes
            }
        [G]
            { $count ->
                [one] Descomunal
               *[other] Descomunais
            }
        [C]
            { $count ->
                [one] Colossal
               *[other] Colossais
            }
        [V]
            { $count ->
                [one] Variável
               *[other] Variáveis
            }
       *[other]
            { $count ->
                [one] Desconhecido
               *[other] Desconhecidos
            }
    }

size-f =
    { $msize ->
        [F]
            { $count ->
                [one] Ínfima
               *[other] Ínfimas
            }
        [D]
            { $count ->
                [one] Diminuta
               *[other] Diminutas
            }
        [T]
            { $count ->
                [one] Miúda
               *[other] Miúdas
            }
        [S]
            { $count ->
                [one] Pequena
               *[other] Pequenas
            }
        [M]
            { $count ->
                [one] Média
               *[other] Médias
            }
        [L]
            { $count ->
                [one] Grande
               *[other] Grandes
            }
        [H]
            { $count ->
                [one] Enorme
               *[other] Enormes
            }
        [G]
            { $count ->
                [one] Descomunal
               *[other] Descomunais
            }
        [C]
            { $count ->
                [one] Colossal
               *[other] Colossais
            }
        [V]
            { $count ->
                [one] Variável
               *[other] Variáveis
            }
       *[other]
            { $count ->
                [one] Desconhecida
               *[other] Desconhecidas
            }
    }

## Type noun, singular/plural via $count

type =
    { $mtype ->
        [aberration]
            { $count ->
                [one] Aberração
               *[other] Aberrações
            }
        [beast]
            { $count ->
                [one] Besta
               *[other] Bestas
            }
        [celestial]
            { $count ->
                [one] Celestial
               *[other] Celestiais
            }
        [construct]
            { $count ->
                [one] Constructo
               *[other] Constructos
            }
        [dragon]
            { $count ->
                [one] Dragão
               *[other] Dragões
            }
        [elemental]
            { $count ->
                [one] Elemental
               *[other] Elementais
            }
        [fey]
            { $count ->
                [one] Feérico
               *[other] Feéricos
            }
        [fiend]
            { $count ->
                [one] Corruptor
               *[other] Corruptores
            }
        [giant]
            { $count ->
                [one] Gigante
               *[other] Gigantes
            }
        [humanoid]
            { $count ->
                [one] Humanoide
               *[other] Humanoides
            }
        [monstrosity]
            { $count ->
                [one] Monstruosidade
               *[other] Monstruosidades
            }
        [ooze]
            { $count ->
                [one] Gosma
               *[other] Gosmas
            }
        [plant]
            { $count ->
                [one] Planta
               *[other] Plantas
            }
        [undead]
            { $count ->
                [one] Morto-vivo
               *[other] Mortos-vivos
            }
       *[other]
            { $count ->
                [one] Criatura
               *[other] Criaturas
            }
    }

swarm-noun =
    { $count ->
        [one] Enxame
       *[other] Enxames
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
# só o tipo ("celestial"), para listas de tipos
type-word = { type }
# $sizes e $types já montados pelo código: "Médio", "celestial, fada ou corruptor"
creature-types = { $types } { $sizes }
# $level: ordinal ("3°"), $creature: o resto da frase
creature-level = { $creature } de { $level } nível

swarm = { swarm-noun } { $gender ->
        [f] { size-f }
       *[m] { size-m }
    } de { $inner }

### Alignment
L = Leal
N = Neutro
NX = Neutro
NY = Neutro
C = Caótico
G = Bom
E = Mau
U = Sem Alinhamento
A = Qualquer Alinhamento

CGNYE = Qualquer Alinhamento Caótico
LGNYE = Qualquer Alinhamento Leal
NXGNYE = Qualquer Alinhamento Neutro
NXCGNYE = Qualquer Alinhamento Não-Leal
LNXGNYE = Qualquer Alinhamento Não-Caótico
LNXCNYE = Qualquer Alinhamento Não-Bom
LNXCG = Qualquer Alinhamento Bom
LNXCGNY = Qualquer Alinhamento Não-Mau
LNXCE = Qualquer Alinhamento Mau

### Speed
stype =
   { $stype ->
      [walk] caminhar
      [burrow] escavar
      [climb] escalar
      [fly] voar
      [swim] nadar
      *[other] desconhecido
   }

### Misc
dc = CD
armor-class = Classe de Armadura
hit-points = Pontos de Vida
speed = Deslocamento

### Ability Score
str = { $t ->
   *[short] FOR
   [long] força
}
dex = { $t ->
   *[short] DES
   [long] destreza
}
con = { $t ->
   *[short] CON
   [long] constituição
}
int = { $t ->
   *[short] INT
   [long] inteligência
}
wis = { $t ->
   *[short] SAB
   [long] sabedoria
}
cha = { $t ->
   *[short] CAR
   [long] carisma
}

### Attacks
ms = Ataque Mágico Corpo a Corpo
rs = Ataque Mágico à Distância
mw = Ataque com Arma Corpo a Corpo
rw = Ataque com Arma à Distância
mwrw = Ataque com Arma Corpo a Corpo ou à Distância
msrs = Ataque Mágico Corpo a Corpo ou à Distância
m = Ataque Corpo a Corpo
r = Ataque à Distância
mr = Ataque Corpo a Corpo ou à Distância
atkr-m = Jogada de Ataque Corpo a Corpo
atkr-r = Jogada de Ataque à Distância
atkr-mr = Jogada de Ataque Corpo a Corpo ou à Distância
act-save = Teste de Resistência de { $ability }:
act-save-fail = Falha:
act-save-fail-nth = { $n ->
    [1] Primeira Falha:
    [2] Segunda Falha:
    [3] Terceira Falha:
   *[other] Falha { $n }:
}
act-save-fail-by = Falha por { $amount } ou mais:
act-save-success = Sucesso:
act-save-success-or-fail = Falha ou Sucesso:
act-trigger = Gatilho:
act-response = Resposta
act-miss = Erro:
act-hit-or-miss = Acerto ou Erro:

recharge = Recarga

### TRAITS
saving-throw = { $t ->
   [sing] Teste de Resistência
   *[plur] Testes de Resistência
}

skill = { $t ->
   *[sing] Perícia
   [plur] Perícias
   [acrobatics] acrobacia
   [animal] adestrar animais
   [arcana] arcanismo
   [athletics] atletismo
   [deception] enganação
   [history] história
   [insight] intuição
   [intimidation] intimidação
   [investigation] investigação
   [medicine] medicina
   [nature] natureza
   [perception] percepção
   [performance] atuação
   [persuasion] persuasão
   [religion] religião
   [sleightofhand] prestidigitação
   [stealth] furtividade
   [survival] sobrevivência
}

tool = { $t ->
   *[sing] Ferramenta
   [plur] Ferramentas
}
skill-one-of = mais uma das seguintes:
# unscaled summons: "1d8 + 3 + the spell's level"
# heading of a scaled summon: "Bestial Spirit (4th-Level Spell)", "Steel Defender (Level 7 Artificer)"
summon-spell-name = magia de {$ordinal} nível
summon-class-name = {$class} de nível {$level}
hit-your-spell-attack = seu modificador de ataque com magia
summon-spell-level = o nível da magia
summon-class-level = seu nível de classe

senses = { $t ->
   *[sing] Sentido
   [plur] Sentidos
   [blindsight] visão às cegas
   [darkvision] visão no escuro
   [tremorsense] sentido sísmico
   [truesight] visão verdadeira
   [passive] Percepção passiva
}

 
languages = { $t ->
   *[sing] Idioma
   [plur] Idiomas
   [X] Qualquer (Escolha)
   [XX] Todos
   [CS] Não Fala Idiomas Conhecidos
   [LF] Idiomas Conhecidos em Vida
   [TP] Telepatia
   [OTH] Outro
   [AB] Abissal
   [AQ] Aquan
   [AU] Auran
   [C] Comum
   [CE] Celestial
   [CSL] Linguagem de Sinais Comum
   [D] Anão
   [DR] Dracônico
   [DS] Fala Profunda
   [DU] Druídico
   [E] Élfico
   [G] Gnômico
   [GI] Gigante
   [GO] Goblin
   [GTH] Gith
   [H] Halfling
   [I] Infernal
   [IG] Ignan
   [O] Orc
   [P] Primordial
   [S] Silvestre
   [T] Terran
   [TC] Gíria de Ladrão
   [U] Subcomum
}

damage-type = { $t ->
   [acid] ácido
   [bludgeoning] concussão
   [cold] frio
   [fire] fogo
   [force] energia
   [lightning] elétrico
   [necrotic] necrótico
   [piercing] perfurante
   [poison] veneno
   [psychic] psíquico
   [radiant] radiante
   [slashing] cortante
   [thunder] trovão
   *[other] outro dano
}

vulnerable = { $t ->
  *[sing] Vulnerabilidade a Dano
   [plur] Vulnerabilidades a Dano
}

resist = { $t ->
  *[sing] Resistência a Dano
   [plur] Resistências a Dano
}

immune = { $t ->
   *[sing] Imunidade a Dano
    [plur] Imunidades a Dano
}

data-condition = { $t ->
   [blinded] cego
   [charmed] enfeitiçado
   [deafened] surdo
   [exhaustion] exaustão
   [frightened] amedrontado
   [grappled] agarrado
   [incapacitated] incapacitado
   [invisible] invisível
   [paralyzed] paralisado
   [petrified] petrificado
   [poisoned] envenenado
   [prone] caído
   [restrained] contido
   [stunned] atordoado
   [unconscious] inconsciente
   [disease] doença
   *[other] outra condição
}

condition-immune = { $t ->
  *[sing] Imunidade a Condição
   [plur] Imunidades a Condições
}

in-lair = ou {$experience} XP em seu covil

# 3 XP 700, ou 1800 quando parte de um conciliábulo
coven = ou {$cr} ({$exp} XP) quando parte de um conciliábulo
# digit grouping in XP values: 10.000
thousands-sep = {"."}
xp = XP
cr = ND
proficiency-bonus = BP

################################################
#### Actions | Reactions | Bonus | Legendary
action = Ações
reaction = Reações
bonus = Ações Bônus
legendary = Ações Lendárias
mythic = Ações Míticas
variant = Variante
summoned-by = Invocado por


### 2024 statblock labels
ac-2024 = CA
initiative-2024 = Iniciativa
hp-2024 = PV
mod-2024 = MOD
save-2024 = TR
saving-throws-2024 = Testes de Resistência
skills-2024 = Perícias
tools-2024 = Ferramentas
vulnerabilities-2024 = Vulnerabilidades
resistances-2024 = Resistências
immunities-2024 = Imunidades
gear-2024 = Equipamento
senses-2024 = Sentidos
languages-2024 = Idiomas
cr-2024 = ND
traits-2024 = Características
none-2024 = Nenhum
# CR line: "CR 21 (XP 33,000, or 41,000 in lair; PB +7)"
in-lair-2024 = ou {$xp} no covil

lair-actions = Ações de Covil
regional-effects = Efeitos Regionais
mythic-encounter = {$name} como Encontro Mítico

# "artigo + nome curto" no início da frase. $gender: m / f
short-name-the = { $named ->
    [yes] { $shortName }
   *[no] { $gender ->
        [f] A { $shortName }
       *[m] O { $shortName }
    }
}
# 2014 Monster Manual wording. $shortName: the short name without article ("mummy lord"),
# $shortNameCap: the same, capitalized; $named: yes for named creatures (no article)
legendary-header-2014 = {$theName} pode realizar {$amount} { $amount ->
    [one] ação lendária
   *[other] ações lendárias
}, escolhendo entre as opções abaixo. Apenas uma ação lendária pode ser usada por vez, e somente ao final do turno de outra criatura. {$theName} recupera as ações lendárias gastas no início do seu turno.

legendary-header-lair-2014 = {$theName} pode realizar {$amount} { $amount ->
    [one] ação lendária
   *[other] ações lendárias
} (ou {$lairAmount} quando estiver {$lairCondition}), escolhendo entre as opções abaixo. Apenas uma ação lendária pode ser usada por vez, e somente ao final do turno de outra criatura. {$theName} recupera as ações lendárias gastas no início do seu turno.

lair-condition = em seu covil

# 2024 wording. $theName: "The mummy lord" (sentence start), $theNameMid: "the mummy lord"; $named: yes for named creatures
legendary-header-2024 = Usos de Ação Lendária: {$amount}. Imediatamente após o turno de outra criatura, {$theNameMid} pode gastar um uso para realizar uma das ações a seguir. {$theName} recupera todos os usos gastos no início de cada um de seus turnos.

legendary-header-lair-2024 = Usos de Ação Lendária: {$amount} ({$lairAmount} no Covil). Imediatamente após o turno de outra criatura, {$theNameMid} pode gastar um uso para realizar uma das ações a seguir. {$theName} recupera todos os usos gastos no início de cada um de seus turnos.

attack = Ataque
to-hit = para acertar
hit = Acerto
or = ou
# joins the last item of a list: "a e b", "a, b e c"
# une o último item de uma lista: "a ou b", "a, b ou c"
list-or = {" "}ou{" "}

list-and = {" "}e{" "}
when = quando

## Innate
innate-spellcasting = Conjuração Inata
at-will = À vontade
day-each = por dia cada
day = por dia

## Spellcasting
spellcasting = Conjuração
cantrips = Truques (à vontade)

slot = { $t ->
  *[sing] espaço
   [plur] espaços
}

level = { $n ->
   *[other] { $n }° nível
}
ordinal = {$n}°
# espaços como os do bruxo; $lower, $upper: ordinais ("1°", "5°")
spell-level-range = {$lower}–{$upper} nível ({$slots} { $slots ->
    [one] espaço
   *[other] espaços
} de {$upper} nível)

spell-type = { $t ->
   [constant] constante
   [will] À vontade
   [ritual] Ritual
   *[other] Erro de tradução no tipo de magia
}

# $t: frequency key from the data, $n: how many uses (a number)
spell-frequency = { $t ->
   [rest] { $n }/descanso
   [restLong] { $n }/descanso longo
   [daily] { $n }/dia
   [weekly] { $n }/semana
   [monthly] { $n }/mês
   [yearly] { $n }/ano
   [charges] { $n ->
      [one] { $n } carga
      *[other] { $n } cargas
   }
   [legendary] { $n ->
      [one] { $n } ação lendária
      *[other] { $n } ações lendárias
   }
   *[other] Erro de tradução na frequência da magia
}

# "1e", "2e", ...: the same frequency, applied to each listed spell ("1/day each")
spell-frequency-each = { spell-frequency } { each }

each = cada

## Bonus Action
bonus-actions = Ações Bônus

## Legendary Action
legendary-actions = Ações Lendárias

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

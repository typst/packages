// Many thanks to Boondoc: https://codeberg.org/boondoc/5e-spellbooks/src/commit/d58945c95405a05c12341e71897b5e55edd6733f/includes/render.typst#L41

#import "../../../external.typ": get, transl
#import "../../../utils/utils.typ"
#import "../../../utils/utils.typ": to-string
#import "../utils.typ": capitalize, tl, tls

#let regex-5e = (
  // any tag: {@name text|source|display}; specific rules below take precedence
  any: regex("\{@(\w+)\s*([^}]*)\}"),
  dc: regex("\{@dc\s+(\d+)\}"),
  hit: regex("\{@hit\s+([+-]?\d+)\}"),
  h: regex("\{@h\}"),
  hit-spell: regex("\{@hitYourSpellAttack(?:\s+([^}]*))?\}"),
  // {@atk mw}, {@atk ms,rs}, {@atkr m} (2024: attack roll); codes: m(elee), r(anged), w(eapon), s(pell)
  atk: regex("\{@(atkr?) ([^}]+)\}"),
  // 2024 actions: {@actSave dex}, {@actSaveFail}, {@actSaveFail 1}, {@actSaveFailBy 5}, ...
  act: regex("\{@(actSave|actSaveFail|actSaveFailBy|actSaveSuccess|actSaveSuccessOrFail|actTrigger|actResponse|m|hom)(?:\s+([^}]*))?\}"),
  dice: regex("\{@dice\s+([^}]+)\}"),
  dmg: regex("\{@damage\s+([^}]+)\}"),
  recharge: regex("\{@recharge(?: \d+)?\}"), //{@recharge <n>}
  quickref: regex("\{@quickref [^}]+}"), //{@quickref <name>||<n>}
  chance: regex("\{@chance\s+([^}]+)\}"), //{@chance <percent>|<display>|<roll text>}
  bold: regex("\{@(?:b|bold)\s+([^}]+)\}"),
  italic: regex("\{@(?:i|italic)\s+([^}]+)\}"),
  // Fluent wraps every interpolated value in invisible bidi isolation marks
  bidi: regex("[\u{2068}\u{2069}]"),
)

/// Tags of the form {@tag name|source|display}: the display part, when
/// given, replaces the name. Other tags ({@filter text|page|..},
/// {@book text|source|..}, {@note text}, ...) show their first part.
#let reference-tags = ("spell", "creature", "item", "condition", "status", "disease", "sense", "skill", "action", "hazard", "feat", "race", "background", "class", "deity", "object", "trap", "vehicle", "optfeature", "reward", "psionic", "language", "card", "deck", "itemProperty", "itemMastery", "variantrule", "table", "cult", "boon", "facility", "legroup", "recipe", "charoption")

/// Display text of a tag body "text|source|display": the display part when
/// given, else the text.
#let display(inner) = {
  let parts = inner.split("|")
  if parts.len() >= 3 and parts.at(2).trim() != "" { parts.at(2) } else { parts.at(0) }
}

/// A signed bonus: "+4", "−1", "+0".
#let signed(n) = if n >= 0 { "+" + str(n) } else { str(n) }

/// Unwraps tags that contain other tags ("{@note The {@creature Priest} is an
/// example.}"), from the outside in, so the rules below only meet simple tags.
/// Formatting tags keep their content (without the formatting); others keep
/// their text (first part).
#let flatten-nested-tags(s) = {
  // an outer tag whose content holds at least one complete inner tag
  let nested = regex("\{@(\w+) ((?:[^{}]|\{@[^{}]*\})*?\{@[^{}]*\}(?:[^{}]|\{@[^{}]*\})*)\}")
  let out = s
  let guard = 0
  while out.contains(nested) and guard < 10 {
    out = out.replace(nested, m => {
      let (tag, inner) = m.captures
      // formatting tags (b, i, note, ...) keep their content: the inner tags
      // are rendered, the outer formatting is dropped
      if tag in ("b", "bold", "i", "italic", "note", "u", "underline", "s", "strike", "sup", "sub", "small", "code") { inner } else { inner.split("|").first() }
    })
    guard += 1
  }
  out
}

/// Every string of a monster dictionary, with `flatten-nested-tags`.
#let flatten-tags-in(value) = {
  if type(value) == str { return if value.contains("{@") { flatten-nested-tags(value) } else { value } }
  if type(value) == array { return value.map(flatten-tags-in) }
  if type(value) == dictionary {
    let out = (:)
    for (k, v) in value { out.insert(k, flatten-tags-in(v)) }
    return out
  }
  value
}

#let process-5etool-tags(body) = {
  // fallback for every tag without a dedicated rule: its display text
  show regex-5e.any: it => {
    let (tag, inner) = it.text.match(regex-5e.any).captures
    if tag in reference-tags { display(inner) } else { inner.split("|").at(0) }
  }

  show regex-5e.bidi: none

  show regex-5e.dc: body => {
    let (text,) = body.text.match(regex-5e.dc).captures
    [#tl("dc") #text]
  }

  show regex-5e.hit: body => {
    let (n,) = body.text.match(regex-5e.hit).captures
    signed(int(n))
  }

  // summons: "{@hitYourSpellAttack}" -> "your spell attack modifier"
  show regex-5e.hit-spell: body => {
    let (shown,) = body.text.match(regex-5e.hit-spell).captures
    if shown != none and shown.trim() != "" { shown } else { tl("hit-your-spell-attack") }
  }

  show regex-5e.h: body => {
    [#emph[#tl("hit"):] ]
  }

  // like Renderer.attackTagToFull: a message per code ("mw" -> "Melee Weapon
  // Attack"), "Roll" for {@atkr}; unknown codes in English, built as 5etools does
  show regex-5e.atk: body => context {
    let (tag, codes) = body.text.match(regex-5e.atk).captures
    let key = codes.replace(" ", "").split(",").join()
    let roll = tag == "atkr"
    let msg = if roll { "atkr-" + key } else { key }
    let known = ("mw", "rw", "mwrw", "ms", "rs", "msrs", "m", "r", "mr", "atkr-m", "atkr-r", "atkr-mr")
    let label = if msg in known { tls(msg) } else {
      let part(c) = (if c.contains("m") { "Melee " } else if c.contains("r") { "Ranged " } else { "" }) + (if c.contains("w") { "Weapon " } else if c.contains("s") { "Spell " } else { "" })
      codes.split(",").map(part).join("or ") + "Attack" + if roll { " Roll" } else { "" }
    }
    emph[#label:]
  }

  show regex-5e.act: body => context {
    let (tag, arg) = body.text.match(regex-5e.act).captures
    let arg = if arg == none { "" } else { arg.split("|").first().trim() }
    let label = if tag == "actSave" {
      tls("act-save", ability: to-string(capitalize(tls(lower(arg), t: "long"))))
    } else if tag == "actSaveFail" and arg != "" {
      tls("act-save-fail-nth", n: int(arg))
    } else if tag == "actSaveFailBy" {
      tls("act-save-fail-by", amount: arg)
    } else if tag == "actResponse" {
      tls("act-response") + if arg.contains("d") { "—" } else { ":" }
    } else {
      tls(("actSaveFail": "act-save-fail", "actSaveSuccess": "act-save-success", "actSaveSuccessOrFail": "act-save-success-or-fail", "actTrigger": "act-trigger", "m": "act-miss", "hom": "act-hit-or-miss").at(tag))
    }
    if tag == "actResponse" { emph(label) } else [#emph(label) ]
  }

  // {@dice} and {@damage} show the expression as written (or their display
  // text, after "|"), like 5etools: the data writes the average itself where
  // the statblock needs one ("7 ({@damage 2d6}) fire damage", "for {@dice 1d4}
  // hours"). Unscaled summons read "the spell's level" / "your class level".
  let dice-text(inner) = {
    let parts = inner.split("|")
    let shown = if parts.len() >= 2 and parts.at(1).trim() != "" { parts.at(1) } else { parts.at(0) }
    shown
      .trim()
      .replace("summonSpellLevel", tls("summon-spell-level", mode: str))
      .replace("summonClassLevel", tls("summon-class-level", mode: str))
  }
  show regex-5e.dice: body => context dice-text(body.text.match(regex-5e.dice).captures.first())
  show regex-5e.dmg: body => context dice-text(body.text.match(regex-5e.dmg).captures.first())

  show regex-5e.recharge: body => {
    let n = body.text.trim("{@recharge").trim("}").trim()
    if n != "" and n != "6" {
      [(#tl("recharge") #n–6)]
    } else {
      [(#tl("recharge") 6)]
    }
  }

  show regex-5e.quickref: body => {
    [#body.text.trim("{@quickref ").trim("}").split("||").at(0).split("|").at(0)]
  }

  show regex-5e.chance: body => {
    let (inner,) = body.text.match(regex-5e.chance).captures
    let parts = inner.split("|")
    if parts.len() >= 2 and parts.at(1).trim() != "" { parts.at(1) } else { parts.at(0) + "%" }
  }

  show regex-5e.bold: body => strong(display(body.text.match(regex-5e.bold).captures.first()))
  show regex-5e.italic: body => emph(display(body.text.match(regex-5e.italic).captures.first()))

  body
}

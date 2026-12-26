// All fixed words of the document. `words` in `rider` overrides single entries.
#let dictionary = (
  en: (
    kind: "Technical rider",
    version: "Version",
    page: "Page",
    of: "of",
    audience: "Audience",
    channel: "Ch",
    channel-key: "Channel, see input list",
    circuit-key: "Circuit, see power plan",
    source: "Source",
    pickup: "Mic or DI",
    stand: "Stand",
    notes: "Notes",
    device: "Device",
    quantity: "Qty",
    each: "W each",
    total: "W total",
    circuit: "Circuit",
    load: "Load",
    fine: "fine",
    tight: "too full, spread the load",
    over: "overloaded",
    sum: "Total",
  ),
  de: (
    kind: "Technical Rider",
    version: "Version",
    page: "Seite",
    of: "von",
    audience: "Publikum",
    channel: "Kanal",
    channel-key: "Kanal, siehe Kanalliste",
    circuit-key: "Stromkreis, siehe Stromplan",
    source: "Quelle",
    pickup: "Mikrofon oder DI",
    stand: "Stativ",
    notes: "Hinweise",
    device: "Gerät",
    quantity: "Anzahl",
    each: "W je Gerät",
    total: "W gesamt",
    circuit: "Stromkreis",
    load: "Auslastung",
    fine: "passt",
    tight: "zu voll, umverteilen",
    over: "überlastet",
    sum: "Summe",
  ),
)

#let settings = state("soundcheck-rider", (
  words: dictionary.en,
  accent: rgb("#0A7A45"),
  mono: "DejaVu Sans Mono",
  lang: "en",
))

// 1234.5 -> "1,234.5" in English and "1.234,5" in German
#let number(value, digits: 0, lang: "en") = {
  let (group, point) = if lang == "de" { (".", ",") } else { (",", ".") }
  let rounded = calc.round(float(value), digits: digits)
  let whole = str(calc.trunc(rounded))
  let out = ""
  for (i, c) in whole.clusters().enumerate() {
    if i > 0 and calc.rem(whole.len() - i, 3) == 0 { out += group }
    out += c
  }
  if digits > 0 {
    let rest = str(int(calc.round(calc.fract(rounded) * calc.pow(10, digits))))
    out += point + "0" * (digits - rest.len()) + rest
  }
  out
}

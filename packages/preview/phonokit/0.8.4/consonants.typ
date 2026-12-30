#import "@preview/cetz:0.5.3": canvas, draw
#import "ipa.typ": as-typed, ipa-to-unicode, tone-letters, unknown-commands
#import "_config.typ": phonokit-font
#import "ui-lang.typ": resolve-ui-lang, ui-lang-error, ui-consonant-labels

// Consonant data with place, manner, and voicing
// place: 0=bilabial, 1=labiodental, 2=dental, 3=alveolar, 4=postalveolar
//        5=retroflex, 6=palatal, 7=velar, 8=uvular, 9=pharyngeal, 10=glottal
// manner: 0=plosive, 1=nasal, 2=trill, 3=tap/flap, 4=fricative,
//         5=lateral fricative, 6=approximant, 7=lateral approximant
#let consonant-data = (
  // Plosives (row 0)
  "p": (place: 0, manner: 0, voicing: false),
  "b": (place: 0, manner: 0, voicing: true),
  "t": (place: 3, manner: 0, voicing: false),
  "d": (place: 3, manner: 0, voicing: true),
  "ʈ": (place: 5, manner: 0, voicing: false),
  "ɖ": (place: 5, manner: 0, voicing: true),
  "c": (place: 6, manner: 0, voicing: false),
  "ɟ": (place: 6, manner: 0, voicing: true),
  "k": (place: 7, manner: 0, voicing: false),
  "ɡ": (place: 7, manner: 0, voicing: true),
  "g": (place: 7, manner: 0, voicing: true),
  "q": (place: 8, manner: 0, voicing: false),
  "ɢ": (place: 8, manner: 0, voicing: true),
  "ʔ": (place: 10, manner: 0, voicing: false),
  // Nasals (row 1)
  "m": (place: 0, manner: 1, voicing: true),
  "ɱ": (place: 1, manner: 1, voicing: true),
  "n": (place: 3, manner: 1, voicing: true),
  "ɳ": (place: 5, manner: 1, voicing: true),
  "ɲ": (place: 6, manner: 1, voicing: true),
  "ŋ": (place: 7, manner: 1, voicing: true),
  "ɴ": (place: 8, manner: 1, voicing: true),
  // Trills (row 2)
  "ʙ": (place: 0, manner: 2, voicing: true),
  "r": (place: 3, manner: 2, voicing: true),
  "ʀ": (place: 8, manner: 2, voicing: true),
  // Tap or Flap (row 3)
  "ⱱ": (place: 1, manner: 3, voicing: true),
  "ɾ": (place: 3, manner: 3, voicing: true),
  "ɽ": (place: 5, manner: 3, voicing: true),
  // Fricatives (row 4)
  "ɸ": (place: 0, manner: 4, voicing: false),
  "β": (place: 0, manner: 4, voicing: true),
  "f": (place: 1, manner: 4, voicing: false),
  "v": (place: 1, manner: 4, voicing: true),
  "θ": (place: 2, manner: 4, voicing: false),
  "ð": (place: 2, manner: 4, voicing: true),
  "s": (place: 3, manner: 4, voicing: false),
  "z": (place: 3, manner: 4, voicing: true),
  "ʃ": (place: 4, manner: 4, voicing: false),
  "ʒ": (place: 4, manner: 4, voicing: true),
  // Alveolo-palatal (IPA "other symbols"): own column, shown only when used
  "ɕ": (place: 11, manner: 4, voicing: false),
  "ʑ": (place: 11, manner: 4, voicing: true),
  "ʂ": (place: 5, manner: 4, voicing: false),
  "ʐ": (place: 5, manner: 4, voicing: true),
  "ç": (place: 6, manner: 4, voicing: false),
  "ʝ": (place: 6, manner: 4, voicing: true),
  "x": (place: 7, manner: 4, voicing: false),
  "ɣ": (place: 7, manner: 4, voicing: true),
  "χ": (place: 8, manner: 4, voicing: false),
  "ʁ": (place: 8, manner: 4, voicing: true),
  "ħ": (place: 9, manner: 4, voicing: false),
  "ʕ": (place: 9, manner: 4, voicing: true),
  "h": (place: 10, manner: 4, voicing: false),
  "ɦ": (place: 10, manner: 4, voicing: true),
  // Lateral fricatives (row 5)
  "ɬ": (place: 3, manner: 5, voicing: false),
  "ɮ": (place: 3, manner: 5, voicing: true),
  // Approximants (row 6)
  // Double articulations: shown under both places, in the lowest free storey
  "w": (place: 0, place2: 7, manner: 6, voicing: true),
  "ɥ": (place: 0, place2: 6, manner: 6, voicing: true),
  "ʍ": (place: 0, place2: 7, manner: 4, voicing: false), // IPA: voiceless labial-velar fricative
  "ʋ": (place: 1, manner: 6, voicing: true),
  "ɹ": (place: 3, manner: 6, voicing: true),
  "ɻ": (place: 5, manner: 6, voicing: true),
  "j": (place: 6, manner: 6, voicing: true),
  "ɰ": (place: 7, manner: 6, voicing: true),
  // Lateral approximants (row 7)
  "l": (place: 3, manner: 7, voicing: true),
  "ɭ": (place: 5, manner: 7, voicing: true),
  "ʎ": (place: 6, manner: 7, voicing: true),
  "ʟ": (place: 7, manner: 7, voicing: true),
)

// Aspirated plosive data (shown in separate row when aspirated: true)
#let aspirated-plosive-data = (
  // Aspirated plosives (voiceless only - aspiration is contrastive with plain voiceless)
  "pʰ": (place: 0, voicing: false),
  "tʰ": (place: 3, voicing: false),
  "ʈʰ": (place: 5, voicing: false),
  "cʰ": (place: 6, voicing: false),
  "kʰ": (place: 7, voicing: false),
  "qʰ": (place: 8, voicing: false),
)

// Affricate data (shown in separate row when affricates: true)
// These appear after fricatives in the chart
// Note: Displayed without tie bars since the row label makes it clear they're affricates
#let affricate-data = (
  // Labiodental affricates
  "pf": (place: 1, voicing: false),
  "bv": (place: 1, voicing: true),
  // Alveolar affricates
  "ts": (place: 3, voicing: false),
  "dz": (place: 3, voicing: true),
  // Postalveolar affricates
  "tʃ": (place: 4, voicing: false),
  "dʒ": (place: 4, voicing: true),
  // Retroflex affricates
  "ʈʂ": (place: 5, voicing: false),
  "ɖʐ": (place: 5, voicing: true),
  // Alveolo-palatal affricates
  "tɕ": (place: 11, voicing: false),
  "dʑ": (place: 11, voicing: true),
)

// Aspirated affricate data (shown when both affricates: true AND aspirated: true)
#let aspirated-affricate-data = (
  // Aspirated affricates (voiceless only)
  "tsʰ": (place: 3, voicing: false),
  "tʃʰ": (place: 4, voicing: false),
  "ʈʂʰ": (place: 5, voicing: false),
  "tɕʰ": (place: 11, voicing: false), // Alveolo-palatal
)

// Column labels (places of articulation)
#let places = (
  "Bilabial",
  "Labiodental",
  "Dental",
  "Alveolar",
  "Postalveolar",
  "Retroflex",
  "Palatal",
  "Velar",
  "Uvular",
  "Pharyngeal",
  "Glottal",
  "Alveolo-palatal", // index 11, but drawn after Retroflex (see col-order)
)

#let places-short = (
  "Bilab",
  "Labdent",
  "Dent",
  "Alv",
  "Postalv",
  "Retro",
  "Pal",
  "Vel",
  "Uvu",
  "Phar",
  "Glot",
  "Alvpal",
)

// Row labels (manners of articulation)
#let manners = (
  "Plosive",
  "Nasal",
  "Trill",
  "Tap or Flap",
  "Fricative",
  "Lateral fricative",
  "Approximant",
  "Lateral approximant",
)

#let manners-short = (
  "Plos",
  "Nas",
  "Trill",
  "Tap/Flap",
  "Fric",
  "Lat fric",
  "Approx",
  "Lat approx",
)

// Language consonant inventories
#let language-consonants = (
  "all": "pbtdʈɖcɟkɡqɢʔmɱnɳɲŋɴʙrʀⱱɾɽɸβfvθðszʃʒʂʐɕʑçʝxɣχʁħʕhɦɬɮʋɹɻjɰwɥʍlɭʎʟ",
  "english": "pbmnŋtdkɡfvθðszʃʒhlɹwj",
  "spanish": "pbmnɲtdkɡfθsxlrɾj",
  "french": "pbmnɲtdkɡfrvszʃʒljwɥ",
  "german": "pbmntdkɡfvszʃʒçxhʁlj",
  "italian": "pbmnɲtdkɡfvszʃʎlrj",
  "japanese": "pbmnɲtdkɡçɸsʃzʒhɾj",
  "portuguese": "pbmnɲtdkɡfvszʃʒʎlrɾjw",
  "russian": "pbmntdkɡfvszʃʒxlrj",
  "arabic": "btdkqʔmnfwðszʃxɣħʕhlrj",
)

// Language affricate inventories (used when affricates: true)
// Note: No tie bars needed - the "Affricate" row label makes it clear
#let language-affricates = (
  "all": "pfbvtsdztʃdʒʈʂɖʐtɕdʑ",
  "english": "tʃdʒ",
  "spanish": "tʃ",
  "french": "", // No native affricates
  "german": "pfts",
  "italian": "tsdztʃdʒ",
  "japanese": "", // Do not include allophones
  "portuguese": "", // [tʃ dʒ] are allophones of /t d/ before [i]
  "russian": "tstʃ",
  "arabic": "", // No native affricates
)

// Language aspirated plosive inventories (used when aspirated: true)
#let language-aspirated-plosives = (
  "all": "pʰtʰʈʰcʰkʰqʰ",
  "english": "", // English aspiration is allophonic, not phonemic
  "spanish": "",
  "french": "",
  "german": "",
  "italian": "",
  "japanese": "",
  "portuguese": "",
  "russian": "",
  "arabic": "",
)

// Language aspirated affricate inventories (used when both affricates: true AND aspirated: true)
#let language-aspirated-affricates = (
  "all": "tsʰtʃʰʈʂʰtɕʰ",
  "english": "",
  "spanish": "",
  "french": "",
  "german": "",
  "italian": "",
  "japanese": "",
  "portuguese": "",
  "russian": "",
  "arabic": "",
)

// Helper function to extract braced content {phoneme} from input
// Braced content can be affricates, aspirated consonants, etc.
#let extract-braced-content(input) = {
  let braced-items = ()
  let cleaned = ""
  let in-braces = false
  let current-item = ""
  let rejected = ()

  for char in input.clusters() {
    if char == "{" {
      if in-braces { rejected.push("{") }
      in-braces = true
      current-item = ""
    } else if char == "}" {
      if in-braces and current-item != "" {
        braced-items.push(current-item)
      } else {
        rejected.push("}")
      }
      in-braces = false
      current-item = ""
    } else if in-braces {
      current-item += char
    } else {
      cleaned += char
    }
  }
  if in-braces { rejected.push("{" + current-item) }

  (braced-items: braced-items, cleaned: cleaned, rejected: rejected)
}

#let retroflex-affricate-aliases = ("tʂ": "ʈʂ", "dʐ": "ɖʐ", "tʂʰ": "ʈʂʰ")

// Helper function to categorize braced items into affricates, aspirated plosives, and aspirated affricates
#let categorize-braced-items(braced-items) = {
  let affricates = ()
  let aspirated-plosives = ()
  let aspirated-affricates = ()
  let rejected = ()

  for item in braced-items {
    // Convert IPA notation to Unicode (spaces are required for diacritics like \h)
    let converted = ipa-to-unicode(item)
    // Retroflex affricates are often written with a plain stop (e.g., Mandarin /tʂ/)
    converted = retroflex-affricate-aliases.at(converted, default: converted)

    // Check which category this belongs to
    if converted in aspirated-affricate-data {
      aspirated-affricates.push(converted)
    } else if converted in aspirated-plosive-data {
      aspirated-plosives.push(converted)
    } else if converted in affricate-data {
      affricates.push(converted)
    } else {
      rejected.push("{" + item + "}")
    }
  }

  (
    affricates: affricates,
    aspirated-plosives: aspirated-plosives,
    aspirated-affricates: aspirated-affricates,
    rejected: rejected,
  )
}

// Main consonants function
#let consonants(
  ..args, // Optional positional consonant-string (read below) — allows `lang`-only calls
  lang: none,
  ui-lang: "en",
  affricates: false,
  aspirated: false,
  abbreviate: false,
  simplify: false,
  delete-cols: (),
  delete-rows: (),
  cell-width: 1.8,
  cell-height: 0.9,
  label-width: 3.5,
  label-height: 1.2,
  scale: 0.7,
  phoneme-colors: (:),
) = {
  // Read the optional positional argument: consonant symbols (tipa-style IPA,
  // optionally with braced affricates/aspirated items) or a built-in language
  // name. Optional (via the `..args` sink) so that `lang`-only calls like
  // `consonants(lang: "spanish")` work — a parameter with a default value would
  // be named-only in Typst and could not be passed positionally.
  assert(args.pos().len() <= 1,
    message: "consonants: expected at most one positional argument (the consonant string)")
  assert(args.named().len() == 0,
    message: "consonants: unexpected named argument(s): " + args.named().keys().join(", "))
  let consonant-string = args.pos().at(0, default: none)
  // An unfinished inventory should stay quiet while the user is typing.
  if lang == none and (consonant-string == none or consonant-string.trim() == "") {
    return none
  }

  // Columns are drawn in this order; the alveolo-palatal column (index 11) sits after Retroflex.
  // `delete-cols` positions follow the drawn order, so map them to internal place indices.
  let col-order = (0, 1, 2, 3, 4, 5, 11, 6, 7, 8, 9, 10)
  // An index outside the chart used to be ignored silently.
  for i in delete-cols {
    if type(i) != int or i < 0 or i >= col-order.len() {
      panic(
        "consonants(): delete-cols: " + repr(i) + " is not a column. Columns are 0 to "
          + str(col-order.len() - 1) + " in drawn order (0 = bilabial ... 11 = glottal).",
      )
    }
  }
  for i in delete-rows {
    if type(i) != int or i < 0 or i >= manners.len() {
      panic(
        "consonants(): delete-rows: " + repr(i) + " is not a row. Rows are 0 to "
          + str(manners.len() - 1) + " (0 = plosive ... 7 = lateral approximant).",
      )
    }
  }
  let delete-cols = delete-cols.map(i => col-order.at(i))

  // Determine which consonants to plot
  let consonants-to-plot = ""
  let custom-affricates-string = ""
  let custom-aspirated-plosives-string = ""
  let custom-aspirated-affricates-string = ""
  let error-msg = none
  let inventory-error = [
    *Error:* Available presets: #(language-consonants.keys().map(raw).join(", ")).
    Use a listed preset or provide only consonant symbols.
  ]
  let ui-locale = resolve-ui-lang(ui-lang)

  if ui-locale == none {
    return ui-lang-error(ui-lang)
  }
  let labels = ui-consonant-labels(ui-locale)

  // Check if consonant-string is actually a language name
  if consonant-string != none and consonant-string in language-consonants {
    consonants-to-plot = language-consonants.at(consonant-string)
  } else if lang != none {
    if lang in language-consonants {
      consonants-to-plot = language-consonants.at(lang)
    } else {
      return [
        *Error:* Unknown language #raw(as-typed(lang)). \
        Available presets: #(language-consonants.keys().map(raw).join(", ")).
        Use a listed preset or provide only consonant symbols.
      ]
    }
  } else if consonant-string != none and consonant-string != "" {
    // Use as manual consonant specification
    let unknown = unknown-commands(consonant-string)
    if unknown.len() > 0 {
      return [
        *Error:* Unknown command(s): #unknown.map(c => raw(as-typed(c))).join(", "). \
        Available presets: #(language-consonants.keys().map(raw).join(", ")).
        Use a listed preset or provide only consonant symbols.
      ]
    }
    // Extract braced content first (affricates, aspirated consonants, etc.).
    // Tone commands go before that, so their braces are not read as items
    let extracted = extract-braced-content(tone-letters(consonant-string).replace(regex("\\s+"), " "))

    // Convert IPA notation to Unicode for consonants (excluding braced items)
    consonants-to-plot = ipa-to-unicode(extracted.cleaned)

    // Categorize braced items into their respective types
    let categorized = categorize-braced-items(extracted.braced-items)
    let rejected = (extracted.rejected + categorized.rejected
      + consonants-to-plot.clusters().filter(c => c not in consonant-data)
    )
    if rejected.dedup().len() > 0 {
      return [
        *Error:* Unknown symbol(s): #rejected.dedup().map(r => raw(as-typed(r))).join(", "). \
        Available presets: #(language-consonants.keys().map(raw).join(", ")).
        Use a listed preset or provide only consonant symbols.
      ]
    }
    if consonants-to-plot == "" and extracted.braced-items.len() == 0 {
      return inventory-error
    }
    // Note: .join("") returns none for empty arrays in Typst, so we check length first
    if categorized.affricates.len() > 0 {
      custom-affricates-string = categorized.affricates.join("")
    }
    if categorized.aspirated-plosives.len() > 0 {
      custom-aspirated-plosives-string = categorized.aspirated-plosives.join("")
    }
    if categorized.aspirated-affricates.len() > 0 {
      custom-aspirated-affricates-string = categorized.aspirated-affricates.join("")
    }
  } else {
    error-msg = inventory-error
  }

  // If there's an error, display it and return
  if error-msg != none {
    return error-msg
  }

  // Determine which affricates to plot (if affricates: true)
  let affricates-to-plot = ""
  if affricates {
    // Check if we used a language name
    if consonant-string != none and consonant-string in language-affricates {
      affricates-to-plot = language-affricates.at(consonant-string)
    } else if lang != none and lang in language-affricates {
      affricates-to-plot = language-affricates.at(lang)
    } else {
      // For custom input, use only the extracted affricates from braces
      affricates-to-plot = custom-affricates-string
    }
  }

  // Determine which aspirated consonants to plot (if aspirated: true)
  let aspirated-plosives-to-plot = ""
  let aspirated-affricates-to-plot = ""
  if aspirated {
    // Aspirated plosives
    if consonant-string != none and consonant-string in language-aspirated-plosives {
      aspirated-plosives-to-plot = language-aspirated-plosives.at(consonant-string)
    } else if lang != none and lang in language-aspirated-plosives {
      aspirated-plosives-to-plot = language-aspirated-plosives.at(lang)
    } else {
      // For custom input, use aspirated plosives extracted from braces
      aspirated-plosives-to-plot = custom-aspirated-plosives-string
    }

    // Aspirated affricates (only if affricates is also true)
    if affricates {
      if consonant-string != none and consonant-string in language-aspirated-affricates {
        aspirated-affricates-to-plot = language-aspirated-affricates.at(consonant-string)
      } else if lang != none and lang in language-aspirated-affricates {
        aspirated-affricates-to-plot = language-aspirated-affricates.at(lang)
      } else {
        // For custom input, use aspirated affricates extracted from braces
        aspirated-affricates-to-plot = custom-aspirated-affricates-string
      }
    }
  }

  // No affricates to plot (e.g., Portuguese, French): don't add an empty row
  let affricates = (
    affricates and (affricates-to-plot.replace("͡", "") != "" or aspirated-affricates-to-plot != "")
  )

  // If simplify is true, auto-delete empty columns and rows
  if simplify {
    // Collect all used places and manners from the data to plot
    let used-places = ()
    let used-manners = ()

    // Scan main consonants
    for consonant in consonants-to-plot.clusters() {
      if consonant in consonant-data {
        let info = consonant-data.at(consonant)
        if info.place not in used-places { used-places.push(info.place) }
        if "place2" in info and info.place2 not in used-places { used-places.push(info.place2) }
        if info.manner not in used-manners { used-manners.push(info.manner) }
      }
    }

    // Scan aspirated plosives
    if aspirated {
      for asp-plosive in aspirated-plosive-data.keys() {
        if aspirated-plosives-to-plot.contains(asp-plosive) {
          let info = aspirated-plosive-data.at(asp-plosive)
          if info.place not in used-places { used-places.push(info.place) }
          // Aspirated plosives have their own inserted row, no base manner to add
        }
      }
    }

    // Scan affricates
    if affricates {
      let affricates-cleaned = affricates-to-plot.replace("͡", "")
      for affricate in affricate-data.keys() {
        if affricates-cleaned.contains(affricate) {
          let info = affricate-data.at(affricate)
          if info.place not in used-places { used-places.push(info.place) }
          // Affricates have their own inserted row, no base manner to add
        }
      }
    }

    // Scan aspirated affricates
    if aspirated and affricates {
      for asp-affricate in aspirated-affricate-data.keys() {
        if aspirated-affricates-to-plot.contains(asp-affricate) {
          let info = aspirated-affricate-data.at(asp-affricate)
          if info.place not in used-places { used-places.push(info.place) }
        }
      }
    }

    // Merge: add unused places/manners to delete lists
    for i in range(places.len()) {
      if i not in used-places and i not in delete-cols {
        delete-cols.push(i)
      }
    }
    for i in range(manners.len()) {
      if i not in used-manners and i not in delete-rows {
        delete-rows.push(i)
      }
    }
  }

  // Storeys: double articulations (IPA "other symbols") go in the lowest
  // storey of their row where their voicing slot is free at both places
  let is-double(i) = "place2" in i
  let places-of(i) = if "place2" in i { (i.place, i.place2) } else { (i.place,) }
  let slot(place, manner, storey, voicing) = str(place) + "-" + str(manner) + "-" + str(storey) + "-" + repr(voicing)
  let occupied = ()
  for c in consonants-to-plot.clusters() {
    if c in consonant-data and not is-double(consonant-data.at(c)) {
      let i = consonant-data.at(c)
      occupied.push(slot(i.place, i.manner, 0, i.voicing))
    }
  }
  let storey-of = (:)
  let storey-count = (:)
  for (c, i) in consonant-data {
    if is-double(i) and consonants-to-plot.contains(c) {
      let st = 0
      while places-of(i).any(pl => slot(pl, i.manner, st, i.voicing) in occupied) { st += 1 }
      for pl in places-of(i) { occupied.push(slot(pl, i.manner, st, i.voicing)) }
      storey-of.insert(c, st)
      storey-count.insert(str(i.manner), calc.max(storey-count.at(str(i.manner), default: 1), st + 1))
    }
  }

  // Select label sets based on abbreviation setting
  let place-labels = if abbreviate { labels.places_short } else { labels.places }
  let manner-labels = if abbreviate { labels.manners_short } else { labels.manners }

  // Filter deleted columns and build column remapping
  // Alveolo-palatal column (index 11) is drawn after Retroflex, and only when used
  let alveolo-palatals = ("ɕ", "ʑ", "tɕ", "dʑ", "tɕʰ")
  let all-plotted = consonants-to-plot + affricates-to-plot.replace("͡", "") + aspirated-affricates-to-plot
  if not alveolo-palatals.any(c => all-plotted.contains(c)) { delete-cols.push(11) }
  let kept-cols = col-order.filter(i => i not in delete-cols)
  let display-places = kept-cols.map(i => place-labels.at(i))
  let col-remap = (:)
  for (new-i, orig-i) in kept-cols.enumerate() {
    col-remap.insert(str(orig-i), new-i)
  }

  // Filter deleted rows and build display-manners with optional row insertions
  // Inserted rows are independent of base rows: deleting Plosive or Fricative
  // must not drop aspirated plosives or affricates. With simplify, inserted
  // rows are shown only if they have content.
  let show-aspirated-plosive-row = aspirated and (not simplify or aspirated-plosives-to-plot != "")
  let show-affricate-row = affricates and (not simplify or affricates-to-plot.replace("͡", "") != "")
  let show-aspirated-affricate-row = (
    aspirated and affricates and (not simplify or aspirated-affricates-to-plot != "")
  )
  let display-manners = ()
  let manner-to-row = (:)
  let aspirated-plosive-row = -1
  let affricate-row = -1
  let aspirated-affricate-row = -1
  let current-row = 0

  for base-row in range(manners.len()) {
    if base-row not in delete-rows {
      display-manners.push(manner-labels.at(base-row))
      manner-to-row.insert(str(base-row), current-row)
      current-row += 1
      for st in range(1, storey-count.at(str(base-row), default: 1)) {
        display-manners.push("")
        manner-to-row.insert(str(base-row) + "." + str(st), current-row)
        current-row += 1
      }
    }

    // Insert aspirated plosive row after Plosive (base 0)
    if base-row == 0 and show-aspirated-plosive-row {
      let asp-label = if abbreviate { labels.aspirated_plosive_short } else { labels.aspirated_plosive }
      display-manners.push(asp-label)
      aspirated-plosive-row = current-row
      current-row += 1
    }

    // Insert affricate rows after Fricative (base 4)
    if base-row == 4 {
      if show-affricate-row {
        let affr-label = if abbreviate { labels.affricate_short } else { labels.affricate }
        display-manners.push(affr-label)
        affricate-row = current-row
        current-row += 1
      }

      if show-aspirated-affricate-row {
        let asp-affr-label = if abbreviate { labels.aspirated_affricate_short } else { labels.aspirated_affricate }
        display-manners.push(asp-affr-label)
        aspirated-affricate-row = current-row
        current-row += 1
      }
    }
  }

  // Calculate scaled dimensions
  let scaled-cell-width = cell-width * scale
  let scaled-cell-height = cell-height * scale
  let scaled-label-width = label-width * scale
  let scaled-label-height = label-height * scale
  let scaled-font-size = 18 * scale
  let scaled-label-font-size = 9 * scale
  let scaled-circle-radius = 0.3 * scale
  let scaled-line-thickness = 0.8 * scale
  let resolved-phoneme-colors = (:)
  for (phoneme, color) in phoneme-colors {
    resolved-phoneme-colors.insert(ipa-to-unicode(phoneme), color)
  }
  let phoneme-text = phoneme => {
    if phoneme in resolved-phoneme-colors {
      text(size: scaled-font-size * 1pt, font: phonokit-font.get(), fill: resolved-phoneme-colors.at(phoneme), top-edge: "x-height", bottom-edge: "baseline", phoneme)
    } else {
      text(size: scaled-font-size * 1pt, font: phonokit-font.get(), top-edge: "x-height", bottom-edge: "baseline", phoneme)
    }
  }

  let num-cols = display-places.len()
  let num-rows = display-manners.len()

  context {
    let label-padding = 0.35 * scale
    let column-widths = display-places.map(place => calc.max(
      scaled-cell-width,
      measure(text(size: scaled-label-font-size * 1pt, font: phonokit-font.get(), place)).width / 1cm + label-padding,
    ))
    let resolved-label-width = calc.max(
      scaled-label-width,
      calc.max(..display-manners.map(manner => measure(text(size: scaled-label-font-size * 1pt, font: phonokit-font.get(), manner)).width / 1cm)) + 0.35 * scale,
    )

    let col-starts = ()
    let x-cursor = resolved-label-width
    for width in column-widths {
      col-starts.push(x-cursor)
      x-cursor += width
    }

    canvas({
      import draw: *

      // Calculate total dimensions
      let total-width = resolved-label-width + column-widths.sum()
      let total-height = scaled-label-height + (num-rows * scaled-cell-height)

      // Draw column headers (places of articulation)
      for (i, place) in display-places.enumerate() {
        let col-width = column-widths.at(i)
        let x = col-starts.at(i) + (col-width / 2)
        let y = total-height / 2 - (scaled-label-height * 0.65)

        content((x, y), text(size: scaled-label-font-size * 1pt, font: phonokit-font.get(), top-edge: "cap-height", bottom-edge: "baseline", place), anchor: "center")
      }

      // Draw row headers (manners of articulation)
      for (i, manner) in display-manners.enumerate() {
        let x = resolved-label-width - 0.2
        let y = total-height / 2 - scaled-label-height - (i * scaled-cell-height) - (scaled-cell-height / 2)
        let extra = 0
        while i + extra + 1 < display-manners.len() and display-manners.at(i + extra + 1) == "" { extra += 1 }
        y -= extra * scaled-cell-height / 2

        content((x, y), text(size: scaled-label-font-size * 1pt, font: phonokit-font.get(), manner), anchor: "east")
      }

      // Row indices for grid drawing (from the remapping built above)
      // Rows where dental/alveolar/postalveolar are separate cells (every storey)
      let split-rows = manner-to-row.pairs().filter(((k, r)) => k.split(".").at(0) == "4").map(((k, r)) => r)
      split-rows += (affricate-row, aspirated-affricate-row).filter(r => r >= 0)

      // Draw grid lines
      // Vertical lines
      for i in range(num-cols + 1) {
        let x = if i == num-cols { total-width } else { col-starts.at(i) }
        let y1 = total-height / 2 - scaled-label-height
        let y2 = -total-height / 2

        // Check if this vertical line is at a dental-alveolar or alveolar-postalveolar boundary
        let is-special = false
        if i > 0 and i < num-cols {
          let left-orig = kept-cols.at(i - 1)
          let right-orig = kept-cols.at(i)
          if (left-orig == 2 and right-orig == 3) or (left-orig == 3 and right-orig == 4) {
            is-special = true
          }
        }

        if is-special {
          // Draw line segments only for fricative and affricate rows
          for row in range(num-rows) {
            if row in split-rows {
              let row-y1 = total-height / 2 - scaled-label-height - (row * scaled-cell-height)
              let row-y2 = row-y1 - scaled-cell-height
              line((x, row-y1), (x, row-y2), stroke: (paint: gray.lighten(20%), thickness: scaled-line-thickness * 1pt))
            }
          }
        } else {
          // Draw normal full-height vertical line for other columns
          line((x, y1), (x, y2), stroke: (paint: gray.lighten(20%), thickness: scaled-line-thickness * 1pt))
        }
      }

      // Horizontal lines
      for i in range(num-rows + 1) {
        let y = total-height / 2 - scaled-label-height - (i * scaled-cell-height)
        let x1 = resolved-label-width
        let x2 = total-width
        let inner = i < num-rows and display-manners.at(i) == ""
        line((x1, y), (x2, y), stroke: (paint: gray.lighten(20%), thickness: scaled-line-thickness * 1pt, dash: if inner { "dotted" } else { none }))
      }

    // Gray out impossible consonant cells
    // Format: (display-row, orig-col, half) where half can be "full", "voiced", "voiceless"
    // Row positions come from manner-to-row mapping
    let plosive-row = manner-to-row.at("0", default: -1)
    let nasal-row = manner-to-row.at("1", default: -1)
    let trill-row = manner-to-row.at("2", default: -1)
    let tap-row = manner-to-row.at("3", default: -1)
    let lat-fric-row = manner-to-row.at("5", default: -1)
    let approx-row = manner-to-row.at("6", default: -1)
    let lat-approx-row = manner-to-row.at("7", default: -1)

    let impossible-cells = (
      // Lateral fricative
      (lat-fric-row, 0, "full"),
      (lat-fric-row, 1, "full"),
      (lat-fric-row, 9, "full"),
      (lat-fric-row, 10, "full"),
      // Lateral approximant
      (lat-approx-row, 0, "full"),
      (lat-approx-row, 1, "full"),
      (lat-approx-row, 9, "full"),
      (lat-approx-row, 10, "full"),
      // Trill
      (trill-row, 7, "full"),
      (trill-row, 10, "full"),
      // Tap or flap
      (tap-row, 7, "full"),
      (tap-row, 10, "full"),
      // Approximant
      (approx-row, 10, "full"),
      // Plosive - voiced side only
      (plosive-row, 9, "voiced"),
      (plosive-row, 10, "voiced"),
      // Nasal
      (nasal-row, 9, "full"),
      (nasal-row, 10, "full"),
    )

    // Add aspirated plosive impossible cells if that row exists
    if aspirated-plosive-row >= 0 {
      impossible-cells = (
        impossible-cells
          + (
            (aspirated-plosive-row, 9, "full"),
            (aspirated-plosive-row, 10, "full"),
          )
      )
    }

    // Impossible cells extend to every storey of their row
    for (storey-key, storey-row) in manner-to-row {
      if storey-key.contains(".") {
        let base-row = manner-to-row.at(storey-key.split(".").at(0))
        impossible-cells += impossible-cells
          .filter(cell => cell.at(0) == base-row)
          .map(cell => (storey-row, cell.at(1), cell.at(2)))
      }
    }

    for (row, orig-col, half) in impossible-cells {
      if row < 0 or str(orig-col) not in col-remap {
        // Row or column was deleted, skip
      } else {
      let col = col-remap.at(str(orig-col))
      let col-width = column-widths.at(col)
      let cell-x = col-starts.at(col)
      let cell-y = total-height / 2 - scaled-label-height - (row * scaled-cell-height)

      if half == "full" {
        // Fill entire cell
        rect(
          (cell-x, cell-y),
          (cell-x + col-width, cell-y - scaled-cell-height),
          fill: gray.lighten(70%),
          stroke: (paint: gray.lighten(20%), thickness: scaled-line-thickness * 1pt),
        )
      } else if half == "voiced" {
        // Fill right half of cell (voiced side)
        let mid-x = cell-x + (col-width / 2)
        rect(
          (mid-x, cell-y),
          (cell-x + col-width, cell-y - scaled-cell-height),
          fill: gray.lighten(70%),
          stroke: (paint: gray.lighten(20%), thickness: scaled-line-thickness * 1pt),
        )
      } else if half == "voiceless" {
        // Fill left half of cell (voiceless side)
        let mid-x = cell-x + (col-width / 2)
        rect(
          (cell-x, cell-y),
          (mid-x, cell-y - scaled-cell-height),
          fill: gray.lighten(70%),
          stroke: (paint: gray.lighten(20%), thickness: scaled-line-thickness * 1pt),
        )
      }
      }
    }

    // Collect consonants by cell
    let cell-consonants = (:)
    for consonant in consonants-to-plot.clusters() {
      if consonant in consonant-data {
        let info = consonant-data.at(consonant)
        let st = storey-of.at(consonant, default: 0)
        let manner-key = str(info.manner) + if st > 0 { "." + str(st) } else { "" }
        for pl in if "place2" in info { (info.place, info.place2) } else { (info.place,) } {
          let key = str(pl) + "-" + manner-key

          if key not in cell-consonants {
            cell-consonants.insert(key, (voiceless: none, voiced: none))
          }

          if info.voicing {
            cell-consonants.at(key).voiced = consonant
          } else {
            cell-consonants.at(key).voiceless = consonant
          }
        }
      }
    }

    // Collect aspirated plosives if enabled
    let cell-aspirated-plosives = (:)
    if aspirated {
      for asp-plosive in aspirated-plosive-data.keys() {
        if aspirated-plosives-to-plot.contains(asp-plosive) {
          let info = aspirated-plosive-data.at(asp-plosive)
          let key = str(info.place)

          if key not in cell-aspirated-plosives {
            cell-aspirated-plosives.insert(key, (voiceless: none, voiced: none))
          }

          // Aspirated plosives are always voiceless
          cell-aspirated-plosives.at(key).voiceless = asp-plosive
        }
      }
    }

    // Collect affricates if enabled
    let cell-affricates = (:)
    if affricates {
      // Strip tie bars from input (user might input t͡s, we display as ts)
      let affricates-cleaned = affricates-to-plot.replace("͡", "")

      for affricate in affricate-data.keys() {
        if affricates-cleaned.contains(affricate) {
          let info = affricate-data.at(affricate)
          let key = str(info.place)

          if key not in cell-affricates {
            cell-affricates.insert(key, (voiceless: none, voiced: none))
          }

          if info.voicing {
            cell-affricates.at(key).voiced = affricate
          } else {
            cell-affricates.at(key).voiceless = affricate
          }
        }
      }
    }

    // Collect aspirated affricates if both enabled
    let cell-aspirated-affricates = (:)
    if aspirated and affricates {
      for asp-affricate in aspirated-affricate-data.keys() {
        if aspirated-affricates-to-plot.contains(asp-affricate) {
          let info = aspirated-affricate-data.at(asp-affricate)
          let key = str(info.place)

          if key not in cell-aspirated-affricates {
            cell-aspirated-affricates.insert(key, (voiceless: none, voiced: none))
          }

          // Aspirated affricates are always voiceless
          cell-aspirated-affricates.at(key).voiceless = asp-affricate
        }
      }
    }

    // Draw consonants in cells
    for (key, pair) in cell-consonants {
      let parts = key.split("-")
      let orig-col = int(parts.at(0))
      let manner-key = parts.at(1)
      let orig-manner = int(manner-key.split(".").at(0))

      // Skip if column or row was deleted
      if str(orig-col) in col-remap and manner-key in manner-to-row {
        let col = col-remap.at(str(orig-col))
        let row = manner-to-row.at(manner-key)

        let col-width = column-widths.at(col)
        let cell-x = col-starts.at(col)
        let cell-y = total-height / 2 - scaled-label-height - (row * scaled-cell-height)
        let cell-center-x = cell-x + (col-width / 2)
        let cell-center-y = cell-y - (scaled-cell-height / 2)

        // Check if this is a sonorant manner (not contrastive for voicing, should be centered)
        // Manners: 1=Nasal, 2=Trill, 3=Tap/Flap, 6=Approximant, 7=Lateral Approximant
        let is-sonorant = orig-manner in (1, 2, 3, 6, 7)
        // A double articulation alone in its cell (e.g., /ʍ/) has no voicing pair represented: center it
        let lone-double = (
          pair.voiced == none and pair.voiceless != none and is-double(consonant-data.at(pair.voiceless))
        )

        if is-sonorant or lone-double {
          // Center the consonant (sonorants are always voiced in typical inventories)
          if pair.voiced != none {
            let pos = (cell-center-x, cell-center-y)
            circle(pos, radius: scaled-circle-radius, fill: white, stroke: none)
            content(pos, context phoneme-text(pair.voiced), anchor: "center")
          }
          // In rare cases where voiceless sonorants exist, also center them
          if pair.voiceless != none {
            let pos = (cell-center-x, cell-center-y)
            circle(pos, radius: scaled-circle-radius, fill: white, stroke: none)
            content(pos, context phoneme-text(pair.voiceless), anchor: "center")
          }
        } else {
          // Obstruents: use left/right positioning for voicing contrast
          let offset = col-width * 0.25

          if pair.voiceless != none {
            let pos = (cell-center-x - offset, cell-center-y)
            circle(pos, radius: scaled-circle-radius, fill: white, stroke: none)
            content(pos, context phoneme-text(pair.voiceless), anchor: "center")
          }

          if pair.voiced != none {
            let pos = (cell-center-x + offset, cell-center-y)
            circle(pos, radius: scaled-circle-radius, fill: white, stroke: none)
            content(pos, context phoneme-text(pair.voiced), anchor: "center")
          }
        }
      }
    }

    // Draw aspirated plosives
    if aspirated and aspirated-plosive-row >= 0 {
      for (key, pair) in cell-aspirated-plosives {
        let orig-col = int(key)
        if str(orig-col) in col-remap {
          let col = col-remap.at(str(orig-col))
          let row = aspirated-plosive-row

          let col-width = column-widths.at(col)
          let cell-x = col-starts.at(col)
          let cell-y = total-height / 2 - scaled-label-height - (row * scaled-cell-height)
          let cell-center-x = cell-x + (col-width / 2)
          let cell-center-y = cell-y - (scaled-cell-height / 2)

          // Aspirated consonants are always voiceless: no voicing pair represented, so centered
          if pair.voiceless != none {
            let pos = (cell-center-x, cell-center-y)
            circle(pos, radius: scaled-circle-radius, fill: white, stroke: none)
            content(pos, context phoneme-text(pair.voiceless), anchor: "center")
          }
        }
      }
    }

    // Draw affricates
    if affricates and affricate-row >= 0 {
      for (key, pair) in cell-affricates {
        let orig-col = int(key)
        if str(orig-col) in col-remap {
          let col = col-remap.at(str(orig-col))
          let row = affricate-row

          let col-width = column-widths.at(col)
          let cell-x = col-starts.at(col)
          let cell-y = total-height / 2 - scaled-label-height - (row * scaled-cell-height)
          let cell-center-x = cell-x + (col-width / 2)
          let cell-center-y = cell-y - (scaled-cell-height / 2)

          let offset = col-width * 0.25

          if pair.voiceless != none {
            let pos = (cell-center-x - offset, cell-center-y)
            circle(pos, radius: scaled-circle-radius, fill: white, stroke: none)
            content(pos, context phoneme-text(pair.voiceless), anchor: "center")
          }

          if pair.voiced != none {
            let pos = (cell-center-x + offset, cell-center-y)
            circle(pos, radius: scaled-circle-radius, fill: white, stroke: none)
            content(pos, context phoneme-text(pair.voiced), anchor: "center")
          }
        }
      }
    }

    // Draw aspirated affricates
    if aspirated and affricates and aspirated-affricate-row >= 0 {
      for (key, pair) in cell-aspirated-affricates {
        let orig-col = int(key)
        if str(orig-col) in col-remap {
          let col = col-remap.at(str(orig-col))
          let row = aspirated-affricate-row

          let col-width = column-widths.at(col)
          let cell-x = col-starts.at(col)
          let cell-y = total-height / 2 - scaled-label-height - (row * scaled-cell-height)
          let cell-center-x = cell-x + (col-width / 2)
          let cell-center-y = cell-y - (scaled-cell-height / 2)

          // Aspirated consonants are always voiceless: no voicing pair represented, so centered
          if pair.voiceless != none {
            let pos = (cell-center-x, cell-center-y)
            circle(pos, radius: scaled-circle-radius, fill: white, stroke: none)
            content(pos, context phoneme-text(pair.voiceless), anchor: "center")
          }
        }
      }
    }
    })
  }
}

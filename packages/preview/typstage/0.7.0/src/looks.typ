// Alle Themes des Pakets: fünf allgemeine (default, lesson, night, editorial,
// stage), neun für den Unterricht (klar, atlas, skizze, labor, kontur, leiste,
// riso, bauhaus, siegel) und unter `legacy` die vierzehn von 0.6.0.
//
// Die für den Unterricht teilen dieselben Bausteine und zeichnet jedes auf seine Art: die
// Fachfarbe, die aus dem Klassenkürzel kommt (`class: "MA-07"` gibt das Blau
// der Mathematik), die Zeile „Mathematik · Klasse 7“ über dem Titel der
// Titelfolie, das Kürzel als Marke, und die Foliennummer als gefüllte Marke in
// der Fachfarbe.
//
//   #show: presentation.with(theme: "labor", class: "MA-07")
//   #show: presentation.with(theme: themes.riso, accent: green)
//
// Alle sind Dictionaries, gebaut mit `theme()`. `header` und `footer` sind
// hier Funktionen, die Kopf und Nummer ganz selbst zeichnen, und
// `subject-accent: true` lässt `presentation` die Akzentfarbe aus `class`
// nehmen. Alle Farben, die nicht fest zum Bild gehören, werden beim Zeichnen
// aus `t.accent` abgeleitet, damit `accent:`, `class:` und eine Palette sie
// erreichen.
#import "looks/gemein.typ": subject-accents, subject-names, subject-line, class-accent
#import "legacy.typ": legacy, kopf-satz as legacy-kopf-satz
#import "looks/default.typ"
#import "looks/lesson.typ"
#import "looks/editorial.typ"
#import "looks/stage.typ"
#import "looks/klar.typ"
#import "looks/atlas.typ"
#import "looks/skizze.typ"
#import "looks/labor.typ"
#import "looks/kontur.typ"
#import "looks/leiste.typ"
#import "looks/riso.typ"
#import "looks/bauhaus.typ"
#import "looks/siegel.typ"

// Je Theme eine Datei in `looks/`; gemeinsam sind `looks/gemein.typ` und
// `looks/helfer.typ`. Jede gibt `thema` heraus und, falls ihr Kopf kein
// `title-inset` nennt, `kopf-satz(t, titel, k, b)`. `night` ist die dunkle
// Hälfte von `stage.typ`.
#let allgemein = (
  default: default.thema,
  lesson: lesson.thema,
  night: stage.thema-dunkel,
  editorial: editorial.thema,
  stage: stage.thema,
)
#let familie = (
  klar: klar,
  atlas: atlas,
  skizze: skizze,
  labor: labor,
  kontur: kontur,
  leiste: leiste,
  riso: riso,
  bauhaus: bauhaus,
  siegel: siegel,
)

/// Die Titelzeile eines Kopfs in der Breite `b` des Satzspiegels, so gesetzt,
/// dass sie sich messen lässt -- oder `none` für einen Kopf, den das Deck selbst
/// zeichnet.
///
/// Gebraucht von `titel-mehr` in `theme.typ`. Die Köpfe selbst stehen in
/// `place` und messen null. Nennt das Theme ein `title-inset`, genügt das.
/// Sonst wird nach der Funktion gefragt und nicht nach dem Namen des Themes:
/// `themes.klar + (header: eigener)` hat einen eigenen Kopf, und wie hoch der
/// baut, sagt allein sein `band-height`.
#let kopf-satz(t, titel, k, b) = {
  let schmaler = t.at("title-inset", default: none)
  if schmaler != none { return block(width: b - schmaler * k, titel) }
  let mit-kopf = familie.values() + (default, lesson, editorial, stage)
  let m = mit-kopf.find(m => m.thema.header == t.header and "kopf-satz" in dictionary(m))
  if m != none { (m.kopf-satz)(t, titel, k, b) } else { legacy-kopf-satz(t, titel, k, b) }
}

/// Die neun Unterrichts-Themes. Jedes nimmt seine Akzentfarbe aus dem
/// Klassenkürzel, das `presentation(class: ..)` bekommt, oder aus
/// `presentation(accent: ..)`. Ausnahme ist `siegel`: sein Siegelrot gehört
/// zum Bild, nur `accent:` ändert es.
#let schul-themes = familie.pairs().map(((n, m)) => (n, m.thema)).to-dict()

/// Alle Themes des Pakets: die fünf allgemeinen, die neun für den Unterricht
/// und unter `legacy` die Gestalt der vierzehn Themes bis 0.6.0, die veraltet
/// ist und nur noch alten Decks dient.
#let themes = allgemein + schul-themes + (legacy: legacy)

/// Ein Theme nach seinem Namen, `"labor"` oder `"legacy.labor"`.
#let theme-nach-name(name) = {
  let teile = name.split(".")
  if teile.len() == 2 and teile.first() == "legacy" and teile.last() in legacy {
    return legacy.at(teile.last())
  }
  let namen(d) = d.keys().map(n => "\"" + n + "\"").join(", ")
  assert(name != "plain", message: "typstage: the theme \"plain\" is deprecated since 0.7.0 "
    + "and lives on as \"legacy.plain\", or themes.legacy.plain.")
  assert(name in allgemein or name in schul-themes, message:
    "typstage: there is no theme \"" + name + "\". The bundled ones are "
    + namen(allgemein + schul-themes) + ", and as they looked up to 0.6.0 \"legacy.<name>\" with "
    + namen(legacy) + ".")
  themes.at(name)
}

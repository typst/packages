// Unter welchem Theme gerade gesetzt wird.
//
// Eine eigene Datei, weil der Anfangswert das wirkliche `default` ist und das in
// `looks/default.typ` steht, `looks/` seinerseits aber auf `themes.typ` baut. Wer
// den Zustand liest, importiert ihn von hier. Daraus folgt für alles in `looks/`:
// nichts importieren, was hierher führt (`layout`, `elements`, `slides`, `theme`,
// `surface`, `gap` und die übrigen Bausteine), sonst schließt sich der Kreis.

#import "themes.typ": mit-palette
#import "looks/default.typ"

/// The theme currently being set under.
///
/// `card` and `callout` sit *inside* the slide body and know nothing
/// about the presentation on their own. Without this state, every card
/// would have to be handed its colors; this way it fetches them itself.
/// `presentation` writes it once, right at the start, and anyone using a
/// card outside a presentation gets the default.
#let theme-state = state("typstage-theme", mit-palette(default.thema, (:)))

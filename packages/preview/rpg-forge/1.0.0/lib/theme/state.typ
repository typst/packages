#import "../themes/plain/theme.typ": plain

// The active theme. Layouts set it; components read it inside a `context`.
#let theme-state = state("rpg-forge-theme", plain)

// Changes the active theme from this point of the document (e.g. for an appendix).
#let set-theme(theme) = theme-state.update(theme)

// Returns the active theme. Must be called inside a `context`.
#let get-theme() = theme-state.get()

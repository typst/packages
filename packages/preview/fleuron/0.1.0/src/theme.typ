// Design tokens. Every component reads the active theme from `theme-state`,
// so one `#show: setup.with(theme: ...)` restyles the whole document.

// Fonts cannot ship inside a Typst package, so keep stacks short: each missing
// family costs a compiler warning. Inter and JetBrains Mono are free (OFL) and
// available in the typst.app web app; the last entry is bundled with Typst.
#let sans = ("Inter", "Libertinus Serif")
#let mono = ("JetBrains Mono", "DejaVu Sans Mono")

#let _semantic = (
  info: rgb("#2563eb"),
  success: rgb("#16a34a"),
  warning: rgb("#d97706"),
  danger: rgb("#dc2626"),
  accent: rgb("#7c3aed"),
)

#let themes = (
  zinc: (
    name: "zinc",
    look: "clean",
    background: rgb("#ffffff"),
    foreground: rgb("#09090b"),
    card: rgb("#ffffff"),
    muted: rgb("#f4f4f5"),
    muted-foreground: rgb("#71717a"),
    border: rgb("#e4e4e7"),
    primary: rgb("#18181b"),
    primary-foreground: rgb("#fafafa"),
    radius: 6pt,
    font: sans,
    mono: mono,
    .._semantic,
  ),
  stone: (
    name: "stone",
    look: "clean",
    background: rgb("#fdfcfb"),
    foreground: rgb("#1c1917"),
    card: rgb("#ffffff"),
    muted: rgb("#f5f5f4"),
    muted-foreground: rgb("#78716c"),
    border: rgb("#e7e5e4"),
    primary: rgb("#292524"),
    primary-foreground: rgb("#fafaf9"),
    radius: 4pt,
    font: ("Libertinus Serif", "New Computer Modern"),
    mono: mono,
    .._semantic,
  ),
  midnight: (
    name: "midnight",
    look: "clean",
    background: rgb("#09090b"),
    foreground: rgb("#fafafa"),
    card: rgb("#111113"),
    muted: rgb("#1c1c1f"),
    muted-foreground: rgb("#a1a1aa"),
    border: rgb("#27272a"),
    primary: rgb("#fafafa"),
    primary-foreground: rgb("#18181b"),
    radius: 6pt,
    font: sans,
    mono: mono,
    info: rgb("#60a5fa"),
    success: rgb("#4ade80"),
    warning: rgb("#fbbf24"),
    danger: rgb("#f87171"),
    accent: rgb("#a78bfa"),
  ),
  // Editorial looks (after mdxcn): monospace, square corners, dashed hairline
  // frames, lowercase labels and a single accent that every chart uses.
  paper: (
    name: "paper",
    look: "editorial",
    background: rgb("#fcfcfb"),
    foreground: rgb("#18181b"),
    card: rgb("#fcfcfb"),
    muted: rgb("#f1f1ef"),
    muted-foreground: rgb("#71717a"),
    border: rgb("#cfcfca"),
    primary: rgb("#18181b"),
    primary-foreground: rgb("#fafafa"),
    chart: rgb("#e8590c"),
    radius: 0pt,
    size: 9.5pt,
    font: mono,
    mono: mono,
    .._semantic,
    accent: rgb("#e8590c"),  // one accent, like ink: "important" and accent badges match the charts
  ),
  ink: (
    name: "ink",
    look: "editorial",
    background: rgb("#0b0b0c"),
    foreground: rgb("#ededed"),
    card: rgb("#0b0b0c"),
    muted: rgb("#18181a"),
    muted-foreground: rgb("#8b8b90"),
    border: rgb("#3a3a3e"),
    primary: rgb("#ededed"),
    primary-foreground: rgb("#0b0b0c"),
    chart: rgb("#ff7a33"),
    radius: 0pt,
    size: 9.5pt,
    font: mono,
    mono: mono,
    info: rgb("#60a5fa"),
    success: rgb("#4ade80"),
    warning: rgb("#fbbf24"),
    danger: rgb("#f87171"),
    accent: rgb("#ff7a33"),
  ),
)

#let theme-state = state("fleuron-theme", themes.zinc)

// Components that lay out code line by line set this to true so setup's
// inline-code styling (the grey pill) does not wrap every line.
#let bare-raw = state("fleuron-bare-raw", false)

// card-grid sets this to the tallest tile in the current row, so card and stat
// tiles in one row share a height. `none` everywhere else.
#let cell-height = state("fleuron-cell-height", none)
#let fill-height() = { let h = cell-height.get(); if h == none { auto } else { h } }

/// Render `body` with setup's raw styling switched off.
#let without-raw-style(body) = { bare-raw.update(true); body; bare-raw.update(false) }

/// Resolve a theme name or a partial dictionary of overrides on top of zinc.
#let resolve-theme(theme) = {
  if type(theme) == str {
    assert(theme in themes, message: "fleuron: unknown theme '" + theme + "'. Available: " + themes.keys().join(", "))
    themes.at(theme)
  } else if type(theme) == dictionary {
    let base = themes.at(theme.at("base", default: "zinc"))
    base + theme
  } else {
    panic("fleuron: theme must be a name or a dictionary")
  }
}

/// A soft tint of `color` blended into the theme background.
#let tint(t, c, amount: 10%) = color.mix((c, amount), (t.background, 100% - amount))

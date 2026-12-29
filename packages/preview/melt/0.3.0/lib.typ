// The public API, split by concern:
// - `plugin.typ`: the WebAssembly plugin instance
// - `util.typ`: shared assertion helpers
// - `styles.typ`: SVG path styles
// - `melt.typ`: the stateful named-container API
#import "melt.typ": (
  contains, font-info-at, font-names, glyphs-info-at, glyphs-shapes-at,
  load-fonts, query-fonts,
)
#import "styles.typ": svg-path-styles

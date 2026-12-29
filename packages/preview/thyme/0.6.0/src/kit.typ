// The kit: what a preset, a slot or a site's own function needs beyond the names a site
// writes by hand. `#import "@preview/thyme:0.6.0": kit`.

// The configuration of the site, and the slots.
#import "config.typ": site-config, use-slot

// The HTML document and its parts.
#import "shell.typ": render-core-shell as shell, render-site-nav as site-nav, render-top-bar as top-bar

// Pages of the bundle, and the cards and heads they are shown with.
#import "article.typ": article-header, article-props
#import "listing.typ": entry-card, image-href
#import "pages.typ": page-meta, query-pages
#import "paths.typ": (
  canonical-page-url, find-doc-containing as current-document, join-path, rel-href, rel-root, slugify,
  with-html-headings, with-smart-refs,
)

// Words, dates and symbols in the language of the page.
#import "labels.typ": ui-date, ui-label, ui-label-all, ui-string, ui-symbol

// CSS and fonts from Typst values.
#import "css.typ": css-hex, css-oklch, css-value, css-vars
#import "fonts.typ": css-font-stack, font-assets, font-face-css, font-preloads

#import "text.typ": short-hash, to-plain-text

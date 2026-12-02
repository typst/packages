// Public surface of the `blog` preset.
//
// Only the names a post or a site file calls by hand are re-exported. Everything else
// here is module-level: the theme plumbing, the upstream components `blog` wraps, and
// the pieces the bundler applies itself.
//
// Every `blog` module imports its real dependencies from `../core.typ`, `theme.typ` and
// so on, so this file is a list of exports and nothing else.

#import "../pages.typ": backlinks, file, mount, post-nav, webpage

#import "theme.typ": theme-default

#import "notes.typ": mcite, mn, sidenote, sn

#import "components.typ": (
  booktab, callout, codeblock, corollary, crosstab, definition, diagram, epigraph, example, hr, important, kbd, lemma,
  links, note, proof, proposition, recipe, remark, sbox, tablem, theorem, tip, toc, warning, wide, zebraw,
)

#import "../listing.typ": posts, tag-cloud

#import "post.typ": post

#import "site.typ": blog-preset, site

//   engine      site, blog-preset, webpage, mount, file, backlinks
//   theme       theme-default
//   notes       sidenote, sn, mn, mcite
//   blocks      callout, codeblock, sbox, academic environments
//               (definition, theorem, lemma, proposition, corollary, example,
//               recipe, remark, proof), note, tip, warning,
//               important, epigraph, wide, diagram, kbd, hr, links, toc
//   tables      tablem, booktab, crosstab, zebraw
//   posts       post, posts, post-nav, tag-cloud
//
// Applied for you, and therefore not exported: `post-asset` (a post's `assets:` parameter
// does the same job), `with-html-math` (the page shell) and `mermaid-block` (every `mermaid`
// code block).
//
// `checklist`, `showybox`, `zebraw-init` and `zebraw-themes` are `@preview` packages
// that `blog` wraps. Import them from their own package when you need them directly.

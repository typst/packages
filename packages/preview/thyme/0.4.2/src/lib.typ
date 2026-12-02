// Public entrypoint for `@preview/thyme:0.4.2`.
//
// Only what a site author writes by hand is re-exported here. `kit` holds what a preset or a
// slot needs on top (the HTML document, queries over the pages, labels, CSS from Typst
// values). Everything else in `src/` is internal.
//
// `site` is always the core engine. The blog preset ships its own bundler as
// `blog.site`, so the two never collide and import order never matters.

#import "blog/mod.typ" as blog

// Building a site.
#import "core.typ": site
#import "pages.typ": backlinks, file, mount, post-nav, webpage

// Lists of its pages.
#import "listing.typ": posts, tag-cloud

// A design of your own.
#import "preset.typ": preset
#import "kit.typ" as kit

// One document in several languages.
#import "i18n.typ": tr

// A starting point for a `robots.txt` you then own.
#import "seo.typ": robots-txt

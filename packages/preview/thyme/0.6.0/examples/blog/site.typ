#import "@preview/thyme:0.6.0": *
#import "@preview/thyme:0.6.0": blog

#show: blog.site.with(
  description: "Algebraic invariants, automata, and bilingual static notes.",
  url: "https://notes.example.org",
  authors: "Emmy Noether",
  src: path("site.typ"),
  // Load STIX Two and Commit Mono from jsDelivr. Serve them yourself with `fonts: (base: "/fonts/")`.
  theme: (fonts: (cdn: true)),
  feed: "full",
  permalinks: true,
  backlinks: true,
  pager: true,
  nav: ("/", "/about/", "/tags/"),
  opengraph: true,
  scholar: true,
  robots: path("robots.txt"),
  llms: path("llms.txt"),
)

#blog.mount(path("about.typ")) <about>

= `noether`

Algebraic invariants, finite-state machines, and static scholarly notes.

#blog.links(
  direction: "row",
  link(<about>)[colophon],
  link(<tags>)[tags],
  [@rss[rss]],
  [@atom[atom]],
)

== Notes

#blog.post(path("posts/bilingual-notes.typ")) <bilingual-notes>
#blog.post(path("posts/state-machine/site.typ")) <state-machine>

// notosaurus-atlas: school maps of today's world from names (packages/notosaurus-atlas/README.md,
// the manual). What a document uses, only: map, population, and the icons' (atlas-icon, the
// map's own; map-icons, their words). Everything else is internal.typ's (and the files it
// imports), never exported: a document's own names (size, far, atlas…) never shadowed by an
// `import *`.
// (data.typ, the atlas read back, read here first, in a block: nothing bound, nothing exported.
// Each memoized call costs Typst more the deeper the import it runs in, and reading the atlas
// makes thousands: read from internal.typ, one import deeper, every map took some 20 ms more;
// internal.typ's import of it then finds it read)
#{ import "data.typ" }
#import "internal.typ": map, population, atlas-icon, map-icons

// Ornaments: named pieces of art (the caption ornament, the part/chapter
// flourish, the footer art) that the 2024 look uses and documents can reuse.
//
// They live in the configuration, under `ornaments`, so a document can
// replace them or add its own:
//
//   #show: dnd-template.with((ornaments: (chapter: image("my-flourish.png"), star: [★])))
//   #ornament("star")
//
// The 2024 defaults use `ornament(..)` themselves (e.g. the chapter decoration
// is `ornament("chapter", width: 58%)`), so replacing an ornament replaces it
// everywhere. This file can't import the template's core (it is imported by
// the presets, which core depends on): it reads the same config stack.

/// The ornaments shipped with the template: one per use (the footer art has
/// one per page side). Their SVG sources are in the package's `assets/`.
#let default-ornaments = (
  // over image captions (white, for captions over a picture)
  caption: image("/assets/decoration/2024/caption.png"),
  // under part and chapter titles
  chapter: image("/assets/decoration/2024/chapter.png"),
  // the footer art of left-hand (even) and right-hand (odd) pages
  footer-left: image("/assets/footer/2024/l.png"),
  footer-right: image("/assets/footer/2024/r.png"),
)

#let config-stack = state("mythographer-config-stack", ())

/// The ornament `name` of the current configuration (`ornaments.<name>`),
/// e.g. `ornament("chapter", width: 50%)`. `width` and the other arguments
/// size it (they are `image` arguments when the ornament is an image).
#let ornament(name, width: auto, ..args) = context {
  let stack = config-stack.get()
  let ornaments = if stack.len() > 0 { stack.last().at("ornaments", default: default-ornaments) } else { default-ornaments }
  assert(
    name in ornaments,
    message: "ornament: unknown name " + repr(name) + "; the configuration has " + ornaments.keys().map(repr).join(", ") + " (add yours under `ornaments`)",
  )
  let it = ornaments.at(name)
  if width == auto and args.named().len() == 0 { it } else {
    set image(width: 100%, ..args) if width != auto
    set image(..args) if width == auto
    if width == auto { it } else { box(width: width, it) }
  }
}

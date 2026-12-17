# Changelog

## 0.2.0

### New

- Subslides with `#pause`, `#reveal` and `#insert`, and the `handout`, `hidden` and `counters` options.
- `#standout[...]` slides, and `proposition`, `conjecture`, `remark`, `example`, `exercise`, `assumption` and `hypothesis` blocks.
- Blocks can be referenced with `@label`, and new kinds are made with `frame.with(kind: "Observation")`.
- `numbering` and `subnumbering` take numbering patterns, such as `"1/1"` or `"(i)"`.
- `outline: true` shows the current section in the footer.
- Headings show their numbering, if any.

### Breaking changes

- The title slide is no longer automatic: add `#title()` after `#show: slides.with(...)`.
- `#title-slide[...]` is now `#title[...]`.
- `title-color` is now `color`.
- `subslide-numbering` is now `subnumbering`, and also numbers the first page of a slide.
- Blocks are figures: they are counted by `counter(figure.where(kind: "theorem"))` instead of `counter("theorem")`, and their content is aligned to the start.
- The content of a slide ends slightly higher, so a full slide may continue on another page.

### Fixes

- No empty first page without a title slide.
- Authors given as content no longer cause an error.
- Line breaks in section titles no longer break the outline.
- `frame` without a title has no empty header.

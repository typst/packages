// Public API: touying itself, plus the theme and its slides.
// Theme imports come last, so its `slide` replaces touying's.

#import "@preview/touying:0.8.1": *
#import "colors.typ": colors
#import "faculties.typ": faculties
#import "theme.typ": clearly-hm-theme
#import "slides.typ": (
  ending-slide, focus-slide, new-section-slide, outline-slide, slide,
  title-slide,
)
#import "components.typ": bmftr-note
#import "logo.typ": hm-logo

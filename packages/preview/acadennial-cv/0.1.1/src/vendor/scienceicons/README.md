# ScienceIcons compatibility copy

Source: `@preview/scienceicons:0.1.0`, published in
[typst/packages](https://github.com/typst/packages/tree/main/packages/preview/scienceicons/0.1.0).
Upstream: https://github.com/continuous-foundation/scienceicons
License: MIT; the original copyright and license are in `LICENSE`.

The only source change is a space after the opening triple backticks in all
29 SVG literals. This removes Typst 0.15.1 raw-text warnings without changing
SVG data, icon names, arguments, defaults, or rendering. The complete module
is retained to preserve all existing exports.

The released upstream package still uses the old syntax. Import this local
compatibility copy until a corrected upstream release can replace it after
API and rendering checks. Do not modify the user's global package cache.

Original index.typ SHA-256: `6835aad579edda940af90cefc4c24a7c247aeef2316f234d9fa4b9af6ba44956`.

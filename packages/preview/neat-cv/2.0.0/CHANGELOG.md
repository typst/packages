# Changelog

## [2.0.0](https://github.com/dialvarezs/neat-cv/releases/tag/v2.0.0)

### Improvements

- Redesigned header: the name is aligned with the main column and the profile picture overlaps the colored block.
- Added `header-contact`, to display the contact info in the right section of the header. In the letter, it replaces the sidebar.
- The profile picture is now displayed in the header when there is no sidebar, and only once when `cv-with-side()` is used several times.
- Both columns now share the same section heading style.
- Level bars are now continuous, and are optional for each skill.
- Improved legibility: darker text and dates, and slightly larger sidebar text.
- The cover letter now shares the header and sidebar with the CV, and accepts the same arguments, so both can use a single configuration (see `template/profile.typ`).
- `social-links()` now follows the order in which links are written, including custom ones.
- Added `footer-note`, to add any text below the default footer.
- Added `contact-title` to `letter()`, to change or translate the sidebar heading.

### Changes

- [breaking] Social links, `matrix` and `custom-links` were moved to `author.links`. Matrix is now shown by `social-links()` instead of `contact-info()`.
- [breaking] `icon-name` was renamed to `icon` in `custom-contact` and custom links.
- [breaking] `item-with-level()` was replaced by `skill()`.
- [breaking] Levels now go from 0 to 1, and `max-level` was removed from `level-bar()`.
- [breaking] `gdpr` was replaced by `footer-note`.
- [breaking] `header-text-color` and `profile-picture-size` were removed from `letter()`.
- [breaking] `header-padding` no longer accepts `auto`.
- `item-pills()` is no longer justified by default.

### Migrating from 1.x

| 1.x                                                              | 2.0                                                    |
| ---------------------------------------------------------------- | ------------------------------------------------------ |
| `author: (github: "jsmith")`                                     | `author: (links: (github: "jsmith"))`                  |
| `author: (matrix: "@jsmith:matrix.org")`                         | `author: (links: (matrix: "@jsmith:matrix.org"))`      |
| `custom-links: ((label: "Blog", url: "…", icon-name: "globe"),)` | `links: (Blog: (url: "…", icon: "globe"))`             |
| `custom-contact: ((label: "Skype", icon-name: "comment"),)`      | `custom-contact: ((label: "Skype", icon: "comment"),)` |
| `item-with-level("Python", 4, subtitle: "…")`                    | `skill("Python", level: 0.8, note: "…")`               |
| `level-bar(4, max-level: 5)`                                     | `level-bar(0.8)`                                       |
| `gdpr: true`                                                     | `footer-note: [I authorise the processing of…]`        |
| `letter(header-text-color: …)`                                   | `letter(header-color: …)`, now the header background   |
| `letter(profile-picture-size: …)`                                | `letter(layout-overrides: (side-width: …))`            |
| `layout-overrides: (header-padding: auto)`                       | `layout-overrides: (header-padding: 7mm)`              |

## [1.3.0](https://github.com/dialvarezs/neat-cv/releases/tag/v1.3.0) (2026-12-01)

### Improvements

- Added support for custom contact items. Pass `custom-contact` in the `author` dictionary as a list of entries with `label` and optional `url` and `icon-name`.
- Added new social link shortcuts: `hugging-face`, `kaggle`, `medium`, `dev` and `npm`.

### Changes

- Bumped `datify` to 1.3.0 and `fontawesome` to 0.6.2.
- Minimum Typst version is now 0.13.1.

## [1.2.0](https://github.com/dialvarezs/neat-cv/releases/tag/v1.2.0) (2026-06-24)

### Improvements

- Added `layout-overrides` parameter, exposing 5 user-tunable dimensions: `side-width`, `header-padding`, `header-body-gap`, `page-margin-x` and `page-margin-y`.

### Changes

- [breaking] `side-width` parameter was removed. To preserve functionality in this new version, change it to `layout-overrides: (side-width: ...)`.

## [1.1.0](https://github.com/dialvarezs/neat-cv/releases/tag/v1.1.0) (2026-05-26)

### Improvements

- Added language-aware page numbering in footer (e. g. Page X of Y).
- Use relative heading levels in show rules, to make possible to include the CV as a section of a larger document.

## [1.0.0](https://github.com/dialvarezs/neat-cv/releases/tag/v1.0.0) (2026-04-19)

### Improvements

- Added a new thin-side layout, `cv-thin-side`, and the new components `thin-label()` and `thin-metrics()`
- Made layout composition more flexible, allowing different page layouts within the same document
- Added corresponding-author markers in publications. If the corresponding author is highlighted, they are still shown even when they would otherwise fall outside `max-authors`
- Refactored the package into a more modular structure

### Changes

- Switched thumbnails to WebP
- Added a `reference()` command that is semantically more appropriate than `entry()`
- Unified the footer into a single centered section instead of the previous two-section layout aligned with the sidebar
- Slightly adjusted spacing and text sizes to improve document style

> [!WARNING]
> This release changes how layouts are implemented and breaks existing documents using `side[...]`.
> To preserve the previous full-sidebar layout, migrate like this:
> ```typst
> // Before
> #import "@preview/neat-cv:0.7.0": cv, side, entry
>
> #show: cv.with(...)
> #side[ ... ]
>
> = Section
> #entry(...)
>
> // After
> #import "@preview/neat-cv:1.0.0": cv, cv-with-side, entry
>
> #show: cv.with(...)
> #cv-with-side[ ... ][
>   = Section
>   #entry(...)
> ]
> ```

## [0.7.0](https://github.com/dialvarezs/neat-cv/releases/tag/v0.7.0) (2026-03-09)

### Improvements

- Allow displaying url field from publications (by @nathanrboyer, [#34](https://github.com/dialvarezs/neat-cv/issues/34))

### Changes

- Change address icon from "map" to "house" (by @nathanrboyer, [#33](https://github.com/dialvarezs/neat-cv/issues/33))

## [0.6.2](https://github.com/dialvarezs/neat-cv/releases/tag/v0.6.2) (2026-01-21)

### Fixes

- Fix option to show GDPR notice on footer (by @SimoneG97, [#32](https://github.com/dialvarezs/neat-cv/issues/32))

## [0.6.1](https://github.com/dialvarezs/neat-cv/releases/tag/v0.6.1) (2026-01-05)

### Improvements

- Improve compatibility with Hayagriva format ([#28](https://github.com/dialvarezs/neat-cv/issues/28), thanks to @january3)

## [0.6.0](https://github.com/dialvarezs/neat-cv/releases/tag/v0.6.0) (2025-11-25)

### Improvements

- Add new option to add custom links (requested by @kekscode [#19](https://github.com/dialvarezs/neat-cv/issues/19))

## [0.5.1](https://github.com/dialvarezs/neat-cv/releases/tag/v0.5.1) (2025-11-17)

### Improvements

- Added language support for automatic date via [datify](https://typst.app/universe/package/datify/).
- Slightly reduced CV heading sizes to improve visual balance.

### Fixes

- Cover letter style refinements: removed page numbers, switched to dynamic sizing, and applied various minor tweaks.
- Renamed `letter()` parameters for clearer context and usage.
- CV page numbers now appear only when the document spans more than one page.
- Added a black border to image previews for nicer display in Typst’s website and on GitHub in light mode.

## [0.5.0](https://github.com/dialvarezs/neat-cv/releases/tag/v0.5.0) (2025-11-08)

### Improvements

- Added a new `letter()` function to create cover letters ([#15](https://github.com/dialvarezs/neat-cv/issues/15), thanks to @bart-b8)
- Updates the `level-bar()` function to accept float values for partial skill levels ([#16](https://github.com/dialvarezs/neat-cv/issues/16), thanks to @th1j5)

## [0.4.0](https://github.com/dialvarezs/neat-cv/releases/tag/v0.4.0) (2025-08-22)

### Improvements

- Add Matrix contact icon ([#11](https://github.com/dialvarezs/neat-cv/issues/11), thanks to @sebastian-de)
- Improve publications appearance ([#12](https://github.com/dialvarezs/neat-cv/issues/12), thanks to @scarpx)

## [0.3.1](https://github.com/dialvarezs/neat-cv/releases/tag/v0.3.1) (2025-08-04)

### Fixes

- Fix icon issues from upgrading to FontAwesome v7
- Handle visibility of  `entry` elements depending of function the arguments (reported in [#9](https://github.com/dialvarezs/neat-cv/issues/9))

## [0.3.0](https://github.com/dialvarezs/neat-cv/releases/tag/v0.3.0) (2025-07-31)

### Improvements

- Parametrize most sizes in the template for better maintainability ([#6](https://github.com/dialvarezs/neat-cv/issues/6), thanks to @har7an)
- Added option to set font size ([#6](https://github.com/dialvarezs/neat-cv/issues/6), thanks @har7an )
- Update default font size to 10.5pt
- Add new utility to display email links
- Use [tidy](https://github.com/Mc-Zen/tidy) documentation style
- Update fontawesome (v0.6.0 package, uses FA v7)

## [0.2.1](https://github.com/dialvarezs/neat-cv/releases/tag/v0.2.1) (2025-06-25)

### Improvements

- Added new option to control justification of pills

### Fixes

- Update footer horizontal spacing to match the rest of the document
- Set publication block width to 100% to prevent misalignments

### Changes

- Added more space between pills
- Lowered slightly font size of publications

## [0.2.0](https://github.com/dialvarezs/neat-cv/releases/tag/v0.2.0) (2025-06-24)

### Improvements

- Added option to include GDPR notice ([#2](https://github.com/dialvarezs/neat-cv/issues/2), thanks @SimoneG97)
- Added footer customization option ([#3](https://github.com/dialvarezs/neat-cv/issues/3), thanks @Redhpm)
- Added header background color customization
- Clarified font setup instructions in README

### Fixes

- Fixed level bar block borders ([#3](https://github.com/dialvarezs/neat-cv/issues/3), thanks @Redhpm)
- Fixed profile image rounding with non-default sidebar widths
- Sidebar width now reflects actual content space (excludes margins)

## [0.1.0](https://github.com/dialvarezs/neat-cv/releases/tag/v.0.1.0) (2025-05-15)

Initial release.

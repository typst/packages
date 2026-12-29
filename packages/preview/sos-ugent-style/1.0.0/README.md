# SOS-UGent-style
[![Typst package v1.0.0 badge][typst-package-badge]](#---)
[![License: GPL v3][GPLv3-badge]][GPLv3]
[![Changelog badge][changelog-badge]][CHANGELOG.md]
[![Guix packaged badge][guixb-packaged]](#---)
[![Guix deployed badge][guixb-deployed]](#---)

Core library for all SOS-UGent templates.

Contains all needed styling elements and functions to follow the [UGent style guide][styleguide].
It also contains various utility functions useful in theses, posters, ... .

## Features
Almost all features available to the SOS-UGent templates are implemented in
this package.

Styling:
* Closely resemble the official [UGent MS Word/PowerPoint (cover) templates][styleguide-templates].
* Localized for Dutch (Nederlands) and English
* Take the faculty as option and load corresponding logo & colors.
  * Works with two faculties. For example for the 'Educatieve Master'.
  * The logos are also localized.
* Fonts
  * For students: a good default, free font.
  * For staff: good integration with UGent Panno Text.
  * Easily adjustable according to preferences

Utilities ([some more info here](utils/README.md)):
* Smart referencing (go beyond the default capabilities of Typst)
  * Reference math equations _with_ parentheses.
  * Correctly reference elements depending on the current language, the requested
    capitalization and the element being referenced
    (e.g. Annex A instead of the default Chapter A).
  * When referencing an unnumbered subheading, textually refer to the closest
    numbered heading, but digitally link to the original target.
* `todo`: Use margin or inline notes about todo's in different colors.
  With a separate `todo-outline` to keep track of them.
* `flex-caption`: Long figure captions, short summaries in the outline.
* Math:
  * `all-math-figures`: easily collect all math figures in one outline.
  * `outline-group-by`: group all math figures by type in this single outline.
* Other options
  * Color internal and external links for clarity.
  * `ugent-caption-inline`

Package structure
* No mandatory dependencies. Only integrated optional dependencies.
  See [`utils/`](utils/lib.typ) and [`src/utils/`](src/utils/README.md)
  for background.
  * Integrated ['glossy'][typst-glossy]
  * Integrated [margin/inline notes][typst-drafting]


## Getting Started
In most cases, you start from a template. Check out [the main project page][MAIN]
for a list of them, or just search for 'SOS-UGent' on the [Universe][universe].


## Community and contributions
See how to give feedback or contribute on [the contributing page][CONTRIBUTING].
Also check out more info on [the main project page][MAIN]!

### License & third-party assets
This software package is released under the [GNU GPL v3.0 License][GPLv3].
Some bundled assets are copyrighted by their respective owners.
See [fonts](LICENSES/FONTS.md), [logos](LICENSES/LOGOS.md) and [assets](LICENSES/ASSETS.md).



[guixb-packaged]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/guix-packaged.svg
[guixb-deployed]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/guix-deployed.svg
[GPLv3-badge]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/GPLv3.svg
[typst-package-badge]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/typst-package-v1.0.0.svg
[changelog-badge]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/changelog.svg
[CHANGELOG.md]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/shared/CHANGELOG.md

[MAIN]: https://codeberg.org/th1j5/typst-sos-ugent-style
[CONTRIBUTING]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/docs/CONTRIBUTING.md

[styleguide]: https://styleguide.ugent.be/
[styleguide-templates]: https://styleguide.ugent.be/templates/index.html

[universe]: https://typst.app/universe
[typst-glossy]: https://typst.app/universe/package/glossy
[typst-drafting]: https://typst.app/universe/package/drafting

[GPLv3]: https://www.gnu.org/licenses/gpl-3.0

# SOS-UGent-doc
[![Typst template v1.0.0 badge][typst-template-badge]](#---)
[![License: GPL v3][GPLv3-badge]][GPLv3]
[![Changelog badge][changelog-badge]][CHANGELOG.md]
[![Guix Bit-reproducible badge][guixb-bit-repr]][guix-repr-research]
[![Guix packaged badge][guixb-packaged]](#---)
[![Guix deployed badge][guixb-deployed]](#---)

Ghent University document template for Typst. It is both a generic document
template ánd a library for more specialised UGent documents, like
[`sos-ugent-thesis`] and [`sos-ugent-ingproject`].

Follows the [UGent style guide][styleguide].
Any violation of those guidelines is a bug (please [report them](#community-and-contributions)).


## Features
There are a lot of features shared by all SOS-UGent templates implemented in
[the core library][SOS-features], where you can find the complete list.

The most important doc features are:
* Generic section rules for documents with a preface, main body and appendix
* UGent styled headings
* Good document defaults, based on recommendations in reference work
  * No justification

This package shares all functionality for more specialised documents, but can
certainly be [improved as a standalone template](#community-and-contributions).
See also our [(LaTeX) inspiration sources][MAIN-inspired] for possibilities.


## Getting Started
### (Option 1) From Typst Universe
Get the latest version _uploaded to the [Typst Universe repository][universe]_,
which not necessarily has the latest fixes or features.  
From the web app or from [Typst Universe][universe], click "Start from template"
to work online.  
Alternatively, [install Typst][typstinstall], create a local
copy of the template and compile the main file (`doc.typ`) by executing:
```sh
typst init @preview/sos-ugent-doc
cd sos-ugent-doc
typst watch doc.typ
```

### (Option 2) Using GNU Guix
[GNU Guix][guix] is a package manager with a focus on reproducibility.
Scientific results (including documents) should be as reproducible as possible,
for deterministic processes preferably bit-by-bit.
Much more often however, researchers cannot reproduce their computer-assisted
results after some years, let alone recompile their documents with an identical
look 🫥. Guix can help in both cases.

Since using Guix remains completely optional, all further instruction, resources
and elaborations can be found in the [`.guix/`]
map of the template. As part of the template, the files in `.guix` can be used
to get a reproducible document straight out-of-the-box. You also can combine
this with the latest fixes not available on the Universe.
When not used, the `.guix` folder can be safely removed.

### Fonts
[A lot of thought has gone into using fonts](LICENSES/FONTS.md). As the default
free font, Liberation Sans is used. For all Ghent University purposes, UGent
Panno Text can be selected (nonfree, **read the license remarks!**). In all cases,
however, [fonts cannot be packaged together with a Typst template][no-fonts].

We propose using `GNU Guix` for reproducibility, which includes automatic font
installation (see [option 2](#Option-2-using-gnu-guix)). You can of course still
manually upload the fonts in the web app or install them on your system (check
the [`fonts`] directory).


## Community and contributions
While some other templates building on this package are more ready-to-use,
this generic document template certainly can be improved!
It will only get better when UGent'ers like you contribute 😉.

How to contribute can be found on [the contributing page][CONTRIBUTING].
This includes filing a bug or an improvement proposal!

Find more info on [the main project page][MAIN].

### License & third-party assets
This software package is released under the [GNU GPL v3.0 License][GPLv3].
Some bundled assets are copyrighted by their respective owners.
See [fonts](LICENSES/FONTS.md), [logos](LICENSES/LOGOS.md) and [assets](LICENSES/ASSETS.md).
The `template` folder (barring the assets) is available under the [MIT-0
license][MIT0], thus requiring no attribution.



[`sos-ugent-thesis`]: https://typst.app/universe/package/sos-ugent-thesis
[`sos-ugent-ingproject`]: https://typst.app/universe/package/sos-ugent-ingproject

[SOS-features]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/sos-ugent-style#features
[MAIN]: https://codeberg.org/th1j5/typst-sos-ugent-style
[MAIN-inspired]: https://codeberg.org/th1j5/typst-sos-ugent-style#inspired-by
[CONTRIBUTING]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/docs/CONTRIBUTING.md

[guix]: https://guix.gnu.org
[guixb-bit-repr]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/guix-reproducible.svg
[guixb-packaged]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/guix-packaged.svg
[guixb-deployed]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/guix-deployed.svg
[GPLv3-badge]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/GPLv3.svg
[typst-template-badge]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/typst-template-v1.0.0.svg
[changelog-badge]: https://codeberg.org/th1j5/typst-sos-ugent-style/raw/tag/v1.0.0/shared/template/assets/badges/changelog.svg
[CHANGELOG.md]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/shared/CHANGELOG.md
[guix-repr-research]: https://guix.gnu.org/cookbook/en/guix-cookbook.html#Reproducible-Research
<!-- TODO: Revert to relative link template/.guix/README.md after https://codeberg.org/forgejo/forgejo/issues/14193 is fixed -->
[`.guix/`]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/shared/template/.guix/README.md
[`fonts`]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/fonts

[styleguide]: https://styleguide.ugent.be/

[universe]: https://typst.app/universe
[typstinstall]: https://typst.app/open-source/
[no-fonts]: https://forum.typst.app/t/where-should-template-fonts-be-placed/2094

[GPLv3]: https://www.gnu.org/licenses/gpl-3.0
[MIT0]: https://opensource.org/license/mit-0

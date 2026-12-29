# SOS-UGent-thesis
[![Typst template v1.0.0 badge][typst-template-badge]](#---)
[![License: GPL v3][GPLv3-badge]][GPLv3]
[![Changelog badge][changelog-badge]][CHANGELOG.md]
[![Guix Bit-reproducible badge][guixb-bit-repr]][guix-repr-research]
[![Guix packaged badge][guixb-packaged]](#---)
[![Guix deployed badge][guixb-deployed]](#---)

Ghent University master thesis template for Typst.

Follows the [UGent style guide][styleguide] and all faculty guidelines.
Any violation of those guidelines is a bug (please [report them](#community-and-contributions)).


## Features
There are a lot of features shared by all SOS-UGent templates implemented in
[the core library][SOS-features], where you can find the complete list.

The most important thesis features are:
* Localized for Dutch (Nederlands) and English.
* Select your faculty and get automatically the correct logos, colors and
  settings (if applicable, TODO[^facultybug]).
* Automatic front page generation
* Smart referencing beyond default Typst
* Lots of utilities! (check [the core library][SOS-features] and read
  the template content itself)


## Getting Started
### (Option 1) From Typst Universe
Get the latest version _uploaded to the [Typst Universe repository][universe]_,
which not necessarily has the latest fixes or features.  
From the web app or from [Typst Universe][universe], click "Start from template"
to work online.  
Alternatively, [install Typst][typstinstall], create a local
copy of the template and compile the main file (`thesis.typ`) by executing:
```sh
typst init @preview/sos-ugent-thesis
cd sos-ugent-thesis
typst watch thesis.typ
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


## Demo
<table>
  <tr>
    <td><picture>
      <!-- Fallback images? https://stackoverflow.com/a/42717106 -->
      <!-- <source id="imgMPPnl" srcset="examples/compiled/eduma-MPP-nl.png"/> -->
      <img alt="Example of a thesis title page. Dutch."   src="examples/compiled/eduma-MPP-nl.png"/>
    </picture></td>
    <td><picture>
      <img alt="Example of a thesis title page. English." src="examples/compiled/eduma-MPP-en.png"/>
    </picture></td>
  </tr>
</table>


## Usage
Documentation for utility functions(?).

TODO (Most options are mentioned under [features](#features) and/or explained in
the template itself.)


## Community and contributions
Did the template not work? Is something not to your liking? Could something be
better? Is the documentation unclear? File a bug or an improvement proposal!
This thesis template only gets better when students like you contribute 😉!

How to give feedback can be found on [the contributing page][CONTRIBUTING].

On the main project page, you can also find some examples on [how this template
is used][MAIN-used-in], the many projects that [inspired this][MAIN-inspiration]
and more!

### License & third-party assets
This software package is released under the [GNU GPL v3.0 License][GPLv3].
Some bundled assets are copyrighted by their respective owners.
See [fonts](LICENSES/FONTS.md), [logos](LICENSES/LOGOS.md) and [assets](LICENSES/ASSETS.md).
The `template` folder (barring the assets) is available under the [MIT-0
license][MIT0], thus requiring no attribution.



[^facultybug]: In order for this template to incorporate automatically all
    faculty specific settings, **you** need to check if all guidelines are
    fulfilled and write [a bug report](#community-and-contributions) if not.


[SOS-features]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/sos-ugent-style#features
[MAIN-used-in]: https://codeberg.org/th1j5/typst-sos-ugent-style#used-in
[MAIN-inspiration]: https://codeberg.org/th1j5/typst-sos-ugent-style#inspired-by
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
<!-- [`fonts`]: ../fonts/ -->
[`fonts`]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/fonts

[styleguide]: https://styleguide.ugent.be/

[universe]: https://typst.app/universe
[typstinstall]: https://typst.app/open-source/
[no-fonts]: https://forum.typst.app/t/where-should-template-fonts-be-placed/2094

[GPLv3]: https://www.gnu.org/licenses/gpl-3.0
[MIT0]: https://opensource.org/license/mit-0

# mythographer-5e

An unofficial [Typst](https://typst.app/) template for typesetting documents in the style of the fifth edition of Dungeons & Dragons: adventures, campaign books, supplements and compendiums, in the look of the 2024 core books (the default) or of the 2014 ones.

<p>
  <img src="https://raw.githubusercontent.com/mythographer-typ/mythographer-typ.github.io/main/docs/images/looks/2024.webp" alt="A page in the 2024 style" width="49%">
  <img src="https://raw.githubusercontent.com/mythographer-typ/mythographer-typ.github.io/main/docs/images/looks/2014.webp" alt="A page in the 2014 style" width="49%">
</p>

**Documentation: [mythographer-typ.github.io/mythographer-5e](https://mythographer-typ.github.io/mythographer-5e/latest/)**: a tutorial, how-to guides, the full reference and the changelog.

It was inspired by the work of the rpgTeX team on their [DND-5e-LaTeX-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template).

## Quick start

Start a project from the template:

```sh
typst init @preview/mythographer-5e:1.0.0
```

or use the package in your own document:

```typst
#import "@preview/mythographer-5e:1.0.0": *
#show: dnd-template

= The Drowned Bell
== The Lantern Marsh
#dnd-readaloud[Long after sunset, the marsh begins to glow.]
```

> [!NOTE]
> The template uses the fonts of the repository's [`fonts/`](https://github.com/mythographer-typ/mythographer-5e/tree/master/fonts) folder: install them, or pass them with `typst compile --font-path fonts`. See [Getting started](https://mythographer-typ.github.io/mythographer-5e/latest/getting-started/).

## What it does

- **Two styles**, 2024 and 2014, for the whole document or one part of it: headings, part and chapter openers, footers, tables, boxes, statblocks ([2014 and 2024 styles](https://mythographer-typ.github.io/mythographer-5e/latest/how-to/editions/)).
- **Components**: read-aloud text, sidebars, notes, drop caps, framed images with captions, map areas with references, spells, feats and items.
- **Monsters from 5etools JSON**, official or homebrew: 2014 and 2024 statblocks, copies and versions, summons, lair actions and regional effects, variants ([Monsters](https://mythographer-typ.github.io/mythographer-5e/latest/how-to/monsters/)). Spells, feats and items read 5etools entries too ([Spells, feats and items](https://mythographer-typ.github.io/mythographer-5e/latest/how-to/player-options/)). No game data is shipped: you bring your own files.
- **Front matter**: a cover and a credits page with the SRD and Fan Content notices ([Document](https://mythographer-typ.github.io/mythographer-5e/latest/how-to/document/)).
- **Everything is configurable**: one configuration dictionary, merged over the defaults; many keys take the arguments of Typst's own functions ([Configuration](https://mythographer-typ.github.io/mythographer-5e/latest/reference/configuration/)).
- **Themes**: ready-made looks and extra components in the companion package [mythographer-5e-themes](https://mythographer-typ.github.io/mythographer-5e/latest/how-to/themes/).

## Languages

Labels, generated texts and the statblocks follow the document's language (`lang`). The data itself (names, traits, actions) is shown as written.

<!-- l10n-table:start -->
| Language | Code | Translated | Progress |
| -------- | ---- | ---------- | -------- |
| English | `en` | 205/205 | 100% (reference) |
| Italiano | `it` | 202/205 | 98% |
| Português | `pt` | 202/205 | 98% |
<!-- l10n-table:end -->

Translations are welcome: see [Translations](https://mythographer-typ.github.io/mythographer-5e/latest/contributing/translations/).

## Versions

Semantic Versioning: a new `MAJOR` for breaking changes, `MINOR` for features, `PATCH` for fixes. The themes package has the same `MAJOR.MINOR` as this one. See [Versions](https://mythographer-typ.github.io/mythographer-5e/latest/versions/) and the [changelog](https://mythographer-typ.github.io/mythographer-5e/latest/changelog/).

## Contributing

Bug reports, fixes, components, translations and documentation are welcome. How the tests, the translations and the documentation work: [Contributing](https://mythographer-typ.github.io/mythographer-5e/latest/contributing/).

## License

- The package is under the MIT license ([`LICENSE`](LICENSE)).
- The template folder, [`template/`](template/) (what `typst init @preview/mythographer-5e` copies into a new project: `TheDarkTypst.typ` and its JSON files), is under **MIT No Attribution** ([`LICENSE-MIT-0`](LICENSE-MIT-0)): use, change and share your copy of it without restriction, without keeping any notice.
- Third-party code and assets keep their own terms: see [THIRD-PARTY.md](THIRD-PARTY.md) and Credits below.

This is unofficial Fan Content, not approved or endorsed by Wizards of the Coast. Dungeons & Dragons is a trademark of Wizards of the Coast LLC.

## Fonts

In the repository's [`fonts/`](https://github.com/mythographer-typ/mythographer-5e/tree/master/fonts) folder:

- [TeX Gyre Bonum](https://www.gust.org.pl/projects/e-foundry/tex-gyre)
- [Gillius ADF No2](https://ctan.org/tex-archive/fonts/gillius)
- [Royal Initialen](https://www.ctan.org/tex-archive/fonts/initials/)
- [Patrick Hand SC](https://fonts.google.com/specimen/Patrick+Hand+SC) (image captions)

The 2024 style also uses Libertinus Serif, which comes with Typst.

## Credits

- Background images (`assets/paper/default-2014.jpg`, and `default-2024.jpg`, the same paper recolored) from [Lost and Taken](https://lostandtaken.com/)
- Config injection inspired by [touying](https://github.com/touying-typ/touying)
- Monster renderer: JSON schema, data resolution and generated texts ported from [5etools](https://github.com/5etools-mirror-3/5etools-src) (MIT). SRD 5.1 / 5.2 material by Wizards of the Coast (CC-BY-4.0). See [THIRD-PARTY.md](THIRD-PARTY.md).

## Possibly useful packages

- [meander](https://typst.app/universe/package/meander/): segment pages and wrap content around images

## Similar projects

- [Owlbear](https://typst.app/universe/package/owlbear/)
- [Dragonling](https://typst.app/universe/package/dragonling/)
- [wenyuan-campaign](https://typst.app/universe/package/wenyuan-campaign/)

### Not similar, but related

- [5e-spellbooks](https://codeberg.org/boondoc/5e-spellbooks): Generate PDF reference tables and lists of spell descriptions for spellcasting characters made for the fifth edition of “that” tabletop roleplaying game.

## Thanks

To all the people who contributed directly or indirectly to this project!

- @boondoc - providing some regex used in the monster parsing

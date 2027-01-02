# D&D 5e Typst Template

This is a Typst template for typesetting documents in the style of the fifth edition of Dungeons & Dragons.
This package has been heavily inspired by the awesome work done by the _rpgTex_ team on their [DND-5e-LaTeX-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template).

## Features

- Color schemes, fonts, and layouts are close to the core books, in two styles: 2024 (the default) and 2014

> [!NOTE]
> Fonts need to be installed on the system to be correctly used. Instructions are in [Getting started](https://mythographer-typ.github.io/mythographer-5e/getting-started/).

## Quick Start

Before you begin, make sure you have installed the Typst environment and the default fonts. If not, you can use the [Web App](https://typst.app/) or the [Tinymist LSP extension](https://marketplace.visualstudio.com/items?itemName=myriad-dreamin.tinymist) for VSCode.

```typst
#import "@preview/mythographer-5e:0.0.1": *
#show: dnd-template
```

A more comprehensive example can be found in `TheDarkTypst.typ` and in the old Typst manual (`docs-typst/docs.typ`) where most of the core functionalities are covered.

### Good to know

- **Parts and chapters go outside containers.** A numbered `=` (part) or `==` (chapter) heading starts a new page, and Typst doesn't allow page breaks inside containers: inside `#columns(..)[..]` or `#block[..]` it fails with "pagebreaks are not allowed inside of containers". Write them before the `#columns(..)`. Lower levels (`===` and deeper) and all the `dnd-*` components work anywhere.
- **Short titles.** `== #flex-heading[A Very Long Chapter Title][Short Title]` shows the long title in the text and the short one in the outline and in the page footer. The footer label is a single line that grows from the page number towards the other side of the page, so long titles fit, but very long ones are best given a short form.

### Monsters from 5etools JSON

`dnd-monster` renders a 2024- or 2014-style statblock from a [5etools](https://github.com/5etools-mirror-3/5etools-src) monster (official or homebrew schema). The data isn't shipped with the template: pass your own files.

```typst
#let mm = json("bestiary-mm.json")
#dnd-monster(mm.monster.at(0))

#dnd-monster(
  monster,
  columns: 2,                                       // 1 to 3
  legendary-groups: json("legendarygroups.json"),   // lair actions, regional effects, mythic encounters
  bestiary: (json("bestiary-mm.json"), json("bestiary-vgm.json")), // bases of `_copy` monsters
  templates: json("template.json"),                 // for copies that use `_templates`
  summon-spell-level: 4,                            // scale a spell summon (`summonedBySpellLevel`)
  summon-class-level: 7,                            // scale a class summon (`summonedByClass`)
  lair: false,                                      // hide the lair sections (default: config)
  variants: false,                                  // hide variants / footer (default: config)
  version: "Brute",                                 // one of the monster's `_versions` (name or index)
  gender: "f",                                      // grammatical gender for generated texts (it: la/il, pt: a/o)
  style: 2024,                                      // 2014 or 2024 statblock (default: theme.monster.style)
  non-srd: json("non-srd.json"),                    // your non-SRD texts (default: theme.monster.non-srd)
)

// every version of a monster (e.g. summon forms), resolved
#for v in monster-versions(monster) { dnd-monster(v) }
```

- Monsters defined with `_copy` ("base monster + edits", common in later books and in homebrew) need the file that contains the base monster in `bestiary:`; without it you get an error naming the missing monster.
- `lair:` / `variants:` default to `theme.monster.show-lair` / `show-variants` in the config (both `true`).
- **2014 and 2024 statblocks**: the default `style: 2024` uses the 2024 Monster Manual layout (`style: 2014`, or `theme.monster.style: 2014` for the whole document, the 2014 one): AC and Initiative, the ability table with MOD and SAVE, Gear, a combined Immunities line, "CR 1/4 (XP 50; PB +2)", and section headings. Both styles are customized with the same `theme.monster` keys (or `config:` per call), merged over the chosen style's look; the 2024 defaults mimic the printed book.
- **Non-SRD content** isn't shipped: texts from books outside the SRD (for now the Monster Manual / Fizban's "Dragons as Innate Spellcasters" variant) come from your own file, passed with `non-srd:` or set once in `theme.monster.non-srd`. Its structure is in [`docs/non-srd.example.json`](https://github.com/mythographer-typ/mythographer-5e/blob/master/docs/non-srd.example.json). Without it, the generated parts are still shown.
- **Spells, feats and items** read 5etools entries too: `dnd-spell(data: spell)`, `dnd-feat(data: feat)`, `dnd-item(data: item)` generate the header lines (level and school, casting time, range, components, duration; prerequisites; type, rarity and attunement), with `style: 2014` or `2024`. Without `data:` they work as before.
- The JSON text (traits, actions, names in `{@tags}`) is shown as written: translating it is up to whoever provides the JSON. Labels, sizes, types, alignments and the generated texts follow the document language.

## Languages

Multiple languages are supported using [transl](https://github.com/mayconfmelo/transl).
Languages are referred to by [ISO 639-1](https://en.wikipedia.org/wiki/ISO_639).
Translations are used to correctly typeset class names, spell levels, and other D&D specific terms. The template is designed to be easily extended to support new languages, so if you want to contribute a translation, feel free to open a PR.

<!-- l10n-table:start -->
| Language | Code | Translated | Progress |
| -------- | ---- | ---------- | -------- |
| English | `en` | 205/205 | 100% (reference) |
| Italiano | `it` | 202/205 | 98% |
| Português | `pt` | 202/205 | 98% |
<!-- l10n-table:end -->

The table is generated by `scripts/l10n-sync.py`, so don't edit it by hand.

### Contributing translations

English (`lib/l10n/en.ftl`) is the reference: every other language must define every English message. You don't need to know every language to add a feature:

1. Add the new message to `en.ftl`, and to any other language you know.
2. Open your PR. For the languages you didn't translate, CI fills in the English text as a placeholder. After the merge, a bot commits those placeholders, each marked with `# l10n: untranslated`, and updates the table above.
3. Translators look for `# l10n: untranslated`, translate the message and delete the marker line.

To see the placeholders before you push, run `python3 scripts/l10n-sync.py` yourself, or enable the pre-commit hook once with `git config core.hooksPath .githooks`.

To add a new language, copy `en.ftl` to `<code>.ftl` ([ISO 639-1](https://en.wikipedia.org/wiki/ISO_639) code), translate what you can, and add the code to `supported-langs` in `lib/utils/lang.typ`. A message marked `# l10n: helper` in `en.ftl` is an internal helper: your language may restructure or omit it (see the contract at the top of the monster section of `en.ftl`).

## Custom Themes

The template supports custom themes: override the keys you want to change in the default config. See "Configuration" in the [documentation](https://mythographer-typ.github.io/mythographer-5e/).

## Running the tests

The tests use [tytanic](https://github.com/typst-community/tytanic) `0.4.1`, which embeds Typst 0.15.1. Install it once:

```sh
cargo binstall tytanic@0.4.1   # prebuilt binary
# or: cargo install tytanic@0.4.1 --locked
```

Then, from the repository root:

```sh
tt run --font-path fonts                      # run every test
tt run --font-path fonts utils/dice           # run one test
tt run --font-path fonts --no-compare         # compile only, skip image comparison
tt update --font-path fonts visual/spell      # regenerate a test's reference images
```

Always pass `--font-path fonts`: the references are rendered with the fonts in `fonts/` and without system fonts, so they are the same on every machine and in CI.

How the tests are organised (`tests/`):

- `utils/`, `config/`, `lang/`, `core/`, `template/`, `components/`, `area/`, `l10n/`: compile-only tests. They check behaviour with `assert`, plus tytanic's `catch` / `assert-panic` for expected errors, so they produce no images.
- `visual/`: reference tests. Each page is compared with the PNGs in its `ref/` folder. When a test fails, tytanic writes the new render to `out/` and the differences to `diff/` (both ignored by git).
- `helpers.typ`: shared helpers, e.g. `test-config` (a small page without background) and the `probe` / `count-probes` markers.
- `@template`: tytanic also compiles `template/TheDarkTypst.typ` automatically.

Adding a test:

```sh
tt new --compile-only --no-template components/my-test   # assertion test
tt new --no-template visual/my-test                      # reference test
```

After an intended rendering change, run `tt update` for the affected visual tests. Look at the new PNGs before committing them, since the references define what "correct" looks like.

CI (`.github/workflows/tests.yml`) runs the same tests on every push and pull request. When a test fails, the `out/` and `diff/` images are uploaded as an artifact of the run.

# License

- The package is under the MIT license ([`LICENSE`](LICENSE)).
- The template folder, [`template/`](template/) (what `typst init @preview/mythographer-5e` copies into a new project: `TheDarkTypst.typ` and its JSON files), is under **MIT No Attribution** ([`LICENSE-MIT-0`](LICENSE-MIT-0)): use, change and share your copy of it without restriction, without keeping any notice.
- Third-party code and assets keep their own terms: see [THIRD-PARTY.md](THIRD-PARTY.md) and Credits below.

# Fonts

They can be found in [/fonts](https://github.com/mythographer-typ/mythographer-5e/tree/master/fonts) folder of the repository.

- [Tex Gyre Bonum](https://www.gust.org.pl/projects/e-foundry/tex-gyre)
- [Gillius ADF No2](https://ctan.org/tex-archive/fonts/gillius)
- [Royal Initialen](https://www.ctan.org/tex-archive/fonts/initials/)
- [Patrick Hand SC](https://fonts.google.com/specimen/Patrick+Hand+SC) (image captions)

# Possibly useful packages

- [meander](https://typst.app/universe/package/meander/): segment pages and wrap content around images

# Credits

- Background images (`assets/paper/default-2014.jpg`, and `default-2024.jpg`, the same paper recolored) from [Lost and Taken](https://lostandtaken.com/)
- Config injection inspired by [touying](https://github.com/touying-typ/touying)
- Monster renderer: JSON schema, data resolution and generated texts ported from [5etools](https://github.com/5etools-mirror-3/5etools-src) (MIT). SRD 5.1 / 5.2 material by Wizards of the Coast (CC-BY-4.0). See [THIRD-PARTY.md](THIRD-PARTY.md).

# Similar Projects

- [Owlbear](https://typst.app/universe/package/owlbear/)
- [Dragonling](https://typst.app/universe/package/dragonling/)
- [wenyuan-campaign](https://typst.app/universe/package/wenyuan-campaign/)

## Not similar, but related projects

- [5e-spellbooks](https://codeberg.org/boondoc/5e-spellbooks): Generate PDF reference tables and lists of spell descriptions for spellcasting characters made for the fifth edition of “that” tabletop roleplaying game.

# Thanks

To all the people who contributed directly or indirectly to this project!

- @boondoc - providing some regex used in the monster parsing

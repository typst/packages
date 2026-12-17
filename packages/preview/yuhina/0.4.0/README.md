# yuhina

English | [繁體中文](README.zh-TW.md)

A shared typesetting base for Traditional Chinese documents in Taiwan, to be imported by [Typst](https://typst.app/) files. Compared with other Chinese typesetting packages, its distinguishing defaults are:

1. It prefers the fonts that ship with the Taiwanese edition of Windows (the most widely used operating system in Taiwan), such as PMingLiU (新細明體), DFKai-SB (標楷體) and Microsoft JhengHei (微軟正黑體), uses the built-in Songti TC and Heiti TC on macOS, and falls back to openly licensed fonts elsewhere.
2. Headings use the six-level numbering common in Taiwanese documents, "壹、一、(一)", and cross-references print the full heading path, e.g. "見壹、二、(三)".

It also provides inline styles, title and author blocks, and typesetting rules that can be applied one by one (page, paragraph, footnote, list, figure caption, and so on).

The name `yuhina` comes from the [Taiwan yuhina](https://en.wikipedia.org/wiki/Taiwan_yuhina) (冠羽鳳眉), a bird endemic to Taiwan. Its sister packages [bluemagpie](https://github.com/zhenhuang-tw/bluemagpie) (for lecture notes) and [flamegold](https://github.com/zhenhuang-tw/flamegold) (for legal writing) are both built on it.

## Quick start

```typ
#import "@preview/yuhina:0.4.0": *

#show: common-style.with(title: "文件標題", authors: "王小明")

#title-block("文件標題", authors: "王小明")

= 緒論 <intro>

本文的#keyword[重點]如下（@detail[見]）。

== 細節 <detail>

#inquote[行內引用以楷體呈現。]
```

See [`examples/basic.typ`](examples/basic.typ) for a complete example.

When compiling, add `--input USE_WIN=1` on Windows, `--input USE_MAC=1` on macOS or `--input USE_LINUX=1` on Linux to avoid a flood of missing-font warnings (see [Compile commands](#compile-commands)):

```powershell
typst compile file.typ --input USE_WIN=1
```

### Pitfalls when writing

- Do not break a Chinese sentence across lines in the source. Typst treats the line break as a space and prints "甲， 乙". The exception is footnote text under `footnote-style` (included in `common-style`): there, a line break right after a Chinese character or full-width punctuation mark produces no space, so several citations can be written one per line. This applies only at the top level of the footnote; line breaks inside elements such as `strong` or `emph` still produce spaces.
- Chinese text right after `@label` becomes part of the label name. Write `#ref(<label>)的` instead, or add a supplement after the label, such as `@label[見]`.

## Requirements

1. [Typst](https://github.com/typst/typst#installation) 0.15.0 or later.
2. Fonts: by default, the Windows/Office fonts Times New Roman, Arial, PMingLiU, DFKai-SB and Microsoft JhengHei UI are preferred. Missing fonts are replaced as described in [Font fallback](#font-fallback).

On the first compilation, Typst downloads this package and its dependency [`@preview/cuti`](https://typst.app/universe/package/cuti) automatically.

## Public API

`#import "@preview/yuhina:0.4.0": *` imports only the names listed below. Names not listed (helpers under `src/`, fallback font lists, and so on) are internal and may change at any time; do not rely on them.

### Typesetting rules

`common-style` applies every rule in the table below, in order. For finer control, apply them one by one instead. Each function is applied with `#show: function` or `#show: function.with(...)` and affects only the content after it.

| Function         | Purpose                                   | Parameters (defaults)                                        |
| ---------------- | ----------------------------------------- | ------------------------------------------------------------ |
| `document-style` | PDF title and authors                     | `title: ""`, `authors: ()`                                   |
| `page-style`     | Paper, margins, centered page number      | `paper: "a4"`, `margin: (x: 3cm, y: 2.5cm)`                  |
| `text-style`     | Fonts, language, CJK bold                 | `font: font-song`, `size: 12pt`                              |
| `par-style`      | Paragraphs                                | `first-line-indent: 0em`, `leading: 1.1em`, `spacing: 1.6em` |
| `quote-style`    | Block quotes                              | `font: font-kai`                                             |
| `list-style`     | Numbered and bulleted lists               | none                                                         |
| `figure-style`   | Figure captions                           | `font: font-kai`                                             |
| `footnote-style` | Footnotes                                 | `font: font-song`, `label-font: font-hei`, `size: none`, `line-height: none` |
| `heading-style`  | Heading numbering and appearance          | `font: font-hei`, `large: false`, `weight: "bold"`, `sizes: ()` (size per level, e.g. `(18pt, 14pt)`) |
| `ref-style`      | Cross-references                          | None                                                         |

Parameters of `common-style`:

| Parameter | Default | Description                                                                                      |
| --------- | ------- | ------------------------------------------------------------------------------------------------ |
| `title`   | `""`    | Title in the PDF metadata (not printed on the page; use `title-block` for the printed title)      |
| `authors` | `()`    | Authors in the PDF metadata, in the same format as for `title-block`                             |
| `large`   | `false` | Whether to add a top level "Ch. 1" above the other levels, for long documents split into chapters |
| `fonts`   | `(:)`   | Font overrides, see [Overriding fonts](#overriding-fonts)                                        |
| `page`, `text`, `par`, `footnote`, `heading` | `(:)` | Further parameters passed on to the rule of the same name (`page-style` and so on), see below |

The contents of the five dictionaries `page`, `text`, `par`, `footnote` and `heading` are passed unchanged to the rule of the same name, so the keys are that rule's parameters in the table above. Fonts are always set through `fonts` (except `label-font` for footnote markers, which goes in `footnote`), and `large` through `large`; any key that is not accepted is an error. For example, a first-line indent for papers, and footnote and heading sizes required by a journal:

```typ
#show: common-style.with(
  par: (first-line-indent: 2em, leading: 1.2em),
  footnote: (size: 9pt, line-height: 12pt),
  heading: (weight: "regular", sizes: (18pt, 14pt)),
  fonts: (hei: font-kai),
)
```

### Other names

| Name                                                           | Purpose                                                                                                                  |
| -------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `font-song`, `font-hei`, `font-kai`, `font-yuan`, `font-fsong` | Font lists: Song (serif), Hei (sans-serif), Kai (regular script), Yuan (rounded) and Fangsong                            |
| `keyword`                                                      | Inline emphasis (bold)                                                                                                   |
| `inquote`                                                      | Inline quotation (Kai by default; set another with the `font` parameter)                                                 |
| `hfn`                                                          | Footnote inside a heading, same parameters as `footnote`; prints nothing in the outline, see [Footnotes in headings](#footnotes-in-headings) |
| `title-block`                                                  | Centered title block with title, subtitle and authors; parameters `title-thanks`, `subtitle`, `authors`, `font`, `weight` |
| `normalize-authors`                                            | Turns authors given as a string, a single dictionary or an array into an array, for custom templates                    |
| `plain-links`                                                  | Removes link styling from the content after it; apply it after the outline so that the outline keeps its internal links |

An author can be a string or a dictionary with `name` and `thanks` (`thanks` is rendered as a footnote); several authors are given as an array mixing both:

```typ
#title-block(
  "文件標題",
  title-thanks: [本文為國立臺灣大學法律學系115學年度第1學期「弄春池生態專題研究」課程（授課教師：生工系共授）的學期報告初稿。],
  subtitle: "副標題",
  authors: ((name: "王小明", thanks: [國立臺灣大學法律學系碩士生，通訊作者。]), "李小華"),
)
```

### Heading numbering

| Level | Number    | With `large: true` |
| ----- | --------- | ------------------ |
| 1     | 壹、      | Ch. 1              |
| 2     | 一、      | 壹、               |
| 3     | (一)      | 一、               |
| 4     | 1.        | (一)               |
| 5     | (1)       | 1.                 |
| 6     | ①         | (1)                |
| 7     | no number | ①                  |

Top-level numbers beyond ten continue as "拾壹、", "貳拾、" and so on. Cross-references print the full path: `@label` gives "壹、二、(三)" and `@label[見]` gives "見壹、二、(三)". References to figures, bibliography entries and other targets are not affected.

A reference to a footnote prints "註" and the note's number: put the label right after the footnote (`#footnote[...]<fn-x>`, with no space, or the text gets an extra space), and `@fn-x` gives "註5" and `@fn-x[前揭註]` gives "前揭註5", linked to the note. The number follows the note's numbering, so an asterisk note gives "註**". The path follows the heading's own numbering: after `heading-style`, a heading renumbered with a string such as `set heading(numbering: "1.1")` is referenced in Typst's default format.

Level-1 headings are centered and the other levels are left-aligned; unnumbered headings, such as the outline and bibliography titles, follow the same rule. The space below a heading equals the paragraph spacing, so a heading followed directly by another heading (e.g. "壹、" right before "一、") is spaced the same as a heading followed by body text. The spacing is computed at the body text size in effect where `heading-style` is applied; when applying the rules one by one, apply it after `text-style` and `par-style`.

### Footnotes in headings

A heading is copied verbatim into the outline, so a plain `#footnote` in a heading makes the outline create a footnote of its own: it is printed again at the bottom of the page, and every footnote number after it is shifted. Use `hfn` for footnotes in headings. It takes the same arguments as `footnote` but prints nothing in the outline:

```typst
= 緒論#hfn[本章部分內容曾發表於……]
```

`hfn` relies on `heading-style` to know whether it is inside an outline (`common-style` includes it), so make sure `heading-style` is applied when applying the rules one by one. A custom `outline.entry` does not matter. Only `outline` is handled, though: if you reprint headings elsewhere, e.g. with `query(heading)` in a page header, avoid duplicating their footnotes yourself.

### Footnote size and line height

By default, `footnote-style` keeps Typst's footnote size and yuhina's line spacing. Journal styles often specify footnotes as a size plus a minimum line height, e.g. PMingLiU at 9pt with a 12pt minimum line height; pass `size` and `line-height` for that:

```typst
#show: footnote-style.with(size: 9pt, line-height: 12pt)
```

`line-height` is the distance between the baselines of adjacent lines; when it is set, consecutive footnotes are spaced by the same amount. A line with taller inline content, such as a superscript or an inline equation, still grows to fit it.

## Font fallback

macOS and Linux usually lack the Windows Chinese fonts above. macOS uses its built-in Songti TC and Heiti TC instead; Linux uses fallback fonts that you install yourself. Each font group (`font-song`, `font-hei`, `font-kai`, `font-yuan`, `font-fsong`) is a list in order of priority, and Typst picks, glyph by glyph, the first installed font that has the glyph. Missing fonts are skipped, but each missing family causes an `unknown font family` warning (the output is unaffected; see [Compile commands](#compile-commands) to avoid the warnings). On a system without the preferred fonts, the fallbacks apply in this order:

| Use                             | Preferred (Windows/Office)                       | Next (macOS)                                  | Fallback                                                                                                                         |
| ------------------------------- | ------------------------------------------------ | --------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| Body text (Song)                | Times New Roman, PMingLiU                        | Songti TC                                     | Libertinus Serif (bundled with Typst); Noto Serif CJK TC, Source Han Serif TC, Noto Serif TC                                     |
| Headings (Hei)                  | Arial, Microsoft JhengHei UI                     | Heiti TC                                      | Libertinus Sans; Noto Sans CJK TC, Source Han Sans TC, Noto Sans TC                                                              |
| Quotes and captions (Kai)       | Times New Roman, DFKai-SB                        | BiauKaiTC (download it in Font Book)          | Latin as for Song; TW-MOE-Std-Kai (教育部標準楷書), TW-Kai (全字庫正楷體), LXGW WenKai TC; if none is installed, Song |
| Rounded and Fangsong            | TaiwanPearl, Zhuque Fangsong (install yourself)  | Rounded as Hei; Fangsong as Song              | Rounded: the Hei fallbacks; Fangsong: the Song fallbacks                                                                         |

Times New Roman and Arial are also built into macOS, so Latin letters and digits on macOS match Windows.

Notes:

- Fallback fonts must be installed by you. We recommend Noto Serif/Sans CJK TC and Libertinus Sans from the [Libertinus](https://github.com/alerque/libertinus) family; Libertinus Serif, the Latin Song fallback, is bundled with Typst. **Install the TC (Traditional Chinese) versions**: if only the JP, SC or other regional versions are installed, Typst may use them, and the same character will take glyph shapes that differ from Taiwanese usage.
- Latin fonts come before CJK fonts in each list, so Latin letters and digits are set in Libertinus Serif (Song) or Libertinus Sans (Hei), and Chinese characters and full-width punctuation in the CJK font. Without Libertinus Sans, Latin letters and digits in Hei fall back to the Latin glyphs of the CJK sans-serif font. Libertinus Sans and Arial have different widths, so line breaks and page counts after fallback may differ from those on Windows.
- Bold: `text-style` decides whether to apply [cuti](https://typst.app/universe/package/cuti) fake bold from the first CJK font in the list, not from the font actually used. In the default lists the first CJK font is PMingLiU or a similar font without a bold face, so when the text falls back to a font with a real bold face, such as Noto, fake bold is still added on top and bold text comes out slightly heavier. With `USE_MAC=1`, the first CJK Song font is Songti TC, which has a real bold face, so it is used; Heiti TC has only Light and Medium and BiauKaiTC a single weight, so they still get fake bold. For precise control, define your own font list (see [Overriding fonts](#overriding-fonts)) with the CJK font you want in the first CJK position.
- The fallback lists are based on the family names common on each platform; not every platform has been tested. If your fonts have different names, define your own list or open an issue in the repository.

### Compile commands

Typst has no setting to silence `unknown font family` warnings, and a document cannot query which fonts are installed, so the user has to state the environment at compile time (an approach taken from a [discussion on the Typst forum](https://forum.typst.app/t/is-it-possible-to-suppress-the-warning-about-noto-cjk-source-han-duality/2207)). Add `--input` for your operating system:

```powershell
# Windows
typst c file.typ --input USE_WIN=1
typst w file.typ --input USE_WIN=1
```

```sh
# macOS
typst c file.typ --input USE_MAC=1
typst w file.typ --input USE_MAC=1
```

```sh
# Linux
typst c file.typ --input USE_LINUX=1
typst w file.typ --input USE_LINUX=1
```

The flag value can be `1` or `true` (`0` and `false` mean unset); any other value is an error. Without any flag, the full lists above are kept (with warnings for missing fonts); setting more than one is an error. The fonts used in each mode are:

| Use                       | `USE_WIN=1`                                   | `USE_MAC=1`                                             | `USE_LINUX=1`                                       |
| ------------------------- | --------------------------------------------- | ------------------------------------------------------- | --------------------------------------------------- |
| Body text (Song)          | Times New Roman, PMingLiU, Libertinus Serif   | Times New Roman, Songti TC, Libertinus Serif            | Libertinus Serif, Noto Serif CJK TC                 |
| Headings (Hei)            | Arial, Microsoft JhengHei UI                  | Arial, Heiti TC                                         | Libertinus Sans, Noto Sans CJK TC                   |
| Quotes and captions (Kai) | Times New Roman, DFKai-SB, Libertinus Serif   | Times New Roman, BiauKaiTC, Libertinus Serif, Songti TC | Libertinus Serif, TW-MOE-Std-Kai, Noto Serif CJK TC |
| Rounded and Fangsong      | Preferred font (install yourself), then as Hei or Song | Preferred font (install yourself), then as Hei or Song | Preferred font (install yourself), then as Hei or Song |

Libertinus Serif is bundled with Typst and never causes a warning, so every mode keeps it. These settings also apply to every template that imports yuhina, such as flamegold and bluemagpie.

Notes:

- The operating system is not detected automatically; you must add the flag yourself. Using `USE_LINUX` on Windows, or `USE_WIN` on Linux, leaves no usable fallback because the fonts are missing.
- BiauKaiTC, the Kai font for `USE_MAC=1`, is not preinstalled. Open Font Book, search for "BiauKai" and download it. Until then, you get one warning and Kai text is set in Songti TC. After downloading, run `typst fonts | grep -i -E "biaukai|songti|heiti"` in Terminal to check that Typst finds all three fonts.
- `USE_MAC=1` does not use PingFang TC: since macOS 15, the built-in PingFang is stored in Apple's own hvgl format, which Typst cannot read, and the standard-format version that Font Book offered for download is gone in macOS 26.
- The same document uses different Chinese fonts on Windows and macOS (PMingLiU and Songti TC differ in widths and glyphs), so line breaks and page counts may differ. When several people work on one document, each can preview locally, and one person compiles the final version.
- `USE_LINUX=1` assumes that Libertinus Sans, Noto Serif CJK TC, Noto Sans CJK TC and TW-MOE-Std-Kai are installed (preferably the TC versions, see above). Missing fonts still cause warnings, and no other fallback is tried. If you installed Source Han, TW-Kai or similar fonts instead, do not set the flag, or define your own lists with the `fonts` parameter of `common-style`.
- Every mode drops the font-level fallback for missing glyphs: for example, a character missing from PMingLiU is no longer taken from Noto. Typst also has a global fallback that does not follow the lists, but this project has not verified its results for rare characters; please check them yourself.
- The preferred Rounded and Fangsong fonts (TaiwanPearl, Zhuque Fangsong) always have to be installed by you; using `font-yuan` or `font-fsong` without them still causes warnings.
- Lists you define with the `fonts` parameter of `common-style` or the `font` parameter of the individual style functions are not affected.
- Live previews in editors such as tinymist need the same `--input` in their own settings, or the preview still shows the warnings. See "Editor settings" below.
- The Typst web app is not covered here; its warnings can be dismissed in the interface.

#### Editor settings

For previews in [tinymist](https://github.com/Myriad-Dreamin/tinymist), pass the flag in its `typstExtraArgs`. The examples use Windows; on macOS or Linux use `USE_MAC=1` or `USE_LINUX=1`. Restart the language server after changing the setting.

Zed (`settings.json`):

```json
{
  "lsp": {
    "tinymist": {
      "initialization_options": {
        "typstExtraArgs": ["--input", "USE_WIN=1"]
      }
    }
  }
}
```

VS Code (`settings.json`):

```json
{
  "tinymist.typstExtraArgs": ["--input", "USE_WIN=1"]
}
```

`settings.json` can be your user settings or a file in the project folder (`.zed/settings.json` in Zed, `.vscode/settings.json` in VS Code). When people on different operating systems share a project, put the flag in each person's user settings rather than in a settings file committed to the project.

### Optional fonts: Rounded and Fangsong

`font-yuan` (Rounded) and `font-fsong` (Fangsong) use fonts that do not come with the operating system; you need to obtain them yourself. Without them, the Hei or Song fallbacks in the table above are used. This package does not include any fonts, and the font licenses are independent of this package's MIT license. The information below is summarized from each project page (November 2026); the project pages and the license files shipped with the fonts prevail.

| Font                                                              | Name in the list                      | License                                                                                                         | How to get it                                                                       | Notes                                                                                                                                                                                                       |
| ----------------------------------------------------------------- | ------------------------------------- | --------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [TaiwanPearl 台灣圓體](https://github.com/max32002/TaiwanPearl)   | `TaiwanPearl`                         | SIL Open Font License 1.1; free for commercial use                                                              | Download the ZIP from the project page, or the font files from its `ttf` folder, and install them | Glyphs derived from Source Han Sans and Kosugi Maru; the author notes that it is not a professional font and some symbols or rare characters may be missing. The page mentions only Regular and says nothing about bold, so bold uses fake bold |
| [Zhuque Fangsong 朱雀仿宋](https://github.com/TrionesType/zhuque) | `Zhuque Fangsong (technical preview)` | SIL Open Font License 1.1; free for commercial use, copying and redistribution, but may not be sold by itself, modified or not | From the Releases of the project page (an AtomGit mirror is also listed there)     | The page does not say whether the glyphs follow Taiwanese standards; check before use                                                                                                                       |

OFL 1.1 allows using the fonts in documents and distributing the resulting PDFs. Redistributing the font files themselves must follow the license, including shipping the license file and not selling the fonts by themselves.

**The Zhuque Fangsong family name**: `Zhuque Fangsong (technical preview)`, used by `font-fsong`, is the family name of the preview release. The upstream project page says the stable release is not out yet. If the stable release uses another family name, `font-fsong` will not find it and will use the fallbacks. This package will update the list in a new version; until then, if you have installed the stable release, define your own list:

```typ
#let my-fsong = ("正式版的家族名稱", ..font-fsong)
#text(font: my-fsong)[仿宋文字]
```

### Overriding fonts

The `fonts` parameter of `common-style` overrides fonts. Its keys are `song` (body text and footnotes), `hei` (headings and footnote numbers) and `kai` (block quotes and captions), and its values are font lists; keys not given keep their defaults. Any other key is an error, so that a typo does not silently do nothing.

```typ
// 完全自訂：只使用指定的字型
#show: common-style.with(
  fonts: (song: ("Libertinus Serif", "Noto Serif CJK TC")),
)

// 保留預設的降級順序，只在最前面加上自己的字型
#show: common-style.with(
  fonts: (hei: ("My Sans", ..font-hei)),
)
```

The first example uses only the given fonts; the second keeps the default fallback order and adds a font in front.

`title-block` and `inquote` are not covered by `common-style`; set their fonts with the `font` parameter, e.g. `#title-block("標題", font: font-song)` or `#inquote(font: font-song)[文字]`. `title-block` is bold Hei by default, and its `weight` parameter changes the weight, e.g. regular Kai: `#title-block("標題", font: font-kai, weight: "regular")`. The individual style functions (`text-style`, `heading-style`, and so on) have their own `font` parameter.

When you define a complete list, put the CJK font you want in the first CJK position, because the bold detection (see above) looks at it.

## Versioning

This package follows [Semantic Versioning 2.0.0](https://semver.org/). The public API consists of the names listed under [Public API](#public-api) and their parameters.

- Before 1.0.0: breaking changes (removing or renaming a public name, changing a parameter or a default output) and backward-compatible new features both bump the minor version (e.g. 0.1.0 → 0.2.0); bug fixes bump the patch version (e.g. 0.1.0 → 0.1.1).
- From 1.0.0 on: breaking changes bump the major version, new features the minor version, and bug fixes the patch version.

See the [CHANGELOG](CHANGELOG.md) for the changes in each version.

## Development

### Installing as a local package

To work on this package before a new version is published, install it as a local package. Typst looks for local packages in `%APPDATA%\typst\packages\local\<name>\<version>`; create a directory junction there that points to this repository, so that changes in the repository take effect without copying:

```powershell
$pkg = "$env:APPDATA\typst\packages\local\yuhina\0.4.0"
New-Item -ItemType Directory -Force (Split-Path $pkg) | Out-Null
New-Item -ItemType Junction -Path $pkg -Target (Resolve-Path .)
```

Run this in the repository root; creating a junction does not require administrator rights. Then import with `#import "@local/yuhina:0.4.0": *`. The path contains the version number, so create a new junction after each version bump.

### Tests

Tests use [tytanic](https://github.com/typst-community/tytanic) (0.4.1, which bundles Typst 0.15.1):

```powershell
tt run              # run all tests
tt update footnote  # update the reference image after checking the output
```

When public names are added or removed, also update `tests/api/test.typ`, both READMEs and the CHANGELOG.

## License

This package is released under the [MIT](LICENSE) license. Fonts are not included in this package; see [Optional fonts](#optional-fonts-rounded-and-fangsong) for their licenses.

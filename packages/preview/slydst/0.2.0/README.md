# Slydst

Create slides in Typst: make a `#title`, then a `= Section` or a `== Slide`, and `#pause` whenever you want.

<kbd><img src="svg/example-01.svg" width="260" alt="Title slide"></kbd> <kbd><img src="svg/example-02.svg" width="260" alt="Outline slide"></kbd> <kbd><img src="svg/example-05.svg" width="260" alt="Slide with a code block"></kbd>
<kbd><img src="svg/example-11.svg" width="260" alt="Section slide"></kbd> <kbd><img src="svg/example-12.svg" width="260" alt="Slide with a definition, a theorem and a remark"></kbd> <kbd><img src="svg/example-15.svg" width="260" alt="Standout slide"></kbd>

## Getting started

```typst no-run
#import "@preview/slydst:0.2.0": *

#show: slides.with(
  title: "Slydst: Slides in Typst",
  subtitle: "A Simple Package",
  authors: "Gaspard Lambrechts",
  date: none,
)

#title()

== Outline

#outline()

= Section

== Slide

#figure(
  image("figure.png", width: 100%),
  caption: "Caption",
)

#v(1fr)

#lorem(20)

#standout[Questions?]
```

- `#title()` makes the title slide from the `title`, `subtitle`, `date` and `authors` arguments of `slides`.
- Alternatively, `#title[...]` makes a title slide from the provided content.
- `= Section` makes a section slide.
- `== Slide` makes a slide with this title, which continues on the next page when it is too long.
- `#standout[Questions?]` makes a standout slide, whose color can be changed with the `fill` argument.
- Everything else is standard Typst, such as `#v(1fr)` to fill the remaining space.

You can also start from the template, with `typst init @preview/slydst` or by [selecting the Slydst template](https://typst.app/universe/package/slydst).

## Subslides

<kbd><img src="svg/example-08.svg" width="260" alt="First subslide"></kbd> <kbd><img src="svg/example-09.svg" width="260" alt="Second subslide"></kbd> <kbd><img src="svg/example-10.svg" width="260" alt="Third subslide"></kbd>

```typst no-run
- Write slides using standard Typst headings.
  - `= Section` makes a section and `== Title` makes a slide.
#pause
- Reveal them step by step.
  - `#pause` hides what follows.
  - `#reveal` and `#insert` show content on given subslides.
#pause
- Print them as handouts, with `handout: true`.
```

- `#pause` hides what follows until the next subslide.
- `#reveal(when)[...]` shows on given subslides only, such as `2`, `(1, 3)`, `"2-"`, `"-3"` or `"1, 3-4"`.
- `#insert(when)[...]` behaves similarly, but takes no space when its content is absent.

To share or print, `handout: true` deactivates subslides and keeps only the completed slides.

<details>
<summary>Details</summary>

- **Gray mode.** To gray what is not shown yet instead of hiding it, use `hidden: text.with(fill: silver)`, or any function that keeps the layout. Only text can be grayed, as Typst cannot make images and fills transparent.
- **Long slides.** A slide with subslides can continue on several pages. A subslide step only shows the pages it is changing, but it can return to an earlier page because of a `reveal` or a `insert`. Slydst breaks these pages itself between elements, list items, words, and table or grid rows. Using `handout: true` breaks at the same places. Unlike Typst, it never splits a word, a code block or a breakable block, but moves it to the next page.
- **Counters.** Custom counters that are stepped in slides with subslides must be listed in `counters`.
- **Limitations.** `pause`, `reveal` and `insert` work inside blocks, lists, tables, figures, equations and most other elements, but not inside `context`, show rules, or titles. Wrap such content as a whole in `reveal` or `insert` instead.

</details>

## Blocks

<kbd><img src="svg/example-12.svg" width="260" alt="Slide with a definition, a theorem and a remark"></kbd>

```typst no-run
#theorem(title: "Bayes")[
  $ P(A | B) = (P(B | A) P(A)) / P(B). $
] <bayes>

@bayes turns the prior into the posterior.
```

`definition`, `theorem`, `lemma`, `corollary`, `proposition`, `conjecture`, `remark`, `example`, `exercise`, `algorithm`, `assumption` and `hypothesis` make numbered blocks that can be referenced, and `frame` makes an unnumbered one. All take a `title`, `fill-header`, `fill-body` and `radius`.

Other kinds of numbered blocks are made with `kind`, such as `#let observation = frame.with(kind: "Observation")`.

## Options

| Argument | Default | Description |
| --- | --- | --- |
| `title`, `subtitle`, `date`, `authors` | `none` | Content of the title slide. `authors` can be an array. |
| `layout` | `"medium"` | Size of the slides: `"small"`, `"medium"` or `"large"`. |
| `ratio` | `4/3` | Width to height ratio, such as `16/9`. |
| `color` | `default-color` | Color of the titles. The constant `default-color` is `blue.darken(40%)`. |
| `numbering` | `"1/1"` | Numbering of the slides in the footer, such as `"1"`, or `none`. A second number is the total. |
| `subnumbering` | `none` | Numbering in the title of a slide that overflows on several pages (or is broken with `#pagebreak()`), such as `"(i)"` or `"(1/1)"`. |
| `outline` | `false` | Whether to show the current section in the footer, or the title before the first section. |
| `handout` | `false` | Whether to keep only the completed subslides. |
| `hidden` | `hide` | Function applied to what is not shown yet. |
| `counters` | `()` | Custom counters stepped in slides with subslides. |

Upgrading from 0.1? See the [changelog](CHANGELOG.md).

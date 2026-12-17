![Diatypst Logo (Dark)](./screenshots/wide_dark.png)

# diatypst

*easy slides in typst*

Features:

- easy delimiter for slides and sections (just use headings)
- sensible styling
- dot counter in upper right corner (like LaTeX beamer)
- adjustable color-theme
- default show rules for terms, code, lists, ... that match color-theme

---

 [Typst Universe](https://typst.app/universe/package/diatypst/) | [GitHub](https://github.com/skriptum/Diatypst) | [Documentation](https://mdwm.org/diatypst/)

> if you like *diatypst*, consider giving it a star on GitHub ⭐

---

Here is an example of a *diatypst* presentation

| Title Slide                                     | Section                                             |
| ----------------------------------------------- | --------------------------------------------------- |
| ![Default Title Slide](screenshots/Example-Title.png) | ![Default Section Slide](screenshots/Example-Section.png) |

| Content (Normal Theme)                          | Content (Full Theme)                                        |
| ----------------------------------------------- | ----------------------------------------------------------- |
| ![A content slide with the Normal Theme applied](screenshots/Example-Slide.png) | ![A content slide with the Full Theme applied](./screenshots/Full-Example-Slide.png) |

These example slides and a usage guide are available in the `example` Folder on GitHub as a [.typ file](https://github.com/skriptum/diatypst/blob/b879ed5446bced5ea136d533dd5b31123e875ca1/example/example.typ) and a compiled PDF ([normal Theme](https://raw.githubusercontent.com/skriptum/diatypst/b879ed5446bced5ea136d533dd5b31123e875ca1/example/example.pdf), [full Theme](https://raw.githubusercontent.com/skriptum/diatypst/b879ed5446bced5ea136d533dd5b31123e875ca1/example/example_full.pdf)). 

*The Full Theme more closely resembles a Beamer Theme, while the normal theme is a bit simpler (without being boring)*

## Usage

To start a presentation, initialize it in your typst document:

```typst
#import "@preview/diatypst:0.11.0": *
#show: slides.with(
  title: "Diatypst", // Required
  subtitle: "easy slides in typst",
  date: "01.07.2024",
  authors: ("John Doe"),
)
...
```

Then, insert your content.

- Level-one headings corresponds to new sections.
- Level-two headings corresponds to new slides.
- or manually create a new slide with a `#pagebreak()`

```typst
...

= First Section

== First Slide

#lorem(20)
```

*diatypst* is also available on the [Typst Universe](https://typst.app/universe/package/diatypst) for easy importing into a project on typst.app

## Options

all available Options to initialize the template with

**Basics**

| Keyword       | Description                                                  | Default              |
| ------------- | ------------------------------------------------------------ | -------------------- |
| *title*    | Title of your Presentation, visible also in footer | `none` but required! |
| *subtitle* | Subtitle, also visible in footer                   | `none`               |
| *date*     | a normal string presenting your date              | `none`               |
| *authors*  | either string or array of strings                  | `none`               |
| *logo* | logo file to display on the first slide | `none` |

**Styling**

| Keyword       | Description                                                  | Default            |
| ------------- | ------------------------------------------------------------ | ------------------ |
| *layout*      | one of "small", "medium", "large", adjusts sizing of the elements on the slides | `"medium"`         |
| *ratio*       | aspect ratio of the slides, e.g 16/9                         | `4/3`              |
| *title-color* | Color to base the Elements of the Presentation on            | `blue.darken(50%)` |
| *bg-color*    | Background color of the slides, can be any color             | `white`            |
| *theme*       | slide theme, either "normal" or "full"                       | `"normal"`         |

**Slide Components**

| Keyword       | Description                                                  | Default              |
| ------------- | ------------------------------------------------------------ | -------------------- |
| *count*       | page counter style, either "dot", "number", "dot-section", or `none` | `"dot"`              |
| *toc*         | whether to display the table of contents                     | `true`               |
| *heading-numbering* | numbering of headings in toc | "1.a" |
| *slide-numbering* | numbering of continuation slides | "(i)" |
| *footer*      | whether to display the footer at the bottom                  | `true`               |
| *footer-title*| custom text in the footer title (left)                       | same as *title*      |
| *footer-subtitle*| custom text in the footer subtitle (right)                | same as *subtitle*   |
| *first-slide* | whether to include the default title slide                   | `true` |


Notes: 

- *count* refers to the counter in the top right corner of the slides.
  - `"dot"` is the normal one,
  - `"dot-section"` is preferred for long presentations, as it only displays dots for the slides in the current section
  - `"number"` displays a simple page number (e.g `7 / 11`)
- *title-color:* its advisable to choose a darker color (you can always darken a color in typst, e.g `rgb("#ff851b").darken(50%)`) as its supposed to contrast with the background


### Custom Title Slide

For many presentations, it is quite useful to be able to control the appearance of the first slide. diatypst therefore has the option to disable the default title slide (`first-slide: false`) and allow users to create their own. This is a bit more complicated, but gives you more freedom to include logos etc.

**Note:** if you only want to add a logo, use the `logo` option!

To do that, you have to add your custom slide before calling `slides.with`. You need to also adjust the sizing of your custom slide to the ratio and layout you chose. 

```typst
#import "@preview/diatypst:0.11.0": *

#set page(
  footer: none, header: none, margin: 0cm,
  height: 10.5cm, // height is either 9cm, 10.5cm or 12cm
  width: 4/3*10.5cm, // width is your height * your ratio
)

// Custom Title Slide Content goes here

#show: slides.with(
  ...,
  first-slide: false,
  ...
```

A more thorough explanation with examples is in the [Docs](https://mdwm.org/diatypst/guides/first-slide.html).

## Default Styling

diatypst also comes with some sensible default styling for common elements in presentations (tables, lists,  references, etc):

![Examples of default styling](./screenshots/example_styling.png)

See [the docs](https://mdwm.org/diatypst/styling.html) for more information on how to create these.

## Quarto

This template is also available as a [Quarto](https://quarto.org/) extension, for an easy alternative to the beamer presentation. To use it, add it to your project with the following command:

```bash
quarto add skriptum/diatypst/diaquarto
```

Then, create a qmd file with the following YAML frontmatter:

```yaml
title: "Untitled"
...
format:
  diaquarto-typst:
    layout: medium # small, medium, large
    ratio: 16/9 # any ratio possible
    title-color: "013220" # Any Hex code for the title color (without #)
```

All of the options available in the Typst template are also available in the Quarto extension. For a deeper dive of the Quarto extension, see the [Docs](https://mdwm.org/diatypst/quarto.html).

## Inspiration

this template is inspired by [slydst](https://github.com/glambrechts/slydst), and takes part of the code from it. If you want simpler slides, look here!

The word *Diatypst* is inspired by the ease of use of a [**Dia**-projektor](https://de.wikipedia.org/wiki/Diaprojektor) (German for Slide Projector, left) and the [Diatype](https://en.wikipedia.org/wiki/Diatype_(machine)) (right)

![Diaprojektor and Diatype](./screenshots/explanation.png)

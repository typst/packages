# The `rubber-article` Package

[![Dynamic TOML Badge](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fnpikall%2Frubber-article%2Frefs%2Fheads%2Fmain%2Ftypst.toml&query=%24.package.version&prefix=v&logo=typst&label=template&color=239DAD)](https://typst.app/universe/package/rubber-article)
[![MIT License](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![Test Status](https://github.com/npikall/rubber-article/actions/workflows/ci.yml/badge.svg)](https://github.com/npikall/rubber-article/actions/workflows/ci.yml)
[![User Manual](https://img.shields.io/badge/doc-docs.pdf-mediumpurple)](https://github.com/npikall/rubber-article/releases/latest/download/docs.pdf)

<!-- <div align="center">Version 0.5.3</div> -->

This template is an opinionated reinterpretation of the classic `article` LaTeX class in Typst.
It is designed to be used for writing articles, papers, and other documents. It is a good
starting point for people transitioning from LaTeX to typst or students starting with academic writing.

## Getting Started

You can use this template in the Typst web app by clicking **Start from template** on the dashboard and searching for `rubber-article`.
Alternatively, you can use the CLI to kick this project off using the command

```bash
typst init @preview/rubber-article
```

This will create a new Typst project in the current directory with the `rubber-article` template, with some example content, applied.

The following code snippet shows the minimal example of how to use the template.

```typ
#import "@preview/rubber-article:0.5.3": *

#show: article

#maketitle(
  title: "The Title of the Paper",
  authors: ("Authors Name",),
  date: "September 2024",
)
```

To show affiliations and emails, create the authors with the `author` function. You can mix them with plain strings.

```typ ignore
#maketitle(
  title: "The Title of the Paper",
  authors: (
    author("John Doe", affiliations: "University XYZ", email: "john.doe@mail.com"),
    author("Jane Doe", affiliations: ("Institute A", "Institute B")),
    "Plain Name",
  ),
)
```

A dictionary with the keys `name`, `affiliations` and `email` works as well.

It shall be noted here, that this is not an exact copy, but rather a very close reinterpretation, since typst is quite different to work with. Additionally some features, that have not been present in the original `article` class, have been added to this template. For example the `header-line` has been added, which in LaTeX would have needed the package `fancyhdr`.
Also worth a mention is that the default paper size in Typst is the A4 format, while in the original the US Letter format is used.

In order to recreate the original `article` class, use the following settings.

```typ
#import "@preview/rubber-article:0.5.3": *

#show: article.with(
  page-margins: 1.75in,
  page-paper: "us-letter",
)
```

## Further Functionality

The template provides a few more functions and parameters to customize the document.
For an indepth look into the functionality checkout the [guide].

For now here are a few of the most important parameters of the main function.

```typ
#import "@preview/rubber-article:0.5.3": *

#show: article.with(
  cols:2,
  eq-chapterwise:true,
  eq-numbering: "(1.1)",
  fig-caption-width: 70%,
  header-display: true,
  header-title: "Document Title",
  heading-numbering: "1.1",
  lang: "de",
  page-margins: 1.75in,
  page-numbering: "1",
  page-paper: "us-letter",
)
```

Some features are not from the original LaTeX article class, but have been added, as they have been deemed useful or nice to have. An example would be the built-in header, which displays the Documents title and the current chapter name.

## Contributing

Feel free to open an issue or a pull request in the [repository].
Questions, suggestions and feature requests are always welcome.

## Local Installation

You only need a local installation for development, for example to try out unreleased changes in your own
documents before they are published. To just use the template, import it from the `@preview` namespace.

To install this template locally, install [gotpm] and run

```bash
gotpm install -r github.com/npikall/rubber-article
```

This installs the newest release. To install your working copy, clone the [repository] and run
`gotpm install` in it.

The template can then be imported with

```typ ignore
#import "@local/rubber-article:0.5.3"
```

To install the package in the preview namespace, add `-n preview` to the command.

[gotpm]: https://github.com/npikall/gotpm
[guide]: https://github.com/npikall/rubber-article/releases/latest/download/docs.pdf
[repository]: https://github.com/npikall/rubber-article

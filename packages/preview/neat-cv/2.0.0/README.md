<h1 align="center">neat-cv</h1>

<p align="center">
<a href="https://typst.app/universe/package/neat-cv"><img src="https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Ftypst.app%2Funiverse%2Fpackage%2Fneat-cv&query=%2Fhtml%2Fbody%2Fdiv%2Fmain%2Fdiv%5B2%5D%2Faside%2Fsection%5B2%5D%2Fdl%2Fdd%5B3%5D&logo=typst&label=Universe&color=%23239DAE&style=flat-square" alt="Typst Package"/></a>
<a href="https://github.com/dialvarezs/neat-cv/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/dialvarezs/neat-cv/ci.yml?style=flat-square" alt="CI Status"/></a>
<img src="https://img.shields.io/github/license/dialvarezs/neat-cv?style=flat-square" alt="Package License"/>
<a href="https://github.com/dialvarezs/neat-cv/stargazers"><img src="https://img.shields.io/github/stars/dialvarezs/neat-cv?style=flat-square" alt="GitHub Stars"/></a>
</p>

<p align="center">
A modern and elegant CV template for Typst, inspired by <a href="https://github.com/posquit0/Awesome-CV">Awesome CV</a> and <a href="https://github.com/latex-ninja/simple-hipstercv">simple-hipstercv</a>.
</p>

## Features

- Flexible per-page layout: full sidebar, thin decorative sidebar, or full-width
- Cover letter template
- Customizable accent color and fonts
- Publication list generated from Hayagriva YAML, grouped by year, with author highlighting
- Level bars for languages and skills
- Item pills for tags and keywords
- Social/contact info with icons and clickable links

## Preview

### CV

<img src="assets/cv_p1.webp" alt="CV Page 1" width="49%"/> <img src="assets/cv_p2.webp" alt="CV Page 2" width="49%"/>

<img src="assets/cv_p3.webp" alt="CV Page 3" width="49%"/>

### Cover Letter

<img src="assets/letter.webp" alt="Cover letter" width="49%"/>

## Requirements

### Software

- [typst](https://typst.app/) (tested with v0.13.1+)

### Fonts

#### Text Fonts

By default, this template uses the Fira Sans and Noto Sans fonts. Roboto is used as a fallback font if Noto Sans is not available.

If you use the template through the webapp (https://typst.app), you don't need to do anything.

If you want to use it locally instead, you will need to install these fonts on your system to use the template with its defaults. You have a few options for this:
- Use [fontist](https://github.com/fontist/fontist) to install the fonts automatically:
  ```bash
  fontist manifest install manifest.yml
  fontist fontconfig update
  ```
- Download the fonts manually and install them in your system's font directory:
  - [Fira Sans](https://fonts.google.com/specimen/Fira+Sans)
  - [Noto Sans](https://fonts.google.com/specimen/Noto+Sans)
- (Linux) Install them via your package manager, as most distributions provide these fonts in their repositories.

#### Icon Fonts

This template uses FontAwesome icons via the [fontawesome](https://typst.app/universe/package/fontawesome) package.
To install the icons, you need to download the "FontAwesome Free For Desktop" package from the [FontAwesome website](https://fontawesome.com/download) and install the `.otf` files in your system's font directory.

If you are using the webapp (https://typst.app/), upload the entire `otf/` directory to your project and the fonts will be recognized automatically (possibly after a reload).

## Usage

### CV

Here is a basic usage example:

```typst no-run
#import "@preview/neat-cv:2.0.0": cv, cv-with-side, entry, skill, contact-info, social-links

#show: cv.with(
  author: (
    firstname: "John",
    lastname: "Smith",
    email: "john.smith@example.com",
    position: ("Data Scientist"),
    links: (
      github: "jsmith",
    ),
  ),
  profile-picture: image("my_profile.png"),
)

#cv-with-side[
  = About Me
  Just someone learning Typst.

  = Contact
  #contact-info()

  = Skills
  #skill("Python", level: 0.8)
  #skill("Bash", level: 0.6, note: "Intermediate")
  #skill("Git")

  #v(1fr)
  #social-links()
][
  = Education

  #entry(
    title: "Master of Science in Data Science",
    institution: "University of Somewhere",
    location: "Somewhere, World",
    date: "2023",
    [Thesis: "My thesis title"],
  )

  = Experience

  #entry(
    title: "Data Scientist",
    institution: "Somewhere Inc.",
    location: "Somewhere, World",
    date: "2023 – present",
    [
      - Worked on some interesting projects.
    ],
  )
]
```

For pages with a thin decorative sidebar (e.g. a publications section), use `cv-thin-side`:

```typst no-run
#import "@preview/neat-cv:2.0.0": cv-thin-side, thin-label, thin-metrics, publications

// Use #pagebreak() to switch layout between pages
#pagebreak()

#cv-thin-side[
  #thin-label("Publications")
  #v(5mm)
  #thin-metrics((
    (label: "h-index", value: "12"),
    (label: "Citations", value: "280"),
  ))
][
  = Publications
  #publications(yaml("publications.yml"), highlight-authors: ("Smith, John",))
]
```

And if you want a full-width layout, you can just use the components directly without wrapping them in a `cv-with-side` or `cv-thin-side` block.

For a complete example, see the `template/cv.typ` file in the repository.

### Links and custom contact items

`social-links()` shows the entries of `author.links`, in the order you write them. Each entry is either:

- A built-in key with your username or URL: `website`, `twitter`, `mastodon`, `matrix`, `github`, `gitlab`, `linkedin`, `researchgate`, `scholar`, `orcid`, `hugging-face`, `kaggle`, `medium`, `dev` or `npm`.
- Any other label with a dictionary that takes `url` and an optional `icon` (any Font Awesome icon, defaults to a generic link).

`contact-info()` shows email, phone and address. To add rows after them, use `author.custom-contact`. Each entry takes `label` plus optional `url` and `icon`.

```typst no-run
#show: cv.with(
  author: (
    firstname: "John",
    lastname: "Smith",
    email: "john.smith@example.com",
    links: (
      github: "jsmith",
      "Personal blog": (url: "https://smith.dev", icon: "globe"),
      linkedin: "john-smith",
    ),
    custom-contact: (
      (label: "Skype: john.smith", icon: "comment"),
    ),
  ),
)
```

### Cover Letter

You can also create a matching cover letter. `letter` takes the same arguments as `cv`, plus `recipient` and `contact-title`:

```typst no-run
#import "@preview/neat-cv:2.0.0": letter

#show: letter.with(
  author: (
    firstname: "John",
    lastname: "Smith",
    email: "john.smith@example.com",
    address: [123 Main St\ City, Country],
    phone: "(555) 123-4567",
    position: ("Data Scientist"),
  ),
  profile-picture: image("my_profile.png"),
  accent-color: rgb("#4682b4"),
  recipient: [
    Jane Doe\
    Hiring Manager\
    Company Inc.\ 456 Business Ave\ City, Country
  ],
)

Dear Ms. Doe,

I am writing to express my interest in the Data Scientist position at Company Inc.

// Your letter content here...

Sincerely,

#align(right)[John Smith]
```

For a complete example, see the `template/letter.typ` file in the repository.

### Sharing data between CV and cover letter

Keep the common arguments in one file and spread them in both documents:

```typst
// profile.typ
#let profile = (
  author: (firstname: "John", lastname: "Smith"),
  accent-color: rgb("#4682b4"),
  header-color: rgb("#35414d"),
)
```

```typst no-run
#import "profile.typ": profile

#show: cv.with(..profile)
// or
#show: letter.with(..profile, recipient: [Jane Doe])
```

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for the release notes, including how to migrate from 1.x to 2.0.

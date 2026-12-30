<h1 align="center">
  <img src="assets/images/header.png" alt="Snippet of resume template">
  <br><br>
  Modern CV
</h1>

[![say thanks](https://img.shields.io/badge/Say%20Thanks-👍-1EAEDB.svg)](https://github.com/ptsouchlos/modern-cv/stargazers)
[![Discord logo](https://img.shields.io/discord/652515194572111872?logo=Discord)](https://discord.gg/CX2ybByRnt)
![Latest release button](https://img.shields.io/github/v/release/ptsouchlos/modern-cv)
[![Test CI badge](https://github.com/ptsouchlos/modern-cv/actions/workflows/tests.yml/badge.svg)](https://github.com/ptsouchlos/modern-cv/actions/workflows/tests.yml)

A port of the [Awesome-CV](https://github.com/posquit0/Awesome-CV) Latex resume template in [typst](https://github.com/typst/typst).

> **Note:** The GitHub account for this project was renamed from `DeveloperPaul123` to `ptsouchlos`. Repository ownership and history are unchanged.

## Features

- Modern and clean design
- Easy to use and customize (colors, profile picture, fonts, etc.)
- Support for multiple sections (education, experience, skills, etc.)
- Support for multiple languages

## Preview

| Resumes                                                | Cover letters                                                     |
| ------------------------------------------------------ | ----------------------------------------------------------------- |
| ![Resume template output](assets/images/resume.png)    | ![Cover Letter template output](assets/images/coverletter.png)    |
| ![Resume 2 template output](assets/images/resume2.png) | ![Cover Letter 2 template output](assets/images/coverletter2.png) |

## Requirements

### Tools

The following tools are used for the development of this template:

- [typst](https://github.com/typst/typst)
- [typst-test](https://github.com/tingerrr/typst-test) for running tests
- [just](https://github.com/casey/just) for simplifying command running
- [oxipng](https://github.com/shssoichiro/oxipng) for compressing thumbnails used in the README

### Fonts

You will need the `Roboto` and `Source Sans 3` fonts installed on your system or available somewhere. If you are using the `typst` web app, no further action is necessary. You can download them from the following links:

- [Roboto](https://fonts.google.com/specimen/Roboto)
- [Source Sans 3](https://github.com/adobe-fonts/source-sans)

This template also uses FontAwesome icons via the [fontawesome](https://typst.app/universe/package/fontawesome) package. You will need to install the fontawesome fonts on your system or configure the `typst` web app to use them. You can download fontawesome [here](https://fontawesome.com/download).

As an alternative, you can use the scripts in the `scripts/` folder of the project to install all needed fonts. These fonts have been tested on Linux but may also work on macOS. Your mileage, however, will vary.

To use the fontawesome icons in the web app, add a `fonts` folder to your project and upload the `otf` files from the fontawesome download to this folder like so:

![alt text](assets/images/typst_web_editor.png)

See `typst fonts --help` for more information on configuring fonts for `typst` that are not installed on your system.

### Usage

Below is a basic example for a simple resume:

```typst
#import "@preview/modern-cv:0.11.0": *

#show: resume.with(
  author: (
      firstname: "John",
      lastname: "Smith",
      email: "js@example.com",
      phone: "(+1) 111-111-1111",
      github: "ptsouchlos",
      linkedin: "Example",
      telegram: "durov",
      address: "111 Example St. Example City, EX 11111",
      positions: (
        "Software Engineer",
        "Software Architect"
      )
  ),
  profile-picture: none,
  date: datetime.today().display(),
  paper-size: "us-letter"
)

= Education

#resume-entry(
  title: "Example University",
  location: "B.S. in Computer Science",
  date: "August 2014 - May 2019",
  description: "Example"
)

#resume-item[
  - #lorem(20)
  - #lorem(15)
  - #lorem(25)
]
```

After saving to a `*.typ` file, compile your resume using the following command:

```bash
typst compile resume.typ
```

For more information on how to use and compile `typst` files, see the [official documentation](https://typst.app/docs).

Documentation for this template is published with each commit. See the attached PDF on each Github Action run [here](https://github.com/ptsouchlos/modern-cv/actions).

### Author fields

The `author` option of both `resume` and `coverletter` accepts the following fields. `firstname`, `lastname` and `positions` are required; the rest are optional and only rendered if set.

| Field       | Link                                                | Displayed text                                                                                                                     |
| ----------- | --------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| `firstname` | —                                                   | Required. The author's first name, shown in the header (and in the default cover letter signature)                                 |
| `lastname`  | —                                                   | Required. The author's last name, shown in the header (and in the default cover letter signature)                                  |
| `positions` | —                                                   | Required. An array of job titles, shown under the name                                                                             |
| `address`   | —                                                   | Shown in the resume header or the cover letter heading, under the positions; prefixed with an icon when `show-address-icon` is set |
| `birth`     | —                                                   | The value                                                                                                                          |
| `phone`     | `tel:<value>`                                       | The value                                                                                                                          |
| `email`     | `mailto:<value>`                                    | The value                                                                                                                          |
| `github`    | `https://github.com/<value>`                        | The value                                                                                                                          |
| `gitlab`    | `https://gitlab.com/<value>`                        | The value                                                                                                                          |
| `bitbucket` | `https://bitbucket.org/<value>`                     | The value                                                                                                                          |
| `codeberg`  | `https://codeberg.org/<value>`                      | The value                                                                                                                          |
| `linkedin`  | `https://www.linkedin.com/in/<value>`               | The author's full name                                                                                                             |
| `twitter`   | `https://twitter.com/<value>`                       | The value with a leading `@`                                                                                                       |
| `telegram`  | `https://t.me/<value>`                              | The value with a leading `@`                                                                                                       |
| `bluesky`   | `https://bsky.app/profile/<value>`                  | The value with a leading `@`                                                                                                       |
| `mastodon`  | `https://mastodon.social/@<value>`                  | The value with a leading `@`                                                                                                       |
| `scholar`   | `https://scholar.google.com/citations?user=<value>` | The author's full name                                                                                                             |
| `orcid`     | `https://orcid.org/<value>`                         | The value                                                                                                                          |
| `website`   | The value, as-is                                    | The value without a leading `https://` or `http://`                                                                                |
| `custom`    | Each entry's `link` field                           | Each entry's `text` field                                                                                                          |

The cover letter additionally supports `credentials` (a string, appended to the name in the default signature) and `signature` (content shown above the name in the default signature, e.g. a signature image).

`mastodon` always links to `mastodon.social`. For an account on another server, use a `custom` entry instead.

`custom` is an array of dictionaries, each with a required `text` field and optional `icon` (any Font Awesome icon name) and `link` fields. Use it for platforms without a dedicated field, such as a self-hosted Forgejo instance or a YouTube channel.

### Custom footers

Both `resume` and `coverletter` accept an optional `footer` argument. Omit it to keep the default footer (date, author and document type, and page number), or supply Typst content to replace the entire footer:

```typst
#import "@preview/modern-cv:0.11.0": *

#show: resume.with(
  author: (
    firstname: "John",
    lastname: "Smith",
    positions: (),
  ),
  profile-picture: none,
  footer: [
    #set text(size: 8pt, fill: gray)
    #align(center)[
      Available for opportunities · Page #context counter(page).display()
    ]
  ],
)
```

Custom content controls its own formatting and can include links, layouts, and contextual page counters. Passing `footer: none` restores the default footer; `footer: []` leaves it empty but keeps the extra 10mm bottom margin. Set `show-footer: false` to hide either the default or custom footer and remove that extra margin.

## Building and Testing Locally

To build and test the project locally, you will need to install the `typst` CLI. You can find instructions on how to do this [here](https://github.com/typst/typst#installation).

With typst installed you can make changes to `src/lib.typ` and then `just install` or `just install-preview` to install the package locally. Change the import statements in the template files to point to the local package (if needed):

```typst ignore
#import "@local/modern-cv:0.11.0": *
```

If you use `just install-preview` you will only need to update the version number to match `typst.toml`.

Note that the script parses the `typst.toml` to determine the version number and the folder the local files are installed to.

### Formatting

This project uses [typstyle](https://github.com/Enter-tainer/typstyle) to format the code. Run `just format` to format all the `*.typ` files in the project. Be sure to install `typstyle` before running the script.

## License

The project is licensed under the MIT license. See [LICENSE](LICENSE) for more details.

## Author

| [<img src="https://avatars0.githubusercontent.com/u/6591180?s=460&v=4" width="100" alt="Author gravitar"><br><sub>@ptsouchlos</sub>](https://github.com/ptsouchlos) |
| :-----------------------------------------------------------------------------------------------------------------------------------------------------------------: |

# ENSEA - Typst Lab Template (unofficial)

Unofficial template for lab reports at ENSEA, a French engineering school.

## README [here](https://github.com/Dawod-G/ENSEA_Typst-Template/blob/main/volt-lab-ensea/0.2.0/README.md)

## Usage

Either use this template in the Typst web app:
```typst
#import "@preview/volt-lab-ensea:0.2.0": *
```
or use the command line to initialize a new project based on this template:
```typst
typst init @preview/volt-lab-ensea:0.2.0
```

## Default Values

| Parameter        | Default Value | Description                                          |
|------------------|---------------|------------------------------------------------------|
| `title`          | `none`        | Title of the lab report                              |
| `authors`        | `none`        | Name(s) of the student(s) contributing to the report |
| `student-info`   | `none`        | Information about the student(s)                     |
| `lab-description`| `none`        | Description of the lab objectives                    |
| `lang`           | `"fr"`        | Language of the report: `"fr"` or `"en"` (optional)  |

All fields listed above are **mandatory**, except `lang`.

## Example

```typst
#import "@preview/volt-lab-ensea:0.2.0": *

#show: report.with(
  title: [#lorem(10)],
  authors: (
    "Jean DUPONT",
    "Marie DUBOIS",
  ),
  student-info: [*Élève ingénieur en X#super[ème] année* #linebreak()
    Promotion 20XX #linebreak()
    Année 20XX/20XX],
  lab-description: [
    - #lorem(15) #linebreak()
    - #lorem(15) #linebreak()
    - #lorem(15)
  ],
)

= Introduction
#lorem(120)
```

<p align="center">
  <img src="./thumbnail/thumbnail-lab-1.png" width="250" alt="Cover page of the lab report" />
  <img src="./thumbnail/thumbnail-lab-2.png" width="250" alt="Page with headings, a figure and a code block" />
</p>

## Accessibility

The template produces a tagged PDF that complies with **PDF/UA-1** (accessibility) and **PDF/A-2a** (archiving), on condition that your own content does too. Typst (0.14 or later) checks it when you export:

```sh
typst compile --pdf-standard a-2a,ua-1 main-lab.typ
```

In the web app: *Export* → *PDF* → *PDF standard*. If something is missing, the export fails with an explanation. Checklist for your content:
- Give every image a text alternative: `image("plot.png", alt: "…")`. The ENSEA logo already has one (`ensea-logo()`, overridable with `alt:`).
- Give every equation a text alternative: `#math.equation(block: true, alt: "U equals R times I", $ U = R times I $)`.
- In tables, mark the header row with `table.header(…)`.
- Do not skip heading levels (`=` then `===`).
- Keep `lang` consistent with the language of the report.

## Custom function

The function `ensea-logo(..args)` displays the ENSEA logo shipped with the package. It takes the same arguments as `image()`, so the report needs no copy of the logo.

```typst
#import "@preview/volt-lab-ensea:0.2.0": ensea-logo

#figure(ensea-logo(width: 25%), caption: [Logo de l'ENSEA])
```

## Changelog

See [CHANGELOG.md](https://github.com/Dawod-G/ENSEA_Typst-Template/blob/main/CHANGELOG.md) (in French).

## Contributions

If you find any issues or have suggestions for improvements, feel free to open an issue or submit a pull request. 

## License

The Typst template is licensed under the [MIT license](https://github.com/Dawod-G/ENSEA_Typst-Template/blob/main/LICENSE.md). This license does not apply to the ENSEA logo or associated image files, which remain the property of ENSEA.
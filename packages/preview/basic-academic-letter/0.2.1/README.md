# Basic Academic Letter Typst Template

A clean and professional letter template for [Typst](https://typst.app/), designed for academic use.

- Extremely concise, no additional dependencies
- Professional layout
- Customizable margins and spacing
- Customizable main color

<table>
<tr>
  <td align="center">
    <a href="examples/THU/THU.typ">
      <img src="examples/THU/THU-thumbnail.png" alt="THU letter on A4 paper" width="320px">
    </a><br>THU · A4
  </td>
  <td align="center">
    <a href="examples/US-Letter/US-Letter.typ">
      <img src="examples/US-Letter/US-Letter-thumbnail.png" alt="One-page US Letter with complete institutional contact information" width="320px">
    </a><br>THU · US Letter
  </td>
</tr>
<tr>
  <td align="center">
    <a href="examples/UESTC/UESTC.typ">
      <img src="examples/UESTC/UESTC-thumbnail.png" alt="UESTC letter on A4 paper" width="320px">
    </a><br>UESTC · A4
  </td>
  <td align="center">
    <a href="examples/HITSZ/HITSZ.typ">
      <img src="examples/HITSZ/HITSZ-thumbnail.png" alt="HIT letter on A4 paper" width="320px">
    </a><br>HIT · A4
  </td>
</tr>
</table>

**Click the image to view source code**

Compile gallery examples from the repository root, for example:
`typst compile --root . examples/US-Letter/US-Letter.typ`.

## Usage
Use the following CLI command to directly install and start this template. Typst will automatically create the relevant directories and default to the THU template.

```bash
typst init @preview/basic-academic-letter
```

Or you can also search and use this template in [Typst Universe](https://typst.app/universe/) in an online manner.

## Configuration

Save this short, one-page example as `letter.typ` in the repository root, then run
`typst compile letter.typ`. It uses the published package and bundled sample images.

```typst
#import "@preview/basic-academic-letter:0.2.1": basic-academic-letter

#show: basic-academic-letter.with(
  paper: "us-letter",
  main-color: rgb("#641C78"),
  logo-img: image("template/assets/logo.jpg", width: 80%),
  signature-img: image("template/assets/signature.png", height: 30pt),
  school: [School of Information Science and Technology],
  university: [Tsinghua University],
  site: [FIT Building, Haidian District \ Beijing 100084, P.R. China],
  phone: [+86 10 62795873],
  website: [https://www.sist.tsinghua.edu.cn/],
  per-name: "Dr XXX",
  per-homepage: "https://www.sist.tsinghua.edu.cn/sisten/Faculty.htm",
  per-title: "Professor",
  per-school: "School of Information Science and Technology",
  per-university: "Tsinghua University",
  per-email: "xxx@tsinghua.edu.cn",
  salutation: "To the Admission Committee,",
  closing: "Sincerely,"
)

I am pleased to recommend Alex Chen for admission to your doctoral programme.
I supervised Alex during a year-long research project in computer science and
was impressed by their analytical skills, initiative, and careful approach to
experimental work.

Alex designed a reproducible evaluation pipeline, investigated unexpected
results, and explained the findings clearly to the team. They responded well
to feedback and consistently helped other students improve their work.

I am confident that Alex would make a thoughtful and dependable member of your
research community. Please feel free to contact me if you need any further
information.
```

### Paper size

The template uses A4 (210 × 297 mm) by default. Set `paper: "us-letter"`
in `basic-academic-letter.with(...)` for US Letter (8.5 × 11 inches), or use
another paper size supported by Typst's `page` function. Omitting `paper`
preserves the existing A4 layout.


## Parameters Reference

### Required Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `logo-img` | image | Institution logo |
| `signature-img` | image | Personal signature |
| `school` | content or none | School/department name, or `none` to hide it |
| `university` | content or none | University name, or `none` to hide it |
| `site` | content or none | Address, or `none` to hide it |
| `phone` | content or none | Phone number, or `none` to hide it |
| `website` | content or none | Website URL, or `none` to hide it |
| `per-name` | str | Your name |
| `per-homepage` | str or none | Your homepage URL, or `none` to show plain text name |
| `per-title` | str or none | Your title, or `none` to hide it |
| `per-school` | str or none | Your school, or `none` to hide it |
| `per-university` | str or none | Your university, or `none` to hide it |
| `per-email` | str or none | Your email, or `none` to hide it |

### Optional Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `paper` | str | `"a4"` | Page size, e.g. `"a4"` or `"us-letter"` |
| `main-color` | color | navy | Primary color for text highlights |
| `logo-frac` | fraction | 1fr | Logo column width |
| `info-frac` | fraction | 1.1fr | Info column width |
| `date` | content | today | Letter date |
| `salutation` | str | "To Whom It May Concern," | Letter opening |
| `closing` | str | "Sincerely," | Letter closing |
| `header-bottom-margin` | length | 0cm | Space after header |
| `date-bottom-margin` | length | 0.5cm | Space after date |
| `salutation-bottom-margin` | length | 0.5cm | Space after salutation |
| `body-bottom-margin` | length | 0.5cm | Space after body |
| `closing-bottom-margin` | length | 0cm | Space after closing |
| `signature-bottom-margin` | length | 0cm | Space after signature |

## Contributing
Contributions are welcome! Please feel free to submit issues and pull requests.

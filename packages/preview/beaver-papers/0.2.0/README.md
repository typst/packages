# beaver-papers

![Sample set of pages generated using the beaver-papers template overlaping to
create the appearance of a stack of pages.](./images/beaver-papers-demo.png)

Paper template for Oregon State University EECS students.

### Usage:
```typst
#import "@preview/beaver-papers:0.2.0": paper
#show: paper.with(
	title: [Typst ACM Demo],
    email: "busybeaver@example.com",
	course-code: [CS 361],
	author: [Busy Beaver],
	id-num: "123-456-7890",
	date: [4 October 2025],
	font: "Atkinson Hyperlegible",
)
```

You can use this template in the Typst web app by clicking “Start from template” on the dashboard and searching for `beaver-papers`.

Alternatively, you can use the CLI to kick this project off using the command
```
typst init @preview/beaver-papers:0.2.0
```
Typst will create a new directory with all the files needed to get you started.

## Configuration
This template exports the `paper` function with the following named arguments:

| Option | Required | Type | Description |
| --- | --- | --- | --- |
| `title` | No | string or content | Title on the front page and in the page header. Default: `""` |
| `title-size` | No | length | Font size of the front page title. Default: `64pt` |
| `author` | No | string or content | Author name, shown on cover page and in page footer. Default: `""` |
| `author-size` | No | length | Font size of the author name on the cover page. Default: `20pt` |
| `id-num` | No | string or content | Student ID number/username on the cover page. Default: `""` |
| `email` | No | string or content | Email address on the cover page. Default: `""` |
| `course-code` | No | string or content | Course code on the cover page, e.g. `[CS 361]`. Default: `""` |
| `date` | No | string or content | Date on the cover page. Default: `""` |
| `font` | No | string | Font name used for the whole document. Default: `"Libertinus Serif"` |
| `cover-page` | No | boolean | Whether to include the cover page. Default: `true` |
| `cheap` | No | boolean | Use a white front page instead of black, to save ink. Default: `false` |
| `logo` | No | content | Content for the bottom right of the front page (see [Adding a logo](#adding-a-logo)). Default: the text "Oregon State University" |

Empty front page fields are left out.

## Adding a logo
This package doesn't include any university logos. If you would like to use a
logo, put the image file in your project and pass it with the `logo` argument:

```typst
#show: paper.with(
  title: [Algorithms and HyperCard],
  // ...
  logo: image("my-logo.png", height: 100%),
)
```

Use `height: 100%` to fill the 0.8in logo area. The cover page is black by
default, so use a logo version made for dark backgrounds. If you set `cheap:
true` (white cover page), use a version made for light backgrounds instead. 

You can also pass any other content, or `none` to leave the corner empty:

```typst
logo: [My Department],
logo: none,
```

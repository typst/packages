# pepe-resume

A dense, single-column resume template for [Typst](https://typst.app), filled from JSON. It has two layouts:

- `sde`: a one-page software engineering resume
- `cv`: the full version, with a summary, every school, and projects grouped by type

![One-page resume with sections for highlights, education, experience, open source, projects, achievements, positions and skills](docs/sde.png)

## Start

In the Typst web app, choose "Start from template" and search for `pepe-resume`. On the command line:

```sh
typst init @preview/pepe-resume:0.1.0 my-resume
cd my-resume
typst compile main.typ
```

The new folder has the same resume written in three ways. Keep the one you like. They print the same page.

| File | Style |
|---|---|
| `main.typ` + `resume.json` | Content in JSON |
| `data.typ` | Data + renderer: content in one Typst value, printed by the last line |
| `inline.typ` | Inline: each section written where it is printed |

## JSON

```typ no-run
#import "@preview/pepe-resume:0.1.0": cv, sde
#sde(json("resume.json"))
```

Only `name` is required. A section without content is not printed.

```json
{
  "name": "Full Name",
  "contact": [{"label": "github.com/you", "href": "https://github.com/you"}],
  "highlights": ["short fact"],
  "summary": "two or three sentences",
  "education": [{"institution": "", "degree": "", "score": "", "from": "2023-08", "to": "2027-05"}],
  "experience": [{
    "title": "Role @ Company", "href": "", "subtitle": "", "from": "2026-05", "to": null,
    "links": [{"label": "Code", "href": "https://…"}], "tech": ["Tool"], "bullets": ["What was done."]
  }],
  "open_source": [{"title": "", "bullets": []}],
  "projects": [{"title": "", "type": "Backend", "bullets": []}],
  "achievements": ["one line each"],
  "positions": [{"text": "*Role*, Organisation", "href": "", "label": "Link"}],
  "skills": [{"category": "Languages", "items": ["One", "Two"]}],
  "other": [{"title": "Certifications", "bullets": []}]
}
```

- `open_source` and `projects` entries take the same fields as `experience`.
- Dates are `"2026-05"` or `"2026"`. A missing or `null` `to` prints "Present".
- This is the JSON that [PepeResume](https://github.com/D3athSkulll/PepeResume) imports and exports.
- [`resume.schema.json`](resume.schema.json) gives completion and checks in editors that support JSON Schema.

A standard [JSON Resume](https://jsonresume.org) file, one with `basics`, also works. The fields it lacks, such as `highlights`, `open_source` and `positions`, can be added at its top level. Its `certificates`, `publications`, `languages`, `interests` and `references`, and the `highlights` of `volunteer`, are not printed.

## Text and links

These work in every text field except `name` and link or contact labels:

| Write | Result |
|---|---|
| `*words*` | Bold |
| `` `words` `` | Code |
| `[words](github.com/you)` | A link. `https://` and `mailto:` are added when missing |
| `[](github.com/you)` | The link on its own: an icon, or "Link" |
| `\*` | An asterisk |

Everything else is printed as written, so `C#`, `$5` and `x86_64` need no escaping. `#link("url")[words]` works too.

`link-style: "icons"` turns all link labels into icons, and `"labels"` turns them back, without moving any line. Links inside a sentence keep their words. Icons need the [Font Awesome 7 Free](https://fontawesome.com/download) desktop fonts installed. The icon is chosen from the address. Set another with `"icon": "kaggle"` on a link, or for a whole site with `icons: ("kaggle.com": "kaggle")`.

## Hiding

Nothing has to be deleted to be left out:

```typ no-run
#cv(json("resume.json"), hide: ("summary", "highlights.title", "projects.tech"))
```

| Value | Hides |
|---|---|
| `"projects"` | The section |
| `"projects.title"` | Its title and line, but not its content |
| `"projects.links"`, `.href`, `.tech`, `.subtitle`, `.bullets` | That part of every entry. Also for `experience` and `open_source` |
| `"education.degree"`, `"education.score"` | That part of every school |
| `"header"`, `"contact"` | The name and contacts, or only the contacts |

- The JSON file can hold the same list under `"hide"`.
- `"visible": false` on any object hides only that one: a job, a link, a school, a row of skills. For a bullet, write `{"text": "…", "visible": false}`.
- Dates are set with `show-dates`, the list of sections that print them.

## Settings

`settings.typ` in a new project is the control panel: every size, gap and color with a comment, shared by all three styles. Change `text-size: 9.6pt` there and the whole resume follows.

Settings can also be passed to `sde` or `cv` directly:

```typ no-run
#sde(json("resume.json"), accent: rgb("#7a1f1f"), text-size: 9pt, max-entries: (projects: 3))
```

or keep them in a second JSON file, with lengths and colors as strings:

```typ no-run
#sde(json("resume.json"), ..json("settings.json"))
```

| Content | Default | |
|---|---|---|
| `sections` | per layout | Which sections to print, in order |
| `titles` | per layout | `(experience: "Internships")` |
| `hide` | `()` | See above |
| `show-dates` | `("education", "experience", "open_source")` | `"projects"` can be added |
| `max-entries` | `(:)`, in `sde` `(education: 1)` | `(experience: 2, projects: 3)` |
| `max-bullets` | `none` | Per entry |
| `group-projects` | `true` in `cv`, `false` in `sde` | One section per project `type` |
| `project-order` | `()` | Order of the types |
| `group-title` | `"{type} Projects"` | |

| Look | Default |
|---|---|
| `link-style`, `icons`, `underline-links` | `"labels"`, `(:)`, `true` |
| `paper`, `margin`, `lang` | `"a4"`, `(x: 1cm, y: 0.3cm)`, `"en"` |
| `font` | `"Libertinus Serif"` |
| `text-size`, `name-size`, `section-size`, `entry-size`, `skill-size` | `9.6pt`, `20pt`, `10.5pt`, `10.5pt`, `10pt` |
| `name-tracking`, `section-tracking` | `2pt`, `1pt` |
| `accent`, `text-color`, `section-color`, `rule-color` | navy, black, `#444444`, black |
| `date-format`, `present` | `"[month repr:short] [year]"`, `"Present"` |
| `bullet`, `highlight-separator`, `contact-separator`, `contact-per-row` | `"•"`, `"•"`, `"  \|  "`, `3` |

| Spacing | Default | |
|---|---|---|
| `leading` | `0.65em` | Between lines and bullets |
| `name-gap` | `1pt` | Above the name |
| `section-gap` | `-5pt` | Above a section title |
| `rule-width`, `rule-gap` | `1pt`, `-6pt` | The line, and the space below it |
| `content-inset` | `8pt` | Left and right of the content |
| `education-gap`, `entry-gap`, `entries-end-gap`, `skill-gap` | `-3pt`, `-4pt`, `3pt`, `-2.5pt` | Between schools, after an entry, after the last entry, between rows of skills |

Gaps are added to the normal line distance, which is why many are negative. To fit more on a page, lower `leading` and `text-size` first.

## Inline style

`kit` takes the settings of the last two tables and returns the parts to write with:

```typ
#import "@preview/pepe-resume:0.1.0": kit
#let (setup, header, section, entry, to, links) = kit(link-style: "icons")
#show: setup.with(name: "Full Name")

#header("Full Name", contact: ("you@example.com", "github.com/you"))

#section("Projects")[
  #entry("TinyEdit", href: "github.com/you/tinyedit", tech: ("Rust",))[
    - Built *something* described #to("example.com/post")[in this post].#links(("example.com", "Demo"))
  ]
]
```

- `section(heading: false)` hides the title and line. `visible: false` hides a whole `section`, `entry` or `school`.
- The other parts are `school`, `highlights`, `bullets`, `skills` and `rich`. [`template/inline.typ`](template/inline.typ) shows most of them.

![The same resume with icon links, in the inline style](docs/icons.png)

## LaTeX

The same two layouts as LaTeX, for Overleaf or a LaTeX installation: [`latex/sde.tex`](latex/sde.tex) and [`latex/cv.tex`](latex/cv.tex). Each is one file that works with pdfLaTeX, XeLaTeX and LuaLaTeX, with its own control panels for font sizes and spacing at the top. They do not read the JSON file. They were exported by [PepeResume](https://github.com/D3athSkulll/PepeResume).

## Development

To use a copy from Git, clone it into Typst's package folder as `preview/pepe-resume/0.1.0`. `typst info` prints that folder as "Package path".

```sh
typst compile --root . tests/features.typ   # fails if a check does not hold
```

`src/data.typ` reads the data, `src/kit.typ` draws the parts, and `src/resume.typ` puts them together from a resume object. Files in `personal/` are ignored by Git, so real resumes can be kept there.

## License

[MIT](LICENSE). The files in `template/` and `latex/`, which become your own resume, are under [MIT-0](LICENSE-MIT-0): use and change them without keeping any notice.

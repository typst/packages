# blue-notes

Lecture notes that look like blue ink on a white sheet of paper.

One font, one size, one colour. Headings are only bold and numbered, never bigger.
There is nothing to decorate, so your notes all look the same and the only way to
understand them is to read them. Made for people who like to write their notes in
full sentences.

## Usage

Click **Start from template** in the Typst web app and pick `blue-notes`, or run:

```
typst init @preview/blue-notes:0.1.0
```

Or add it to an existing document:

```typ
#import "@preview/blue-notes:0.1.0": *

#show: blue-notes.with(
  subject: [Physics],
  title: [Topic 1],
  lang: "en",
)

= First section

Your notes here.
```

## Options

| Option    | Default              | What it does                          |
|-----------|----------------------|---------------------------------------|
| `subject` | `none`               | Subject name, shown at the top        |
| `title`   | `none`               | Topic name, shown next to the subject |
| `ink`     | `rgb("#1a3d8f")`     | Ink colour. Try `rgb("#111111")` for black |
| `font`    | `"Libertinus Serif"` | Font                                  |
| `lang`    | `"en"`               | Document language (`"es"`, `"fr"`...) |

## License

MIT-0

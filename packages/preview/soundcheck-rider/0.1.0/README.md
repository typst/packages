# soundcheck-rider

A technical rider in one file: contacts, running order, a stage plot drawn to scale, a numbered input list and a power plan that adds up the load per circuit. The fixed words come in English and German.

![Stage plot of a 6 by 4 metre stage with band, microphones, monitors, speakers and power outlets](docs/stage-plot.png)

## Start

```sh
typst init @preview/soundcheck-rider:0.1.0
```

Or build your own document from the parts:

```typ
#import "@preview/soundcheck-rider:0.1.0": *

#show: rider.with(
  title: "The Night Shift",
  subtitle: "Five-piece band",
  version: "1.0",
  date: datetime(year: 2027, month: 6, day: 1),
)

= Running order

#schedule(
  ("16:00", "Sound check", "90 minutes"),
  ("19:30", "Show"),
)
```

## Document

`rider` sets up the page, the title and the footer.

| Parameter | Default | Meaning |
|---|---|---|
| `title` | `"Untitled"` | act or event |
| `subtitle` | `none` | one line below the title |
| `version`, `date` | `"1.0"`, `none` | shown in the footer, so that nobody works with an old copy |
| `lang` | `"en"` | `"en"` or `"de"` |
| `accent` | green | the one colour of the document |
| `font`, `mono` | Libertinus Serif, DejaVu Sans Mono | any installed font |
| `paper` | `"a4"` | paper size |
| `words` | `(:)` | replaces single fixed words, for example `(audience: "Public")` |

## Stage plot

All positions are in metres. `x` runs from the left stage edge as the audience sees it, `y` from the front edge to the back. The position is the centre of the item.

```typ
#import "@preview/soundcheck-rider:0.1.0": *

#stage-plot(
  width: 6,
  depth: 4,
  margin: (x: 1.6, top: 0.3, bottom: 1.1),
  deck: (2, 1),
  riser(3, 3, w: 2, d: 2, height: 0.2),
  drums(3, 3, label: "Drums", ch: "1–6", at: bottom),
  mic(3, 1, label: "Vocals", ch: 7),
  wedge(3, 0.4, label: "M1"),
  speaker(-0.8, 0.5, label: "PA left"),
  speaker(6.8, 0.5, label: "PA right"),
  outlet(5.7, 3.7, circuit: 1),
)
```

Items: `amp`, `booth`, `drums`, `keys`, `mic`, `outlet`, `person`, `riser`, `speaker`, `sub`, `wedge` and the plain `item`. They share these options:

- `w`, `d`: width and depth in metres
- `label`: name
- `ch`: channel number or range from the input list
- `rot`: rotation, without it the front faces the audience
- `at`: where the label goes, for example `top`, `bottom`, `left`, `right` or `center`

`deck` draws the joints of the stage decks. `none` turns them off.

## Lists

```typ
#import "@preview/soundcheck-rider:0.1.0": *

#facts(("Date", "19 June 2027"), ("Guests", "250"))

#contacts(
  (role: "Venue", name: "First name Last name", phone: "+49 30 000000"),
)

#input-list(
  ("Kick", "dynamic", "short boom"),
  ("Hi-hat", "condenser", "boom", "48 V"),
)
```

`input-list` numbers the channels. `start` sets the first number, `header` replaces the four column names.

## Power plan

Each entry holds device, quantity, watts each and circuit. The load is watts divided by `voltage`. A circuit counts as too full above `max-load`, and as overloaded above the breaker.

```typ
#import "@preview/soundcheck-rider:0.1.0": *

#power-plan(
  voltage: 230,
  breaker: ("1": 16, "2": 32),
  max-load: 80%,
  ("PA speakers, active", 2, 350, 1),
  ("Fog machine", 1, 1500, 2),
)
```

`breaker` takes one number for all circuits or one per circuit. The result is a planning aid. A qualified person has to check the installation on site.

## Licence

MIT No Attribution (MIT-0). You can use and change your rider without naming us.

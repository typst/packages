# notosaurus-atlas

A ready-made school atlas for Typst: `map()` draws a map of today's world from names only, never
a coordinate or an outline.

**[Try the live demo →](https://cchabanois.github.io/notosaurus-atlas/demo.html)** (Typst in your browser: edit a map and see it drawn)

You name the countries, cities, regions, rivers, reliefs and waters, by their codes (the safe
way) or their names in English, French, German, Spanish, Italian or Portuguese. The atlas has the
places. The map frames them, colours them, writes their names in the document's language and
draws the legend, with icons of its own. A name it lacks stops the map, and the error names the
places it has nearest. The map never guesses.

Made for [Notosaurus](https://github.com/cchabanois/notosaurus), it works in any Typst document.
The [manual](https://cchabanois.github.io/notosaurus-atlas/manual.pdf) teaches every parameter with a map drawn for each
(notosaurus-atlas-history's [its own](https://cchabanois.github.io/notosaurus-atlas/manual-history.pdf), the past's maps),
and the [gallery](https://cchabanois.github.io/notosaurus-atlas/gallery.html) shows every example
with its code.

## Quick start

Import the map function and draw a map from names:

```typ
#import "@preview/notosaurus-atlas:0.25.1": map

#map(countries: "Spain", cities: ("Madrid", "Barcelona", "Seville"))
```

## Examples

A country, its cities, its rivers and its mountains:

![France with eight cities, four rivers and its mountains](examples/france.png)

```typ
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

#map(
  countries: "France",
  cities: ("Paris", "Lyon", "Marseille", "Toulouse", "Bordeaux", "Nantes", "Strasbourg", "Lille"),
  rivers: ("Seine", "Loire", "Garonne", "Rhône"),
  reliefs: ("Alps", "Pyrenees", "Massif Central", "Jura", "Vosges"),
)
```

Reliefs and waters:

![Italy with the Alps, the Apennines and four seas](examples/italy-reliefs-waters.png)

```typ
#map(
  countries: "Italy",
  reliefs: ("Alps", "Apennines"),
  waters: ("Adriatic Sea", "Tyrrhenian Sea", "Ionian Sea", "Ligurian Sea"),
  cities: ("Rome", "Milan", "Naples"),
)
```

Groups, each in its own colour, with a legend:

![The European Union's founders and its other members](examples/european-union.png)

```typ
#map(
  groups: (
    (legend: "Founders (1957)", countries: ("France", "Germany", "Italy", "Belgium", "Netherlands", "Luxembourg")),
    (legend: "Joined later", countries: ("Spain", "Portugal", "Ireland", "Denmark", "Greece", "Austria",
      "Sweden", "Finland", "Poland", "Czechia", "Slovakia", "Hungary", "Slovenia", "Croatia",
      "Romania", "Bulgaria", "Estonia", "Latvia", "Lithuania", "Cyprus", "Malta")),
  ),
  cities: ("Brussels", "Strasbourg"),
)
```

A sea route. The map works out its way over the sea, round Africa here:

![Vasco da Gama's route from Lisbon to Calicut](examples/vasco-da-gama.png)

```typ
#map(routes: (
  (legend: "Vasco da Gama (1497–1498)", places: ("Lisbon", "Cape of Good Hope", "Mombasa", "Calicut"), by: "sea"),
))
```

Proportional circles. Here the numbers are the UN's (World Urbanization Prospects 2018), given
with the map:

![The largest cities of the Americas sized by their population in 2018](examples/megacities.png)

```typ
#map(
  circles: (values: ("São Paulo": 21.7, "Mexico City": 21.6, "New York": 18.8, "Buenos Aires": 15.0,
    "Rio de Janeiro": 13.3, "Los Angeles": 12.5, "Bogotá": 10.6, "Lima": 10.4),
  unit: "million people"),
)
```

`population("Tokyo", "Delhi")` gives the atlas's own figures instead, as a dictionary for
`circles`' `values`. They are Natural Earth's (`POP_MAX`, 5.1.2): urban areas circa 2010. For the 500 or so
largest, these are the UN's World Urbanization Prospects (2007 revision) estimates; for the
others, LandScan-derived. A name cities of several countries share is refused: write the one
meant with its country, `population("Hyderabad, PK")`, and the map draws that city. Import it
with the map:
`#import "@preview/notosaurus-atlas:0.25.1": map, population`.

A country's far lands, each in an inset:

![France with its overseas départements in insets](examples/france-overseas.png)

```typ
#map(
  countries: ("France", "Guadeloupe", "Martinique", "Guyane", "La Réunion", "Mayotte"),
  cities: ("Paris", "Cayenne"),
)
```

Points with icons of the map's own (45 of Maki's), the legend saying what they stand for:

![France's ports and industrial cities with icons](examples/france-ports-industry.png)

```typ
#map(
  countries: "France",
  points: (
    (at: "Marseille", icon: "harbor", legend: "Port"),
    (at: "Le Havre", icon: "harbor", legend: "Port"),
    (at: "Bordeaux", icon: "harbor", legend: "Port"),
    (at: "Lyon", icon: "industry", legend: "Industry"),
    (at: "Lille", icon: "industry", legend: "Industry"),
    (at: "Toulouse", icon: "airport", legend: "Aircraft industry"),
  ),
  cities: "Paris",
)
```

One map by codes, its names written in the document's language (here French, then German):

![The same map in French and in German](examples/two-languages.png)

The [examples folder](https://github.com/cchabanois/notosaurus-atlas/tree/v0.25.1/packages/notosaurus-atlas/examples) has more: regions, flows, a polar view, names in German.

## Naming places safely

A name can be ambiguous (Georgia, Brest, Córdoba); a code never is:

| Place | Code | Example |
| --- | --- | --- |
| country | ISO 3166-1, three letters or two | `"DEU"`, `"DE"` |
| region | ISO 3166-2 | `"FR-BRE"`, `"US-TX"` |
| city | Wikidata item, or its name with its country's code after a comma | `"Q1726"`, `"Brest, FR"` |

Names in the six languages are a convenience. On a map of some countries, a city of the name
found only far from them is refused, not taken ("Minsk" on a map of France: write
`"Minsk, BY"`). A lake goes by its name with or without its word for lake (`"Tchad"`,
`"lac Tchad"`, `"Lake Chad"`, `"lago di Garda"`).

## Labels in the document's language

`lang: auto` (the default) writes each place in the document's language (`text.lang`), among
French, English, German, Spanish, Italian and Portuguese: a code, or a name in another of the six,
becomes the place's name in the document's; a name in its language already, or a former name the
atlas knows (Königsberg, Bombay), is kept as written. `lang: "de"` forces a language;
`lang: none`, or a document in another language, writes names as given.

## Parameters

Every parameter is optional; a map needs at least one place to show. A place of `countries`,
`cities`, `regions`, `rivers`, `reliefs` or `waters` is its name, or `(name: "…", label: false)`:
drawn, its name not written (the city a question asks, on a map to fill in). A list of one
place is that place alone: `countries: "France"`.

| Parameter | What it takes | What it draws |
| --- | --- | --- |
| `countries` | ISO codes (`"ESP"`, `"ES"`) or names (`"Spain"`, `"Espagne"`), or a part of the world (`"East Asia"`) | the countries in white, framed; their names when there are two or more |
| `cities` | Wikidata items (`"Q8717"`), `"Name, CC"` (`"Seville, ES"`), names (`"Séville"`), former names (`"Leningrad"`); the largest `(largest: 5, each: true)` | a red dot each, capitals in bold |
| `regions` | ISO 3166-2 codes (`"FR-BRE"`) or names of a shown country's first-level divisions (a US state, a French département) or their groups (a French région, a UK nation) | coloured |
| `rivers`, `reliefs`, `waters` | names: rivers; mountains, deserts, plains, peninsulas, islands; oceans, seas, gulfs, straits, canals, lakes | blue lines; tinted areas; a ring when too small to see |
| `groups` | `(legend: …, countries: …, regions: …, colour: "blue")`; at most 8 groups and zones together | each in its own colour (`colour`: one of the 8 named, else the next left), in the legend |
| `zones` | `(legend: …, countries: …, regions: …, places: …, around: …, shape: json("area.geojson"), colour: "pink")` | an outlined, tinted area (`shape`: a GeoJSON of one's own, its polygons and holes), in the legend |
| `circles` | `(values: ("Tokyo": 37.4, …), unit: "million people")`, your numbers or `population(…)`'s | proportional circles on the cities, their unit in the legend |
| `shades` | `(values: ("France": 119, …), unit: "inhabitants per km²", classes: 4, breaks: (50, 100))`, a country's or a region's value each | a choropleth: each in its class's shade, light to dark (greys in black and white), the classes' bounds and the unit in the legend |
| `routes` | `(legend: …, places: (…), by: "sea" or "land", colour: "red")` | an arrowed line; by sea it finds its way over the water |
| `flows` | `(from: …, to: …, legend: …, value: …, label: …, colour: "green")`, an end of several places `(places: (…), name: "…")` | curved arrows, one colour for each legend, as wide as their value, the label written on them |
| `points` | `(at: "Rouen" or (lat, lon), name: …, icon: "harbor", legend: …)` | a dot and its name (a place's, or `name` by coordinates), or an icon, in the legend |
| `lines` | `(name: …, through: ((lat, lon), …), shape: json("way.geojson"), style: "wall")` | a line through its points (or a GeoJSON's lines, `shape` in place of `through`), in the legend |
| `frame` | a continent, a part of the world, a country, a region, a sea | the map cut to it |
| `pole` | `"north"` or `"south"` | a map centred on the pole |
| `labels` | `auto`, `true`, `false`, `"numbers"`, or each kind's `(countries: …, cities: …, regions: …, rivers: …, reliefs: …, waters: …)`, each `auto`, `true`, `false` or `"numbers"` | the names written: `auto` the map's choice (the countries' when two or more are shown), `true` all (the grouped countries' too), `false` none, `"numbers"` a number in place of each name (an exercise's map); one place's, asked among its kind's as `(name: "Po", label: false)` or `label: 2` |
| `insets` | `true`, `false` | far lands in insets (on a map of countries, cities, regions, rivers, reliefs and waters alone), or where they lie |
| `locator` | `true`, `false` | a small map of where the map lies in a corner (the world or its part around, the map's frame in red), in the corner it hides least; none on a map centred on a pole |
| `scale` | `true`, `false` | a scale bar in kilometres under the map, true at its middle latitude (none on a map taller than 80° of latitude, the world's) |
| `north` | `true`, `false` | a north arrow under the map, on its right (refused on a map centred on a pole) |
| `parallels` | `true`, `false` | the equator, the tropics and the polar circles the map crosses, dashed and named |
| `print` | `"colour"`, `"bw"` | `"bw"`: groups and zones in black patterns, for a page printed in black and white |
| `icon-set` | `auto` (the map's own 45), `none`, or your function | what draws the points' icons |
| `width`, `height` | lengths (`8cm`, `7cm`) | the most room the map takes |
| `detail` | a length (`1pt`) | the least distance between two points of an outline on the page: `1pt` by default; `2pt` a map lighter, its coasts a little smoother (Notosaurus's figures) |
| `lang` | `auto`, a language's code, `none` | the labels' language: the document's by default |

Your own defaults, once: `#let my-map = map.with(lang: "fr", print: "bw")`.

A map of a past year (`year: 1914`) is drawn by
[notosaurus-atlas-history](https://github.com/cchabanois/notosaurus-atlas/tree/v0.25.1/packages/notosaurus-atlas-history),
whose `map` is this one with the borders of that year.

## Data and licences

The package is under `MIT AND Unicode-3.0 AND CC0-1.0`:

- The code (`lib.typ`, `internal.typ` and the other `.typ` files) is under the MIT License (`LICENSE`).
- The countries' outlines, cities, regions, rivers, reliefs and waters come from
  [Natural Earth](https://www.naturalearthdata.com/), which is in the public domain.
- The places of history lessons, the straits and the names of regions, nations and rivers come from
  [Wikidata](https://www.wikidata.org/) (CC0).
- The countries' usual names come from [Unicode CLDR](https://cldr.unicode.org/), under the
  Unicode License v3 (`LICENSE-CLDR`).
- The icons (`icons.json`) are [Maki](https://github.com/mapbox/maki)'s 8.0.1, by Mapbox, under
  CC0 1.0 (`LICENSE-Maki`).

Made with Natural Earth. Free vector and raster map data @ [naturalearthdata.com](https://www.naturalearthdata.com/).

`NOTICE` says which file is under what. Versions up to 0.19.0 (one package then) were
AGPL-3.0-or-later.

Source, build and tests: https://github.com/cchabanois/notosaurus-atlas

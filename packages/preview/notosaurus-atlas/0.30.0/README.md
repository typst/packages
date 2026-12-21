# notosaurus-atlas

A ready-made school atlas for Typst: `map()` draws a map of today's world from names only, never
a coordinate or an outline.

**[Try the live demo →](https://cchabanois.github.io/notosaurus-atlas/demo.html)** (Typst in your browser: edit a map and see it drawn)

You name the countries, cities, regions, rivers, reliefs and waters, by their codes (the safe
way) or their names in English, French, German, Spanish, Italian or Portuguese. The atlas has the
places. The map frames them, colors them, writes their names in the document's language and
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
#import "@preview/notosaurus-atlas:0.30.0": map

#map(countries: "Spain", cities: ("Madrid", "Barcelona", "Seville"))
```

## Examples

A country, its cities, its rivers and its mountains:

![France with eight cities, four rivers and its mountains](examples/france.png)

```typ
#import "@preview/notosaurus-atlas:0.30.0": map
#set page(width: auto, height: auto, margin: 6pt)

#map(
  countries: "France",
  cities: ("Paris", "Lyon", "Marseille", "Toulouse", "Bordeaux", "Nantes", "Strasbourg", "Lille"),
  rivers: ("Seine", "Loire", "Garonne", "Rhône"),
  reliefs: ("Alps", "Pyrenees", "Massif Central", "Jura", "Vosges"),
)
```

Reliefs (a peak a ▲, a volcano a red one) and waters:

![Italy with the Alps, the Apennines, the Po Valley, Vesuvius, Etna and four seas](examples/italy-reliefs-waters.png)

```typ
#import "@preview/notosaurus-atlas:0.30.0": map
#map(
  countries: "Italy",
  reliefs: ("Alps", "Apennines", "Po Valley", "Vesuvius", "Etna"),
  waters: ("Adriatic Sea", "Tyrrhenian Sea", "Ionian Sea", "Ligurian Sea"),
  cities: ("Rome", "Milan", "Naples"),
)
```

The land in tints of its altitude (`elevation: true`), the legend giving each class:

![France's relief in tints of altitude, with its mountains, rivers and cities](examples/france-elevation.png)

```typ
#import "@preview/notosaurus-atlas:0.30.0": map
#map(
  countries: "France",
  cities: ("Paris", "Lyon", "Marseille", "Toulouse", "Bordeaux"),
  rivers: ("Seine", "Loire", "Garonne", "Rhône"),
  reliefs: ("Alps", "Pyrenees", "Massif Central", "Jura", "Vosges", "Armorican Massif", "Paris Basin"),
  elevation: true,
)
```

Groups, each in its own color, with a legend:

![The European Union's founders and its other members](examples/european-union.png)

```typ
#import "@preview/notosaurus-atlas:0.30.0": map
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
#import "@preview/notosaurus-atlas:0.30.0": map
#map(routes: (
  (legend: "Vasco da Gama (1497–1498)", places: ("Lisbon", "Cape of Good Hope", "Mombasa", "Calicut"), by: "sea"),
))
```

Proportional circles. Here the numbers are the UN's (World Urbanization Prospects 2018), given
with the map:

![The largest cities of the Americas sized by their population in 2018](examples/megacities.png)

```typ
#import "@preview/notosaurus-atlas:0.30.0": map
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
`#import "@preview/notosaurus-atlas:0.30.0": map, population`.

A country's far lands, each in an inset:

![France with its overseas départements in insets](examples/france-overseas.png)

```typ
#import "@preview/notosaurus-atlas:0.30.0": map
#map(
  countries: ("France", "Guadeloupe", "Martinique", "Guyane", "La Réunion", "Mayotte"),
  cities: ("Paris", "Cayenne"),
)
```

Places too close to be told apart, enlarged in an inset titled by their region (`zoom: auto`, the
default), the area a rectangle on the map:

![France with Paris, Roissy, La Défense and Rungis in a zoom inset](examples/france-zoom.png)

```typ
#import "@preview/notosaurus-atlas:0.30.0": map
#map(
  countries: "France",
  cities: ("Paris", "Roissy", "La Défense", "Rungis", "Le Havre", "Lyon", "Marseille", "Toulouse"),
)
```

Points with icons of the map's own (45 of Maki's), the legend saying what they stand for:

![France's ports and industrial cities with icons](examples/france-ports-industry.png)

```typ
#import "@preview/notosaurus-atlas:0.30.0": map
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

Icons of your own, a country's flag on it with [flagada](https://typst.app/universe/package/flagada):
a point at a country is its icon where the map names it, and `icon-set` draws each icon's word,
here the country's two-letter code.

![Six countries of Europe, each with its flag](examples/flags.png)

```typ
#import "@preview/notosaurus-atlas:0.30.0": map
#import "@preview/flagada:1.0.1": flag
#let flags(word, size: 10pt) = box(stroke: 0.4pt + luma(140), flag(word, height: size * 1.1))

#map(
  countries: ("France", "Spain", "Portugal", "Italy", "Germany", "Poland"),
  labels: (countries: false),
  icon-set: flags,
  points: (
    (at: "France", icon: "FR"), (at: "Spain", icon: "ES"), (at: "Portugal", icon: "PT"),
    (at: "Italy", icon: "IT"), (at: "Germany", icon: "DE"), (at: "Poland", icon: "PL"),
  ),
)
```

One map by codes, its names written in the document's language (here French, then German):

![The same map in French and in German](examples/two-languages.png)

The [examples folder](https://github.com/cchabanois/notosaurus-atlas/tree/v0.30.0/packages/notosaurus-atlas/examples) has more: regions, flows, a polar view, names in German.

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
| `regions` | ISO 3166-2 codes (`"FR-BRE"`) or names of a shown country's first-level divisions (a US state, a French département) or their groups (a French région, a UK nation) | colored |
| `rivers`, `reliefs`, `waters` | names: rivers; mountains, deserts, plains, peninsulas, islands, peaks and volcanoes (`"mont Blanc"`, `"Etna"`), landforms with no outline (`"Bassin parisien"`, `"plaine du Pô"`); oceans, seas, gulfs, straits, canals, lakes | blue lines; tinted areas, a peak's ▲ (a volcano's red, its top cut), a landform's name at its place; a ring when too small to see |
| `groups` | `(legend: …, countries: …, regions: …, color: "blue")`; at most 10 groups and zones together | each in its own color (`color`: one of the 10 named, else the next left), in the legend |
| `zones` | `(legend: …, countries: …, regions: …, places: …, around: …, shape: json("area.geojson"), color: "pink")`; or a GeoJSON's features by a property, `(shape: json("areas.geojson"), key: "name")` | an outlined, tinted area (`shape`: a GeoJSON of one's own in WGS 84, its polygons and holes), in the legend; by `key`, a zone each value of its features' property |
| `circles` | `(values: ("Tokyo": 37.4, …), unit: "million people")`, your numbers or `population(…)`'s | proportional circles on the cities, their unit in the legend |
| `shades` | `(values: ("France": 119, …), unit: "inhabitants per km²", classes: 4, breaks: (50, 100), center: 100)`, a country's or a region's value each; 2 to 9 classes (6 in black and white); or a GeoJSON's features, `shape: json("cantons.geojson")`, each valued by its name (`key: "name"`, the property holding it) or its own (`value: "density"`, the property holding it) | a choropleth: each in its class's shade, light to dark (grays in black and white), or diverging from `center` (red under it, blue over it), the classes' bounds and the unit in the legend |
| `routes` | `(legend: …, places: (…), by: "sea" or "land", color: "red")` | an arrowed line; by sea it finds its way over the water |
| `flows` | `(from: …, to: …, legend: …, value: …, label: …, color: "green")`, an end of several places `(places: (…), name: "…")` | curved arrows, one color for each legend, as wide as their value, the label written on them |
| `points` | `(at: "Rouen" or (lat, lon), name: …, icon: "harbor", legend: …)`; `at` a country, its icon where the map names it; or a GeoJSON's Points, `(shape: json("sites.geojson"), key: "name", icon: …)` | a dot and its name (a place's, or `name` by coordinates), or an icon, in the legend |
| `lines` | `(name: …, through: ((lat, lon), …), shape: json("way.geojson"), style: "wall")` | a line through its points (or a GeoJSON's lines, `shape` in place of `through`), in the legend |
| `frame` | a continent, a part of the world, a country, a region, a sea | the map cut to it |
| `pole` | `"north"` or `"south"` | a map centered on the pole |
| `projection` | `auto`, `"equirectangular"`, `"albers"`, `"lambert"`, `"equal-earth"` | `auto`: an Albers equal-area conic on a large frame of the middle latitudes (Russia, Canada, the United States, Europe: 20° of latitude and 30° of longitude at least, its middle between 20° and 75°, 10° off the equator), Lambert's azimuthal equal-area on another continent (Africa, South America, Asia whole, Australia: 30° by 30° at least), Equal Earth on the world (200° of longitude or more, centered on Greenwich), their areas true; centered on its pole what reaches one (Antarctica, as `pole` draws it); equirectangular else (a country, a region, a world of routes across the Pacific); `"equirectangular"` a map as earlier versions drew it; a zoom asked by its places on an equirectangular map only |
| `labels` | `auto`, `true`, `false`, `"numbers"`, or each kind's `(countries: …, cities: …, regions: …, rivers: …, reliefs: …, waters: …)`, each `auto`, `true`, `false` or `"numbers"` | the names written: `auto` the map's choice (the countries' when two or more are shown), `true` all (the grouped countries' too), `false` none, `"numbers"` a number in place of each name (an exercise's map); one place's, asked among its kind's as `(name: "Po", label: false)` or `label: 2` |
| `insets` | `true`, `false` | far lands in insets (on a map of countries, cities, regions, rivers, reliefs and waters alone), or where they lie |
| `zoom` | `auto`, `false`, the names of places the map marks (`"Paris"`, `("Paris", "La Défense")`) | marks too close to be told apart (cities' dots, points' icons, peaks' ▲) enlarged in an inset titled « A · their region » and how much it enlarges (×N), its regions' borders and rivers drawn (a scale bar with `scale`), in a corner of the map that hides nothing of it (two lines leading to it), else under it, their names written there; on the map, their area a rectangle of the inset's proportions lettered A, the main place's dot and name kept in it; ×20 at most, never finer than 1:2,000,000 (towns too close even so: one dot, their names joined, « Valparaíso – Viña del Mar »): `auto` where the map finds them (two insets at most, of 10 places each at most, on any projection, the insets equirectangular; none with routes, flows or circles, nor centered on a pole), `false` none, names an inset of those places and the marks crowding them |
| `locator` | `true`, `false` | a small map of where the map lies in a corner (the world or its part around, the map's frame in red), in the corner it hides least; none on a map centered on a pole |
| `scale` | `true`, `false` | a scale bar in kilometres under the map, true at its middle latitude (none on a map taller than 80° of latitude, the world's) |
| `north` | `true`, `false` | a north arrow under the map, on its right (refused on a map centered on a pole) |
| `parallels` | `true`, `false` | the equator, the tropics and the polar circles the map crosses, dashed and named |
| `grid` | `false`, `true`, a step in degrees (`10`) | meridians and parallels at that step (`true`: the first of 1, 2, 5, 10, 15, 20 and 30° drawing ten lines or fewer across the map's longer way, fewer on a frame of a few degrees), each labelled in degrees on the map's edges, its hemisphere's letter in the map's language (`45° N`, `5° O` in French, `5° W` in English): to read a place's latitude and longitude; centered on a pole, circles round it and rays from it |
| `elevation` | `false`, `true` | the land in tints of its altitude (under 200 m, 200–500, 500–1,000, 1,000–2,000, 2,000–3,000, over 3,000 m; the ice white), its legend in the page's language, from NOAA's ETOPO 2022; grays in black and white; regions asked outlined, zones their dashed line, a flow's end of several countries its outline, reliefs their name alone beside it; refused with groups or shades |
| `print` | `"color"`, `"bw"` | `"bw"`: groups and zones in black patterns, the elevation in grays, for a page printed in black and white |
| `icon-set` | `auto` (the map's own 45), `none`, or your function | what draws the points' icons |
| `width`, `height` | lengths (`8cm`, `7cm`) | the most room the map takes |
| `detail` | a length (`1pt`) | the least distance between two points of an outline on the page: `1pt` by default; `2pt` a map lighter, its coasts a little smoother (Notosaurus's figures) |
| `lang` | `auto`, a language's code, `none` | the labels' language: the document's by default |
| `lenient` | `false`, `true` | `true`: what would stop the map for a name the atlas lacks (a country, a city, a region, a river, a route's or a flow's place, the frame, a shades' name no feature of its shape has), a color not among the 10, an unknown key or icon word, a place `zoom` names that the map does not mark, left out instead, the rest drawn; each said in the map's metadata, `typst query doc.typ "<notosaurus-atlas-left-out>"` |

Your own defaults, once: `#let my-map = map.with(lang: "fr", print: "bw")`.

The atlas writes American English, as Typst does (`color`, `center`, `print: "color"`); the
British spellings its earlier versions documented (`colour`, `centre`, `print: "colour"`) are
taken too.

A map of a past year (`year: 1914`) is drawn by
[notosaurus-atlas-history](https://github.com/cchabanois/notosaurus-atlas/tree/v0.30.0/packages/notosaurus-atlas-history),
whose `map` is this one with the borders of that year.

## Data and licences

The package is under `MIT AND Unicode-3.0 AND CC0-1.0`:

- The code (`lib.typ`, `internal.typ` and the other `.typ` files) is under the MIT License (`LICENSE`).
- The geometry plugin (`geometry.wasm`, built from the repository's `plugin/`) is under the MIT License
  (`LICENSE`); the code of others compiled into it (Rust's standard library, dlmalloc, libm, unicode-segmentation) under the MIT
  License too, their notices in `LICENSE-Rust`.
- The countries' outlines, cities, regions, rivers, reliefs and waters come from
  [Natural Earth](https://www.naturalearthdata.com/), which is in the public domain.
- The places of history lessons, the straits, the peaks and landforms Natural Earth lacks, which
  peaks are volcanoes, and the names of regions, nations, rivers and peaks come from
  [Wikidata](https://www.wikidata.org/) (CC0).
- The countries' usual names come from [Unicode CLDR](https://cldr.unicode.org/), under the
  Unicode License v3 (`LICENSE-CLDR`).
- The icons (`icons.json`) are [Maki](https://github.com/mapbox/maki)'s 8.0.1, by Mapbox, under
  CC0 1.0 (`LICENSE-Maki`).
- The elevation's tints (`elevation/`) come from NOAA's
  [ETOPO 2022](https://www.ncei.noaa.gov/products/etopo-global-relief-model) relief model, CC0 1.0
  (NOAA National Centers for Environmental Information, 2022: ETOPO 2022 15 Arc-Second Global
  Relief Model, [doi:10.25921/fd45-gt74](https://doi.org/10.25921/fd45-gt74)), the ice from
  Natural Earth's glaciated areas.

Made with Natural Earth. Free vector and raster map data @ [naturalearthdata.com](https://www.naturalearthdata.com/).

`NOTICE` says which file is under what. Versions up to 0.19.0 (one package then) were
AGPL-3.0-or-later.

Source, build and tests: https://github.com/cchabanois/notosaurus-atlas

# daily-scoop

Supplement Facts panels for Typst: the label format that US dietary supplements
use instead of Nutrition Facts. You list the amounts. The package works out each
percent Daily Value, places the bars, and adds the footnotes the panel needs.

![Two Supplement Facts panels: a powder with nutrients and two other dietary ingredients, and a caplet with per serving and per day columns](example.png)

```typ
#import "@preview/daily-scoop:0.1.0": *

#supplement-facts(
  serving-size: [1 scoop (5 g)],
  servings: 30,
  calories(20),
  nutrient("carbohydrate", 1),
  plain("Total Sugars", 1, unit: "g", indent: 1),
  nutrient("protein", 3, corrected: 2.4),
  nutrient("vitamin-c", 60, source: [as ascorbic acid]),
  ingredient("Example dairy powder", 2, unit: "g"),
)
```

## Lines

- `calories(amount)`: the calorie line.
- `nutrient(key, amount, name: auto, source: none, corrected: none)`: a nutrient
  with a Daily Value. `amount` is a number in the label unit (see the table).
  Protein shows a percent only if you pass `corrected`, the grams after the
  correction for protein quality.
- `plain(name, amount, unit: none, indent: 0, mark: true)`: a line without a
  Daily Value that belongs with the nutrients, such as total sugars.
- `ingredient(name, amount, unit: "mg", source: none, contains: none)`: any other
  dietary ingredient. It goes below the second heavy bar with a dagger.
  `contains` prints an indented list, for example the parts of a blend.

Lines are printed in the order you give them, nutrients first.

## Panel options

`supplement-facts` needs `serving-size` and also accepts:

- `servings`: servings per container.
- `per-day`: number of servings a day. Adds "per day" columns.
- `per-day-label`: heading for those columns, such as `[Per Day (3 caplets)]`.
- `group`: `"adult"` (default, includes children 4 and older), `"toddler"`
  (children 1 through 3) or `"pregnancy"` (pregnant or lactating women). Changes
  the Daily Values and the heading.
- `width` (default `3.2in`), `size` (default `8pt`) and `font`.

```typ
#import "@preview/daily-scoop:0.1.0": *

#supplement-facts(
  serving-size: [1 caplet],
  servings: 90,
  per-day: 3,
  per-day-label: [Per Day (3 caplets)],
  width: 4.2in,
  nutrient("calcium", 300, source: [as calcium citrate]),
  nutrient("magnesium", 100),
)
```

## Only the numbers

```typ
#import "@preview/daily-scoop:0.1.0": daily-value, percent-dv

#daily-value("iron", group: "pregnancy") mg is the Daily Value, so 9 mg is
#percent-dv("iron", 9, group: "pregnancy").
```

Percentages are rounded to the nearest whole number. Fat, carbohydrate, sodium
and the other nutrients with a Daily Reference Value print `<1%` when a small
amount would round to zero.

## Nutrient keys

| Unit | Keys |
| --- | --- |
| g | `fat`, `saturated-fat`, `carbohydrate`, `fiber`, `added-sugars`, `protein` |
| mg | `cholesterol`, `sodium`, `potassium`, `calcium`, `iron`, `phosphorus`, `magnesium`, `zinc`, `copper`, `manganese`, `chloride`, `choline`, `vitamin-c`, `vitamin-e`, `thiamin`, `riboflavin`, `niacin`, `vitamin-b6`, `pantothenic-acid` |
| mcg | `vitamin-a`, `vitamin-d`, `vitamin-k`, `vitamin-b12`, `biotin`, `iodine`, `selenium`, `chromium`, `molybdenum` |
| mcg DFE | `folate` |

The values come from 21 CFR 101.9(c)(8)(iv) and (c)(9), and the layout follows
21 CFR 101.36, both read in December 2026.

## Limits

This is a drawing and arithmetic aid for drafts, teaching and documentation. It
does not round the amounts for you, check which lines are mandatory, or make a
label compliant. There is no column set for infants. Check a real package
against the regulation.

Written with AI assistance and tested with Typst 0.15.1. MIT license, see
[LICENSE](LICENSE).

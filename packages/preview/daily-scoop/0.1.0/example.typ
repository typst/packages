#import "@preview/daily-scoop:0.1.0": *
#set text(font: "Liberation Sans")
#set page(width: auto, height: auto, margin: 8pt, fill: white)
#grid(columns: 2, gutter: 12pt,
  supplement-facts(
    serving-size: [1 scoop (5 g)], servings: 30,
    calories(20),
    nutrient("carbohydrate", 1),
    plain("Total Sugars", 1, unit: "g", indent: 1),
    nutrient("protein", 3, corrected: 2.4),
    nutrient("vitamin-c", 60, source: [as ascorbic acid]),
    nutrient("vitamin-d", 10),
    nutrient("calcium", 130),
    nutrient("zinc", 5.5),
    ingredient("Example dairy powder", 2, unit: "g"),
    ingredient("Example berry extract", 1250, contains: [Blueberry, cranberry]),
  ),
  supplement-facts(
    serving-size: [1 caplet], servings: 90, per-day: 3, per-day-label: [Per Day (3 caplets)], width: 4.2in,
    nutrient("calcium", 300, source: [as calcium citrate]),
    nutrient("magnesium", 100),
    nutrient("zinc", 2),
    ingredient("Example herb powder (leaf)", 150),
  ),
)

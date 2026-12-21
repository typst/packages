# Pipfolio

Keep questions and answers together while writing a backgammon exercise sheet. Each pair produces a numbered prompt with two lines for working and a matching solution on a separate page.

```typ
#import "@preview/pipfolio:0.1.0": worksheet

#worksheet((
  ([You start with 167 pips. Play 8/5 and 6/5. How many remain?],
   [163. The two checkers advanced three pips and one pip.]),
  ([Your two remaining checkers are on points three and five. What is your count?],
   [Eight. Checkers already borne off contribute zero.]),
))
```

Pass a sequence of pairs of Typst content blocks. The first is the question and the second is the answer. Use `worksheet(items, lang: "de")` for German headings or `lang: "fr"` for French. English (`"en"`) is the default. Exercise text stays yours. Keep each question short enough to fit on one page.

For a new exercise, record a roll during a [backgammon game](https://boardgammon.com/) and ask the class to explain the change in distance. Maintained by the Boardgammon team.

In a source checkout, use `#import "lib.typ": worksheet` in the same directory in place of the package import.

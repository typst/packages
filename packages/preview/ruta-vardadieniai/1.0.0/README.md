# ruta-vardadieniai

Lithuanian name days (*vardadieniai*) for Typst: the names celebrated on any date of the year
(366 days including 29 February, 3177 name–day pairs) and the dates of any name.
The data is the [Lithuanian name day calendar](https://dovanasuvardu.lt/vardadieniai/) by [Dovanos su vardu](https://dovanasuvardu.lt/).

```typ
#import "@preview/ruta-vardadieniai:1.0.0": names-on, names-on-date, days-for, names-text

Vardadieniai kovo 4 d.: #names-text(3, 4)

Šiandien: #names-on-date().join(", ")

Kazimieras: #days-for("Kazimieras").join(", ")
```

## Functions

- `names-on(month, day)` – array of names celebrated on that day;
- `names-on-date(date: datetime.today())` – the same for a `datetime`;
- `days-for(name)` – array of days (`"MM-DD"`) on which the name is celebrated;
- `names-text(month, day, sep: ", ")` – the names joined into one string;
- `calendar` – the whole dictionary `{"MM-DD": (names)}`.

Within a day, the names listed by every checked calendar come first, rarer (mostly Baltic) names follow.
Names are in the nominative case.

More: [name days by month](https://dovanasuvardu.lt/vardadieniai/), [today's name days](https://dovanasuvardu.lt/vardadieniai-siandien/),
[name day greetings](https://dovanasuvardu.lt/sveikinimai-su-vardadieniu/).

## License

Code – MIT. Name day data (`vardadieniai.json`) – CC BY-SA 4.0,
source: [Dovanos su vardu – Lietuvos vardadienių kalendorius](https://dovanasuvardu.lt/vardadieniai/).

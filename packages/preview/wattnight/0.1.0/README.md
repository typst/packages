# wattnight

Power budgets for camping, vans and boats. List what you plug in and for how long: `wattnight` shows what uses the most, how long the battery lasts and what a solar panel changes.

![A table of appliances with bars, and the charge of the battery over five days](example.png)

```typ
#import "@preview/wattnight:0.1.0": budget-table, charge-chart

#let trip = arguments(
  capacity: 100,
  volts: 12,
  solar: 60,
  sun: 4,
  (name: "Fridge", watts: 45, hours: 8),
  (name: "Lamp", watts: 5, hours: 4, quantity: 2),
  (name: "Phone", watts: 10, hours: 2, quantity: 2),
)

#budget-table(..trip)
#charge-chart(days: 5, ..trip)
```

## Functions

| Function | Result |
| --- | --- |
| `budget-table(..loads)` | A table of the appliances and a sentence with the result; takes `accent` and `headings` |
| `charge-chart(days: 5, ..loads)` | The charge of the battery at the end of each day; takes `accent` |
| `budget(..loads)` | The numbers: a dictionary with `loads`, `used`, `solar`, `battery` (all in Wh) and `days` |

`days` is `none` when the sun covers the daily use. An appliance is a dictionary with `name`, `watts`, `hours` of running a day and, if there is more than one, `quantity`. For a fridge, count only the hours in which its compressor runs.

All three functions take these arguments:

| Argument | Default | Meaning |
| --- | --- | --- |
| `capacity` | `100` | Battery capacity in Ah. For a power station rated in Wh, give the Wh and set `volts: 1` |
| `volts` | `12` | Battery voltage |
| `usable` | `80` | Percent of the capacity you are ready to use |
| `efficiency` | `100` | Percent of the energy left after inverter losses |
| `solar` | `0` | Power of the solar panel in W |
| `sun` | `0` | Hours of full sun a day |
| `solar-yield` | `70` | Percent of the panel power that reaches the battery |

The result is an estimate. Cold, the age of the battery and clouds all shorten it.

## License

MIT

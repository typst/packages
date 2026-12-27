# plugsum

What electric appliances cost to run in a year, for household budgets, reports and lessons. Appliances are given by power and hours of use, or by the yearly kWh from the energy label.

![A table with the yearly use and cost of a heater, a fridge, lamps and a television](example.png)

```typ
#import "@preview/plugsum:0.1.0": cost-table, payback-years

#cost-table(
  price: 0.25,
  (name: "Heater", watts: 1500, hours: 3, days: 120),
  (name: "Fridge", kwh: 180),
  (name: "Lamp", watts: 9, hours: 5, quantity: 6),
  (name: "Television", watts: 90, hours: 4),
)

A fridge that uses 120 kWh instead of 180 kWh and costs 60 € more pays back
in #calc.round(payback-years(180, 120, price: 0.25, extra: 60), digits: 1) years.
```

## Functions

| Function | Result |
| --- | --- |
| `cost-table(price: 0.25, ..appliances)` | A table with the yearly kWh, the cost and a total |
| `running-costs(price: 0.25, ..appliances)` | The numbers: an array with `name`, `quantity`, `kwh` and `cost` |
| `payback-years(old-kwh, new-kwh, price: 0.25, extra: 0)` | Years until a more economical appliance has paid back its higher price, or `none` |
| `decimals(value, digits)` | A number with a fixed count of decimals, as in `2.50` |

`price` is the price of one kWh; take it from your own bill. An appliance is a dictionary with a `name` and either:

- `kwh`, the yearly use from the energy label, or
- `watts` and `hours` of use a day, with the optional `days` of use a year (`365`) and `duty`, the percent of that time at full power (`100`).

`quantity` is `1` unless given. `cost-table` also takes `currency` (`"€"`), `sorted` (`true` puts the most expensive appliance first), `accent`, `headings` and `total`, so the table can be written in any language.

## License

MIT

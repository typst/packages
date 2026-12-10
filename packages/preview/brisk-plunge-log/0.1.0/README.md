# brisk-plunge-log

A printable logbook for a home cold plunge or ice bath (US Letter):

- **Cover page** — an ice reference table for *your* tub: pounds (or kilograms) of bagged ice, and bags, to bring tap water down to a few target temperatures; plus short before/after checklists.
- **Session pages** — date, water and air temperature, time in, rounds, and how you felt.

![Cover page](https://raw.githubusercontent.com/divelux/brisk-plunge-log/main/thumbnail.png)

## Usage

```typ
#import "@preview/brisk-plunge-log:0.1.0": plunge-log

#plunge-log(
  owner: "Your name",
  tub: "Backyard tub",
  volume: 100,      // gallons (units: "us") or liters (units: "metric")
  units: "us",
  bag: 10,          // bag size in lb or kg; none hides the bag count
  pages: 2,         // number of session pages
)
```

Or start a project with `typst init @preview/brisk-plunge-log`.

Other options: `rows` (sessions per page, default 22) and `accent` (a color).

The ice math is also available on its own:

```typ
#import "@preview/brisk-plunge-log:0.1.0": ice-needed, ice-table
#ice-needed(100, 65, 50)                       // ≈ 91.0 (lb)
#ice-needed(400, 18, 10, units: "metric")      // kg
#ice-table(400, units: "metric", bag: 5)
```

It is an energy balance with the heat of fusion of ice (water 4.18 kJ/kg·°C, ice 2.05 kJ/kg·°C, melting 333.55 kJ/kg), bagged ice at 25 °F and 20 % extra heat for the tub, the air and your body unless you pass `loss` and `ice-temp`. Ice alone can't get water much below about 33 °F (0.5 °C). The numbers match the free web calculators by [DIVELUX Wellness](https://diveluxwellness.com/tools/ice-bath-ice-calculator/) and the npm package `cold-plunge-calc`.

## Safety

For general education only, not medical advice. Talk to your doctor before cold or heat exposure, especially if you have a heart condition, high blood pressure, are pregnant, or have Raynaud's. Start with short sessions, keep your head above water, don't plunge alone the first times and never after alcohol.

## License

MIT © DIVELUX Inc.

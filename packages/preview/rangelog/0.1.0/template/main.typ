#import "@preview/rangelog:0.1.0": *

#show: range-log.with(
  title: "Range log",
  shooter: "Your name",
  subtitle: "Winter 2026",
)

#range-session(
  date: "2026-11-30",
  range: "Pine Ridge Range, bay 3",
  firearm: "Glock 19 (Gen 5)",
  notes: "Indoor, 25 yd, slow fire",
)

#shots(
  (caliber: "9mm", rounds: 50, group: "2.5 in", notes: "115 gr FMJ, warm-up"),
  (caliber: "9mm", rounds: 100, group: "1.8 in", notes: "124 gr, slow fire from a rest"),
  (caliber: "9mm", rounds: 50, group: "3.1 in", notes: "Draw and fire, 7 yd"),
)

#range-session(
  date: "2026-12-06",
  range: "County line, 100 yd berm",
  firearm: "AR-15, 16 in",
  weather: "Overcast, 38 F, light wind",
)

#shots(
  (caliber: "556", rounds: 30, group: "1.4 MOA", notes: "55 gr, zero check"),
  (caliber: "556", rounds: 60, group: "1.1 MOA", notes: "77 gr OTM, prone"),
  (caliber: "22lr", rounds: 200, group: "", notes: "Plinking with the kids"),
)

= Ammo purchases

#ammo-log(
  (date: "2026-11-02", caliber: "9mm", store: "Local shop", rounds: 500, price: 129.99),
  (date: "2026-11-15", caliber: "556", store: "Online", rounds: 1000, price: 419.00),
  (date: "2026-11-20", caliber: "22lr", store: "Online", rounds: 1325, price: 89.95),
)

A 50-round box of #caliber("9mm") at \$18.99 works out to
#cost-per-round(18.99, 50), while a 1,000-round case of
#caliber("556") at \$419 is #cost-per-round(419, 1000).

#import "@preview/brisk-plunge-log:0.1.0": plunge-log

// Change these to your tub. units: "us" (gal, °F, lb) or "metric" (L, °C, kg).
#plunge-log(
  owner: "Your name",
  tub: "Backyard tub",
  volume: 100,
  units: "us",
  bag: 10,      // bag size in lb (or kg); none to hide the bag count
  pages: 2,
)

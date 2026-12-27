#import "@preview/linden-prices:0.1.0": price-report

// Replace both sample files with approved data. Set lang to "de" for German.
#price-report(
  csv("before.csv"),
  csv("after.csv"),
  lang: "en",
  reference: "K-42",
)

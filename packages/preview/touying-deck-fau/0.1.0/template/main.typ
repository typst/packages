#import "@preview/touying-deck-fau:0.1.0": *
#import "@preview/touying:0.6.3": config-info, alert

#show: fau-theme.with(
  config-info(
    title: [My Talk],
    short-title: [My Talk],
    subtitle: [A subtitle],
    author: [Jane Doe],
    institution: [Friedrich-Alexander-Universität Erlangen-Nürnberg],
    date: datetime.today(),
  ),
  institute: "FAU",
  aspect-ratio: "16-9",
  total-foot: true,
)

#title-slide()

= Section

== Slide

Hello #alert[world]!

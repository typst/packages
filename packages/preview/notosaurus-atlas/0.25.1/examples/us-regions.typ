// The United States: the four census regions, a group each
#import "@preview/notosaurus-atlas:0.25.1": map
#set page(width: auto, height: auto, margin: 6pt)

#map(
  countries: "United States",
  groups: (
    (legend: "Northeast", regions: ("Maine", "New Hampshire", "Vermont", "Massachusetts", "Rhode Island",
      "Connecticut", "New York", "New Jersey", "Pennsylvania")),
    (legend: "Midwest", regions: ("Ohio", "Michigan", "Indiana", "Illinois", "Wisconsin", "Minnesota",
      "Iowa", "Missouri", "North Dakota", "South Dakota", "Nebraska", "Kansas")),
    (legend: "South", regions: ("Delaware", "Maryland", "Virginia", "West Virginia", "Kentucky",
      "Tennessee", "North Carolina", "South Carolina", "Georgia", "Florida", "Alabama",
      "Mississippi", "Arkansas", "Louisiana", "Oklahoma", "Texas")),
    (legend: "West", regions: ("Montana", "Idaho", "Wyoming", "Colorado", "New Mexico", "Arizona",
      "Utah", "Nevada", "California", "Oregon", "Washington")),
  ),
  cities: ("Washington", "New York", "Chicago", "Houston", "Los Angeles"),
)

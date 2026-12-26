#import "@preview/soundcheck-rider:0.1.0": *

#show: rider.with(
  title: "The Night Shift",
  subtitle: "Five-piece band with a DJ set after the show",
  version: "1.0",
  date: datetime(year: 2027, month: 6, day: 1),
  lang: "en",
)

#facts(
  ("Date", "19 June 2027"),
  ("Place", "Courtyard, open air"),
  ("Guests", "250"),
  ("Stage", "6 × 4 m, 40 cm high"),
  ("Power", "3 × 16 A, separate circuits"),
  ("Get-in", "14:00, gate 2"),
)

= Contacts

#contacts(
  (role: "Band and tour", name: "First name Last name", phone: "+49 30 000000", mail: "tour@example.org"),
  (role: "Sound engineer", name: "First name Last name", phone: "+49 30 000000", mail: "sound@example.org"),
  (role: "Venue", name: "First name Last name", phone: "+49 30 000000", mail: "venue@example.org"),
  (role: "Rental company", name: "First name Last name", phone: "+49 30 000000", mail: "rental@example.org"),
)

= Running order

#schedule(
  ("14:00", "Get-in", "Stage and power are ready, van access to the stage"),
  ("16:00", "Sound check", "90 minutes, no guests on site"),
  ("18:00", "Doors"),
  ("19:30", "Show", "2 × 45 minutes, 20 minutes break"),
  ("21:20", "DJ set"),
  ("22:00", "Music off", "Check the noise permit for your site"),
  ("22:15", "Load-out"),
)

#pagebreak()

= Stage plot

#stage-plot(
  width: 6,
  depth: 4,
  margin: (x: 1.7, top: 0.3, bottom: 1.1),
  deck: (2, 1),
  riser(3, 3, w: 2, d: 2, height: 0.2),
  drums(3, 3.05, label: "Drums", ch: "1–6", at: bottom),
  amp(1.1, 3.4, label: "Bass", ch: 7),
  amp(4.9, 3.4, label: "Guitar", ch: 8),
  keys(0.8, 2.3, rot: -70deg, label: "Keys", ch: "9–10", at: bottom),
  booth(5.2, 2.2, w: 1.3, d: 0.6, label: "DJ", ch: "11–12", at: top),
  mic(1.9, 1.25, label: "Vocals 2", ch: 14, at: top),
  mic(3, 0.95, label: "Lead vocals", ch: 13, at: top),
  mic(4.1, 1.25, label: "Vocals 3", ch: 15, at: top),
  wedge(1.9, 0.5, label: "M1"),
  wedge(3, 0.35, label: "M2"),
  wedge(4.1, 0.5, label: "M3"),
  speaker(-0.8, 0.5, label: "PA left"),
  sub(-0.8, 1.35),
  speaker(6.8, 0.5, label: "PA right"),
  sub(6.8, 1.35),
  outlet(0.3, 3.7, circuit: 1),
  outlet(4.2, 3.7, circuit: 1),
  outlet(5.7, 3.7, circuit: 2),
)

= Input list

#input-list(
  ("Kick", "dynamic", "short boom"),
  ("Snare", "dynamic", "short boom"),
  ("Hi-hat", "condenser", "boom", "48 V"),
  ("Toms", "dynamic", "clip"),
  ("Overhead left", "condenser", "tall boom", "48 V"),
  ("Overhead right", "condenser", "tall boom", "48 V"),
  ("Bass", "DI, active", "–", "after the amp"),
  ("Guitar", "dynamic", "short boom"),
  ("Keys left", "DI", "–"),
  ("Keys right", "DI", "–"),
  ("DJ mixer left", "XLR, line level", "–"),
  ("DJ mixer right", "XLR, line level", "–"),
  ("Lead vocals", "dynamic, wireless", "straight", "own microphone"),
  ("Vocals 2", "dynamic", "boom"),
  ("Vocals 3", "dynamic", "boom"),
)

= Power plan

#power-plan(
  voltage: 230,
  breaker: 16,
  max-load: 80%,
  ("Backline", 1, 900, 1),
  ("DJ booth", 1, 120, 2),
  ("Mixing desk and wireless", 1, 180, 2),
  ("PA speakers, active", 2, 350, 2),
  ("Subwoofers, active", 2, 500, 2),
  ("LED lights", 12, 40, 3),
  ("Fog machine", 1, 1500, 3),
)

The figures come from the rating plates. On average, sound systems draw less.

= What we need from you

- Level, dry stage with a roof, edges marked
- Mixing position in the middle of the audience, 15 m from the stage
- One lockable room for five people

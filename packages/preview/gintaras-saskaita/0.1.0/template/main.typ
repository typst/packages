#import "@preview/gintaras-saskaita:0.1.0": saskaita

#show: saskaita.with(
  serija: "KS",
  numeris: "0042",
  data: datetime(year: 2026, month: 12, day: 1),
  terminas: datetime(year: 2026, month: 12, day: 15),
  pvm: 21,
  pardavejas: [
    UAB „Pavyzdys“ \
    Įmonės kodas 123456789 \
    PVM kodas LT123456789 \
    Gedimino pr. 1, Vilnius \
    A. s. LT12 3456 7890 1234 5678
  ],
  pirkejas: [
    MB „Bandymas“ \
    Įmonės kodas 987654321 \
    Laisvės al. 2, Kaunas
  ],
  prekes: (
    (pavadinimas: "Svetainės kūrimas", kiekis: 1, vnt: "vnt.", kaina: 1000),
    (pavadinimas: "Svetainės priežiūra", kiekis: 12, vnt: "mėn.", kaina: 49),
    (pavadinimas: "Konsultacija", kiekis: 1.5, vnt: "val.", kaina: "35.00"),
  ),
  israse: "Vardenis Pavardenis",
)

Šis dokumentas yra pavyzdys, o rekvizitai išgalvoti.

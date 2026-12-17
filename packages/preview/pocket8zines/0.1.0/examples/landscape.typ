#import "@preview/pocket8zines:0.1.0": panel-size, template

#set document(
  title: [Landscape layout example],
)

// Set up combined page.
#set page(margin: 10mm)

// Invoke the template.
#show: template(
  pdf: path("landscape.pdf"), // Comment this line to compile the initial PDF file.
  direction: ttb,
  start-at: -1,
)

// Set up individual pages.
#set page(
  margin: 5mm,
)
#set text(size: 1.5em)

#let calendar(from-date: auto, months: 3) = {
  if from-date == auto {
    let today = datetime.today()
    let today-month = today.month()
    let start-month = calc.rem(today-month - 1 + 1, 12) + 1
    let start-year = today.year() + if today-month > start-month { 1 } else { 0 }

    from-date = datetime(year: start-year, month: start-month, day: 1)
  }

  let from-month = from-date.month() - 1
  let months = range(from-month, from-month + months).map(it => {
    let year = from-date.year() + calc.quo(it, 12)
    let leap = calc.rem(year, 4) == 0 and (calc.rem(year, 100) != 0 or calc.rem(year, 400) == 0)
    let month = calc.rem(it, 12)
    let month-lengths = (31, if leap { 29 } else { 28 }, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)
    let days = month-lengths.at(month)
    let days-previous = month-lengths.at(month - 1)

    (
      start: datetime(year: year, month: month + 1, day: 1),
      days: days,
      days-previous: days,
    )
  })

  (
    year: months.at(0).start.year(),
    end-year: months.at(-1).start.year(),
    months: months,
  )
}
#let calendar = calendar()

#let two-page(..args) = grid(
  columns: 1fr,
  rows: 1fr,
  align: center,
  gutter: 10mm,
  ..args,
)

// Cover
#context page(
  height: panel-size().height * 2,
  background: box(
    fill: gradient.linear(
      ..{
        let map = color.map.spectral
        let len = map.len()
        let factor = 0.6

        map
          .enumerate()
          .map(((i, it)) => (
            it,
            (
              if i == 0 {
                0%
              } else if i == len - 1 {
                100%
              } else {
                100% * (1 - calc.pow((len - i) / len, factor))
              }
            ),
          ))
      },
      angle: -90deg,
    ),
    width: 100%,
    height: 100%,
  ),
)[
  #two-page(
    align: center,

    grid.cell(y: 1)[
      #let col = red.darken(60%)
      #set align(center + horizon)
      #set text(fill: col)

      #grid(
        rows: 2,
        inset: (y: 0.5em),

        text(size: 3em, weight: 700)[
          #calendar.year
          #if calendar.year != calendar.end-year [ – #str(calendar.end-year).slice(-2)]
        ],
        grid.hline(stroke: col),
        [COLORS],
      )
    ],
    grid.cell(y: 0, rotate(180deg, text(fill: white, lorem(5)))),
  )
]

#let picture(background, foreground, name, title: none) = {
  box(width: 100%, height: 100%, inset: 5mm, fill: background)[
    #set text(fill: foreground)

    #set align(center)
    #text(size: 2em, title)

    #set align(bottom + right)
    #text(size: 1.5em, name)\
    #background.to-hex()
  ]
}

// Months
#{
  calendar
    .months
    .zip((
      picture.with(blue, white)[COMMON BLUE],
      picture.with(red, white)[SIGNIFICANT RED],
      picture.with(green, white)[STATELY GREEN],
    ))
    .map(((month, picture)) => {
      let months = (
        ..([January], [February], [March], [April], [May], [June]),
        ..([July], [August], [September], [October], [November], [December]),
      )
      let start = {
        let weekday = month.start.weekday() - 1
        weekday + if weekday == 0 { 7 } else { 0 }
      }

      let soft = black.lighten(60%)
      show table.cell.where(y: 0): set text(0.8em, fill: soft) // Header

      context page(height: panel-size().height * 2)[
        #two-page(
          // Picture
          picture(title: months.at(month.start.month() - 1)),
          // Month
          table(
            rows: (1em,) + (1fr,) * 6,
            columns: (1fr,) * 7,
            stroke: soft,

            align: (_, y) => if y == 0 { center } else { right } + horizon,
            fill: (x, y) => if y == 0 or x >= 5 { black.transparentize(95%) },

            table.header([Mon], [Tue], [Wed], [Thu], [Fri], [Sat], [Sun]),

            ..range(7 * 6).map(i => {
              if i < start {
                text(soft, str(month.days-previous - (start - i)))
              } else if i >= start + month.days {
                text(soft, str(i - (start + month.days) + 1))
              } else {
                text(fill: if calc.rem(i, 7) == 6 { red } else { black }, str(i - start + 1))
              }
            }),
          ),
        )
      ]
    })
    .join()
}

#import "protocol.typ"
#import "png.typ"

#let _date(date) = {
  if date == auto { datetime.today().display("[year]-[month]-[day]") }
  else if type(date) == datetime { date.display("[year]-[month]-[day]") }
  else { date }
}

/// Renders a PlantUML source and returns the output file as bytes. Apart
/// from a few differences (see
/// #link(<differences-from-the-java-command-line>)[Differences from the Java
/// command line]), these bytes are exactly what the PlantUML command line
/// writes for the same source and options.
///
/// To show a picture, pass the bytes to `image`. For an SVG, set DejaVu Sans
/// as the text font (see the Limitations section of the README or the
/// manual).
///
/// ```example
/// #set text(font: "DejaVu Sans")
/// #image(plantuml("@startuml\nAlice -> Bob : hello\n@enduml"))
/// ```
///
/// When the source has a syntax error, the result is PlantUML's error
/// diagram, as on the command line. When the plugin itself fails, for
/// example on an unknown format or a refused option, the compilation stops
/// with the plugin's message.
///
/// -> bytes
#let plantuml(
  /// The PlantUML source, from `@startuml` to `@enduml`. The source can be
  /// a string, bytes or a path such as `path("diagram.puml")`.
  /// -> str | bytes | path
  source,
  /// The output format. The formats are those of the PlantUML command
  /// line: `format: "utxt"` gives the same file as
  /// `plantuml --format utxt`.
  /// - Pictures, for `image`: `"svg"`, `"png"`, `"pdf"`, and `"braille"`,
  ///   a PNG of dots.
  /// - Text: `"atxt"` (ASCII art) and `"utxt"` (Unicode art).
  /// - Files for other tools: `"latex"`, `"latex-no-preamble"`, `"eps"`,
  ///   `"eps-text"`, `"vdx"`, `"html5"`, `"xmi"`, `"xmi-argo"`,
  ///   `"xmi-star"`, `"xmi-script"`, `"scxml"` and `"graphml"`.
  ///
  /// `image` can show three of them, compared below:
  ///
  /// #table(
  ///   columns: (auto, 1fr, auto, 1fr),
  ///   [], [*SVG*], [*PNG*], [*PDF*],
  ///   [Stays sharp when zoomed], [yes], [no], [yes],
  ///   [Text can be selected and searched], [yes], [no], [yes],
  ///   [Can use any font (see #link(<text-in-diagrams>)[Text in diagrams])],
  ///   [yes (see #link(<letter-spacing-in-svg-diagrams>)[Letter spacing in
  ///   SVG diagrams])], [yes], [no (see
  ///   #link(<fonts-in-pdf-diagrams>)[Fonts in PDF diagrams])],
  ///   [Works with every Typst export], [yes], [yes], [no (see
  ///   #link(<pdf-diagrams>)[PDF diagrams])],
  ///   [Pixels can be processed], [no], [yes], [no],
  /// )
  ///
  /// In short, SVG suits most diagrams. PNG gives a raster image, for
  /// processing its pixels or for a reader that might not draw an SVG
  /// faithfully, such as a browser. PDF adds nothing when the document is
  /// exported as PDF, but on the web it can replace an uncertain SVG without
  /// going raster, if its font limitations are acceptable.
  /// -> str
  format: "svg",
  /// The day PlantUML treats as today: `%date` and `%now` return this day,
  /// and a gantt chart marks it as `today`. The accepted forms are
  /// `"YYYY-MM-DD"`, `"YYYY-MM-DDThh:mm:ssZ"` and a datetime. With `auto`,
  /// the day is the current date according to Typst, which
  /// `--creation-timestamp` and `SOURCE_DATE_EPOCH` can fix.
  /// -> auto | str | datetime
  date: auto,
  /// As its name implies, sets the locale of the diagram. The locale is a
  /// language tag#footnote[#link("https://en.wikipedia.org/wiki/IETF_language_tag")]
  /// such as `"fr-FR"` or `"de"`. It affects several elements and diagrams,
  /// for example how dates are written, with the day and month names in the
  /// language of the locale, or the descriptive names in a regex diagram.
  /// -> str
  locale: "en-US",
  /// The files the source refers to, with `!include`, `!theme`,
  /// `<img:...>`, `%load_json` or a URL. Each file is keyed by the exact
  /// name used in the source: for `!include storage.puml`, PlantUML reads
  /// the entry `"storage.puml"`. A value can be a string, bytes or a path,
  /// which Typst reads.
  /// -> dictionary
  resources: (:),
  /// Font files (TTF or OTF) for PlantUML, as bytes or paths, in addition
  /// to the DejaVu fonts the package embeds. Each file provides one family
  /// in one style. A diagram selects a family by name, with
  /// `skinparam defaultFontName`, and the `listfonts` diagram shows every
  /// family PlantUML can use.
  ///
  /// How the font is used depends on the output format:
  /// - in a PNG, PlantUML draws the text with the font;
  /// - in an EPS, the text becomes outlines of the font;
  /// - an SVG only names the font, so Typst needs the font too (see
  ///   #link(<text-in-diagrams>)[Text in diagrams]);
  /// - a PDF never contains the font, because PlantUML writes its text in
  ///   the standard PDF fonts (see
  ///   #link(<fonts-in-pdf-diagrams>)[Fonts in PDF diagrams]);
  /// - an `"eps-text"` file only names the font, so the program that opens
  ///   the file needs the font;
  /// - LaTeX output uses the fonts of the LaTeX document.
  /// -> array
  fonts: (),
  /// Integers that seed PlantUML's random draws, such as `%random`. A
  /// diagram can create several random generators, hence an array: each
  /// generator takes the next seed in turn, and `%random` uses one
  /// generator for the whole diagram. Without seeds, PlantUML uses fixed
  /// default ones. Either way, the diagram stays the same from one
  /// compilation to the next.
  /// -> array
  seeds: (),
  /// PlantUML command-line options, one string per argument, such as
  /// `("--dark-mode",)` or `("-DTITLE=Hello",)`. Options that do something
  /// other than draw a diagram, such as `-version` or `-help`, stop the
  /// compilation with an error. Options about input and output files are
  /// ignored, since the plugin cannot access files.
  ///
  /// The command line draws PNGs at 96 dpi, which looks blurry in a
  /// document, so the package draws them at 300 dpi by default. A
  /// resolution set here or in the source takes precedence, and
  /// `"-Sdpi=96"` restores the resolution of the command line.
  /// -> array
  cli: (),
  /// Sets environment variables for PlantUML. A diagram can read them with
  /// `%getenv`, and PlantUML also reads some of its own settings from them.
  /// For example, `PLANTUML_LIMIT_SIZE` sets the maximum size of the PNG
  /// images PlantUML draws, 4096 pixels by default, and only `env` can
  /// change it. To pass a value from the document to a diagram, writing the
  /// value directly into the source is simpler. `env` is mostly useful when
  /// the source already exists or is shared with other tools. The two
  /// examples show both cases: the version could have been written into the
  /// source, but only `env` can raise the size limit.
  /// -> dictionary
  env: (:),
) = {
  let render(cli) = protocol.call(
    protocol.to-bytes(source), _date(date), resources, fonts, seeds, locale, format, cli, env,
  )
  if format != "png" { return render(cli) }
  // The user's resolution must win, so the default comes first. The one
  // PlantUML used is the ratio to a 96 dpi drawing, since the source can
  // set its own and some diagrams (listfonts, ditaa, the error picture)
  // ignore it.
  let sharp = render(("-Sdpi=300",) + cli)
  let plain = render(cli + ("-Sdpi=96",))
  png.with-resolution(sharp, 96 * png.width(sharp) / png.width(plain))
}

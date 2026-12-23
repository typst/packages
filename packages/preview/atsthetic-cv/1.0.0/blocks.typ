#import "utils.typ": *
#import "@preview/valkyrie:0.2.2" as z

#let args-schema = z.dictionary((
  name: z.string(),
  title: z.content(),
  additional-info: z.content(optional: true),
  summary: z.content(),
  email: z.email(),
  socials: z.array(z.dictionary((
    type: z.content(),
    display: z.content(),
    url: z.string(),
  ))),
  colors: z.dictionary((
    foreground: z.color(),
    muted: z.color(),
    accent: z.color(),
  )),
  font-size: z.length(),
  font-family: z.string(),
))

/// Generate the building blocks of your cv
/// - name (str):
/// - title (content): Your current job title
/// - additional-info (content, none): Optional information to show under your
///   title
/// - summary (content): A summary to show under your socials
/// - email (str): Your email address, this is added to the document metadata
/// - socials (array): An array of dictionaries of socials
/// - colors (dictionary):Theme colors, with keys `foreground`, `muted`, and
///   `accent`, each a `color`
/// - font-size (length):
/// - font-family (str):
#let generate-blocks(
  ..args,
) = {
  let (
    name,
    title,
    additional-info,
    summary,
    email,
    socials,
    colors,
    font-size,
    font-family,
  ) = z.parse(args.named(), args-schema, scope: (
    "generate-blocks",
    "arguments",
  ))

  let init-cv(body) = {
    /**
     * Set rules
     */
    set document(
      title: "Curriculum Vitae / Resume",
      author: name + " <" + email + ">",
      keywords: ("cv", "resume"),
      date: datetime.today(),
    )

    set text(font: font-family, fill: colors.foreground, size: font-size)

    set page(margin: 24pt)

    /**
     * Show rules
     */
    show link: it => {
      let size = 0.75em
      [#text(it)#octique-inline(
          color: colors.accent,
          width: size,
          height: size,
          baseline: 0em,
          "link-external",
        )]
    }

    show heading.where(level: 4): set text(
      fill: colors.foreground.transparentize(30%),
    )

    body
  }

  /// A section is just a stylized heading
  let section(level: 2, radius: 2pt, body) = block(
    inset: (y: 0.5em),
    outset: (x: 1em),
    above: 1.5em,
    fill: colors.muted,
    width: 100%,
    radius: radius,
    heading(level: level, text(size: font-size, body)),
  )

  /// An activity can be a job position, education, certificate accomplishment,
  /// etc
  /// - right (content, none): What to display on the right side of the
  ///   activity. Can be period of time, level of proficiency, etc.
  /// - level (int): The heading level of an activity to be outlined
  /// - separator (boolean): Show or hide the left and right separator
  /// - separator-params (dictionary): `line` parameters for the separator
  /// - gutter (length): Gap in between the left, separator and right
  let activity(
    right: none,
    level: 3,
    href: none,
    separator: true,
    separator-params: (
      length: 100%,
      stroke: (
        dash: "loosely-dotted",
      ),
    ),
    gutter: 1em,
    body,
  ) = heading(level: level, grid(
    align: horizon,
    gutter: gutter,
    columns: (auto, 1fr, auto),
    if type(href) == type("") { link(href, body) } else { body },
    if separator {
      line(..separator-params)
    } else { none },
    if right != none {
      text(fill: colors.foreground.transparentize(30%), weight: "thin", [#text(
          fill: white.transparentize(100%),
          [ |],
        ) #right])
    } else { none },
  ))

  let socials-block(separator: h(1em)) = (
    [Email: #link("mailto:" + email, email)],
    ..socials.map(((type, display, url)) => [#type: #link(url, display)]),
  ).join(separator)

  /// Register one or more skill(s)
  /// - hide (boolean): Hide the skill(s) inline, use only for registration
  /// - separator (content): Inline separator if you are showing multiple skills
  /// - last (content, none): The last inline separator if you are showing multiple skills
  /// - weight (str): The font weight of inline skill(s)
  /// - category (str): Category of the skill(s) to aggregate
  /// - body (content, array): A single skill an array of skills
  let skill(
    hide: false,
    separator: ", ",
    last: none,
    weight: "bold",
    category,
    body,
  ) = {
    if last == none { last = separator }
    let multi = type(body) == array
    let skills = if multi { body } else { (body,) }
    let entry = text.with(weight: weight)
    let content = if multi {
      body.map(skill => entry(skill)).join(separator, last: last)
    } else {
      entry(body)
    }
    [#if not hide { content }#metadata((
        category: category,
        skills: skills,
      ))<skill>]
  }

  /// Show registered skills
  /// - sort (boolean): Sort categories by amount of skills
  let skills(sort: true) = context {
    let skill-dict = (:)
    for skill in query(<skill>) {
      let category = skill.value.category
      if skill-dict.keys().contains(category) {
        let new-skills = skill.value.skills
        let old-skills = skill-dict.at(category)

        let duplicate = new-skills.find(skill => old-skills.contains(skill))
        if (duplicate != none) {
          warn(
            "Found duplicate skill '"
              + to-string(duplicate)
              + "' in '"
              + category
              + "'",
          )
        }

        skill-dict.at(category) += new-skills
      } else {
        skill-dict.insert(skill.value.category, skill.value.skills)
      }
    }

    let skill-list = skill-dict.pairs()
    if sort {
      skill-list = skill-list.sorted(
        key: s => s.last().len(),
        by: (l, r) => l >= r,
      )
    }

    grid(
      columns: (auto, auto),
      align: (right, left),
      gutter: 1em,
      ..skill-list
        .map(((k, v)) => (
          [*#k*: ],
          v
            .dedup()
            .map(skill => box(
              fill: colors.muted,
              inset: (x: 3pt),
              outset: (y: 2pt),
              radius: 2pt,
              skill,
            ))
            .join([, ]),
        ))
        .flatten(),
    )
  }

  let header(profile-image: none, radius: 3pt) = {
    let with-image = profile-image != none
    assert(
      not with-image or type(profile-image) == path,
      message: "profile-image must be a path, e.g. path(\"profile.webp\")",
    )

    let content = [
      // name
      = #block(inset: (bottom: 0.2em), text(size: 1.5em, name))

      // job title
      #block(text(size: 1.5em, title))
      #if additional-info != none { additional-info }
      #line(length: 100%, stroke: colors.muted)
      #socials-block()

      #summary
    ]

    block(
      fill: colors.muted,
      outset: (x: 1em),
      inset: (y: 1.3em),
      width: 100%,
      radius: radius,
      if with-image {
        layout(size => {
          context {
            let gutter = 1em
            let natural = measure(image(profile-image))
            let aspect = natural.width / natural.height
            let available-width = size.width - font-size
            // Avoid runaway layouts for very wide images by capping the
            // image at 40% of the available width.
            let max-image-width = available-width * 0.4
            let max-image-height = max-image-width / aspect

            let height = 0pt
            for _ in range(20) {
              let width = available-width - aspect * height
              if width <= 0pt { break }
              let content-block = block(width: width, content)
              let next-height = measure(content-block, width: width).height
              next-height = calc.min(next-height, max-image-height)
              if calc.abs(next-height - height) <= 0.01pt {
                height = next-height
                break
              }
              height = next-height
            }

            let image-width = aspect * height
            let content-width = available-width - image-width
            let content-block = block(width: content-width, content)

            grid(
              columns: (image-width, 1fr),
              gutter: gutter,
              align: top,
              block(
                radius: 3pt,
                clip: true,
                width: image-width,
                height: height,
                image(profile-image, width: 100%, height: 100%, fit: "contain"),
              ),
              content-block,
            )
          }
        })
      } else {
        grid(
          columns: (auto, 1fr),
          content,
        )
      },
    )
  }

  (
    header: header,
    section: section,
    activity: activity,
    skill: skill,
    skills: skills,
    init-cv: init-cv,
  )
}

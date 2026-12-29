#let _get_variant_path(lang, variant) = {
  /* any other lang, assume english logos */
  if variant == "color" {
    if lang == "nl" { "kleur" } else { "color" }
  } else if variant == "white" {
    if lang == "nl" { "wit" } else { "white" }
  } else if variant == "color-on-white" {
    if lang == "nl" { "kleur-op-wit" } else { "color-on-white" }
  } else {
    panic("Wrong variant: " + repr(variant))
  }
}

#let faculty(
  faculty,
  lang: auto,
  format: "png",
  /// "white", "color" (both transparant) or "color-on-white"
  variant: "color",
  ..
) = {
  if faculty == none {
    return none
  }
  let fclty = upper(faculty)
  lang    = if lang == auto { text.lang } else { lang }
  variant = _get_variant_path(lang, variant)

  if lang == "nl" {
      path("icoon_UGent_"+fclty+"_NL_RGB_2400_"+variant+"."+format)
  } else /* any other lang, assume english logos */ {
      path("icon_UGent_"+fclty+"_EN_RGB_2400_"+variant+"."+format)
  }
}
#let _faculty = faculty

#let ugent(
  lang: auto,
  format: "png",
  /// "white", "color" (both transparant) or "color-on-white"
  variant: "color",
  ..
) = {
  lang    = if lang == auto { text.lang } else { lang }
  variant = _get_variant_path(lang, variant)

  if lang == "nl" {
    path("logo_UGent_NL_RGB_2400_"+variant+"."+format)
  } else /* any other lang, assume english logos */ {
    path("logo_UGent_EN_RGB_2400_"+variant+"."+format)
  }
}

#let faculty-image(
  faculty,
  lang: auto,
  ..kwargs
) = {
  if faculty == none {
    return none
  }
  lang = if lang == auto { text.lang } else { lang }

  image(
    _faculty(faculty, lang: lang, ..kwargs),
    alt: if lang == "nl" { "Logo van de faculteit" }
                    else { "Faculty logo" },
    ..kwargs
  )
}

#let ugent-image(
  lang: auto,
  ..kwargs
) = {
  lang = if lang == auto { text.lang } else { lang }
  image(
    ugent(lang: lang, ..kwargs),
    alt: if lang == "nl" { "Logo universiteit Gent" }
                    else { "Ghent university logo" },
    ..kwargs
  )
}

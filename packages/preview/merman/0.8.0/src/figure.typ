#import "options.typ": dictionary-or-none, profile-field
#import "render.typ": mermaid

#let unset-sentinel = (merman-unset: true)

#let figure-caption(caption, caption-position, caption-separator) = {
  if caption == none or (type(caption) == content and caption.func() == figure.caption) {
    caption
  } else if caption-position != none and caption-separator != none {
    figure.caption(position: caption-position, separator: caption-separator, caption)
  } else if caption-position != none {
    figure.caption(position: caption-position, caption)
  } else if caption-separator != none {
    figure.caption(separator: caption-separator, caption)
  } else {
    caption
  }
}

#let build-figure-options(profile, caption, direct) = {
  let defaults = dictionary-or-none(profile-field(profile, "figure"), "merman figure profile")
  let out = (:)
  for (key, value) in direct {
    let value = if value == unset-sentinel and defaults != none {
      defaults.at(key, default: defaults.at(key.replace("-", "_"), default: unset-sentinel))
    } else { value }
    if value != unset-sentinel { out.insert(key, value) }
  }
  let position = out.remove("caption-position", default: none)
  let separator = out.remove("caption-separator", default: none)
  if caption != none { out.insert("caption", figure-caption(caption, position, separator)) }
  out
}

#let mermaid-figure(
  source,
  caption: none,
  document-context: false,
  kind: unset-sentinel,
  placement: unset-sentinel,
  scope: unset-sentinel,
  supplement: unset-sentinel,
  numbering: unset-sentinel,
  outlined: unset-sentinel,
  gap: unset-sentinel,
  caption-position: unset-sentinel,
  caption-separator: unset-sentinel,
  profile: none,
  width: auto,
  height: auto,
  fit: "contain",
  scale: none,
  alt: none,
  error-mode: "panic",
  ..args,
) = {
  let diagram = mermaid(
    source,
    profile: profile,
    document-context: document-context,
    width: width,
    height: height,
    fit: fit,
    scale: scale,
    alt: alt,
    error-mode: error-mode,
    ..args,
  )
  let resolved-figure-options = build-figure-options(profile, caption, (
    kind: kind,
    placement: placement,
    scope: scope,
    supplement: supplement,
    numbering: numbering,
    outlined: outlined,
    gap: gap,
    caption-position: caption-position,
    caption-separator: caption-separator,
  ))
  figure(diagram, ..resolved-figure-options)
}

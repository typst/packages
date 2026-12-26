#import "context.typ": dark-page, typst-layout
#import "errors.typ": error-location, error-message, validate-error-mode
#import "image.typ": result-image, svg-bytes-or-panic
#import "options.typ": config-with-context-width, context-text-style, options-bytes, render-config
#import "plugin.typ": merman-plugin
#import "source.typ": source-text-value
#import "units.typ": context-width-css-px

#let render-svg-result-with-config(source, config) = {
  let source-text = source-text-value(source)
  let envelope = json(
    merman-plugin.render_svg_json(bytes(source-text), options-bytes(config.binding_options)),
  )
  if envelope.operation != "render-svg" {
    panic("merman Typst plugin returned an unexpected render operation")
  }
  let details = envelope.at("details", default: none)
  let metadata = envelope.at("metadata", default: none)
  if (
    config.preset_origin != none
      and metadata != none
      and metadata.theme_outcome.mode == "merman_native"
  ) {
    metadata.theme_outcome.insert("preset_id", config.preset_origin)
  }
  (
    version: envelope.version,
    operation: envelope.operation,
    ok: envelope.ok,
    code: envelope.code,
    code_name: envelope.code_name,
    kind: envelope.kind,
    capability_id: envelope.capability_id,
    message: envelope.message,
    details: details,
    location: error-location(details, source-text),
    metadata: metadata,
    svg: if envelope.ok { envelope.data.svg } else { none },
  )
}

#let render-svg-result(source, svg-profile: none, ..args) = {
  render-svg-result-with-config(source, render-config(svg-profile: svg-profile, ..args))
}

#let render-svg-bytes(..args) = {
  svg-bytes-or-panic(render-svg-result(..args))
}

#let analyze-payload-with-config(source, config) = {
  let source-text = source-text-value(source)
  let envelope = json(
    merman-plugin.analyze_json(bytes(source-text), options-bytes(config.binding_options)),
  )
  if envelope.operation != "analyze" {
    panic("merman Typst plugin returned an unexpected analysis operation")
  }
  if not envelope.ok { panic(error-message(envelope)) }
  envelope.data.analysis
}

#let analyze-payload(source, ..args) = {
  analyze-payload-with-config(source, render-config(..args))
}

#let mermaid-result(source, ..args) = render-svg-result(source, ..args)

#let mermaid-svg(source, ..args) = {
  str(render-svg-bytes(source, ..args))
}

#let analyze-mermaid(source, ..args) = analyze-payload(source, ..args)

#let with-document-render-config(
  operation,
  ..args,
) = context {
  let inferred-text-style = context-text-style(text.font, text.size)
  let base-config = render-config(
    use-document-context: true,
    context-text-style: inferred-text-style,
    context-dark: dark-page(page.fill, text.fill),
    ..args,
  )
  if base-config.infer_context_width {
    typst-layout(size => {
      operation(config-with-context-width(base-config, context-width-css-px(size.width)))
    })
  } else {
    operation(base-config)
  }
}

#let mermaid(
  source,
  document-context: false,
  width: auto,
  max-width: none,
  height: auto,
  fit: "contain",
  scale: none,
  alt: none,
  error-mode: "panic",
  ..args,
) = {
  let error-mode = validate-error-mode(error-mode)
  let render = config => {
    let result = render-svg-result-with-config(source, config)
    result-image(result, width, max-width, height, fit, alt, scale, error-mode)
  }
  if document-context {
    with-document-render-config(render, ..args)
  } else {
    render(render-config(..args))
  }
}

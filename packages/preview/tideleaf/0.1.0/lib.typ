/// Insert a scene break before a paragraph of fiction.
///
/// The quiet and illustrated versions occupy exactly the same space.
/// Set mode to "always" for an ornament even in the middle of a page.
/// A custom mark can be passed as SVG bytes.
#let scene(
  mark: "tide",
  mode: "edge",
  width: 5.6em,
  height: 1em,
  gap: 0.35em,
  alt: "Scene break",
) = {
  assert(mode in ("edge", "always"), message: "Choose edge or always for mode.")
  assert(type(alt) == str and alt.trim() != "", message: "Supply a scene description.")
  assert(
    (type(width) == length and width > 0pt) or (type(width) == ratio and width > 0%),
    message: "Use a positive length or percentage for width.",
  )
  assert(type(height) == length and height > 0pt, message: "Use a positive height.")
  assert(type(gap) == length and gap >= 0pt, message: "Use a non-negative gap.")

  let designs = ("tide", "seed", "beacon")
  let art = if type(mark) == bytes {
    mark
  } else {
    assert(mark in designs, message: "Choose tide, seed, beacon, or pass SVG bytes.")
    read("marks/" + mark + ".svg", encoding: none)
  }

  // Retain an alternative description even where the visual is just a space.
  let blank = bytes("<svg xmlns='http://www.w3.org/2000/svg' width='6' height='1'/>")
  let draw(visible) = align(center + horizon, image(
    if visible { art } else { blank },
    format: "svg",
    width: width,
    height: height,
    fit: "contain",
    alt: alt,
  ))

  context {
    if target() == "html" {
      html.elem("hr")
    } else {
      // Measure the actual column origin, including asymmetric margins.
      // A placement takes no space. Its location key belongs to this call.
      let ticket = here()
      if mode == "edge" {
        place(left + top, metadata(ticket))
      }
      block(
        width: 100%, height: height,
        above: gap, below: gap,
        breakable: false, sticky: true,
        context {
          let edge = if mode == "always" {
            true
          } else {
            let pins = query(metadata.where(value: ticket))
            if pins.len() == 0 {
              false
            } else {
              let origin = pins.first().location().position()
              let pos = here().position()
              // The block can move ahead of its pin as it sticks to the next paragraph.
              origin.page != pos.page or calc.abs(origin.y - pos.y) < 0.05pt
            }
          }
          draw(edge)
        },
      )
    }
  }
}

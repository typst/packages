// Paper size and orientation, shared by the layouts.
//
// `paper`: a Typst paper name ("a4", "a5", "us-letter"…), or custom dimensions
// `(width: 20cm, height: 25cm)`.
// `orientation`: "portrait", "landscape", or auto. With auto, custom dimensions
// are used as given and named papers follow the default of the layout.
#import "../checks/tools.typ": check-type

// Typst papers that are wider than tall: `flipped` turns them to portrait.
#let _landscape-papers = (
  "iso-id-1", "jp-business-card", "cn-business-card", "eu-business-card", "us-business-card",
  "uk-brief", "uk-crown", "us-ledger", "presentation-16-9", "presentation-4-3",
)

#let check-paper(paper, orientation) = {
  check-type("paper", paper, (str, dictionary))
  if type(paper) == dictionary {
    assert(paper.keys().sorted() == ("height", "width"),
      message: "`paper` must be a paper name or (width: ..., height: ...), received: " + repr(paper))
    check-type("paper.width", paper.width, (length,))
    check-type("paper.height", paper.height, (length,))
  }
  assert(orientation in (auto, "portrait", "landscape"),
    message: "`orientation` must be auto, \"portrait\" or \"landscape\", received: " + repr(orientation))
}

// The arguments of `page` for a paper and an orientation. `default` is the
// orientation of named papers when `orientation` is auto (auto: as the paper is).
#let paper-args(paper, orientation, default: auto) = {
  if type(paper) == dictionary {
    let (width, height) = paper
    let swap = (orientation == "portrait" and width > height) or (orientation == "landscape" and width < height)
    if swap { (width: height, height: width) } else { (width: width, height: height) }
  } else {
    let wanted = if orientation == auto { default } else { orientation }
    let native = if paper in _landscape-papers { "landscape" } else { "portrait" }
    (paper: paper, flipped: wanted != auto and wanted != native)
  }
}

#import "shape_card.typ": card-shape
#import "shape_record.typ": record-shape
#import "shape_person.typ": person-shape

#let draw-node(n) = {
  let kind = n.at("shape", default: "card")
  if kind == "point" {
    []
  } else {
    let shape = if kind == "record" {
      record-shape(n)
    } else if kind == "person" {
      person-shape(n)
    } else if kind == "text" {
      box(width: n.w * 1pt, height: n.h * 1pt)[#n.at("title", default: "")]
    } else {
      card-shape(n)
    }
    place(top + left, dx: n.x * 1pt, dy: n.y * 1pt, shape)
    if "picture" in n {
      place(top + left, dx: n.x * 1pt, dy: n.y * 1pt, image(n.picture, width: n.w * 1pt, height: n.h * 1pt))
    }
  }
}

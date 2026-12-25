// Temporary compatibility layer

#import "@preview/cetz:0.5.3"
#import "@preview/cetz-venn:0.2.0": venn2, venn3 as raw-venn3

#let pairs = (("ab", "a", "b", "c"), ("bc", "b", "c", "a"), ("ac", "a", "c", "b"))
#let masked = pairs.map(((k, ..)) => ((k + "-fill"): none, (k + "-stroke"): none)).join()
#let angles = (a: 150deg, b: 30deg, c: 270deg)

#let venn3(name: none, ..args) = {
  import cetz.draw: boolean, circle, copy-anchors, group, on-layer
  let named = args.named()

  group(name: name, ctx => {
    raw-venn3(name: "venn", ..(named + masked))
    copy-anchors("venn")

    let style = cetz.styles.resolve(
      ctx.style,
      base: (fill: white, distance: 0.75, radius: 1),
      root: "venn",
      merge: named,
    )
    let active = pairs
      .map(((k, x, y, z)) => (
        x: x,
        y: y,
        z: z,
        fill: named.at(k + "-fill", default: style.fill),
        stroke: named.at(k + "-stroke", default: none),
        layer: named.at(k + "-layer", default: -1),
      ))
      .filter(r => r.fill != none or r.stroke != none)

    if active.len() == 0 { return }

    let num(key, fallback) = cetz.util.resolve-number(ctx, named.at(key, default: fallback))
    let circles = angles
      .pairs()
      .map(((k, angle)) => (
        k,
        circle((angle, num(k + "-distance", style.distance)), radius: num(k + "-radius", style.radius)),
      ))
      .to-dict()

    for r in active {
      on-layer(
        r.layer,
        boolean(
          boolean(circles.at(r.x), circles.at(r.y), op: "intersection"),
          circles.at(r.z),
          op: "difference",
          fill: r.fill,
          stroke: r.stroke,
        ),
      )
    }
  })
}

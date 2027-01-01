#import "@preview/fletcher:0.6.0" as fletcher: diagram, node, edge, shapes

#let colors = (
  "if": orange.lighten(80%),
  "loop": purple.lighten(80%),
  "do": red.lighten(80%),
  "input": green.lighten(80%),
  "output": blue.lighten(80%)
)

#let cond-raw(c) = {
  if type(c) != str {
    c
  } else {
    raw(c)
  }
}

#let get-dimensions(code) = {
  if type(code) == array {
    let dim = (left: 0, right: 0, height: 0)
    for c in code {
      let dim-c = get-dimensions(c)
      if dim.left < dim-c.left {
        dim.left = dim-c.left
      }
      if dim.right < dim-c.right {
        dim.right = dim-c.right
      }
      dim.height += dim-c.height
    }
    dim
  }
  else if type(code) == dictionary {
    if "if" in code {
      let true-branch = get-dimensions(code.at("then", default: none))
      let false-branch = get-dimensions(code.at("else", default: none))
      (
        left: false-branch.left + false-branch.right + 1,
        right: true-branch.left + true-branch.right + 1,
        height: calc.max(true-branch.height, false-branch.height) + 2
      )
    } else if "while" in code {
      if "do" in code {
        let do-branch = get-dimensions(code.at("do", default: none))
        (
          left: do-branch.left + 1,
          right: do-branch.right,
          height: do-branch.height + 2
        )
      } else {
        let loop-branch = get-dimensions(code.at("loop", default: none))
        (
          left: loop-branch.left + 1,
          right: loop-branch.right + 1,
          height: loop-branch.height + 3
        )
      }
    }
  }
  else if code == none {
    (left: 0, right: 0, height: 0)
  }
  else {
    (left: 0, right: 0, height: 1)
  }
}

#let start-end(p, c, l) = node(p, c, name: label(l), shape: "circle")

#let assignment(p, c, l) = {
  let parts = c.split("<-")
  let t = [#cond-raw(parts.at(0))#sym.arrow.l#cond-raw(parts.at(1))]
  node(p, t, name: label(l), shape: "rect")
}

#let block(p, c, l) = {
  node(p, c, name: label(l), shape: "rect")
}

#let input-output(p, c, l) = {
  let fill = if c.starts-with("input") or c.starts-with("in") {
    colors.input
  } else {
    colors.output
  }
  node(p, cond-raw(c), name: label(l), shape: "rect", fill: fill)
}

#let if-branch(p, c, bl, side, dim, end-y, sequence) = {
  let key
  let dir
  let b
  let lab
  if side {
    key = "then"
    dir = 1
    b = "t"
    lab = "T"
  }
  else {
    key = "else"
    dir = -1
    b = "f"
    lab = "F"
  }
  let y = p.at(1) + 1
  if key in c {
    sequence(c.at(key), x: p.at(0) + (1 + dim.left) * dir, y: y, bl: bl + b)
    edge(label(bl + str(y - 1)), label(bl + b + str(y)), "-}>", corner: "-|", label: lab, label-side: right, label-pos: 4pt)
    y += dim.height - 1
    let last = if type(c.at(key)) == array {
      c.at(key).last()
    } else {
      none
    }
    edge(label(bl + b + str(y)), label(bl + str(end-y)), "-}>", corner: "|-")
  }
  else {
    edge(label(bl + str(y - 1)), (rel: (dir,0)), ((), "|-", label(bl + str(end-y))), label(bl + str(end-y)), "-}>", label: lab, label-side: right, label-pos: 4pt)
  }
}

#let if-then-else(p, c, bl, sequence) = {
  let y = p.at(1)
  node(p, cond-raw(c.at("if")), name: label(bl + str(y)), shape: "diamond", fit: 0, inset: 12pt, fill: colors.at("if"))
  let true-branch = get-dimensions(c.at("then", default: none))
  let false-branch = get-dimensions(c.at("else", default: none))
  y += calc.max(true-branch.height, false-branch.height) + 1
  node((p.at(0), y), name: label(bl + str(y)))
  if-branch(p, c, bl, true, true-branch, y, sequence)
  if-branch(p, c, bl, false, false-branch, y, sequence)
}

#let while-loop(p, c, bl, sequence) = {
  let (x, y) = p
  node(p, name: label(bl + str(y)))
  let j = y
  y += 1
  node((x, y), cond-raw(c.at("while")), name: label(bl + str(y)), shape: "diamond", fit: 0, inset: 12pt, fill: colors.at("loop"))
  edge(label(bl + str(j)), label(bl + str(y)), "-}>")
  if "loop" in c {
    sequence(c.at("loop"), x: x, y: y + 1, bl: bl)
    edge(label(bl + str(y)), label(bl + str(y + 1)), "-}>", label: "T", label-pos: 4pt, label-side: right)
  }
  let dim = get-dimensions(c.at("loop", default: none))
  y += dim.height
  edge(label(bl + str(y)), (rel: (0, 0.7)), (rel: (-dim.left - 1, 0)), ((), "|-", label(bl + str(j))), label(bl + str(j)), "-}>")
  y += 1
  j += 1
  node((x, y), name: label(bl + str(y)))
  edge(label(bl + str(j)), (rel: (dim.right + 1, 0)), ((), "|-", label(bl + str(y))), label(bl + str(y)), label: "F", label-pos: 4pt, label-side: right)
}

#let do-while(p, c, bl, sequence) = {
  let (x, y) = p
  node(p, name: label(bl + str(y)))
  let j = y
  y += 1
  if "do" in c {
    sequence(c.at("do"), x: x, y: y, bl: bl)
    edge(label(bl + str(y - 1)), label(bl + str(y)), "-}>")
  }
  let dim = get-dimensions(c.at("do", default: none))
  y += dim.height
  node((x, y), cond-raw(c.at("while")), name: label(bl + str(y)), shape: "diamond", fit: 0, inset: 12pt, fill: colors.at("do"))
  edge(label(bl + str(y - 1)), label(bl + str(y)), "-}>")
  edge(label(bl + str(y)), (rel: (-dim.left - 1, 0)), ((), "|-", label(bl + str(j))), label(bl + str(j)), "-}>", label: "T", label-pos: 4pt, label-side: left)
  node((x, y + 1))
  edge(label(bl + str(y)), (rel: (0,1)), label: "F", label-pos: 4pt, label-side: right, stroke: none)
}

#let sequence(code, x: 0, y: 0, bl: "") = {
  let i = y
  let prev-l = none
  for c in code {
    let p = (x, i)
    let l = bl + str(i)
    if c in ("I", "F" , "S", "E") {
      start-end(p, c, l)
    } else if type(c) == str {
      if c.contains("<-") {
        assignment(p, c, l)
      } else {
        input-output(p, c, l)
      }
    } else if type(c) == content {
      block(p, c, l)
    } else if type(c) == dictionary {
      if "if" in c {
        if-then-else(p, c, bl, sequence)
      } else if "while" in c {
        if "do" in c {
          do-while(p, c, bl, sequence)
        } else {
          while-loop(p, c, bl, sequence)
        }
      }
    }
    if prev-l != none {
      edge(label(prev-l), label(l), "-}>")
    }
    i += get-dimensions(c).height
    prev-l = bl + str(i - 1)
  }
}

#let flowchart(code, alignment: center, ..args) = {
  set text(size: 12pt)
  align(alignment, diagram(node-stroke: 0.5pt, spacing: (0.5em, 0.8em), mark-scale: 1.3, edge-corner-radius: 0, {
    sequence(code)
  }), ..args)
}
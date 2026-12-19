// Configuration state, defaults, vector icons, palette, and i18n dictionaries.

// Configuration state (none when zebra-init was not installed).
#let _zm-cfg = state("__zebra-mark-cfg", none)

#let _mono-fonts = ("DejaVu Sans Mono", "Consolas", "Courier New")

// Vector dangerous-bend icon (no font dependency).
// Uses `place(top + left, ...)` so strokes overlay inside exact box bounds.
#let default-dbend-symbol(color) = box(
  width: 0.68em,
  height: 0.86em,
  baseline: 14%,
  inset: 0pt,
  outset: 0pt,
  stroke: none,
  fill: none,
  {
    place(
      top + left,
      curve(
        fill: none,
        stroke: (paint: color, thickness: 0.11em, cap: "round", join: "round"),
        curve.move((0.15em, 0.78em)),
        curve.line((0.15em, 0.50em)),
        curve.line((0.49em, 0.32em)),
        curve.line((0.49em, 0.08em)),
      ),
    )
    place(
      top + left,
      curve(
        fill: none,
        stroke: (paint: color.lighten(30%), thickness: 0.055em, cap: "round", join: "round"),
        curve.move((0.31em, 0.78em)),
        curve.line((0.31em, 0.58em)),
        curve.line((0.58em, 0.43em)),
      ),
    )
  },
)

// Default visual definitions for built-in note and change types.
// Built-in note types store `symbol: auto` (resolved to `default-dbend-symbol` at render time)
// so `<zebra-mark>` metadata stays cleanly serializable.
#let default-types = (
  todo: (
    category: "note",
    color: rgb("#8b1e8b"),
    symbol: auto,
  ),
  fixed: (
    category: "note",
    color: rgb("#157f3d"),
    symbol: auto,
  ),
  comment: (
    category: "note",
    color: rgb("#1d4ed8"),
    symbol: auto,
  ),
  note: (
    category: "note",
    color: rgb("#6d28d9"),
    symbol: auto,
  ),
  placeholder: (
    category: "note",
    color: rgb("#52525b"),
    symbol: auto,
  ),
  add: (
    category: "change",
    color: rgb("#1d4ed8"),
    symbol: text(weight: "bold")[+],
  ),
  del: (
    category: "change",
    color: rgb("#dc2626"),
    symbol: text(weight: "bold")[#sym.minus],
  ),
  replace: (
    category: "change",
    color: rgb("#1d4ed8"),
    del-color: rgb("#dc2626"),
    symbol: text(weight: "bold")[#sym.plus.minus],
  ),
  hl: (
    category: "change",
    color: rgb("#a16207"),
    fill: rgb("#fef08a"),
    symbol: text(size: 0.75em)[#sym.diamond.filled],
  ),
)

#let default-config = (
  mode: "draft",
  numbering: true,
  margin: auto,
  sort: "document",
  summary: auto,
  filter: auto,
  lang: auto,
  strict: false,
  strict-types: ("todo", "placeholder"),
  types: (:),
)

#let i18n-dict = (
  en: (
    summary-title: "Zebra Marks",
    list-title: "List of Marks",
    col-type: "Type",
    col-count: "Count",
    total: "Total",
    unassigned: "Unassigned",
    page-prefix: "p. ",
    page-suffix: "",
    dangling-ref: "[hidden mark]",
    figure-label: "Figure",
    kind-labels: (
      todo: "Todo",
      fixed: "Fixed",
      comment: "Comment",
      note: "Note",
      placeholder: "Placeholder",
      add: "Added",
      del: "Deleted",
      replace: "Replaced",
      hl: "Highlighted",
    ),
  ),
  zh: (
    summary-title: "修订与批注汇总",
    list-title: "详细列表",
    col-type: "类型",
    col-count: "数量",
    total: "合计",
    unassigned: "未指派",
    page-prefix: "第 ",
    page-suffix: " 页",
    dangling-ref: "[已隐藏标记]",
    figure-label: "图",
    kind-labels: (
      todo: "待办",
      fixed: "已修",
      comment: "意见",
      note: "备忘",
      placeholder: "占位",
      add: "新增",
      del: "删除",
      replace: "替换",
      hl: "高亮",
    ),
  ),
)

// Chinese type sizes in PDF points.
#let zihao = (
  chuhao: 42pt,
  xiaochu: 36pt,
  yihao: 26pt,
  xiaoyi: 24pt,
  erhao: 22pt,
  xiaoer: 18pt,
  sanhao: 16pt,
  xiaosan: 15pt,
  sihao: 14pt,
  xiaosi: 12pt,
  wuhao: 10.5pt,
  xiaowu: 9pt,
  liuhao: 7.5pt,
  xiaoliu: 6.5pt,
  qihao: 5.5pt,
  bahao: 5pt,
)

// Use the same families on every platform.
#let font-presets = (
  standard: (
    song: "SimSun",
    hei: "SimHei",
    kai: "KaiTi",
    cover: "STZhongsong",
    latin: "Times New Roman",
    mono: "Consolas",
    math: "New Computer Modern Math",
  ),
  // Open fonts for previews, not submission copies.
  preview: (
    song: "Noto Serif CJK SC",
    hei: "Noto Sans CJK SC",
    kai: "Noto Serif CJK SC",
    cover: "Noto Serif CJK SC",
    latin: "Liberation Serif",
    mono: "DejaVu Sans Mono",
    math: "New Computer Modern Math",
  ),
)

#let font-list(value) = if type(value) == array { value } else { (value,) }
#let mixed-font(fonts, chinese: "song", latin: "latin") = (
  font-list(fonts.at(latin)) + font-list(fonts.at(chinese))
)

#let resolve-fonts(preset, overrides) = {
  assert(
    preset in font-presets,
    message: "font-set must be standard or preview",
  )
  assert(type(overrides) == dictionary, message: "fonts must be a dictionary")
  for key in overrides.keys() {
    assert(key in font-presets.standard, message: "Unknown font key: " + key)
  }
  font-presets.at(preset) + overrides
}

#let 字号 = (
  初号: 42pt,
  小初: 36pt,
  一号: 26pt,
  小一: 24pt,
  二号: 22pt,
  小二: 18pt,
  三号: 16pt,
  小三: 15pt,
  四号: 14pt,
  中四: 13pt,
  小四: 12pt,
  五号: 10.5pt,
  小五: 9pt,
  六号: 7.5pt,
  小六: 6.5pt,
  七号: 5.5pt,
  小七: 5pt,
)

#let 字体 = (
  // 宋体，属于「有衬线字体」，一般可以等同于英文中的 Serif Font
  // 这一行分别是「新罗马体（有衬线英文字体）」、「思源宋体（简体）」、「思源宋体」、「宋体（Windows）」、「宋体（MacOS）」
  宋体: (
    (name: "Times New Roman", covers: "latin-in-cjk"),
    "SimSun",
    "Source Han Serif SC",
    "Source Han Serif",
    "Noto Serif CJK SC",
    "Songti SC",
    "STSongti",
  ),
  // 黑体，属于「无衬线字体」，一般可以等同于英文中的 Sans Serif Font
  // 西文/数字使用 Arial（研究生模板要求）
  黑体: (
    (name: "Arial", covers: "latin-in-cjk"),
    "SimHei",
    "Source Han Sans SC",
    "Source Han Sans",
    "Noto Sans CJK SC",
    "Heiti SC",
    "STHeiti",
  ),
  // 中文和数字使用黑体，英文由模板另行指定 Arial（研究生标题用）
  黑体_中文数字: (
    "SimHei",
    "Source Han Sans SC",
    "Source Han Sans",
    "Noto Sans CJK SC",
    "Heiti SC",
    "STHeiti",
  ),
  // 中文使用黑体，西文/数字使用 Times New Roman（本科标题用）
  黑体TimesNewRoman: (
    (name: "Times New Roman", covers: "latin-in-cjk"),
    "SimHei",
    "Source Han Sans SC",
    "Source Han Sans",
    "Noto Sans CJK SC",
    "Heiti SC",
    "STHeiti",
  ),
  // 中文和数字使用宋体，英文由模板另行指定 Arial（研究生二、三级标题用）
  宋体_中文数字: (
    "SimSun",
    "Source Han Serif SC",
    "Source Han Serif",
    "Noto Serif CJK SC",
    "Songti SC",
    "STSongti",
  ),
  // 华文中宋（用于本科论文摘要页主标题）
  // 若系统未安装华文中宋，则回退到宋体/思源宋体
  华文中宋: (
    (name: "Times New Roman", covers: "latin-in-cjk"),
    "STZhongsong",
    "华文中宋",
    "SimSun",
    "Source Han Serif SC",
    "Source Han Serif",
    "Noto Serif CJK SC",
    "Songti SC",
    "STSongti",
  ),
  // 楷体
  楷体: (
    (name: "Times New Roman", covers: "latin-in-cjk"),
    "KaiTi",
    "Kaiti SC",
    "STKaiti",
    "FZKai-Z03S",
  ),
  // 仿宋
  仿宋: (
    (name: "Times New Roman", covers: "latin-in-cjk"),
    "FangSong",
    "FangSong SC",
    "STFangSong",
    "FZFangSong-Z02S",
  ),
  // 等宽字体，用于代码块环境，一般可以等同于英文中的 Monospaced Font
  // 这一行分别是「Courier New（Windows 等宽英文字体）」、「思源等宽黑体（简体）」、「思源等宽黑体」、「黑体（Windows）」、「黑体（MacOS）」
  等宽: (
    (name: "Courier New", covers: "latin-in-cjk"),
    "Menlo",
    "IBM Plex Mono",
    "Source Han Sans HW SC",
    "Source Han Sans HW",
    "Noto Sans Mono CJK SC",
    "SimHei",
    "Heiti SC",
    "STHeiti",
  ),
)

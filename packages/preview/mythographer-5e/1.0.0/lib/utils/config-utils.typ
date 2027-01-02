#let colors = (
  // Global text
  darkest: rgb(0, 0, 0),
  // Page
  bgtan: rgb("F7F2E5"), // DndReadAloud background
  bgtan2018: rgb("F9EFD6"), // lighter version of bgtan from the 2018 Basic Rules
  pagegold: rgb("B89A67"), // pagenumbers and footer
  // Type
  titlered: rgb("58180D"), // titles
  titlegold: rgb("C9AD6A"), // titlerules
  rulered: rgb("9C2B1B"), // triangular rule in statsblock
  contourgray: rgb("CACCBE"), // outline color in part & chapter font
  // Trim
  BrGreen: rgb("E8E6DC"), // Basic Rules
  PhbLightGreen: rgb("E0E5C1"), // PHB Part 1
  PhbLightCyan: rgb("B5CEB8"), // PHB Part 2
  PhbMauve: rgb("DCCCC5"), // PHB Part 3
  PhbTan: rgb("E5D5AC"), // PHB appendix
  DmgLavender: rgb("E3CED3"), // DMG Part 1
  DmgCoral: rgb("F3D7C1"), // DMG Part 2
  DmgSlateGray: rgb("DBE4E4"), // DMG Part 3
  DmgLilac: rgb("D7D4D6"), // DMG appendix
  statblockribbon: rgb("E69A28"), // stat block top/bottom borders (gold)
  statblockbg: rgb("FDF1DC"), // stat block background (tan)
  // 2024 books (sampled from the 2024 Dungeon Master's Guide)
  paper2024: rgb("F7F6F2"), // page
  ink2024: rgb("231F20"), // body text
  titlered2024: rgb("5A1D1B"), // section headings
  titledark2024: rgb("47413C"), // part and chapter titles
  gold2024: rgb("C9A24F"), // chapter labels, heading rules, drop caps
  footer2024: rgb("4A4A4E"), // page numbers and footer
  tablestripe2024: rgb("E9E1D4"), // table rows
  sidebar2024: rgb("E2D8DE"), // sidebar background (mauve)
  sidebaredge2024: rgb("3E3540"), // sidebar rules
  readaloud2024: rgb("EFE9DD"), // read-aloud background
  frame2024: rgb("6B635B"), // note frames
  badge2024: rgb("7E9396"), // note numbers
  imagegold2024: rgb("D4A853"), // image frames
)

#let font-size = (
  tiny: 5pt,
  scriptsize: 7pt,
  footnotesize: 8pt,
  small: 9pt,
  normalsize: 10pt,
  large: 12pt,
  Large: 14.4pt,
  LARGE: 17.28pt,
  huge: 20.74pt,
  Huge: 24.88pt,
)

#let font-weight = (
  thin: "thin",
  extralight: "extralight",
  light: "light",
  normal: "regular",
  medium: "medium",
  semibold: "semibold",
  bold: "bold",
  extrabold: "extrabold",
  black: "black",
)

#let font-family = (
  main: "Tex Gyre Bonum",
  secondary: "Gillius ADF No2",
  initial: "Royal Initialen",
  // 2024: a lighter book serif with true small caps (bundled with Typst)
  main2024: "Libertinus Serif",
  // image captions (2014 and 2024): hand-lettered small caps
  caption: "Patrick Hand SC",
)

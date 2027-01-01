// 常用联系方式共用 24 × 24 的矢量画布，github 使用分支图案。
#let builtin-icons = (
  phone: "M4 3H8L10 8L7.5 10C9 13 11 15 14 16.5L16 14L21 16V20Q21 21 19 21C11 21 3 13 3 5Q3 3 4 3Z",
  email: "M4 5H20Q22 5 22 7V17Q22 19 20 19H4Q2 19 2 17V7Q2 5 4 5ZM3 6L12 13L21 6",
  location: "M12 22Q4 14 4 10A8 8 0 1 1 20 10Q20 14 12 22ZM9 10A3 3 0 1 0 15 10A3 3 0 1 0 9 10Z",
  link: "M8 11L5 14A4 4 0 0 0 11 20L14 17M10 7L13 4A4 4 0 0 1 19 10L16 13M9 15L15 9",
  website: "M2 12A10 10 0 1 0 22 12A10 10 0 1 0 2 12ZM2 12H22M12 2C6 7 6 17 12 22C18 17 18 7 12 2Z",
  github: "M6 8V16M6 16Q6 12 12 12T18 8M3 5A3 3 0 1 0 9 5A3 3 0 1 0 3 5ZM3 19A3 3 0 1 0 9 19A3 3 0 1 0 3 19ZM15 5A3 3 0 1 0 21 5A3 3 0 1 0 15 5Z",
)

// 其他社交平台使用用户安装的 Symbols Nerd Font，包内只保存字符映射。
#let nerd-icons = (
  phone: "\u{f095}", email: "\u{f0e0}", location: "\u{f041}", link: "\u{f0c1}",
  website: "\u{f0ac}", github: "\u{f09b}", gitlab: "\u{f296}", linkedin: "\u{f08c}",
  twitter: "\u{f099}", blog: "\u{ef36}", wechat: "\u{f1d7}", qq: "\u{f1d6}",
  zhihu: "\u{eeba}", weibo: "\u{f18a}",
)

#let contact-icon(name, mode, color) = {
  let icons = if mode == "builtin" { builtin-icons } else { nerd-icons }
  assert(name in icons, message: mode + " 模式中没有名为 " + repr(name) + " 的联系方式图标")

  // 两种图标占用相同的行内空间，字形向上微调以抵消字体留白。
  box(width: 1em, height: 1em, baseline: 0.14em, {
    if mode == "nerd" {
      let glyph = text(font: "Symbols Nerd Font", fill: color, size: 0.85em, icons.at(name))
      align(center + horizon, move(dy: -0.2em, glyph))
    } else {
      let svg = (
        "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\">"
        + "<path fill=\"none\" stroke=\"" + color.to-hex() + "\" stroke-width=\"2\" "
        + "stroke-linecap=\"round\" stroke-linejoin=\"round\" d=\"" + icons.at(name) + "\"/></svg>"
      )
      image(bytes(svg), format: "svg", width: 1em, height: 1em, alt: "")
    }
  })
}

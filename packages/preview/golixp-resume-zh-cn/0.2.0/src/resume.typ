#import "theme.typ": resolve, default-theme
#import "core/render.typ": render

/// 传入 data 直接排版整份简历，省略时返回 doc、header、entry 和 skills。
#let resume(
  theme: default-theme,
  data: none,
  accent: auto,
  secondary: auto,
  background: auto,
  font: auto,
  display-font: auto,
  size: auto,
  margin: auto,
  leading: auto,
  spacing: auto,
  justify: auto,
  icons: auto,
) = {
  let config = resolve(theme, (
    accent: accent, secondary: secondary, background: background,
    font: font, display-font: display-font,
    size: size, margin: margin, leading: leading, spacing: spacing,
    justify: justify, icons: icons,
  ))
  render(config, data)
}

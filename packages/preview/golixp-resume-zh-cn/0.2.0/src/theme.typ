#import "themes/teal.typ": teal
#import "themes/ivory.typ": ivory
#import "themes/clay.typ": clay
#import "themes/print.typ": print
#import "themes/pine.typ": pine
#import "themes/graphite.typ": graphite
#import "themes/bloom.typ": bloom

// 内置主题唯一的注册表。外部主题通过字典传入，无需在此注册。
#let presets = (
  teal: teal, ivory: ivory, clay: clay, print: print,
  pine: pine, graphite: graphite, bloom: bloom,
)
#let default-theme = "teal"

// 保留原有的字体覆盖行为。只换正文或展示字体时，章名和原本随姓名排版的导语一起换。
#let apply-settings(base, settings) = {
  let result = base + settings
  if "font" in settings or "display-font" in settings {
    if "display-font" not in settings { result.display-font = settings.font }
    if "heading-font" not in settings { result.heading-font = result.display-font }
    if "summary-font" in base and "summary-font" not in settings { result.summary-font = result.display-font }
  }
  result
}

#let resolve(theme, options) = {
  assert(type(theme) in (str, dictionary), message: "theme 请传入主题名称或主题字典")
  let custom = if type(theme) == str { (base: theme) } else { theme }
  let key = custom.at("base", default: default-theme)
  assert(
    type(key) == str and key in presets,
    message: "未知主题 " + repr(key) + "，可选 " + presets.keys().join("、"),
  )

  // 保留基础主题的函数，方便自定义主题局部复用原组件。
  let preset = presets.at(key)
  let config = apply-settings(apply-settings(preset, custom), options.filter(value => value != auto))
  config.insert("base", preset)
  if config.heading-font == auto { config.heading-font = config.display-font }
  if config.rule == auto { config.rule = config.accent.lighten(68%) }
  assert(config.icons in ("builtin", "nerd", none), message: "icons 需要 \"builtin\"、\"nerd\" 或 none")
  for key in ("document", "layout", "header", "section", "entry", "skills") {
    assert(type(config.at(key)) == function, message: "主题字段 " + key + " 需要函数")
  }
  config
}

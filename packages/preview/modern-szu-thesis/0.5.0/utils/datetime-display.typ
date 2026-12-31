// 显示中文日期
#let datetime-display(date) = {
  date.display("[year] 年 [month] 月 [day] 日")
}

#let datetime-master-display(date) = {
  date.display("[year] 年 [month] 月")
}

// 显示英文日期
#let datetime-en-display(date) = {
  date.display("[month repr:short] [day], [year]")
}

// 研究生内封日期：中文年份与月份，如“二〇二六年十二月”
#let datetime-master-cover-display(date) = {
  let digits = ("〇", "一", "二", "三", "四", "五", "六", "七", "八", "九")
  let year = str(date.year()).clusters().map(d => digits.at(int(d))).join("")
  let m = date.month()
  let months = ("", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十", "十一", "十二")
  year + "年" + months.at(m) + "月"
}

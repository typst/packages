#import "@preview/golixp-resume-zh-cn:0.2.0": resume
#import "content.typ": name, role, data

// 在 content.typ 编辑个人信息。修改默认主题，或在编译时传入 --input theme=pine。
#let theme = sys.inputs.at("theme", default: "teal")
#set document(title: name + " · " + role, author: name)
#resume(theme: theme, data: data)

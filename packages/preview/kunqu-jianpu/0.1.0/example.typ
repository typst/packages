// SPDX-License-Identifier: MIT
// 模板用法示例（原创文字，不包含具体剧目的曲谱或剧本整理稿）
// 演示：换气符、夹白、渐慢斜体、拼音注音、锣鼓点标红、双人同念、长念白自动换行
// 编译：typst compile example.typ example.pdf

#import "script-dialogue.typ": *
#show: script-setup

#script-title("示例剧目", "模板用法演示 · 换气符 / 夹白 / 双人同念", "20270102")

#line[人物：甲〔旦〕、乙〔生〕]
#cont[〔小锣打上〕]

#say[甲][【示例曲牌】1=C（尺字调）]
#aria(
```
{
N: @meter(0, 4) 1 2 ^@adjust(@text("（甲夹白：请君且慢，听我道来。）",size=0.7em),dx=-40px,dy=-15px) 3 - @text("𝆫",size=1.5em) | 2 3 2 1 |
L: 春 风 入 @ 帘 卷 来 @
}
```
)
#aria(
```
{
N: 3 - @text("𝆫",size=1.5em) 2 ^@adjust(@text("*渐慢*",size=0.6em),dx=-2px) 1 ^$fermata - |||
L: 花 @ 影 静 @
}
```
)

#say[甲][#py[绰][chuò]此一句演示拼音注音，#perc[〔大大大大 台〕]锣鼓点标红。]
#cont("〔大大大大 台〕传入纯字符串时，其中锣鼓点会自动标红。")
#say[乙][这是一段较长的念白，用来演示角色名固定在左列、台词在右列自动换行并与台词列左缘对齐的效果，不需要手动断行。]
#say-both(([甲], [乙]))[是。]
#cont[〔同下〕]

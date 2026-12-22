// DocDes 公共入口。仅导出文档排版和图表调用所需的名称。
#import "src/docdes.typ": docdes, cover, contents
#import "src/figure.typ": diagram
#import "src/theme.typ": eyebrow, ink, muted, rule, accent, amber, klein-blue, chapter-red, glacier-gray

// 流程图与行为树
#import "src/flowchart.typ": flowchart, game-loop, node, edge, branch
#import "src/behavior-tree.typ": behavior-tree, selector, sequence, condition, action, subtree

// 地图、表格与时间轴
#import "src/map-2d.typ": map2d
#import "src/table-des.typ": table-des
#import "src/segmented-scale.typ": segmented-scale
#import "src/timeline.typ": timeline, track, interval, event

// 公式与可视化
#import "src/formula.typ": formula, plot-des, heatmap-des, density-des

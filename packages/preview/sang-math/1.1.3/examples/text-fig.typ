#import "@preview/sang-math:1.1.3": exam-mode, step
#set page(width: 18cm, height: auto, margin: 14mm)
#set text(lang: "vi", size: 12pt)
#set par(justify: true)
#let (tn, ds, tln, tl) = exam-mode(mode: sys.inputs.at("mode", default: "loigiai"), show-boxes: true)
#let data = table(
  columns: 3, align: center, inset: 6pt,
  stroke: 0.5pt + rgb("adc0d9"),
  fill: (x, y) => if x == 0 { rgb("eaf2ff") },
  [Giá trị], [2], [5], [Tần số], [3], [7],
)
#tln([Tính số trung bình của mẫu số liệu cho trong bảng.], "4,1",
  id: "TLN01", fig: data, loigiai: [
    #step(fig: data, fig-pos: "left")[Tần số cho biết số lần xuất hiện của từng giá trị. Trong mẫu này có ba số $2$ và bảy số $5$. Tổng số quan sát là $3+7=10$. Ta nhân mỗi giá trị với tần số tương ứng rồi cộng các tích lại. Tổng các giá trị trong mẫu bằng $2 times 3 + 5 times 7 = 41$.]
    #step[Chia tổng cho số quan sát, ta được $overline(x)=41/10=4","1$.]
  ],
)

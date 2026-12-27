// =====================================================================
// bang-thong-ke.typ — BẢNG TẦN SỐ (THỐNG KÊ)
//
//   #import "bang-thong-ke.typ": *
//
// 4 loại bảng, mỗi loại xếp được hai chiều bằng tham số kieu:
//   kieu: "ngang" (mặc định) -> giá trị chạy theo CỘT
//   kieu: "doc"              -> giá trị chạy theo HÀNG, nhãn nằm ở hàng đầu
//   KHÔNG ghép nhóm, ĐƠN  -> bang-tan-so
//   KHÔNG ghép nhóm, ĐÔI  -> bang-tan-so-doi
//   CÓ  ghép nhóm,  ĐƠN   -> bang-ghep-nhom
//   CÓ  ghép nhóm,  ĐÔI   -> bang-ghep-nhom-doi
//
// "Biến đơn vị của giá trị dấu hiệu": tham số don-vi. Khi có, nhãn ô
// góc trên-trái hiện thành  «tên (đơn vị)», vd: Số tiền (nghìn đồng).
//
// Ghi chú chung:
//   gia-tri / tan-so : mảng nội dung hoặc số.
//   moc  : mảng mốc để TỰ tạo các khoảng ghép nhóm (n mốc -> n-1 khoảng).
//   nhom : thay cho moc nếu muốn tự truyền sẵn nội dung từng khoảng.
// =====================================================================

#import "slide.typ": _phong-to

// Nhãn ô góc: gắn thêm (đơn vị) nếu có.
#let nb-nhan(ten, don-vi) = if don-vi == none { ten } else { [#ten] + [ (] + [#don-vi] + [)] }

// Một khoảng nửa mở/đóng, vd [35; 40). In-line, hợp gu SGK.
#let khoang(a, b, dong-trai: true, dong-phai: false) = {
  let tl = if dong-trai { "[" } else { "(" }
  let tr = if dong-phai { "]" } else { ")" }
  [#tl] + [#a] + [; ] + [#b] + [#tr]
}

// n mốc -> mảng n-1 khoảng [m0;m1), [m1;m2), ...
#let khoang-tu-moc(moc, dong-trai: true, dong-phai: false) = range(moc.len() - 1).map(
  i => khoang(moc.at(i), moc.at(i + 1), dong-trai: dong-trai, dong-phai: dong-phai),
)

// Bề rộng của TỪ dài nhất trong nhãn (cột nhãn không được hẹp hơn, kẻo chữ
// tràn sang cột bên). Gọi trong context.
#let nb-tu-rong-nhat(x) = {
  let manh = ()   // các mảnh chữ; none = chỗ được xuống dòng
  let hang-doi = ([#x],)
  while hang-doi.len() > 0 {
    let y = hang-doi.remove(0)
    if y == [ ] { manh.push(none) }
    else if y.has("children") { hang-doi = y.children + hang-doi }
    else if y.func() == text and y.has("text") {
      for (i, t) in y.text.split(" ").enumerate() {
        if i > 0 { manh.push(none) }
        if t != "" { manh.push(t) }
      }
    } else { manh.push(y) }
  }
  let lon = 0pt
  let tu = 0pt
  for m in manh {
    if m == none { tu = 0pt } else { tu += measure(strong([#m])).width }
    lon = calc.max(lon, tu)
  }
  lon
}

// ------- LÕI DỰNG BẢNG -------
// nhan-gia-tri : nội dung ô góc trên-trái (nhãn của giá trị).
// gia-tri      : mảng các giá trị.
// hang         : mảng ((nhãn, mảng-số), ...) cho các dãy tần số.
// kieu         : "ngang" (mỗi dãy một hàng) | "doc" (mỗi dãy một cột).
#let nb-bang(
  nhan-gia-tri,
  gia-tri,
  hang,
  kieu: "ngang",
  // 1em = theo cỡ chữ nơi đặt bảng: vẫn 11pt trong đề A4, tự lên 19pt
  // trong beamer mặc định. Truyền một length cụ thể để ghi đè như trước.
  co-chu: 1em,
  mau-vien: black,
  day-vien: 0.7pt,
  mau-tieu-de: none,   // tô nền ô nhãn: cột đầu (ngang) / hàng đầu (doc)
  rong-nhan: auto,     // bề rộng cột đầu tiên
) = _phong-to({
  assert(
    kieu in ("ngang", "doc"),
    message: "Bảng thống kê: kieu chỉ nhận \"ngang\" hoặc \"doc\".",
  )
  let n = gia-tri.len()
  set text(size: co-chu)
  let o(x) = align(center + horizon, [#x])
  let nhan(x) = align(left + horizon, strong([#x]))

  if kieu == "doc" {
    for (i, hg) in hang.enumerate() {
      assert(
        hg.at(1).len() == n,
        message: "Bảng thống kê: dãy tần số thứ " + str(i + 1) + " có "
          + str(hg.at(1).len()) + " số, cần " + str(n) + " số (bằng số giá trị).",
      )
    }
    // KHÔNG dùng return ở đây: return thoát cả nb-bang, bỏ mất _phong-to.
    table(
      columns: (rong-nhan,) + (auto,) * hang.len(),
      inset: (x: 8pt, y: 6pt),
      align: center + horizon,
      stroke: day-vien + mau-vien,
      // Hàng nhãn lặp lại khi bảng sang trang.
      table.header(..(nhan-gia-tri, ..hang.map(hg => hg.at(0))).map(
        x => table.cell(fill: mau-tieu-de, o(strong([#x]))),
      )),
      ..range(n).map(i => (o(gia-tri.at(i)), ..hang.map(hg => o(hg.at(1).at(i))))).flatten(),
    )
  } else {
    let cells = ()
    // hàng tiêu đề: nhãn giá trị + các giá trị
    cells.push(if mau-tieu-de == none { nhan(nhan-gia-tri) } else {
      table.cell(fill: mau-tieu-de, nhan(nhan-gia-tri))
    })
    for v in gia-tri { cells.push(o(v)) }
    // các hàng tần số
    for hg in hang {
      let ten = hg.at(0)
      let mang = hg.at(1)
      cells.push(if mau-tieu-de == none { nhan(ten) } else {
        table.cell(fill: mau-tieu-de, nhan(ten))
      })
      for t in mang { cells.push(o(t)) }
    }

    let ve(cot, le) = table(
      columns: (cot,) + (auto,) * n,
      inset: (x: le, y: 6pt),
      align: center + horizon,
      stroke: day-vien + mau-vien,
      ..cells,
    )
    // Vừa bề ngang thì để nguyên. Rộng quá (đề trên điện thoại, nhiều cột): thu lề
    // ô, cột nhãn lấy phần còn lại nhưng không hẹp hơn từ dài nhất của nhãn.
    if rong-nhan != auto { ve(rong-nhan, 8pt) } else {
      layout(kv => {
        if measure(ve(auto, 8pt)).width <= kv.width { return ve(auto, 8pt) }
        let cac-nhan = (nhan-gia-tri, ..hang.map(hg => hg.at(0)))
        let hep = calc.max(..cac-nhan.map(nb-tu-rong-nhat)) + 8.5pt
        let du = calc.max(..cac-nhan.map(x => measure(strong([#x])).width)) + 8.5pt
        let con = kv.width - (measure(ve(du, 4pt)).width - du)
        ve(calc.max(hep, calc.min(du, con)), 4pt)
      })
    }
  }
})

// ===================== KHÔNG GHÉP NHÓM =====================

// ĐƠN — một dãy tần số.
#let bang-tan-so(
  gia-tri: (),
  tan-so: (),
  ten-gia-tri: [Giá trị],
  ten-tan-so: [Tần số],
  don-vi: none,
  kieu: "ngang",      // "ngang" | "doc"
  ..tuy-chon,
) = nb-bang(
  nb-nhan(ten-gia-tri, don-vi),
  gia-tri,
  ((ten-tan-so, tan-so),),
  kieu: kieu,
  ..tuy-chon,
)

// ĐÔI — hai dãy tần số (vd Nam / Nữ).
#let bang-tan-so-doi(
  gia-tri: (),
  tan-so-1: (),
  tan-so-2: (),
  ten-gia-tri: [Giá trị],
  ten-1: [Nhóm 1],
  ten-2: [Nhóm 2],
  don-vi: none,
  kieu: "ngang",      // "ngang" | "doc"
  ..tuy-chon,
) = nb-bang(
  nb-nhan(ten-gia-tri, don-vi),
  gia-tri,
  ((ten-1, tan-so-1), (ten-2, tan-so-2)),
  kieu: kieu,
  ..tuy-chon,
)

// ======================= CÓ GHÉP NHÓM =======================

// ĐƠN — một dãy tần số. Truyền moc (mốc) hoặc nhom (khoảng sẵn).
#let bang-ghep-nhom(
  moc: none,
  nhom: none,
  tan-so: (),
  ten-nhom: [Nhóm],
  ten-tan-so: [Tần số],
  don-vi: none,
  kieu: "ngang",      // "ngang" | "doc"
  dong-phai: false,   // khoảng cuối đóng phải?
  ..tuy-chon,
) = {
  let cac-khoang = if nhom != none { nhom } else { khoang-tu-moc(moc, dong-phai: dong-phai) }
  nb-bang(
    nb-nhan(ten-nhom, don-vi),
    cac-khoang,
    ((ten-tan-so, tan-so),),
    kieu: kieu,
    ..tuy-chon,
  )
}

// ĐÔI — hai dãy tần số trên cùng bộ khoảng.
#let bang-ghep-nhom-doi(
  moc: none,
  nhom: none,
  tan-so-1: (),
  tan-so-2: (),
  ten-nhom: [Nhóm],
  ten-1: [Nhóm 1],
  ten-2: [Nhóm 2],
  don-vi: none,
  kieu: "ngang",      // "ngang" | "doc"
  dong-phai: false,
  ..tuy-chon,
) = {
  let cac-khoang = if nhom != none { nhom } else { khoang-tu-moc(moc, dong-phai: dong-phai) }
  nb-bang(
    nb-nhan(ten-nhom, don-vi),
    cac-khoang,
    ((ten-1, tan-so-1), (ten-2, tan-so-2)),
    kieu: kieu,
    ..tuy-chon,
  )
}

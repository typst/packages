// =====================================================================
// bieu-do-thong-ke.typ — BIỂU ĐỒ THỐNG KÊ (CT GDPT 2018)
//
//   #import "bieu-do-thong-ke.typ": *
//
// 7 biểu đồ dựng sẵn (KHÔNG nhận ctx — tự dựng khung như truc-so;
// vẽ chồng qua `them: ctx => ...` như mọi hình khác):
//   bieu-do-tan-so   : HISTOGRAM tần số ghép nhóm — cột DÍNH SÁT nhau
//                      (kèm `gap-khuc: true` vẽ chồng đường gấp khúc tần số)
//   da-giac-tan-so   : đường gấp khúc tần số (ogive) đứng riêng
//   bieu-do-cot      : biểu đồ cột RỜI cho giá trị rời rạc (số hoặc chữ)
//   bieu-do-cot-kep  : biểu đồ cột KÉP — nhiều dãy số liệu đứng cạnh nhau
//   bieu-do-doan-thang: biểu đồ đoạn thẳng — một hay nhiều đường gấp khúc
//   bieu-do-hop      : biểu đồ hộp (box plot) — tứ phân vị Toán 10
//   bieu-do-quat     : biểu đồ quạt tròn (pie chart) — chia góc theo %
//
// 2 hàm TRẢ GIÁ TRỊ (không vẽ):
//   tu-phan-vi(du-lieu)            -> (min:, q1:, q2:, q3:, max:)  [SGK 10]
//   tu-phan-vi-ghep-nhom(moc, tan-so) -> (q1:, q2:, q3:)           [SGK 11]
//
// Dữ liệu vào KHỚP với bang-thong-ke.typ: cùng `moc:` (n+1 mốc -> n nhóm)
// và `tan-so:` — một nguồn số liệu dùng được cả bảng lẫn biểu đồ.
// =====================================================================
#import "ve.typ": *
#import "do-thi.typ": so-dep, so-toan
#import "slide.typ": _phong-to

// Bảng màu mặc định cho biểu đồ quạt/cột.
#let nb-mau-bd = (
  rgb("#4e79a7"), rgb("#f28e2b"), rgb("#e15759"), rgb("#76b7b4"),
  rgb("#59a14f"), rgb("#edc949"), rgb("#b07aa1"), rgb("#9c755f"),
)

// Bước chia "đẹp" 1/2/5·10^k cho trục tung (~muc vạch).
#let nb-buoc-dep(vmax, muc: 5) = {
  let raw = calc.max(vmax, 1e-9) / muc
  let k = calc.floor(calc.log(raw))
  let p = calc.pow(10.0, k)
  let r = raw / p
  let m = if r <= 1 { 1 } else if r <= 2 { 2 } else if r <= 5 { 5 } else { 10 }
  m * p
}

// Chỗ trống phải nới thêm bên PHẢI khung để đặt TÊN TRỤC HOÀNH cạnh mũi tên.
// Trước đây nhãn đặt "above-left" ngay tại đầu mũi tên nên nằm ĐÈ LÊN biểu đồ
// (trục vẽ xuyên qua chữ). Nay nhãn lui hẳn sang phải đầu mũi tên, và khung
// được nới đúng bằng bề rộng chữ để nhãn không tràn ra ngoài hình.
// TRẢ VỀ số ĐƠN VỊ TOẠ ĐỘ cần cộng thêm vào xmax. PHẢI gọi trong `context`.
#let nb-cho-ten-x(ten-x, w, base, co-chu: 10em / 11, cach: 5pt) = {
  if ten-x == none { return 0 }
  let s = measure(text(size: co-chu, ten-x))
  let k = calc.min((s.width + cach) / w, 0.55)
  base * k / (1 - k)
}

// Chừa đủ khoảng vật lý giữa đỉnh cột cao nhất và tên trục tung. Với cỡ chữ
// A4 cũ, mốc 18% vẫn thắng nên hình không đổi; khi chữ lớn theo beamer, phần
// đầu trục tự nới để tên trục và số trên đỉnh cột không đè nhau.
// PHẢI gọi trong `context` vì `co-chu` có thể dùng đơn vị em.
#let nb-dinh-bd(fmax, buoc, h, co-chu) = {
  let cao-chu = measure(text(size: co-chu)[Mg]).height
  let r = calc.min(0.45, 1.5 * cao-chu / h)
  calc.max(fmax * 1.18, buoc, fmax / (1 - r))
}

// Trục Ox + Oy (mũi tên), nhãn tên trục.
#let nb-truc-bd(ctx, x0, xb, ytop, ten-x, ten-y, huong-y: "right") = {
  doan(ctx, (x0, 0), (xb, 0), day: 0.9pt)
  dau-mui-ten(ctx, (x0, 0), (xb, 0))
  doan(ctx, (x0, 0), (x0, ytop), day: 0.9pt)
  dau-mui-ten(ctx, (x0, 0), (x0, ytop))
  if ten-x != none { nhan(ctx, (xb, 0), ten-x, huong: "right", cach: 5pt) }
  if ten-y != none { nhan(ctx, (x0, ytop), ten-y, huong: huong-y, cach: 7pt) }
}

// Vạch chia + số trên trục tung (tại k·buoc) và các đường lưới ngang mờ.
#let nb-vach-tung(ctx, x0, xb, buoc, vmax, so: true, luoi: false) = {
  let dx = 2.6pt / ctx.sx
  let k = 1
  while k * buoc <= vmax * 1.02 + buoc * 0.0001 {
    let y = k * buoc
    if luoi { doan(ctx, (x0, y), (xb, y), mau: luma(86%), day: 0.5pt) }
    doan(ctx, (x0 - dx, y), (x0 + dx, y), day: 0.8pt)
    if so { nhan(ctx, (x0, y), [#so-dep(y)], huong: "left", cach: 5pt) }
    k += 1
  }
}

// Vạch chia + số trên trục hoành tại các hoành độ xs.
#let nb-vach-hoanh(ctx, xs, so: true) = {
  let dy = 2.6pt / ctx.sy
  for x in xs {
    doan(ctx, (x, -dy), (x, dy), day: 0.8pt)
    if so { nhan(ctx, (x, 0), [#so-dep(x)], huong: "below", cach: 5pt) }
  }
}

// =====================================================================
// HISTOGRAM — biểu đồ tần số ghép nhóm, cột dính sát nhau.
//   moc    : n+1 mốc SỐ (như bang-ghep-nhom) -> n cột
//   tan-so : n tần số (hoặc tần số tương đối — đổi ten-y cho khớp)
//   gap-khuc: true -> vẽ chồng đường gấp khúc tần số (nối trung điểm đỉnh cột,
//             kéo dài về 0 ở hai nhóm ảo ngoài cùng)
// =====================================================================
#let bieu-do-tan-so(
  moc: (),
  tan-so: (),
  w: 9cm, h: 5.5cm,
  mau: rgb(78, 121, 167, 160),   // màu tô cột
  vien: rgb("#2f5d8a"),          // màu viền cột
  ten-x: none,                   // nhãn trục hoành (vd [Chiều cao (cm)])
  ten-y: [Tần số],
  so-dinh: true,                 // ghi tần số trên đỉnh mỗi cột
  so-truc: true,                 // số trên 2 trục
  buoc-y: auto,                  // bước chia trục tung (auto = 1/2/5·10^k)
  luoi-ngang: false,             // lưới ngang mờ theo vạch trục tung
  gap-khuc: false,
  mau-gap-khuc: red,
  co-chu: 10em / 11,
  them: none,
) = {
  let n = tan-so.len()
  let m0 = moc.first()
  let mn = moc.last()
  let fmax = calc.max(..tan-so)
  let by = if buoc-y == auto { nb-buoc-dep(fmax) } else { buoc-y }
  let b1 = moc.at(1) - m0
  let bn = mn - moc.at(n - 1)
  let x0 = m0 - b1 * 0.55        // trục tung đặt hụt sang trái nửa nhóm
  let xb = mn + bn * 0.7
  let xa = x0 - (xb - x0) * 0.02
  _phong-to(context {
  let ytop = nb-dinh-bd(fmax, by, h, co-chu)
  let huong-y = if (measure(text(size: co-chu)[MMMM]).width
      > measure(text(size: 12pt)[MMMM]).width) { "above-right" } else { "right" }
  hinh(
    w: w, h: h,
    xmin: xa, xmax: xb + nb-cho-ten-x(ten-x, w, xb - xa, co-chu: co-chu),
    ymin: -ytop * 0.16, ymax: ytop * 1.06,
    co-chu: co-chu,
    ctx => {
      if luoi-ngang { nb-vach-tung(ctx, x0, xb, by, fmax, so: false, luoi: true) }
      // các cột dính sát nhau
      for i in range(n) {
        let (a, b, f) = (moc.at(i), moc.at(i + 1), tan-so.at(i))
        da-giac(ctx, ((a, 0), (b, 0), (b, f), (a, f)), to: mau, mau: vien, day: 0.9pt)
        if so-dinh and f > 0 {
          nhan(ctx, ((a + b) / 2, f), [#so-dep(f)], huong: "above", cach: 4pt)
        }
      }
      // đường gấp khúc tần số chồng lên (kéo về 0 ở 2 nhóm ảo ngoài cùng)
      if gap-khuc {
        let pts = ((m0 - b1 / 2, 0),)
        for i in range(n) {
          pts.push(((moc.at(i) + moc.at(i + 1)) / 2, tan-so.at(i)))
        }
        pts.push((mn + bn / 2, 0))
        duong-gap-khuc(ctx, pts, mau: mau-gap-khuc, day: 1.1pt)
        for p in pts { diem(ctx, p, mau: mau-gap-khuc, bk: 1.8pt) }
      }
      nb-truc-bd(ctx, x0, xb, ytop, ten-x, ten-y, huong-y: huong-y)
      nb-vach-tung(ctx, x0, xb, by, fmax, so: so-truc)
      nb-vach-hoanh(ctx, moc, so: so-truc)
      if them != none { them(ctx) }
    },
  )
  })
}

// =====================================================================
// ĐƯỜNG GẤP KHÚC TẦN SỐ (ogive) đứng riêng — nối trung điểm các nhóm.
//   keo-dai: true -> nối thêm về 0 tại trung điểm 2 nhóm ảo ngoài cùng (SGK)
// =====================================================================
#let da-giac-tan-so(
  moc: (),
  tan-so: (),
  w: 9cm, h: 5.5cm,
  mau: rgb("#1d4ed8"),
  ten-x: none,
  ten-y: [Tần số],
  so-dinh: true,
  so-truc: true,
  buoc-y: auto,
  luoi-ngang: false,
  keo-dai: true,
  co-chu: 10em / 11,
  them: none,
) = {
  let n = tan-so.len()
  let m0 = moc.first()
  let mn = moc.last()
  let fmax = calc.max(..tan-so)
  let by = if buoc-y == auto { nb-buoc-dep(fmax) } else { buoc-y }
  let b1 = moc.at(1) - m0
  let bn = mn - moc.at(n - 1)
  let x0 = m0 - b1 * 0.55
  let xb = mn + bn * 0.7
  let xa = x0 - (xb - x0) * 0.02
  _phong-to(context {
  let ytop = nb-dinh-bd(fmax, by, h, co-chu)
  let huong-y = if (measure(text(size: co-chu)[MMMM]).width
      > measure(text(size: 12pt)[MMMM]).width) { "above-right" } else { "right" }
  hinh(
    w: w, h: h,
    xmin: xa, xmax: xb + nb-cho-ten-x(ten-x, w, xb - xa, co-chu: co-chu),
    ymin: -ytop * 0.16, ymax: ytop * 1.06,
    co-chu: co-chu,
    ctx => {
      if luoi-ngang { nb-vach-tung(ctx, x0, xb, by, fmax, so: false, luoi: true) }
      let giua = range(n).map(i => ((moc.at(i) + moc.at(i + 1)) / 2, tan-so.at(i)))
      let pts = if keo-dai {
        ((m0 - b1 / 2, 0),) + giua + ((mn + bn / 2, 0),)
      } else { giua }
      duong-gap-khuc(ctx, pts, mau: mau, day: 1.1pt)
      for p in pts { diem(ctx, p, mau: mau, bk: 1.9pt) }
      if so-dinh {
        for (i, p) in giua.enumerate() {
          if tan-so.at(i) > 0 { nhan(ctx, p, [#so-dep(p.at(1))], huong: "above", cach: 5pt, mau: mau) }
        }
      }
      nb-truc-bd(ctx, x0, xb, ytop, ten-x, ten-y, huong-y: huong-y)
      nb-vach-tung(ctx, x0, xb, by, fmax, so: so-truc)
      nb-vach-hoanh(ctx, moc, so: so-truc)
      if them != none { them(ctx) }
    },
  )
  })
}

// =====================================================================
// BIỂU ĐỒ CỘT RỜI — giá trị rời rạc (số HOẶC nhãn chữ), cột cách nhau.
//   gia-tri: mảng số (đặt cột đúng hoành độ) hoặc mảng nội dung/chuỗi
//            (cột đặt đều tại 1, 2, 3, ...)
//   rong   : bề rộng cột theo tỉ lệ khoảng cách nhỏ nhất giữa 2 cột
// =====================================================================
#let bieu-do-cot(
  gia-tri: (),
  tan-so: (),
  w: 9cm, h: 5.5cm,
  mau: rgb(78, 121, 167, 160),
  vien: rgb("#2f5d8a"),
  ten-x: none,
  ten-y: [Tần số],
  rong: 0.5,
  so-dinh: true,
  so-truc: true,
  buoc-y: auto,
  luoi-ngang: false,
  co-chu: 10em / 11,
  them: none,
) = {
  let n = tan-so.len()
  let bang-so = gia-tri.all(v => type(v) == int or type(v) == float)
  let xs = if bang-so { gia-tri } else { range(1, n + 1) }
  // khoảng cách nhỏ nhất giữa 2 cột kề nhau
  let kc = if n >= 2 {
    calc.min(..range(n - 1).map(i => xs.at(i + 1) - xs.at(i)))
  } else { 1 }
  let nua = kc * rong / 2
  let fmax = calc.max(..tan-so)
  let by = if buoc-y == auto { nb-buoc-dep(fmax) } else { buoc-y }
  let x0 = xs.first() - kc * 0.8
  let xb = xs.last() + kc * 0.8
  let xa = x0 - (xb - x0) * 0.02
  _phong-to(context {
  let ytop = nb-dinh-bd(fmax, by, h, co-chu)
  let huong-y = if (measure(text(size: co-chu)[MMMM]).width
      > measure(text(size: 12pt)[MMMM]).width) { "above-right" } else { "right" }
  hinh(
    w: w, h: h,
    xmin: xa, xmax: xb + nb-cho-ten-x(ten-x, w, xb - xa, co-chu: co-chu),
    ymin: -ytop * 0.16, ymax: ytop * 1.06,
    co-chu: co-chu,
    ctx => {
      if luoi-ngang { nb-vach-tung(ctx, x0, xb, by, fmax, so: false, luoi: true) }
      for i in range(n) {
        let (x, f) = (xs.at(i), tan-so.at(i))
        da-giac(ctx, ((x - nua, 0), (x + nua, 0), (x + nua, f), (x - nua, f)),
          to: mau, mau: vien, day: 0.9pt)
        if so-dinh and f > 0 { nhan(ctx, (x, f), [#so-dep(f)], huong: "above", cach: 4pt) }
      }
      nb-truc-bd(ctx, x0, xb, ytop, ten-x, ten-y, huong-y: huong-y)
      nb-vach-tung(ctx, x0, xb, by, fmax, so: so-truc)
      // nhãn chân cột: số -> so-dep, chữ -> in nguyên
      let dy = 2.6pt / ctx.sy
      for (i, x) in xs.enumerate() {
        doan(ctx, (x, -dy), (x, dy), day: 0.8pt)
        if so-truc {
          let nd = if bang-so { [#so-dep(x)] } else { [#gia-tri.at(i)] }
          nhan(ctx, (x, 0), nd, huong: "below", cach: 5pt)
        }
      }
      if them != none { them(ctx) }
    },
  )
  })
}

// =====================================================================
// BIỂU ĐỒ CỘT KÉP — hai (hay nhiều) dãy số liệu đứng cạnh nhau ở mỗi mục.
// Mỗi dãy positional: (tên, số-liệu) hoặc (tên, số-liệu, màu).
//   gia-tri  : tên các mục trên trục hoành (chữ hoặc số), đặt cách đều;
//              tên dài tự xuống dòng trong phạm vi mục của nó
//   rong     : bề rộng CẢ NHÓM cột theo khoảng cách giữa hai mục (0..1)
//   chu-thich: "duoi" | "tren" | none — chú giải màu các dãy
//   số liệu `none` = mục đó không có số liệu, bỏ trống chỗ cột
// =====================================================================
// Đậm nhạt xen kẽ để in đen trắng vẫn phân biệt được hai cột cạnh nhau.
#let nb-mau-cot-kep = (rgb("#1f5fa8"), rgb("#f09c38"), rgb("#a8326e"), rgb("#3fb8a0"))

/// bieu-do-cot-kep(([Nam], (18, 20)), ([Nữ], (22, 19)), gia-tri: ([8A], [8B]))
/// Biểu đồ cột kép: mỗi dãy là (tên, số liệu) hoặc (tên, số liệu, màu).
#let bieu-do-cot-kep(
  ..day-so,
  gia-tri: (),
  w: 11cm, h: 5.5cm,
  ten-x: none,
  ten-y: [Tần số],
  rong: 0.7,
  so-dinh: true,                 // ghi số liệu trên đỉnh mỗi cột
  so-truc: true,
  buoc-y: auto,
  luoi-ngang: false,
  chu-thich: "duoi",
  co-chu: 10em / 11,
  them: none,
) = {
  assert(day-so.named().len() == 0,
    message: "bieu-do-cot-kep: không có tham số " + day-so.named().keys().join(", "))
  let ds = day-so.pos()
  let n = gia-tri.len()
  let sd = ds.len()
  assert(sd > 0 and n > 0,
    message: "bieu-do-cot-kep: cần `gia-tri:` và ít nhất một dãy (tên, số liệu)")
  for (i, d) in ds.enumerate() {
    assert(type(d) == array and d.len() >= 2 and type(d.at(1)) == array,
      message: "bieu-do-cot-kep: dãy thứ " + str(i + 1) + " phải viết ([tên], (số, số, ...))")
    assert(d.at(1).len() == n,
      message: "bieu-do-cot-kep: dãy thứ " + str(i + 1) + " có " + str(d.at(1).len())
        + " số liệu nhưng `gia-tri` có " + str(n) + " mục")
  }
  assert(chu-thich in ("duoi", "tren", none),
    message: "bieu-do-cot-kep: `chu-thich` là \"duoi\", \"tren\" hoặc none")
  let mau-cua(i) = if ds.at(i).len() >= 3 { ds.at(i).at(2) }
    else { nb-mau-cot-kep.at(calc.rem(i, nb-mau-cot-kep.len())) }
  let tat-ca = ds.map(d => d.at(1)).flatten().filter(f => f != none)
  let fmax = calc.max(0, ..tat-ca)
  let by = if buoc-y == auto { nb-buoc-dep(fmax) } else { buoc-y }
  let x0 = 0.4
  let xb = n + 0.65
  let xa = x0 - (xb - x0) * 0.02
  let rc = rong / sd             // bề rộng một cột
  _phong-to(context {
    let xmax = xb + nb-cho-ten-x(ten-x, w, xb - xa, co-chu: co-chu)
    let mot = w / (xmax - xa)    // một mục trên trục hoành dài bao nhiêu
    let ytop = nb-dinh-bd(fmax, by, h, co-chu)
    let huong-y = if (measure(text(size: co-chu)[MMMM]).width
        > measure(text(size: 12pt)[MMMM]).width) { "above-right" } else { "right" }
    // tên mục: rộng quá thì xuống dòng, phần dưới trục nới theo tên cao nhất
    let ten-muc = gia-tri.map(v => {
      let nd = if type(v) in (int, float) { [#so-dep(v)] } else { [#v] }
      box(width: mot - 5pt, align(center, par(justify: false, nd)))
    })
    let cao-ten = if so-truc {
      calc.max(..ten-muc.map(t => measure(text(size: co-chu, t)).height))
    } else { 0pt }
    let r-duoi = calc.max(0.16 / 1.22, calc.min(0.5, (cao-ten + 9pt) / h))
    // số trên đỉnh: thu nhỏ vừa đủ để số của hai cột kề nhau không chạm nhau
    let rong-so = calc.max(0pt, ..tat-ca.map(f => measure(text(size: co-chu, so-dep(f))).width))
    let co-so = if sd > 1 and rong-so > 0pt {
      calc.max(0.6, calc.min(1.0, (mot * rc - 3pt) / rong-so))
    } else { 1.0 }
    let bd = hinh(
      w: w, h: h,
      xmin: xa, xmax: xmax,
      ymin: -ytop * 1.06 * r-duoi / (1 - r-duoi), ymax: ytop * 1.06,
      co-chu: co-chu,
      ctx => {
        if luoi-ngang { nb-vach-tung(ctx, x0, xb, by, fmax, so: false, luoi: true) }
        for i in range(sd) {
          let mc = mau-cua(i)
          for j in range(n) {
            let f = ds.at(i).at(1).at(j)
            if f == none { continue }
            let a = j + 1 - rong / 2 + i * rc
            da-giac(ctx, ((a, 0), (a + rc, 0), (a + rc, f), (a, f)),
              to: mc, mau: white, day: 0.8pt)
            if so-dinh {
              nhan(ctx, (a + rc / 2, f), text(size: co-so * 1em, so-dep(f)),
                huong: "above", cach: 3pt)
            }
          }
        }
        nb-truc-bd(ctx, x0, xb, ytop, ten-x, ten-y, huong-y: huong-y)
        nb-vach-tung(ctx, x0, xb, by, fmax, so: so-truc)
        if so-truc {
          for (j, t) in ten-muc.enumerate() {
            nhan(ctx, (j + 1, 0), t, huong: "below", cach: 5pt)
          }
        }
        if them != none { them(ctx) }
      },
    )
    if chu-thich == none { return bd }
    let chu-giai = block(width: w, above: 0pt, below: 0pt, align(center, {
      set text(size: co-chu)
      set par(justify: false)
      ds.enumerate().map(((i, d)) => box(inset: (x: 0.7em), {
        box(width: 0.75em, height: 0.75em, fill: mau-cua(i))
        [~#d.at(0)]
      })).join(sym.zws)
    }))
    box(stack(dir: ttb, spacing: 5pt,
      ..if chu-thich == "tren" { (chu-giai, bd) } else { (bd, chu-giai) }))
  })
}

// =====================================================================
// BIỂU ĐỒ ĐOẠN THẲNG — một, hai (hay nhiều) đường gấp khúc theo thời gian.
// Mỗi dãy positional: (số, số, ...) hoặc (tên, số-liệu) hoặc (tên, số-liệu, màu).
//   gia-tri  : tên các mốc trên trục hoành (chữ hoặc số), đặt cách đều;
//              NĂM viết dạng chữ ([2019]) để khỏi bị tách hàng nghìn
//   goc-y    : số ghi ở gốc trục tung (auto = 0, có số âm thì tự hạ xuống)
//   so-dinh  : ghi số liệu cạnh điểm, tự chọn chỗ không đè lên đường
//   giong    : gióng nét đứt từ điểm xuống trục hoành
//   chu-thich: auto (từ hai dãy trở lên thì "duoi") | "duoi" | "tren" | none
//   số liệu `none` = mốc đó không có số liệu, đường bị ngắt
// =====================================================================
// Đủ đậm để số ghi cùng màu với đường vẫn đọc rõ khi in.
#let nb-mau-duong = (rgb("#1f5fa8"), rgb("#c55a11"), rgb("#2e7d32"), rgb("#8e3a9d"))

/// bieu-do-doan-thang((25, 40, 35), gia-tri: ([T1], [T2], [T3]))
/// bieu-do-doan-thang(([Nam], (25, 40)), ([Nữ], (30, 28)), gia-tri: ([T1], [T2]))
/// Biểu đồ đoạn thẳng một hoặc nhiều đường.
#let bieu-do-doan-thang(
  ..day-so,
  gia-tri: (),
  w: 9cm, h: 5cm,
  ten-x: none,
  ten-y: none,
  so-dinh: true,
  so-truc: true,
  buoc-y: auto,
  goc-y: auto,
  luoi-ngang: true,
  giong: false,
  chu-thich: auto,
  co-chu: 10em / 11,
  them: none,
) = {
  assert(day-so.named().len() == 0,
    message: "bieu-do-doan-thang: không có tham số " + day-so.named().keys().join(", "))
  let ds = day-so.pos().map(d => {
    assert(type(d) == array, message: "bieu-do-doan-thang: mỗi dãy phải viết (số, số, ...) hoặc ([tên], (số, số, ...))")
    if d.len() >= 2 and type(d.at(1)) == array { d } else { (none, d) }
  })
  let n = gia-tri.len()
  let sd = ds.len()
  assert(sd > 0 and n > 1,
    message: "bieu-do-doan-thang: cần `gia-tri:` (từ hai mốc) và ít nhất một dãy số liệu")
  for (i, d) in ds.enumerate() {
    assert(d.at(1).len() == n,
      message: "bieu-do-doan-thang: dãy thứ " + str(i + 1) + " có " + str(d.at(1).len())
        + " số liệu nhưng `gia-tri` có " + str(n) + " mốc")
  }
  assert(chu-thich in (auto, "duoi", "tren", none),
    message: "bieu-do-doan-thang: `chu-thich` là auto, \"duoi\", \"tren\" hoặc none")
  let vi-tri-cg = if chu-thich != auto { chu-thich } else if sd > 1 { "duoi" } else { none }
  let mau-cua(i) = if ds.at(i).len() >= 3 { ds.at(i).at(2) }
    else { nb-mau-duong.at(calc.rem(i, nb-mau-duong.len())) }
  // dãy thứ chẵn chấm rỗng: in đen trắng vẫn phân biệt được hai đường
  let cham(i) = circle(radius: 2.3pt, stroke: 1.2pt + mau-cua(i),
    fill: if calc.odd(i) { white } else { mau-cua(i) })
  let tat-ca = ds.map(d => d.at(1)).flatten().filter(f => f != none)
  assert(tat-ca.len() > 0, message: "bieu-do-doan-thang: chưa có số liệu nào")
  let (fmin, fmax) = (calc.min(..tat-ca), calc.max(..tat-ca))
  let day-tam = if goc-y == auto { calc.min(0, fmin) } else { goc-y }
  let by = if buoc-y == auto { nb-buoc-dep(fmax - day-tam) } else { buoc-y }
  let goc = if goc-y != auto { goc-y } else { by * calc.floor(day-tam / by) }
  assert(fmin >= goc,
    message: "bieu-do-doan-thang: `goc-y` phải không lớn hơn số liệu nhỏ nhất (" + str(fmin) + ")")
  let so-vach = calc.max(1, calc.ceil((fmax - goc) / by - 0.000001))
  let x0 = 0.45
  let xb = n + 0.6
  _phong-to(context {
    // `ti-le-hinh` nhân vào hình nhưng không nhân vào chữ: tính theo cỡ thật
    let t = nb-he-so-hinh(nb-ti-le-hinh.get())
    let (wt, ht) = ((w * t).to-absolute(), (h * t).to-absolute())
    // dấu phẩy thập phân (bản tiếng Anh giữ dấu chấm)
    let phay = if text.lang == "en" { "." } else { "," }
    let so(v) = [#so-dep(v).replace(".", phay).replace("-", sym.minus)]
    let do(nd) = measure(text(size: co-chu, nd))
    let trai = if so-truc {
      calc.max(..range(so-vach + 1).map(k => do(so(goc + k * by)).width)) + 7pt
    } else { 4pt }
    let phai = if ten-x == none { 4pt } else { do(ten-x).width + 7pt }
    let mot = (wt - trai - phai) / (xb - x0)
    assert(mot > 6pt, message: "bieu-do-doan-thang: `w` quá nhỏ so với số mốc")
    let ten-muc = gia-tri.map(v => {
      let nd = if type(v) in (int, float) { so(v) } else { [#v] }
      box(width: mot - 3pt, align(center, par(justify: false, nd)))
    })
    let duoi = if so-truc { calc.max(..ten-muc.map(m => do(m).height)) + 9pt } else { 5pt }
    let tren = if ten-y == none { 6pt } else { do(ten-y).height + 8pt }
    let cao-so = do([0]).height
    // từ gốc tới vạch cao nhất; trên đó chừa chỗ cho số ghi trên điểm + mũi tên
    let dinh = goc + so-vach * by
    let du = if so-dinh {
      calc.max(0pt, cao-so + 9pt - (dinh - fmax) / (dinh - goc) * (ht - duoi - tren))
    } else { 0pt }
    let sy = (ht - duoi - tren - du - 8pt) / (dinh - goc)
    let ytop = dinh + (du + 8pt) / sy
    let bd = hinh(
      w: w, h: h,
      xmin: x0 - trai / mot, xmax: xb + phai / mot,
      ymin: goc - duoi / sy, ymax: ytop + tren / sy,
      co-chu: co-chu,
      ctx => {
        for k in range(so-vach + 1) {
          let y = goc + k * by
          if k > 0 and luoi-ngang { doan(ctx, (x0, y), (xb - 0.2, y), mau: luma(82%), day: 0.5pt) }
          if k > 0 { doan(ctx, (x0 - 2.6pt / ctx.sx, y), (x0 + 2.6pt / ctx.sx, y), day: 0.8pt) }
          if so-truc { nhan(ctx, (x0, y), so(y), huong: "left", cach: 5pt) }
        }
        if giong {
          for j in range(n) {
            let cao = ds.map(d => d.at(1).at(j)).filter(f => f != none)
            if cao.len() > 0 {
              doan(ctx, (j + 1, goc), (j + 1, calc.max(..cao)), mau: luma(45%), day: 0.6pt, dut: true)
            }
          }
        }
        doan(ctx, (x0, goc), (xb, goc), day: 0.9pt)
        dau-mui-ten(ctx, (x0, goc), (xb, goc))
        doan(ctx, (x0, goc), (x0, ytop), day: 0.9pt)
        dau-mui-ten(ctx, (x0, goc), (x0, ytop))
        if ten-x != none { nhan(ctx, (xb, goc), ten-x, huong: "right", cach: 5pt) }
        if ten-y != none {
          // tên trục tung bắt đầu từ mép trái khung, nằm hẳn trên đầu mũi tên
          nhan(ctx, (ctx.xmin, ytop + tren / sy / 2), ten-y, huong: "right", cach: 0pt)
        }
        for (j, m) in ten-muc.enumerate() {
          doan(ctx, (j + 1, goc - 2.6pt / ctx.sy), (j + 1, goc + 2.6pt / ctx.sy), day: 0.8pt)
          if so-truc { nhan(ctx, (j + 1, goc), m, huong: "below", cach: 5pt) }
        }
        for i in range(sd) {
          let v = ds.at(i).at(1)
          for j in range(n - 1) {
            if v.at(j) != none and v.at(j + 1) != none {
              doan(ctx, (j + 1, v.at(j)), (j + 2, v.at(j + 1)), mau: mau-cua(i), day: 1.4pt)
            }
          }
        }
        for i in range(sd) {
          for (j, f) in ds.at(i).at(1).enumerate() {
            if f != none { nhan(ctx, (j + 1, f), cham(i), huong: "center") }
          }
        }
        if so-dinh {
          context {
            // Toạ độ trang (pt) của điểm; thử 16 hướng quanh điểm rồi lấy chỗ
            // xa các đoạn thẳng, các điểm và các số đã đặt nhất.
            let vt(i, j) = {
              if j < 0 or j >= n { return none }
              let f = ds.at(i).at(1).at(j)
              if f == none { none } else { toa-pt(ctx, (j + 1, f)) }
            }
            let (ox, oy) = toa-pt(ctx, (x0, goc))
            let da-dat = ()
            for j in range(n) {
              let gan = ()               // các điểm mẫu trên những đoạn ở gần mốc j
              for i in range(sd) {
                for k in (j - 1, j) {
                  let (a, b) = (vt(i, k), vt(i, k + 1))
                  if a != none and b != none {
                    gan += range(25).map(u => (a.at(0) + (b.at(0) - a.at(0)) * u / 24,
                      a.at(1) + (b.at(1) - a.at(1)) * u / 24))
                  }
                }
                if vt(i, j) != none { gan.push(vt(i, j)) }
              }
              for i in range(sd) {
                let p = vt(i, j)
                if p == none { continue }
                let nd = text(fill: mau-cua(i), so(ds.at(i).at(1).at(j)))
                let s = measure(nd)
                let (a, b) = (s.width.pt() / 2, s.height.pt() / 2)
                let tot = none
                for k in range(16) {
                  let g = 90deg + k * 22.5deg
                  let (ux, uy) = (calc.cos(g), -calc.sin(g))
                  let r = 4.5 + calc.min(
                    if calc.abs(ux) > 0.001 { a / calc.abs(ux) } else { 1000 },
                    if calc.abs(uy) > 0.001 { b / calc.abs(uy) } else { 1000 })
                  let (cx, cy) = (p.at(0) + r * ux, p.at(1) + r * uy)
                  let kc = 1000
                  for q in gan {
                    let (dx, dy) = (calc.max(calc.abs(q.at(0) - cx) - a, 0), calc.max(calc.abs(q.at(1) - cy) - b, 0))
                    kc = calc.min(kc, calc.sqrt(dx * dx + dy * dy))
                  }
                  for q in da-dat {
                    let (dx, dy) = (calc.max(calc.abs(q.at(0) - cx) - a - q.at(2), 0), calc.max(calc.abs(q.at(1) - cy) - b - q.at(3), 0))
                    kc = calc.min(kc, calc.sqrt(dx * dx + dy * dy))
                  }
                  // chạm trục hoành, trục tung thì loại; gần như nhau thì ưu tiên phía trên
                  if cy + b > oy - 1.5 or cx - a < ox + 1.5 { kc = kc - 100 }
                  let diem-so = calc.min(kc, 4) - 0.6 * uy
                  if tot == none or diem-so > tot.at(0) + 0.001 { tot = (diem-so, cx, cy) }
                }
                da-dat.push((tot.at(1), tot.at(2), a, b))
                place(dx: tot.at(1) * 1pt - s.width / 2, dy: tot.at(2) * 1pt - s.height / 2, nd)
              }
            }
          }
        }
        if them != none { them(ctx) }
      },
    )
    if vi-tri-cg == none { return bd }
    let chu-giai = block(width: w * t, above: 0pt, below: 0pt, align(center, {
      set text(size: co-chu)
      set par(justify: false)
      ds.enumerate().map(((i, d)) => box(inset: (x: 0.7em), {
        box(width: 1.8em, height: 0.6em, {
          place(horizon, line(length: 100%, stroke: 1.4pt + mau-cua(i)))
          place(center + horizon, cham(i))
        })
        [~#d.at(0)]
      })).join(sym.zws)
    }))
    box(stack(dir: ttb, spacing: 6pt,
      ..if vi-tri-cg == "tren" { (chu-giai, bd) } else { (bd, chu-giai) }))
  })
}

// =====================================================================
// TỨ PHÂN VỊ (số liệu KHÔNG ghép nhóm — SGK Toán 10):
// sắp xếp tăng; Q2 = trung vị; Q1/Q3 = trung vị nửa dưới/nửa trên
// (n lẻ thì KHÔNG kể Q2 vào hai nửa).
// =====================================================================
#let nb-trung-vi(d) = {
  let n = d.len()
  if calc.rem(n, 2) == 1 { d.at(int((n - 1) / 2)) }
  else { (d.at(int(n / 2) - 1) + d.at(int(n / 2))) / 2 }
}

#let tu-phan-vi(du-lieu) = {
  let d = du-lieu.sorted()
  let n = d.len()
  let nd = int(calc.floor(n / 2))
  (
    min: d.first(),
    q1: nb-trung-vi(d.slice(0, nd)),
    q2: nb-trung-vi(d),
    q3: nb-trung-vi(d.slice(n - nd)),
    max: d.last(),
  )
}

// Tứ phân vị của mẫu GHÉP NHÓM (SGK Toán 11): nội suy trong nhóm chứa Qk,
//   Qk = L + (k·n/4 − cf)/f · (R − L).
#let tu-phan-vi-ghep-nhom(moc, tan-so) = {
  let n = tan-so.sum()
  let q(k) = {
    let muc = k * n / 4
    let cf = 0
    for i in range(tan-so.len()) {
      let f = tan-so.at(i)
      if f > 0 and cf + f >= muc {
        return moc.at(i) + (muc - cf) / f * (moc.at(i + 1) - moc.at(i))
      }
      cf += f
    }
    moc.last()
  }
  (q1: q(1), q2: q(2), q3: q(3))
}

// =====================================================================
// BIỂU ĐỒ HỘP (box plot) — nằm ngang trên trục số, gióng đứt xuống trục.
//   du-lieu: mảng số thô (tự tính 5 số tóm tắt theo SGK 10), HOẶC
//   tom-tat: (min, q1, q2, q3, max) — mảng 5 số hay dict cùng khoá.
// =====================================================================
#let bieu-do-hop(
  du-lieu: none,
  tom-tat: none,
  w: 10cm, h: 3.9cm,
  mau: rgb(78, 121, 167, 90),
  vien: rgb("#2f5d8a"),
  ten: $x$,
  so: true,             // ghi 5 giá trị dưới trục
  co-chu: 10em / 11,
  them: none,
) = {
  let t = if du-lieu != none { tu-phan-vi(du-lieu) }
    else if type(tom-tat) == array {
      (min: tom-tat.at(0), q1: tom-tat.at(1), q2: tom-tat.at(2),
       q3: tom-tat.at(3), max: tom-tat.at(4))
    } else { tom-tat }
  let pad = calc.max((t.max - t.min) * 0.14, 0.5)
  let xa = t.min - pad
  let xb = t.max + pad * 1.4
  // hộp ở trên (tâm yc), trục số ở dưới (y = ytr)
  let yc = 0.42
  let nb = 0.4           // nửa chiều cao hộp
  let nr = 0.2           // nửa chiều cao vạch râu min/max
  let ytr = -0.78        // cao độ trục số
  _phong-to(context {
  hinh(
    w: w, h: h,
    xmin: xa, xmax: xb + nb-cho-ten-x(ten, w, xb - xa, co-chu: co-chu),
    ymin: -1.62, ymax: 1.05, co-chu: co-chu,
    ctx => {
    // gióng nét đứt 5 đặc trưng xuống trục
    for x in (t.min, t.q1, t.q2, t.q3, t.max) {
      doan(ctx, (x, yc - nb), (x, ytr), mau: luma(55%), day: 0.6pt, dut: true)
    }
    // râu + 2 vạch đầu mút
    doan(ctx, (t.min, yc), (t.q1, yc), day: 1pt)
    doan(ctx, (t.q3, yc), (t.max, yc), day: 1pt)
    doan(ctx, (t.min, yc - nr), (t.min, yc + nr), mau: vien, day: 1.2pt)
    doan(ctx, (t.max, yc - nr), (t.max, yc + nr), mau: vien, day: 1.2pt)
    // hộp Q1–Q3 + trung vị đậm
    da-giac(ctx, ((t.q1, yc - nb), (t.q3, yc - nb), (t.q3, yc + nb), (t.q1, yc + nb)),
      to: mau, mau: vien, day: 1.1pt)
    doan(ctx, (t.q2, yc - nb), (t.q2, yc + nb), mau: vien, day: 2pt)
    // trục số + vạch + 5 số
    doan(ctx, (xa, ytr), (xb, ytr), day: 0.9pt)
    dau-mui-ten(ctx, (xa, ytr), (xb, ytr))
    nhan(ctx, (xb, ytr), ten, huong: "right", cach: 5pt)
    let dv = 2.6pt / ctx.sy
    for x in (t.min, t.q1, t.q2, t.q3, t.max) {
      doan(ctx, (x, ytr - dv), (x, ytr + dv), day: 0.9pt)
      if so { nhan(ctx, (x, ytr), so-toan(x), huong: "below", cach: 6pt) }
    }
    if them != none { them(ctx) }
  })
  })
}

// =====================================================================
// BIỂU ĐỒ QUẠT TRÒN (pie chart) — chia góc theo tỉ lệ %.
// Mỗi mục positional: (tên, số-liệu) hoặc (tên, số-liệu, màu).
// Bắt đầu từ 12 giờ, quay theo chiều kim đồng hồ (kiểu SGK).
//   phan-tram: true -> ghi % trong quạt (quạt bé thì ghi kèm tên ngoài)
//   chu      : chữ riêng cho từng quạt thay cho %, vd (auto, [?], none)
//              auto = ghi % · none = bỏ trống
//   chu-thich: none (tên ghi cạnh quạt) | "duoi" | "phai" (chú giải màu)
//   bk       : bán kính hình tròn. Khai `bk` thì khung ÔM VỪA hình và tên
//              (tên dài không tràn ra chữ bên cạnh), `w` không còn tác dụng;
//              riêng chu-thich "duoi" thì `w` là bề rộng của chú giải.
//   Không khai `chu-thich`, `bk` -> khung cố định theo `w` như trước 0.4.4.
// =====================================================================
/// bieu-do-quat(([Đi bộ], 25), ([Xe đạp], 30), ([Khác], 45), chu: (auto, [?], auto), bk: 1.4cm)
/// Biểu đồ quạt tròn: mỗi mục là (tên, số liệu) hoặc (tên, số liệu, màu).
#let bieu-do-quat(
  ..muc,
  w: 7.5cm,
  phan-tram: true,
  chu: auto,
  chu-thich: none,
  bk: auto,
  vien: white,          // màu đường phân cách các quạt
  co-chu: 10em / 11,
  them: none,
) = {
  let ms = muc.pos()
  assert(chu == auto or (type(chu) == array and chu.len() == ms.len()),
    message: "bieu-do-quat: `chu` là auto hoặc mảng đủ " + str(ms.len()) + " mục, vd (auto, [?], none)")
  assert(chu-thich in ("duoi", "phai", none),
    message: "bieu-do-quat: `chu-thich` là \"duoi\", \"phai\" hoặc none")
  let tong = ms.map(m => m.at(1)).sum()
  let mau-cua(i) = if ms.at(i).len() >= 3 { ms.at(i).at(2) }
    else { nb-mau-bd.at(calc.rem(i, nb-mau-bd.len())) }
  // chữ ghi cho quạt thứ i (none = không ghi)
  let chu-cua(i, phan) = {
    let c = if chu == auto { auto } else { chu.at(i) }
    if c != auto { c }
    else if phan-tram { [#so-dep(calc.round(phan * 100, digits: 1))%] }
    else { none }
  }
  // Tên ngoài hình tròn: (điểm neo, nội dung, hướng) của từng quạt.
  let cac-ten = {
    let g = 90deg
    let ra = ()
    for (i, m) in ms.enumerate() {
      let phan = m.at(1) / tong
      let gm = g - phan * 180deg
      let (hx, hy) = (calc.cos(gm), calc.sin(gm))
      let huong = if hx > 0.35 { "right" } else if hx < -0.35 { "left" }
        else if hy > 0 { "above" } else { "below" }
      let c = chu-cua(i, phan)
      // quạt bé: tên + chữ gộp chung bên ngoài; có chú giải thì chỉ còn chữ
      let nd = if chu-thich != none { if phan < 0.08 { c } else { none } }
        else if phan >= 0.08 or c == none { [#m.at(0)] } else { [#m.at(0) (#c)] }
      ra.push(((hx * 1.06, hy * 1.06), nd, huong))
      g -= phan * 360deg
    }
    ra
  }
  let ve(ctx) = {
    let g = 90deg                       // bắt đầu 12 giờ
    for (i, m) in ms.enumerate() {
      let phan = m.at(1) / tong
      let g2 = g - phan * 360deg        // chiều kim đồng hồ
      let pts = ((0, 0),) + diem-cung((0, 0), 1, 1, g2, g, n: calc.max(int(phan * 72), 2))
      da-giac(ctx, pts, to: mau-cua(i), mau: vien, day: 1.2pt)
      // nhãn tại tia phân giác của quạt
      let gm = g - phan * 180deg
      let (hx, hy) = (calc.cos(gm), calc.sin(gm))
      let c = chu-cua(i, phan)
      if c != none and phan >= 0.08 {
        // chữ trắng đậm trong quạt
        let chu-dam = text(fill: white, weight: "bold", c)
        if chu-thich == none and bk == auto {
          nhan(ctx, (hx * 0.62, hy * 0.62), chu-dam, huong: "center")
        } else {
          // hình nhỏ: dời chữ ra gần viền, rồi mới thu nhỏ, cho nằm gọn trong quạt
          context {
            let s = measure(chu-dam)
            let (a, b) = (s.width / ctx.sx / 2, s.height / ctx.sy / 2)
            let vua(ti, ra) = (((1, 1), (1, -1), (-1, 1), (-1, -1)).all(((u, v)) => {
              let (x, y) = (hx * ra + u * a * ti, hy * ra + v * b * ti)
              let doc = x * hx + y * hy
              let ngang = calc.abs(x * hy - y * hx)
              (phan >= 0.5 or calc.atan2(doc, ngang) < phan * 180deg - 1deg) and x * x + y * y < 0.95
            }))
            let chon = none
            for ti in (1, 0.9, 0.8, 0.7) {
              for ra in (0.62, 0.68, 0.74, 0.8) {
                if chon == none and vua(ti, ra) { chon = (ti, ra) }
              }
            }
            let (ti, ra) = if chon == none { (0.7, 0.8) } else { chon }
            nhan(ctx, (hx * ra, hy * ra), text(size: ti * 1em, chu-dam), huong: "center")
          }
        }
      }
      let (neo, nd, huong) = cac-ten.at(i)
      if nd != none { nhan(ctx, neo, nd, huong: huong, cach: 4pt) }
      g = g2
    }
    if them != none { them(ctx) }
  }
  _phong-to(if chu-thich == none and bk == auto {
    hinh(w: w, xmin: -1.8, xmax: 1.8, ymin: -1.45, ymax: 1.45, co-chu: co-chu, ve)
  } else {
    context {
      let r = if bk == auto { w / 3.6 } else { bk }
      let r = r.to-absolute()
      // `ti-le-hinh` nhân vào hình nhưng không nhân vào chữ
      let t = nb-he-so-hinh(nb-ti-le-hinh.get())
      let rt = r * t
      let (trai, phai, tren, duoi) = (rt, rt, rt, rt).map(x => x + 1pt)
      for ((x, y), nd, huong) in cac-ten {
        if nd == none { continue }
        let s = measure(text(size: co-chu, nd))
        let (x, y) = (x * rt, y * rt)
        let (x1, x2) = if huong == "right" { (x, x + 4pt + s.width) }
          else if huong == "left" { (x - 4pt - s.width, x) }
          else { (x - s.width / 2, x + s.width / 2) }
        let (y1, y2) = if huong == "above" { (y, y + 4pt + s.height) }
          else if huong == "below" { (y - 4pt - s.height, y) }
          else { (y - s.height / 2, y + s.height / 2) }
        trai = calc.max(trai, 2pt - x1)
        phai = calc.max(phai, x2 + 2pt)
        tren = calc.max(tren, y2 + 2pt)
        duoi = calc.max(duoi, 3pt - y1)
      }
      let bd = hinh(
        w: (trai + phai) / t, h: (tren + duoi) / t,
        xmin: -trai / rt, xmax: phai / rt, ymin: -duoi / rt, ymax: tren / rt,
        co-chu: co-chu, ve)
      if chu-thich == none { bd } else {
        set text(size: co-chu)
        set par(justify: false)
        let o = ms.enumerate().map(((i, m)) => grid(
          columns: 2, column-gutter: 0.4em, align: horizon,
          box(width: 0.8em, height: 0.8em, fill: mau-cua(i)), [#m.at(0)]))
        let rong-o = calc.max(..o.map(x => measure(x).width))
        let cot = if chu-thich == "phai" { 1 } else {
          // số cột nhiều nhất còn vừa bề rộng `w`
          calc.max(1, calc.min(o.len(), calc.floor((w.to-absolute() + 1em.to-absolute()) / (rong-o + 1em.to-absolute()))))
        }
        let cg = grid(columns: (rong-o,) * cot, column-gutter: 1em, row-gutter: 0.55em, align: left + horizon, ..o)
        box(if chu-thich == "phai" {
          grid(columns: 2, column-gutter: 0.9em, align: horizon, bd, cg)
        } else {
          grid(columns: 1, row-gutter: 6pt, align: center, bd, cg)
        })
      }
    }
  })
}

// =====================================================================
// SỐ ĐẶC TRƯNG MẪU SỐ LIỆU (TRẢ GIÁ TRỊ, không vẽ — dùng thẳng trong lời giải)
// KHÔNG ghép nhóm: nhận mảng thô, hoặc gia-tri + tan-so: (bảng tần số).
// GHÉP NHÓM (moc, tan-so): trung bình/phương sai theo GIÁ TRỊ ĐẠI DIỆN
// (trung điểm nhóm); mốt/trung vị/tứ phân vị NỘI SUY theo SGK 11–12.
// =====================================================================

// Bung bảng tần số (gia-tri + tan-so) thành mảng thô; tan-so: none -> giữ nguyên.
#let nb-bung(du-lieu, tan-so) = {
  if tan-so == none { return du-lieu }
  let d = ()
  for (i, v) in du-lieu.enumerate() {
    for _ in range(tan-so.at(i)) { d.push(v) }
  }
  d
}

#let so-trung-binh(du-lieu, tan-so: none) = {
  if tan-so == none { du-lieu.sum() / du-lieu.len() }
  else {
    range(du-lieu.len()).map(i => du-lieu.at(i) * tan-so.at(i)).sum() / tan-so.sum()
  }
}

// Mốt: TRẢ VỀ MẢNG các giá trị có tần số lớn nhất (mẫu có thể nhiều mốt).
#let mot(du-lieu, tan-so: none) = {
  let (gt, ts) = if tan-so != none { (du-lieu, tan-so) } else {
    let dem = (:)
    for v in du-lieu {
      let k = repr(v)
      if k in dem { dem.insert(k, (v, dem.at(k).at(1) + 1)) }
      else { dem.insert(k, (v, 1)) }
    }
    (dem.values().map(c => c.at(0)), dem.values().map(c => c.at(1)))
  }
  let fmax = calc.max(..ts)
  range(gt.len()).filter(i => ts.at(i) == fmax).map(i => gt.at(i))
}

#let trung-vi(du-lieu, tan-so: none) = nb-trung-vi(nb-bung(du-lieu, tan-so).sorted())

// tu-phan-vi nay nhận thêm tan-so: (bảng tần số) — bọc lại bản gốc phía trên.
#let nb-tpv-tho = tu-phan-vi
#let tu-phan-vi(du-lieu, tan-so: none) = nb-tpv-tho(nb-bung(du-lieu, tan-so))

#let khoang-bien-thien(du-lieu, tan-so: none) = {
  let d = nb-bung(du-lieu, tan-so)
  calc.max(..d) - calc.min(..d)
}

#let khoang-tu-phan-vi(du-lieu, tan-so: none) = {
  let q = tu-phan-vi(du-lieu, tan-so: tan-so)
  q.q3 - q.q1
}

// Phương sai s² (SGK: chia n); hieu-chinh: true -> s'² chia (n − 1).
#let phuong-sai(du-lieu, tan-so: none, hieu-chinh: false) = {
  let d = nb-bung(du-lieu, tan-so)
  let n = d.len()
  let m = d.sum() / n
  d.map(v => (v - m) * (v - m)).sum() / (if hieu-chinh { n - 1 } else { n })
}

#let do-lech-chuan(du-lieu, tan-so: none, hieu-chinh: false) = calc.sqrt(
  phuong-sai(du-lieu, tan-so: tan-so, hieu-chinh: hieu-chinh),
)

// -------------------- GHÉP NHÓM (moc: n+1 mốc, tan-so: n) --------------------

// Giá trị đại diện = trung điểm từng nhóm.
#let nb-dai-dien(moc) = range(moc.len() - 1).map(i => (moc.at(i) + moc.at(i + 1)) / 2)

#let so-trung-binh-ghep-nhom(moc, tan-so) = so-trung-binh(nb-dai-dien(moc), tan-so: tan-so)

// Mốt (SGK 11): nhóm chứa mốt = nhóm tần số LỚN NHẤT (nhiều nhóm bằng nhau
// thì lấy nhóm đầu); Mo = L + (f₁−f₀)/((f₁−f₀)+(f₁−f₂))·h, f ngoài biên = 0.
#let mot-ghep-nhom(moc, tan-so) = {
  let fmax = calc.max(..tan-so)
  let j = tan-so.position(f => f == fmax)
  let f0 = if j > 0 { tan-so.at(j - 1) } else { 0 }
  let f2 = if j < tan-so.len() - 1 { tan-so.at(j + 1) } else { 0 }
  let h = moc.at(j + 1) - moc.at(j)
  let ms = (fmax - f0) + (fmax - f2)
  if ms == 0 { moc.at(j) + h / 2 } else { moc.at(j) + (fmax - f0) / ms * h }
}

#let trung-vi-ghep-nhom(moc, tan-so) = tu-phan-vi-ghep-nhom(moc, tan-so).q2

#let phuong-sai-ghep-nhom(moc, tan-so, hieu-chinh: false) = phuong-sai(
  nb-dai-dien(moc), tan-so: tan-so, hieu-chinh: hieu-chinh,
)

#let do-lech-chuan-ghep-nhom(moc, tan-so, hieu-chinh: false) = calc.sqrt(
  phuong-sai-ghep-nhom(moc, tan-so, hieu-chinh: hieu-chinh),
)

// R = mốc phải nhóm CUỐI có dữ liệu − mốc trái nhóm ĐẦU có dữ liệu.
#let khoang-bien-thien-ghep-nhom(moc, tan-so) = {
  let i = tan-so.position(f => f > 0)
  let j = tan-so.len() - 1 - tan-so.rev().position(f => f > 0)
  moc.at(j + 1) - moc.at(i)
}

#let khoang-tu-phan-vi-ghep-nhom(moc, tan-so) = {
  let q = tu-phan-vi-ghep-nhom(moc, tan-so)
  q.q3 - q.q1
}

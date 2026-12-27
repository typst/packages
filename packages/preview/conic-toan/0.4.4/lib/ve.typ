// =====================================================================
// ve.typ — ENGINE VẼ HÌNH THUẦN TYPST (không phụ thuộc package nào)
// Hệ toạ độ toán học: gốc do người dùng chọn, trục y hướng LÊN.
// Mọi hàm vẽ nhận `ctx` (do #hinh cung cấp) + toạ độ dạng (x, y) là số.
// Quy ước tham số chung: mau (màu), day (độ dày nét), dut (nét đứt).
// =====================================================================

// ---------- Khung vẽ ----------
// Tạo khung vẽ. `ve` là hàm nhận ctx và trả về nội dung vẽ.
// h: auto => tự tính để 2 trục CÙNG TỈ LỆ (nên giữ auto với hình hình học).
// Ngăn xếp ctx của các khung hình đang vẽ — cho phép GỌI HÀM VẼ KHÔNG CẦN ctx
// (xem _voi-ctx ngay dưới hinh). Đẩy vào khi vào khung, lấy ra khi rời khung.
#let nb-ctx-ht = state("bg-ctx-ht", ())

// ---------- CTX NGẦM: gọi hàm vẽ KHÔNG CẦN gõ ctx ----------
// Bọc hàm vẽ f(ctx, ...) thành hàm gọi được không cần ctx. Đối số đầu là ctx
// thì gọi thẳng (lối cũ); không thì phát một MARKER, để `nb-mo-ctx` (show-rule
// do chính khung hình cài) thay bằng lệnh vẽ thật với ctx của khung đó.
//
// ⚠⚠ TRUYỀN BẰNG MARKER + SHOW-RULE, KHÔNG DÙNG STATE NỮA (24/08/2026).
// Bản cũ đọc ngăn xếp `nb-ctx-ht` trong một `context`. Kênh state ấy hỏng ở hai
// chỗ: (a) trong `measure` thì `state.update` vô hiệu nên hàm vẽ không thấy
// ctx (mục (D) — trước đây panic, sau đó bỏ qua không vẽ); (b) hình đặt sâu
// trong câu hỏi có lời giải DÀI (nhánh chữ ôm hình của `voi-hinh`) thì chuỗi
// context lồng nhau không hội tụ kịp: hộp ra đúng cửa sổ mới mà nét vẽ bên
// trong lại đọc được ctx CŨ, hoặc thấy ngăn xếp rỗng nên không vẽ gì.
// Marker thì được giải ngay lúc áp show-rule, không phụ thuộc vị trí trong
// tài liệu ⇒ chạy đúng cả trong `measure`, lồng bao nhiêu lớp cũng được.
#let nb-ve-nhan = <bg-ve-ctx>
#let _voi-ctx(f) = (..a) => {
  let p = a.pos()
  if p.len() > 0 and type(p.at(0)) == dictionary and "sx" in p.at(0) {
    f(..a)
  } else {
    [#metadata((f: f, a: a))#nb-ve-nhan]
  }
}
// Mở marker thành lệnh vẽ thật. Hàm vẽ gọi NGOÀI mọi khung hình thì marker
// không ai bắt ⇒ là metadata vô hình, không vẽ gì và không phá bố cục.
// ⚠ Phải đặt TRƯỚC `nb-hinh-lam` — Typst bắt tên lúc ĐỊNH NGHĨA closure.
#let nb-mo-ctx(ctx, than) = {
  show <bg-ve-ctx>: it => (it.value.f)(ctx, ..it.value.a)
  than
}

// Dựng khung THẬT khi đã biết đủ cửa sổ (đường đi CŨ, không đổi một pt nào).
#let nb-hinh-lam(w, hh, xmin, xmax, ymin, ymax, co-chu, khung, cat, ve) = {
  let ctx = (
    w: w, h: hh,
    xmin: xmin, xmax: xmax, ymin: ymin, ymax: ymax,
    sx: w / (xmax - xmin),
    sy: hh / (ymax - ymin),
  )
  box(
    width: w, height: hh,
    stroke: if khung { 0.4pt + luma(70%) } else { none },
    clip: cat,
    {
      set text(size: co-chu)
      nb-ctx-ht.update(s => s + (ctx,))
      nb-mo-ctx(ctx, ve(ctx))
      nb-ctx-ht.update(s => s.slice(0, -1))
    },
  )
}

// ---------- TỰ DÒ CỬA SỔ TOẠ ĐỘ (xmin/xmax/ymin/ymax = auto) ----------
// KHÔNG phải khai giới hạn khung nữa: "vẽ tới đâu hiện tới đó" như TikZ.
// Cách làm: dựng THỬ hình bên trong một `measure`, dùng show-rule bắt MỌI
// lệnh `place` mà các hàm vẽ phát ra rồi thay bằng một block có bề rộng đúng
// bằng đại lượng cần lấy max — bề rộng của cả cụm chính là cực trị cần tìm.
// Nhờ bắt ở tầng `place` nên đo được cả BỀ RỘNG CHỮ của nhãn, đầu mũi tên,
// chấm điểm, đường tròn ngoại tiếp chìa ra ngoài đa giác… rồi mới dựng hình
// thật vừa khít.
// ⚠ Show-rule chỉ đặt TRONG phép đo nên hình khai cửa sổ tường minh KHÔNG hề
// đi qua cơ chế này (không tốn gì thêm).
// ⚠⚠ TUYỆT ĐỐI KHÔNG QUAY LẠI LỐI DÙNG `state` để gom số đo (đã vấp, cô phát
// hiện): nội dung dựng trong `measure` không vào tài liệu nên state vô hiệu,
// và chuỗi context lồng nhau không hội tụ kịp khi hình nằm sâu trong câu hỏi
// — hộp ra đúng cửa sổ mới mà nét vẽ bên trong lại theo cửa sổ dự phòng.
// Đo bằng chính `measure` thì không có state nào cả, chạy đúng ở mọi chỗ.

#let nb-kv-pt(v) = {
  if type(v) == length { v.pt() }
  else if type(v) == relative { v.length.pt() }
  else { 0.0 }
}
// Hộp bao (x1, y1, x2, y2) tính bằng pt của MỘT lệnh place, gốc = góc khung.
// ⚠ `doan`/`doan-pt` phát `place(line(start:, end:))` KHÔNG có dx/dy (toạ độ
// nằm trong chính đối tượng line) — đo bằng `measure` sẽ ra hộp tính từ GÓC
// KHUNG nên phình rất to. Vì vậy line/polygon phải đọc THẲNG toạ độ đỉnh.
#let nb-kv-hop(it) = {
  let dx = nb-kv-pt(it.dx)
  let dy = nb-kv-pt(it.dy)
  let b = it.body
  let f = b.func()
  let ds = if f == line {
    (b.at("start", default: (0pt, 0pt)), b.at("end", default: (0pt, 0pt)))
  } else if f == polygon {
    b.at("vertices", default: ((0pt, 0pt),))
  } else { none }
  if ds != none {
    let xs = ds.map(q => nb-kv-pt(q.at(0)))
    let ys = ds.map(q => nb-kv-pt(q.at(1)))
    (dx + calc.min(..xs), dy + calc.min(..ys), dx + calc.max(..xs), dy + calc.max(..ys))
  } else {
    let m = measure(b)
    (dx, dy, dx + m.width.pt(), dy + m.height.pt())
  }
}
// Dịch chuyển để mọi bề rộng đều DƯƠNG (block không nhận bề rộng âm). Cũng là
// mức chặn để nội dung lạc (chữ rơi ngoài mọi `place`) không bao giờ thắng max.
#let nb-kv-bu = 4000.0
// MỘT phép đo: thay mỗi `place` bằng một BLOCK có bề rộng = đại lượng cần lấy
// max (cộng `nb-kv-bu`). Các block xếp CHỒNG nhau nên bề rộng của cả cụm chính
// là MAX cần tìm. Dùng `measure` nên KHÔNG đụng tới state ⇒ chạy đúng cả khi
// hình nằm trong `measure` của lib (tự ngắt màn beamer, `cot: auto`).
#let nb-kv-max(ve, co-chu, c, chon) = {
  let ghi = it => context {
    let hp = nb-kv-hop(it)
    block(width: (chon(hp) + nb-kv-bu) * 1pt, height: 0pt, above: 0pt, below: 0pt)
  }
  let d = measure({
    set text(size: co-chu)
    show place: ghi
    nb-mo-ctx(c, ve(c))
  })
  d.width.pt() - nb-kv-bu
}
// Khung dò ở tỉ lệ s (pt cho MỘT đơn vị toán). Cửa sổ phải NHẤT QUÁN với s
// (xmax = w/s) vì có hàm vẽ đọc ctx.xmin/xmax.
#let nb-kv-ctx(w, s) = {
  let r = w / s
  (w: w, h: w, xmin: 0, xmax: r, ymin: -r, ymax: 0, sx: s, sy: s)
}
// Bề rộng hình (toạ độ toán) ở tỉ lệ s — 2 phép đo.
#let nb-kv-rong(ve, w, co-chu, s) = {
  let c = nb-kv-ctx(w, s)
  let k = s.pt()
  let x2 = nb-kv-max(ve, co-chu, c, t => t.at(2))
  if x2 < -nb-kv-bu / 2 { return none }        // không vẽ gì cả
  let x1 = nb-kv-max(ve, co-chu, c, t => -t.at(0))
  (x1: -x1 / k, x2: x2 / k)
}
// Các cực trị ở tỉ lệ s — CHỈ đo những cạnh còn `auto` (tối đa 4 phép đo).
#let nb-kv-do(ve, w, co-chu, s, cua) = {
  let c = nb-kv-ctx(w, s)
  let k = s.pt()
  let can(t) = cua.at(t) == auto
  let x2 = if can("xmax") { nb-kv-max(ve, co-chu, c, t => t.at(2)) } else { 0.0 }
  let x1 = if can("xmin") { nb-kv-max(ve, co-chu, c, t => -t.at(0)) } else { 0.0 }
  let y2 = if can("ymin") { nb-kv-max(ve, co-chu, c, t => t.at(3)) } else { 0.0 }
  let y1 = if can("ymax") { nb-kv-max(ve, co-chu, c, t => -t.at(1)) } else { 0.0 }
  // hình rỗng: cạnh nào CÓ đo cũng trả về đúng -nb-kv-bu (không block nào sinh ra)
  for (v, d) in (x2, x1, y2, y1).zip((can("xmax"), can("xmin"), can("ymin"), can("ymax"))) {
    if d and v < -nb-kv-bu / 2 { return none }
  }
  (x1: -x1 / k, x2: x2 / k, y1: -y2 / k, y2: y1 / k)
}
// Hình có vật của `vat-the` không? (vật là một `box` mang nhãn <bg-vat>)
#let nb-kv-co-vat(ve, w, co-chu) = measure({
  set text(size: co-chu)
  show place: it => if it.body.at("label", default: none) == <bg-vat> {
    block(width: 1pt, height: 0pt, above: 0pt, below: 0pt)
  }
  let c = nb-kv-ctx(w, w / 10)
  nb-mo-ctx(c, ve(c))
}).width > 0pt
// Chốt cửa sổ. Bề rộng chữ / đầu mũi tên đo bằng pt nên KHÔNG co giãn theo
// hình: dò ở tỉ lệ nào thì nhãn "to" theo tỉ lệ đó. Vì thế: dò THÔ ở HAI cửa
// sổ rất khác nhau để tách `bề rộng(s) = G + C/s` (G = phần toạ độ toán, C =
// phần pt), giải ra tỉ lệ cuối, rồi ĐO LẠI đủ bốn cạnh ngay tại tỉ lệ đó.
// Tổng 8 phép đo (2 + 2 + 4) — chỉ còn 4 nếu đã khai sẵn xmin và xmax, và 0
// nếu khai đủ bốn cạnh (khi đó `hinh` không gọi tới đây).
// ⚠ ĐÃ THỬ VÀ BỎ: dùng chính mô hình A + B/s để TÍNH LUÔN cửa sổ (không đo
// lại). Cực trị là MAX của nhiều đường thẳng theo 1/s, vật giữ kỉ lục đổi
// giữa hai tỉ lệ nên đường thẳng khớp qua hai điểm SAI: bề rộng chỉ lệch 0.5%
// nhưng chiều cao HỤT 5.5% (0.84 thay vì 1.18) ⇒ CẮT MẤT nhãn phía trên. Nay
// mô hình chỉ dùng để CHỌN TỈ LỆ, còn cửa sổ thì lấy từ phép đo cuối ⇒ luôn
// chứa trọn nét vẽ dù mô hình có lệch.
#let nb-kv-chot(ve, w, co-chu, h, le, cua) = {
  // Khai sẵn cả xmin lẫn xmax ⇒ BIẾT LUÔN tỉ lệ cuối, bỏ hẳn phần dò thô.
  let san = cua.xmin != auto and cua.xmax != auto
  let nho = false      // phần toạ độ toán không lộ ra ở hai phép dò thô
  let s = if san {
    w / calc.max(cua.xmax - cua.xmin, 0.000001)
  } else {
    let ea = nb-kv-rong(ve, w, co-chu, w / 10)     // cửa sổ rộng 10 đơn vị
    if ea == none { return none }
    let eb = nb-kv-rong(ve, w, co-chu, w / 40)     // cửa sổ rộng 40 đơn vị
    if eb == none { return none }
    let ua = 10 / w.pt()
    let ub = 40 / w.pt()
    let pt-c = ((eb.x2 - eb.x1) - (ea.x2 - ea.x1)) / (ub - ua)
    let G = (ea.x2 - ea.x1) - pt-c * ua
    // ⚠ NÉT VẼ PHỦ KÍN KHUNG (truc/luoi/he-truc/gach-vung): phạm vi của chúng
    // LÀ chính cửa sổ nên C ≈ w và G ≈ 0 — phương trình vô nghiệm dương, dò
    // tỉ lệ nào cũng tự thoả. Trả `none` để dùng cửa sổ MẶC ĐỊNH (-5..5/-4..4)
    // cho dễ đoán; loại hình này vốn phải khai cửa sổ. Dấu hiệu nhận ra rất
    // rõ: nới cửa sổ dò từ 10 lên 40 thì bề rộng đo được cũng nhảy 10 → 40.
    // ⚠ ĐỪNG thay bằng phép thử "nét vẽ chiếm > 90% cửa sổ dò" — hình ĐÃ khít
    // thì bao giờ cũng chiếm ~94% (chỉ chừa lề), sẽ bắt nhầm sạch (đã vấp).
    if pt-c * (1 + 2 * le) >= 0.9 * w.pt() { return none }
    if G <= 0 {
      if not nb-kv-co-vat(ve, w, co-chu) { return none }
      nho = true
      w / calc.max((ea.x2 - ea.x1) * (1 + 2 * le), 0.000001)
    } else { w / (G / (1 - pt-c * (1 + 2 * le) / w.pt()) * (1 + 2 * le)) }
  }
  // Vòng CUỐI: đo NGAY TẠI tỉ lệ sắp dùng (cạnh nào cô khai rồi thì bỏ qua).
  let e = nb-kv-do(ve, w, co-chu, s, cua)
  if e == none { return none }
  // Vật to cỡ cm (`vat-the(…, rong: 2cm)`) át phần toạ độ toán ở CẢ HAI phép dò
  // thô, tỉ lệ suy ra lớn hơn tỉ lệ thật nên khung hụt, cắt mất vật. Lệch quá
  // 5% thì đo lại ở đúng tỉ lệ của khung vừa tìm. CHỈ làm với hình có `vat-the`:
  // hình cũ có nhãn dài cũng lệch như thế, sửa là xáo bố cục tài liệu đã soạn.
  if not san {
    let ke(e) = {
      let a = if cua.xmin == auto { e.x1 } else { cua.xmin }
      let b = if cua.xmax == auto { e.x2 } else { cua.xmax }
      w / calc.max(b - a + le * calc.max(b - a, e.y2 - e.y1) * 2, 0.000001)
    }
    let lan = 0
    let s2 = ke(e)
    if nho or (s2 / s < 0.95 and nb-kv-co-vat(ve, w, co-chu)) {
      while lan < 6 and calc.abs(s2 / s - 1) > 0.02 {
        s = s2
        e = nb-kv-do(ve, w, co-chu, s, cua)
        if e == none { return none }
        s2 = ke(e)
        lan += 1
      }
      // chỉ có chữ/vật cỡ cm, không có toạ độ nào để định tỉ lệ
      if nho and calc.abs(s2 / s - 1) > 0.02 {
        // khung mặc định -5..5/-4..4 là đủ, trừ khi vật cao hơn khung ấy
        e = nb-kv-do(ve, w, co-chu, w / 10, cua)
        if e == none or (e.y1 >= -4 and e.y2 <= 4) { return none }
        let d = calc.max(e.y2 - e.y1, 10) * le
        return (xmin: -5, xmax: 5, ymin: e.y1 - d, ymax: e.y2 + d) + cua.pairs().filter(q => q.at(1) != auto).to-dict()
      }
    }
  }
  let d = calc.max(e.x2 - e.x1, e.y2 - e.y1, 0.000001) * le
  let kq = (
    xmin: if cua.xmin == auto { e.x1 - d } else { cua.xmin },
    xmax: if cua.xmax == auto { e.x2 + d } else { cua.xmax },
    ymin: if cua.ymin == auto { e.y1 - d } else { cua.ymin },
    ymax: if cua.ymax == auto { e.y2 + d } else { cua.ymax },
  )
  if kq.xmax - kq.xmin < 0.000001 or kq.ymax - kq.ymin < 0.000001 { return none }
  kq
}

/// Khung vẽ: đặt cửa sổ toạ độ toán rồi vẽ bên trong. Mọi lệnh vẽ đặt trong
/// thân hàm này là tự có `ctx`, không phải gõ.
/// BỎ TRỐNG xmin/xmax/ymin/ymax (hoặc để `auto`) thì gói TỰ ĐO phạm vi hình —
/// kể cả bề rộng chữ của nhãn — rồi chọn cửa sổ vừa khít. Khai cạnh nào thì
/// cạnh đó giữ nguyên theo ý người soạn.
/// Với đồ thị vẽ bằng `ve-ham`, đặt `toa-do-chu-nhat: true` để chiều cao tự
/// chặn trong `0.55w..0.82w`; mặc định false để hình học không bị méo.
/// -> content
#let nb-hinh-goc(
  w: 8cm,
  h: auto,
  xmin: auto, xmax: auto,
  ymin: auto, ymax: auto,
  // Giữ đúng 10pt khi thân A4 là 11pt, nhưng tự phóng theo chữ beamer.
  // Mọi đồ thị/hình học dựng trên `hinh` đều thừa hưởng mặc định này.
  co-chu: 10em / 11,
  khung: false,   // vẽ viền khung (để căn chỉnh khi soạn)
  cat: false,     // cắt phần tràn ra ngoài khung
  toa-do-chu-nhat: false, // true: chặn h/w trong [0.55, 0.82] cho đồ thị
  le: 0.03,       // lề chừa quanh hình khi TỰ DÒ (tỉ lệ cạnh lớn của hình)
  ve,
) = {
  // Khai đủ 4 cạnh -> đi thẳng đường CŨ, không dò, không tốn gì.
  if xmin != auto and xmax != auto and ymin != auto and ymax != auto {
    let ti-le = (ymax - ymin) / (xmax - xmin)
    let hh = if h != auto { h } else if toa-do-chu-nhat {
      w * calc.min(0.82, calc.max(0.55, ti-le))
    } else { w * ti-le }
    return nb-hinh-lam(w, hh, xmin, xmax, ymin, ymax, co-chu, khung, cat, ve)
  }
  let cua = (xmin: xmin, xmax: xmax, ymin: ymin, ymax: ymax)
  context {
    let c = nb-kv-chot(ve, w, co-chu, h, le, cua)
    // Dò không ra gì (hình rỗng) thì dùng cửa sổ mặc định cũ.
    let c = if c == none {
      (xmin: -5, xmax: 5, ymin: -4, ymax: 4) + cua.pairs().filter(q => q.at(1) != auto).to-dict()
    } else { c }
    let ti-le = (c.ymax - c.ymin) / (c.xmax - c.xmin)
    let hh = if h != auto { h } else if toa-do-chu-nhat {
      w * calc.min(0.82, calc.max(0.55, ti-le))
    } else { w * ti-le }
    nb-hinh-lam(w, hh, c.xmin, c.xmax, c.ymin, c.ymax, co-chu, khung, cat, ve)
  }
}

// ----- TỈ LỆ HÌNH TOÀN FILE (0.4.2) -----
// `#kieu-cau-hoi(ti-le-hinh: 0.8)` co (hoặc 1.2 giãn) MỌI `#hinh` — kể cả
// đồ thị, hình phẳng/không gian, biểu đồ dựng sẵn đều đi qua `hinh`. Nhân
// vào `w` (và `h` khi khai), cỡ chữ nhãn GIỮ NGUYÊN (như tự đổi `w:`).
// Đặt ở ve.typ (không phụ thuộc gì) để cau-hoi.typ import được, không vòng.
#let nb-ti-le-hinh = state("bg-ti-le-hinh", 1.0)
#let nb-he-so-hinh(t) = {
  if t == none or t == auto { 1.0 }
  else if type(t) == ratio { t / 100% }
  else { float(t) }
}
/// Khung vẽ: đặt cửa sổ toạ độ toán rồi vẽ bên trong. Mọi lệnh vẽ đặt trong
/// thân hàm này là tự có `ctx`, không phải gõ.
/// BỎ TRỐNG xmin/xmax/ymin/ymax thì gói TỰ ĐO phạm vi hình rồi chọn cửa sổ
/// vừa khít. `w`/`h` được nhân với `ti-le-hinh` của `kieu-cau-hoi`.
/// -> content
#let hinh(
  w: 8cm,
  h: auto,
  xmin: auto, xmax: auto,
  ymin: auto, ymax: auto,
  co-chu: 10em / 11,
  khung: false,
  cat: false,
  toa-do-chu-nhat: false,
  le: 0.03,
  ve,
) = {
  // Khung khai đủ 4 cạnh trả `box`, khung tự dò trả `context` (như bản cũ) —
  // giữ đúng LOẠI phần tử để bố cục bản in không lệch một điểm ảnh nào.
  let lam() = {
    let t = nb-he-so-hinh(nb-ti-le-hinh.get())
    let (w2, h2) = if calc.abs(t - 1) < 0.000001 { (w, h) }
      else { (w * t, if h == auto { auto } else { h * t }) }
    nb-hinh-goc(w: w2, h: h2, xmin: xmin, xmax: xmax, ymin: ymin, ymax: ymax,
      co-chu: co-chu, khung: khung, cat: cat, toa-do-chu-nhat: toa-do-chu-nhat,
      le: le, ve)
  }
  if xmin != auto and xmax != auto and ymin != auto and ymax != auto {
    box(context lam())
  } else { context lam() }
}

// (`_voi-ctx` nay nằm ngay TRƯỚC `nb-hinh-lam` — truyền ctx bằng marker +
//  show-rule, xem ghi chú ở đó. Chỗ này trước kia là bản đọc state `nb-ctx-ht`.)

// ---------- Đổi toạ độ ----------
// Toạ độ toán (x, y) -> toạ độ trang (length, length), gốc trên-trái.
#let toa(ctx, pt-p) = {
  let pt-q = if "bien-doi" in ctx and ctx.bien-doi != none { (ctx.bien-doi)(pt-p) } else { pt-p }
  ((pt-q.at(0) - ctx.xmin) * ctx.sx, (ctx.ymax - pt-q.at(1)) * ctx.sy)
}
// Như trên nhưng trả về số float tính bằng pt (để tính toán).
#let toa-pt(ctx, pt-p) = {
  let q = toa(ctx, pt-p)
  (q.at(0).pt(), q.at(1).pt())
}

// ---------- Phép biến hình (toạ độ toán) ----------
// Quay điểm P quanh tâm `tam` góc `goc` (dương = ngược chiều kim đồng hồ).
#let quay-diem(pt-p, tam, goc) = {
  let dx = pt-p.at(0) - tam.at(0)
  let dy = pt-p.at(1) - tam.at(1)
  let c = calc.cos(goc)
  let s = calc.sin(goc)
  (tam.at(0) + dx * c - dy * s, tam.at(1) + dx * s + dy * c)
}
// Tịnh tiến điểm P theo vectơ v.
#let tinh-tien-diem(pt-p, v) = (pt-p.at(0) + v.at(0), pt-p.at(1) + v.at(1))
// Toạ độ CỰC kiểu TikZ: điểm cách `tam` một khoảng `bk`, quay góc `goc`
// (số trần = ĐỘ, nhận cả kiểu angle 30deg/0.5rad; dương = ngược kim đồng hồ).
//   toa-cuc((0,0), 2, 30)  ~  TikZ (30:2)
/// Toạ độ cực kiểu TikZ: điểm cách `tam` một khoảng `bk`, theo `goc`
/// (số trần = độ, dương = ngược kim đồng hồ). TikZ `(30:2)` <=> `toa-cuc((0,0), 2, 30)`.
/// TRẢ VỀ điểm, không vẽ gì.
#let toa-cuc(tam, bk, goc) = {
  let g = if type(goc) == angle { goc } else { goc * 1deg }
  (tam.at(0) + bk * calc.cos(g), tam.at(1) + bk * calc.sin(g))
}
// Dựng điểm M sao cho tia AM = tia AB QUAY quanh A một góc lượng giác `goc`
// (số trần = ĐỘ, dương = ngược kim đồng hồ) và AM = `r`. Nói cách khác, góc
// định hướng (AB, AM) = `goc`. Dùng dựng đỉnh tam giác biết một cạnh + một góc.
//   let M = dung-diem(A, B, 60, 3)     // góc BAM = 60°, AM = 3
/// TRẢ VỀ điểm M: tia AM là tia AB quay quanh A góc lượng giác `goc`
/// (số trần = độ, dương ngược kim đồng hồ), độ dài AM = `r`. Không vẽ gì.
#let dung-diem(pt-a, pt-b, goc, r) = {
  let g = if type(goc) == angle { goc } else { goc * 1deg }
  let base = calc.atan2(pt-b.at(0) - pt-a.at(0), pt-b.at(1) - pt-a.at(1))
  toa-cuc(pt-a, r, base + g)
}
// Ghép thêm một phép biến hình f vào ctx (nội bộ; phép cũ làm trước, f làm sau).
#let nb-ghep-bien-doi(ctx, f) = {
  let cu = ctx.at("bien-doi", default: none)
  ctx + (bien-doi: if cu == none { f } else { pt-p => f((cu)(pt-p)) })
}
/// Biến hình affine tổng quát quanh `tam`, với ma trận `((a,c),(b,d))` và
/// vectơ `dich`. Phép biến hình đã có trong ctx chạy trước, affine mới chạy sau.
#let ctx-affine(
  ctx,
  a: 1, b: 0, c: 0, d: 1,
  dich: (0, 0), tam: (0, 0),
) = nb-ghep-bien-doi(ctx, pt-p => {
  let x = pt-p.at(0) - tam.at(0)
  let y = pt-p.at(1) - tam.at(1)
  (
    tam.at(0) + a * x + c * y + dich.at(0),
    tam.at(1) + b * x + d * y + dich.at(1),
  )
})

/// Co giãn quanh `tam`; `ky: auto` dùng cùng hệ số với `kx`. Hệ số âm tạo đối xứng.
#let ctx-ti-le(ctx, kx, ky: auto, tam: (0, 0)) = ctx-affine(
  ctx, a: kx, d: if ky == auto { kx } else { ky }, tam: tam,
)

/// Làm nghiêng: `x' = x + theo-x*y`; `y' = theo-y*x + y`.
#let ctx-nghieng(ctx, theo-x: 0, theo-y: 0, tam: (0, 0)) = ctx-affine(
  ctx, a: 1, b: theo-y, c: theo-x, d: 1, tam: tam,
)

/// Đối xứng qua `Ox`/`Oy`/tâm `O` (có thể dời bằng `tam`) hoặc qua đường
/// thẳng AB khi truyền `truc: (A, B)`.
#let ctx-doi-xung(ctx, truc: "Ox", tam: (0, 0)) = {
  if type(truc) == array {
    assert(truc.len() == 2, message: "ctx-doi-xung: đường đối xứng cần hai điểm (A, B)")
    let pt-a = truc.at(0)
    let pt-b = truc.at(1)
    let vx = pt-b.at(0) - pt-a.at(0)
    let vy = pt-b.at(1) - pt-a.at(1)
    let q = vx * vx + vy * vy
    assert(q > 0.0000001, message: "ctx-doi-xung: A và B phải phân biệt")
    return nb-ghep-bien-doi(ctx, pt-p => {
      let t = ((pt-p.at(0) - pt-a.at(0)) * vx + (pt-p.at(1) - pt-a.at(1)) * vy) / q
      let H = (pt-a.at(0) + t * vx, pt-a.at(1) + t * vy)
      (2 * H.at(0) - pt-p.at(0), 2 * H.at(1) - pt-p.at(1))
    })
  }
  if truc == "Ox" or truc == "ox" {
    ctx-ti-le(ctx, 1, ky: -1, tam: tam)
  } else if truc == "Oy" or truc == "oy" {
    ctx-ti-le(ctx, -1, ky: 1, tam: tam)
  } else if truc == "O" or truc == "o" or truc == "tam" {
    ctx-ti-le(ctx, -1, ky: -1, tam: tam)
  } else {
    panic("ctx-doi-xung: truc cần là \"Ox\", \"Oy\", \"O\" hoặc (A, B)")
  }
}

// Bản sao ctx bị QUAY: mọi hàm vẽ dùng ctx này đều quay quanh `tam` góc `goc`.
//   let cq = ctx-quay(ctx, 30deg, tam: (1, 1)); tam-giac(cq, A, B, C)
// Bản sao ctx bị TỊNH TIẾN theo vectơ v; ghép nối tiếp được nhiều phép:
//   ctx-tinh-tien(ctx-quay(ctx, 30deg, tam: G), (2, 0))  — quay trước, tịnh tiến sau
// Đường tròn/elip được lấy mẫu khi ctx có biến hình nên chịu đúng cả affine;
// riêng gach-vung mô tả miền theo toạ độ GỐC của khung (không qua bien-doi).
#let ctx-quay(ctx, goc, tam: (0, 0)) = nb-ghep-bien-doi(ctx, pt-p => quay-diem(pt-p, tam, goc))
#let ctx-tinh-tien(ctx, v) = nb-ghep-bien-doi(ctx, pt-p => tinh-tien-diem(pt-p, v))

// Kiểu nét
#let net(mau, day, dut) = (
  paint: mau,
  thickness: day,
  dash: if dut { "dashed" } else { none },
)

// ---------- Nguyên thuỷ cấp thấp (toạ độ pt, dùng nội bộ) ----------
#let doan-pt(p, q, mau: black, day: 1pt, dut: false) = place(
  line(
    start: (p.at(0) * 1pt, p.at(1) * 1pt),
    end: (q.at(0) * 1pt, q.at(1) * 1pt),
    stroke: net(mau, day, dut),
  )
)

// Đa giác tô màu từ toạ độ pt (tự chuẩn hoá về gốc bao).
#let da-giac-pt(pts, to: black, vien: none) = {
  let xs = pts.map(p => p.at(0))
  let ys = pts.map(p => p.at(1))
  let x0 = calc.min(..xs)
  let y0 = calc.min(..ys)
  place(
    dx: x0 * 1pt, dy: y0 * 1pt,
    polygon(
      fill: to, stroke: vien,
      ..pts.map(p => ((p.at(0) - x0) * 1pt, (p.at(1) - y0) * 1pt)),
    ),
  )
}

// Đầu mũi tên tại b, hướng a->b (toạ độ pt, dùng nội bộ).
#let nb-dau-pt(a, b, mau: black, kich: 7pt) = {
  let dx = b.at(0) - a.at(0)
  let dy = b.at(1) - a.at(1)
  let l = calc.sqrt(dx * dx + dy * dy)
  if l < 0.001 { return }
  let k = kich.pt()
  let ux = dx / l
  let uy = dy / l
  let px = -uy
  let py = ux
  da-giac-pt(
    (
      b,
      (b.at(0) - k * ux + 0.38 * k * px, b.at(1) - k * uy + 0.38 * k * py),
      (b.at(0) - 0.72 * k * ux, b.at(1) - 0.72 * k * uy),
      (b.at(0) - k * ux - 0.38 * k * px, b.at(1) - k * uy - 0.38 * k * py),
    ),
    to: mau,
  )
}

// Đầu mũi tên tại B, hướng A->B.
#let dau-mui-ten(ctx, pt-a, pt-b, mau: black, kich: 7pt) = nb-dau-pt(
  toa-pt(ctx, pt-a), toa-pt(ctx, pt-b), mau: mau, kich: kich,
)

// ---------- Nguyên thuỷ chính ----------
// (định nghĩa `doan` nằm NGAY SAU `nhan` vì có tuỳ chọn nhãn giữa đoạn)

// Hướng VUÔNG GÓC với đoạn AB trên TRANG (vectơ đơn vị dùng cho `nhan`):
// ưu tiên phía trên đoạn; đoạn thẳng đứng thì ra phía trái.
#let nb-phap-tuyen(ctx, pt-a, pt-b) = {
  let a = toa-pt(ctx, pt-a)
  let b = toa-pt(ctx, pt-b)
  let (dx, dy) = (b.at(0) - a.at(0), b.at(1) - a.at(1))
  let l = calc.sqrt(dx * dx + dy * dy)
  if l < 0.0001 { return (0, -1) }
  let n = (-dy / l, dx / l)
  if n.at(1) > 0.000001 { n = (-n.at(0), -n.at(1)) }              // xoay lên trên
  if calc.abs(n.at(1)) <= 0.000001 and n.at(0) > 0 { n = (-1, 0) } // đoạn dọc -> trái
  n
}

// Góc xoay (kiểu angle) để chữ NẰM DỌC THEO đoạn/đường A -> B (toạ độ toán),
// có tính cả tỉ lệ 2 trục sx, sy. Dùng cho nhãn tiệm cận xiên, nhãn dọc theo trục...
//   nhan(ctx, P, $y = x - 1$, quay: goc-truc(ctx, (0, -1), (1, 0)))
//   nhan(ctx, (1, y), $x = 1$, quay: goc-truc(ctx, (1, 0), (1, 1)))  // dọc, đọc từ dưới lên
#let goc-truc(ctx, pt-a, pt-b) = {
  let dx = (pt-b.at(0) - pt-a.at(0)) * ctx.sx.pt()
  let dy = (pt-b.at(1) - pt-a.at(1)) * ctx.sy.pt()
  -calc.atan2(dx, dy)
}

// ---------- Đo nhãn theo BIÊN NÉT CHỮ ----------
// Typst tính HỤT khung của công thức TRONG DÒNG: `measure($1/2$)` chỉ trả về
// chiều cao MỘT DÒNG CHỮ (≈6.8pt ở cỡ 10pt) trong khi phân số vẽ ra cao gấp
// đôi (≈12pt) và tràn cả trên lẫn dưới khung. Nhãn đặt theo khung đó nên bị
// đường vẽ CẮT NGANG (phân số, căn bậc hai, chỉ số trên/dưới…). Đo lại bằng
// top-edge/bottom-edge: "bounds" cho ra đúng biên nét chữ.
// PHẢI gọi trong `context`. Số chữ thường (không tràn) cho kết quả nhỏ hơn
// hoặc bằng khung, nên nơi dùng luôn lấy phần TRÀN = max(0, biên − khung):
// chữ thường bù 0 ⇒ mọi hình cũ giữ nguyên bố cục.
#let co-net(nd) = measure({
  set text(top-edge: "bounds", bottom-edge: "bounds")
  nd
})

// Phần nét chữ tràn ra NGOÀI khung, chia đều hai bên: (dx, dy) tính bằng length.
#let nb-tran-net(nd) = {
  let k = measure(nd)
  let b = co-net(nd)
  (
    calc.max(0pt, b.width - k.width) / 2,
    calc.max(0pt, b.height - k.height) / 2,
  )
}

// Nhãn văn bản đặt cạnh điểm P.
// huong: "above", "below", "left", "right", "above-left", "above-right",
//        "below-left", "below-right", "center"
// (tên tiếng Việt cũ "tren", "duoi", "trai", "phai", ... vẫn dùng được)
// quay: góc xoay chữ (vd 90deg, -45deg, hoặc goc-truc(...)). Mặc định 0deg.
/// Đặt chữ/công thức tại điểm P. `huong` là phía đặt chữ so với P
/// ("above", "below", "left", "right", "above-left"… hoặc tuple (dx, dy)),
/// `cach` là khoảng cách tới P, `quay` để xoay chữ theo đường.
#let nhan(ctx, pt-p, noi-dung, huong: "above", cach: 6pt, mau: black, quay: 0deg) = {
  let p = toa(ctx, pt-p)
  // huong: tên hướng, HOẶC vectơ (dx, dy) trên trang (y hướng XUỐNG) — dùng
  // cho nhãn đặt vuông góc với một đoạn bất kỳ (xem nb-phap-tuyen).
  let hd = if type(huong) == array { huong } else {
    (
      above: (0, -1), below: (0, 1), left: (-1, 0), right: (1, 0),
      above-left: (-0.7, -0.7), above-right: (0.7, -0.7),
      below-left: (-0.7, 0.7), below-right: (0.7, 0.7),
      center: (0, 0),
      // bí danh tiếng Việt (tương thích ngược)
      tren: (0, -1), duoi: (0, 1), trai: (-1, 0), phai: (1, 0),
      tren-trai: (-0.7, -0.7), tren-phai: (0.7, -0.7),
      duoi-trai: (-0.7, 0.7), duoi-phai: (0.7, 0.7),
      giua: (0, 0),
    ).at(huong)
  }
  context {
    let nd = text(fill: mau, noi-dung)
    let nd2 = if quay == 0deg { nd } else { rotate(quay, reflow: true, nd) }
    let s = measure(nd2)
    // bù phần nét chữ tràn ra ngoài khung (phân số, căn…) — xem `co-net`
    let (bx, by) = nb-tran-net(nd2)
    place(
      dx: p.at(0) - s.width / 2 + hd.at(0) * (cach + s.width / 2 + bx),
      dy: p.at(1) - s.height / 2 + hd.at(1) * (cach + s.height / 2 + by),
      nd2,
    )
  }
}

// ---------- NODE + ANCHOR + CONNECTOR ----------
/// Tạo mô tả node tại P; `ve-nut` mới thực sự vẽ. Tên `nut-hinh` tránh đụng
/// `nut` của sơ đồ cây. Kiểu: `bo-tron`, `chu-nhat`, `tron`, `elip`.
#let nut-hinh(
  pt-p, noi-dung,
  kieu: "bo-tron", rong: auto, cao: auto,
  dem-x: 8pt, dem-y: 5pt, bk: 5pt,
  to: white, vien: black, day: 0.8pt, mau-chu: black,
) = (
  bg-nut-hinh: true, P: pt-p, noi-dung: noi-dung, kieu: kieu,
  rong: rong, cao: cao, dem-x: dem-x, dem-y: dem-y, bk: bk,
  to: to, vien: vien, day: day, mau-chu: mau-chu,
)

#let nb-kich-nut(n) = {
  let nd = text(fill: n.mau-chu, n.noi-dung)
  let s = measure(nd)
  let b = co-net(nd)
  let w = if n.rong == auto { calc.max(s.width, b.width) + 2 * n.dem-x } else { n.rong }
  let h = if n.cao == auto { calc.max(s.height, b.height) + 2 * n.dem-y } else { n.cao }
  if n.kieu == "tron" {
    let d = calc.max(w, h)
    (w: d, h: d, nd: nd, sw: s.width, sh: s.height)
  } else { (w: w, h: h, nd: nd, sw: s.width, sh: s.height) }
}

/// Vẽ một mô tả node do `nut-hinh` tạo.
#let ve-nut(ctx, n) = context {
  assert(type(n) == dictionary and n.at("bg-nut-hinh", default: false), message: "ve-nut: cần nut-hinh(...)")
  let s = nb-kich-nut(n)
  let p = toa(ctx, n.P)
  let vien = if n.vien == none { none } else { n.day + n.vien }
  let than = if n.kieu == "tron" or n.kieu == "elip" {
    ellipse(width: s.w, height: s.h, fill: n.to, stroke: vien)
  } else {
    rect(width: s.w, height: s.h, radius: if n.kieu == "chu-nhat" { 0pt } else { n.bk }, fill: n.to, stroke: vien)
  }
  place(dx: p.at(0) - s.w / 2, dy: p.at(1) - s.h / 2, than)
  place(dx: p.at(0) - s.sw / 2, dy: p.at(1) - s.sh / 2, s.nd)
}

// Neo compass của node, tính trên trang để kích thước chữ theo pt vẫn chính xác.
#let nb-neo-nut-pt(p, s, neo) = {
  let v = (
    center: (0, 0), north: (0, -1), south: (0, 1), east: (1, 0), west: (-1, 0),
    north-east: (1, -1), north-west: (-1, -1),
    south-east: (1, 1), south-west: (-1, 1),
    tren: (0, -1), duoi: (0, 1), phai: (1, 0), trai: (-1, 0),
  ).at(neo, default: (0, 0))
  (p.at(0) + v.at(0) * s.w.pt() / 2, p.at(1) + v.at(1) * s.h.pt() / 2)
}

// Giao tia từ tâm node theo vectơ v với biên node.
#let nb-bien-nut-pt(n, s, p, v) = {
  let dx = v.at(0)
  let dy = v.at(1)
  if calc.abs(dx) + calc.abs(dy) < 0.000001 { return p }
  let rx = s.w.pt() / 2
  let ry = s.h.pt() / 2
  let t = if n.kieu == "tron" or n.kieu == "elip" {
    1 / calc.sqrt(calc.pow(dx / rx, 2) + calc.pow(dy / ry, 2))
  } else {
    let t0 = calc.min(
      if calc.abs(dx) < 0.000001 { 1000000.0 } else { rx / calc.abs(dx) },
      if calc.abs(dy) < 0.000001 { 1000000.0 } else { ry / calc.abs(dy) },
    )
    // Chữ nhật bo tròn: nếu tia đi vào góc đã cắt, lấy giao với cung tròn góc.
    if n.kieu != "chu-nhat" and n.bk > 0pt {
      let r = calc.min(n.bk.pt(), rx, ry)
      let x0 = t0 * dx
      let y0 = t0 * dy
      if calc.abs(x0) > rx - r and calc.abs(y0) > ry - r {
        let cx = if dx < 0 { -(rx - r) } else { rx - r }
        let cy = if dy < 0 { -(ry - r) } else { ry - r }
        let a = dx * dx + dy * dy
        let b = dx * cx + dy * cy
        let c = cx * cx + cy * cy - r * r
        let delta = calc.max(0, b * b - a * c)
        (b + calc.sqrt(delta)) / a
      } else { t0 }
    } else { t0 }
  }
  (p.at(0) + t * dx, p.at(1) + t * dy)
}

/// Nối hai node; `auto` làm đoạn tự chạm đúng biên theo đường nối hai tâm.
/// Có thể ép neo bằng `north`/`south`/`east`/`west` và các neo góc.
#let noi-nut(
  ctx, pt-a, pt-b,
  neo-dau: auto, neo-cuoi: auto,
  mau: black, day: 1pt, dut: false,
  mui-ten-dau: none, mui-ten-cuoi: none,
) = context {
  assert(pt-a.at("bg-nut-hinh", default: false) and pt-b.at("bg-nut-hinh", default: false), message: "noi-nut: cần hai nut-hinh(...)")
  let sa = nb-kich-nut(pt-a)
  let sb = nb-kich-nut(pt-b)
  let pa0 = toa-pt(ctx, pt-a.P)
  let pb0 = toa-pt(ctx, pt-b.P)
  let v = (pb0.at(0) - pa0.at(0), pb0.at(1) - pa0.at(1))
  let pa = if neo-dau == auto { nb-bien-nut-pt(pt-a, sa, pa0, v) } else { nb-neo-nut-pt(pa0, sa, neo-dau) }
  let pb = if neo-cuoi == auto { nb-bien-nut-pt(pt-b, sb, pb0, (-v.at(0), -v.at(1))) } else { nb-neo-nut-pt(pb0, sb, neo-cuoi) }
  doan-pt(pa, pb, mau: mau, day: day, dut: dut)
  if mui-ten-dau != none { nb-dau-pt(pb, pa, mau: mau, kich: mui-ten-dau) }
  if mui-ten-cuoi != none { nb-dau-pt(pa, pb, mau: mau, kich: mui-ten-cuoi) }
}

// Lõi vẽ VẠCH ĐÁNH DẤU tại trung điểm AB (dùng chung cho `doan(vach:)` và
// `danh-dau`) — đặt TRƯỚC `doan` vì Typst bắt tên lúc định nghĩa hàm.
#let nb-vach-doan(ctx, pt-a, pt-b, so: 1, dai: 6pt, mau: black, day: 1pt,
              nghieng: 0deg, cheo: false) = {
  let a = toa-pt(ctx, pt-a)
  let b = toa-pt(ctx, pt-b)
  let dx = b.at(0) - a.at(0)
  let dy = b.at(1) - a.at(1)
  let l = calc.sqrt(dx * dx + dy * dy)
  if l == 0 { return }
  let ux = dx / l
  let uy = dy / l
  let m = ((a.at(0) + b.at(0)) / 2, (a.at(1) + b.at(1)) / 2)
  let hd = dai.pt() / 2
  // vẽ MỘT vạch tại tâm c, nghiêng góc g so với pháp tuyến (−uy, ux) của đoạn.
  let mot-vach(c, g) = {
    let cs = calc.cos(g)
    let sn = calc.sin(g)
    // pháp tuyến p = (−uy, ux); tiếp tuyến u = (ux, uy)
    // vạch nghiêng: v = cos(g)·p + sin(g)·u
    let vx = -uy * cs + ux * sn
    let vy = ux * cs + uy * sn
    doan-pt(
      (c.at(0) - hd * vx, c.at(1) - hd * vy),
      (c.at(0) + hd * vx, c.at(1) + hd * vy),
      mau: mau, day: day,
    )
  }
  for i in range(so) {
    let t = (i - (so - 1) / 2) * 3.2
    let c = (m.at(0) + t * ux, m.at(1) + t * uy)
    if cheo {
      let g = if nghieng == 0deg { 30deg } else { nghieng }
      mot-vach(c, g)
      mot-vach(c, -g)
    } else {
      mot-vach(c, nghieng)
    }
  }
}

// Đọc tham số `vach:` của `doan` -> dict tuỳ chọn cho `nb-vach-doan`, hoặc none.
//   số n        : n vạch vuông góc (0 = không vạch)
//   "|" "||"    : vạch vuông góc · "/" "//" "///" : vạch chéo (nghiêng 25°)
//   "x" "xx"    : dấu chéo nhau ✕ · dict (so:, nghieng:, cheo:, dai:, mau:, day:)
#let nb-doc-vach(v) = {
  if v == none or v == false or v == 0 { return none }
  if type(v) == int { return (so: v) }
  if type(v) == dictionary { return v }
  if type(v) == str {
    let t = v.trim()
    if t == "" { return none }
    let n = t.clusters().len()
    if t.clusters().all(c => c == "/") { return (so: n, nghieng: 25deg) }
    if t.clusters().all(c => c in ("x", "X", "×", "✕")) { return (so: n, cheo: true) }
    if t.clusters().all(c => c == "|") { return (so: n) }
  }
  panic("doan(vach: ...): nhận số (1, 2, 3), chuỗi \"|\", \"//\", \"x\"… hoặc dict (so:, nghieng:, cheo:); nhận được " + repr(v))
}

// Đoạn thẳng AB, kèm NHÃN CHÚ THÍCH đặt trên đoạn (tuỳ chọn):
//   ten   : nội dung nhãn (vd $a$, [3 cm]) — none = không ghi
//   tai   : vị trí nhãn theo TỈ LỆ từ A đến B (0 = tại A, 1 = tại B, .5 = giữa)
//   huong : auto = tự đặt VUÔNG GÓC phía trên đoạn (đoạn dọc thì ra trái);
//           hoặc tên hướng ("above", "below", "left", ...), hoặc vectơ (dx, dy)
//   cach  : khoảng cách từ đoạn tới nhãn
//   ten-quay: true = chữ NẰM DỌC theo đoạn (tự xoay, luôn đọc xuôi)
//   mau-ten : màu chữ (auto = theo màu đoạn)
//   Ví dụ: doan(A, B, ten: $2a$)            // giữa đoạn, phía trên
//          doan(A, B, ten: $h$, tai: 0.7, huong: "right", cach: 4pt)
//          doan(A, B, ten: [đường chéo], ten-quay: true)
//   vach  : VẠCH ĐÁNH DẤU đoạn bằng nhau tại trung điểm (thay cho `danh-dau`):
//           1/2/3 (vuông góc) · "/" "//" "///" (chéo) · "x" "xx" (✕) ·
//           dict (so:, nghieng:, cheo:, dai:, mau:, day:). Màu/nét theo đoạn.
//   Ví dụ: doan(A, B, vach: 2)   doan(C, D, vach: "//")   doan(E, F, vach: "x")
/// Đoạn thẳng A–B. Kèm nhãn giữa đoạn bằng `ten:` (đặt chỗ khác bằng `tai:`
/// tỉ lệ 0..1, lệch sang bên bằng `huong:`, xoay theo đoạn bằng `ten-quay: true`).
/// `vach:` đánh dấu đoạn bằng nhau: 1/2/3, "//" (chéo), "x" (✕) hoặc dict.
#let doan(
  ctx, pt-a, pt-b,
  mau: black, day: 1pt, dut: false,
  ten: none, tai: 0.5, huong: auto, cach: 6pt, ten-quay: false, mau-ten: auto,
  vach: 0,
) = {
  place(line(start: toa(ctx, pt-a), end: toa(ctx, pt-b), stroke: net(mau, day, dut)))
  let vd = nb-doc-vach(vach)
  if vd != none {
    // dict người dùng ĐÈ lên mặc định (màu theo đoạn, nét vạch không quá 1pt)
    nb-vach-doan(ctx, pt-a, pt-b, ..((mau: mau, day: calc.min(day, 1pt)) + vd))
  }
  if ten != none {
    let pt-p = (pt-a.at(0) + tai * (pt-b.at(0) - pt-a.at(0)), pt-a.at(1) + tai * (pt-b.at(1) - pt-a.at(1)))
    // chữ dọc theo đoạn: chọn chiều A->B hay B->A để không bị lộn ngược
    let xuoi = toa-pt(ctx, pt-a).at(0) <= toa-pt(ctx, pt-b).at(0)
    nhan(
      ctx, pt-p, ten,
      huong: if huong == auto { nb-phap-tuyen(ctx, pt-a, pt-b) } else { huong },
      cach: cach,
      mau: if mau-ten == auto { mau } else { mau-ten },
      quay: if ten-quay { if xuoi { goc-truc(ctx, pt-a, pt-b) } else { goc-truc(ctx, pt-b, pt-a) } } else { 0deg },
    )
  }
}

// Điểm (chấm tròn) + nhãn tuỳ chọn.
// cach: khoảng cách nhãn tới điểm · mau-ten: màu chữ (auto = màu chấm).
/// Chấm một điểm, kèm tên: `diem(A, ten: $A$, huong: "below-left")`.
/// Nhiều điểm một lệnh thì dùng `cac-diem`.
#let diem(ctx, pt-p, ten: none, huong: "tren", bk: 2pt, mau: black, cach: 6pt, mau-ten: black) = {
  let p = toa(ctx, pt-p)
  place(dx: p.at(0) - bk, dy: p.at(1) - bk, circle(radius: bk, fill: mau, stroke: none))
  if ten != none {
    nhan(ctx, pt-p, ten, huong: huong, cach: cach, mau: if mau-ten == auto { mau } else { mau-ten })
  }
}

// Đặt nhãn cho nhiều điểm, VỊ TRÍ nhãn xác định bằng GÓC LƯỢNG GIÁC (thay cho
// tên hướng "above"/"below"…). Mỗi mục là một tuple:
//   (P, nội-dung, goc)                — bán kính & màu lấy mặc định
//   (P, nội-dung, goc, ban-kinh)      — ban-kinh là ĐỘ DÀI trang (vd 8pt)
//   (P, nội-dung, goc, ban-kinh, mau) — kèm màu riêng
// `goc` là góc lượng giác (số trần = ĐỘ, dương = ngược kim đồng hồ; nhãn đặt
// về phía góc đó so với điểm). Phần tử sau `goc` nhận diện theo kiểu: color ->
// màu, còn lại -> bán kính, nên thứ tự ban-kinh/mau linh hoạt.
//   nhan-goc((A, $A$, 210), (B, $B$, -30, 9pt), (C, $C$, 90, 8pt, red))
/// Đặt nhãn nhiều điểm theo GÓC LƯỢNG GIÁC. Mỗi mục:
/// `(P, nội-dung, goc[, ban-kinh][, mau])` — `goc` số trần = độ, dương ngược
/// kim đồng hồ; `ban-kinh` là độ dài trang (khoảng cách điểm→nhãn).
#let nhan-goc(ctx, ..muc, mau: black, ban-kinh: 6pt) = {
  for m in muc.pos() {
    let pt-p = m.at(0)
    let nd = m.at(1)
    let goc = m.at(2)
    let r = ban-kinh
    let c = mau
    for x in m.slice(3) {
      if type(x) == color { c = x } else { r = x }
    }
    let g = if type(goc) == angle { goc } else { goc * 1deg }
    // hướng trên TRANG (y hướng XUỐNG) theo góc lượng giác (y toán hướng lên)
    let hd = (calc.cos(g), -calc.sin(g))
    nhan(ctx, pt-p, nd, huong: hd, cach: r, mau: c)
  }
}

// Mũi tên A -> B.
#let mui-ten(ctx, pt-a, pt-b, mau: black, day: 1pt, kich: 7pt, dut: false) = {
  doan(ctx, pt-a, pt-b, mau: mau, day: day, dut: dut)
  dau-mui-ten(ctx, pt-a, pt-b, mau: mau, kich: kich)
}

// Vectơ A -> B kèm tên đặt ở trung điểm.
// dut: true = thân nét đứt (vectơ nằm trên cạnh khuất, kiểu hình SGK);
// đầu mũi tên luôn nét liền.
#let vecto(ctx, pt-a, pt-b, ten: none, huong: "tren", mau: black, day: 1.1pt, dut: false) = {
  mui-ten(ctx, pt-a, pt-b, mau: mau, day: day, dut: dut)
  if ten != none {
    nhan(ctx, ((pt-a.at(0) + pt-b.at(0)) / 2, (pt-a.at(1) + pt-b.at(1)) / 2), ten, huong: huong, mau: mau)
  }
}

// ---------- Mũi tên HAI ĐẦU (đường ghi số đo) ----------
// Mũi tên có đầu ở CẢ HAI phía, kiểu đường ghi kích thước trong bản vẽ:
// thường dùng để chú thích số đo đặt Ở GIỮA đoạn mũi tên.
//   ten      : nội dung chú thích (vd $2a$, [5 cm]) — none = chỉ vẽ mũi tên
//   trong    : chữ nằm CHÍNH GIỮA thân, thân bị cắt chừa chỗ (|<-- 5 cm -->|)
//              auto = tự bật khi có `ten` và đoạn đủ dài để chứa chữ,
//              không đủ dài thì tự đặt chữ ra ngoài (phía trên đoạn)
//   huong    : chỗ đặt chữ khi KHÔNG nằm giữa thân
//              (auto = vuông góc phía trên đoạn, như `doan`)
//   ten-quay : true = chữ NẰM DỌC theo mũi tên (luôn đọc xuôi)
//   vach     : true = kẻ vạch chặn vuông góc ở hai đầu (kiểu ghi kích thước)
//   le       : lùi hai đầu mũi tên vào trong, để hở khỏi vật đang đo
//   nen      : màu nền lót sau chữ khi chữ nằm giữa thân (none = không lót)
// Ví dụ:
//   mui-ten-2-dau(A, B, ten: [5 cm])                    // chữ giữa thân
//   mui-ten-2-dau(A, B, ten: $2a$, trong: false)        // chữ trên đoạn
//   mui-ten-2-dau((0, -0.4), (4, -0.4), ten: $h$, vach: true)
/// Mũi tên HAI ĐẦU giữa A và B, kiểu đường ghi kích thước. `ten:` là số đo
/// đặt GIỮA thân (`trong: false` để đưa chữ ra ngoài), `vach: true` kẻ vạch
/// chặn hai đầu, `le:` lùi hai đầu vào trong cho hở khỏi vật đang đo.
#let mui-ten-2-dau(
  ctx, pt-a, pt-b,
  mau: black, day: 1pt, kich: 7pt, dut: false,
  ten: none, huong: auto, cach: 5pt, ten-quay: false, mau-ten: auto,
  trong: auto, dem: 3pt, nen: white,
  vach: false, dai-vach: 9pt,
  le: 0pt,
) = context {
  let a0 = toa-pt(ctx, pt-a)
  let b0 = toa-pt(ctx, pt-b)
  let (dx, dy) = (b0.at(0) - a0.at(0), b0.at(1) - a0.at(1))
  let l0 = calc.sqrt(dx * dx + dy * dy)
  if l0 < 0.001 { return }
  let (ux, uy) = (dx / l0, dy / l0)
  let lp = calc.min(le.pt(), l0 / 2 - 0.5)
  let a = (a0.at(0) + lp * ux, a0.at(1) + lp * uy)
  let b = (b0.at(0) - lp * ux, b0.at(1) - lp * uy)
  let l = l0 - 2 * lp
  let mc = ((a.at(0) + b.at(0)) / 2, (a.at(1) + b.at(1)) / 2)
  let mt = ((pt-a.at(0) + pt-b.at(0)) / 2, (pt-a.at(1) + pt-b.at(1)) / 2)
  let mau-t = if mau-ten == auto { mau } else { mau-ten }

  // Kích thước chữ (đo cả biên nét để phân số/căn không bị thân mũi tên cắt).
  let nd = if ten == none { none } else {
    let n = text(fill: mau-t, ten)
    let q = if ten-quay {
      let g = if a.at(0) <= b.at(0) { goc-truc(ctx, pt-a, pt-b) } else { goc-truc(ctx, pt-b, pt-a) }
      rotate(g, reflow: true, n)
    } else { n }
    q
  }
  let (kw, kh, bw, bh) = if nd == none { (0pt, 0pt, 0pt, 0pt) } else {
    let k = measure(nd)
    let bn = co-net(nd)
    (k.width, k.height, calc.max(k.width, bn.width), calc.max(k.height, bn.height))
  }
  // Bề ngang chỗ chữ chiếm DỌC THEO thân mũi tên + hai đầu mũi tên phải đủ chỗ.
  let ho = bw.pt() * calc.abs(ux) + bh.pt() * calc.abs(uy) + 2 * dem.pt()
  let o-giua = (
    ten != none
      and (if trong == auto { l > ho + 3.2 * kich.pt() } else { trong })
  )

  // Thân: cắt đôi chừa chỗ cho chữ nếu chữ nằm giữa
  if o-giua {
    let h2 = calc.min(ho / 2, l / 2 - 0.2)
    doan-pt(a, (mc.at(0) - h2 * ux, mc.at(1) - h2 * uy), mau: mau, day: day, dut: dut)
    doan-pt((mc.at(0) + h2 * ux, mc.at(1) + h2 * uy), b, mau: mau, day: day, dut: dut)
  } else {
    doan-pt(a, b, mau: mau, day: day, dut: dut)
  }
  nb-dau-pt(b, a, mau: mau, kich: kich)
  nb-dau-pt(a, b, mau: mau, kich: kich)

  // Vạch chặn hai đầu (kiểu đường ghi kích thước)
  if vach {
    let hv = dai-vach.pt() / 2
    let (px, py) = (-uy, ux)
    for q in (a0, b0) {
      doan-pt(
        (q.at(0) - hv * px, q.at(1) - hv * py),
        (q.at(0) + hv * px, q.at(1) + hv * py),
        mau: mau, day: day,
      )
    }
  }

  // Chú thích
  if ten != none {
    if o-giua {
      if nen != none {
        place(
          dx: (mc.at(0) - bw.pt() / 2 - dem.pt() / 2) * 1pt,
          dy: (mc.at(1) - bh.pt() / 2) * 1pt,
          rect(width: bw + dem, height: bh, fill: nen, stroke: none),
        )
      }
      place(dx: (mc.at(0) - kw.pt() / 2) * 1pt, dy: (mc.at(1) - kh.pt() / 2) * 1pt, nd)
    } else {
      nhan(
        ctx, mt, ten,
        huong: if huong == auto { nb-phap-tuyen(ctx, pt-a, pt-b) } else { huong },
        cach: cach, mau: mau-t,
        quay: if ten-quay {
          if a.at(0) <= b.at(0) { goc-truc(ctx, pt-a, pt-b) } else { goc-truc(ctx, pt-b, pt-a) }
        } else { 0deg },
      )
    }
  }
}

// Đường gấp khúc qua dãy điểm. dut: nét đứt (vẽ cách đoạn -> đều trên đường cong).
#let duong-cong(ctx, cac-diem, mau: black, day: 1pt, dut: false, dong: false) = {
  let pts = cac-diem
  if dong and pts.len() > 1 { pts = pts + (pts.at(0),) }
  for i in range(pts.len() - 1) {
    if not dut or calc.rem(i, 2) == 0 {
      doan(ctx, pts.at(i), pts.at(i + 1), mau: mau, day: day)
    }
  }
}

// Đường gấp khúc nối lần lượt A - B - C - ... KHÁC duong-cong ở chỗ:
// dut: true là nét đứt THẬT trên TỪNG đoạn (hợp polyline ít đoạn;
// duong-cong đứt kiểu "bỏ đoạn xen kẽ" chỉ hợp đường nhiều mẫu).
// dong: true nối điểm cuối về điểm đầu.
#let duong-gap-khuc(ctx, cac-diem, mau: black, day: 1pt, dut: false, dong: false) = {
  let pts = cac-diem
  if dong and pts.len() > 1 { pts = pts + (pts.at(0),) }
  for i in range(pts.len() - 1) {
    doan(ctx, pts.at(i), pts.at(i + 1), mau: mau, day: day, dut: dut)
  }
}

// Đa giác kín: viền + tô màu tuỳ chọn (to: màu hoặc none).
/// Đa giác khép kín. Đỉnh truyền vào dưới dạng MỘT MẢNG:
/// `da-giac((A, B, C))` — không phải `da-giac(A, B, C)`. `to:` để tô màu.
#let da-giac(ctx, cac-diem, mau: black, day: 1pt, dut: false, to: none) = {
  if to != none {
    da-giac-pt(cac-diem.map(pt-p => toa-pt(ctx, pt-p)), to: to)
  }
  duong-cong(ctx, cac-diem, mau: mau, day: day, dut: dut, dong: true)
}

// ---------- cac-doan: VẼ NHIỀU NÉT TRONG MỘT LỆNH (kiểu \draw của TikZ) ----
// Đối số vị trí có thể trộn thoải mái:
//   • các ĐIỂM liền nhau -> nối thành MỘT đường gấp khúc:
//       cac-doan(A, B)              // một đoạn
//       cac-doan(A, B, C, D)        // A-B-C-D
//   • một MẢNG ĐIỂM -> một nét riêng:
//       cac-doan((A, B), (C, D))    // hai đoạn rời
//   • duong(...) -> một nét riêng CÓ KIỂU RIÊNG (đè lên kiểu chung):
//       cac-doan(
//         duong(A, B, C, dong: true, to: blue.lighten(85%)),  // tam giác tô
//         duong(S, H, dut: true, ten: $h$),                   // nét đứt có nhãn
//         (M, N),                                            // đoạn thường
//         mau: blue, day: 1.2pt,                             // kiểu CHUNG
//       )
// Tuỳ chọn mỗi nét (đặt ở duong(...) hoặc dùng chung ở cac-doan):
//   mau · day · dut · dong (khép kín) · to (tô màu, tự khép kín)
//   mui-ten (vẽ đầu mũi tên ở điểm cuối) · ten/tai/huong/cach/ten-quay/mau-ten
//   (nhãn đặt tại tỉ lệ `tai` tính theo TỔNG chiều dài nét — xem `doan`)
//   vach (0.4.2): vạch đánh dấu đoạn bằng nhau như `doan(vach:)` — MỘT giá trị
//     (2, "//", "x", dict) áp cho MỌI đoạn của nét; MẢNG thì gán riêng từng
//     đoạn theo thứ tự (thiếu = không vạch), vd tam giác cân
//     duong(A, B, C, dong: true, vach: (2, 0, 2)) -> AB, CA hai vạch.
#let duong(
  ..noi-dung,
  mau: auto, day: auto, dut: auto, dong: auto, to: auto, mui-ten: auto,
  ten: auto, tai: auto, huong: auto, cach: auto, ten-quay: auto, mau-ten: auto,
  vach: auto,
) = {
  let p = noi-dung.pos()
  // duong((A, B, C)) — truyền nguyên một mảng điểm
  if (p.len() == 1 and type(p.at(0)) == array and p.at(0).len() > 0
      and type(p.at(0).at(0)) == array) { p = p.at(0) }
  (
    bg-duong: true, diem: p,
    mau: mau, day: day, dut: dut, dong: dong, to: to, mui-ten: mui-ten,
    ten: ten, tai: tai, huong: huong, cach: cach, ten-quay: ten-quay, mau-ten: mau-ten,
    vach: vach,
  )
}

#let nb-la-duong(x) = type(x) == dictionary and x.at("bg-duong", default: false)
#let nb-la-diem(x) = type(x) == array and x.len() == 2 and type(x.at(0)) != array

/// Vẽ NHIỀU nét trong một lệnh: điểm liền nhau thành một đường gấp khúc,
/// mỗi MẢNG điểm là một nét riêng — `cac-doan((A, B), (C, D), (M, N))`.
/// Nét cần kiểu riêng thì bọc `duong(...)`. `vach:` đánh dấu đoạn bằng nhau
/// (một giá trị cho mọi đoạn, hoặc mảng cho từng đoạn).
#let cac-doan(
  ctx, ..noi-dung,
  mau: black, day: 1pt, dut: false, dong: false, to: none, mui-ten: false,
  ten: none, tai: 0.5, huong: auto, cach: 6pt, ten-quay: false, mau-ten: auto,
  vach: 0,
) = {
  // gom đối số vị trí thành danh sách các nét
  let nets = ()
  let dem = ()
  for x in noi-dung.pos() {
    if nb-la-diem(x) { dem.push(x) } else {
      if dem.len() > 0 { nets.push(duong(..dem)); dem = () }
      if nb-la-duong(x) { nets.push(x) } else if type(x) == array { nets.push(duong(x)) }
    }
  }
  if dem.len() > 0 { nets.push(duong(..dem)) }
  // vẽ từng nét: giá trị auto của nét lấy theo tuỳ chọn chung
  for n in nets {
    let ly(khoa, chung) = if n.at(khoa) == auto { chung } else { n.at(khoa) }
    let (m, d, du) = (ly("mau", mau), ly("day", day), ly("dut", dut))
    let (dg, tt) = (ly("dong", dong), ly("to", to))
    let pts = n.diem
    if pts.len() == 0 { continue }
    if pts.len() == 1 { diem(ctx, pts.at(0), mau: m); continue }
    if tt != none { da-giac-pt(pts.map(pt-p => toa-pt(ctx, pt-p)), to: tt) }
    let cd = if dg or tt != none { pts + (pts.at(0),) } else { pts }
    // vach: mảng = gán riêng từng đoạn; giá trị đơn = áp cho mọi đoạn
    let vh = n.at("vach", default: auto)
    let vh = if vh == auto { vach } else { vh }
    for i in range(cd.len() - 1) {
      let vi = if type(vh) == array { vh.at(i, default: 0) } else { vh }
      doan(ctx, cd.at(i), cd.at(i + 1), mau: m, day: d, dut: du, vach: vi)
    }
    if ly("mui-ten", mui-ten) {
      dau-mui-ten(ctx, cd.at(cd.len() - 2), cd.at(cd.len() - 1), mau: m)
    }
    // nhãn: đặt tại tỉ lệ `tai` tính theo TỔNG chiều dài nét (trên trang)
    let nh = ly("ten", ten)
    if nh != none {
      let t = ly("tai", tai)
      let dai = range(cd.len() - 1).map(i => {
        let a = toa-pt(ctx, cd.at(i))
        let b = toa-pt(ctx, cd.at(i + 1))
        calc.sqrt(calc.pow(b.at(0) - a.at(0), 2) + calc.pow(b.at(1) - a.at(1), 2))
      })
      let tong = dai.sum()
      let moc = calc.max(calc.min(t, 1), 0) * tong
      let i = 0
      let con = moc
      while i < dai.len() - 1 and con > dai.at(i) { con = con - dai.at(i); i = i + 1 }
      let ti = if dai.at(i) > 0.0001 { con / dai.at(i) } else { 0.5 }
      let (U, V) = (cd.at(i), cd.at(i + 1))
      let pt-p = (U.at(0) + ti * (V.at(0) - U.at(0)), U.at(1) + ti * (V.at(1) - U.at(1)))
      let hg = ly("huong", huong)
      let mt = ly("mau-ten", mau-ten)
      let xuoi = toa-pt(ctx, U).at(0) <= toa-pt(ctx, V).at(0)
      nhan(
        ctx, pt-p, nh,
        huong: if hg == auto { nb-phap-tuyen(ctx, U, V) } else { hg },
        cach: ly("cach", cach),
        mau: if mt == auto { m } else { mt },
        quay: if ly("ten-quay", ten-quay) {
          if xuoi { goc-truc(ctx, U, V) } else { goc-truc(ctx, V, U) }
        } else { 0deg },
      )
    }
  }
}

// ---------- cac-diem: CHẤM + ĐẶT TÊN NHIỀU ĐIỂM TRONG MỘT LỆNH ----------
// Mỗi đối số vị trí là một điểm, viết theo 1 trong 4 dạng:
//   A                      -> chỉ chấm, không nhãn
//   (A, $A$)               -> chấm + nhãn, hướng lấy theo `huong` chung
//   (A, $A$, "left")       -> + hướng riêng
//   (A, $A$, "left", red)  -> + màu riêng (cả chấm lẫn chữ nếu mau-ten: auto)
// Tuỳ chọn chung: mau · bk (bán kính chấm) · huong · cach (nhãn cách chấm)
//   · mau-ten (auto = theo màu chấm).
//   cac-diem(
//     (A, $A$, "below-left"), (B, $B$, "below-right"), (C, $C$, "above"),
//     mau: blue, bk: 2.2pt,
//   )
/// Chấm + đặt tên nhiều điểm một lệnh. Mỗi mục: `A` | `(A, $A$)` |
/// `(A, $A$, "left")` | `(A, $A$, "left", red)`.
#let cac-diem(
  ctx, ..noi-dung,
  mau: black, bk: 2pt, huong: "above", cach: 6pt, mau-ten: black,
) = {
  for x in noi-dung.pos() {
    let la-diem = type(x) == array and x.len() == 2 and type(x.at(0)) != array
    let pt-p = if la-diem { x } else { x.at(0) }
    let t = if la-diem { none } else { x.at(1, default: none) }
    let h = if la-diem { auto } else { x.at(2, default: auto) }
    let m = if la-diem { auto } else { x.at(3, default: auto) }
    let mc = if m == auto { mau } else { m }
    diem(
      ctx, pt-p, ten: t,
      huong: if h == auto { huong } else { h },
      bk: bk, mau: mc, cach: cach,
      mau-ten: if mau-ten == auto or m != auto { mc } else { mau-ten },
    )
  }
}

// Dãy điểm trên cung elip tâm O bán trục (a, b), góc tu -> den.
#let diem-cung(pt-o, a, b, tu, den, n: 48) = range(n + 1).map(i => {
  let t = tu + (den - tu) * (i / n)
  (pt-o.at(0) + a * calc.cos(t), pt-o.at(1) + b * calc.sin(t))
})

// Điểm và vectơ tiếp tuyến GIẢI TÍCH của elip tại tham số t, sau khi quay.
// Dùng cho đầu tên của cung để hướng không phụ thuộc mật độ lấy mẫu `n`.
#let nb-cung-diem-tiep(pt-o, a, b, t, quay) = {
  let p = (pt-o.at(0) + a * calc.cos(t), pt-o.at(1) + b * calc.sin(t))
  let v = (-a * calc.sin(t), b * calc.cos(t))
  let cq = calc.cos(quay)
  let sq = calc.sin(quay)
  (
    p: quay-diem(p, pt-o, quay),
    v: (v.at(0) * cq - v.at(1) * sq, v.at(0) * sq + v.at(1) * cq),
  )
}

// ---------- PATH PHỐI HỢP (kiểu path của TikZ) ----------
// `duong-path` ghép đoạn thẳng + cung tròn/elip + Bézier + đồ thị thường/
// tham số thành ĐÚNG MỘT curve có fill/stroke. `duong-kin` là lối gọi tắt
// tương thích cũ, luôn khép kín.
//
// Điểm truyền trực tiếp sau điểm đầu được hiểu là đoạn thẳng. Các hàm `noi-*`
// dưới đây chỉ TẠO MÔ TẢ mảnh đường, không tự vẽ và không cần ctx.
/// Mảnh đoạn thẳng đi từ điểm hiện tại tới P, dùng bên trong `duong-kin`.
#let noi-thang(pt-p) = (bg-noi-kin: true, kieu: "thang", den: pt-p)

/// Bắt đầu một đường con mới tại P bên trong `duong-path` (tương đương
/// move-to của TikZ). Khi `dong: true`, đường con trước đó được khép trước.
#let bat-dau(pt-p) = (bg-noi-kin: true, kieu: "move", den: pt-p)

/// Mảnh cung tròn tâm O, bán kính r, quét từ `tu` tới `den`.
/// `chia: auto` chia cung thành các Bézier không quá 90°; đặt số nguyên dương
/// để ép số mảnh. Cung ngược chiều chỉ cần `den < tu`.
#let noi-cung(pt-o, r, tu: 0deg, den: 90deg, quay: 0deg, chia: auto) = (
  bg-noi-kin: true, kieu: "cung", O: pt-o, a: r, b: r,
  tu: tu, den: den, quay: quay, chia: chia,
)

/// Mảnh cung elip tâm O, bán trục a/b, có thể xoay cả elip bằng `quay:`.
#let noi-cung-elip(pt-o, a, b, tu: 0deg, den: 90deg, quay: 0deg, chia: auto) = (
  bg-noi-kin: true, kieu: "cung", O: pt-o, a: a, b: b,
  tu: tu, den: den, quay: quay, chia: chia,
)

/// Mảnh Bézier bậc ba từ điểm hiện tại tới P, với hai điểm điều khiển C1/C2.
#let noi-bezier(pt-c1, pt-c2, pt-p) = (
  bg-noi-kin: true, kieu: "bezier", c1: pt-c1, c2: pt-c2, den: pt-p,
)

/// Mảnh đồ thị y=f(x) từ x=a tới x=b. Cho phép a>b để đi ngược chiều.
/// Đồ thị dùng làm biên miền phải liên tục và hữu hạn trên đoạn này.
#let noi-do-thi(f, a, b, n: 80) = (
  bg-noi-kin: true, kieu: "do-thi", f: f, a: a, b: b, n: n,
)

/// Mảnh đường tham số P(t) = (x(t), y(t)) từ `tu` tới `den`.
#let noi-tham-so(pt-p, tu, den, n: 100) = (
  bg-noi-kin: true, kieu: "tham-so", P: pt-p, tu: tu, den: den, n: n,
)

/// Mảnh đường cực r(theta), tâm mặc định O. `tu`/`den` nên dùng kiểu angle.
#let noi-cuc(r, tu, den, tam: (0, 0), n: 120) = noi-tham-so(
  t => toa-cuc(tam, if type(r) == function { r(t) } else { r }, t),
  tu, den, n: n,
)

#let nb-la-noi-kin(x) = (
  type(x) == dictionary and x.at("bg-noi-kin", default: false)
)
#let nb-gan-diem(pt-p, pt-q) = (
  calc.abs(pt-p.at(0) - pt-q.at(0)) < 0.0000001
    and calc.abs(pt-p.at(1) - pt-q.at(1)) < 0.0000001
)

// Trả về trạng thái mới thay vì sửa biến của hàm bao — Typst không cho closure
// ghi vào biến bên ngoài nó.
#let nb-kin-vao(lenh, hien, pt-p) = {
  let kq = lenh
  if hien == none {
    kq.push((kieu: "move", den: pt-p))
  } else if not nb-gan-diem(hien, pt-p) {
    kq.push((kieu: "line", den: pt-p))
  }
  (lenh: kq, hien: pt-p)
}

// Đổi một cung elip thành các Bézier bậc ba. Mỗi mảnh <= 90° nên sai số hình
// học rất nhỏ; quan trọng hơn, toàn bộ biên vẫn nằm trong MỘT curve khép kín.
#let nb-cung-bezier(pt-o, a, b, tu, den, quay, chia) = {
  let d = den - tu
  let so = if chia == auto {
    calc.max(1, int(calc.ceil(calc.abs(d / 90deg))))
  } else {
    calc.max(1, int(chia))
  }
  let cq = calc.cos(quay)
  let sq = calc.sin(quay)
  let diem-tai = t => quay-diem(
    (pt-o.at(0) + a * calc.cos(t), pt-o.at(1) + b * calc.sin(t)), pt-o, quay,
  )
  let dao-tai = t => {
    let dx = -a * calc.sin(t)
    let dy = b * calc.cos(t)
    (dx * cq - dy * sq, dx * sq + dy * cq)
  }
  let ds = ()
  for i in range(so) {
    let t0 = tu + d * i / so
    let t1 = tu + d * (i + 1) / so
    let dt = t1 - t0
    let k = 4 / 3 * calc.tan(dt / 4)
    let p0 = diem-tai(t0)
    let p1 = diem-tai(t1)
    let v0 = dao-tai(t0)
    let v1 = dao-tai(t1)
    ds.push((
      c1: (p0.at(0) + k * v0.at(0), p0.at(1) + k * v0.at(1)),
      c2: (p1.at(0) - k * v1.at(0), p1.at(1) - k * v1.at(1)),
      den: p1,
    ))
  }
  (dau: diem-tai(tu), doan: ds)
}

// Lõi chung cho duong-path/duong-kin.
#let nb-duong-path(
  ctx, ..noi-dung,
  mau: black, day: 1pt, dut: false, to: none,
  dong: false, mui-ten-dau: none, mui-ten-cuoi: none,
) = {
  let ds = noi-dung.pos()
  assert(ds.len() > 0, message: "duong-path: cần ít nhất một điểm hoặc mảnh đường")
  let lenh = ()
  let hien = none
  let co-doan = false

  for x in ds {
    if nb-la-diem(x) {
      if hien == none {
        lenh.push((kieu: "move", den: x))
      } else {
        lenh.push((kieu: "line", den: x))
        co-doan = true
      }
      hien = x
    } else {
      assert(nb-la-noi-kin(x), message: "duong-path: mảnh đường không hợp lệ")
      if x.kieu == "move" {
        if dong and co-doan { lenh.push((kieu: "close",)) }
        lenh.push((kieu: "move", den: x.den))
        hien = x.den
        co-doan = false
      } else if x.kieu == "thang" {
        if hien == none { lenh.push((kieu: "move", den: x.den)) }
        else { lenh.push((kieu: "line", den: x.den)); co-doan = true }
        hien = x.den
      } else if x.kieu == "bezier" {
        assert(hien != none, message: "duong-path: noi-bezier cần một điểm đứng trước")
        lenh.push((kieu: "cubic", c1: x.c1, c2: x.c2, den: x.den))
        hien = x.den
        co-doan = true
      } else if x.kieu == "cung" {
        let cb = nb-cung-bezier(x.O, x.a, x.b, x.tu, x.den, x.quay, x.chia)
        if hien == none { lenh.push((kieu: "move", den: cb.dau)) }
        else if not nb-gan-diem(hien, cb.dau) { lenh.push((kieu: "line", den: cb.dau)); co-doan = true }
        hien = cb.dau
        for q in cb.doan {
          lenh.push((kieu: "cubic", c1: q.c1, c2: q.c2, den: q.den))
          hien = q.den
          co-doan = true
        }
      } else if x.kieu == "do-thi" or x.kieu == "tham-so" {
        let n = calc.max(1, int(x.n))
        let pts = range(n + 1).map(i => {
          if x.kieu == "do-thi" {
            let xx = x.a + (x.b - x.a) * i / n
            (xx, (x.f)(xx))
          } else {
            let t = x.tu + (x.den - x.tu) * i / n
            (x.P)(t)
          }
        })
        if hien == none { lenh.push((kieu: "move", den: pts.at(0))) }
        else if not nb-gan-diem(hien, pts.at(0)) { lenh.push((kieu: "line", den: pts.at(0))); co-doan = true }
        hien = pts.at(0)
        for pt-p in pts.slice(1) {
          lenh.push((kieu: "line", den: pt-p))
          hien = pt-p
          co-doan = true
        }
      }
    }
  }
  if dong and co-doan { lenh.push((kieu: "close",)) }
  assert(lenh.any(l => l.kieu == "line" or l.kieu == "cubic"), message: "duong-path: cần ít nhất hai điểm phân biệt")

  // Đổi toàn bộ điểm sang toạ độ trang, lấy hộp bao rồi chuẩn hoá về gốc của
  // `place`. Nhờ vậy cơ chế tự dò cửa sổ của `hinh` đo đúng cả curve này.
  let lenh-pt = lenh.map(l => if l.kieu == "close" { l } else {
    let q = (kieu: l.kieu, den: toa-pt(ctx, l.den))
    if l.kieu == "cubic" { q + (c1: toa-pt(ctx, l.c1), c2: toa-pt(ctx, l.c2)) } else { q }
  })
  let tat = ()
  for l in lenh-pt {
    if l.kieu != "close" {
      tat.push(l.den)
      if l.kieu == "cubic" { tat.push(l.c1); tat.push(l.c2) }
    }
  }
  let x0 = calc.min(..tat.map(pt-p => pt-p.at(0)))
  let y0 = calc.min(..tat.map(pt-p => pt-p.at(1)))
  let rel = pt-p => ((pt-p.at(0) - x0) * 1pt, (pt-p.at(1) - y0) * 1pt)
  let manh = lenh-pt.map(l => {
    if l.kieu == "move" { curve.move(rel(l.den)) }
    else if l.kieu == "line" { curve.line(rel(l.den)) }
    else if l.kieu == "cubic" { curve.cubic(rel(l.c1), rel(l.c2), rel(l.den)) }
    else { curve.close(mode: "straight") }
  })
  place(
    dx: x0 * 1pt, dy: y0 * 1pt,
    curve(
      ..manh,
      fill: to,
      // Nối tròn để góc gắt giữa hai loại mảnh không sinh mũi miter dài.
      stroke: if mau == none { none } else {
        net(mau, day, dut) + (join: "round", cap: "round")
      },
    ),
  )

  // Đầu tên theo tiếp tuyến thật của mảnh đầu/cuối; chỉ có ý nghĩa cho path mở.
  if not dong and (mui-ten-dau != none or mui-ten-cuoi != none) {
    let dau = none
    let cuoi = none
    let hien-pt = none
    for l in lenh-pt {
      if l.kieu == "move" { hien-pt = l.den }
      else if l.kieu == "line" {
        if dau == none { dau = (l.den, hien-pt) }
        cuoi = (hien-pt, l.den)
        hien-pt = l.den
      } else if l.kieu == "cubic" {
        if dau == none { dau = (l.c1, hien-pt) }
        cuoi = (l.c2, l.den)
        hien-pt = l.den
      }
    }
    if mui-ten-dau != none and dau != none { nb-dau-pt(dau.at(0), dau.at(1), mau: mau, kich: mui-ten-dau) }
    if mui-ten-cuoi != none and cuoi != none { nb-dau-pt(cuoi.at(0), cuoi.at(1), mau: mau, kich: mui-ten-cuoi) }
  }
}

/// Path tổng quát, mở mặc định. Ghép điểm, `noi-thang`, `noi-cung`,
/// `noi-cung-elip`, `noi-bezier`, `noi-do-thi`, `noi-tham-so`/`noi-cuc`.
/// `bat-dau(P)` mở đường con mới; `dong: true` khép từng đường con.
#let duong-path(ctx, ..noi-dung, mau: black, day: 1pt, dut: false, to: none,
  dong: false, mui-ten-dau: none, mui-ten-cuoi: none) = nb-duong-path(
  ctx, ..noi-dung, mau: mau, day: day, dut: dut, to: to, dong: dong,
  mui-ten-dau: mui-ten-dau, mui-ten-cuoi: mui-ten-cuoi,
)

/// Lối gọi tương thích: giống `duong-path(..., dong: true)`.
#let duong-kin(ctx, ..noi-dung, mau: black, day: 1pt, dut: false, to: none) = nb-duong-path(
  ctx, ..noi-dung, mau: mau, day: day, dut: dut, to: to, dong: true,
)

// Đường tròn tâm O bán kính r (theo đơn vị trục x; nếu 2 trục cùng tỉ lệ
// thì là đường tròn thật, khác tỉ lệ sẽ thành elip tương ứng).
#let duong-tron(ctx, pt-o, r, mau: black, day: 1pt, dut: false, to: none) = {
  if ctx.at("bien-doi", default: none) == none {
    let c = toa(ctx, pt-o)
    let rx = r * ctx.sx
    let ry = r * ctx.sy
    place(
      dx: c.at(0) - rx, dy: c.at(1) - ry,
      ellipse(width: 2 * rx, height: 2 * ry, stroke: net(mau, day, dut), fill: to),
    )
  } else {
    let pts = diem-cung(pt-o, r, r, 0deg, 360deg, n: 72)
    if to != none { da-giac-pt(pts.map(pt-p => toa-pt(ctx, pt-p)), to: to, vien: none) }
    duong-cong(ctx, pts, mau: mau, day: day, dut: dut, dong: true)
  }
}

// Elip tâm O, bán trục a (ngang), b (dọc); quay: góc xoay quanh tâm
// (dương = ngược chiều kim đồng hồ), n: số mẫu khi vẽ elip xoay.
#let elip(ctx, pt-o, a, b, mau: black, day: 1pt, dut: false, to: none, quay: 0deg, n: 72) = {
  if quay == 0deg and not ("bien-doi" in ctx and ctx.bien-doi != none) {
    let c = toa(ctx, pt-o)
    let rx = a * ctx.sx
    let ry = b * ctx.sy
    place(
      dx: c.at(0) - rx, dy: c.at(1) - ry,
      ellipse(width: 2 * rx, height: 2 * ry, stroke: net(mau, day, dut), fill: to),
    )
  } else {
    // elip xoay (hoặc ctx có phép biến hình): vẽ theo dãy điểm quanh chu vi
    let pts = diem-cung(pt-o, a, b, 0deg, 360deg, n: n).map(pt-p => quay-diem(pt-p, pt-o, quay))
    if to != none { da-giac-pt(pts.map(pt-p => toa-pt(ctx, pt-p)), to: to) }
    duong-cong(ctx, pts, mau: mau, day: day, dut: dut, dong: true)
  }
}

// Cung tròn tâm O bán kính r từ góc `tu` đến `den` (kiểu angle, vd 30deg).
// `mui-ten-dau`/`mui-ten-cuoi` nhận kích thước đầu tên; `none` = không vẽ.
#let cung(
  ctx, pt-o, r,
  tu: 0deg, den: 180deg,
  mau: black, day: 1pt, dut: false, n: 48, quay: 0deg,
  mui-ten-dau: none, mui-ten-cuoi: none,
) = {
  let pts = diem-cung(pt-o, r, r, tu + quay, den + quay, n: n)
  duong-cong(ctx, pts, mau: mau, day: day, dut: dut)
  let chieu = if den < tu { -1 } else { 1 }
  if mui-ten-dau != none {
    let t = nb-cung-diem-tiep(pt-o, r, r, tu, quay)
    let a = (t.p.at(0) + chieu * t.v.at(0), t.p.at(1) + chieu * t.v.at(1))
    dau-mui-ten(ctx, a, t.p, mau: mau, kich: mui-ten-dau)
  }
  if mui-ten-cuoi != none {
    let t = nb-cung-diem-tiep(pt-o, r, r, den, quay)
    let a = (t.p.at(0) - chieu * t.v.at(0), t.p.at(1) - chieu * t.v.at(1))
    dau-mui-ten(ctx, a, t.p, mau: mau, kich: mui-ten-cuoi)
  }
}

// Cung elip (dùng cho hình không gian: đáy nón, trụ...).
#let cung-elip(
  ctx, pt-o, a, b,
  tu: 0deg, den: 180deg,
  mau: black, day: 1pt, dut: false, n: 48, quay: 0deg,
  mui-ten-dau: none, mui-ten-cuoi: none,
) = {
  let pts = diem-cung(pt-o, a, b, tu, den, n: n)
  if quay != 0deg { pts = pts.map(pt-p => quay-diem(pt-p, pt-o, quay)) }
  duong-cong(ctx, pts, mau: mau, day: day, dut: dut)
  let chieu = if den < tu { -1 } else { 1 }
  if mui-ten-dau != none {
    let t = nb-cung-diem-tiep(pt-o, a, b, tu, quay)
    let truoc = (t.p.at(0) + chieu * t.v.at(0), t.p.at(1) + chieu * t.v.at(1))
    dau-mui-ten(ctx, truoc, t.p, mau: mau, kich: mui-ten-dau)
  }
  if mui-ten-cuoi != none {
    let t = nb-cung-diem-tiep(pt-o, a, b, den, quay)
    let truoc = (t.p.at(0) - chieu * t.v.at(0), t.p.at(1) - chieu * t.v.at(1))
    dau-mui-ten(ctx, truoc, t.p, mau: mau, kich: mui-ten-cuoi)
  }
}

// ---------- Đường xoắn ốc ----------
// Xoắn ốc Archimedes tâm O: bán kính TĂNG ĐỀU theo góc, quét từ `tu` đến `den`.
// Góc quét |den - tu| ĐƯỢC PHÉP lớn hơn 360° (nhiều vòng);
// den > tu = ngược chiều kim đồng hồ (chiều dương), den < tu = cùng chiều kim đồng hồ.
//   r       : bán kính tại góc `tu`
//   r-cuoi  : bán kính tại góc `den` (auto = r + buoc · số vòng quét)
//   buoc    : khoảng cách giữa hai vòng liên tiếp (dùng khi r-cuoi: auto)
//   mui-ten : true|"cuoi" (đầu mũi tên ở điểm cuối) · "dau" · "ca-hai" · false
//   ten/huong/cach/mau-ten : nhãn đặt cạnh điểm cuối của xoắn ốc
#let xoan-oc(
  ctx, pt-o,
  tu: 0deg, den: 360deg,
  r: 0.12, r-cuoi: auto, buoc: 0.16,
  mau: black, day: 1pt, dut: false,
  mui-ten: true, kich: 7pt,
  n: auto,
  ten: none, huong: "above", cach: 6pt, mau-ten: auto,
) = {
  let quet = den - tu
  let so-vong = calc.abs(quet.deg()) / 360
  let r2 = if r-cuoi == auto { r + buoc * so-vong } else { r-cuoi }
  let m = if n == auto { calc.max(32, int(calc.ceil(so-vong * 72))) } else { n }
  let pts = range(m + 1).map(i => {
    let s = i / m
    let a = tu + quet * s
    let rr = r + (r2 - r) * s
    (pt-o.at(0) + rr * calc.cos(a), pt-o.at(1) + rr * calc.sin(a))
  })
  duong-cong(ctx, pts, mau: mau, day: day, dut: dut)
  if mui-ten == true or mui-ten == "cuoi" or mui-ten == "ca-hai" {
    dau-mui-ten(ctx, pts.at(m - 1), pts.at(m), mau: mau, kich: kich)
  }
  if mui-ten == "dau" or mui-ten == "ca-hai" {
    dau-mui-ten(ctx, pts.at(1), pts.at(0), mau: mau, kich: kich)
  }
  if ten != none {
    nhan(
      ctx, pts.at(m), ten,
      huong: huong, cach: cach,
      mau: if mau-ten == auto { mau } else { mau-ten },
    )
  }
}

// Góc lượng giác (OA, OM): xoắn ốc từ tia OA quay tới tia OM (kiểu SGK 11).
//   chieu : "duong" = ngược chiều kim đồng hồ (mặc định) · "am" = cùng chiều
//   vong  : số vòng quay THÊM (0, 1, 2, ...) trước khi dừng ở tia OM
//   so-do : true = tự ghi số đo (vd -430°) cạnh mũi tên; `ten` được ưu tiên
// Ví dụ hình "AOM = 70°, (OA, OM) = -430°": goc-luong-giac(O, A, M, chieu: "am", vong: 1)
#let goc-luong-giac(
  ctx, pt-o, pt-a, pt-m,
  chieu: "duong", vong: 0,
  r: auto, r-cuoi: auto, buoc: auto,
  mau: blue, day: 0.9pt, dut: false, kich: 6pt,
  ten: none, so-do: false, huong: "above", cach: 6pt, mau-ten: auto,
  n: auto,
) = {
  let am = chieu in ("am", "-", -1) or chieu == false
  // r, buoc mặc định tính THEO chiều dài tia (để hình nào cũng cân đối)
  let dai = calc.min(
    calc.sqrt(calc.pow(pt-a.at(0) - pt-o.at(0), 2) + calc.pow(pt-a.at(1) - pt-o.at(1), 2)),
    calc.sqrt(calc.pow(pt-m.at(0) - pt-o.at(0), 2) + calc.pow(pt-m.at(1) - pt-o.at(1), 2)),
  )
  if dai <= 0 { dai = 1 }
  let r = if r == auto { 0.12 * dai } else { r }
  let buoc = if buoc == auto { 0.14 * dai } else { buoc }
  let a1 = calc.atan2(pt-a.at(0) - pt-o.at(0), pt-a.at(1) - pt-o.at(1))
  let a2 = calc.atan2(pt-m.at(0) - pt-o.at(0), pt-m.at(1) - pt-o.at(1))
  let d = a2 - a1
  while d < 0deg { d = d + 360deg }
  while d >= 360deg { d = d - 360deg }
  if am and d != 0deg { d = d - 360deg }
  let tong = d + (if am { -1 } else { 1 }) * vong * 360deg
  let nd = if ten != none { ten } else if so-do {
    let v = calc.round(tong.deg(), digits: 1)
    let s = if calc.abs(v - calc.round(v)) < 0.01 { str(int(calc.round(v))) } else { str(v) }
    [#s#sym.degree]
  } else { none }
  xoan-oc(
    ctx, pt-o, tu: a1, den: a1 + tong,
    r: r, r-cuoi: r-cuoi, buoc: buoc,
    mau: mau, day: day, dut: dut, kich: kich, n: n,
    ten: nd, huong: huong, cach: cach, mau-ten: mau-ten,
  )
}

// ---------- Đường cong uốn lượn (Bézier kiểu \draw ... controls ... của TikZ) ----------
// `dieu-khien(c1, c2)` — điểm điều khiển của MỘT đoạn cong, đặt XEN GIỮA hai
// điểm neo (giống `.. controls (c1) and (c2) ..` của TikZ):
//   duong-luon(A, dieu-khien(c1, c2), B, dieu-khien(c3, c4), C)
//   dieu-khien(c1)        // một điểm điều khiển (c2 = c1)
//   dieu-khien(c1, auto)  // c1 tự chọn cho mềm, c2 do người dùng đặt (auto lấy Catmull-Rom)
// Đoạn KHÔNG có dieu-khien giữa hai neo -> tự làm MỀM bằng Catmull-Rom
// (đường trơn đi qua đúng các điểm neo, khỏi tính điểm điều khiển bằng tay).
#let dieu-khien(..a) = {
  let p = a.pos()
  let c1 = p.at(0, default: auto)
  let c2 = p.at(1, default: c1)
  (bg-dk: true, c1: c1, c2: c2)
}
#let nb-la-dk(x) = type(x) == dictionary and x.at("bg-dk", default: false)

// Lấy MẢNG điểm mẫu của đường uốn lượn (dùng chung cho vẽ và cho nhãn bám đường).
// items: dãy đối số vị trí (điểm neo trộn với dieu-khien(...)); n: mẫu mỗi đoạn.
#let nb-luon-mau(items, n, dong) = {
  let anchors = ()
  let ctrls = ()          // ctrls.at(k) = dieu-khien của đoạn anchors[k] -> anchors[k+1]
  let pending = none
  for x in items {
    if nb-la-dk(x) { pending = x }
    else if nb-la-diem(x) {
      if anchors.len() > 0 { ctrls.push(pending); pending = none }
      anchors.push(x)
    }
  }
  if anchors.len() < 2 { return anchors }
  if dong {
    ctrls.push(pending)              // điều khiển của đoạn khép kín (cuối -> đầu)
    anchors.push(anchors.at(0))
  }
  let m = anchors.len()
  let getc = i => anchors.at(calc.max(0, calc.min(m - 1, i)))
  let getw = i => {
    if dong {
      let base = m - 1
      anchors.at(calc.rem(calc.rem(i, base) + base, base))
    } else { getc(i) }
  }
  let pts = (anchors.at(0),)
  for k in range(m - 1) {
    let p1 = anchors.at(k)
    let p2 = anchors.at(k + 1)
    let p0 = getw(k - 1)
    let p3 = getw(k + 2)
    // điểm điều khiển Catmull-Rom (đường trơn qua các neo)
    let ec1 = (p1.at(0) + (p2.at(0) - p0.at(0)) / 6, p1.at(1) + (p2.at(1) - p0.at(1)) / 6)
    let ec2 = (p2.at(0) - (p3.at(0) - p1.at(0)) / 6, p2.at(1) - (p3.at(1) - p1.at(1)) / 6)
    let dk = ctrls.at(k, default: none)
    let c1 = if dk == none or dk.c1 == auto { ec1 } else { dk.c1 }
    let c2 = if dk == none or dk.c2 == auto { ec2 } else { dk.c2 }
    for j in range(1, n + 1) {
      let t = j / n
      let u = 1 - t
      let x = u * u * u * p1.at(0) + 3 * u * u * t * c1.at(0) + 3 * u * t * t * c2.at(0) + t * t * t * p2.at(0)
      let y = u * u * u * p1.at(1) + 3 * u * u * t * c1.at(1) + 3 * u * t * t * c2.at(1) + t * t * t * p2.at(1)
      pts.push((x, y))
    }
  }
  pts
}

// TRẢ VỀ mảng điểm mẫu của đường uốn lượn (dùng cho nhan-cong hoặc để vẽ lại).
// KHÔNG cần ctx (chỉ tính trên toạ độ toán).
#let diem-luon(..noi-dung, n: 16, dong: false) = nb-luon-mau(noi-dung.pos(), n, dong)

// Vẽ đường cong uốn lượn qua các điểm neo, điểm điều khiển kiểu `controls` TikZ.
//   duong-luon(A, B, C, D)                          // trơn tự động qua 4 neo
//   duong-luon(A, dieu-khien(c1, c2), B)            // Bézier bậc ba một đoạn
//   duong-luon(A, dieu-khien(c1,c2), B, C, dong: true, to: blue.lighten(85%))
// Tuỳ chọn: mau · day · dut · dong (khép kín) · to (tô) · mui-ten · kich ·
//   ten/tai/huong/cach/ten-quay/mau-ten (nhãn đặt theo TỈ LỆ độ dài, như cac-doan) ·
//   n (số mẫu mỗi đoạn, tăng cho mượt).
#let duong-luon(
  ctx, ..noi-dung,
  mau: black, day: 1pt, dut: false, dong: false, to: none,
  mui-ten: false, kich: 7pt,
  ten: none, tai: 0.5, huong: auto, cach: 6pt, ten-quay: false, mau-ten: auto,
  n: 16,
) = {
  let pts = nb-luon-mau(noi-dung.pos(), n, dong)
  if pts.len() < 2 { return }
  if to != none { da-giac-pt(pts.map(pt-p => toa-pt(ctx, pt-p)), to: to) }
  duong-cong(ctx, pts, mau: mau, day: day, dut: dut)
  if mui-ten {
    dau-mui-ten(ctx, pts.at(pts.len() - 2), pts.at(pts.len() - 1), mau: mau, kich: kich)
  }
  if ten != none {
    let pg = pts.map(pt-p => toa-pt(ctx, pt-p))
    let dai = range(pg.len() - 1).map(i => {
      let a = pg.at(i)
      let b = pg.at(i + 1)
      calc.sqrt(calc.pow(b.at(0) - a.at(0), 2) + calc.pow(b.at(1) - a.at(1), 2))
    })
    let tong = dai.sum()
    let moc = calc.max(calc.min(tai, 1), 0) * tong
    let i = 0
    let con = moc
    while i < dai.len() - 1 and con > dai.at(i) { con = con - dai.at(i); i = i + 1 }
    let ti = if dai.at(i) > 0.0001 { con / dai.at(i) } else { 0.5 }
    let U = pts.at(i)
    let V = pts.at(i + 1)
    let pt-p = (U.at(0) + ti * (V.at(0) - U.at(0)), U.at(1) + ti * (V.at(1) - U.at(1)))
    let xuoi = toa-pt(ctx, U).at(0) <= toa-pt(ctx, V).at(0)
    nhan(
      ctx, pt-p, ten,
      huong: if huong == auto { nb-phap-tuyen(ctx, U, V) } else { huong },
      cach: cach,
      mau: if mau-ten == auto { mau } else { mau-ten },
      quay: if ten-quay { if xuoi { goc-truc(ctx, U, V) } else { goc-truc(ctx, V, U) } } else { 0deg },
    )
  }
}

// ---------- Nhãn chữ BÁM THEO đường cong ----------
// Chuỗi văn bản từ nội dung (str hoặc content đơn giản).
#let nb-chuoi-cong(c) = {
  if type(c) == str { c }
  else if type(c) == content {
    if c.has("text") { c.text }
    else if c.has("children") { c.children.map(nb-chuoi-cong).fold("", (a, b) => a + b) }
    else if c.has("body") { nb-chuoi-cong(c.body) }
    else { "" }
  } else { str(c) }
}

// Đặt từng ký tự của `chu` DỌC THEO đường `duong` (mảng điểm toạ độ toán, vd
// lấy từ diem-luon / diem-cung / lay-mau), tự xoay tiếp tuyến, canh theo độ dài cung.
//   duong: mảng điểm (>= 2). chu: str (khuyên dùng) hoặc content văn bản thuần.
//   tu    : vị trí BẮT ĐẦU theo tỉ lệ độ dài đường (0 = đầu, 1 = cuối, .5 = giữa)
//   can   : "trai" (bắt đầu tại `tu`) · "giua" (canh giữa chữ quanh `tu`) · "phai"
//   khoang: giãn cách thêm giữa các ký tự (length)
//   co    : cỡ chữ (auto = theo cỡ hiện hành) · mau : màu chữ
//   phia  : "tren" (chữ nằm TRÊN đường) · "duoi" · "giua" (tâm chữ trên đường)
//   cach  : khoảng hở giữa chữ và đường (khi phia = tren/duoi)
//   dao   : true = đi ngược đường (khi đường vẽ từ phải sang trái, chữ khỏi lộn ngược)
//   Ví dụ: nhan-cong(diem-cung((0,0), 2, 2, 20deg, 160deg), "cung tron")
#let nhan-cong(
  ctx, duong, chu,
  tu: 0, can: "trai", khoang: 0pt,
  co: auto, mau: black, phia: "tren", cach: 2pt, dao: false,
) = {
  let pts = if dao { duong.rev() } else { duong }
  let txt = nb-chuoi-cong(chu)
  let cl = txt.clusters()
  if pts.len() < 2 or cl.len() == 0 { return }
  let pg = pts.map(pt-p => toa-pt(ctx, pt-p))
  let cum = (0.0,)
  for i in range(pg.len() - 1) {
    let a = pg.at(i)
    let b = pg.at(i + 1)
    cum.push(cum.at(i) + calc.sqrt(calc.pow(b.at(0) - a.at(0), 2) + calc.pow(b.at(1) - a.at(1), 2)))
  }
  let tong = cum.at(cum.len() - 1)
  context {
    let els = cl.map(g => if co == auto { text(fill: mau, g) } else { text(size: co, fill: mau, g) })
    let ws = els.map(e => measure(e).width.pt())
    let totw = ws.sum() + khoang.pt() * calc.max(0, els.len() - 1)
    let s0 = tu * tong
    if can == "giua" { s0 = s0 - totw / 2 } else if can == "phai" { s0 = s0 - totw }
    let cursor = s0
    for idx in range(els.len()) {
      let w = ws.at(idx)
      let mid = calc.max(0, calc.min(tong, cursor + w / 2))
      let i = 0
      while i < cum.len() - 2 and cum.at(i + 1) < mid { i = i + 1 }
      let seg = cum.at(i + 1) - cum.at(i)
      let t = if seg > 0.000001 { (mid - cum.at(i)) / seg } else { 0 }
      let pt-a = pg.at(i)
      let pt-b = pg.at(i + 1)
      let px = pt-a.at(0) + t * (pt-b.at(0) - pt-a.at(0))
      let py = pt-a.at(1) + t * (pt-b.at(1) - pt-a.at(1))
      let dx = pt-b.at(0) - pt-a.at(0)
      let dy = pt-b.at(1) - pt-a.at(1)
      let ll = calc.sqrt(dx * dx + dy * dy)
      let (ux, uy) = if ll > 0.000001 { (dx / ll, dy / ll) } else { (1, 0) }
      let ang = calc.atan2(dx, dy)          // góc của vectơ (dx, dy) trên TRANG (y xuống)
      let el = els.at(idx)
      let hh = measure(el).height.pt()
      let off = if phia == "tren" { cach.pt() + hh / 2 } else if phia == "duoi" { -(cach.pt() + hh / 2) } else { 0 }
      let cx = px + uy * off                // pháp tuyến hướng "lên" trên trang: (uy, -ux)
      let cy = py + (-ux) * off
      place(
        dx: (cx - w / 2) * 1pt,
        dy: (cy - hh / 2) * 1pt,
        rotate(ang, reflow: false, el),
      )
      cursor = cursor + w + khoang.pt()
    }
  }
}

// ---------- Đánh dấu góc ----------
// Góc (thường, không vuông) giữa hai tia O->A và O->B:
// cung nhỏ + nhãn + số cung (1..3) + tô quạt + tự ghi số đo.
//   to    : màu tô hình quạt (nên trong suốt, vd rgb(255, 170, 0, 70))
//   so-do : true = tự ghi số đo góc (vd 60°) khi không đặt `ten`
//   vach  : 1..3 vạch CẮT NGANG cung (ký hiệu hai góc bằng nhau, kiểu SGK).
//           Khác `so-cung` (vẽ nhiều cung đồng tâm) — `vach` chỉ vẽ MỘT cung
//           rồi gạch 1/2/3 vạch nhỏ vuông góc cung tại giữa cung.
//           Bí danh `vach-danh-dau:` dùng được y hệt.
/// Đánh dấu góc (không vuông) TẠI O, giữa hai tia O→A và O→B.
/// ĐỈNH là đối số ĐẦU. Quen lối TikZ (đỉnh ở giữa) thì dùng `ve-goc(A, O, B)`.
/// `ten:` nhãn · `so-do: true` tự ghi số đo · `vach: 1..3` vạch góc bằng nhau ·
/// `so-cung: 1..3` cung đồng tâm · `to:` tô quạt · `cach-nhan:` nhãn xa/gần cung.
#let goc(
  ctx, pt-o, pt-a, pt-b,
  r: 0.45,          // bán kính cung (đơn vị toạ độ)
  ten: none,
  so-do: false,     // tự ghi số đo (làm tròn 0.1°); `ten` được ưu tiên
  so-cung: 1,
  vach: 0,          // số vạch đánh dấu cắt ngang cung (0 = không)
  vach-danh-dau: auto,   // bí danh của `vach`
  dai-vach: 6pt,    // độ dài mỗi vạch
  to: none,         // tô màu hình quạt của góc
  mau: black, day: 0.8pt,
  cach-nhan: 1.9,   // hệ số đặt nhãn so với r
) = {
  let vach = if vach-danh-dau == auto { vach } else { vach-danh-dau }
  let a1 = calc.atan2(pt-a.at(0) - pt-o.at(0), pt-a.at(1) - pt-o.at(1))
  let a2 = calc.atan2(pt-b.at(0) - pt-o.at(0), pt-b.at(1) - pt-o.at(1))
  let d = a2 - a1
  if d > 180deg { d = d - 360deg }
  if d < -180deg { d = d + 360deg }
  if to != none {
    da-giac-pt(
      ((pt-o,) + diem-cung(pt-o, r, r, a1, a1 + d, n: 32)).map(pt-p => toa-pt(ctx, pt-p)),
      to: to,
    )
  }
  for i in range(so-cung) {
    let rr = r * (1 + 0.22 * i)
    cung(ctx, pt-o, rr, tu: a1, den: a1 + d, mau: mau, day: day, n: 24)
  }
  // Vạch đánh dấu cắt ngang cung (ký hiệu góc bằng nhau)
  if vach > 0 {
    let tm = a1 + d / 2
    let opt = toa-pt(ctx, pt-o)
    let ppt = toa-pt(ctx, (pt-o.at(0) + r * calc.cos(tm), pt-o.at(1) + r * calc.sin(tm)))
    let rp = calc.sqrt(
      calc.pow(ppt.at(0) - opt.at(0), 2) + calc.pow(ppt.at(1) - opt.at(1), 2)
    )
    if rp > 0.01 {
      let da = (3.4 / rp) * 1rad        // khoảng cách 2 vạch ~3.4pt trên cung
      let hd = dai-vach.pt() / 2
      for i in range(vach) {
        let ang = tm + (i - (vach - 1) / 2) * da
        let q = toa-pt(ctx, (pt-o.at(0) + r * calc.cos(ang), pt-o.at(1) + r * calc.sin(ang)))
        let l = calc.sqrt(
          calc.pow(q.at(0) - opt.at(0), 2) + calc.pow(q.at(1) - opt.at(1), 2)
        )
        let (ux, uy) = ((q.at(0) - opt.at(0)) / l, (q.at(1) - opt.at(1)) / l)
        doan-pt(
          (q.at(0) - hd * ux, q.at(1) - hd * uy),
          (q.at(0) + hd * ux, q.at(1) + hd * uy),
          mau: mau, day: day,
        )
      }
    }
  }
  let nd = if ten != none { ten } else if so-do {
    let dd = if d < 0deg { -d } else { d }
    let v = calc.round(dd.deg(), digits: 1)
    let s = if calc.abs(v - calc.round(v)) < 0.01 { str(int(calc.round(v))) } else { str(v) }
    $#s degree$
  } else { none }
  if nd != none {
    let tm = a1 + d / 2
    nhan(
      ctx,
      (pt-o.at(0) + r * cach-nhan * calc.cos(tm), pt-o.at(1) + r * cach-nhan * calc.sin(tm)),
      nd, huong: "giua", mau: mau,
    )
  }
}

// Ký hiệu góc vuông tại O (giữa hai tia O->A, O->B).
/// Ký hiệu góc vuông TẠI O (giữa hai tia O→A, O→B). ĐỈNH là đối số ĐẦU.
/// Quen lối TikZ (đỉnh ở giữa) thì dùng `ve-goc-vuong(A, O, B)`.
#let goc-vuong(ctx, pt-o, pt-a, pt-b, r: 0.32, mau: black, day: 0.8pt) = {
  let ka = calc.sqrt(calc.pow(pt-a.at(0) - pt-o.at(0), 2) + calc.pow(pt-a.at(1) - pt-o.at(1), 2))
  let kb = calc.sqrt(calc.pow(pt-b.at(0) - pt-o.at(0), 2) + calc.pow(pt-b.at(1) - pt-o.at(1), 2))
  if ka == 0 or kb == 0 { return }
  let u = ((pt-a.at(0) - pt-o.at(0)) / ka * r, (pt-a.at(1) - pt-o.at(1)) / ka * r)
  let v = ((pt-b.at(0) - pt-o.at(0)) / kb * r, (pt-b.at(1) - pt-o.at(1)) / kb * r)
  let P1 = (pt-o.at(0) + u.at(0), pt-o.at(1) + u.at(1))
  let P2 = (pt-o.at(0) + u.at(0) + v.at(0), pt-o.at(1) + u.at(1) + v.at(1))
  let P3 = (pt-o.at(0) + v.at(0), pt-o.at(1) + v.at(1))
  duong-cong(ctx, (P1, P2, P3), mau: mau, day: day)
}

// ---------- Lối viết TikZ: ĐỈNH góc đặt ở GIỮA ----------
// `goc`/`goc-vuong` ở trên đặt ĐỈNH góc làm đối số ĐẦU: goc-vuong(O, A, B).
// TikZ lại viết đỉnh ở GIỮA (pic angle = A--O--B), nên hai hàm dưới đây nhận
// thứ tự quen thuộc đó — đỉnh là đối số THỨ HAI:
//     ve-goc(A, O, B, ...)        <=>  goc(O, A, B, ...)
//     ve-goc-vuong(A, O, B, ...)  <=>  goc-vuong(O, A, B, ...)
// Mọi tuỳ chọn (r, ten, so-do, so-cung, vach, to, mau, day, cach-nhan…) giữ
// nguyên tên và được truyền thẳng xuống hàm gốc, nên hai lối dùng lẫn được
// trong cùng một hình. Hàm gốc KHÔNG đổi ⇒ mọi bài cũ chạy y như trước.
/// Đánh dấu góc TẠI O theo lối TikZ: ĐỈNH nằm GIỮA — `ve-goc(A, O, B)`.
/// Cùng bộ tuỳ chọn với `goc` (r, ten, so-do, so-cung, vach, to, mau, day, cach-nhan).
#let ve-goc(ctx, pt-a, pt-o, pt-b, ..tuy-chon) = goc(ctx, pt-o, pt-a, pt-b, ..tuy-chon)

/// Ký hiệu góc vuông TẠI O theo lối TikZ: ĐỈNH nằm GIỮA — `ve-goc-vuong(A, O, B)`.
/// Cùng bộ tuỳ chọn với `goc-vuong` (r, mau, day).
#let ve-goc-vuong(ctx, pt-a, pt-o, pt-b, ..tuy-chon) = goc-vuong(ctx, pt-o, pt-a, pt-b, ..tuy-chon)

// ---------- Đánh dấu đoạn bằng nhau (1..3 vạch tại trung điểm) ----------
// so     : số vạch song song (1/2/3…) tại trung điểm đoạn.
// nghieng: góc NGHIÊNG của vạch so với pháp tuyến đoạn (0deg = vuông góc như cũ);
//          đặt ~20–30deg cho kiểu vạch chéo "/" "//" "///".
// cheo   : true = mỗi mốc vẽ dấu CHÉO NHAU "✕" (hai vạch ±góc); khi đó `nghieng`
//          = nửa góc mở của dấu ✕ (mặc định 30deg nếu để 0deg).
#let danh-dau(ctx, pt-a, pt-b, so: 1, dai: 6pt, mau: black, day: 1pt,
              nghieng: 0deg, cheo: false) = nb-vach-doan(ctx, pt-a, pt-b, so: so, dai: dai,
  mau: mau, day: day, nghieng: nghieng, cheo: cheo)

// ---------- Tiện ích hình học phẳng (tính toán) ----------
/// TRẢ VỀ trung điểm của A và B (chỉ tính, không vẽ).
#let trung-diem(pt-a, pt-b) = ((pt-a.at(0) + pt-b.at(0)) / 2, (pt-a.at(1) + pt-b.at(1)) / 2)

#let khoang-cach(pt-a, pt-b) = calc.sqrt(
  calc.pow(pt-b.at(0) - pt-a.at(0), 2) + calc.pow(pt-b.at(1) - pt-a.at(1), 2)
)

// Điểm chia: A + t*(B - A).
/// TRẢ VỀ điểm M trên đường AB với AM/AB = t (t = 0.5 là trung điểm,
/// t > 1 là kéo dài quá B, t < 0 là ngược về phía A).
#let chia(pt-a, pt-b, t) = (
  pt-a.at(0) + t * (pt-b.at(0) - pt-a.at(0)),
  pt-a.at(1) + t * (pt-b.at(1) - pt-a.at(1)),
)

// Chân đường vuông góc hạ từ P xuống đường thẳng AB.
/// TRẢ VỀ hình chiếu vuông góc của P lên đường thẳng AB (chân đường cao).
#let hinh-chieu(pt-p, pt-a, pt-b) = {
  let ux = pt-b.at(0) - pt-a.at(0)
  let uy = pt-b.at(1) - pt-a.at(1)
  let t = ((pt-p.at(0) - pt-a.at(0)) * ux + (pt-p.at(1) - pt-a.at(1)) * uy) / (ux * ux + uy * uy)
  (pt-a.at(0) + t * ux, pt-a.at(1) + t * uy)
}

// ---------- Cửa sổ khung vừa khít hình (TRẢ GIÁ TRỊ, không vẽ) ----------
// Gom mọi điểm mà một đối tượng chiếm chỗ (nội bộ của khung-vua).
#let nb-diem-cua(m) = {
  if type(m) != array or m.len() == 0 { return () }
  let so = (int, float)
  if m.len() == 2 and type(m.at(0)) in so and type(m.at(1)) in so {
    (m,)                                   // một ĐIỂM (x, y)
  } else if m.len() == 2 and type(m.at(0)) == array and type(m.at(1)) in so {
    let (pt-o, r) = m                         // một ĐƯỜNG TRÒN (tâm, bán kính)
    (
      (pt-o.at(0) - r, pt-o.at(1)), (pt-o.at(0) + r, pt-o.at(1)),
      (pt-o.at(0), pt-o.at(1) - r), (pt-o.at(0), pt-o.at(1) + r),
    )
  } else {
    let ds = ()
    for x in m { ds += nb-diem-cua(x) }      // mảng điểm / mảng lồng nhau
    ds
  }
}

// Cửa sổ toạ độ vừa khít các đối tượng truyền vào — để hình KHÔNG tràn ra
// ngoài khung. Mỗi đối số là một ĐIỂM (x, y), một ĐƯỜNG TRÒN (tâm, bán kính),
// hoặc một MẢNG gồm các thứ đó.
//   #hinh(w: 5cm, ..khung-vua((A, B, C), (O, R)), ctx => { ... })
// le: chừa lề quanh hình, tính theo TỈ LỆ cạnh lớn của hình (0.12 = 12%).
/// TRẢ VỀ cửa sổ `(xmin:, xmax:, ymin:, ymax:)` vừa khít các điểm/đường tròn
/// truyền vào, để rải thẳng vào `#hinh`:
/// `#hinh(w: 5cm, ..khung-vua((A, B, C), (O, R)), ctx => { … })`.
#let khung-vua(..muc, le: 0.12) = {
  let ds = ()
  for m in muc.pos() { ds += nb-diem-cua(m) }
  if ds.len() == 0 { return (xmin: -5, xmax: 5, ymin: -4, ymax: 4) }
  let xs = ds.map(pt-p => pt-p.at(0))
  let ys = ds.map(pt-p => pt-p.at(1))
  let (x1, x2) = (calc.min(..xs), calc.max(..xs))
  let (y1, y2) = (calc.min(..ys), calc.max(..ys))
  let d = calc.max(x2 - x1, y2 - y1, 0.001)
  let m = d * le
  (xmin: x1 - m, xmax: x2 + m, ymin: y1 - m, ymax: y2 + m)
}

// Tâm đường tròn ngoại tiếp tam giác ABC.
#let tam-ngoai-tiep(pt-a, pt-b, pt-c) = {
  let d = 2 * (pt-a.at(0) * (pt-b.at(1) - pt-c.at(1)) + pt-b.at(0) * (pt-c.at(1) - pt-a.at(1)) + pt-c.at(0) * (pt-a.at(1) - pt-b.at(1)))
  let a2 = pt-a.at(0) * pt-a.at(0) + pt-a.at(1) * pt-a.at(1)
  let b2 = pt-b.at(0) * pt-b.at(0) + pt-b.at(1) * pt-b.at(1)
  let c2 = pt-c.at(0) * pt-c.at(0) + pt-c.at(1) * pt-c.at(1)
  (
    (a2 * (pt-b.at(1) - pt-c.at(1)) + b2 * (pt-c.at(1) - pt-a.at(1)) + c2 * (pt-a.at(1) - pt-b.at(1))) / d,
    (a2 * (pt-c.at(0) - pt-b.at(0)) + b2 * (pt-a.at(0) - pt-c.at(0)) + c2 * (pt-b.at(0) - pt-a.at(0))) / d,
  )
}

// Đường tròn ĐI QUA một dãy điểm — dùng cho đường tròn ngoại tiếp ĐA GIÁC.
// 3 điểm: đúng bằng đường tròn ngoại tiếp tam giác. Nhiều hơn 3: khớp theo
// bình phương bé nhất (đa giác NỘI TIẾP ĐƯỢC vẫn cho đúng đường tròn của nó,
// đa giác vẽ hơi lệch thì cho đường tròn sát nhất — không lệch hẳn về 3 đỉnh
// đầu như khi chỉ lấy 3 điểm).
// TRẢ VỀ (tâm, bán kính).
#let tron-qua-diem(ds) = {
  let n = ds.len()
  if n < 3 { panic("tron-qua-diem: cần ít nhất 3 điểm") }
  let xm = ds.map(pt-p => pt-p.at(0)).sum() / n
  let ym = ds.map(pt-p => pt-p.at(1)).sum() / n
  let us = ds.map(pt-p => pt-p.at(0) - xm)
  let vs = ds.map(pt-p => pt-p.at(1) - ym)
  let s(f) = range(n).map(i => f(us.at(i), vs.at(i))).sum()
  let suu = s((u, v) => u * u)
  let svv = s((u, v) => v * v)
  let suv = s((u, v) => u * v)
  let a1 = (s((u, v) => u * u * u) + s((u, v) => u * v * v)) / 2
  let a2 = (s((u, v) => v * v * v) + s((u, v) => v * u * u)) / 2
  let d = suu * svv - suv * suv
  if calc.abs(d) < 1e-12 { panic("tron-qua-diem: các điểm thẳng hàng") }
  let uc = (a1 * svv - a2 * suv) / d
  let vc = (a2 * suu - a1 * suv) / d
  (
    (xm + uc, ym + vc),
    calc.sqrt(uc * uc + vc * vc + (suu + svv) / n),
  )
}

// Tâm đường tròn nội tiếp + bán kính: trả về (I, r).
#let tam-noi-tiep(pt-a, pt-b, pt-c) = {
  let a = khoang-cach(pt-b, pt-c)
  let b = khoang-cach(pt-c, pt-a)
  let c = khoang-cach(pt-a, pt-b)
  let p = a + b + c
  let I = (
    (a * pt-a.at(0) + b * pt-b.at(0) + c * pt-c.at(0)) / p,
    (a * pt-a.at(1) + b * pt-b.at(1) + c * pt-c.at(1)) / p,
  )
  let s = p / 2
  let r = calc.sqrt((s - a) * (s - b) * (s - c) / s)
  (I, r)
}

// Trực tâm tam giác ABC (giao ba đường cao).
// Dùng hệ thức Euler: vec(OH) = vec(OA) + vec(OB) + vec(OC) => H = A + B + C - 2O.
#let truc-tam(pt-a, pt-b, pt-c) = {
  let pt-o = tam-ngoai-tiep(pt-a, pt-b, pt-c)
  (
    pt-a.at(0) + pt-b.at(0) + pt-c.at(0) - 2 * pt-o.at(0),
    pt-a.at(1) + pt-b.at(1) + pt-c.at(1) - 2 * pt-o.at(1),
  )
}

// Tâm bàng tiếp + bán kính đường tròn bàng tiếp TRONG GÓC A
// (tiếp xúc cạnh BC và phần kéo dài của AB, AC): trả về (J, r).
//   J_A = (-a*A + b*B + c*C) / (-a + b + c),  r_A = S / (p - a)
// Muốn tâm bàng tiếp trong góc B thì gọi tam-bang-tiep(B, C, A).
#let tam-bang-tiep(pt-a, pt-b, pt-c) = {
  let a = khoang-cach(pt-b, pt-c)
  let b = khoang-cach(pt-c, pt-a)
  let c = khoang-cach(pt-a, pt-b)
  let t = -a + b + c
  let J = (
    (-a * pt-a.at(0) + b * pt-b.at(0) + c * pt-c.at(0)) / t,
    (-a * pt-a.at(1) + b * pt-b.at(1) + c * pt-c.at(1)) / t,
  )
  let s = (a + b + c) / 2
  let S = calc.sqrt(s * (s - a) * (s - b) * (s - c))
  (J, S / (s - a))
}

// Hàm bậc nhất y = f(x) của đường thẳng qua 2 điểm A, B (AB không thẳng đứng)
// — dùng ghép với giao-ham để tìm giao đường thẳng với đường cong.
#let ham-qua-2-diem(pt-a, pt-b) = {
  let a = (pt-b.at(1) - pt-a.at(1)) / (pt-b.at(0) - pt-a.at(0))
  x => pt-a.at(1) + a * (x - pt-a.at(0))
}

// Giao điểm của 2 đồ thị y = f(x) và y = g(x) trên [tu, den]:
// quét n mẫu tìm chỗ f − g đổi dấu rồi chia đôi 40 lần (chính xác ~1e-12).
// Trả về MẢNG các điểm (x, f(x)) theo x tăng dần (rỗng nếu không cắt).
// Giao đường thẳng AB với đường cong f: giao-ham(f, ham-qua-2-diem(A, B), ...);
// đường thẳng ĐỨNG x = k thì giao là (k, f(k)) — không cần hàm này.
//
// CÁCH GỌI (hàm này chỉ TÍNH, không vẽ — không cần ctx):
//   giao-ham(f, g, -3, 2)              // cận positional
//   giao-ham(f, g, tu: -3, den: 2)     // hoặc cận đặt tên (như ve-ham)
//   for P in giao-ham(f, g, -3, 2) { diem(ctx, P, mau: red) }
// Lỡ truyền ctx ở đầu (giao-ham(ctx, f, g, ...)) thì tự bỏ qua, không lỗi.
// Chỗ f, g "nhảy" qua tiệm cận đứng cũng đổi dấu — các điểm giả đó bị LOẠI
// (kiểm tra lại |f − g| tại nghiệm), nên quét qua tiệm cận vẫn an toàn.
#let giao-ham(..thamso, tu: auto, den: auto, n: 200) = {
  let p = thamso.pos()
  // bỏ qua ctx nếu lỡ truyền vào (ctx là dictionary, f/g là hàm)
  if p.len() > 0 and type(p.at(0)) == dictionary { p = p.slice(1) }
  let f = p.at(0)
  let g = p.at(1)
  let tu = if p.len() > 2 { p.at(2) } else { tu }
  let den = if p.len() > 3 { p.at(3) } else { den }
  let h = x => f(x) - g(x)
  let kq = ()
  // lệch mẫu một lượng cực nhỏ để không rơi ĐÚNG vào điểm hàm không xác định
  // (vd x = −1 của (x+2)/(x+1) — Typst báo lỗi "cannot divide by zero")
  let le = 0.0000001
  for i in range(n) {
    let x1 = tu + (den - tu) * (i + le) / n
    let x2 = tu + (den - tu) * (i + 1 + le) / n
    let (y1, y2) = (h(x1), h(x2))
    if y1 * y2 <= 0 and (y1 != 0 or y2 != 0) {
      let (lo, hi) = (x1, x2)
      for _ in range(40) {
        let m = (lo + hi) / 2
        if h(lo) * h(m) <= 0 { hi = m } else { lo = m }
      }
      let x = (lo + hi) / 2
      let y = f(x)
      // nghiệm THẬT: f(x) ≈ g(x); tiệm cận đứng cho |f − g| rất lớn -> bỏ
      let that = calc.abs(h(x)) < 0.000001 * calc.max(1, calc.abs(y))
      if that and (kq.len() == 0 or x - kq.last().at(0) > (den - tu) / n * 0.5) {
        kq.push((x, y))
      }
    }
  }
  kq
}

// Hai tiếp điểm của tiếp tuyến kẻ từ điểm M ngoài đường tròn (O; r).
#let tiep-diem(pt-o, r, pt-m) = {
  let d = khoang-cach(pt-o, pt-m)
  let a = r * r / d               // khoảng cách từ O đến hình chiếu tiếp điểm trên OM
  let hcao = r * calc.sqrt(d * d - r * r) / d
  let ux = (pt-m.at(0) - pt-o.at(0)) / d
  let uy = (pt-m.at(1) - pt-o.at(1)) / d
  let H = (pt-o.at(0) + a * ux, pt-o.at(1) + a * uy)
  (
    (H.at(0) - hcao * uy, H.at(1) + hcao * ux),
    (H.at(0) + hcao * uy, H.at(1) - hcao * ux),
  )
}

// ---------- Lấy mẫu hàm số ----------
#let lay-mau(f, a, b, n: 100) = range(n + 1).map(i => {
  let x = a + (b - a) * (i / n)
  (x, f(x))
})

/// Lấy mẫu một đường tham số `P(t) = (x(t), y(t))`, trả mảng `n+1` điểm.
#let lay-mau-tham-so(pt-p, tu, den, n: 100) = range(n + 1).map(i => {
  let t = tu + (den - tu) * (i / n)
  pt-p(t)
})

/// Vẽ đường tham số, tự tách phần nằm ngoài cửa sổ như `ve-ham`.
#let ve-tham-so(
  ctx, pt-p, tu, den,
  n: 160, mau: blue, day: 1.3pt, dut: false,
  mui-ten-dau: none, mui-ten-cuoi: none,
) = {
  let le-x = (ctx.xmax - ctx.xmin) * 0.02
  let le-y = (ctx.ymax - ctx.ymin) * 0.02
  let nhanh = ()
  let hien-tai = ()
  for p in lay-mau-tham-so(pt-p, tu, den, n: n) {
    let hop = type(p) == array and p.len() == 2
    if (hop
      and p.at(0) >= ctx.xmin - le-x
      and p.at(0) <= ctx.xmax + le-x
      and p.at(1) >= ctx.ymin - le-y
      and p.at(1) <= ctx.ymax + le-y
    ) {
      hien-tai.push(p)
    } else {
      if hien-tai.len() > 1 { nhanh.push(hien-tai) }
      hien-tai = ()
    }
  }
  if hien-tai.len() > 1 { nhanh.push(hien-tai) }
  for (i, nh) in nhanh.enumerate() {
    duong-path(
      ctx, ..nh, mau: mau, day: day, dut: dut,
      mui-ten-dau: if i == 0 { mui-ten-dau } else { none },
      mui-ten-cuoi: if i == nhanh.len() - 1 { mui-ten-cuoi } else { none },
    )
  }
}

/// Vẽ đường cực `r(theta)`, tâm mặc định O. `r` là hàm của góc hoặc bán kính số.
#let ve-cuc(
  ctx, r, tu: 0deg, den: 360deg, tam: (0, 0),
  n: 180, mau: blue, day: 1.3pt, dut: false,
  mui-ten-dau: none, mui-ten-cuoi: none,
) = ve-tham-so(
  ctx,
  t => toa-cuc(tam, if type(r) == function { r(t) } else { r }, t),
  tu, den, n: n, mau: mau, day: day, dut: dut,
  mui-ten-dau: mui-ten-dau, mui-ten-cuoi: mui-ten-cuoi,
)

/// Giao của hai đường tham số `P(t)`, `Q(u)`, xấp xỉ bằng giao các đoạn lấy
/// mẫu. Phù hợp cho đường trơn; tăng `n` khi cong mạnh hoặc giao điểm quá gần.
#let giao-duong-cong(pt-p, tu-p, den-p, pt-q, tu-q, den-q, n: 180, eps: 0.0001) = {
  let pt-a = lay-mau-tham-so(pt-p, tu-p, den-p, n: n)
  let pt-b = lay-mau-tham-so(pt-q, tu-q, den-q, n: n)
  let kq = ()
  for i in range(pt-a.len() - 1) {
    let p = pt-a.at(i)
    let p2 = pt-a.at(i + 1)
    let rx = p2.at(0) - p.at(0)
    let ry = p2.at(1) - p.at(1)
    for j in range(pt-b.len() - 1) {
      let q = pt-b.at(j)
      let q2 = pt-b.at(j + 1)
      // Bỏ nhanh hai hộp bao không giao nhau.
      if (
        calc.max(p.at(0), p2.at(0)) + eps < calc.min(q.at(0), q2.at(0))
        or calc.max(q.at(0), q2.at(0)) + eps < calc.min(p.at(0), p2.at(0))
        or calc.max(p.at(1), p2.at(1)) + eps < calc.min(q.at(1), q2.at(1))
        or calc.max(q.at(1), q2.at(1)) + eps < calc.min(p.at(1), p2.at(1))
      ) {
        continue
      }
      let sx = q2.at(0) - q.at(0)
      let sy = q2.at(1) - q.at(1)
      let det = rx * sy - ry * sx
      if calc.abs(det) <= 0.000000001 { continue }
      let qpx = q.at(0) - p.at(0)
      let qpy = q.at(1) - p.at(1)
      let t = (qpx * sy - qpy * sx) / det
      let u = (qpx * ry - qpy * rx) / det
      if t >= -eps and t <= 1 + eps and u >= -eps and u <= 1 + eps {
        let X = (p.at(0) + t * rx, p.at(1) + t * ry)
        if not kq.any(Y => khoang-cach(X, Y) <= eps * 10) { kq.push(X) }
      }
    }
  }
  kq
}

// Vẽ đồ thị hàm f trên [tu, den]; tự tách nhánh khi ra ngoài cửa sổ y
// (dùng được cho hàm có tiệm cận đứng như 1/x, tan x).
#let ve-ham(
  ctx, f,
  tu: auto, den: auto,
  n: 150, mau: blue, day: 1.3pt, dut: false,
) = {
  let a = if tu == auto { ctx.xmin } else { tu }
  let b = if den == auto { ctx.xmax } else { den }
  let le-y = (ctx.ymax - ctx.ymin) * 0.02
  let nhanh = ()
  let hien-tai = ()
  for p in lay-mau(f, a, b, n: n) {
    if p.at(1) >= ctx.ymin - le-y and p.at(1) <= ctx.ymax + le-y {
      hien-tai.push(p)
    } else {
      if hien-tai.len() > 1 { nhanh.push(hien-tai) }
      hien-tai = ()
    }
  }
  if hien-tai.len() > 1 { nhanh.push(hien-tai) }
  for nh in nhanh {
    duong-cong(ctx, nh, mau: mau, day: day, dut: dut)
  }
}

// Tô miền giữa đồ thị f và trục hoành trên [a, b] (mau nên có độ trong suốt).
#let to-vung(ctx, f, a, b, mau: rgb(30, 100, 200, 60), n: 80) = {
  let pts = lay-mau(f, a, b, n: n)
  da-giac-pt(((a, 0), ..pts, (b, 0)).map(pt-p => toa-pt(ctx, pt-p)), to: mau)
}

// Tô miền giữa HAI đồ thị f và g trên [a, b] (mau nên có độ trong suốt).
#let to-vung-2-ham(ctx, f, g, a, b, mau: rgb(30, 100, 200, 60), n: 80) = {
  let tren = lay-mau(f, a, b, n: n)
  let duoi = lay-mau(g, a, b, n: n).rev()
  da-giac-pt((tren + duoi).map(pt-p => toa-pt(ctx, pt-p)), to: mau)
}

// ---------- Gạch chéo (miền loại bỏ của BPT, vùng cấm...) ----------
// Toạ độ trang (pt) -> toạ độ toán (nghịch đảo của toa-pt).
#let toa-nguoc(ctx, p) = (
  ctx.xmin + p.at(0) / ctx.sx.pt(),
  ctx.ymax - p.at(1) / ctx.sy.pt(),
)

// Gạch chéo một đa giác LỒI cho trước bằng các đoạn song song.
// pts: toạ độ pt. goc: hướng vạch gạch. buoc: khoảng cách 2 vạch.
#let nb-gach-loi-pt(pts, goc: 45deg, buoc: 6.5pt, mau: red, day: 0.55pt) = {
  if pts.len() < 3 { return }
  let d = (calc.cos(goc), -calc.sin(goc))     // trục y trang hướng xuống
  let nv = (-d.at(1), d.at(0))
  let ts = pts.map(p => p.at(0) * nv.at(0) + p.at(1) * nv.at(1))
  let t = calc.min(..ts) + buoc.pt() / 2
  let t1 = calc.max(..ts)
  while t < t1 {
    // giao của đường {X · nv = t} với từng cạnh đa giác
    let gd = ()
    for i in range(pts.len()) {
      let pt-p = pts.at(i)
      let pt-q = pts.at(calc.rem(i + 1, pts.len()))
      let a1 = pt-p.at(0) * nv.at(0) + pt-p.at(1) * nv.at(1)
      let a2 = pt-q.at(0) * nv.at(0) + pt-q.at(1) * nv.at(1)
      if calc.abs(a2 - a1) > 0.000001 {
        let s = (t - a1) / (a2 - a1)
        if s >= 0 and s < 1 {
          gd.push((pt-p.at(0) + s * (pt-q.at(0) - pt-p.at(0)), pt-p.at(1) + s * (pt-q.at(1) - pt-p.at(1))))
        }
      }
    }
    let gd = gd.sorted(key: p => p.at(0) * d.at(0) + p.at(1) * d.at(1))
    let i = 0
    while i + 1 < gd.len() {
      doan-pt(gd.at(i), gd.at(i + 1), mau: mau, day: day)
      i = i + 2
    }
    t = t + buoc.pt()
  }
}

// Gạch chéo đa giác lồi theo toạ độ TOÁN.
#let gach-mien(ctx, cac-dinh, goc: 45deg, buoc: 6.5pt, mau: red, day: 0.55pt) = {
  nb-gach-loi-pt(cac-dinh.map(pt-p => toa-pt(ctx, pt-p)), goc: goc, buoc: buoc, mau: mau, day: day)
}

// Cắt đa giác bởi nửa mặt phẳng a*x + b*y <= c (Sutherland–Hodgman, toạ độ toán).
#let cat-nua-mp(pts, a, b, c) = {
  let kq = ()
  let n = pts.len()
  for i in range(n) {
    let pt-p = pts.at(i)
    let pt-q = pts.at(calc.rem(i + 1, n))
    let fp = a * pt-p.at(0) + b * pt-p.at(1) - c
    let fq = a * pt-q.at(0) + b * pt-q.at(1) - c
    if fp <= 0.000001 { kq.push(pt-p) }
    if fp * fq < 0 {
      let s = fp / (fp - fq)
      kq.push((pt-p.at(0) + s * (pt-q.at(0) - pt-p.at(0)), pt-p.at(1) + s * (pt-q.at(1) - pt-p.at(1))))
    }
  }
  kq
}

// Điểm P có thuộc hình tròn tâm O bán kính r không (toạ độ toán)?
#let trong-tron(pt-p, pt-o, r) = (
  calc.pow(pt-p.at(0) - pt-o.at(0), 2) + calc.pow(pt-p.at(1) - pt-o.at(1), 2) <= r * r
)

// Điểm P có thuộc hình elip tâm O, bán trục a (ngang), b (dọc) không?
// quay: cùng góc xoay với hàm vẽ elip(ctx, O, a, b, quay: ...).
#let trong-elip(pt-p, pt-o, a, b, quay: 0deg) = {
  let pt-q = if quay == 0deg { pt-p } else { quay-diem(pt-p, pt-o, -quay) }
  calc.pow((pt-q.at(0) - pt-o.at(0)) / a, 2) + calc.pow((pt-q.at(1) - pt-o.at(1)) / b, 2) <= 1
}

// ---------- Miền hình học ĐẶT TÊN (khai báo MỘT lần, vẽ + gạch dùng chung) ----------
//   let A = mien-tron((-0.5, 0.3), 0.9)      // đổi bán kính MỘT chỗ duy nhất
//   ve-mien(ctx, A)                          // vẽ biên
//   gach-vung(ctx, giao(A, B, bu(C)))        // gạch (A ∩ B) \ C — tự khớp
#let mien-tron(pt-o, r) = (kieu: "tron", O: pt-o, r: r)
#let mien-elip(pt-o, a, b, quay: 0deg) = (kieu: "elip", O: pt-o, a: a, b: b, quay: quay)

// Điểm P có thuộc miền m không? m là mien-tron/mien-elip HOẶC hàm P => bool.
#let trong(pt-p, m) = {
  if type(m) == function { m(pt-p) } else if m.kieu == "tron" {
    trong-tron(pt-p, m.O, m.r)
  } else {
    trong-elip(pt-p, m.O, m.a, m.b, quay: m.quay)
  }
}

// Phép tập hợp trên miền: giao ∩, hợp ∪, bù (phần ngoài) — lồng nhau tuỳ ý:
//   giao(A, hop(B, C)), giao(A, B, bu(C)), ...  Kết quả dùng thẳng cho gach-vung.
#let giao(..ms) = pt-p => ms.pos().all(m => trong(pt-p, m))
#let hop(..ms) = pt-p => ms.pos().any(m => trong(pt-p, m))
#let bu(m) = pt-p => not trong(pt-p, m)

// Vẽ biên miền (đường tròn/elip tương ứng với khai báo).
#let ve-mien(ctx, m, mau: black, day: 1pt, dut: false, to: none) = {
  if m.kieu == "tron" {
    duong-tron(ctx, m.O, m.r, mau: mau, day: day, dut: dut, to: to)
  } else {
    elip(ctx, m.O, m.a, m.b, quay: m.quay, mau: mau, day: day, dut: dut, to: to)
  }
}

// Gạch chéo MIỀN BẤT KÌ (biên cong tuỳ ý).
// kiem: miền đặt tên/tổ hợp giao-hop-bu (khuyên dùng) HOẶC hàm P => true/false:
//   gach-vung(ctx, giao(A, B, bu(C)))
//   gach-vung(ctx, P => trong(P, A) and P.at(1) > 0)
// goc: hướng vạch; buoc: khoảng cách 2 vạch; n: số mẫu mỗi vạch (biên càng mịn).
#let gach-vung(ctx, kiem, goc: 45deg, buoc: 6.5pt, mau: red, day: 0.55pt, n: 180) = {
  let W = ctx.w.pt()
  let H = ctx.h.pt()
  let u = (calc.cos(goc), -calc.sin(goc))   // hướng vạch trên trang (y trang hướng xuống)
  let v = (-u.at(1), u.at(0))               // pháp tuyến đơn vị
  let b = buoc.pt()
  let cac-goc = ((0, 0), (W, 0), (0, H), (W, H))
  let ds = cac-goc.map(p => p.at(0) * v.at(0) + p.at(1) * v.at(1))
  let ts = cac-goc.map(p => p.at(0) * u.at(0) + p.at(1) * u.at(1))
  let dmin = calc.min(..ds)
  let dmax = calc.max(..ds)
  let tmin = calc.min(..ts)
  let tmax = calc.max(..ts)
  for i in range(calc.floor((dmax - dmin) / b) + 1) {
    let d = dmin + i * b
    let dau = none
    let truoc = none
    for j in range(n + 1) {
      let t = tmin + (tmax - tmin) * j / n
      let p = (d * v.at(0) + t * u.at(0), d * v.at(1) + t * u.at(1))
      let thuoc = (
        p.at(0) >= 0 and p.at(0) <= W and p.at(1) >= 0 and p.at(1) <= H
          and trong(toa-nguoc(ctx, p), kiem)
      )
      if thuoc and dau == none { dau = p }
      if not thuoc and dau != none {
        doan-pt(dau, truoc, mau: mau, day: day)
        dau = none
      }
      truoc = p
    }
    if dau != none { doan-pt(dau, truoc, mau: mau, day: day) }
  }
}

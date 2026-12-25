// =====================================================================
// cau-hoi.typ — CÂU HỎI THEO ĐỊNH DẠNG ĐỀ THI 2025
//   #cau-mc(...)    Trắc nghiệm nhiều phương án (tự chia cột theo độ dài)
//   #cau-tf(...)    Đúng — Sai 4 ý (tuỳ chọn ô tick sát lề phải)
//   #cau-sa(...)    Trả lời ngắn
//   #cau-nc(...)    Nối cột (ghép ý với kết quả)
//   #cau-tl(...)    Tự luận
//   #cau-hd(...)    Hoạt động (thẻ "HĐN", bộ đếm riêng, hình thức như TL)
//   #cau-lt(...)    Luyện tập (thẻ "Luyện tập N", chung bộ đếm với khung
//                   #luyen-tap của slide.typ)
//   #cau-vdtt(...)  Vận dụng thực tế (thẻ "Vận dụng N", bộ đếm riêng)
//
// Số câu tự đánh liên tục cho 4 dạng MC/TF/SA/TL; HĐ, Luyện tập, Vận dụng
// mỗi loại có bộ đếm riêng (không đổi qua bước hoạt hình).
// CÔNG TẮC ĐÁP ÁN: #bat-dap-an() / #tat-dap-an()
// KIỂU TIỀN TỐ (thẻ "Câu X", "A.", "a)"): #kieu-cau-hoi(mau: ..., hinh: ...)
//   hinh: "bo-tron" (mặc định) | "chu-nhat" | "luc-giac" | "khong-to"
//   ("khong-to" = không tô nền, chỉ viền + chữ màu — in không bị đen;
//    riêng hồ sơ dethi: bỏ cả viền — "Câu 1." / "A." đậm cùng màu)
//   hien-o: false = ẩn ô tick Đ/S (ds) + ô điền "Trả lời" (tln) toàn bài.
//   cho-trong: false = bỏ toàn bộ khoảng làm bài `cho-trong:` trong đề.
//   -> đổi MỘT LẦN, đồng bộ toàn bài.
// CHỪA CHỖ TL (bản in): #trong-tl(cao: 5cm) / #khong-trong-tl()
// =====================================================================
#import "ve.typ": nb-ti-le-hinh
#import "slide.typ": _buoc-ht, _bd-cau, _bd-vd, _bd-hd, _bd-lt, _bd-vdtt, _bd-pp, _bd-tat-ca, _so-moi, _ho-so, nb-la-sach, nb-he-so-gian, nb-cao-that, nb-nhan

#let nb-hien-da = state("ch-hien-da", false)

// Điều kiện hiện đáp án: công tắc bật + (nếu có lo-da) đã đến bước lo-da.
#let nb-da-hien(lo-da) = nb-hien-da.get() and (lo-da == none or _buoc-ht.get() >= lo-da)

#let bat-dap-an() = nb-hien-da.update(true)
#let tat-dap-an() = nb-hien-da.update(false)
// Đặt lại số thứ tự — MỖI thể loại có bộ đếm & hàm đặt lại RIÊNG:
//   #dat-lai-cau()       -> chỉ nhóm "Câu" (tn/ds/tln/tl); KHÔNG đụng vd/hd/lt/vdtt
//   #dat-lai-cau-vd()    -> Ví dụ            #dat-lai-cau-hd()   -> Hoạt động
//   #dat-lai-cau-lt()    -> Luyện tập        #dat-lai-cau-vdtt() -> Vận dụng thực tế
//   #dat-lai-cau-pp()    -> Phương pháp (khung #phuong-phap)
//   #dat-lai-cau-tat-ca()-> đặt lại CẢ 6 nhóm cùng lúc (hành vi cũ của dat-lai-cau)
// Không tham số hoặc `(0)` -> đánh lại từ 1; `(3)` -> đánh tiếp từ 4; ...
#let nb-dat-lai-bd(bd, n) = {
  bd.goc.update(n)
  bd.cnt.update(0)
}
#let dat-lai-cau(..so) = nb-dat-lai-bd(_bd-cau, so.pos().at(0, default: 0))
#let dat-lai-cau-vd(..so) = nb-dat-lai-bd(_bd-vd, so.pos().at(0, default: 0))
#let dat-lai-cau-hd(..so) = nb-dat-lai-bd(_bd-hd, so.pos().at(0, default: 0))
#let dat-lai-cau-lt(..so) = nb-dat-lai-bd(_bd-lt, so.pos().at(0, default: 0))
#let dat-lai-cau-vdtt(..so) = nb-dat-lai-bd(_bd-vdtt, so.pos().at(0, default: 0))
#let dat-lai-cau-pp(..so) = nb-dat-lai-bd(_bd-pp, so.pos().at(0, default: 0))
#let dat-lai-cau-tat-ca(..so) = {
  let n = so.pos().at(0, default: 0)
  for bd in _bd-tat-ca { nb-dat-lai-bd(bd, n) }
}

// ---------- Chừa chỗ trống sau câu TL/HĐ/LT/VDTT (chỉ ở BẢN IN, khi ẩn đáp án) ----------
// Đổi ĐỒNG BỘ toàn bài, hai tuỳ chọn:
//   #trong-tl(cao: 5cm)  -> CHỪA chỗ làm bài sau mỗi câu:
//        • câu có đặt cho-trong: dùng đúng cho-trong đó;
//        • câu KHÔNG đặt cho-trong: chừa mặc định `cao`.
//   #khong-trong-tl()    -> KHÔNG chừa chỗ (bỏ qua cả cho-trong) — in gọn.
// Mặc định (bat: true, cao: 0pt): giữ nguyên hành vi cũ — chỉ chừa đúng
// theo cho-trong của từng câu. Ở beamer/loigiai (hiện đáp án) tuỳ chọn này
// không tác dụng vì chỗ đó dành cho lời giải.
#let nb-trong-tl = state("ch-trong-tl", (bat: true, cao: 0pt))
#let trong-tl(cao: 5cm) = nb-trong-tl.update((bat: true, cao: cao))
#let khong-trong-tl() = nb-trong-tl.update(k => (bat: false, cao: k.cao))

#let nb-xanh = rgb("#0f4c81")
#let nb-luc = rgb("#1e8449")
#let nb-do = rgb("#a93226")

// ---------- ĐÁNH DẤU ĐÁP ÁN ĐÚNG NGAY TRONG DANH SÁCH ----------
// Bọc phương án/phát biểu ĐÚNG bằng True(...) — đáp án đi kèm nội dung nên
// hoán vị/xáo trộn thoải mái, không lệch:
//   #tn([...], ([$A$], True([$B$]), [$C$], [$D$]))          -> đáp án B
//   #ds([...], ([a sai], True([b đúng]), True([c]), [d]))   -> (S, Đ, Đ, S)
// (bí danh tiếng Việt: Dung)
//
// LỜI GIẢI GẮN LIỀN TỪNG Ý (#ds) — cần khi công cụ trộn HOÁN VỊ các ý:
// khối lời giải viết cứng "a) … b) …" sẽ sai sau khi xáo, nên đặt lời giải
// ngay cạnh ý bằng `giai:`; lib tự đánh lại nhãn theo thứ tự SAU hoán vị.
//   #ds([Cho $y = x^3 - 3x$.], (
//     True([$y' = 3x^2 - 3$],  giai: [Đạo hàm của $x^n$ là $n x^(n-1)$.]),
//     False([Hàm số không có cực trị], giai: [$y' = 0$ có hai nghiệm phân biệt.]),
//     [Ý sai, không cần giải riêng — viết trần như cũ],
//   ))
// `loi-giai:` chung vẫn dùng được — in TRƯỚC phần giải theo ý (phần dẫn nhập).
#let True(nd, giai: none) = (bg-dung: true, nd: nd, giai: giai)
#let Dung = True
#let False(nd, giai: none) = (bg-dung: false, nd: nd, giai: giai)
#let nb-la-y(x) = type(x) == dictionary and "nd" in x
#let nb-la-true(x) = type(x) == dictionary and x.at("bg-dung", default: false)
#let nb-bo-true(x) = if nb-la-y(x) { x.nd } else { x }
#let nb-giai-y(x) = if nb-la-y(x) { x.at("giai", default: none) } else { none }

// Tách danh sách có True(...)/False(...): trả (ds: nội dung thuần,
// dung: mảng bool, giai: mảng lời giải từng ý — none nếu không khai).
#let nb-tach-true(ds) = (
  ds: ds.map(nb-bo-true),
  dung: ds.map(nb-la-true),
  giai: ds.map(nb-giai-y),
)

// ---------- TỰ THÊM DẤU CHẤM CUỐI PHƯƠNG ÁN / PHÁT BIỂU ----------
// Phương án của #tn và ý của #ds là một CÂU, đúng chính tả phải kết bằng "."
// Bộ dò dưới đây duyệt NGƯỢC cây nội dung tìm ký tự có nghĩa cuối cùng:
//   • đã có . ! ? … : ; (hoặc dấu đóng ngoặc kép/ngoặc sau chúng) -> giữ nguyên
//   • kết thúc bằng khối (danh sách, bảng, hình, xuống dòng...)   -> BỎ QUA
//   • còn lại (chữ, số, công thức toán, dấu ngoặc)                -> thêm "."
// Tắt toàn bài: #kieu-cau-hoi(cham-cuoi: false); tắt một câu: `cham: false`.
#let nb-dau-ket = (".", "!", "?", "…", ":", ";", "。", "！", "？")
// Dấu "vỏ" bọc ngoài dấu kết: "Anh ấy đi!" / (đúng.) — nhìn xuyên qua.
#let nb-dau-vo = ("\"", "'", "”", "’", "»", ")", "]", "}", "›")

// Các phần tử KHỐI: đứng cuối thì không thêm dấu chấm (chấm sẽ rơi xuống dòng).
// Lưu ý: trong markup, `- a` sinh thẳng `list.item` (chưa gom thành `list`).
#let nb-la-khoi(f) = (
  f == list or f == enum or f == terms or f == table or f == grid
    or f == list.item or f == enum.item or f == terms.item
    or f == figure or f == image or f == block or f == place
    or f == parbreak or f == linebreak or f == line or f == v or f == pagebreak
)
// Phần tử "khoảng trắng" của markup (bỏ qua khi dò ngược từ cuối).
#let nb-f-space = [ ].func()

// Đoạn văn bản có nghĩa CUỐI CÙNG (none = không tìm được: hình, công thức...).
#let nb-van-cuoi(c) = {
  if c == none { return none }
  let t = type(c)
  if t == int or t == float { return str(c) }
  if t == str {
    let s = c.trim()
    return if s == "" { none } else { s }
  }
  if t == array {
    for x in c.rev() {
      let r = nb-van-cuoi(x)
      if r != none { return r }
    }
    return none
  }
  if t != content { return none }
  if c.has("text") { return nb-van-cuoi(c.text) }
  if c.has("children") { return nb-van-cuoi(c.children) }
  if c.has("body") { return nb-van-cuoi(c.body) }
  none
}

// Phân loại phần tử có nghĩa CUỐI CÙNG:
//   1 = khối (danh sách/bảng/hình/ngắt dòng/công thức giữa dòng) -> KHÔNG chấm
//   0 = nội dung thường (chữ, số, công thức trong dòng)          -> chấm được
//  -1 = không có gì nhìn thấy (khoảng trắng, metadata, cập nhật trạng thái,
//       phần tử bọc rỗng) -> đi tiếp sang phần tử trước đó
#let nb-loai-cuoi(c) = {
  if c == none { return -1 }
  let t = type(c)
  if t == str { return if c.trim() == "" { -1 } else { 0 } }
  if t == int or t == float { return 0 }
  if t != content { return 0 }
  let f = c.func()
  if nb-la-khoi(f) { return 1 }
  if f == nb-f-space or f == metadata { return -1 }
  // công thức: TRÌNH BÀY GIỮA DÒNG ($ ... $) là khối; trong dòng luôn "thường"
  if f == math.equation {
    if c.at("block", default: false) { return 1 }
    return if nb-loai-cuoi(c.body) == 1 { 1 } else { 0 }
  }
  if c.has("text") { return if type(c.text) == str and c.text.trim() == "" { -1 } else { 0 } }
  if c.has("children") {
    for x in c.children.rev() {
      let r = nb-loai-cuoi(x)
      if r >= 0 { return r }
    }
    return -1
  }
  if c.has("body") { return nb-loai-cuoi(c.body) }
  if c.has("child") { return nb-loai-cuoi(c.child) }   // phần tử styled
  -1
}

// Thêm "." nếu thiếu (giữ nguyên nội dung gốc trong mọi trường hợp còn lại).
#let cham-cau(c) = {
  if c == none or c == [] { return c }
  if nb-loai-cuoi(c) != 0 { return c }   // kết bằng khối/hình hoặc rỗng -> bỏ qua
  let s = nb-van-cuoi(c)
  if s == none { return [#c#"."] }   // chỉ có công thức (vd $1/2$) -> vẫn chấm
  // bóc các dấu "vỏ" ngoài cùng: Đúng!" / (sai.) -> nhìn thấy ! và .
  let cl = s.clusters()
  let i = cl.len() - 1
  while i >= 0 and nb-dau-vo.contains(cl.at(i)) { i = i - 1 }
  if i >= 0 and nb-dau-ket.contains(cl.at(i)) { return c }
  [#c#"."]
}

// ---------- THU THẬP ĐÁP ÁN CHO BẢNG ĐÁP ÁN ----------
// Mỗi câu tn/ds/tln phát một metadata vô hình (nhãn <bg-da>). Hàm bang-dap-an
// (che-do.typ) query theo document-order rồi dựng bảng. loai ∈ "tn"/"ds"/"tln"/"nc":
//   tn  -> da = chữ cái đáp án đúng ("A".."F") hoặc none.
//   ds  -> da = mảng bool 4 ý (true = Đ, false = S).
//   tln -> da = đáp án (chuỗi/số/nội dung).
//   nc  -> da = mảng chữ cái theo thứ tự các ý cột trái.
// khoa: true -> câu này KHÔNG được hoán vị phương án/ý (công cụ trộn đọc cờ này).
#let nb-ghi-da(loai, da, khoa: false) = context {
  // Ở beamer, thân một slide được dựng lại ở từng bước hoạt hình. Ghi kèm
  // số bước để #bang-dap-an chỉ lấy bản bước 1, tránh lặp cùng một câu.
  [#metadata((loai: loai, da: da, khoa: khoa, buoc: _buoc-ht.get())) <bg-da>]
}

// Chữ cái đáp án đúng của câu tn (ưu tiên True(...) trong danh sách; nếu không
// có thì lấy dap-an dạng chữ "B" cũ).
#let nb-chu-da-tn(phuong-an, dap-an) = {
  let vi = phuong-an.map(nb-la-true).position(d => d)
  if vi != none { ("A", "B", "C", "D", "E", "F").at(vi) } else { dap-an }
}

// ---------- Kiểu tiền tố (thẻ) — đồng bộ màu & hình dáng ----------
// hien-o: hiện ô tick Đ/S (câu ds có o-tick) và ô điền "Trả lời" (câu tln);
//         false = ẨN đồng bộ toàn bài (đề gọn, HS làm thẳng vào phiếu).
// om-hinh: chữ ÔM hình (phần dư tràn hết bề rộng dưới hình) — xem voi-hinh.
// eq-dong: ép công thức KHỐI ($ ... $ có khoảng trắng) trong phương án #tn /
//          ý #ds thành công thức TRONG DÒNG — xem `nb-ep-trong-dong`.
#let nb-kieu = state("ch-kieu", (
  mau: rgb("#0f4c81"), hinh: "bo-tron", hien-o: true,
  cham: true, om-hinh: true, eq-dong: true, cho-trong: true,
))

// Đổi kiểu ở bất kỳ đâu trong tài liệu:
//   #kieu-cau-hoi(mau: rgb("#e67e22"), hinh: "luc-giac", hien-o: false)
//   #kieu-cau-hoi(om-hinh: false)   // tắt chế độ chữ ôm hình từ đây trở đi
//   #kieu-cau-hoi(eq-trong-dong: false)  // giữ nguyên $ ... $ khối như cũ
//   #kieu-cau-hoi(cao-that: false)  // tắt cột chống chiều cao công thức
//   #kieu-cau-hoi(cho-trong: false) // bỏ mọi chỗ trống có kẻ chấm
// cao-that: công thức TRONG DÒNG có khai đúng chiều cao NÉT VẼ hay không
//   (xem `_chong-net` của slide.typ). Mặc định BẬT — đây là thứ chống dính chữ
//   ở phân số/căn thức mà `gian-dong` không với tới được.
#let kieu-cau-hoi(mau: auto, hinh: auto, hien-o: auto, cham-cuoi: auto,
  om-hinh: auto, eq-trong-dong: auto, cao-that: auto, cho-trong: auto,
  ti-le-hinh: auto) = {
  // ti-le-hinh: co/giãn MỌI `#hinh` từ chỗ đặt trở xuống (0.8 · 1.2 · 120%).
  if ti-le-hinh != auto { nb-ti-le-hinh.update(ti-le-hinh) }
  nb-kieu.update(k => (
    mau: if mau == auto { k.mau } else { mau },
    hinh: if hinh == auto { k.hinh } else { hinh },
    hien-o: if hien-o == auto { k.at("hien-o", default: true) } else { hien-o },
    cham: if cham-cuoi == auto { k.at("cham", default: true) } else { cham-cuoi },
    om-hinh: if om-hinh == auto { k.at("om-hinh", default: true) } else { om-hinh },
    eq-dong: if eq-trong-dong == auto { k.at("eq-dong", default: true) } else { eq-trong-dong },
    cho-trong: if cho-trong == auto { k.at("cho-trong", default: true) } else { cho-trong },
  ))
  // Cơ chế cao-that nằm ở state RIÊNG (slide.typ) vì bai-giang/de-toan phải
  // đọc được nó mà slide.typ thì không import được cau-hoi.typ.
  if cao-that != auto {
    nb-cao-that.update(c => (
      bat: cao-that,
      nguong: c.at("nguong", default: 1pt),
      them: c.at("them", default: 0pt),
      chia: c.at("chia", default: 0.5),
      hien: c.at("hien", default: false),
    ))
  }
}

// Ô tick/ô điền có được hiện không (đọc trong context).
#let nb-hien-o() = nb-kieu.get().at("hien-o", default: true)

// Chỉ chừa chỗ làm bài ở hồ sơ đề thi. Công tắc trong
// `kieu-cau-hoi` thắng mọi `cho-trong:` khai riêng khi đặt false.
#let nb-cho-trong-bat() = (
  _ho-so.get().ends-with("dethi") and nb-kieu.get().at("cho-trong", default: true)
)

// Tự thêm dấu chấm cuối phương án/ý hỏi không? (đọc trong context)
// cham: auto = theo cài đặt toàn bài; true/false = ép riêng câu này.
#let nb-cham-ds(ds, cham) = {
  let bat = if cham == auto { nb-kieu.get().at("cham", default: true) } else { cham }
  if bat { ds.map(cham-cau) } else { ds }
}

// Thẻ tiền tố: nền màu chủ đạo, chữ trắng; 4 chế độ.
//   "bo-tron" | "chu-nhat" | "luc-giac" : TÔ nền màu, chữ trắng.
//   "khong-to" : KHÔNG tô nền — viền mảnh + chữ màu chủ đạo, đậm;
//                in ấn không bị mảng đen (tiết kiệm mực).
//                RIÊNG hồ sơ dethi: bỏ luôn viền — chỉ chữ ĐẬM cùng màu
//                kèm dấu liền kề ("Câu 1.", "A." — ý ds: "a)") kiểu LaTeX;
//                dấu tuỳ chỉnh qua `duoi` (mặc định ".").
#let nb-the(nd, mau: auto, duoi: ".") = context {
  let k = nb-kieu.get()
  let m = if mau == auto { k.mau } else { mau }
  if k.hinh == "khong-to" and _ho-so.get() == "sachdethi" {
    text(fill: m, weight: "bold")[#nd#duoi]
  } else if k.hinh == "khong-to" {
    box(
      stroke: 0.8pt + m,
      radius: 3.5pt,
      inset: (x: 6pt, y: 2.5pt),
      baseline: 1%,
      text(fill: m, weight: "bold", size: 0.8em, nd),
    )
  } else {
    let nd2 = text(fill: white, weight: "bold", size: 0.8em, nd)
    if k.hinh == "luc-giac" {
      let s = measure(nd2)
      let w = s.width + 15pt
      let h = s.height + 5.5pt
      box(width: w, height: h, baseline: 1%, {
        place(polygon(
          fill: m,
          (h / 2, 0pt), (w - h / 2, 0pt), (w, h / 2),
          (w - h / 2, h), (h / 2, h), (0pt, h / 2),
        ))
        place(center + horizon, nd2)
      })
    } else {
      box(
        fill: m,
        radius: if k.hinh == "chu-nhat" { 0pt } else { 3.5pt },
        inset: (x: 6pt, y: 2.5pt),
        baseline: 1%,
        nd2,
      )
    }
  }
}

// "Câu N (x điểm)" — đầu mỗi câu hỏi.
// prefix: chữ trên thẻ ("Câu", "Bài", ...); num: auto = đếm tự động,
// hoặc số/chữ chỉ định (khi chỉ định, bộ đếm KHÔNG tăng).
#let nb-dau-cau(diem: none, prefix: auto, num: auto) = {
  let prefix = if prefix == auto { nb-nhan([Câu], [Question]) } else { prefix }
  let so = if num == auto { _so-moi(_bd-cau) } else { [#num] }
  nb-the([#prefix #so])
  if diem != none {
    context text(weight: "bold", fill: nb-kieu.get().mau, size: 0.86em)[ (#diem #nb-nhan([điểm], [points]))]
  }
  h(6pt)
}

// Chừa `lines` dòng trống làm bài (chỉ khi ẨN đáp án — bản in đề thi).
#let nb-chua-dong(lines, lo-da) = context {
  if lines > 0 and not nb-da-hien(lo-da) { v(lines * 1.55em) }
}

// Đóng khung cả câu khi boxed: true.
// Khoảng cách GIỮA HAI CÂU cũng nhân hệ số gian-dong: nếu không, đặt
// gian-dong: 2 thì các dòng TRONG câu giãn gấp đôi mà "Câu 2" vẫn dán sát ngay
// dưới ý cuối của câu trước — nhìn như các câu dính chùm vào nhau.
// Hệ số 1.0 cho đúng 10pt như cũ ⇒ bài cũ không đổi bố cục.
#let nb-khung-cau(boxed, than) = context block(
  width: 100%, above: 10pt * nb-he-so-gian(), below: 10pt * nb-he-so-gian(),
  stroke: if boxed { 0.7pt + luma(45%) } else { none },
  inset: if boxed { 8pt } else { 0pt },
  radius: if boxed { 4pt } else { 0pt },
  than,
)

// (nb-khoi-giai/nb-hien-giai chuyển xuống SAU voi-hinh — nay hỗ trợ hình
// kèm LỜI GIẢI thông qua voi-hinh.)

// ---------- ÔM HÌNH: cắt nội dung theo ĐOẠN để chữ ôm sát hình ----------
// Bài toán: hình hẹp + lời giải DÀI ⇒ cột hình trống một khoảng lớn phía
// dưới, lãng phí giấy. Cách chữa: đặt các ĐOẠN ĐẦU cạnh hình cho vừa đúng
// chiều cao hình, phần còn lại in NGUYÊN BỀ RỘNG bên dưới hình.

// Tách nội dung thành mảng "khối" (đoạn văn, công thức tách dòng, danh
// sách, bảng…). Dấu ngắt đoạn KHÔNG giữ lại — ghép lại bằng parbreak().
// Nội dung ghép từ nhiều mảnh có thể LỒNG sequence trong sequence — trải
// phẳng (CHỈ trải sequence, không đụng grid/table/list… dù chúng cũng có
// trường "children").
#let nb-f-seq = [].func()
#let nb-la-seq(c) = {
  if type(c) != content { return false }
  let f = c.func()
  if f == nb-f-seq { return true }
  // Dự phòng (phòng khi `[].func()` không nhận ra): có trường "children"
  // mà KHÔNG phải các phần tử gom nhóm thật sự.
  c.has("children") and not (f == grid or f == table or f == list or f == enum
    or f == terms or f == stack or f == figure)
}
#let nb-phang-seq(c) = {
  if nb-la-seq(c) { return c.children.map(nb-phang-seq).flatten() }
  (c,)
}

// Mỗi khối là dict `(nd: nội dung, sep: dấu ngắt đi sau nó)`. PHẢI giữ dấu
// ngắt GỐC: bản A4 đi qua `nb-ghep` (che-do.typ) nên mọi dấu ngắt ĐOẠN đã bị
// đổi thành ngắt DÒNG — ghép lại bằng parbreak sẽ giãn rộng ra, đổi bố cục
// mọi bài cũ. Vì vậy cũng phải CẮT ở cả linebreak, không riêng parbreak.
#let nb-tach-doan(c) = {
  if c == none { return () }
  if type(c) != content { return ((nd: c, sep: none),) }
  let ds = nb-phang-seq(c)
  let ra = ()
  let cum = ()
  for x in ds {
    let f = if type(x) == content { x.func() } else { none }
    if f == parbreak or f == linebreak {
      if cum.len() > 0 {
        ra.push((nd: cum.join(), sep: x))
        cum = ()
      } else if ra.len() > 0 {
        // Dấu ngắt đi ngay sau một khối (vd sau công thức tách dòng): gắn
        // vào khối trước, ĐỪNG bỏ đi kẻo mất một lần xuống dòng.
        let u = ra.pop()
        ra.push((nd: u.nd, sep: if u.sep == none { x } else { u.sep + x }))
      }
    } else {
      cum.push(x)
      if (f == block or f == grid or f == table or f == list or f == enum
          or f == terms or f == figure
          or (f == math.equation and x.at("block", default: false))) {
        ra.push((nd: cum.join(), sep: none))
        cum = ()
      }
    }
  }
  if cum.len() > 0 { ra.push((nd: cum.join(), sep: none)) }
  ra
}

// Ghép các khối lại NGUYÊN như cũ (kèm dấu ngắt gốc), bỏ dấu ngắt cuối cùng.
#let nb-noi-khoi(ds) = {
  let ra = none
  for (i, u) in ds.enumerate() {
    ra = if ra == none { u.nd } else { ra + u.nd }
    if i + 1 < ds.len() and u.sep != none { ra = ra + u.sep }
  }
  if ra == none { [] } else { ra }
}

// Phần tử KHÔNG xuống dòng được (công thức tách dòng, ảnh, bảng): bề rộng
// tự nhiên phải lọt cột hẹp, nếu không sẽ tràn ra ngoài lề.
#let nb-khoi-cung(x) = {
  if type(x) != content { return false }
  let f = x.func()
  if f == math.equation { return x.at("block", default: false) }
  (f == image or f == table or f == grid or f == figure)
}

// Khối có phần nào QUÁ RỘNG so với cột hẹp không? (gọi trong context)
#let nb-qua-rong(x, hep) = {
  if type(x) != content { return false }
  if nb-khoi-cung(x) { return measure(x).width > hep }
  if x.has("children") { return x.children.any(y => nb-qua-rong(y, hep)) }
  false
}

// Số khối ĐẦU đặt vừa cạnh hình (cột rộng `hep`, cao tối đa `cao`).
// Gọi trong context (dùng measure).
#let nb-dem-khoi-om(khoi, hep, cao) = {
  let k = 0
  while k < khoi.len() {
    if nb-qua-rong(khoi.at(k).nd, hep) { break }
    if measure(block(width: hep, nb-noi-khoi(khoi.slice(0, k + 1)))).height > cao { break }
    k = k + 1
  }
  k
}

// Cắt MỘT đoạn văn dài theo ranh giới từ. Nhánh này dùng khi khối văn bản kế
// tiếp không vừa phần chiều cao hình còn lại; trước đây cả đoạn bị giữ trong
// cột hẹp. Các phần tử không phải chữ (công thức, nhấn mạnh, liên kết…) được
// xem như một nguyên tử, vì vậy không bao giờ bị cắt ở bên trong.
#let nb-tach-tu-om(nd) = {
  let ra = ()
  for x in nb-phang-seq(nd) {
    if type(x) == content and x.func() == text {
      let s = x.at("text")
      let tu = s.split(regex("\\s+"))
      for (i, t) in tu.enumerate() {
        if t != "" { ra.push(text(t)) }
        if i + 1 < tu.len() { ra.push([ ]) }
      }
    } else {
      ra.push(x)
    }
  }
  ra
}

// Tìm prefix dài nhất của một đoạn văn vừa chiều cao hình. Dùng tìm kiếm
// nhị phân để số lần `measure` tăng theo logarit, kể cả đề bài rất dài.
#let nb-cat-doan-om(nd, hep, cao, truoc: none) = {
  let tu = nb-tach-tu-om(nd)
  if tu.len() < 2 { return none }
  let lo = 1
  let hi = tu.len() - 1
  let tot = 0
  while lo <= hi {
    let giua = calc.floor((lo + hi) / 2)
    let thu = if truoc == none { tu.slice(0, giua).join() } else { truoc + tu.slice(0, giua).join() }
    if measure(block(width: hep, thu)).height <= cao {
      tot = giua
      lo = giua + 1
    } else {
      hi = giua - 1
    }
  }
  if tot == 0 or tot == tu.len() { return none }
  (tren: tu.slice(0, tot).join(), duoi: tu.slice(tot).join())
}

// Chế độ ôm có bật không: om = auto → theo kieu-cau-hoi(om-hinh:).
#let nb-om-bat(om) = if om == auto { nb-kieu.get().at("om-hinh", default: true) } else { om }

// ---------- BỐ CỤC ĐỀ + HÌNH ----------
// Quy tắc chung cho MỌI dạng câu (dùng qua tham số hinh: của
// cau-mc/cau-tf/cau-sa/cau-tl/... hoặc gọi trực tiếp trong thân câu):
//   • hình HẸP (bề rộng ≤ ti-le × bề rộng khung): hình canh giữa CỘT PHẢI —
//     cột phải ôm đúng bề rộng hình, cột trái (đề + phương án/ý hỏi) nhận
//     phần còn lại; hai cột canh giữa theo chiều dọc nên độ cao cân đối.
//   • hình RỘNG (BBT, bảng thống kê, hình khổ lớn): tự tách ra DÒNG RIÊNG
//     canh giữa — đặt sau phần đề `de`, trước phần `duoi` (phương án/ý hỏi).
// LƯU Ý: truyền hình TRỰC TIẾP (hinh: ve-do-thi(...)), KHÔNG bọc align/block
// quanh hình — bọc thêm sẽ đo sai bề rộng.
// vi-tri ("right" | "left" | "center" | "top" | "bottom"): vị trí hình so với đề;
//   • "right"/"left"  — hình nằm cột phải/cột trái, chữ ôm quanh hình;
//   • "center"        — hình canh GIỮA trên DÒNG RIÊNG, nằm giữa phần đề và
//                       phần phương án/ý hỏi (dùng cho hình khổ lớn: BBT,
//                       bảng thống kê, đồ thị rộng);
//   • "top"           — hình lên TRÊN cả đề bài;
//   • "bottom"        — hình xuống DƯỚI cả phương án.
// be-rong: auto = ôm đúng bề rộng hình (hình rộng tự xuống dòng riêng),
//          hoặc chỉ định (35%, 5cm...) = cột hình chiếm đúng bề rộng đó.
//          Với "center"/"top"/"bottom" thì be-rong KHÔNG có tác dụng (hình
//          đã chiếm trọn bề ngang).
// om: chữ ÔM hình — auto = theo kieu-cau-hoi(om-hinh:), mặc định BẬT;
//     false = giữ lối 2 cột cũ (cột hình có thể trống nhiều phía dưới).
#let voi-hinh(de, hinh, duoi: none, ti-le: 0.46, khoang: 14pt, vi-tri: "right", be-rong: auto, om: auto) = {
  assert(vi-tri in ("right", "left", "center", "top", "bottom"),
    message: "vi-tri (fig-pos) chỉ nhận \"right\" | \"left\" | \"center\" | \"top\" | \"bottom\", nhận được: " + repr(vi-tri))
  let rieng = block(width: 100%, above: 8pt, below: 8pt, align(center, hinh))
  if hinh == none {
    de
    duoi
  } else if vi-tri == "top" {
    rieng
    de
    duoi
  } else if vi-tri == "center" {
    de
    rieng
    duoi
  } else if vi-tri == "bottom" {
    de
    duoi
    rieng
  } else {
    let than = { de; duoi }
    let hai-cot(o-hinh) = if vi-tri == "left" {
      grid(
        columns: (if be-rong == auto { auto } else { be-rong }, 1fr),
        column-gutter: khoang,
        align: (center + horizon, left + horizon),
        o-hinh, than,
      )
    } else {
      grid(
        columns: (1fr, if be-rong == auto { auto } else { be-rong }),
        column-gutter: khoang,
        align: (left + horizon, center + horizon),
        than, o-hinh,
      )
    }
    // Bố cục ÔM (gọi TRONG context): none = không cắt được hoặc không cần
    // cắt (nội dung vốn đã thấp hơn hình) ⇒ quay về lối 2 cột cũ.
    let bo-cuc-om(w-hinh, kich) = {
      let hep = kich.width - w-hinh - khoang
      if hep < 3cm { return none }
      let khoi = nb-tach-doan(than)
      if khoi.len() < 1 { return none }
      let cao-hinh = measure(hinh).height
      let k = nb-dem-khoi-om(khoi, hep, cao-hinh)
      if k == khoi.len() { return none }
      // Đề bài thường là MỘT đoạn văn dài. Nếu nguyên đoạn không vừa cạnh
      // hình, cắt theo từ để phần vừa chiều cao hình nằm trong cột hẹp và
      // phần còn lại trở về nguyên bề rộng bên dưới.
      let truoc = if k == 0 { none } else {
        let t = nb-noi-khoi(khoi.slice(0, k))
        let sep = khoi.at(k - 1).sep
        if sep == none { t } else { t + sep }
      }
      let cat = nb-cat-doan-om(khoi.at(k).nd, hep, cao-hinh, truoc: truoc)
      if k == 0 and cat == none { return none }
      let tren = if cat != none {
        if truoc == none { cat.tren } else { truoc + cat.tren }
      } else { nb-noi-khoi(khoi.slice(0, k)) }
      // Chữ trong cột hẹp cao gần bằng hình thì dòng đầu của phần còn lại dính
      // sát (đè) dòng cuối cột hẹp: bù cho đủ một khoảng giãn dòng.
      let du = calc.max(0pt, cao-hinh - measure(block(width: hep, tren)).height)
      let bu = calc.max(0pt, par.leading.to-absolute() - du)
      block(above: 0pt, below: bu, if vi-tri == "left" {
        grid(
          columns: (w-hinh, 1fr), column-gutter: khoang,
          align: (center + top, left + top),
          hinh, tren,
        )
      } else {
        grid(
          columns: (1fr, w-hinh), column-gutter: khoang,
          align: (left + top, center + top),
          tren, hinh,
        )
      })
      parbreak()
      if cat != none {
        cat.duoi
        if k + 1 < khoi.len() {
          if khoi.at(k).sep != none { khoi.at(k).sep }
          nb-noi-khoi(khoi.slice(k + 1))
        }
      } else {
        nb-noi-khoi(khoi.slice(k))
      }
    }
    if be-rong != auto {
      context layout(kich => {
        let w = if type(be-rong) == ratio { kich.width * be-rong } else if type(be-rong) == length { be-rong } else { none }
        let r = if nb-om-bat(om) and w != none { bo-cuc-om(w, kich) } else { none }
        if r == none { hai-cot(align(center + horizon, hinh)) } else { r }
      })
    } else {
      context layout(kich => {
        let w = measure(hinh).width
        if w <= ti-le * kich.width {
          let r = if nb-om-bat(om) { bo-cuc-om(w, kich) } else { none }
          if r == none { hai-cot(hinh) } else { r }
        } else {
          de
          rieng
          duoi
        }
      })
    }
  }
}

// Khối "Hướng dẫn giải" dùng chung cho cả 4 dạng.
// hinh: hình kèm LỜI GIẢI — bố cục 2 cột/hàng riêng như voi-hinh
// (vi-tri: "right"|"left"|"center"|"top"|"bottom"; be-rong: auto hoặc chỉ định).
// nhan: chữ trên đầu khối (dạng #hdkp đổi thành "Gợi ý" cho đúng tinh thần
// gợi mở — xem cau-hdkp).
#let nb-khoi-giai(lg, hinh: none, vi-tri: "right", be-rong: auto,
  nhan: auto) = block(
  width: 100%, inset: (left: 11pt, top: 4pt, bottom: 4pt),
  stroke: (left: 2.5pt + nb-luc), above: 8pt,
  voi-hinh({
    align(center, text(fill: nb-luc, weight: "bold", size: 0.84em,
      if nhan == auto { nb-nhan([Hướng dẫn giải], [Solution]) } else { nhan }))
    lg
  }, hinh, vi-tri: vi-tri, be-rong: be-rong),
)

// Hiện lời giải theo công tắc + bước `buoc`; trước bước đó KHÔNG chiếm chỗ
// (tránh phần ẩn tràn trang sinh trang trắng đệm khi trình chiếu).
#let nb-hien-giai(loi-giai, buoc, hinh: none, vi-tri: "right", be-rong: auto) = context {
  if nb-hien-da.get() and loi-giai != none {
    if buoc == none or _buoc-ht.get() >= buoc {
      nb-khoi-giai(loi-giai, hinh: hinh, vi-tri: vi-tri, be-rong: be-rong)
    }
  }
}

// ---------- MC: trắc nghiệm nhiều phương án ----------
// Một phương án: thẻ chữ cái + nội dung; phương án đúng tô xanh lá.
// ---------- ÉP CÔNG THỨC KHỐI THÀNH TRONG DÒNG ----------
// Người soạn (và nhất là AI sinh bài) rất hay gõ `$ cases(x > 0, y > 0, x + y < 3) $`
// CÓ khoảng trắng sát hai dấu $ ⇒ Typst hiểu là công thức TRÌNH BÀY GIỮA DÒNG
// (block) ⇒ phương án bị xuống dòng và canh giữa, cột phình cao, hệ 3 bpt trông
// khác hẳn hệ 2 bpt viết `$cases(...)$`. Hàm này duyệt nội dung phương án/ý và
// đổi MỌI equation `block: true` → `block: false`, cho ra đúng dáng trong dòng.
//   AN TOÀN: chỉ đụng tới `math.equation`; nội dung không có công thức khối thì
//   trả về NGUYÊN VẸN (so sánh `==` giữ nguyên đối tượng cũ). KHÔNG đệ quy vào
//   block/grid/table/figure… (phương án là hình, bảng… giữ nguyên bố cục cũ).
#let nb-ep-trong-dong(c) = {
  if type(c) == array { return c.map(nb-ep-trong-dong) }
  if type(c) != content { return c }
  let f = c.func()
  if f == math.equation {
    if c.at("block", default: false) { return math.equation(block: false, c.body) }
    return c
  }
  if nb-la-seq(c) {
    let ds = c.children.map(nb-ep-trong-dong)
    return if ds.len() == 0 { c } else { ds.join() }
  }
  c
}

// Có ép công thức khối thành trong dòng không? (đọc trong context)
//   trong-dong: auto = theo cài đặt toàn bài; true/false = ép riêng câu này.
#let nb-ep-ds(ds, trong-dong) = {
  let bat = if trong-dong == auto { nb-kieu.get().at("eq-dong", default: true) } else { trong-dong }
  if bat { ds.map(nb-ep-trong-dong) } else { ds }
}

#let nb-o-pa(chu, noi-dung, dung) = {
  if dung {
    box(fill: nb-luc.lighten(87%), radius: 3.5pt, inset: (x: 5pt, y: 3.5pt))[
      #nb-the(chu, mau: nb-luc) #noi-dung
    ]
  } else {
    [#nb-the(chu) #noi-dung]
  }
}

// cot: auto = tự chọn 4 / 2 / 1 cột theo độ dài phương án dài nhất,
//      hoặc số cột cố định (1, 2, 4).
// lo-da: bước lộ đáp án; loi-giai + lo-giai: lời giải và bước lộ lời giải.
// Phương án đúng: bọc True(...) trong danh sách (ưu tiên) hoặc dap-an: "B" (cũ).
#let nb-cho-trong-ke(cao) = {
  let cao-dong = 0.75cm
  let so-dong = calc.max(0, int(calc.floor(cao / cao-dong)))
  // Đậm hơn hàng kẻ phụ trong `chia-2-cot-lech`: khi in laser hoặc
  // xem PDF ở mức thu nhỏ, bản 0.35pt/luma(62%) gần như biến mất.
  let net = (paint: luma(35%), thickness: 0.5pt, dash: "dotted")
  for _ in range(so-dong) {
    block(
      width: 100%, height: cao-dong, above: 0pt, below: 0pt,
      breakable: false,
      place(bottom + left, line(length: 100%, stroke: net)),
    )
  }
  let du = cao - so-dong * cao-dong
  if du > 0pt { v(du) }
}

#let cau-mc(
  cau, phuong-an, dap-an: none, cot: auto, diem: none, hinh: none,
  lo-da: none, loi-giai: none, lo-giai: auto, cham: auto, khoa-pa: false,
  trong-dong: auto,
  fig-pos: "right", fig-width: auto, lines: 0, cho-trong: 0pt,
  num: auto, prefix: auto, boxed: false,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto,
) = {
  nb-ghi-da("tn", nb-chu-da-tn(phuong-an, dap-an), khoa: khoa-pa)
  nb-khung-cau(boxed, {
    let hinh-giai = if hinh-giai != none { hinh-giai } else { fig-giai }
    let t = nb-tach-true(phuong-an)
    let pa = t.ds
    let vi-dung = t.dung.position(d => d)
    let da = if vi-dung != none { ("A", "B", "C", "D", "E", "F").at(vi-dung) } else { dap-an }
    voi-hinh({ nb-dau-cau(diem: diem, prefix: prefix, num: num); cau }, hinh,
      vi-tri: fig-pos, be-rong: fig-width, duoi: {
    // 0.4.3: ĐỀ → phương án cách nhau đúng như hai DÒNG thường của một đoạn
    // (khoảng leading), không còn khoảng cách đoạn 1.2em + 6pt như trước.
    // `par.leading`/`par.spacing` đều đã nhân hệ số gian-dong.
    context v(par.leading - par.spacing)
    context {
      let hien = nb-da-hien(lo-da) and da != none
      // ÉP TRONG DÒNG TRƯỚC rồi mới chấm câu: sau khi ép, `$ ... $` không còn
      // là "khối" nên `cham-cau` thêm được dấu chấm — đúng như hệ 2 bpt.
      let pa = nb-cham-ds(nb-ep-ds(pa, trong-dong), cham)
      let cells = pa.enumerate().map(p => {
        let chu = ("A", "B", "C", "D", "E", "F").at(p.at(0))
        nb-o-pa(chu, p.at(1), hien and chu == da)
      })
      layout(kich => {
        let so-cot = if cot == auto {
          // đo phương án dài nhất, cộng bề rộng thẻ + khoảng đệm
          let rong = calc.max(..pa.map(x => measure([#x]).width)) + 42pt
          if 4 * rong <= kich.width { 4 } else if 2 * rong <= kich.width { 2 } else { 1 }
        } else { cot }
        // 0.4.3: mỗi HÀNG phương án là MỘT DÒNG chữ gồm các hộp bề rộng bằng
        // nhau ⇒ các phương án trong hàng THẲNG HÀNG THEO CHÂN CHỮ (trước đây
        // ô lưới canh ĐỈNH ⇒ phương án có phân số bị đẩy thấp hơn phương án
        // không có phân số). Hộp nhiều dòng thì canh theo dòng đầu.
        // gian-dong vẫn với tới khoảng cách giữa các hàng (1.0 = 9pt như cũ).
        let gut = 12pt
        let w = (kich.width - gut * (so-cot - 1)) / so-cot - 0.01pt
        let hang = ()
        let i = 0
        while i < cells.len() {
          hang.push(cells.slice(i, calc.min(i + so-cot, cells.len())))
          i += so-cot
        }
        let k = nb-he-so-gian()
        for (j, hg) in hang.enumerate() {
          block(width: 100%, above: if j == 0 { 0pt } else { 9pt * k }, below: 0pt, {
            set par(justify: false, first-line-indent: 0pt)
            hg.map(c => box(width: w, c)).join(h(gut))
          })
        }
      })
    }
    })
    nb-chua-dong(lines, lo-da)
    context if nb-cho-trong-bat() and cho-trong > 0pt and not nb-da-hien(lo-da) {
      nb-cho-trong-ke(cho-trong)
    }
    nb-hien-giai(loi-giai, if lo-giai == auto { lo-da } else { lo-giai },
      hinh: hinh-giai, vi-tri: fig-giai-pos, be-rong: fig-giai-width)
  },
  )
}

// ---------- DÒ NHÃN THỨ TỰ GÕ TAY (chống lặp "a) a) …") ----------
// Người soạn (hoặc AI sinh bài) hay tự gõ sẵn "a)", "1.", "(b)"… vào đầu item,
// trong khi cot-item vốn TỰ đánh nhãn ⇒ ra "a) a) Phải quay…". Bộ dò dưới đây
// đọc CHUỖI ĐẦU của từng item; item nào đã có nhãn thì cot-item bỏ nhãn tự động.
//   NHẬN: a) a. a: A) (a) [b] 1) 1. (2) ii) IV.
//   KHÔNG nhận: "0,5 lít" · "0.5 lít" (sau dấu là chữ số) · "Ta có" · "$x = 1$"
#let nb-dau-nhan = (")", ".", ":")
#let nb-chu-cai = "abcdefghijklmnopqrstuvwxyz"
#let nb-chu-so = "0123456789"
#let nb-so-la-ma = ("i", "ii", "iii", "iv", "v", "vi", "vii", "viii", "ix", "x",
  "xi", "xii")

// Chuỗi văn bản ĐẦU của một nội dung (chỉ cần vài ký tự đủ soi nhãn).
// Gặp "vật cản" (toán, hình, bảng, danh sách) thì trả "$" để chắc chắn không khớp.
#let nb-dau-van(c, gh: 10) = {
  if c == none { return "" }
  let t = type(c)
  if t == int or t == float { return str(c) }
  if t == str { return c }
  if t == array {
    let s = ""
    for x in c {
      s = s + nb-dau-van(x, gh: gh)
      if s.trim(at: start).clusters().len() >= gh { break }
    }
    return s
  }
  if t != content { return "" }
  let f = c.func()
  if f == nb-f-space or f == linebreak or f == parbreak { return " " }
  if f == metadata { return "" }
  if nb-la-khoi(f) or f == math.equation { return "$" }
  if c.has("text") { return if type(c.text) == str { c.text } else { "$" } }
  if c.has("children") { return nb-dau-van(c.children, gh: gh) }
  if c.has("body") { return nb-dau-van(c.body, gh: gh) }
  if c.has("child") { return nb-dau-van(c.child, gh: gh) }   // phần tử styled
  ""
}

// Thứ tự của nhãn gõ tay ở đầu item: 1 cho a)/1)/(a), 2 cho b)/2)… ;
// none = không thấy nhãn nào.
#let nb-thu-nhan-tay(c) = {
  let cl = nb-dau-van(c).trim(at: start).clusters()
  if cl.len() == 0 { return none }
  let mo = (cl.at(0) == "(" or cl.at(0) == "[")
  let i = if mo { 1 } else { 0 }
  // thân nhãn: TOÀN chữ cái hoặc TOÀN chữ số, tối đa 4 ký tự
  let than = ""
  let loai = none
  while i < cl.len() and than.clusters().len() < 4 {
    let l = lower(cl.at(i))
    let la-so = (nb-chu-so.contains(l) and loai != "chu")
    let la-chu = (nb-chu-cai.contains(l) and loai != "so")
    if la-so { loai = "so" } else if la-chu { loai = "chu" } else { break }
    than = than + l
    i = i + 1
  }
  if loai == none or i >= cl.len() { return none }
  // dấu ngăn: trong ngoặc thì phải đóng ngoặc, ngoài ngoặc thì ) . :
  let d = cl.at(i)
  let hop-le = if mo { d == ")" or d == "]" } else { nb-dau-nhan.contains(d) }
  if not hop-le { return none }
  // Sau dấu CHẤM / HAI CHẤM bắt buộc là khoảng trắng hoặc hết chuỗi, kẻo nhận
  // nhầm "0.5 lít" hay "12:30". Sau dấu ĐÓNG NGOẶC thì "a)Nội dung" vẫn tính.
  i = i + 1
  let can-cach = (d == "." or d == ":")
  if can-cach and i < cl.len() and cl.at(i).trim() != "" { return none }
  if loai == "so" {
    if than.starts-with("0") { return none }   // "01." không phải nhãn
    let k = int(than)
    return if k >= 1 and k <= 99 { k } else { none }
  }
  if than.clusters().len() == 1 {
    let k = nb-chu-cai.clusters().position(x => x == than)
    return if k == none { none } else { k + 1 }
  }
  let k = nb-so-la-ma.position(x => x == than)
  if k == none { none } else { k + 1 }
}

// Quyết định BỎ nhãn tự động cho từng item:
//   • MỌI item đều đã có nhãn tay -> bỏ hết (kể cả khi đánh tiếp d), e), f)).
//   • chỉ VÀI item có nhãn tay -> chỉ bỏ ở item mà nhãn tay ĐÚNG thứ tự của nó
//     (tránh nhận nhầm câu mở đầu bằng "A. B. C thẳng hàng").
#let nb-bo-nhan-tu-dong(items) = {
  let n = items.len()
  let thu = items.map(nb-thu-nhan-tay)
  let co = thu.filter(x => x != none).len()
  if co == n and n > 0 { range(n).map(i => true) } else {
    range(n).map(i => thu.at(i) == i + 1)
  }
}

// ---------- CHIA CỘT CÁC ITEM (dùng trong thân câu, nhất là TL) ----------
// Tự đánh nhãn a) b) c)... và xếp các item thành nhiều cột.
// so-cot: auto => ĐO item dài nhất rồi chọn số cột lớn nhất còn vừa bề rộng
//         (thử lần lượt trong `muc-cot`); hoặc số cột cố định.
// theo-cot: true => xếp DỌC theo cột (a,b,c | d,e,f); false => theo hàng.
// kieu-nhan: mẫu numbering ("a)", "1)", ...); none => không đánh nhãn.
// do-nhan-tay: true (mặc định) => item nào ĐÃ gõ sẵn "a)", "1.", "(b)"… thì
//   KHÔNG đánh nhãn tự động nữa (chống lặp "a) a) …"); false => luôn đánh.
//
// LƯU Ý (beamer): các `\` NẰM TRONG một item chỉ là xuống dòng thường —
// KHÔNG tạo bước hoạt hình, vì chúng nằm trong lưới nên bộ tách bước ở cấp
// cao nhất của loi-giai không thấy. Cả item (thậm chí cả khối cot-item) hiện
// MỘT LƯỢT trong một bước. Muốn hiện dần từng cột theo bước thì bọc từng item
// bằng lo(n)[...], ví dụ: cot-item(so-cot: 2, lo(2)[...], lo(3)[...]).
// Cần hiện dần từng dòng như bình thường thì viết thẳng với `\`, đừng cho vào
// cot-item.
#let cot-item(
  ..noi-dung,
  so-cot: auto,
  muc-cot: (4, 3, 2, 1),   // các mức cột sẽ thử khi so-cot = auto (ưu tiên lớn)
  dem: 42pt,               // đệm mỗi cột (nhãn + khoảng cách), như cau-mc
  theo-cot: true,
  kieu-nhan: "a)",
  do-nhan-tay: true,       // dò nhãn a)/1)… gõ sẵn trong item -> không đánh chồng
  cach-cot: 14pt,
  cach-hang: auto,         // auto = 8pt × hệ số gian-dong (1.0 ⇒ 8pt như cũ)
) = {
  let items = noi-dung.pos()
  let n = items.len()
  if n == 0 { return }
  let bo = if do-nhan-tay { nb-bo-nhan-tu-dong(items) } else { range(n).map(i => false) }
  let nhan(i) = if kieu-nhan == none or bo.at(i) { [] } else {
    [#numbering(kieu-nhan, i + 1) ]
  }
  let o(i) = box(width: 100%, [#nhan(i)#items.at(i)])
  context layout(kich => {
    let so = if so-cot == auto {
      // đo item dài nhất (kèm nhãn) + đệm để tính số cột vừa khung
      let rong = calc.max(..range(n).map(i => measure([#nhan(i)#items.at(i)]).width)) + dem
      let vua = muc-cot.filter(k => k * rong <= kich.width)
      if vua.len() > 0 { calc.max(..vua) } else { 1 }
    } else { so-cot }
    let so = calc.min(so, n)
    let so-hang = calc.ceil(n / so)
    let cells = ()
    for r in range(so-hang) {
      for c in range(so) {
        let idx = if theo-cot { c * so-hang + r } else { r * so + c }
        cells.push(if idx < n { o(idx) } else { [] })
      }
    }
    grid(
      columns: (1fr,) * so,
      column-gutter: cach-cot,
      row-gutter: if cach-hang == auto { 8pt * nb-he-so-gian() } else { cach-hang },
      align: left + top,
      ..cells,
    )
  })
}

// ---------- TF: đúng — sai ----------
// o-tick: true => mỗi phát biểu có 2 ô Đ/S dóng thẳng sát lề phải
// (khi hiện đáp án sẽ tick ✓ vào ô tương ứng); false => nhãn Đ/S sau câu.
// Phát biểu ĐÚNG: bọc True(...) trong danh sách (ưu tiên) hoặc
// dap-an: (false, true, ...) như cũ.
// giai: của True/False -> lời giải riêng từng ý, tự đánh nhãn theo thứ tự hiện
// tại nên hoán vị không lệch. khoa-y: true -> báo công cụ trộn ĐỪNG xáo các ý
// (dùng cho câu mà ý sau dựa vào kết quả ý trước).
#let cau-tf(
  cau, cac-y, dap-an: none, diem: none, hinh: none,
  lo-da: none, loi-giai: none, lo-giai: auto, o-tick: false, cham: auto,
  khoa-y: false, trong-dong: auto,
  fig-pos: "right", fig-width: auto, lines: 0, cho-trong: 0pt,
  num: auto, prefix: auto, boxed: false,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto,
) = {
  nb-ghi-da("ds", if nb-tach-true(cac-y).dung.any(d => d) { nb-tach-true(cac-y).dung } else { dap-an },
    khoa: khoa-y)
  nb-khung-cau(boxed, {
    let hinh-giai = if hinh-giai != none { hinh-giai } else { fig-giai }
    let t = nb-tach-true(cac-y)
    let cac-y = t.ds
    let dap-an = if t.dung.any(d => d) { t.dung } else { dap-an }
    // Lời giải riêng từng ý -> ghép thành khối "a) … b) …" theo thứ tự HIỆN TẠI
    let loi-giai = if t.giai.any(g => g != none) {
      let nhan-y = ("a", "b", "c", "d", "e", "f")
      {
        if loi-giai != none { loi-giai; v(3pt) }
        for (j, g) in t.giai.enumerate() {
          if g != none {
            block(above: 5pt, below: 5pt, {
              nb-the(nhan-y.at(j), duoi: ")"); [ ]; g
            })
          }
        }
      }
    } else { loi-giai }
    voi-hinh({ nb-dau-cau(diem: diem, prefix: prefix, num: num); cau }, hinh,
      vi-tri: fig-pos, be-rong: fig-width, duoi: {
    context v(4pt * nb-he-so-gian())
    context {
      let hien = nb-da-hien(lo-da) and dap-an != none
      let cac-y = nb-cham-ds(nb-ep-ds(cac-y, trong-dong), cham)
      let nhan-y = ("a", "b", "c", "d", "e")
      let k-mau = nb-kieu.get().mau
      if o-tick and nb-hien-o() {
        let o-vuong(tick, m) = box(
          width: 15pt, height: 15pt, stroke: 0.8pt + luma(45%), radius: 2pt,
          fill: if tick { m.lighten(80%) } else { white },
          align(center + horizon,
            if tick { text(fill: m, weight: "bold", size: 9pt)[✓] }),
        )
        grid(
          columns: (1fr, 26pt, 26pt),
          align: (left + horizon, center + horizon, center + horizon),
          row-gutter: 8pt * nb-he-so-gian(), column-gutter: 6pt,
          [], text(weight: "bold", fill: k-mau, size: 0.82em, nb-nhan([Đ], [T])),
          text(weight: "bold", fill: k-mau, size: 0.82em, nb-nhan([S], [F])),
          ..cac-y.enumerate().map(p => (
            [#nb-the(nhan-y.at(p.at(0)), duoi: ")") #p.at(1)],
            o-vuong(hien and dap-an.at(p.at(0)), nb-luc),
            o-vuong(hien and not dap-an.at(p.at(0)), nb-do),
          )).flatten(),
        )
      } else {
        let gy = 6pt * nb-he-so-gian()   // gian-dong với tới khoảng cách giữa các ý
        for j in range(cac-y.len()) {
          block(width: 100%, above: gy, below: gy, {
            nb-the(nhan-y.at(j), duoi: ")")
            [ ]
            cac-y.at(j)
            if hien {
              h(7pt)
              let dung = dap-an.at(j)
              let m = if dung { nb-luc } else { nb-do }
              box(fill: m.lighten(86%), radius: 3pt, inset: (x: 6pt, y: 1.5pt),
                text(size: 0.78em, weight: "bold", fill: m,
                  if dung { nb-nhan([Đ], [T]) } else { nb-nhan([S], [F]) }))
            }
          })
        }
      }
    }
    })
    nb-chua-dong(lines, lo-da)
    context if nb-cho-trong-bat() and cho-trong > 0pt and not nb-da-hien(lo-da) {
      nb-cho-trong-ke(cho-trong)
    }
    nb-hien-giai(loi-giai, if lo-giai == auto { lo-da } else { lo-giai },
      hinh: hinh-giai, vi-tri: fig-giai-pos, be-rong: fig-giai-width)
  },
  )
}

// ---------- SA: trả lời ngắn ----------
// Khi ẩn đáp án: hiện các ô vuông để điền (như phiếu trả lời).
// Đáp án đặt NGAY SAU đề (positional thứ 2, ưu tiên) hoặc dap-an: (cũ):
//   #cau-sa([Đề...], [$6$], loi-giai: [...])
// show-boxes/box-count: hiện/số ô điền (bí danh cũ o-dien vẫn chạy).
#let cau-sa(
  cau, ..tra-loi, dap-an: none, diem: none, o-dien: 4, hinh: none,
  lo-da: none, loi-giai: none, lo-giai: auto,
  fig-pos: "right", fig-width: auto, show-boxes: true, box-count: auto,
  lines: 0, cho-trong: 0pt, num: auto, prefix: auto, boxed: false,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto,
) = {
  nb-ghi-da("tln", if tra-loi.pos().len() > 0 { tra-loi.pos().first() } else { dap-an })
  nb-khung-cau(boxed, {
    let hinh-giai = if hinh-giai != none { hinh-giai } else { fig-giai }
    let dap-an = if tra-loi.pos().len() > 0 { tra-loi.pos().first() } else { dap-an }
    let so-o = if box-count == auto { o-dien } else { box-count }
    voi-hinh({ nb-dau-cau(diem: diem, prefix: prefix, num: num); cau }, hinh,
      vi-tri: fig-pos, be-rong: fig-width, duoi: {
    context v(6pt * nb-he-so-gian())
    context {
      if nb-da-hien(lo-da) and dap-an != none {
        text(weight: "bold", fill: nb-luc)[#nb-nhan([Đáp án], [Answer]): ]
        text(fill: nb-luc, dap-an)
      } else if show-boxes and nb-hien-o() {
        [#nb-nhan([Trả lời], [Answer]): ]
        box(baseline: 32%, stack(
          dir: ltr, spacing: 4pt,
          ..range(so-o).map(k => rect(width: 21pt, height: 21pt, stroke: 0.8pt + nb-xanh, radius: 2pt)),
        ))
      }
    }
    })
    nb-chua-dong(lines, lo-da)
    context if nb-cho-trong-bat() and cho-trong > 0pt and not nb-da-hien(lo-da) {
      nb-cho-trong-ke(cho-trong)
    }
    nb-hien-giai(loi-giai, if lo-giai == auto { lo-da } else { lo-giai },
      hinh: hinh-giai, vi-tri: fig-giai-pos, be-rong: fig-giai-width)
  },
  )
}

// ---------- NC: nối cột (ghép mỗi ý bên trái với một kết quả bên phải) ----------
// cot-trai : mảng ý (1., 2., 3., …); cot-phai: mảng kết quả (A., B., C., …),
//            thường NHIỀU hơn số ý để có kết quả nhiễu.
// dap-an   : chữ cái của từng ý theo thứ tự — chuỗi "CAEB" hoặc mảng ("C", …).
// Bảng có số hàng = cột dài hơn, ô thiếu để trống (mẫu đề đánh giá năng lực).
// Lối viết gắn kết quả đúng ngay cạnh ý (khỏi gõ chữ cái) nằm ở #nc (che-do.typ).
#let nb-chu-nc = "ABCDEFGHIJKLMNOP".clusters()
#let nb-da-nc(dap-an) = {
  if dap-an == none { () } else if type(dap-an) == str {
    upper(dap-an).clusters().filter(c => c in nb-chu-nc)
  } else { dap-an.map(c => if type(c) == str { upper(c) } else { c }) }
}
#let cau-nc(
  cau, cot-trai, cot-phai, dap-an: none, diem: none, hinh: none,
  lo-da: none, loi-giai: none, lo-giai: auto, cham: auto, trong-dong: auto,
  dau-cot: none, rong-phai: auto, o-dien: false, khoa-pa: false,
  fig-pos: "right", fig-width: auto, lines: 0, cho-trong: 0pt,
  num: auto, prefix: auto, boxed: false,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto,
) = {
  let da = nb-da-nc(dap-an)
  assert(da.len() == 0 or da.len() == cot-trai.len(),
    message: "nc: dap-an có " + str(da.len()) + " chữ cái nhưng cột trái có " + str(cot-trai.len()) + " ý")
  assert(cot-phai.len() <= nb-chu-nc.len(), message: "nc: cột phải tối đa " + str(nb-chu-nc.len()) + " kết quả")
  for c in da {
    assert(c in nb-chu-nc.slice(0, cot-phai.len()), message: "nc: đáp án \"" + c + "\" không có trong cột phải")
  }
  nb-ghi-da("nc", da, khoa: khoa-pa)
  nb-khung-cau(boxed, {
    let hinh-giai = if hinh-giai != none { hinh-giai } else { fig-giai }
    voi-hinh({ nb-dau-cau(diem: diem, prefix: prefix, num: num); cau }, hinh,
      vi-tri: fig-pos, be-rong: fig-width, duoi: {
    context {
      let k = nb-he-so-gian()
      let hien = nb-da-hien(lo-da) and da.len() > 0
      let trai = nb-ep-ds(cot-trai, trong-dong)
      let phai = nb-cham-ds(nb-ep-ds(cot-phai, trong-dong), cham)
      let net = 0.5pt + luma(35%)
      let o-trai(i) = if i < trai.len() {
        [#nb-the([#(i + 1)]) #trai.at(i)]
        if hien {
          h(6pt)
          // outset: nền không làm hàng cao thêm khi đáp án hiện ra
          box(fill: nb-luc.lighten(86%), radius: 3pt, inset: (x: 6pt), outset: (y: 2.5pt),
            text(size: 0.84em, weight: "bold", fill: nb-luc)[→ #da.at(i)])
        }
      }
      let o-phai(i) = if i < phai.len() {
        let dung = hien and nb-chu-nc.at(i) in da
        table.cell(fill: if dung { nb-luc.lighten(87%) } else { none })[#nb-the(nb-chu-nc.at(i), mau: if dung { nb-luc } else { auto }) #phai.at(i)]
      }
      layout(kich => {
        // cột phải vừa đủ kết quả dài nhất, trong khoảng 24% .. 50% bề rộng
        let w = if rong-phai != auto { rong-phai } else {
          let r = calc.max(0pt, ..phai.enumerate().map(((i, x)) => measure([#nb-the(nb-chu-nc.at(i)) #x]).width)) + 14pt
          calc.min(calc.max(r, kich.width * 24%), kich.width * 50%)
        }
        // bản in: cả bảng nằm trọn một trang; trình chiếu: được ngắt màn, hàng sát hơn
        let sach = nb-la-sach(_ho-so.get())
        block(width: 100%, above: 8pt * k, below: 8pt * k, breakable: not sach, {
          set par(justify: false, first-line-indent: 0pt)
          table(
            columns: (1fr, w), align: left + horizon, stroke: net, inset: (x: 6pt, y: if sach { 5pt * k } else { 4pt }),
            ..if dau-cot != none { dau-cot.map(c => align(center, strong(c))) } else { () },
            ..range(calc.max(trai.len(), phai.len())).map(i => (o-trai(i), o-phai(i))).flatten().map(o => if o == none { [] } else { o }),
          )
        })
      })
      if o-dien and nb-hien-o() and not hien {
        [#nb-nhan([Trả lời], [Answer]): ]
        range(trai.len()).map(i => [#(i + 1) – #box(width: 19pt, height: 17pt, stroke: 0.8pt + nb-xanh, radius: 2pt, baseline: 25%)]).join(h(12pt))
      }
    }
    })
    nb-chua-dong(lines, lo-da)
    context if nb-cho-trong-bat() and cho-trong > 0pt and not nb-da-hien(lo-da) {
      nb-cho-trong-ke(cho-trong)
    }
    nb-hien-giai(loi-giai, if lo-giai == auto { lo-da } else { lo-giai },
      hinh: hinh-giai, vi-tri: fig-giai-pos, be-rong: fig-giai-width)
  },
  )
}

// ---------- Thân chung cho các dạng "kiểu tự luận" (TL / HĐ / VDTT) ----------
// dau: thẻ đầu câu; loi-giai: chỉ hiện khi bật đáp án;
// cho-trong: chừa chỗ trống khi in đề, có hàng chấm cách 0.75cm.
#let nb-than-tl(dau, cau, loi-giai, cho-trong, lo-da, hinh: none,
  fig-pos: "right", fig-width: auto,
  hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto,
  nhan-giai: auto) = context block(
  width: 100%, above: 10pt * nb-he-so-gian(), below: 10pt * nb-he-so-gian(),
  {
    voi-hinh({ dau; cau }, hinh, vi-tri: fig-pos, be-rong: fig-width)
    context {
      if nb-da-hien(lo-da) and loi-giai != none {
        nb-khoi-giai(loi-giai, hinh: hinh-giai, vi-tri: fig-giai-pos,
          be-rong: fig-giai-width, nhan: nhan-giai)
      } else {
        let t = nb-trong-tl.get()
        if nb-cho-trong-bat() and t.bat {
          let cao = if cho-trong > 0pt { cho-trong } else { t.cao }
          if cao > 0pt { nb-cho-trong-ke(cao) }
        }
      }
    }
  },
)

// Thẻ đầu câu có nhãn + bộ đếm + màu RIÊNG (HĐ, Vận dụng).
#let nb-dau-rieng(nhan, bd, mau, diem) = {
  nb-the([#nhan#_so-moi(bd)], mau: mau)
  if diem != none {
    text(weight: "bold", fill: mau, size: 0.86em)[ (#diem #nb-nhan([điểm], [points]))]
  }
  h(6pt)
}

// Thẻ đầu câu KHÔNG đánh số + màu RIÊNG (Khám phá, Trải nghiệm, Thảo luận —
// dạng hoạt động một-lần của SGK, nhãn không mang số thứ tự).
#let nb-dau-nhan(nhan, mau, diem) = {
  nb-the([#nhan], mau: mau)
  if diem != none {
    text(weight: "bold", fill: mau, size: 0.86em)[ (#diem #nb-nhan([điểm], [points]))]
  }
  h(6pt)
}

// ---------- TL: tự luận ----------
#let cau-tl(cau, loi-giai: none, diem: none, cho-trong: 0pt, hinh: none, lo-da: none,
  fig: none, fig-pos: "right", fig-width: auto,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto) = nb-than-tl(
  nb-dau-cau(diem: diem), cau, loi-giai, cho-trong, lo-da,
  hinh: if hinh != none { hinh } else { fig },
  fig-pos: fig-pos, fig-width: fig-width,
  hinh-giai: if hinh-giai != none { hinh-giai } else { fig-giai },
  fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width,
)

// ---------- HĐ: hoạt động (khởi động / khám phá kiến thức) ----------
// Thẻ "HĐ1", "HĐ2"... — bộ đếm riêng, hình thức như TL (dùng được cot-item
// trong thân câu khi có nhiều ý hỏi).
#let nb-cam-hd = rgb("#d35400")
#let cau-hd(cau, loi-giai: none, diem: none, cho-trong: 0pt, hinh: none, lo-da: none,
  fig: none, fig-pos: "right", fig-width: auto,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto) = nb-than-tl(
  nb-dau-rieng(nb-nhan([HĐ], [Activity ]), _bd-hd, nb-cam-hd, diem), cau, loi-giai, cho-trong, lo-da,
  hinh: if hinh != none { hinh } else { fig },
  fig-pos: fig-pos, fig-width: fig-width,
  hinh-giai: if hinh-giai != none { hinh-giai } else { fig-giai },
  fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width,
)

// ---------- LT: luyện tập (củng cố lý thuyết vừa học) ----------
// Thẻ "Luyện tập 1", "Luyện tập 2"... — DÙNG CHUNG bộ đếm với khung
// #luyen-tap (slide.typ) nên số thứ tự liên tục dù trộn hai kiểu.
#let nb-vang-lt = rgb("#b9770e")
#let cau-lt(cau, loi-giai: none, diem: none, cho-trong: 0pt, hinh: none, lo-da: none,
  fig: none, fig-pos: "right", fig-width: auto,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto) = nb-than-tl(
  nb-dau-rieng(nb-nhan([Luyện tập~], [Practice ]), _bd-lt, nb-vang-lt, diem), cau, loi-giai, cho-trong, lo-da,
  hinh: if hinh != none { hinh } else { fig },
  fig-pos: fig-pos, fig-width: fig-width,
  hinh-giai: if hinh-giai != none { hinh-giai } else { fig-giai },
  fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width,
)

// ---------- VDTT: vận dụng thực tế ----------
// Thẻ "Vận dụng 1", "Vận dụng 2"... — bộ đếm riêng, hình thức như TL.
#let nb-tim-vdtt = rgb("#8e44ad")
#let cau-vdtt(cau, loi-giai: none, diem: none, cho-trong: 0pt, hinh: none, lo-da: none,
  fig: none, fig-pos: "right", fig-width: auto,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto) = nb-than-tl(
  nb-dau-rieng(nb-nhan([Vận dụng~], [Application ]), _bd-vdtt, nb-tim-vdtt, diem), cau, loi-giai, cho-trong, lo-da,
  hinh: if hinh != none { hinh } else { fig },
  fig-pos: fig-pos, fig-width: fig-width,
  hinh-giai: if hinh-giai != none { hinh-giai } else { fig-giai },
  fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width,
)

// ---------- 3 HÌNH THỨC HOẠT ĐỘNG SGK — KHÔNG đánh số (Kết nối tri thức) ----
// Nhãn "Khám phá" / "Trải nghiệm" / "Thảo luận" như thẻ HĐ nhưng KHÔNG mang số
// thứ tự (hoạt động một-lần); hình thức thân như TL (dùng được cot-item, hình,
// lời giải, lo-da…). Mỗi loại một màu riêng.
#let nb-luc-kham-pha = rgb("#16a085")     // xanh lục (khám phá)
#let cau-kham-pha(cau, loi-giai: none, diem: none, cho-trong: 0pt, hinh: none, lo-da: none,
  fig: none, fig-pos: "right", fig-width: auto,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto) = nb-than-tl(
  nb-dau-nhan(nb-nhan([Khám phá], [Explore]), nb-luc-kham-pha, diem), cau, loi-giai, cho-trong, lo-da,
  hinh: if hinh != none { hinh } else { fig },
  fig-pos: fig-pos, fig-width: fig-width,
  hinh-giai: if hinh-giai != none { hinh-giai } else { fig-giai },
  fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width,
)

#let nb-luc-trai-nghiem = rgb("#27ae60")  // xanh lá (trải nghiệm)
#let cau-trai-nghiem(cau, loi-giai: none, diem: none, cho-trong: 0pt, hinh: none, lo-da: none,
  fig: none, fig-pos: "right", fig-width: auto,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto) = nb-than-tl(
  nb-dau-nhan(nb-nhan([Trải nghiệm], [Experience]), nb-luc-trai-nghiem, diem), cau, loi-giai, cho-trong, lo-da,
  hinh: if hinh != none { hinh } else { fig },
  fig-pos: fig-pos, fig-width: fig-width,
  hinh-giai: if hinh-giai != none { hinh-giai } else { fig-giai },
  fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width,
)

#let nb-lam-thao-luan = rgb("#2980b9")    // xanh dương (thảo luận)
#let cau-thao-luan(cau, loi-giai: none, diem: none, cho-trong: 0pt, hinh: none, lo-da: none,
  fig: none, fig-pos: "right", fig-width: auto,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto) = nb-than-tl(
  nb-dau-nhan(nb-nhan([Thảo luận], [Discussion]), nb-lam-thao-luan, diem), cau, loi-giai, cho-trong, lo-da,
  hinh: if hinh != none { hinh } else { fig },
  fig-pos: fig-pos, fig-width: fig-width,
  hinh-giai: if hinh-giai != none { hinh-giai } else { fig-giai },
  fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width,
)

// ---------- HĐKP: hoạt động khám phá DẪN NHẬP vào bài mới -------------------
// Câu hỏi mở đầu, chỉ gợi mở để dẫn vào kiến thức mới — KHÔNG buộc có lời
// giải. Khai `loi-giai:` thì khối gợi ý ghi **"Gợi ý"** chứ không phải
// "Hướng dẫn giải" (đây là điểm khác duy nhất so với các dạng còn lại).
// KHÔNG đánh số (hoạt động một-lần), nhãn mặc định "Khám phá" — đổi được
// bằng `nhan:` (vd `nhan: [HĐ1]`, `nhan: [Mở đầu]`).
// ⚠ KHÁC `cau-kham-pha`: dạng kia là hoạt động khám phá TRONG bài (màu xanh
// lục, lời giải ghi "Hướng dẫn giải"); dạng này màu hồng sen, dùng để MỞ BÀI.
#let nb-hong-hdkp = rgb("#c2185b")        // hồng sen (khám phá dẫn nhập)
#let cau-hdkp(cau, loi-giai: none, diem: none, cho-trong: 0pt, hinh: none, lo-da: none,
  nhan: auto, nhan-giai: auto,
  fig: none, fig-pos: "right", fig-width: auto,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto) = nb-than-tl(
  nb-dau-nhan(if nhan == auto { nb-nhan([Khám phá], [Explore]) } else { nhan }, nb-hong-hdkp, diem),
  cau, loi-giai, cho-trong, lo-da,
  hinh: if hinh != none { hinh } else { fig },
  fig-pos: fig-pos, fig-width: fig-width,
  hinh-giai: if hinh-giai != none { hinh-giai } else { fig-giai },
  fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width,
  nhan-giai: if nhan-giai == auto { nb-nhan([Gợi ý], [Hint]) } else { nhan-giai },
)

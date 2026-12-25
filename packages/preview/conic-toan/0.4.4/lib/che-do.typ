// =====================================================================
// che-do.typ — MỘT FILE NGUỒN, BA KIỂU PDF (hồ sơ hiển thị)
//
//   "dethi"   : dạng đề thi/sách A4 — MC, TF, SA, TL ẩn đáp án + lời giải;
//               riêng VÍ DỤ vẫn hiện lời giải.
//   "loigiai" : dạng A4 — tất cả hiện lời giải, đánh dấu đáp án.
//   "beamer"  : trình chiếu — MỖI CÂU MỘT SLIDE: hiện đề → lời giải hiện
//               dần theo từng dấu \ (xuống dòng) → cuối cùng đánh dấu đáp án.
// (Tên cũ "de-thi", "loi-giai" vẫn được chấp nhận.)
//
// Cách dùng (xem de-mau.typ):
//   #let ho-so = sys.inputs.at("ho-so", default: "dethi")
//   #show: de-toan.with(ho-so: ho-so, tieu-de: [...], ...)
//   rồi gọi THẲNG #vd/#tn/#ds/#tln/#tl/#hd/#lt/#vdtt/#phan — các hàm tự
//   nhận biết hồ sơ hiển thị, KHÔNG cần khai báo gì thêm.
//   (tn = trắc nghiệm, ds = đúng sai, tln = trả lời ngắn, tl = tự luận,
//    hd = hoạt động, lt = luyện tập, vdtt = vận dụng thực tế;
//    tên cũ mc/tf/sa và dòng tao-cau-hoi cũ vẫn dùng được)
// =====================================================================
#import "slide.typ": slide, muc, bai-giang, lo, vi-du, loi-giai, _ho-so, nb-la-sach, _buoc-ht, gian-dong, nb-gd, nb-dat-gian, nb-he-so-gian, nb-gian-ht, _bd-cau, cao-that, nb-cao-that, _chong-net, voi-cao-that, nb-vung-than, nb-tieng-anh, nb-nhan
#import "cau-hoi.typ": cau-mc, cau-tf, cau-sa, cau-nc, nb-chu-nc, nb-da-nc, cau-tl, cau-hd, cau-lt, cau-vdtt, cau-kham-pha, cau-trai-nghiem, cau-thao-luan, cau-hdkp, bat-dap-an, tat-dap-an, voi-hinh, True, Dung, nb-la-y

// Gộp tham số kiểu mới / kiểu cũ: ưu tiên giá trị kiểu mới nếu được đặt.
#let nb-uu-tien(moi, cu) = if moi != none { moi } else { cu }

#let nb-xanh = rgb("#0f4c81")
#let nb-luc = rgb("#1e8449")
#let nb-do = rgb("#a93226")
// giữ tham chiếu đến môi trường lời giải (vì tham số cùng tên sẽ che nó)
#let nb-mt-loi-giai = loi-giai

// Mã đề khai ở de-toan -> lưu vào state để #bang-dap-an tự lấy (khỏi nhập tay).
#let nb-ma-de = state("bg-ma-de", none)

// =====================================================================
// HOÁN VỊ (TRỘN ĐỀ) — công tắc đặt Ở ĐẦU FILE ĐỀ
// ---------------------------------------------------------------------
// Cách dùng (khung một file ngân hàng / một đề thi):
//     #let ho-so = sys.inputs.at("ho-so", default: "dethi")
//     #let hoan-vi = false        // <- ĐỔI THÀNH true LÀ TRỘN
//     #show: de-toan.with(ho-so: ho-so, ma-de: "0101", hoan-vi: hoan-vi)
//
// NGUYÊN TẮC (chốt 08/2026):
//   • Hoán vị các CÂU trong cùng MỘT NHÓM THỂ LOẠI: nhóm tn xáo với nhau,
//     nhóm ds xáo với nhau, nhóm tln, nhóm nc cũng vậy. Câu tl GIỮ NGUYÊN thứ tự.
//     "Nhóm" = dãy câu CÙNG LOẠI đứng liền nhau (chỉ cách nhau bằng dòng
//     trống). Gặp #phan, một đoạn văn xen giữa, một câu tl... là hết nhóm và
//     sang nhóm mới ⇒ câu KHÔNG BAO GIỜ nhảy qua tiêu đề phần.
//   • Hoán vị 4 PHƯƠNG ÁN A/B/C/D của câu tn. Các Ý a/b/c/d của câu ds GIỮ
//     NGUYÊN, KHÔNG hoán vị (ý sau thường dựa vào ý trước).
//   • Chỉ chạy ở bản in A4 (dethi/loigiai); trình chiếu beamer không trộn.
//   • dethi và loigiai cùng mầm ⇒ RA CÙNG MỘT THỨ TỰ, bảng đáp án luôn khớp.
//
// hoan-vi: false (mặc định) | true (trộn cả câu lẫn phương án)
//          | "cau" (chỉ trộn thứ tự câu) | "pa" (chỉ trộn phương án)
// mam:     MÃ TRỘN — auto (mặc định) = băm từ `ma-de`, nên hai mã đề 0101 /
//          0102 tự cho hai thứ tự khác nhau; đặt tay `mam: 7` để ghi đè.
//
// GIỚI HẠN đã biết:
//   • Câu tn viết theo FORM CŨ `dap-an: "B"` (chữ cái) KHÔNG được trộn phương
//     án — trộn sẽ lệch đáp án. Muốn trộn thì bọc phương án đúng bằng True(...).
//   • `khoa-pa: true` ở một câu tn ⇒ riêng câu đó giữ nguyên thứ tự phương án.
// =====================================================================

// ---------- Bộ sinh số giả ngẫu nhiên TẤT ĐỊNH (LCG 32 bit) ----------
// Typst không có random. Dùng LCG để CÙNG một mầm luôn cho CÙNG một kết quả —
// nhờ vậy bản dethi và bản loigiai (hai lần biên dịch khác nhau) trộn giống hệt.
#let nb-hv-m = 2147483648
#let nb-hv-tiep(s) = calc.rem(1103515245 * s + 12345, nb-hv-m)

// Chuẩn hoá mầm: số / chuỗi / nội dung / none -> số nguyên không âm (băm djb2).
#let nb-hv-mam(x) = {
  if x == none or x == auto { return 20250101 }
  if type(x) == int { return calc.rem(calc.abs(x), nb-hv-m) }
  let s = if type(x) == str { x } else { repr(x) }
  let h = 5381
  for c in s.clusters() {
    h = calc.rem(h * 33 + str.to-unicode(c), nb-hv-m)
  }
  h
}

// Xáo một mảng theo mầm — RÚT ngẫu nhiên không hoàn lại (khỏi gán theo chỉ số).
#let nb-hv-xao(mang, mam) = {
  let con = mang
  let kq = ()
  let s = nb-hv-tiep(nb-hv-mam(mam) + 1013904223)
  while con.len() > 0 {
    s = nb-hv-tiep(s)
    let j = calc.rem(calc.quo(s, 65536), con.len())
    kq.push(con.at(j))
    con = con.slice(0, j) + con.slice(j + 1)
  }
  kq
}

// ---------- Nhãn nhận diện câu (đánh dấu chỗ được phép xáo) ----------
#let nb-hv-nhan = (tn: <bg-cau-tn>, ds: <bg-cau-ds>, tln: <bg-cau-tln>, nc: <bg-cau-nc>)
#let nb-gan-tn(c) = [#c <bg-cau-tn>]
#let nb-gan-ds(c) = [#c <bg-cau-ds>]
#let nb-gan-tln(c) = [#c <bg-cau-tln>]
#let nb-gan-nc(c) = [#c <bg-cau-nc>]

// Phần tử "trắng" giữa hai câu (dòng trống, xuống dòng, khoảng trắng,
// metadata) — bỏ qua khi gom nhóm và LUÔN giữ nguyên vị trí lúc ghép lại.
#let nb-hv-f-space = [ ].func()
#let nb-hv-trong(c) = {
  if type(c) == str { return c.trim() == "" }
  if type(c) != content { return false }
  let f = c.func()
  f == nb-hv-f-space or f == parbreak or f == linebreak or f == metadata
}

// Loại của một phần tử: "tn" | "ds" | "tln" | "nc" | none.
// Nếu markup bọc câu trong một sequence MỘT phần tử thì bóc thêm một lớp.
#let nb-hv-loai(c) = {
  if type(c) != content { return none }
  let l = c.at("label", default: none)
  if l == nb-hv-nhan.tn { return "tn" }
  if l == nb-hv-nhan.ds { return "ds" }
  if l == nb-hv-nhan.tln { return "tln" }
  if l == nb-hv-nhan.nc { return "nc" }
  if l == none and c.has("children") {
    let ct = c.children.filter(x => not nb-hv-trong(x))
    if ct.len() == 1 { return nb-hv-loai(ct.first()) }
  }
  none
}

// ---------- Xáo THỨ TỰ CÂU trong thân tài liệu ----------
// Duyệt các phần tử cấp cao nhất, gom từng DÃY LIỀN NHAU cùng loại rồi hoán vị
// các phần tử của dãy đó TẠI CHỖ (vị trí nào là câu tn thì sau khi trộn vẫn là
// câu tn). Phần tử không nhận diện được giữ nguyên vị trí ⇒ nếu vì lý do nào đó
// không nhận ra câu, tài liệu vẫn dựng đúng y như khi tắt trộn.
#let nb-hv-xao-than(than, mam) = {
  if type(than) != content or not than.has("children") { return than }
  let cs = than.children
  let n = cs.len()
  let kq = ()
  let nhom = 0
  let i = 0
  while i < n {
    let loai = nb-hv-loai(cs.at(i))
    if loai == none {
      kq.push(cs.at(i))
      i = i + 1
    } else {
      // gom dãy: các câu CÙNG loại, chỉ được cách nhau bằng phần tử trắng
      let vt = ()
      let cuoi = i
      let j = i
      while j < n {
        let lj = nb-hv-loai(cs.at(j))
        if lj == loai {
          vt.push(j)
          cuoi = j
          j = j + 1
        } else if nb-hv-trong(cs.at(j)) {
          j = j + 1
        } else {
          break
        }
      }
      nhom = nhom + 1
      let cac = vt.map(k => cs.at(k))
      let moi = if cac.len() > 1 { nb-hv-xao(cac, nb-hv-mam(mam) + nhom * 7919) } else { cac }
      let d = 0
      for k in range(i, cuoi + 1) {
        if vt.contains(k) {
          kq.push(moi.at(d))
          d = d + 1
        } else {
          kq.push(cs.at(k))
        }
      }
      i = cuoi + 1
    }
  }
  if kq.len() == 0 { than } else { kq.join() }
}

// Trạng thái để #tn biết có xáo phương án hay không (và xáo theo mầm nào).
//   bat: xáo PHƯƠNG ÁN · cau: xáo THỨ TỰ CÂU · mam: mầm chung.
// Khoá `cau` để các lệnh bố cục (#chia-2-cot, #chia-2-cot-lech) tự xáo lại
// phần thân NẰM TRONG cột — vì thân đó đã bị bọc thành MỘT phần tử nên vòng
// duyệt ở #de-toan không nhìn thấy các câu bên trong.
#let nb-hv = state("bg-hoan-vi", (bat: false, cau: false, mam: 0))

// Tách công tắc hoan-vi thành hai cờ: xáo CÂU và xáo PHƯƠNG ÁN.
#let nb-hv-che(h) = (
  cau: h == true or h == "cau" or h == "ca-hai",
  pa: h == true or h == "pa" or h == "ca-hai",
)

// Dùng như một show-rule RIÊNG khi tài liệu không đi qua #de-toan:
//   #show: hoan-vi-de.with(true)
//   #show: hoan-vi-de.with(true, mam: "0102")
// (Đi qua #de-toan thì chỉ cần tham số hoan-vi: — khỏi gọi hàm này.)
#let hoan-vi-de(bat, mam: auto, body) = {
  let che = nb-hv-che(bat)
  let m = nb-hv-mam(mam)
  nb-hv.update((bat: che.pa, cau: che.cau, mam: m))
  if che.cau { nb-hv-xao-than(body, m) } else { body }
}

// ---------- Tách lời giải thành từng dòng ----------
// Nhận nội dung có dấu \ (hoặc mảng nội dung), trả về mảng các dòng.
#let tach-dong(nd) = {
  if nd == none { return () }
  if type(nd) == array { return nd }
  if type(nd) == content and nd.has("children") {
    let phan = ()
    let dong = ()
    for c in nd.children {
      if c.func() == linebreak or c.func() == parbreak {
        phan.push(dong.join())
        dong = ()
      } else {
        dong.push(c)
      }
    }
    phan.push(dong.join())
    return phan.filter(p => p != none)
  }
  (nd,)
}

// ---------- Ngắt lời giải dài sang slide mới (chỉ tác dụng ở beamer) ----------
// Đặt #sang-man trên MỘT DÒNG RIÊNG trong lời giải:
//   loi-giai: [dòng 1 \ dòng 2 \ #sang-man \ dòng 3 \ ...]
// => "dòng 3" trở đi chuyển sang slide kế tiếp (nhãn "Hướng dẫn giải (tiếp)"),
// tránh lời giải tràn trang làm sinh trang đệm trắng khi hiện từng bước.
// Ở bản A4 ("dethi"/"loigiai"), dấu này được bỏ qua.
#let sang-man = metadata("bg-sang-man")

#let nb-co-sang-man(d) = {
  if type(d) != content { return false }
  if d.func() == metadata { return d.value == "bg-sang-man" }
  if d.has("children") { d.children.any(c => nb-co-sang-man(c)) } else { false }
}

#let nb-khoang-trang = [ ].func()

// Dòng "rỗng" — chỉ gồm khoảng trắng / dấu ngắt / metadata (không in ra gì).
#let nb-dong-trong(d) = {
  if d == none { return true }
  if type(d) != content { return false }
  let f = d.func()
  if f == nb-khoang-trang or f == linebreak or f == parbreak or f == metadata {
    return true
  }
  if f == text { return d.text.trim() == "" }
  if d.has("children") { return d.children.all(c => nb-dong-trong(c)) }
  false
}

// Cắt MỘT dòng tại dấu #sang-man đầu tiên -> (trước, sau, có-cắt-được).
// ⚠️ Lỗi cũ (09/08/2026): `tach-man` coi CẢ DÒNG chứa dấu là dấu ngắt rồi
// VỨT ĐI. Người soạn viết `... hết ý.` xuống dòng rồi `#sang-man \` (không có
// dấu \ ở cuối dòng chữ) thì cả câu chữ đó BIẾN MẤT khỏi trình chiếu. Nay cắt
// đôi tại dấu, giữ nguyên phần chữ hai bên.
// Chỉ cắt ở lớp con TRỰC TIẾP để không bóc mất lớp bọc (strong, emph...);
// dấu nằm sâu hơn thì trả `false` và dòng được giữ nguyên (dấu vô hình, chỉ
// mất tác dụng ngắt màn) — thà không ngắt còn hơn mất chữ.
#let nb-cat-sang-man(d) = {
  if type(d) != content { return (d, none, false) }
  if d.func() == metadata {
    return if d.value == "bg-sang-man" { (none, none, true) } else { (d, none, false) }
  }
  if not d.has("children") { return (d, none, false) }
  let truoc = ()
  let sau = ()
  let co = false
  for c in d.children {
    if co { sau.push(c) }
    else if (type(c) == content and c.func() == metadata
             and c.value == "bg-sang-man") { co = true }
    else { truoc.push(c) }
  }
  if not co { (d, none, false) } else { (truoc.join(), sau.join(), true) }
}

// Tách lời giải thành các màn; mỗi màn là một mảng dòng.
#let tach-man(nd) = {
  let man = ()
  let ht = ()
  for d in tach-dong(nd) {
    let con = d
    let dau = true   // lần lặp đầu: `con` còn là NGUYÊN dòng ban đầu
    while con != none {
      let (truoc, sau, co) = nb-cat-sang-man(con)
      // mảnh cắt ra chỉ toàn khoảng trắng thì bỏ; dòng nguyên thì giữ y như cũ
      if (dau and not co) or not nb-dong-trong(truoc) { ht.push(truoc) }
      if not co { con = none } else {
        if ht.len() > 0 { man.push(ht) }
        ht = ()
        con = sau
      }
      dau = false
    }
  }
  if ht.len() > 0 { man.push(ht) }
  if man.len() == 0 { ((),) } else { man }
}

// Ghép lại thành một khối (dùng cho bản A4) — bỏ các dấu #sang-man nhưng
// GIỮ nguyên chữ nằm cùng dòng với dấu (đi chung một đường với tach-man).
#let nb-ghep(nd) = {
  if nd == none { return none }
  let dong = ()
  for mk in tach-man(nd) { dong += mk }
  if dong.len() == 0 { return none }
  dong.join(linebreak())
}

// ---------- Lời giải hiện dần từng dòng (dùng trong slide) ----------
// Khung hiện từ bước `tu`; dòng thứ i hiện ở bước tu + i.
// gian: giãn dòng trong lời giải — ĐỘ DÀI tuyệt đối (mốc 0.95em, ~150% so với
//   thân slide 0.62em) để phân số, căn thức chồng tầng không dính vào nhau.
//   `auto` (mặc định) = 0.95em × hệ số giãn dòng hiện hành.
// gian-dong: HỆ SỐ giãn dòng riêng cho khung này (auto = lấy hệ số toàn tài
//   liệu do #bai-giang/#de-toan/#gian-dong đặt).
// do: true -> dựng SẴN mọi bước (không qua #lo) để ĐO chiều cao lúc cuối bài;
//   dùng cho bộ tự ngắt màn, không phải để hiển thị.
#let giai-buoc(nd, tu: 2, nhan: auto, gian: auto, gian-dong: auto,
  do: false) = {
  let dong = tach-dong(nd)
  if dong.len() == 0 { return }
  let khung = block(
    width: 100%, inset: (left: 11pt, top: 5pt, bottom: 5pt),
    stroke: (left: 2.5pt + nb-luc), above: 10pt,
    context {
      let k = if gian-dong == auto { nb-he-so-gian() } else { gian-dong }
      let g = if gian == auto { 0.95em * k } else { gian }
      set par(leading: g, spacing: nb-gd.get().at("doan", default: 1.2em) * k)
      align(center, text(fill: nb-luc, weight: "bold", size: 0.84em,
        if nhan == auto { [#nb-nhan([Hướng dẫn giải], [Solution]). ] } else { nhan }))
      dong.at(0)
      for i in range(1, dong.len()) {
        // width: 100% — block để `auto` thì CO theo nội dung, khiến
        // `#align(center, ...)` từ dòng thứ hai trở đi bị dồn trái ở beamer.
        let b = block(width: 100%, above: g, dong.at(i))
        if do { b } else { lo(tu + i, b) }
      }
    },
  )
  if do { khung } else { lo(tu, khung) }
}

// ---------- Ghi đè giãn dòng cho MỘT câu ----------
// gd == auto -> giữ nguyên; ngược lại nhân hệ số gd vào leading NỀN của hồ sơ.
#let nb-voi-gian(gd, nd) = if gd == auto { nd } else {
  context {
    let g = nb-gd.get()
    // giãn CẢ khoảng cách dòng lẫn khoảng cách đoạn (dòng trống trong nội dung)
    set par(leading: g.nen * gd, spacing: g.at("doan", default: 1.2em) * gd)
    nd
  }
}

// ---------- Thiết lập tài liệu theo hồ sơ ----------
// Chuẩn hoá tên hồ sơ: "de-thi" -> "dethi", "LoiGiai" -> "loigiai"...
#let nb-chuan-ho-so(hs) = lower(hs).replace("-", "").replace("_", "")

#let de-toan(
  ho-so: "dethi",
  tieu-de: auto,
  tieu-de-ngan: none,  // tên bài rút gọn ở header mọi slide (chỉ dùng ở beamer)
  nen: "trang",        // nền slide beamer: "trang" | "kem" | "xanh-nhat"
                       // | "luc-nhat" | "xam" | màu tuỳ ý (bản A4 luôn trắng)
  mon: none,           // vd [MÔN TOÁN 12]
  thoi-gian: none,     // vd "90 phút"
  truong: none,        // vd [SỞ GD&ĐT ... \ TRƯỜNG THPT ...]
  ma-de: none,
  // ----- 3 thông tin header đề thi: CHỈ hiện khi được khai báo -----
  hien-ho-ten: false,  // true -> dòng "Họ và tên thí sinh: ..."
  sbd: none,           // hiện dòng số báo danh / lớp:
                       //   none | false  -> ẩn
                       //   true  | "sbd" -> "Số báo danh: ..."
                       //   "lop"         -> "Lớp: ..."
  hien-ma-de: false,   // true -> ô "Mã đề ..." (dùng giá trị ma-de nếu có)
  thong-tin-hs: true,  // true: đề thi thật — có "(Đề thi có N trang)" (bản dethi)
                       // và "(Đề thi có N trang)"; false: tài liệu bài học
  ti-le-chu: 1.0,      // HỆ SỐ PHÓNG CỠ CHỮ THÂN NỘI DUNG (toàn file) —
                       // 1.0 giữ nguyên; >1 to hơn, <1 nhỏ đi. Áp dụng cho
                       // cả 3 hồ sơ (beamer + A4 dethi/loigiai).
  gian-dong: 1.0,      // HỆ SỐ GIÃN DÒNG (toàn file) — 1.0 = mốc mặc định
                       // (A4 đề thi 0.65em, trình chiếu 0.62em); 1.25 = giãn
                       // thêm 25%; 0.9 = thu lại 10%. Tăng khi phân số/căn
                       // thức nhiều tầng làm hai dòng dính nhau. Đổi giữa
                       // bài: #gian-dong(1.4); riêng một câu: tham số
                       // gian-dong: của #vd/#tn/#ds/#tln/#tl/#hd/#lt/#vdtt.
  mau-cong-thuc: auto, // MÀU MỌI CÔNG THỨC trong $...$ (toàn file) — auto = thừa
                       // kế màu chữ (đen ở thân, trắng ở tiêu đề); đặt màu cụ
                       // thể để nhuộm tất cả. Dùng chung cho cả 3 hồ sơ.
  tieng-anh: false,    // true = đổi mọi nhãn MẶC ĐỊNH do lib sinh sang English
  hoan-vi: false,      // TRỘN ĐỀ — xem khối "HOÁN VỊ" ở đầu file này:
                       //   false (mặc định) = giữ nguyên thứ tự soạn;
                       //   true  = trộn thứ tự CÂU (theo nhóm tn/ds/tln, câu
                       //           tl giữ nguyên) VÀ trộn phương án A/B/C/D
                       //           của câu tn (ý a/b/c/d của ds giữ nguyên);
                       //   "cau" = chỉ trộn thứ tự câu;
                       //   "pa"  = chỉ trộn phương án.
                       // Chỉ tác dụng ở bản in A4 (dethi/loigiai).
  mam: auto,           // MÃ TRỘN: auto = băm từ `ma-de` (mã đề khác ⇒ thứ tự
                       // khác); hoặc số/chuỗi tuỳ ý để ghi đè.
  phu-de: none, gv: none, ngay: none,
  body,
) = {
  let hs = nb-chuan-ho-so(ho-so)
  nb-tieng-anh.update(tieng-anh)
  let tieu-de = if tieu-de == auto { nb-nhan([ĐỀ KIỂM TRA], [TEST]) } else { tieu-de }
  nb-ma-de.update(ma-de)   // lưu mã đề để #bang-dap-an tự đồng bộ
  // ----- Hoán vị (trộn đề): chỉ ở bản in A4, beamer giữ nguyên bài giảng -----
  let nb-che = nb-hv-che(hoan-vi)
  let nb-mam = nb-hv-mam(if mam == auto { ma-de } else { mam })
  nb-hv.update((bat: nb-che.pa and hs != "beamer", cau: nb-che.cau and hs != "beamer", mam: nb-mam))
  let body = if nb-che.cau and hs != "beamer" { nb-hv-xao-than(body, nb-mam) } else { body }
  if hs == "beamer" {
    bai-giang(tieu-de: tieu-de, tieu-de-ngan: tieu-de-ngan, nen: nen,
      ti-le-chu: ti-le-chu, gian-dong: gian-dong, mau-cong-thuc: mau-cong-thuc,
      tieng-anh: tieng-anh, phu-de: phu-de, gv: gv, ngay: ngay, {
      bat-dap-an()
      body
    })
  } else {
    // Ghi hồ sơ vào trạng thái để các hàm câu hỏi (vd/tn/ds/...) tự nhận
    // biết đang ở bản A4; mọi #lo(n) trên bản in đều hiện đủ.
    _ho-so.update("sach" + hs)
    _buoc-ht.update(1000000)
    set page(
      paper: "a4",
      margin: (x: 1.8cm, top: 1.6cm, bottom: 2.2cm),
      footer: context align(center, text(size: 9pt, fill: luma(35%), {
        [#nb-nhan([Trang], [Page]) #counter(page).display() / #counter(page).final().first()]
        if ma-de != none { [ — #nb-nhan([Mã đề], [Test code]) #ma-de] }
      })),
    )
    set text(size: 11pt * ti-le-chu, lang: if tieng-anh { "en" } else { "vi" })
    show math.equation: it => {
      if mau-cong-thuc == auto { it } else {
        set text(fill: mau-cong-thuc)
        it
      }
    }
    // 0.65em = leading mặc định của Typst -> gian-dong: 1.0 giữ y nguyên bố cục.
    nb-dat-gian(0.65em, gian-dong)
    set par(justify: true, leading: 0.65em * gian-dong, spacing: 1.2em * gian-dong)
    // Công thức TRONG DÒNG khai đúng chiều cao nét vẽ (phân số, căn, chỉ số
    // chồng tầng) ⇒ dòng VÀ ô lưới phương án tự nới đúng chỗ cần, khỏi phải
    // đôn `gian-dong` lên 3 rồi làm trống hoác chỗ khác. Tắt: #cao-that(false).
    show math.equation.where(block: false): _chong-net
    if hs == "loigiai" { bat-dap-an() } else { tat-dap-an() }
    // ----- đầu đề thi -----
    grid(
      columns: (1fr, 1.25fr), column-gutter: 14pt,
      align(center, {
        if truong != none {
          text(weight: "bold", size: 10pt, truong)
          v(3pt)
        }
        // Dòng "(Đề thi có N trang)" chỉ dành cho đề thi thật —
        // tài liệu kiểu bài học đặt thong-tin-hs: false là bỏ.
        if thong-tin-hs {
          text(size: 9pt, style: "italic")[(#nb-nhan([Đề thi có], [The test has]) #context [#counter(page).final().first()] #nb-nhan([trang], [pages]))]
        }
      }),
      align(center, {
        text(weight: "bold", size: 12.5pt, fill: nb-xanh, tieu-de)
        if mon != none {
          linebreak()
          text(weight: "bold", size: 11pt, mon)
        }
        if thoi-gian != none {
          linebreak()
          text(size: 9pt, style: "italic")[#nb-nhan([Thời gian làm bài], [Time allowed]): #thoi-gian]
        }
        if ngay != none and hs == "dethi" {
          linebreak()
          text(size: 9pt, style: "italic")[#nb-nhan([Ngày kiểm tra], [Test date]): #ngay]
        }
        if hs == "loigiai" {
          linebreak()
          text(weight: "bold", size: 10.5pt, fill: nb-do,
            nb-nhan([ĐÁP ÁN VÀ LỜI GIẢI CHI TIẾT], [ANSWERS AND DETAILED SOLUTIONS]))
        }
      }),
    )
    // ----- 3 thông tin tuỳ chọn: chỉ hiện mục nào được khai báo -----
    // 0.4.3: gom về MỘT DÒNG như mẫu đề của Sở —
    //   Họ và tên: ………… Số báo danh: ………   [ Mã đề 1101 ]
    // (trước đây họ tên và SBD/lớp nằm hai dòng chồng nhau, ô mã đề bên phải).
    let hien-sbd = sbd != none and sbd != false
    let co-trai = hien-ho-ten or hien-sbd
    if hs == "dethi" and (co-trai or hien-ma-de) {
      v(10pt)
      let cham(w) = box(width: w, repeat[.])
      let nhan-sbd = if sbd == "lop" { nb-nhan([Lớp], [Class]) } else { nb-nhan([Số báo danh], [Candidate number]) }
      let cot-trai = if hien-ho-ten and hien-sbd {
        [#nb-nhan([Họ và tên], [Full name]): #cham(1fr) #h(6pt) #nhan-sbd: #cham(3.2cm)]
      } else if hien-ho-ten {
        [#nb-nhan([Họ và tên thí sinh], [Candidate's full name]): #cham(1fr)]
      } else if hien-sbd {
        [#nhan-sbd: #cham(1fr)]
      }
      let o-ma-de = box(stroke: 0.8pt, inset: (x: 8pt, y: 5pt),
        text(weight: "bold")[#nb-nhan([Mã đề], [Test code]) #if ma-de == none [......] else [#ma-de]])
      if co-trai and hien-ma-de {
        // ô mã đề và dòng chấm cùng một DÒNG chữ ⇒ thẳng hàng theo chân chữ
        block(width: 100%, [#cot-trai #h(12pt) #o-ma-de])
      } else if co-trai {
        cot-trai
      } else {
        align(right, o-ma-de)
      }
    }
    v(8pt)
    line(length: 100%, stroke: 0.7pt)
    v(4pt)
    body
  }
}

// ---------- Bộ hàm câu hỏi theo hồ sơ ----------
// Trả về (vd, tn, ds, tln, tl, phan) có CÙNG cách gọi ở cả 3 hồ sơ
// (kèm bí danh cũ mc/tf/sa để tương thích ngược).
// Trong lời giải, mỗi dấu \ là một bước xuất hiện (chỉ tác dụng ở beamer).
// tieu-de: tiêu đề slide của câu (chỉ dùng ở beamer).

// ---------- HÌNH KÈM LỜI GIẢI LẶP LẠI Ở MỌI MÀN (chỉ beamer) ----------
// `fig-giai:` nhận MỘT hình (dùng cho mọi màn) HOẶC MỘT MẢNG hình — hình thứ i
// dành cho màn thứ i, hết mảng thì giữ hình CUỐI. Mảng là lối soạn câu nhiều ý
// mà mỗi ý một hình: đặt `#sang-man` ở ranh giới giữa các ý, rồi
//   fig-giai: (hinh-y-a, hinh-y-b)
// là mỗi màn hiện đúng hình của ý đang giải.
#let nb-hg-1(hg, i) = {
  if type(hg) != array { hg }
  else if hg.len() == 0 { none }
  else { hg.at(calc.min(i, hg.len() - 1)) }
}

// Bản in A4 KHÔNG có khái niệm màn ⇒ gộp mảng thành một khối (chỉ dùng khi
// KHÔNG ghép được theo từng ý — xem nb-giai-a4-mang).
#let nb-hg-gop(hg) = {
  if type(hg) != array { hg }
  else if hg.len() == 0 { none }
  else if hg.len() == 1 { hg.first() }
  else { hg.map(h => block(h)).join(v(6pt)) }
}

#let nb-la-mang-hinh(hg) = type(hg) == array and hg.len() > 1

// Bản A4 với MẢNG hình: KHÔNG dồn hết hình vào một cột cạnh toàn bộ lời giải
// (làm thế thì hình của ý b) trôi lên ngang tầm lời giải ý a) — cô đã gặp).
// Thay vào đó cắt lời giải theo #sang-man rồi ghép TỪNG ý với hình của ý đó
// thành một khối 2 cột riêng, nối lại bằng parbreak.
// Ý nào vượt quá số hình trong mảng thì KHÔNG có hình — bản in không có màn
// "(tiếp)" nên lặp lại hình cuối chỉ tổ rườm rà.
#let nb-giai-a4-mang(lg, hg, vi-tri, be-rong) = {
  if lg == none { return none }
  let khoi = ()
  for (i, mk) in tach-man(lg).enumerate() {
    if mk.len() == 0 { continue }
    let h = if i < hg.len() { hg.at(i) } else { none }
    khoi.push(voi-hinh(mk.join(linebreak()), h, vi-tri: vi-tri, be-rong: be-rong))
  }
  if khoi.len() == 0 { none } else { khoi.join(parbreak()) }
}

// Hình kèm LỜI GIẢI (mọi dạng câu): fig-giai (bí danh hinh-giai) +
// fig-giai-pos/fig-giai-width — bố cục 2 cột như hình kèm đề.
// tu: bước bắt đầu hiện hình. Màn ĐẦU dùng tu: 2 (bước 1 là đề bài, hình chỉ
//   hiện cùng lời giải); màn "(tiếp)" đánh số bước lại từ 1 nên dùng tu: 1.
// do: true = đang DỰNG THỬ để đo (bỏ lớp `lo`, hiện thẳng) — xem nb-cat-vua.
#let nb-giai-kem-hinh(nd, hg, vi-tri, be-rong, do: false, tu: 2) = voi-hinh(
  nd,
  if hg == none { none } else if do { hg } else { lo(tu, hg) },
  vi-tri: vi-tri, be-rong: be-rong,
)

// Lời giải dài hơn một slide thì hình chỉ nằm ở màn ĐẦU, các màn "(tiếp)"
// trắng hình ⇒ đang chiếu phải nhớ hình vừa xem. Nay hình được LẶP LẠI ở mọi
// màn của cùng một câu (cả màn TỰ NGẮT lẫn màn do #sang-man).
// Tắt cho cả tài liệu: #hinh-moi-man(false); tắt riêng một câu:
//   fig-giai-moi-man: false.
// ⚠️ File cũ nào đã tự chèn hình vào nội dung màn #sang-man thì nay thành HAI
//   hình — bỏ hình chèn tay đó đi, hoặc đặt fig-giai-moi-man: false cho câu đó.
#let nb-hinh-man = state("bg-hinh-moi-man", true)
#let hinh-moi-man(bat) = nb-hinh-man.update(bat)

// Hình dùng cho màn "(tiếp)": auto = theo công tắc chung. CHỈ gọi trong context.
#let nb-hg-tiep(hg, rieng) = {
  let bat = if rieng == auto { nb-hinh-man.get() } else { rieng == true }
  if bat { hg } else { none }
}

// Các slide "(tiếp)" cho những màn lời giải sau màn đầu.
// nhan-dau: nhãn của màn ĐẦU TIÊN khi màn 0 rỗng (đề dài quá nên lời giải bị
//   đẩy hết sang đây) — lúc đó chưa có gì để "tiếp", ghi nhãn thường.
#let nb-man-tiep(man, tieu-de, nhan: auto,
  nhan-dau: auto, gd: auto, cs: (),
  hg: none, hg-pos: "right", hg-width: auto) = {
  let nhan = if nhan == auto { [#nb-nhan([Hướng dẫn giải], [Solution]) (#nb-nhan([tiếp], [continued])). ] } else { nhan }
  let nhan-dau = if nhan-dau == auto { [#nb-nhan([Hướng dẫn giải], [Solution]). ] } else { nhan-dau }
  for (i, mk) in man.slice(1).enumerate() {
    let nh = if i == 0 and man.at(0).len() == 0 { nhan-dau } else { nhan }
    // man.slice(1) nên đây là màn VẬT LÝ số i + 1; hình lấy theo màn LOGIC.
    let li = if cs.len() > i + 1 { cs.at(i + 1) } else { i + 1 }
    slide(tieu-de: tieu-de, so-buoc: calc.max(1, mk.len()))[
      #nb-voi-gian(gd, nb-giai-kem-hinh(
        giai-buoc(mk, tu: 1, nhan: nh, gian-dong: gd),
        nb-hg-1(hg, li), hg-pos, hg-width, tu: 1))
    ]
  }
}

// ---------- 8 DẠNG CÂU DÙNG TRỰC TIẾP Ở MỌI CHẾ ĐỘ ----------
// Các hàm #vd/#tn/#ds/#tln/#tl/#hd/#lt/#vdtt/#phan tự đọc hồ sơ hiển thị
// (do bai-giang/de-toan ghi vào trạng thái) rồi chọn cách dựng:
//   beamer -> mỗi câu một slide, lời giải hiện dần theo từng dấu \;
//   A4     -> khối liên tục (dethi ẩn/loigiai hiện đáp án).
// KHÔNG cần khai báo #let (...) = tao-cau-hoi(...) nữa — import là dùng.
// Trình tự beamer: bước 1 hiện đề — bước 2.. lời giải từng dòng — đánh dấu
// đáp án ở BƯỚC CUỐI màn đầu; các màn #sang-man thành slide "(tiếp)".

// (nb-giai-kem-hinh + công tắc hinh-moi-man đã chuyển LÊN TRÊN, ngay trước
//  nb-man-tiep — closure của nb-man-tiep phải nhìn thấy chúng lúc ĐỊNH NGHĨA.)

// ---------- TỰ NGẮT MÀN KHI LỜI GIẢI TRÀN TRANG (chỉ beamer) ----------
// Bệnh cũ: lời giải cao hơn thân slide thì Typst đẩy phần thừa sang TRANG SAU,
// mà mỗi bước hoạt hình lại in slide LẠI TỪ ĐẦU ⇒ bấm chuyển bước thì thấy
// xen kẽ "đề bài + mấy dòng đầu" — "phần tràn" — "đề bài + mấy dòng đầu" …
// tức ĐỀ BÀI HIỆN LẶP LẠI giữa lời giải. Nay đo trước: dòng nào làm tràn thì
// tự đẩy sang một màn "(tiếp)" y như đặt #sang-man bằng tay.
// Tắt (giữ nếp cũ) cho cả tài liệu: #tu-ngat-man(false).
#let nb-tu-man = state("bg-tu-man", true)
#let tu-ngat-man(bat) = nb-tu-man.update(bat)

// Cắt một màn thành nhiều màn vừa trang. `dung(dòng, có-đề)` dựng thử nội dung
// slide (đã hiện hết mọi bước) để đo. Tìm nhị phân số dòng lớn nhất còn vừa.
#let nb-cat-vua(dong, co-de, dung, vung) = {
  if dong.len() == 0 { return (dong,) }
  let vua(n) = measure(block(width: vung.rong, dung(dong.slice(0, n), co-de))).height <= vung.cao
  if vua(dong.len()) { return (dong,) }
  // Đề bài dài, chiếm gần hết slide: slide đầu CHỈ hiện đề, lời giải sang màn
  // "(tiếp)" — thà một slide đề trơn còn hơn đề bị in lại giữa lời giải.
  if co-de and not vua(1) { return ((),) + nb-cat-vua(dong, false, dung, vung) }
  let a = 1              // màn tiếp luôn giữ ít nhất 1 dòng ⇒ chắc chắn tiến
  let b = dong.len()     // đã biết là KHÔNG vừa
  while b - a > 1 {
    let m = int((a + b) / 2)
    if vua(m) { a = m } else { b = m }
  }
  (dong.slice(0, a),) + nb-cat-vua(dong.slice(a), false, dung, vung)
}

// Trả về (danh sách màn VẬT LÝ, chỉ số màn LOGIC của từng màn vật lý).
// ⚠️ Màn LOGIC = màn do người soạn ngắt bằng #sang-man (mỗi ý một màn logic);
// màn VẬT LÝ = sau khi máy tự cắt cho vừa trang, nên MỘT ý dài có thể thành
// nhiều màn vật lý. `fig-giai:` dạng MẢNG phải bám theo chỉ số LOGIC — gắn
// theo chỉ số vật lý là hình chạy lệch ngay khi có một màn tự ngắt xen vào
// (đã vấp: đề dài ⇒ màn 0 rỗng ⇒ ý a) rơi vào màn vật lý 1 và lấy nhầm hình
// của ý b)).
#let nb-cat-man-vua(man, dung) = {
  if not nb-tu-man.get() { return (man, range(man.len())) }
  let vung = nb-vung-than()
  let kq = ()
  let cs = ()
  for (i, mk) in man.enumerate() {
    if mk.len() == 0 {
      kq.push(mk)
      cs.push(i)
    } else {
      let phan = nb-cat-vua(mk, i == 0, dung, vung)
      kq += phan
      for p in phan { cs.push(i) }
    }
  }
  (kq, cs)
}

#let vd(noi-dung, loi-giai: none, loigiai: none, diem: none, hinh: none, fig: none,
  fig-pos: "right", fig-width: auto,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto,
  fig-giai-moi-man: auto,
  gian-dong: auto, tieu-de: auto) = context {
  let tieu-de = if tieu-de == auto { nb-nhan([Ví dụ], [Example]) } else { tieu-de }
  let loi-giai = nb-uu-tien(loigiai, loi-giai)
  let hinh = nb-uu-tien(fig, hinh)
  let hg = nb-uu-tien(fig-giai, hinh-giai)
  let hg-t = nb-hg-tiep(hg, fig-giai-moi-man)
  let gd = gian-dong
  if nb-la-sach(_ho-so.get()) {
    // Ví dụ: LUÔN hiện lời giải, kể cả trong hồ sơ "dethi".
    nb-voi-gian(gd, {
      vi-du(voi-hinh(noi-dung, hinh, vi-tri: fig-pos, be-rong: fig-width))
      if loi-giai != none {
        nb-mt-loi-giai(if nb-la-mang-hinh(hg) {
          nb-giai-a4-mang(loi-giai, hg, fig-giai-pos, fig-giai-width)
        } else {
          voi-hinh(nb-ghep(loi-giai), nb-hg-gop(hg), vi-tri: fig-giai-pos, be-rong: fig-giai-width)
        })
      }
    })
  } else {
    let dung(dg, co-de) = if co-de {
      nb-voi-gian(gd, [
        #vi-du(voi-hinh(noi-dung, hinh, vi-tri: fig-pos, be-rong: fig-width))
        #nb-giai-kem-hinh(giai-buoc(dg, nhan: [#nb-nhan([Lời giải], [Solution]). ], gian-dong: gd, do: true), nb-hg-1(hg, 0), fig-giai-pos, fig-giai-width, do: true)
      ])
    } else {
      // Đo KÈM hình: màn "(tiếp)" cũng có hình nên cột chữ hẹp lại — không kể
      // vào thì phép chia màn ước lượng thừa dòng, slide lại tràn như cũ.
      nb-voi-gian(gd, nb-giai-kem-hinh(
        giai-buoc(dg, tu: 1, nhan: [#nb-nhan([Lời giải], [Solution]) (#nb-nhan([tiếp], [continued])). ], gian-dong: gd, do: true),
        nb-hg-1(hg-t, 1), fig-giai-pos, fig-giai-width, do: true))
    }
    let (man, cs) = nb-cat-man-vua(tach-man(loi-giai), dung)
    // màn đầu rỗng (đề dài, lời giải đã bị đẩy hết sang màn "(tiếp)") thì
    // slide này chỉ cần MỘT bước — đừng in lại y hệt lần nữa.
    slide(tieu-de: tieu-de, so-buoc: if man.at(0).len() > 0 { 1 + man.at(0).len() }
      else if man.len() > 1 { 1 } else { 2 })[
      #nb-voi-gian(gd, [
        #vi-du(voi-hinh(noi-dung, hinh, vi-tri: fig-pos, be-rong: fig-width))
        #nb-giai-kem-hinh(giai-buoc(man.at(0), nhan: [#nb-nhan([Lời giải], [Solution]). ], gian-dong: gd), nb-hg-1(hg, 0), fig-giai-pos, fig-giai-width)
      ])
    ]
    nb-man-tiep(man, tieu-de,
      nhan: [#nb-nhan([Lời giải], [Solution]) (#nb-nhan([tiếp], [continued])). ],
      nhan-dau: [#nb-nhan([Lời giải], [Solution]). ],
      gd: gd, cs: cs, hg: hg-t, hg-pos: fig-giai-pos, hg-width: fig-giai-width)
  }
}

// FORM MỚI (khuyến nghị — dễ hoán vị đáp án, xáo trộn tạo mã đề):
//   #tn(
//     [Nội dung đề bài],
//     ( [$A$], True([$B$]), [$C$], [$D$] ),   // đáp án đúng bọc True(...)
//     loigiai: [Lời giải chi tiết],
//     fig: none, fig-pos: "right", fig-width: 35%,  // hình kèm đề
//     // fig-pos: "right"|"left"|"center"|"top"|"bottom"
//     // ("center" = canh giữa, nằm giữa phần đề và các phương án)
//     cols: 0,          // 0 = tự chọn số cột; 1/2/4 = cố định
//     lines: 0,         // số dòng chừa làm bài (bản in đề)
//     num: auto, prefix: "Câu", boxed: false,
//   )
// Form cũ (dap-an: "B", hinh:, cot:, loi-giai:) vẫn dùng được.
#let tn(
  cau, phuong-an, dap-an: none, cot: auto, cols: 0, diem: none,
  hinh: none, fig: none, fig-pos: "right", fig-width: auto,
  loi-giai: none, loigiai: none, lines: 0, cho-trong: 0pt,
  num: auto, prefix: auto,
  boxed: false, fig-giai: none, hinh-giai: none, cham: auto, khoa-pa: false,
  fig-giai-pos: "right", fig-giai-width: auto, fig-giai-moi-man: auto,
  gian-dong: auto,
  trong-dong: auto,
  tieu-de: auto,
) = nb-gan-tn(context {
  let tieu-de = if tieu-de == auto { nb-nhan([Trắc nghiệm], [Multiple Choice]) } else { tieu-de }
  let lg = nb-uu-tien(loigiai, loi-giai)
  let hinh = nb-uu-tien(fig, hinh)
  let hg = nb-uu-tien(fig-giai, hinh-giai)
  let hg-t = nb-hg-tiep(hg, fig-giai-moi-man)
  let gd = gian-dong
  let cot = if cols != 0 { cols } else { cot }
  // ----- HOÁN VỊ PHƯƠNG ÁN A/B/C/D -----
  // Chỉ xáo khi phương án đúng được bọc True(...) (form mới) — form cũ
  // `dap-an: "B"` gắn đáp án vào CHỮ CÁI nên xáo sẽ lệch. `khoa-pa: true`
  // giữ nguyên riêng câu này. Mầm riêng từng câu = mầm chung + số thứ tự câu
  // ⇒ mỗi câu một hoán vị khác nhau, mà vẫn tất định.
  let nb-hvt = nb-hv.get()
  let phuong-an = if (nb-hvt.bat and not khoa-pa and phuong-an.len() > 1
      and phuong-an.any(nb-la-y)) {
    let nb-so = _bd-cau.goc.get() + _bd-cau.cnt.get().first()
    nb-hv-xao(phuong-an, nb-hvt.mam + (nb-so + 1) * 104729)
  } else { phuong-an }
  let goi(..them) = cau-mc(
    cau, phuong-an, dap-an: dap-an, cot: cot, diem: diem, hinh: hinh, cham: cham,
    khoa-pa: khoa-pa, trong-dong: trong-dong,
    fig-pos: fig-pos, fig-width: fig-width, lines: lines, cho-trong: cho-trong,
    num: num, prefix: prefix, boxed: boxed,
    hinh-giai: if nb-la-mang-hinh(hg) { none } else { nb-hg-gop(hg) },
    fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width, ..them,
  )
  if nb-la-sach(_ho-so.get()) {
    nb-voi-gian(gd, goi(loi-giai: if nb-la-mang-hinh(hg) {
      nb-giai-a4-mang(lg, hg, fig-giai-pos, fig-giai-width)
    } else { nb-ghep(lg) }))
  } else {
    let dung(dg, co-de) = if co-de {
      nb-voi-gian(gd, [
        #goi(lo-da: 1)
        #nb-giai-kem-hinh(giai-buoc(dg, gian-dong: gd, do: true), nb-hg-1(hg, 0), fig-giai-pos, fig-giai-width, do: true)
      ])
    } else {
      // Đo KÈM hình (xem chú thích ở #vd).
      nb-voi-gian(gd, nb-giai-kem-hinh(
        giai-buoc(dg, tu: 1, nhan: [#nb-nhan([Hướng dẫn giải], [Solution]) (#nb-nhan([tiếp], [continued])). ], gian-dong: gd, do: true),
        nb-hg-1(hg-t, 1), fig-giai-pos, fig-giai-width, do: true))
    }
    let (man, cs) = nb-cat-man-vua(tach-man(lg), dung)
    let buoc-da = 2 + man.at(0).len()
    slide(tieu-de: tieu-de, so-buoc: buoc-da)[
      #nb-voi-gian(gd, [
        #goi(lo-da: buoc-da)
        #nb-giai-kem-hinh(giai-buoc(man.at(0), gian-dong: gd), nb-hg-1(hg, 0), fig-giai-pos, fig-giai-width)
      ])
    ]
    nb-man-tiep(man, tieu-de, gd: gd, cs: cs,
      hg: hg-t, hg-pos: fig-giai-pos, hg-width: fig-giai-width)
  }
})

// FORM MỚI:
//   #ds(
//     [Thân câu chung — nêu tình huống / bài toán],
//     (
//       [Phát biểu a — SAI],
//       True([Phát biểu b — ĐÚNG]),   // ý đúng bọc True(...)
//       True([Phát biểu c — ĐÚNG]),
//       [Phát biểu d — SAI],
//     ),
//     loigiai: [Phân tích từng ý.],
//     fig: none, fig-pos: "right", fig-width: 30%,
//     lines: 0, num: auto, prefix: "Câu",
//   )
// Form cũ (dap-an: (false, true, true, false)) vẫn dùng được.
// Lời giải riêng từng ý (an toàn khi trộn hoán vị ý) — đặt `giai:` trong
// True(...)/Sai(...); `khoa-y: true` báo công cụ trộn đừng xáo các ý của câu.
#let ds(
  cau, cac-y, dap-an: none, diem: none,
  hinh: none, fig: none, fig-pos: "right", fig-width: auto,
  loi-giai: none, loigiai: none, o-tick: false, lines: 0, cho-trong: 0pt,
  num: auto, cham: auto,
  khoa-y: false, trong-dong: auto,
  prefix: auto, boxed: false, fig-giai: none, hinh-giai: none,
  fig-giai-pos: "right", fig-giai-width: auto, fig-giai-moi-man: auto,
  gian-dong: auto,
  tieu-de: auto,
) = nb-gan-ds(context {
  let tieu-de = if tieu-de == auto { nb-nhan([Đúng — Sai], [True — False]) } else { tieu-de }
  let lg = nb-uu-tien(loigiai, loi-giai)
  let hinh = nb-uu-tien(fig, hinh)
  let hg = nb-uu-tien(fig-giai, hinh-giai)
  let hg-t = nb-hg-tiep(hg, fig-giai-moi-man)
  let gd = gian-dong
  let goi(..them) = cau-tf(
    cau, cac-y, dap-an: dap-an, diem: diem, hinh: hinh, o-tick: o-tick, cham: cham,
    khoa-y: khoa-y, trong-dong: trong-dong,
    fig-pos: fig-pos, fig-width: fig-width, lines: lines, cho-trong: cho-trong,
    num: num, prefix: prefix, boxed: boxed,
    hinh-giai: if nb-la-mang-hinh(hg) { none } else { nb-hg-gop(hg) },
    fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width, ..them,
  )
  if nb-la-sach(_ho-so.get()) {
    nb-voi-gian(gd, goi(loi-giai: if nb-la-mang-hinh(hg) {
      nb-giai-a4-mang(lg, hg, fig-giai-pos, fig-giai-width)
    } else { nb-ghep(lg) }))
  } else {
    let dung(dg, co-de) = if co-de {
      nb-voi-gian(gd, [
        #goi(lo-da: 1)
        #nb-giai-kem-hinh(giai-buoc(dg, gian-dong: gd, do: true), nb-hg-1(hg, 0), fig-giai-pos, fig-giai-width, do: true)
      ])
    } else {
      // Đo KÈM hình (xem chú thích ở #vd).
      nb-voi-gian(gd, nb-giai-kem-hinh(
        giai-buoc(dg, tu: 1, nhan: [#nb-nhan([Hướng dẫn giải], [Solution]) (#nb-nhan([tiếp], [continued])). ], gian-dong: gd, do: true),
        nb-hg-1(hg-t, 1), fig-giai-pos, fig-giai-width, do: true))
    }
    let (man, cs) = nb-cat-man-vua(tach-man(lg), dung)
    let buoc-da = 2 + man.at(0).len()
    slide(tieu-de: tieu-de, so-buoc: buoc-da)[
      #nb-voi-gian(gd, [
        #goi(lo-da: buoc-da)
        #nb-giai-kem-hinh(giai-buoc(man.at(0), gian-dong: gd), nb-hg-1(hg, 0), fig-giai-pos, fig-giai-width)
      ])
    ]
    nb-man-tiep(man, tieu-de, gd: gd, cs: cs,
      hg: hg-t, hg-pos: fig-giai-pos, hg-width: fig-giai-width)
  }
})

// FORM MỚI — đáp án đặt NGAY SAU đề bài (positional thứ 2):
//   #tln(
//     [Nội dung đề bài],
//     [$6$],                    // đáp án
//     loigiai: [Lời giải.],
//     fig: none, fig-pos: "right", fig-width: 30%,
//     show-boxes: true, box-count: 4,   // ô điền trên phiếu (bản in đề)
//     lines: 0, num: auto, prefix: "Câu",
//   )
// Form cũ (dap-an: [$6$]) vẫn dùng được.
#let tln(
  cau, ..tra-loi, dap-an: none, diem: none,
  hinh: none, fig: none, fig-pos: "right", fig-width: auto,
  loi-giai: none, loigiai: none, show-boxes: true, box-count: 4,
  lines: 0, cho-trong: 0pt, num: auto, prefix: auto, boxed: false,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto,
  fig-giai-moi-man: auto,
  gian-dong: auto, tieu-de: auto,
) = nb-gan-tln(context {
  let tieu-de = if tieu-de == auto { nb-nhan([Trả lời ngắn], [Short Answer]) } else { tieu-de }
  let lg = nb-uu-tien(loigiai, loi-giai)
  let hinh = nb-uu-tien(fig, hinh)
  let hg = nb-uu-tien(fig-giai, hinh-giai)
  let hg-t = nb-hg-tiep(hg, fig-giai-moi-man)
  let gd = gian-dong
  let dap-an = if tra-loi.pos().len() > 0 { tra-loi.pos().first() } else { dap-an }
  let goi(..them) = cau-sa(
    cau, dap-an: dap-an, diem: diem, hinh: hinh,
    fig-pos: fig-pos, fig-width: fig-width,
    show-boxes: show-boxes, box-count: box-count, lines: lines,
    cho-trong: cho-trong,
    num: num, prefix: prefix, boxed: boxed,
    hinh-giai: if nb-la-mang-hinh(hg) { none } else { nb-hg-gop(hg) },
    fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width, ..them,
  )
  if nb-la-sach(_ho-so.get()) {
    nb-voi-gian(gd, goi(loi-giai: if nb-la-mang-hinh(hg) {
      nb-giai-a4-mang(lg, hg, fig-giai-pos, fig-giai-width)
    } else { nb-ghep(lg) }))
  } else {
    let dung(dg, co-de) = if co-de {
      nb-voi-gian(gd, [
        #goi(lo-da: 1)
        #nb-giai-kem-hinh(giai-buoc(dg, gian-dong: gd, do: true), nb-hg-1(hg, 0), fig-giai-pos, fig-giai-width, do: true)
      ])
    } else {
      // Đo KÈM hình (xem chú thích ở #vd).
      nb-voi-gian(gd, nb-giai-kem-hinh(
        giai-buoc(dg, tu: 1, nhan: [#nb-nhan([Hướng dẫn giải], [Solution]) (#nb-nhan([tiếp], [continued])). ], gian-dong: gd, do: true),
        nb-hg-1(hg-t, 1), fig-giai-pos, fig-giai-width, do: true))
    }
    let (man, cs) = nb-cat-man-vua(tach-man(lg), dung)
    let buoc-da = 2 + man.at(0).len()
    slide(tieu-de: tieu-de, so-buoc: buoc-da)[
      #nb-voi-gian(gd, [
        #goi(lo-da: buoc-da)
        #nb-giai-kem-hinh(giai-buoc(man.at(0), gian-dong: gd), nb-hg-1(hg, 0), fig-giai-pos, fig-giai-width)
      ])
    ]
    nb-man-tiep(man, tieu-de, gd: gd, cs: cs,
      hg: hg-t, hg-pos: fig-giai-pos, hg-width: fig-giai-width)
  }
})

// ---------- #nc — NỐI CỘT: ghép mỗi ý bên trái với một kết quả bên phải ----------
// FORM 1 (khuyên dùng) — kết quả đúng viết ngay cạnh ý, gói tự xếp chữ cái:
//   #nc(
//     [Cho hàm số $y = f(x)$ có bảng biến thiên như sau.],
//     (
//       ([Hàm số đạt cực đại tại điểm $x =$], [$-1$]),   // (ý, kết quả đúng)
//       ([Hàm số đạt cực tiểu tại điểm $x =$], [$3$]),
//       ([Giá trị cực đại của hàm số là $y =$], [$6$]),
//       ([Giá trị cực tiểu của hàm số là $y =$], [$-26$]),
//     ),
//     nhieu: ([$-2$], [$-19$]),                          // kết quả gây nhiễu
//     loigiai: [...],
//   )
//   Cột phải được xáo TẤT ĐỊNH (cùng đề luôn ra cùng thứ tự); `thu-tu: (3, 0, 5, …)`
//   để tự xếp, chỉ số tính trên dãy kết quả đúng rồi đến kết quả nhiễu.
// FORM 2 — chép nguyên đề có sẵn: hai cột và chữ cái đáp án
//   #nc([Đề], ([ý 1], [ý 2], [ý 3], [ý 4]), ([A], [B], [C], [D], [E], [F]), dap-an: "CAEB")
// Bật `hoan-vi` ở de-toan thì cột phải được trộn theo mã đề (cả hai form), đáp án
// đổi theo; các ý cột trái giữ nguyên thứ tự. `khoa-pa: true` để giữ nguyên câu này.
#let nc(
  cau, cot-trai, ..cot-phai, nhieu: (), thu-tu: auto, dap-an: none, diem: none,
  hinh: none, fig: none, fig-pos: "right", fig-width: auto,
  loi-giai: none, loigiai: none, dau-cot: none, rong-phai: auto, o-dien: false,
  lines: 0, cho-trong: 0pt, num: auto, prefix: auto, boxed: false,
  cham: auto, trong-dong: auto, khoa-pa: false,
  fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto,
  fig-giai-moi-man: auto, gian-dong: auto, tieu-de: auto,
) = nb-gan-nc(context {
  let tieu-de = if tieu-de == auto { nb-nhan([Nối cột], [Matching]) } else { tieu-de }
  let lg = nb-uu-tien(loigiai, loi-giai)
  let hinh = nb-uu-tien(fig, hinh)
  let hg = nb-uu-tien(fig-giai, hinh-giai)
  let hg-t = nb-hg-tiep(hg, fig-giai-moi-man)
  let gd = gian-dong
  let nb-hvt = nb-hv.get()
  let tron = nb-hvt.bat and not khoa-pa
  let mam = nb-hvt.mam + (_bd-cau.goc.get() + _bd-cau.cnt.get().first() + 1) * 104729
  let theo-cap = cot-phai.pos().len() == 0
  let (trai, phai, da) = if theo-cap {
    assert(cot-trai.all(c => type(c) == array and c.len() == 2),
      message: "nc: thiếu cột phải. Viết mỗi ý thành cặp ([ý], [kết quả đúng]), hoặc đưa thêm mảng cột phải kèm dap-an")
    // hai ý cùng kết quả thì dùng chung một ô bên phải
    let phai = ()
    for c in cot-trai.map(c => c.at(1)) + nhieu { if c not in phai { phai.push(c) } }
    let n = range(phai.len())
    let tt = if tron { nb-hv-xao(n, mam) } else if thu-tu != auto { thu-tu } else { nb-hv-xao(n, repr(cot-trai) + repr(nhieu)) }
    assert(tt.sorted() == n, message: "nc: thu-tu phải là một hoán vị của 0 .. " + str(phai.len() - 1))
    (cot-trai.map(c => c.at(0)), tt.map(i => phai.at(i)),
      cot-trai.map(c => nb-chu-nc.at(tt.position(i => phai.at(i) == c.at(1)))))
  } else {
    let phai = cot-phai.pos().first()
    let da = nb-da-nc(dap-an)
    if tron and da.len() > 0 {
      let tt = nb-hv-xao(range(phai.len()), mam)
      (cot-trai, tt.map(i => phai.at(i)), da.map(c => nb-chu-nc.at(tt.position(i => nb-chu-nc.at(i) == c))))
    } else { (cot-trai, phai, da) }
  }
  let goi(..them) = cau-nc(
    cau, trai, phai, dap-an: da, diem: diem, hinh: hinh, cham: cham,
    trong-dong: trong-dong, dau-cot: dau-cot, rong-phai: rong-phai, o-dien: o-dien, khoa-pa: khoa-pa,
    fig-pos: fig-pos, fig-width: fig-width, lines: lines, cho-trong: cho-trong,
    num: num, prefix: prefix, boxed: boxed,
    hinh-giai: if nb-la-mang-hinh(hg) { none } else { nb-hg-gop(hg) },
    fig-giai-pos: fig-giai-pos, fig-giai-width: fig-giai-width, ..them,
  )
  if nb-la-sach(_ho-so.get()) {
    nb-voi-gian(gd, goi(loi-giai: if nb-la-mang-hinh(hg) {
      nb-giai-a4-mang(lg, hg, fig-giai-pos, fig-giai-width)
    } else { nb-ghep(lg) }))
  } else {
    let dung(dg, co-de) = if co-de {
      nb-voi-gian(gd, [
        #goi(lo-da: 1)
        #nb-giai-kem-hinh(giai-buoc(dg, gian-dong: gd, do: true), nb-hg-1(hg, 0), fig-giai-pos, fig-giai-width, do: true)
      ])
    } else {
      // Đo KÈM hình (xem chú thích ở #vd).
      nb-voi-gian(gd, nb-giai-kem-hinh(
        giai-buoc(dg, tu: 1, nhan: [#nb-nhan([Hướng dẫn giải], [Solution]) (#nb-nhan([tiếp], [continued])). ], gian-dong: gd, do: true),
        nb-hg-1(hg-t, 1), fig-giai-pos, fig-giai-width, do: true))
    }
    let (man, cs) = nb-cat-man-vua(tach-man(lg), dung)
    let buoc-da = 2 + man.at(0).len()
    slide(tieu-de: tieu-de, so-buoc: buoc-da)[
      #nb-voi-gian(gd, [
        #goi(lo-da: buoc-da)
        #nb-giai-kem-hinh(giai-buoc(man.at(0), gian-dong: gd), nb-hg-1(hg, 0), fig-giai-pos, fig-giai-width)
      ])
    ]
    nb-man-tiep(man, tieu-de, gd: gd, cs: cs,
      hg: hg-t, hg-pos: fig-giai-pos, hg-width: fig-giai-width)
  }
})


// Bộ dựng chung cho 4 dạng "kiểu tự luận" (TL/HĐ/LT/VDTT).
// ng: chữ trên đầu khối lời giải ở bản BEAMER (auto = "Hướng dẫn giải"; dạng
// #hdkp truyền "Gợi ý"). Bản A4 thì chính `ham-cau` lo (xem `cau-hdkp`).
#let nb-dang-tl(ham-cau, cau, loi-giai, diem, cho-trong, hinh, tieu-de,
  h-pos: "right", h-width: auto,
  hg: none, hg-pos: "right", hg-width: auto, hg-moi-man: auto, gd: auto,
  ng: auto) = context {
  let hg-t = nb-hg-tiep(hg, hg-moi-man)
  let ng-dau = if ng == auto { [#nb-nhan([Hướng dẫn giải], [Solution]). ] } else { [#ng. ] }
  let ng-tiep = if ng == auto { [#nb-nhan([Hướng dẫn giải], [Solution]) (#nb-nhan([tiếp], [continued])). ] } else { [#ng (#nb-nhan([tiếp], [continued])). ] }
  if nb-la-sach(_ho-so.get()) {
    nb-voi-gian(gd, ham-cau(cau,
      loi-giai: if nb-la-mang-hinh(hg) {
        nb-giai-a4-mang(loi-giai, hg, hg-pos, hg-width)
      } else { nb-ghep(loi-giai) },
      diem: diem,
      cho-trong: cho-trong, hinh: hinh, fig-pos: h-pos, fig-width: h-width,
      hinh-giai: if nb-la-mang-hinh(hg) { none } else { nb-hg-gop(hg) },
      fig-giai-pos: hg-pos, fig-giai-width: hg-width))
  } else {
    let dung(dg, co-de) = if co-de {
      nb-voi-gian(gd, [
        #ham-cau(cau, diem: diem, hinh: hinh, fig-pos: h-pos, fig-width: h-width)
        #nb-giai-kem-hinh(giai-buoc(dg, nhan: ng-dau, gian-dong: gd, do: true), nb-hg-1(hg, 0), hg-pos, hg-width, do: true)
      ])
    } else {
      // Đo KÈM hình (xem chú thích ở #vd).
      nb-voi-gian(gd, nb-giai-kem-hinh(
        giai-buoc(dg, tu: 1, nhan: ng-tiep, gian-dong: gd, do: true),
        nb-hg-1(hg-t, 1), hg-pos, hg-width, do: true))
    }
    let (man, cs) = nb-cat-man-vua(tach-man(loi-giai), dung)
    // màn đầu rỗng (đề dài, lời giải đã bị đẩy hết sang màn "(tiếp)") thì
    // slide này chỉ cần MỘT bước — đừng in lại y hệt lần nữa.
    slide(tieu-de: tieu-de, so-buoc: if man.at(0).len() > 0 { 1 + man.at(0).len() }
      else if man.len() > 1 { 1 } else { 2 })[
      #nb-voi-gian(gd, [
        #ham-cau(cau, diem: diem, hinh: hinh, fig-pos: h-pos, fig-width: h-width)
        #nb-giai-kem-hinh(giai-buoc(man.at(0), nhan: ng-dau, gian-dong: gd), nb-hg-1(hg, 0), hg-pos, hg-width)
      ])
    ]
    nb-man-tiep(man, tieu-de, nhan: ng-tiep, nhan-dau: ng-dau, gd: gd, cs: cs,
      hg: hg-t, hg-pos: hg-pos, hg-width: hg-width)
  }
}

// (loigiai:/fig:/fig-giai: là bí danh kiểu mới của loi-giai:/hinh:/hinh-giai:)
#let tl(cau, loi-giai: none, loigiai: none, diem: none, cho-trong: 0pt, hinh: none, fig: none, fig-pos: "right", fig-width: auto, fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto, fig-giai-moi-man: auto, gian-dong: auto, tieu-de: auto) = nb-dang-tl(cau-tl, cau, nb-uu-tien(loigiai, loi-giai), diem, cho-trong, nb-uu-tien(fig, hinh), if tieu-de == auto { nb-nhan([Tự luận], [Essay]) } else { tieu-de }, h-pos: fig-pos, h-width: fig-width, hg: nb-uu-tien(fig-giai, hinh-giai), hg-pos: fig-giai-pos, hg-width: fig-giai-width, hg-moi-man: fig-giai-moi-man, gd: gian-dong)
#let hd(cau, loi-giai: none, loigiai: none, diem: none, cho-trong: 0pt, hinh: none, fig: none, fig-pos: "right", fig-width: auto, fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto, fig-giai-moi-man: auto, gian-dong: auto, tieu-de: auto) = nb-dang-tl(cau-hd, cau, nb-uu-tien(loigiai, loi-giai), diem, cho-trong, nb-uu-tien(fig, hinh), if tieu-de == auto { nb-nhan([Hoạt động], [Activity]) } else { tieu-de }, h-pos: fig-pos, h-width: fig-width, hg: nb-uu-tien(fig-giai, hinh-giai), hg-pos: fig-giai-pos, hg-width: fig-giai-width, hg-moi-man: fig-giai-moi-man, gd: gian-dong)
#let lt(cau, loi-giai: none, loigiai: none, diem: none, cho-trong: 0pt, hinh: none, fig: none, fig-pos: "right", fig-width: auto, fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto, fig-giai-moi-man: auto, gian-dong: auto, tieu-de: auto) = nb-dang-tl(cau-lt, cau, nb-uu-tien(loigiai, loi-giai), diem, cho-trong, nb-uu-tien(fig, hinh), if tieu-de == auto { nb-nhan([Luyện tập], [Practice]) } else { tieu-de }, h-pos: fig-pos, h-width: fig-width, hg: nb-uu-tien(fig-giai, hinh-giai), hg-pos: fig-giai-pos, hg-width: fig-giai-width, hg-moi-man: fig-giai-moi-man, gd: gian-dong)
#let vdtt(cau, loi-giai: none, loigiai: none, diem: none, cho-trong: 0pt, hinh: none, fig: none, fig-pos: "right", fig-width: auto, fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto, fig-giai-moi-man: auto, gian-dong: auto, tieu-de: auto) = nb-dang-tl(cau-vdtt, cau, nb-uu-tien(loigiai, loi-giai), diem, cho-trong, nb-uu-tien(fig, hinh), if tieu-de == auto { nb-nhan([Vận dụng], [Application]) } else { tieu-de }, h-pos: fig-pos, h-width: fig-width, hg: nb-uu-tien(fig-giai, hinh-giai), hg-pos: fig-giai-pos, hg-width: fig-giai-width, hg-moi-man: fig-giai-moi-man, gd: gian-dong)
// 3 hình thức hoạt động SGK — KHÔNG đánh số (Khám phá / Trải nghiệm / Thảo luận)
#let kham-pha(cau, loi-giai: none, loigiai: none, diem: none, cho-trong: 0pt, hinh: none, fig: none, fig-pos: "right", fig-width: auto, fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto, fig-giai-moi-man: auto, gian-dong: auto, tieu-de: auto) = nb-dang-tl(cau-kham-pha, cau, nb-uu-tien(loigiai, loi-giai), diem, cho-trong, nb-uu-tien(fig, hinh), if tieu-de == auto { nb-nhan([Khám phá], [Explore]) } else { tieu-de }, h-pos: fig-pos, h-width: fig-width, hg: nb-uu-tien(fig-giai, hinh-giai), hg-pos: fig-giai-pos, hg-width: fig-giai-width, hg-moi-man: fig-giai-moi-man, gd: gian-dong)
#let trai-nghiem(cau, loi-giai: none, loigiai: none, diem: none, cho-trong: 0pt, hinh: none, fig: none, fig-pos: "right", fig-width: auto, fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto, fig-giai-moi-man: auto, gian-dong: auto, tieu-de: auto) = nb-dang-tl(cau-trai-nghiem, cau, nb-uu-tien(loigiai, loi-giai), diem, cho-trong, nb-uu-tien(fig, hinh), if tieu-de == auto { nb-nhan([Trải nghiệm], [Experience]) } else { tieu-de }, h-pos: fig-pos, h-width: fig-width, hg: nb-uu-tien(fig-giai, hinh-giai), hg-pos: fig-giai-pos, hg-width: fig-giai-width, hg-moi-man: fig-giai-moi-man, gd: gian-dong)
#let thao-luan(cau, loi-giai: none, loigiai: none, diem: none, cho-trong: 0pt, hinh: none, fig: none, fig-pos: "right", fig-width: auto, fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto, fig-giai-moi-man: auto, gian-dong: auto, tieu-de: auto) = nb-dang-tl(cau-thao-luan, cau, nb-uu-tien(loigiai, loi-giai), diem, cho-trong, nb-uu-tien(fig, hinh), if tieu-de == auto { nb-nhan([Thảo luận], [Discussion]) } else { tieu-de }, h-pos: fig-pos, h-width: fig-width, hg: nb-uu-tien(fig-giai, hinh-giai), hg-pos: fig-giai-pos, hg-width: fig-giai-width, hg-moi-man: fig-giai-moi-man, gd: gian-dong)
// HĐKP: câu hỏi DẪN NHẬP vào bài mới — gợi mở, KHÔNG buộc có lời giải; khai
// `loi-giai:` thì khối ghi "Gợi ý" (đổi bằng `nhan-giai:`). Nhãn thẻ mặc định
// "Khám phá", đổi bằng `nhan:` (vd `nhan: [HĐ1]`, `nhan: [Mở đầu]`).
#let hdkp(cau, loi-giai: none, loigiai: none, diem: none, cho-trong: 0pt, nhan: auto, nhan-giai: auto, hinh: none, fig: none, fig-pos: "right", fig-width: auto, fig-giai: none, hinh-giai: none, fig-giai-pos: "right", fig-giai-width: auto, fig-giai-moi-man: auto, gian-dong: auto, tieu-de: auto) = nb-dang-tl(cau-hdkp.with(nhan: nhan, nhan-giai: nhan-giai), cau, nb-uu-tien(loigiai, loi-giai), diem, cho-trong, nb-uu-tien(fig, hinh), if tieu-de == auto { nb-nhan([Khám phá], [Explore]) } else { tieu-de }, h-pos: fig-pos, h-width: fig-width, hg: nb-uu-tien(fig-giai, hinh-giai), hg-pos: fig-giai-pos, hg-width: fig-giai-width, hg-moi-man: fig-giai-moi-man, gd: gian-dong, ng: if nhan-giai == auto { nb-nhan([Gợi ý], [Hint]) } else { nhan-giai })

#let phan(ten, ngan: none) = context {
  if nb-la-sach(_ho-so.get()) {
    // Heading cấp 1 (để vào MỤC LỤC #outline + bookmark PDF), nhưng hiển thị
    // y hệt khối màu cũ qua show-rule cục bộ (không ảnh hưởng heading khác).
    show heading.where(level: 1): it => block(
      width: 100%, fill: rgb("#eaf2f8"), inset: (x: 10pt, y: 7pt),
      stroke: (left: 3pt + nb-xanh), above: 14pt, below: 10pt,
      text(weight: "bold", fill: nb-xanh, it.body),
    )
    heading(level: 1, ten)
  } else {
    muc(ten, ngan: ngan)
  }
}

// =====================================================================
// BỐ CỤC PHẦN CÂU HỎI — #chia-2-cot · #chia-2-cot-lech   (08/2026)
// ---------------------------------------------------------------------
// Hai lệnh này dùng như SHOW-RULE: ĐẶT Ở ĐÂU THÌ ÁP DỤNG TỪ DÒNG ĐÓ TRỞ
// XUỐNG (đúng lối #show: de-toan.with(...) đã quen):
//
//     #show: de-toan.with(ho-so: ho-so, tieu-de: [...])
//     #show: chia-2-cot                  // từ đây trở xuống: 2 cột đều nhau
//     #tn(...) #tn(...) ...
//
//     #show: chia-2-cot-lech             // trái = câu hỏi, phải = chỗ làm bài
//     #show: chia-2-cot-lech.with(rong-trai: 60%)     // đổi bề rộng cột trái
//
// Muốn NGỪNG chia cột (bắt buộc trước #bang-dap-an, vì lệnh đó có
// #pagebreak mà pagebreak không chạy được bên trong cột) thì đặt
//     #thoi-cot()
// — phần sau dấu này trở lại nguyên khổ giấy.
//
// Cũng dùng được dạng KHỐI cho một đoạn: #chia-2-cot[ ... ].
//
// Chỉ tác dụng ở bản in A4 (dethi/loigiai); trình chiếu beamer bỏ qua
// (mỗi câu vốn đã là một slide riêng).
// =====================================================================

// ---------- Dấu kết thúc vùng chia cột ----------
#let thoi-cot() = metadata("bg-thoi-cot")

#let nb-la-thoi-cot(c) = (type(c) == content and c.func() == metadata
  and c.value == "bg-thoi-cot")

// Tách thân thành (phần NẰM TRONG cột, phần SAU #thoi-cot()).
// Không có dấu #thoi-cot() ⇒ (toàn bộ thân, none).
#let nb-tach-thoi-cot(than) = {
  if type(than) != content or not than.has("children") { return (than, none) }
  let cs = than.children
  let i = cs.position(nb-la-thoi-cot)
  if i == none { return (than, none) }
  let truoc = cs.slice(0, i)
  let sau = cs.slice(i + 1)
  (
    if truoc.len() == 0 { none } else { truoc.join() },
    if sau.len() == 0 { none } else { sau.join() },
  )
}

// Phần thân nằm TRONG cột đã bị bọc thành MỘT phần tử nên vòng duyệt hoán vị
// ở #de-toan không nhìn thấy các câu bên trong ⇒ xáo lại ngay tại đây.
// (Mầm vẫn là mầm chung ⇒ bản dethi và bản loigiai trộn giống hệt nhau.)
#let nb-cot-than(nd) = {
  let hv = nb-hv.get()
  if nd != none and hv.at("cau", default: false) { nb-hv-xao-than(nd, hv.mam) } else { nd }
}

// ---------- Khổ giấy THẬT (đã tính `flipped`) ----------
// ⚠️⚠️ BẪY LỚN, ĐỪNG QUÊN: `#set page(flipped: true)` (in A4 NẰM NGANG) KHÔNG
// đổi hai trường `page.width` / `page.height` — Typst chỉ HOÁN ĐỔI chúng lúc
// dựng trang. Đọc `page.height` trong `context` vẫn ra 297mm trong khi tờ giấy
// thật chỉ cao 210mm. Cứ tin thẳng `page.height` là mọi phép tính chỗ trống sai
// lệch tới 50% ⇒ `nb-can-cot` tưởng cả bài lọt trong một trang, chèn #colbreak()
// vào GIỮA tài liệu và để lại một mảng trắng (đúng bệnh cô báo 22/08/2026).
// Trả về (bề ngang, chiều cao) THẬT của tờ giấy.
#let nb-kho-trang() = {
  let w = page.width
  let h = page.height
  if page.flipped == true { (h, w) } else { (w, h) }
}

// ---------- Lề TRÊN / DƯỚI của trang, quy về `length` ----------
// ⚠️ `page.margin` trả về lề đã CHUẨN HOÁ thành `relative` (vd `0% + 45.35pt`)
// chứ KHÔNG phải `length` như lúc khai — cứ đòi đúng `length` là hỏng hết.
// `ch` = chiều cao THẬT của tờ giấy (để quy đổi phần tỉ lệ). Trả (lt, ld).
#let nb-le-doc(ch) = {
  let m = page.margin
  let nb-dai(v) = {
    if type(v) == length { v }
    else if type(v) == relative { ch * v.ratio + v.length }
    else if type(v) == ratio { ch * v }
    else { none }
  }
  let nb-le(khoa, mac-dinh) = {
    if type(m) == dictionary { nb-dai(m.at(khoa, default: m.at("y", default: mac-dinh)))
    } else if m == auto { 2.5cm } else { nb-dai(m) }
  }
  (nb-le("top", 1.6cm), nb-le("bottom", 2.2cm))
}

// ---------- Chỗ trống còn lại của trang & chiều cao trọn một cột ----------
// Trả về dict (dau:, cot:, lt:, y:)
//   dau : chỗ còn lại của TRANG HIỆN TẠI
//   cot : chiều cao MỘT CỘT đầy trang (= chiều cao vùng chữ)
//   lt  : lề trên (none nếu không đọc được) — để nơi gọi tự tính lại `dau`
//         theo chiều cao vùng chữ mà `layout` báo (con số ĐÁNG TIN NHẤT)
//   y   : vị trí hiện tại trên trang
// Phải gọi trong `context` (dùng here().position()).
#let nb-cao-vung() = {
  let (_, ch) = nb-kho-trang()
  if type(ch) != length { return (dau: none, cot: none, lt: none, y: none) }
  let (lt, ld) = nb-le-doc(ch)
  if lt == none or ld == none { return (dau: none, cot: none, lt: none, y: none) }
  let cot = ch - lt - ld
  if cot <= 0pt { return (dau: none, cot: none, lt: lt, y: none) }
  let y = here().position().y
  (dau: calc.max(0pt, ch - y - ld), cot: cot, lt: lt, y: y)
}

// Thân gõ bằng `#for` / `#include` thường gói TẤT CẢ câu hỏi vào MỘT phần tử
// (dãy con) ⇒ không có mối nào để chèn #colbreak(). Trải phẳng các dãy con lồng
// nhau để lấy đúng từng câu; ghép lại thì y hệt thân cũ.
#let nb-f-day = ([a] + [b]).func()
#let nb-cot-la(c) = {
  if type(c) == content and c.func() == nb-f-day and c.has("children") {
    c.children.map(nb-cot-la).flatten()
  } else { (c,) }
}

// ---------- Tự CÂN BẰNG chiều cao các cột ----------
// Typst KHÔNG cân bằng `columns`: cột 1 được rót đầy tới HẾT chiều cao rồi mới
// tràn sang cột 2 ⇒ thân ngắn (chưa đầy một trang) nằm gọn trong cột 1, cột 2
// bỏ trắng — nhìn y như lệnh không chạy. Thân DÀI thì bệnh này rơi xuống TRANG
// CUỐI: cột trái chạy hết trang, cột phải trắng trơn — tốn hẳn nửa tờ giấy.
//
// Cách chữa: các trang PHÍA TRƯỚC cứ để Typst rót tự nhiên — rót tự nhiên vốn
// đã chặt nhất, nó chẻ được cả một câu dài làm đôi, mình tính tay chỉ thua —
// chỉ chia đều phần nằm trên TRANG CUỐI bằng #colbreak().
//
// ⚠️ HAI LỐI ĐÃ THỬ VÀ BỎ, ĐỪNG QUAY LẠI:
//  1. Xếp tay cho ĐẦY từng cột (kiểu multicol của LaTeX). Mình không chẻ được
//     một câu làm đôi như Typst nên cột nào cũng hụt một khoảng; bản `loigiai`
//     của de-mau-da-dang PHÌNH THÊM một trang (11 → 12).
//  2. Gài `metadata` trước mỗi câu rồi `query` lại số trang cho biết chắc câu
//     nào rơi xuống trang cuối. Đúng thì có đúng, nhưng mỗi vùng chia cột lại
//     bắt Typst dựng thêm một lượt; đề có 3 vùng là vượt hạn 5 lượt, hiện
//     "document did not converge" và dòng "(Đề thi có N trang)" ở đầu đề kẹt
//     lại số cũ. Đã đối chiếu ảnh từng trang: lối ĐO dưới đây cho bố cục GIỐNG
//     HỆT lối query trên toàn bộ file thử, nên không đáng đánh đổi.
//
// Phép đo sai thì sai theo hướng "đoán trang cuối bắt đầu MUỘN hơn thực tế"
// (dòng chảy thật còn có khe hở ở chỗ khối không chẻ được), tức cột trái đầy
// hơn cột phải — vẫn đẹp chán, không bao giờ đội thêm trang.
//   cao-dau : chỗ trống còn lại của trang hiện tại (thân ngắn nằm gọn ở đây)
//   cao-cot : chiều cao một cột đầy trang
#let nb-can-cot(nd, so, wcol, cao-dau, cao-cot) = {
  if so < 2 or type(nd) != content or not nd.has("children") { return nd }
  if type(cao-cot) != length or cao-cot <= 0pt { return nd }
  // Thân gõ bằng #for gói tất cả vào MỘT phần tử ⇒ phải trải phẳng mới có mối
  // để chèn #colbreak().
  let cs = nd.children.map(nb-cot-la).flatten()
  if cs.len() < 2 { return nd }

  // ----- đo chiều cao từng câu ở bề rộng MỘT CỘT (phần tử trắng = 0) -----
  let cao = cs.map(c => if nb-hv-trong(c) { 0pt } else {
    measure(block(width: wcol, c)).height })
  let tong-le = cao.fold(0pt, (a, b) => a + b)
  if tong-le <= 0pt { return nd }
  // Các phép đo RỜI không tính khoảng cách giữa hai khối ⇒ tổng của chúng nhỏ
  // hơn chiều cao thật. Đo thêm cả thân rồi rải phần chênh lệch đều cho mọi câu.
  let tong-that = measure(block(width: wcol, nd)).height
  let he-so = if tong-that > tong-le { tong-that / tong-le } else { 1.0 }
  let cao = cao.map(h => h * he-so)
  let tong = tong-le * he-so

  let an = 5mm                       // chừa chống tràn
  let hd = if type(cao-dau) == length and cao-dau > cao-cot * 0.25 {
    calc.min(cao-dau, cao-cot) } else { cao-cot }

  // Chiều cao cộng dồn TRƯỚC mỗi câu (tich.at(i)); chốt cuối = tổng cả thân.
  let tich = ()
  let cong = 0pt
  for h in cao {
    tich.push(cong)
    cong = cong + h
  }
  tich.push(cong)

  // ----- câu MỞ ĐẦU trang cuối -----
  // Trang hiện tại chứa `so` cột cao `hd`, mỗi trang sau `so` cột cao `cao-cot`.
  let mo = 0
  if tong > (hd - an) * so {
    let suc1 = (hd - an) * so
    let sucn = (cao-cot - an) * so
    let so-trang-sau = calc.max(0, calc.ceil((tong - suc1) / sucn) - 1)
    let h0 = suc1 + sucn * so-trang-sau
    let k = range(cs.len()).position(i => tich.at(i) >= h0)
    mo = if k == none { 0 } else { k }
  }

  // ----- chia ĐỀU phần nằm trên trang cuối cho `so` cột -----
  let du = tich.at(cs.len()) - tich.at(mo)
  if du <= 0pt { return nd }
  let muc = du / so
  // Trang cuối vốn đã gần đầy thì ĐỪNG đụng vào: chia ra chẳng tiết kiệm được
  // bao nhiêu, mà cột chót chỉ cần phình hơn phép đo một chút là tràn sang
  // trang mới — mất không một trang giấy. Chỉ can thiệp khi còn trống hẳn 15%.
  if muc > (cao-cot - an) * 0.85 { return nd }

  // Chỉ được cắt ở ĐẦU một câu THẬT (câu có chiều cao). Trang cuối không đủ
  // `so` câu thì chia kiểu gì cũng có cột rỗng ⇒ để nguyên.
  let that = range(mo, cs.len()).filter(i => cao.at(i) > 0pt)
  if that.len() < so { return nd }
  // Chọn mối GẦN mốc k·muc nhất — chứ KHÔNG phải mối đầu tiên vượt mốc: trang
  // cuối thường chỉ còn vài câu, cắt kiểu "vượt mốc mới cắt" là hụt luôn
  // (ba câu 100/120/228 thì chẳng mối nào vượt 224 ⇒ không cắt được chỗ nào).
  let moi = that.slice(1)
  let cat = ()
  let tu = mo + 1
  for k in range(1, so) {
    let dich = tich.at(mo) + muc * k
    let tot = none
    let lech = none
    for i in moi {
      if i < tu { continue }
      let d = tich.at(i) - dich
      let ad = if d < 0pt { -d } else { d }
      if lech == none or ad < lech { lech = ad; tot = i }
    }
    if tot != none { cat.push(tot); tu = tot + 1 }
  }
  if cat.len() == 0 { return nd }
  // Cắt xong mà có cột vẫn quá sức chứa thì bỏ, để Typst tự rót.
  let bien = (mo,) + cat + (cs.len(),)
  let cao-moi = range(bien.len() - 1).map(k =>
    tich.at(bien.at(k + 1)) - tich.at(bien.at(k)))
  if cao-moi.fold(0pt, calc.max) > cao-cot - an { return nd }

  // ----- ghép lại, chèn #colbreak() ở các mối đã chọn -----
  let kq = ()
  for (i, c) in cs.enumerate() {
    if cat.contains(i) { kq.push(colbreak()) }
    kq.push(c)
  }
  kq.join()
}

// ---------- #chia-2-cot — chia phần câu hỏi thành 2 cột đều nhau ----------
//   so     : số cột (mặc định 2; đặt 3 nếu muốn ba cột)
//   khoang : khe giữa hai cột
//   can    : true (mặc định) = tự cân chiều cao hai cột; false = để Typst rót
//            đầy cột 1 trước (lối gốc của Typst)
#let chia-2-cot(
  so: 2, 
  khoang: 18pt, 
  can: true, 
  vach-doi: true, 
  mau-vach: black, 
  day-vach: 0.4pt, 
  khoang-vach: 1.8pt, 
  body
) = context {
  if not nb-la-sach(_ho-so.get()) { body } else {
    let (nd0, sau) = nb-tach-thoi-cot(body)
    if nd0 != none {
      let nd = nb-cot-than(nd0)
      let vung = nb-cao-vung()
      layout(kich => {
        let wcol = (kich.width - khoang * (so - 1)) / so
        
        let hc = if type(kich.height) == length and kich.height > 0pt {
          kich.height
        } else { vung.cot }
        
        let hd = if type(hc) == length and vung.lt != none and vung.y != none {
          calc.max(0pt, vung.lt + hc - vung.y)
        } else { vung.dau }
        
        let than = if can { nb-can-cot(nd, so, wcol, hd, hc) } else { nd }
        let cac-cot = columns(so, gutter: khoang, than)
        
        if so == 2 and vach-doi {
          // Hai đường vector có bề dày cố định theo pt. Cách dùng
          // dải gradient trước đây bị trình xem PDF lúc triệt tiêu nét
          // mảnh, lúc nội suy thành dải nhoè. Tiling lặp theo chiều
          // dọc nên mỗi mảnh block qua trang vẫn có nét vector thật.
          let nua-khe = khoang-vach / 2
          let nen-vach-doi = tiling(
            size: (kich.width, 12pt),
            relative: "self",
            {
              place(line(
                start: (50% - nua-khe, 0%), end: (50% - nua-khe, 100%),
                stroke: day-vach + mau-vach,
              ))
              place(line(
                start: (50% + nua-khe, 0%), end: (50% + nua-khe, 100%),
                stroke: day-vach + mau-vach,
              ))
            },
          )
          
          block(width: 100%, fill: nen-vach-doi, above: 0pt, below: 0pt, cac-cot)
        } else {
          cac-cot
        }
      })
    }
    if sau != none { sau }
  }
}

// ---------- #chia-2-cot-lech — cột trái câu hỏi, cột phải cho HS làm bài ----
// Cột phải để trống, kẻ hàng ngang MỜ (kiểu vở kẻ ngang) và có vạch dọc mờ
// ngăn giữa hai cột. Số hàng kẻ tính theo chiều cao thật của phần câu hỏi
// (đo bằng measure) nên không thừa/thiếu giấy.
//   rong-trai   : BỀ RỘNG CỘT TRÁI — mặc định 70% khổ chữ; nhận cả tỉ lệ
//                 (60%) lẫn độ dài tuyệt đối (11cm).
//   khoang      : khe giữa hai cột
//   cao-dong    : khoảng cách giữa hai hàng kẻ (mặc định 9mm)
//   mau, day    : màu và độ dày hàng kẻ
//   ke          : false = cột phải để trắng trơn (không kẻ dòng)
//   vach-ngan   : true (mặc định) = vạch dọc mờ ngăn hai cột
//   tieu-de-phai: vd [Bài làm] — in nhạt ở đầu cột phải; none = không in


#let chia-2-cot-lech(

  rong-trai: 70%,

  khoang: 10pt,

  cao-dong: 9mm,

  mau: luma(65%),

  day: 0.4pt,

  ke: true,

  vach-ngan: true,

  tieu-de-phai: none,

  body,

) = context {

  if not nb-la-sach(_ho-so.get()) { body } else {

    let (nd0, sau) = nb-tach-thoi-cot(body)

    let nd = nb-cot-than(nd0)

    if nd != none {

      layout(kich => {

        let wc = kich.width

        let w0 = if type(rong-trai) == ratio { wc * rong-trai

        } else if type(rong-trai) == relative { wc * rong-trai.ratio + rong-trai.length

        } else { rong-trai }

        // chốt chặn: cột trái không hẹp quá 2cm, không nuốt hết cột phải

        let wt = calc.max(2cm, calc.min(w0, wc - khoang - 1.5cm))

        let wp = wc - wt - khoang

        if wp <= 0pt {

          // không đủ chỗ cho cột phải ⇒ giữ nguyên lối một cột (an toàn)

          nd

        } else {

          let cao = measure(block(width: wt, nd)).height

          let so-dong = calc.min(4000, calc.max(1, int(calc.floor(cao / cao-dong))))

          let dong-ke = block(

            width: 100%, height: cao-dong, above: 0pt, below: 0pt, breakable: false,

            place(bottom + left, line(length: 100%, stroke: day + mau)),

          )

          grid(

            columns: (wt, wp), column-gutter: khoang,

            block(width: 100%, nd),

            block(

              width: 100%,

              stroke: if vach-ngan { (left: day + mau) } else { none },

              inset: (left: if vach-ngan { 7pt } else { 0pt }),

              above: 0pt, below: 0pt,

              {

                if tieu-de-phai != none {

                  block(above: 0pt, below: 3pt,

                    text(size: 0.85em, style: "italic", fill: mau.darken(25%), tieu-de-phai))

                }

                if ke { for _ in range(so-dong) { dong-ke } }

              },

            ),

          )

        }

      })

    }

    if sau != none { sau }

  }

} 


// =====================================================================
// #ke-het-trang — KẺ DÒNG LẤP ĐẦY CHỖ TRỐNG CÒN LẠI CỦA TRANG  (08/2026)
// ---------------------------------------------------------------------
// Đặt ở đâu thì kẻ dòng từ chỗ đó xuống HẾT TRANG ĐÓ — số dòng tự tính, không
// phải đếm tay:
//     #ke-het-trang()                        // nét chấm, cách 9mm
//     #ke-het-trang(cao-dong: 7mm, kieu: none)   // nét liền, dày dòng hơn
//     #ke-het-trang(chua: 2cm)               // chừa 2cm cuối trang
//     #ke-het-trang(them-trang: 1)           // kẻ thêm TRỌN 1 trang nữa
//
// Cách làm: `here().position().y` cho biết đang ở đâu trên trang, trừ khỏi
// `page.height` và lề dưới là ra chỗ còn lại, chia cho `cao-dong` ra số dòng.
// Vị trí của chính lệnh này KHÔNG bị đẩy đi bởi các dòng kẻ nó sinh ra (chúng
// nằm SAU nó) nên phép đo ổn định, không lặp vô hạn.
//
// Chỉ dựng ở bản in A4 (dethi/loigiai); beamer bỏ qua như #het.
// =====================================================================
#let nb-net-ke(kieu, mau, day) = {
  let k = if type(kieu) == str {
    lower(kieu).replace("-", "").replace("_", "").replace(" ", "")
  } else { kieu }
  let dash = if (k == none or ("lien", "liền", "netlien", "nétliền", "solid").contains(k)) {
    none
  } else if ("cham", "chấm", "netcham", "nétchấm", "dotted").contains(k) {
    "dotted"
  } else { kieu }
  (paint: mau, thickness: day, dash: dash)
}

#let ke-het-trang(
  cao-dong: 9mm,     // khoảng cách giữa hai dòng kẻ
  mau: luma(65%),    // màu nét
  day: 0.4pt,        // độ dày nét
  kieu: "dotted",    // "dotted" | "dashed" | "dash-dotted" | none (nét liền)
  dai: 100%,         // bề dài dòng kẻ (50% = nửa bề ngang)
  chua: 0pt,         // chừa thêm chỗ trống ở đáy trang
  le-tren: auto,     // ghi đè lề trang nếu lề khai kiểu lạ
  le-duoi: auto,
  them-trang: 0,     // kẻ thêm bao nhiêu TRANG ĐẦY nữa sau trang hiện tại
) = context {
  // ⚠️ Lấy chiều cao qua `nb-kho-trang()` chứ ĐỪNG đọc thẳng `page.height`:
  // trang xoay ngang (`#set page(flipped: true)`) vẫn báo chiều cao khổ DỌC.
  let (_, cao-giay) = nb-kho-trang()
  if not nb-la-sach(_ho-so.get()) { } else if type(cao-giay) != length { } else {
    // ----- lấy lề trên / lề dưới từ thiết lập trang -----
    let (lt0, ld0) = nb-le-doc(cao-giay)
    let lt = if le-tren != auto { le-tren } else if lt0 != none { lt0 } else { 1.6cm }
    let ld = if le-duoi != auto { le-duoi } else if ld0 != none { ld0 } else { 2.2cm }

    // MỘT dòng kẻ = MỘT khối cao ĐÚNG `cao-dong`, nét vẽ sát đáy khối.
    // ⚠️ ĐỪNG viết `v(cao-dong); line(...)`: `line` tự tạo một ĐOẠN VĂN nên
    // Typst cộng thêm khoảng cách đoạn trên/dưới ⇒ mỗi dòng chiếm gần GẤP ĐÔI
    // `cao-dong`, số dòng tính ra thừa và tràn sang trang sau.
    let net = nb-net-ke(kieu, mau, day)
    let mot-dong = block(
      width: 100%, height: cao-dong, above: 0pt, below: 0pt, breakable: false,
      place(bottom + left, line(length: dai, stroke: net)),
    )

    // ----- phần còn lại của TRANG HIỆN TẠI -----
    // trừ thêm 1mm chống tràn (khoảng cách đoạn của khối đứng ngay trên lệnh
    // có thể đẩy vị trí xuống một chút so với phép đo)
    let con = cao-giay - here().position().y - ld - chua - 1mm
    for _ in range(calc.max(0, int(calc.floor(con / cao-dong)))) { mot-dong }

    // ----- các trang ĐẦY tiếp theo (nếu có) -----
    if them-trang > 0 {
      let cao-trang = cao-giay - lt - ld - chua
      let n-day = calc.max(0, int(calc.floor(cao-trang / cao-dong)))
      for _ in range(them-trang) {
        pagebreak()
        for _ in range(n-day) { mot-dong }
      }
    }
  }
}

// =====================================================================
// VÙNG BÀI LÀM — một cột toàn bề ngang hoặc hai cột có vạch giữa (10/2026)
// ---------------------------------------------------------------------
// Hai lệnh tự kẻ kín phần còn lại của trang A4 và bỏ qua ở beamer:
//   #vung-bai-lam()                         // một cột, nét chấm
//   #vung-bai-lam(kieu: "lien")             // một cột, nét liền
//   #vung-bai-lam-2-cot()                   // hai cột + vạch dọc ở giữa
//   #vung-bai-lam-2-cot(kieu: "lien")       // hai cột, nét liền
// `tieu-de: true` sinh "BÀI LÀM"; false/none để ẩn; nội dung khác để đổi chữ.
// =====================================================================
#let nb-dau-vung-bai-lam(tieu-de) = {
  let td = if tieu-de == true { [BÀI LÀM]
  } else if tieu-de == false or tieu-de == none { none
  } else { tieu-de }
  if td != none {
    block(width: 100%, above: 7mm, below: 4mm,
      align(center, underline(text(weight: "bold", td))))
  }
}

#let vung-bai-lam(
  tieu-de: true,
  cao-dong: 9mm,
  mau: luma(65%),
  day: 0.4pt,
  kieu: "cham",       // "cham" | "lien" (cũng nhận dotted/solid)
  chua: 0pt,
  le-duoi: auto,
) = context {
  if nb-la-sach(_ho-so.get()) {
    nb-dau-vung-bai-lam(tieu-de)
    ke-het-trang(cao-dong: cao-dong, mau: mau, day: day, kieu: kieu,
      chua: chua, le-duoi: le-duoi)
  }
}

#let vung-bai-lam-2-cot(
  tieu-de: true,
  cao-dong: 9mm,
  mau: luma(65%),
  day: 0.4pt,
  kieu: "cham",       // "cham" | "lien" (cũng nhận dotted/solid)
  khoang-giua: 15pt,  // khoảng trắng quanh vạch dọc giữa hai cột
  mau-vach: black,
  day-vach: 0.6pt,
  chua: 0pt,
  le-duoi: auto,
) = context {
  if nb-la-sach(_ho-so.get()) {
    nb-dau-vung-bai-lam(tieu-de)
    context {
      let (_, cao-giay) = nb-kho-trang()
      if type(cao-giay) == length {
        let (_, ld0) = nb-le-doc(cao-giay)
        let ld = if le-duoi != auto { le-duoi
        } else if ld0 != none { ld0
        } else { 2.2cm }
        // Trừ 1mm chống tràn giống #ke-het-trang.
        let con = cao-giay - here().position().y - ld - chua - 1mm
        let n = calc.max(0, int(calc.floor(con / cao-dong)))
        if n > 0 {
          let net = nb-net-ke(kieu, mau, day)
          let mot-dong = block(
            width: 100%, height: cao-dong, above: 0pt, below: 0pt,
            breakable: false,
            place(bottom + left, line(length: 100%, stroke: net)),
          )
          let cot-trai = block(
            width: 100%, height: n * cao-dong,
            stroke: (right: day-vach + mau-vach),
            inset: (right: khoang-giua / 2),
            above: 0pt, below: 0pt,
            for _ in range(n) { mot-dong },
          )
          let cot-phai = block(
            width: 100%, height: n * cao-dong,
            inset: (left: khoang-giua / 2),
            above: 0pt, below: 0pt,
            for _ in range(n) { mot-dong },
          )
          grid(columns: (1fr, 1fr), column-gutter: 0pt,
            align: top, cot-trai, cot-phai)
        }
      }
    }
  }
}

// =====================================================================
// KẾT THÚC ĐỀ + BẢNG ĐÁP ÁN (#het chỉ A4; #bang-dap-an hỗ trợ cả beamer)
// =====================================================================

// ---------- #het — dòng kết thúc đề ----------
// Dựng khối "––––– HẾT –––––" + ghi chú (căn giữa), chỉ hiện ở bản in A4;
// ở beamer bỏ qua (không sinh slide thừa).
//   #het()                                  -> mặc định
//   #het(ghi-chu: [Không được dùng tài liệu.])
//   #het(chu: [THE END], ghi-chu: none)
#let het(
  chu: [HẾT],
  ghi-chu: [Thí sinh không được sử dụng tài liệu.\ Giám thị coi thi không giải thích gì thêm.],
) = context {
  if nb-la-sach(_ho-so.get()) {
    v(14pt)
    align(center, {
      text(weight: "bold", size: 1.05em)[#("–" * 5) #h(4pt) #chu #h(4pt) #("–" * 5)]
      if ghi-chu != none {
        linebreak()
        v(3pt)
        text(style: "italic", size: 0.95em, ghi-chu)
      }
    })
  }
}

// ---------- Cố gắng lấy CHUỖI từ đáp án (cho ô điền tln) ----------
// str/số -> chuỗi; content -> đọc .text/.children/.body đệ quy; không tách
// được -> none (khi đó bảng đáp án in nguyên nội dung vào một ô).
#let nb-da-chuoi(c) = {
  if c == none { return "" }
  if type(c) == str { return c }
  if type(c) == int or type(c) == float { return str(c) }
  if type(c) != content { return none }
  if c.has("text") { return c.text }
  if c.has("children") {
    let cac = c.children.map(nb-da-chuoi)
    if cac.any(p => p == none) { return none }
    return cac.join("")
  }
  if c.has("body") { return nb-da-chuoi(c.body) }
  none
}

// ---------- #bang-dap-an — bảng đáp án tn / ds / tln / nc ----------
// Tự thu thập đáp án MỌI câu tn/ds/tln/nc trong tài liệu (qua metadata <bg-da>)
// rồi dựng bảng theo mẫu đề 2025. Mỗi loại đánh số 1..n độc lập.
//   #bang-dap-an(ma-de: "0101")
// Tham số:
//   ma-de     : auto = LẤY TỰ ĐỘNG từ mã đề khai ở de-toan (đồng bộ, khỏi nhập
//               tay); none = không in mã đề; hoặc giá trị cụ thể để ghi đè.
//   tieu-de   : auto = tự dựng theo ma-de; hoặc nội dung tuỳ ý; none = ẩn.
//   so-o-tln  : số ô mỗi đáp án trả lời ngắn (mặc định 4; tự nới nếu dài hơn).
//   ngat-trang: true = sang trang mới trước bảng ở bản in A4. Trong beamer,
//               bảng luôn được dựng thành slide riêng và tự ngắt nếu dài.
//   sau, truoc: nhãn (label) giới hạn vùng thu thập — chỉ lấy câu nằm SAU nhãn
//               `sau` và TRƯỚC nhãn `truoc`. Dùng khi một file chứa nhiều đề,
//               mỗi đề một bảng: đánh dấu đầu/cuối đề bằng `#metadata(none) <nhan>`.
//               none (mặc định) = không giới hạn phía đó.
#let bang-dap-an(
  ma-de: auto,
  tieu-de: auto,
  so-o-tln: 4,
  ngat-trang: true,
  sau: none,
  truoc: none,
) = context {
  let la-sach = nb-la-sach(_ho-so.get())
  {
    let ma-de = if ma-de == auto { nb-ma-de.get() } else { ma-de }
    let chon = selector(<bg-da>)
    if sau != none { chon = chon.after(sau) }
    if truoc != none { chon = chon.before(truoc) }
    let items = query(chon).map(m => m.value)
    // Một slide nhiều bước phát metadata lặp lại. Mọi câu đều có mặt ở bước 1,
    // nên chỉ lấy bước này; bản A4 không lặp và giữ nguyên toàn bộ metadata.
    if not la-sach {
      items = items.filter(x => x.at("buoc", default: 1) == 1)
    }
    let ds-tn = items.filter(x => x.loai == "tn")
    let ds-ds = items.filter(x => x.loai == "ds")
    let ds-tln = items.filter(x => x.loai == "tln")
    let ds-nc = items.filter(x => x.loai == "nc")
    if ds-tn.len() + ds-ds.len() + ds-tln.len() + ds-nc.len() > 0 {
      let td = if tieu-de == auto {
        if ma-de != none {
          [#nb-nhan([BẢNG ĐÁP ÁN MÃ ĐỀ], [ANSWER KEY — TEST CODE]) #ma-de]
        } else { nb-nhan([BẢNG ĐÁP ÁN], [ANSWER KEY]) }
      } else { tieu-de }
      let than = {
        let tieu-muc(nd) = block(above: 12pt, below: 7pt,
          text(weight: "bold", size: 1.05em, nd))

        // ===== 1) Trắc nghiệm nhiều lựa chọn =====
        if ds-tn.len() > 0 {
          tieu-muc(nb-nhan([Bảng đáp án các câu trắc nghiệm nhiều lựa chọn],
            [Multiple-choice answers]))
          let o-tn(i, x) = box(stroke: 0.7pt + nb-xanh, radius: 2.5pt,
            inset: (x: 6pt, y: 3.5pt), baseline: 30%)[
            #text(fill: nb-xanh, weight: "bold")[#(i + 1).]~#text(weight: "bold")[#x.da]
          ]
          let cot = calc.min(ds-tn.len(), 12)
          grid(columns: (auto,) * cot, column-gutter: 6pt, row-gutter: 7pt,
            align: center + horizon,
            ..ds-tn.enumerate().map(p => o-tn(p.at(0), p.at(1))))
        }

        // ===== 2) Đúng — Sai =====
        if ds-ds.len() > 0 {
          tieu-muc(nb-nhan([Bảng đáp án các câu trắc nghiệm đúng sai],
            [True–false answers]))
          let vong(dung) = if dung {
            circle(radius: 7pt, fill: nb-xanh, stroke: none,
              align(center + horizon, text(fill: white, weight: "bold", size: 8pt,
                nb-nhan([Đ], [T]))))
          } else {
            circle(radius: 7pt, fill: white, stroke: 0.9pt + luma(45%),
              align(center + horizon, text(weight: "bold", size: 8pt, nb-nhan([S], [F]))))
          }
          let o-ds(i, x) = {
            let bs = if type(x.da) == array { x.da } else { (false, false, false, false) }
            box(stroke: 0.7pt + luma(45%), radius: 2.5pt, inset: (x: 8pt, y: 6pt),
              baseline: 30%)[
              #text(fill: nb-do, weight: "bold")[#nb-nhan([Câu], [Question]) #(i + 1).]~~#h(2pt)#box(baseline: 35%,
                stack(dir: ltr, spacing: 3pt, ..bs.map(vong)))
            ]
          }
          grid(columns: (auto,) * calc.min(ds-ds.len(), 4),
            column-gutter: 8pt, row-gutter: 8pt, align: left + horizon,
            ..ds-ds.enumerate().map(p => o-ds(p.at(0), p.at(1))))
        }

        // ===== 3) Trả lời ngắn =====
        if ds-tln.len() > 0 {
          tieu-muc(nb-nhan([Bảng đáp án các câu trắc nghiệm trả lời ngắn],
            [Short-answer responses]))
          let o-ky-tu(ky) = box(width: 17pt, height: 19pt, stroke: 0.7pt + luma(40%),
            radius: 1.5pt, inset: 0pt, align(center + horizon,
              if ky != none { text(size: 0.9em, ky) }))
          let o-tln(i, x) = {
            let s = nb-da-chuoi(x.da)
            let noi = if s != none {
              let kts = s.clusters()
              let n = calc.max(so-o-tln, kts.len())
              box(baseline: 35%, stack(dir: ltr, spacing: 3pt,
                ..range(n).map(k => o-ky-tu(if k < kts.len() { kts.at(k) } else { none }))))
            } else {
              // Không tách được thành ký tự -> in nguyên nội dung vào một ô rộng.
              box(stroke: 0.7pt + luma(40%), radius: 1.5pt, inset: (x: 5pt, y: 3pt),
                baseline: 30%, x.da)
            }
            box(stroke: 0.7pt + luma(45%), radius: 2.5pt, inset: (x: 8pt, y: 6pt),
              baseline: 30%)[
              #text(fill: nb-do, weight: "bold")[#nb-nhan([Câu], [Question]) #(i + 1).]~~#h(2pt)#noi
            ]
          }
          grid(columns: (auto,) * calc.min(ds-tln.len(), 3),
            column-gutter: 8pt, row-gutter: 8pt, align: left + horizon,
            ..ds-tln.enumerate().map(p => o-tln(p.at(0), p.at(1))))
        }

        // ===== 4) Nối cột =====
        if ds-nc.len() > 0 {
          tieu-muc(nb-nhan([Bảng đáp án các câu nối cột], [Matching answers]))
          let o-nc(i, x) = box(stroke: 0.7pt + luma(45%), radius: 2.5pt, inset: (x: 8pt, y: 6pt),
            baseline: 30%)[
            #text(fill: nb-do, weight: "bold")[#nb-nhan([Câu], [Question]) #(i + 1).]~~#h(2pt)#x.da.enumerate().map(((j, c)) => [#(j + 1) – #text(weight: "bold")[#c]]).join(h(8pt))
          ]
          grid(columns: (auto,) * calc.min(ds-nc.len(), 2),
            column-gutter: 8pt, row-gutter: 8pt, align: left + horizon,
            ..ds-nc.enumerate().map(p => o-nc(p.at(0), p.at(1))))
        }
      }

      if la-sach {
        if ngat-trang { pagebreak(weak: true) }
        if td != none {
          align(center, text(weight: "bold", size: 13pt, fill: nb-xanh, upper(td)))
          v(8pt)
        }
        than
      } else {
        slide(tieu-de: if td == none { none } else { upper(td) })[#than]
      }
    }
  }
}

// Bí danh tên cũ (tương thích ngược): mc = tn, tf = ds, sa = tln.
#let mc = tn
#let tf = ds
#let sa = tln
// #noi-cot là tên dài của #nc.
#let noi-cot = nc

// TƯƠNG THÍCH NGƯỢC: các file cũ vẫn gọi được
//   #let (vd, tn, ds, tln, tl, hd, lt, vdtt, phan) = tao-cau-hoi(ho-so)
// (tham số ho-so nay không còn cần thiết — hồ sơ đọc từ trạng thái).
#let tao-cau-hoi(..thua) = (
  vd: vd, tn: tn, ds: ds, tln: tln, tl: tl, hd: hd, lt: lt, vdtt: vdtt,
  phan: phan, mc: tn, tf: ds, sa: tln, nc: nc,
)

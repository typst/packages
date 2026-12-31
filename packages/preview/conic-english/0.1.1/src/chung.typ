// =====================================================================
//  conic-english — phần CHUNG: hồ sơ, màu, chữ gạch chân, ô trống,
//  bộ dịch "markup rút gọn" dùng trong kho câu hỏi.
// =====================================================================

// ---------------------------------------------------------------------
// HỒ SƠ (chế độ xuất). Một nguồn → 4 bản:
//   "dethi"   : đề phát cho học sinh
//   "loigiai" : đề + tô đáp án đúng + giải thích + bảng đáp án
//   "dapan"   : chỉ bảng đáp án (1 trang, để chấm)
//   "beamer"  : trình chiếu 16:9, mỗi câu 2 slide (hỏi → hiện đáp án)
// Đổi bằng `typst compile --input ho-so=loigiai de.typ`
// hoặc tham số `ho-so:` của `de-anh`.
// ---------------------------------------------------------------------
#let _chuan-hs(h) = {
  let h = lower(str(h)).replace("-", "").replace("_", "")
  if h in ("loigiai", "giai", "sachloigiai") { "loigiai" }
  else if h in ("dapan", "key") { "dapan" }
  else if h in ("beamer", "slide", "trinhchieu") { "beamer" }
  else { "dethi" }
}
#let _hs = state("ce-ho-so", _chuan-hs(sys.inputs.at("ho-so", default: "dethi")))
#let _mau = state("ce-mau", rgb("#1f4e79"))
#let _mau-cau = state("ce-mau-cau", rgb("#7030a0"))   // màu tiền tố "Question n." (tím)
#let _mau-pa = rgb("#0070c0")                          // màu chữ cái phương án A. B. C. D. (xanh dương)
#let _nhan = state("ce-nhan-cau", "Question")
// true = đang hiện đáp án (bản lời giải, hoặc slide "đáp án" khi trình chiếu)
#let _hien = state("ce-hien-da", false)
// true = in mã ID nhỏ cạnh mỗi câu (bản "danh mục kho")
#let _hien-id = state("ce-hien-id", false)
// Hệ số giãn dòng (de-anh(gian-dong:)): nhân với mọi khoảng cách dòng / đoạn / giữa câu.
#let _gian = state("ce-gian-dong", 1.0)
// Tên PART đang làm — làm tiêu đề slide của các câu trong PART đó (trình chiếu)
#let _phan-ht = state("ce-phan-ht", none)
// Số câu đang chiếu: slide chỉ hiện đáp án + tô vàng ĐÚNG chỗ trống của câu này
#let _cau-ht = state("ce-cau-ht", none)
// Đáp án của các chỗ trống #o(n) trong chùm đang mở: ("17": "which", ...)
#let _o-da = state("ce-o-da", (:))
// ---------------------------------------------------------------------
// PHƯƠNG ÁN ĐÚNG: bọc bằng True(...) (giống gói conic-toan) — không phải nhớ chữ cái đáp án,
// và XÁO phương án vẫn đúng:  pa: ("parking", True("park"), "parked", "parks")
// ---------------------------------------------------------------------
#let True(nd) = (ce-dung: true, nd: nd)
#let Dung = True
#let _la-dung(x) = type(x) == dictionary and x.at("ce-dung", default: false) == true
#let _nd-pa(x) = if _la-dung(x) { x.nd } else { x }

// Trộn phương án ngay trong Typst (de-anh(tron-pa: true)): LCG 31 bit, tất định theo mã đề + số câu
// ⇒ cùng mã đề in lại ra y hệt; mã đề khác ⇒ thứ tự khác. Chỉ trộn câu có True(...) và không khoa-pa.
#let _tron = state("ce-tron-pa", (bat: false, mam: 0))
#let _bam(s) = {
  let h = 5381
  for c in str(s).codepoints() { h = calc.rem(h * 33 + str.to-unicode(c), 2147483647) }
  h
}
#let _tiep(x) = calc.rem(1103515245 * x + 12345, 2147483648)
#let _xao(ds, mam) = {
  let con = ds
  let ra = ()
  let x = calc.rem(calc.abs(mam), 2147483648)
  while con.len() > 0 {
    x = _tiep(x)
    let i = calc.rem(calc.quo(x, 65536), con.len())
    ra.push(con.at(i))
    con = con.slice(0, i) + con.slice(i + 1)
  }
  ra
}
/// (phương án để in, chữ cái đáp án) — gọi TRONG context.
#let _chot-pa(so, pa, dap-an, khoa) = {
  let co = pa.any(_la-dung)
  let t = _tron.get()
  let pa2 = if co and t.bat and not khoa { _xao(pa, t.mam + (if so == none { 0 } else { so }) * 104729) } else { pa }
  let da = if co { "ABCDEFGH".at(pa2.position(_la-dung)) } else if dap-an == auto { "A" } else { dap-an }
  (pa2.map(_nd-pa), da)
}

#let _mau-dung = rgb("#1e7a3c")
#let _nen-dung = rgb("#d9f2e1")

/// Phông mặc định: Times New Roman (đề Việt Nam quen dùng), dự phòng
/// Charis SIL (đủ ký hiệu phiên âm IPA) rồi Libertinus (có sẵn trong Typst).
#let _phong = ("Times New Roman", "Liberation Serif", "Charis SIL", "Libertinus Serif")

// ---------------------------------------------------------------------
// CÁC LỆNH DÙNG TRONG NỘI DUNG CÂU HỎI (được phép trong file YAML)
//   #u[ea]        gạch chân (câu phát âm, từ cần hỏi trong đọc hiểu)
//   #g[have]      đoạn gạch chân có nhãn A/B/C/D bên dưới (câu tìm lỗi)
//   #o(3)         chỗ trống đánh số "(3) ______" trong ngữ liệu chùm
//   ______        (3 gạch dưới trở lên) chỗ trống trong câu
//   *đậm*  _nghiêng_  \ (xuống dòng)  - (gạch đầu dòng ở đầu dòng)
// ---------------------------------------------------------------------

/// Gạch chân một phần chữ.
#let u(body) = underline(offset: 2pt, stroke: 0.6pt, body)

/// Chỗ trống trong câu: một dãy gạch dưới.
#let blank(n: 7) = [#("_" * calc.max(3, n))]

// Câu tìm lỗi: đáp án đúng (chữ cái) để tô ở bản lời giải.
#let _g-dung = state("ce-g-dung", none)
#let _dem-g = counter("ce-g")

/// Đoạn gạch chân có nhãn A/B/C/D đặt NGAY DƯỚI (câu tìm lỗi sai).
#let g(body) = {
  _dem-g.step()
  context {
    let L = numbering("A", _dem-g.get().first())
    let dung = _g-dung.get()
    let to = dung != none and L == dung and _hien.get()
    let nd = if to { text(fill: _mau-dung, weight: "bold", body) } else { body }
    box(underline(offset: 2pt, stroke: 0.6pt, nd)
      + place(center + bottom, dy: 0.95em,
          text(size: 0.72em, weight: "bold", fill: if to { _mau-dung } else { _mau-pa }, L)))
  }
}

/// Chỗ trống đánh số trong ngữ liệu chùm: (3) ______
/// `da:` = đáp án (chỉ hiện ở bản lời giải / slide đáp án). Bỏ trống thì
/// lấy theo `dap-an-o:` của `chum` bao ngoài.
#let o(n, da: none) = context {
  let da = if da != none { da } else { _o-da.get().at(str(n), default: none) }
  let chieu = _hs.get() == "beamer"
  let ht = _cau-ht.get()
  let dang-hoi = chieu and ht == n
  // Trình chiếu: chỗ trống của các câu ĐÃ làm qua (số nhỏ hơn câu đang hỏi) giữ hiện đáp án.
  let da-qua = chieu and type(ht) == int and type(n) == int and n < ht
  if da != none and (da-qua or (_hien.get() and (not chieu or dang-hoi))) {
    [*(#n)* #box(fill: _nen-dung, inset: (x: 2pt), outset: (y: 2pt), radius: 2pt,
      text(fill: _mau-dung, weight: "bold", da))]
  } else if dang-hoi {
    box(fill: rgb("#ffe58a"), inset: (x: 2pt), outset: (y: 3pt), radius: 2pt)[*(#n)* #("_" * 7)]
  } else {
    [*(#n)* #("_" * 7)]
  }
}

/// Chữ trên BIỂN BÁO / THÔNG BÁO NGẮN, in đậm, căn giữa trong khung (dạng câu "What does the sign say?").
#let bien(body) = align(center, block(above: 0.55em, below: 0.35em, breakable: false,
  stroke: 1.3pt + luma(25%), radius: 4pt, fill: luma(96%), inset: (x: 14pt, y: 8pt),
  align(center, text(weight: "bold", tracking: 0.03em, body))))

// ---------------------------------------------------------------------
// NGỮ ĐIỆU: mũi tên lên giọng ↗ / xuống giọng ↘. VẼ bằng nét (không lấy từ phông) vì
// Times New Roman không có hai ký tự này ⇒ máy nào in ra cũng giống nhau.
// ---------------------------------------------------------------------
#let _mui-ten(len, mau: auto) = context {
  let net = (paint: if mau == auto { text.fill } else { mau }, thickness: 0.075em, cap: "round", join: "round")
  let (d, c) = if len { (0.62em, 0em) } else { (0em, 0.62em) }
  let nghieng = if len { 0.34em } else { 0.28em }
  h(0.07em, weak: false) + box(width: 0.62em, height: 0.62em, {
    place(top + left, line(start: (0em, d), end: (0.62em, c), stroke: net))
    place(top + left, line(start: (0.28em, c), end: (0.62em, c), stroke: net))
    place(top + left, line(start: (0.62em, nghieng), end: (0.62em, c), stroke: net))
  }) + h(0.07em, weak: false)
}
/// ↗ lên giọng · ↘ xuống giọng (trong chuỗi kho chỉ cần gõ thẳng ký tự ↗ ↘).
#let len-giong = _mui-ten(true)
#let xuong-giong = _mui-ten(false)

// Ô ngữ điệu của `cau-nd`: `hien` = false ⇒ ô trống cho HS vẽ mũi tên; true ⇒ mũi tên đúng, tô xanh.
#let _o-nd(len, hien) = box(width: 1.6em, height: 1.15em, baseline: 0.25em, radius: 2pt,
  stroke: 0.6pt + if hien { _mau-dung } else { luma(90) }, fill: if hien { _nen-dung } else { none },
  if hien { align(center + horizon, _mui-ten(len, mau: _mau-dung)) })

#let _lenh = ("u", "g", "o", "blank", "br", "bien", "sup", "sub", "strike", "smallcaps", "h", "text", "emph", "strong", "underline")

/// Dịch "markup rút gọn" (chuỗi lấy từ kho YAML) ra nội dung Typst.
/// Tự thoát các ký tự dễ gây lỗi trong văn bản tiếng Anh: $ @ < > ; #
/// (trừ các lệnh cho phép ở trên). `dong: true` giữ nguyên từng dòng
/// (dùng cho thông báo, tờ rơi, thư).
/// `o-nd`: auto = ↗ ↘ in thành mũi tên; false / true = ô ngữ điệu trống / có đáp án (cau-nd).
#let md(x, dong: false, o-nd: auto) = {
  if x == none { return none }
  if type(x) != str { return x }
  if x.trim() == "" { return [] }
  let t = x.replace("\r", "")
  t = t.replace(regex("[$@<>;]"), m => "\\" + m.text)
  t = t.replace(regex("#([A-Za-z][A-Za-z-]*)?"), m => {
    let ten = m.captures.at(0)
    if ten != none and ten in _lenh { m.text } else { "\\" + m.text }
  })
  t = t.replace("↗", "#nd-len;").replace("↘", "#nd-xuong;")
  t = t.replace(regex("_{3,}"), m => "#blank(n: " + str(m.text.len()) + ")")
  if dong {
    let ds = t.split("\n")
    let kq = ()
    for (i, d) in ds.enumerate() {
      let tiep = ds.at(i + 1, default: none)
      let cuoi = d.trim()
      let can-ngat = (cuoi != "" and tiep != none and tiep.trim() != ""
        and not cuoi.starts-with("- ") and not tiep.trim().starts-with("- ")
        and not cuoi.ends-with("\\"))
      kq.push(if can-ngat { d + " \\" } else { d })
    }
    t = kq.join("\n")
  }
  eval(t, mode: "markup", scope: (u: u, g: g, o: o, blank: blank, br: linebreak, bien: bien,
    nd-len: if o-nd == auto { len-giong } else { _o-nd(true, o-nd) },
    nd-xuong: if o-nd == auto { xuong-giong } else { _o-nd(false, o-nd) }))
}

// ---------------------------------------------------------------------
// Ghi đáp án vô hình để `bang-dap-an` gom lại (query nhãn <ce-da>).
// loai: "chu" (đáp án là chữ cái/ký hiệu ngắn) · "loi" (đáp án là câu chữ)
// ---------------------------------------------------------------------
#let _ghi-da(so, da, loai: "chu") = [#metadata((so: so, da: da, loai: loai))<ce-da>]

// =====================================================================
//  conic-english — CÁC DẠNG CÂU HỎI
//  Mỗi dạng tự xử lý 4 hồ sơ: dethi · loigiai · dapan · beamer.
// =====================================================================
#import "chung.typ": *

// Ngữ liệu chùm đang mở (để slide của từng câu con hiện kèm bài đọc).
#let _nl = state("ce-ngu-lieu", none)

// ---------------------------------------------------------------------
// TIỆN ÍCH TRÌNH BÀY
// ---------------------------------------------------------------------
#let _nhan-cau(so) = context {
  if so == none { return [] }
  text(weight: "bold", fill: _mau-cau.get())[#_nhan.get() #so.]
}

#let _chu-pa(i) = "ABCDEFGH".at(i)

// Một phương án; `dung` = true thì tô xanh.
#let _mot-pa(L, x, dung) = {
  if dung {
    [#box(fill: _nen-dung, stroke: 0.6pt + _mau-dung, radius: 50%, inset: (x: 2.5pt, y: 1.5pt),
      text(fill: _mau-dung, weight: "bold")[#L]) #text(fill: _mau-dung, weight: "bold", md(x))]
  } else {
    [#text(fill: _mau-pa, weight: "bold")[#L.] #md(x)]
  }
}

/// Lưới phương án TỰ CHỌN 4 (3 nếu chỉ có 3 phương án) / 2 / 1 cột theo độ dài phương án dài nhất
/// (hết cảnh canh lề tay như trong Word). `cot:` ép số cột.
#let _cac-pa(pa, dung, cot) = layout(kich => {
  let o = pa.enumerate().map(((i, x)) => {
    let L = _chu-pa(i)
    _mot-pa(L, x, dung != none and L == dung)
  })
  if o.len() == 0 { return [] }
  let gap = 12pt
  let n = if cot != auto { cot } else {
    let rong = calc.max(..o.map(x => measure(x).width))
    let w = kich.width
    if rong <= (w - 3 * gap) / 4 { 4 } else if rong <= (w - gap) / 2 { 2 } else { 1 }
  }
  n = calc.min(n, o.len())
  grid(columns: (1fr,) * n, column-gutter: gap, row-gutter: 0.45em * _gian.get(), ..o)
})

/// Khối "Đáp án … + giải thích" (bản lời giải / slide đáp án).
#let _khoi-giai(da, giai) = block(
  width: 100%, above: 0.55em, below: 0.3em,
  fill: rgb("#f1f9f3"), inset: (x: 8pt, y: 5pt), radius: 3pt,
  stroke: (left: 2.5pt + _mau-dung),
)[#text(fill: _mau-dung, weight: "bold")[Đáp án: #da.]#if giai != none and giai != "" [ #md(giai)]]

// ---------------------------------------------------------------------
// TRÌNH CHIẾU: co nội dung cho VỪA khung (tìm nhị phân hệ số co).
// ---------------------------------------------------------------------
#let _vua(nd, w, h, toi-da: 1.0) = {
  let cao(k) = k * measure(block(width: w / k, nd)).height
  if toi-da <= 1.0 and cao(1) <= h { return block(width: w, nd) }
  let (lo, hi) = (0.25, toi-da)
  if cao(hi) <= h { lo = hi }
  for _ in range(8) {
    let k = (lo + hi) / 2
    if cao(k) <= h { lo = k } else { hi = k }
  }
  let k = lo
  scale(k * 100%, origin: top + left, reflow: true, block(width: w / k, nd))
}

#let _slide(tieu, f) = {
  pagebreak(weak: true)
  layout(sz => {
    let dau = context block(width: sz.width, below: 0pt, {
      text(size: 0.85em, weight: "bold", fill: _mau.get(), tieu)
      v(-0.25em)
      line(length: 100%, stroke: 0.8pt + _mau.get())
    })
    let hd = measure(dau).height + 10pt
    dau
    v(10pt)
    f(sz.width, sz.height - hd - 4pt)
  })
}

// Hai slide cho một câu: (1) câu hỏi, (2) đáp án + giải thích.
// `the` = (so:, da:, lc:) ghi kèm mỗi slide (nhãn <ce-slide>) để màn trình chiếu của web/app
// biết slide nào là câu nào, đáp án gì, có những nút chọn nào (A–D, T/F/NG…).
#let _hai-slide(tieu, ve, the: none) = {
  let mot(hien) = _slide(tieu, (w, h) => context {
    if the != none { [#metadata((..the, hien: hien, trang: here().page()))<ce-slide>] }
    let nl = _nl.get()
    if nl != none {
      let wl = w * 0.55
      grid(columns: (wl, 1fr), column-gutter: 16pt,
        _vua(text(size: 0.8em, nl), wl, h, toi-da: 1.8),
        _vua(ve(hien), w - wl - 16pt, h * 0.9, toi-da: 1.5))
    } else {
      _vua(ve(hien), w, h * 0.85, toi-da: 1.7)
    }
  })
  if the != none { _cau-ht.update(the.so) }
  mot(false)
  _hien.update(true)
  mot(true)
  _hien.update(false)
  _cau-ht.update(none)
}

#let _the-id(id) = context if id != none and _hien-id.get() {
  place(top + right, dy: -0.9em, text(size: 7.5pt, fill: luma(120), font: "DejaVu Sans Mono", id))
}

// Đặt câu theo hồ sơ hiện hành.
#let _dat(so, ve, id: none, the: none) = context {
  let hs = _hs.get()
  if hs == "dapan" { }
  else if hs == "beamer" {
    let p = _phan-ht.get()
    _hai-slide(if p != none { p } else { text(fill: _mau-cau.get())[#_nhan.get() #so] }, ve, the: the)
  }
  else {
    let k = _gian.get()
    block(width: 100%, above: 0.6em * k, below: 0.6em * k, breakable: true, _the-id(id) + ve(_hien.get()))
  }
}

// =====================================================================
// 1. TRẮC NGHIỆM 4 LỰA CHỌN (dùng chung cho MC · phát âm · trọng âm ·
//    câu con của mọi chùm)
// =====================================================================
/// Câu trắc nghiệm. Không có `hoi` (câu điền khuyết trong chùm) thì các
/// phương án nằm ngay sau "Question n.".
/// pa: phương án; bọc phương án ĐÚNG bằng True(...) — hoặc ghi dap-an: "C" như cũ.
/// khoa-pa: true = không trộn phương án câu này (khi de-anh(tron-pa: true)).
#let cau-mc(so: none, hoi: none, pa: (), dap-an: auto, giai: none, cot: auto, id: none, khoa-pa: false) = context {
  let (pa, dap-an) = _chot-pa(so, pa, dap-an, khoa-pa)
  _ghi-da(so, dap-an)
  _dat(so, hien => {
    let ds = _cac-pa(pa, if hien { dap-an } else { none }, cot)
    if hoi == none or hoi == "" {
      context if _hs.get() == "beamer" {
        _nhan-cau(so)
        block(above: 0.35em, below: 0pt, pad(left: 0.6em, ds))
      } else {
        // cột nhãn rộng cố định theo "Question 88." ⇒ phương án các câu thẳng cột
        let rong = calc.max(measure(_nhan-cau(88)).width, measure(_nhan-cau(so)).width)
        grid(columns: (rong, 1fr), column-gutter: 0.45em, _nhan-cau(so), ds)
      }
    } else {
      [#_nhan-cau(so) #md(hoi)]
      block(above: 0.35em, below: 0pt, pad(left: 0.9em, ds))
    }
    if hien { _khoi-giai(dap-an, giai) }
  }, id: id, the: (so: so, da: dap-an, lc: "ABCDEFGH".clusters().slice(0, pa.len())))
}

// =====================================================================
// 2. SẮP XẾP CÂU / LỜI THOẠI (a, b, c, d, e → chọn thứ tự đúng)
// =====================================================================
#let cau-sx(so: none, hoi: none, cac-cau: (), mo-dau: none, ket-thuc: none,
  pa: (), dap-an: auto, giai: none, cot: auto, id: none, khoa-pa: false) = context {
  let (pa, dap-an) = _chot-pa(so, pa, dap-an, khoa-pa)
  _ghi-da(so, dap-an)
  _dat(so, hien => {
    [#_nhan-cau(so) #if hoi != none { md(hoi) }]
    block(above: 0.45em, below: 0.4em, pad(left: 0.9em, {
      if mo-dau != none { block(below: 0.35em, emph(md(mo-dau, dong: true))) }
      for (i, t) in cac-cau.enumerate() {
        block(above: 0.42em, below: 0pt, {
          set par(hanging-indent: 1.15em, justify: false)
          [#box(width: 1.15em)[*#"abcdefgh".at(i).*]#md(t)]
        })
      }
      if ket-thuc != none { block(above: 0.35em, emph(md(ket-thuc, dong: true))) }
    }))
    block(above: 0.35em, below: 0pt, pad(left: 0.9em, _cac-pa(pa, if hien { dap-an } else { none }, cot)))
    if hien { _khoi-giai(dap-an, giai) }
  }, id: id, the: (so: so, da: dap-an, lc: "ABCDEFGH".clusters().slice(0, pa.len())))
}

// =====================================================================
// 3. TÌM LỖI SAI — đánh dấu 4 đoạn bằng #g[...] ngay trong câu
// =====================================================================
#let cau-ls(so: none, hoi: "", dap-an: "A", sua: none, giai: none, id: none) = {
  _ghi-da(so, dap-an)
  _dat(so, hien => {
    _g-dung.update(dap-an)
    _dem-g.update(0)
    block(below: 0pt, { set par(leading: 1.25em); [#_nhan-cau(so) #md(hoi)] })
    v(1.05em)
    _g-dung.update(none)
    if hien {
      let them = if sua != none [Sửa: _#md(sua)_. ] else []
      _khoi-giai(dap-an, if giai == none { them } else { them + md(giai) })
    }
  }, id: id, the: (so: so, da: dap-an, lc: ("A", "B", "C", "D")))
}

// =====================================================================
// 4. ĐÚNG / SAI / KHÔNG CÓ THÔNG TIN
// =====================================================================
#let cau-ds(so: none, hoi: "", dap-an: "T", kieu: "TFNG", giai: none, id: none) = {
  _ghi-da(so, dap-an)
  _dat(so, hien => {
    let lc = if kieu == "TF" { ("T", "F") } else { ("T", "F", "NG") }
    let o = lc.map(c => {
      let d = hien and c == dap-an
      box(width: 2.1em, inset: (y: 2pt), stroke: 0.6pt + if d { _mau-dung } else { luma(120) },
        fill: if d { _nen-dung } else { none }, radius: 2pt,
        align(center, text(weight: "bold", fill: if d { _mau-dung } else { black }, c)))
    })
    grid(columns: (1fr, auto), column-gutter: 10pt, align: (left, horizon),
      [#_nhan-cau(so) #md(hoi)], o.join(h(4pt)))
    if hien and giai != none { _khoi-giai(dap-an, giai) }
  }, id: id, the: (so: so, da: dap-an, lc: if kieu == "TF" { ("T", "F") } else { ("T", "F", "NG") }))
}

// =====================================================================
// 4b. NGỮ ĐIỆU — lên giọng ↗ / xuống giọng ↘
// =====================================================================
/// Gõ mũi tên ĐÚNG ngay trong `hoi`: "Would you like tea ↗ or coffee ↘?". Đề phát cho HS thay mỗi
/// mũi tên bằng một ô trống; đáp án (↗↘) tự lấy từ câu. Hội thoại: xuống dòng trong chuỗi.
#let cau-nd(so: none, hoi: "", giai: none, id: none) = {
  assert(type(hoi) == str, message: "cau-nd: `hoi` must be a string containing ↗ / ↘")
  let da = hoi.matches(regex("[↗↘]")).map(m => m.text)
  assert(da.len() > 0, message: "cau-nd: mark the correct intonation in `hoi` with ↗ or ↘")
  let chuoi = da.join()
  // Tới 3 mũi tên thì vừa ô của bảng đáp án; dài hơn thì xuống bảng dòng rộng bên dưới.
  _ghi-da(so, chuoi, loai: if da.len() <= 3 { "chu" } else { "loi" })
  _dat(so, hien => {
    [#_nhan-cau(so) #md(hoi, dong: true, o-nd: hien)]
    if hien { _khoi-giai(md(chuoi), giai) }
  }, id: id, the: (so: so, da: chuoi, lc: if da.len() == 1 { ("↗", "↘") } else { none }))
}

// =====================================================================
// 5. GHÉP ĐÔI — mỗi mục cột A là một câu (đánh số từ `so-dau`)
// =====================================================================
#let ghep-doi(so-dau: 1, hoi: none, trai: (), phai: (), dap-an: (), giai: none,
  tieu-trai: [Column A], tieu-phai: [Column B], id: none) = {
  for (i, d) in dap-an.enumerate() { _ghi-da(so-dau + i, d) }
  let so-cuoi = so-dau + trai.len() - 1
  _dat([#so-dau–#so-cuoi], hien => {
    if hoi != none { block(below: 0.5em, md(hoi)) }
    let n = calc.max(trai.len(), phai.len())
    let o = ()
    for i in range(n) {
      let t = trai.at(i, default: none)
      let p = phai.at(i, default: none)
      o.push(if t == none [] else {
        let da = dap-an.at(i, default: "?")
        [*#(so-dau + i).* #md(t)#if hien [ #h(1fr) #text(fill: _mau-dung, weight: "bold")[→ #da]]]
      })
      o.push(if p == none [] else [#text(fill: _mau-pa, weight: "bold")[#_chu-pa(i).] #md(p)])
    }
    table(columns: (1fr, 1.6fr), inset: 6pt, stroke: 0.5pt + luma(150),
      table.header(strong(tieu-trai), strong(tieu-phai)), ..o)
    if hien and giai != none { _khoi-giai(dap-an.enumerate().map(((i, d)) => [#(so-dau + i)–#d]).join("; "), giai) }
  }, id: id, the: (so: so-dau, da: dap-an.join(" · "), lc: none))
}

// =====================================================================
// 6. ĐIỀN TỪ (không phương án) · CHIA DẠNG TỪ
// =====================================================================
/// `trong-bai: true` = chỗ trống nằm trong bài đọc (chùm DM, CT…): đề phát cho HS không in dòng
/// "Question n." trống — HS viết ngay vào chỗ trống (n) ______; lời giải / slide vẫn có đáp án.
#let dien-tu(so: none, hoi: "", goi-y: none, dap-an: (), giai: none, id: none, trong-bai: false) = {
  let da = if type(dap-an) == array { dap-an } else { (dap-an,) }
  _ghi-da(so, da.at(0, default: ""), loai: "loi")
  if trong-bai {
    context if _hs.get() != "dethi" { _dat(so, hien => {
      [#_nhan-cau(so)#if goi-y != none [ (#strong(md(goi-y)))]]
      if hien { _khoi-giai(da.map(x => md(x)).join(" / "), giai) } else [ #("_" * 12)]
    }, id: id, the: (so: so, da: da.at(0, default: ""), lc: none)) }
    return
  }
  _dat(so, hien => {
    [#_nhan-cau(so) #md(hoi)#if goi-y != none [ (#strong(md(goi-y)))]]
    if hien { _khoi-giai(da.map(x => md(x)).join(" / "), giai) }
  }, id: id, the: (so: so, da: da.at(0, default: ""), lc: none))
}

// =====================================================================
// 7. VIẾT LẠI CÂU (cho sẵn từ mở đầu)
// =====================================================================
/// `tu-khoa` + `ket-thuc` = dạng VK (key word transformation): in TỪ KHOÁ in hoa, rồi câu 2 có
/// chỗ trống ở giữa: mo-dau ______ ket-thuc.
#let viet-lai(so: none, hoi: "", mo-dau: none, dap-an: (), giai: none, id: none,
  tu-khoa: none, ket-thuc: none) = {
  let da = if type(dap-an) == array { dap-an } else { (dap-an,) }
  _ghi-da(so, da.at(0, default: ""), loai: "loi")
  if tu-khoa != none or ket-thuc != none {
    _dat(so, hien => {
      [#_nhan-cau(so) #md(hoi)]
      if tu-khoa != none {
        block(above: 0.45em, below: 0.3em, pad(left: 0.9em, box(stroke: 0.8pt + luma(60), inset: (x: 6pt, y: 3pt),
          radius: 2pt, text(weight: "bold", tracking: 0.06em, upper(tu-khoa)))))
      }
      block(above: 0.4em, pad(left: 0.9em, {
        if mo-dau != none [#md(mo-dau) ]
        if hien { text(fill: _mau-dung, weight: "bold", md(da.at(0, default: ""))) }
        else { box(width: 11em, repeat[.]) }
        if ket-thuc != none [ #md(ket-thuc)]
        if hien and da.len() > 1 {
          linebreak()
          text(size: 0.9em, fill: luma(90))[(Chấp nhận: #da.slice(1).map(x => md(x)).join("; "))]
        }
      }))
      if hien and giai != none { _khoi-giai(md(da.at(0, default: "")), giai) }
    }, id: id, the: (so: so, da: da.at(0, default: ""), lc: none))
    return
  }
  _dat(so, hien => {
    [#_nhan-cau(so) #md(hoi)]
    block(above: 0.55em, pad(left: 0.9em, if hien {
      [→ #md(mo-dau) #text(fill: _mau-dung, weight: "bold", md(da.at(0, default: "")))]
      if da.len() > 1 {
        linebreak()
        text(size: 0.9em, fill: luma(90))[(Chấp nhận: #da.slice(1).map(x => md(x)).join("; "))]
      }
    } else {
      [→ #md(mo-dau) #box(width: 1fr, repeat[.])]
    }))
    if hien and giai != none { _khoi-giai(md(da.at(0, default: "")), giai) }
  }, id: id, the: (so: so, da: da.at(0, default: ""), lc: none))
}

// =====================================================================
// 8. TỰ LUẬN (viết đoạn / bài) — chừa dòng kẻ chấm
// =====================================================================
#let tu-luan(so: none, hoi: "", dong: 8, giai: none, id: none) = {
  _ghi-da(so, "TL", loai: "loi")
  _dat(so, hien => {
    [#_nhan-cau(so) #md(hoi)]
    if hien {
      if giai != none {
        block(width: 100%, above: 0.55em, fill: rgb("#f1f9f3"), inset: 8pt, radius: 3pt,
          stroke: (left: 2.5pt + _mau-dung))[#text(fill: _mau-dung, weight: "bold")[Gợi ý / bài mẫu:] #md(giai)]
      }
    } else {
      for _ in range(dong) { block(above: 0pt, below: 0pt, height: 2.1em, align(bottom, box(width: 100%, repeat[.]))) }
    }
  }, id: id, the: (so: so, da: none, lc: none))
}

// =====================================================================
// 9. CHÙM CÂU HỎI — một ngữ liệu + nhiều câu con
//    (thông báo · tờ rơi · điền khuyết · điền câu · đọc hiểu · nghe)
// =====================================================================
/// `khung: true` đóng khung ngữ liệu (thông báo, tờ rơi); `dong: true`
/// giữ nguyên từng dòng. `am-thanh` = tên file nghe, `loi-nghe` = lời
/// băng (chỉ in ở bản lời giải).
#let chum(tieu-de: none, ngu-lieu: none, khung: false, dong: false,
  am-thanh: none, loi-nghe: none, dap-an-o: (:), id: none, body) = {
  _o-da.update(dap-an-o)
  context {
  let hs = _hs.get()
  let nl = if ngu-lieu == none and tieu-de == none { none } else {
    let nd = {
      if tieu-de != none { align(center, block(below: 0.6em, strong(md(tieu-de)))) }
      if ngu-lieu != none { set par(justify: hs != "beamer"); md(ngu-lieu, dong: dong) }
    }
    if khung { rect(width: 100%, inset: 10pt, radius: 4pt, stroke: 0.8pt + luma(60), nd) } else { nd }
  }
  if hs == "dapan" { body }
  else if hs == "beamer" {
    if am-thanh != none {
      _slide([Listening], (w, h) => align(center + horizon,
        text(size: 1.2em)[▶ Audio: #raw(am-thanh)]))
    }
    if nl != none {
      _slide(if tieu-de != none { md(tieu-de) } else [Reading], (w, h) => _vua(nl, w, h, toi-da: 1.4))
    }
    _nl.update(nl)
    body
    _nl.update(none)
  } else {
    if am-thanh != none and hs == "loigiai" {
      block(text(size: 0.9em, fill: luma(80))[Audio: #raw(am-thanh)])
    }
    if nl != none { block(width: 100%, above: 0.7em, below: 0.5em, _the-id(id) + nl) }
    if loi-nghe != none and hs == "loigiai" {
      block(width: 100%, inset: 8pt, radius: 3pt, fill: luma(245), stroke: 0.5pt + luma(180),
        [*Transcript.* #md(loi-nghe, dong: true)])
    }
    body
  }
}
}

// =====================================================================
//  conic-english — KHUNG ĐỀ: đầu đề, PART, hết đề, bảng đáp án
// =====================================================================
#import "chung.typ": *
#import "cau.typ": _slide, _vua

#let _ma-de = state("ce-ma-de", none)
#let _dem-phan = counter("ce-phan")

#let _dong-cham(w) = box(width: w, repeat[.])

/// Khung một đề tiếng Anh. Dùng: `#show: de-anh.with(...)`.
#let de-anh(
  so-gd: none,          // "SỞ GD&ĐT ..."
  truong: none,         // "TRƯỜNG THPT ..."
  ky-thi: none,         // "ĐỀ KIỂM TRA GIỮA KỲ I"
  nam-hoc: none,        // "2026 – 2027"
  mon: "TIẾNG ANH",
  lop: none,            // 10 | 11 | 12
  thoi-gian: none,      // "50 phút"
  ma-de: none,          // "1201"
  ho-so: auto,          // auto = theo --input ho-so=..., mặc định dethi
  hien-ho-ten: true,
  hien-id: false,       // true = in mã ID cạnh mỗi câu (danh mục kho)
  xem-nhanh: false,     // true = trang hẹp, cao tự động, bỏ đầu đề (khung xem trước của app)
  ghi-chu: none,        // dòng ghi chú dưới đầu đề
  nhan-cau: "Question",
  mau: rgb("#1f4e79"),
  mau-cau: rgb("#7030a0"),   // màu "Question n." (tím, giống bản Word)
  co-chu: 10.5pt,       // CỠ CHỮ (pt). Times New Roman 10,5 — tiết kiệm giấy (vd. 10pt cho vừa trang, 12pt cho dễ đọc)
  gian-dong: 1.0,       // HỆ SỐ GIÃN DÒNG: 1.0 = mặc định · 0.85 = khít hơn (đề lố sang trang vài dòng) · 1.2 = thoáng hơn
  phong: _phong,
  tron-pa: false,       // true = TRỘN phương án các câu có True(...) (theo mã đề; khoa-pa: true để giữ)
  mam: auto,            // hạt trộn; auto = theo mã đề
  body,
) = {
  _tron.update((bat: tron-pa, mam: _bam(if mam != auto { repr(mam) } else if ma-de == none { "0" } else { repr(ma-de) })))
  let hs-goc = if ho-so == auto { _chuan-hs(sys.inputs.at("ho-so", default: "dethi")) } else { _chuan-hs(ho-so) }
  _hs.update(hs-goc)
  _mau.update(mau)
  _mau-cau.update(mau-cau)
  _nhan.update(nhan-cau)
  _ma-de.update(ma-de)
  _hien-id.update(hien-id)
  _gian.update(gian-dong)
  set text(font: phong, size: co-chu, lang: "en")
  set par(justify: true, leading: 0.62em * gian-dong, spacing: 0.75em * gian-dong)

  let mon-lop = [MÔN: #mon#if lop != none [ – LỚP #lop]]

  if hs-goc == "beamer" {
    set page(paper: "presentation-16-9", margin: (x: 1.4cm, y: 1.1cm),
      footer: context align(right, text(size: 9pt, fill: luma(130),
        [#counter(page).display()])))
    set text(size: 24pt)
    set par(justify: false)
    set text(hyphenate: false)
    // slide tiêu đề
    align(center + horizon, {
      if truong != none { text(size: 0.8em, upper(truong)); linebreak() }
      v(0.4em)
      text(size: 1.35em, weight: "bold", fill: mau, if ky-thi != none { ky-thi } else [ENGLISH PRACTICE])
      linebreak()
      text(size: 0.9em, mon-lop)
      if ma-de != none { linebreak(); text(size: 0.75em)[Mã đề #ma-de] }
    })
    body
  } else if xem-nhanh {
    set page(width: 15cm, height: auto, margin: (x: 0.45cm, y: 0.4cm), footer: none)
    if hs-goc == "loigiai" { _hien.update(true) }
    body
  } else {

  // Lề hẹp cho tiết kiệm giấy (đề 40 câu ≈ 4 trang): trái 1,5 · phải 1,2 · trên 1,0 · dưới 1,3 cm
  set page(paper: "a4", margin: (left: 1.5cm, right: 1.2cm, top: 1.0cm, bottom: 1.3cm), footer-descent: 35%,
    footer: context {
      let n = counter(page).final().first()
      set text(size: 9pt, fill: luma(90))
      align(center)[Trang #counter(page).display() / #n#if ma-de != none [ – Mã đề #ma-de]]
    })

  if hs-goc == "loigiai" { _hien.update(true) }

  // ---------- ĐẦU ĐỀ ----------
  let trai = {
    set align(center)
    let dong = ()
    if so-gd != none { dong.push(upper(so-gd)) }
    if truong != none { dong.push(strong(upper(truong))) }
    if hs-goc == "dethi" {
      dong.push(line(length: 30%, stroke: 0.6pt))
      dong.push(context text(style: "italic", size: 0.92em)[(Đề thi có #counter(page).final().first() trang)])
    } else {
      dong.push(box(stroke: 0.8pt, inset: (x: 6pt, y: 3pt),
        strong(if hs-goc == "loigiai" [ĐỀ + LỜI GIẢI] else [ĐÁP ÁN])))
    }
    stack(dir: ttb, spacing: 0.45em, ..dong.map(x => align(center, x)))
  }
  let phai = {
    set align(center)
    if ky-thi != none { strong(upper(ky-thi)); linebreak() }
    if nam-hoc != none { strong[NĂM HỌC #nam-hoc]; linebreak() }
    strong(mon-lop)
    if thoi-gian != none { linebreak(); emph[Thời gian làm bài: #thoi-gian, không kể thời gian phát đề] }
  }
  grid(columns: (1fr, 1.35fr), column-gutter: 8pt, trai, phai)
  v(0.5em)
  if hs-goc == "dethi" and (hien-ho-ten or ma-de != none) {
    let o-ma = if ma-de != none { box(stroke: 0.8pt, inset: (x: 8pt, y: 4pt), strong[Mã đề #ma-de]) }
    if hien-ho-ten {
      [Họ và tên: #_dong-cham(1fr) Số báo danh: #_dong-cham(3cm)#if o-ma != none [#h(8pt)#o-ma]]
    } else { align(right, o-ma) }
  } else if hs-goc != "dethi" and ma-de != none {
    align(right, box(stroke: 0.8pt, inset: (x: 8pt, y: 4pt), strong[Mã đề #ma-de]))
  }
  if ghi-chu != none { block(above: 0.4em, emph(ghi-chu)) }
  v(0.3em)
  body
  }
}

/// Tiêu đề một PART kèm lời dẫn (yêu cầu) in nghiêng đậm.
#let phan(so: auto, yeu-cau: none, ten: none) = {
  _dem-phan.step()
  context {
    let hs = _hs.get()
    if hs == "dapan" { return }
    let n = if so == auto { _dem-phan.get().first() } else { so }
    let tieu = [PART #n.#if ten != none [ #upper(ten)]]
    _phan-ht.update(tieu)
    if hs == "beamer" {
      _slide(tieu, (w, h) => align(horizon, _vua(text(size: 1.05em, md(yeu-cau)), w, h * 0.7, toi-da: 1.3)))
    } else {
      let k = _gian.get()
      block(width: 100%, above: 0.9em * k, below: 0.45em * k,
        [#text(weight: "bold", fill: _mau.get(), tieu) #if yeu-cau != none { text(weight: "bold", style: "italic", md(yeu-cau)) }])
    }
  }
}

/// Dòng kết thúc đề.
#let het(chu: [THE END]) = context {
  let hs = _hs.get()
  if hs in ("dapan", "beamer") { return }
  block(width: 100%, above: 1.4em, align(center, text(weight: "bold")[––––––––– #chu –––––––––]))
  if hs == "dethi" {
    align(center, text(size: 0.9em, style: "italic")[Thí sinh không được sử dụng tài liệu. Cán bộ coi thi không giải thích gì thêm.])
  }
}

/// Bảng đáp án gom TỰ ĐỘNG từ mọi câu trong đề.
/// Hiện ở bản `loigiai` và `dapan`; bản `dethi`/`beamer` bỏ qua
/// (trừ khi `luon-hien: true`).
#let bang-dap-an(tieu-de: auto, moi-hang: 10, luon-hien: false, ngat-trang: auto) = context {
  let hs = _hs.get()
  if not luon-hien and hs in ("dethi", "beamer") { return }
  let ds = query(<ce-da>).map(m => m.value).filter(v => v.so != none)
  if ds.len() == 0 { return }
  let chu = ds.filter(v => v.loai == "chu")
  let loi = ds.filter(v => v.loai == "loi")
  if (ngat-trang == true) or (ngat-trang == auto and hs == "loigiai") { pagebreak(weak: true) }
  let md-de = _ma-de.get()
  align(center, text(size: 1.15em, weight: "bold", fill: _mau.get(),
    if tieu-de == auto [BẢNG ĐÁP ÁN#if md-de != none [ – MÃ ĐỀ #md-de]] else { tieu-de }))
  v(0.4em)
  if chu.len() > 0 {
    let i = 0
    while i < chu.len() {
      let hang = chu.slice(i, calc.min(i + moi-hang, chu.len()))
      let thieu = moi-hang - hang.len()
      table(columns: (auto,) + (1fr,) * moi-hang, align: center + horizon, inset: 5pt,
        stroke: 0.5pt + luma(120),
        table.cell(fill: luma(235))[*Câu*], ..hang.map(v => table.cell(fill: luma(235), strong(str(v.so)))),
        ..range(thieu).map(_ => table.cell(fill: luma(235))[]),
        [*Đ.án*], ..hang.map(v => text(weight: "bold", fill: _mau-dung, md(v.da))),
        ..range(thieu).map(_ => []))
      v(0.3em)
      i += moi-hang
    }
  }
  if loi.len() > 0 {
    v(0.4em)
    table(columns: (auto, 1fr), inset: 5pt, stroke: 0.5pt + luma(120),
      table.header(table.cell(fill: luma(235))[*Câu*], table.cell(fill: luma(235))[*Đáp án (phần tự luận)*]),
      ..loi.map(v => (strong(str(v.so)), if v.da == "TL" [_Xem gợi ý trong bản lời giải_] else { md(v.da) })).flatten())
  }
}

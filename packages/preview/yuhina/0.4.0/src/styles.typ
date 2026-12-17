// src/styles.typ
// 可個別套用的排版規則、common-style 與 plain-links

#import "fonts.typ": font-hei, font-kai, font-song, show-cn-fakebold-smart
#import "title.typ": normalize-authors, plain-text
#import "heading.typ": heading-numbering, heading-numbering-large, heading-path, in-outline

// ============================================================
// § 可個別套用的排版規則
//
//   每個函式都以 `show: xxx` 或 `show: xxx.with(...)` 套用，只影響其後的內容，
//   可依需要挑選、調整順序或替換其中幾項。
//   common-style 則依下列順序全部套用。
//
//   document-style   PDF 標題與作者 / PDF title and authors
//   page-style       紙張、邊距、頁碼 / Paper, margins, page numbers
//   text-style       字型、語言、CJK 粗體 / Fonts, language, CJK bold
//   par-style        段落 / Paragraphs
//   quote-style      區塊引用 / Block quotes
//   list-style       編號與項目清單 / Numbered and bulleted lists
//   figure-style     圖說 / Figure captions
//   footnote-style   註腳 / Footnotes
//   heading-style    標題編號與外觀 / Heading numbering and display
//   ref-style        交互參照 / Cross-references
// ============================================================

// PDF 中繼資料：標題與作者。作者姓名可為字串或內容（與 title-block 相同），
// 內容會轉為純文字，因為 PDF 的作者欄只收字串；沒有姓名者略去。
#let document-style(title: "", authors: (), body) = {
  let author-names = normalize-authors(authors)
    .map(a => plain-text(if type(a) == dictionary { a.at("name", default: "") } else { a }).trim())
    .filter(n => n != "")
  set document(title: title, author: author-names)
  body
}

// 頁面：紙張、邊距、頁尾置中頁碼
#let page-style(paper: "a4", margin: (x: 3cm, y: 2.5cm), body) = {
  set page(paper: paper, margin: margin, numbering: "1", number-align: center)
  body
}

// 字型與語言；CJK 粗體依字型改用真粗體或 cuti 偽粗體
#let text-style(font: font-song, size: 12pt, body) = {
  set text(font: font, size: size, lang: "zh", region: "tw")
  show: show-cn-fakebold-smart
  set underline(offset: .2em, stroke: .05em, evade: false)
  body
}

// 段落：筆記預設不縮排；衍生模板可傳入 first-line-indent 等參數
#let par-style(first-line-indent: 0em, leading: 1.1em, spacing: 1.6em, body) = {
  set par(first-line-indent: first-line-indent, leading: leading, justify: true, spacing: spacing)
  body
}

// 區塊引用
#let quote-style(font: font-kai, body) = {
  show quote.where(block: true): set text(font: font)
  body
}

// 編號清單：依層級採臺灣公文常用格式 1. → (1) → A. → (A) → a. → (a)
#let list-style(body) = {
  set enum(
    full: true,
    numbering: (..nums) => {
      let n = nums.pos()
      let pats = ("1.", "(1)", "A.", "(A)", "a.", "(a)")
      numbering(pats.at(calc.min(n.len(), pats.len()) - 1), n.last())
    },
  )
  set list(marker: ([•], [▪], [◆]))
  body
}

// 圖說：楷體；圖片的圖說置於上方
#let figure-style(font: font-kai, body) = {
  show figure.caption: set text(font: font)
  show figure.where(kind: image): set figure.caption(position: top)
  body
}

// 移除「CJK 字元或全形標點之後」的換行空白（內部實作）。
// 原始碼中 CJK 文字之間的換行會被 Typst 當成空白（typst#792），例如
//   #cite(<甲>, form: "prose")；
//   #cite(<乙>, form: "prose")
// 會排成「甲；␣乙」。若空白的前一個子元素是 text，且以 CJK 字元或全形標點結尾，
// 就略去該空白；前一個子元素以拉丁字母結尾時（例如英文單字之間的換行）保留空白。
// 限制：只處理最外層的子元素，不深入 strong、emph 等元素內部。
#let cjk-break-end = regex("[\p{Han}\p{Bopomofo}\u{3000}-\u{303F}\u{FF00}-\u{FFEF}…—]$")
#let strip-cjk-break(body) = {
  if type(body) != content or body.func() != [].func() { return body }
  let children = body.children
  let out = ()
  for (i, child) in children.enumerate() {
    let prev = if i > 0 { children.at(i - 1) } else { none }
    let after-cjk = prev != none and prev.func() == text and prev.text.contains(cjk-break-end)
    if child == [ ] and after-cjk { continue }
    out.push(child)
  }
  out.sum(default: [])
}

// 註腳：文內標籤黑體上標；頁底懸掛縮排；註腳內文中 CJK 之後的換行不產生空白
//   - size：註腳文字的字級；none 沿用 Typst 預設的註腳字級。
//   - line-height：行高，即相鄰兩行基線的距離，例如 12pt；none 沿用預設行距。
//     設定時，各則註腳之間（以及分隔線與第一則之間）也採相同行高，模仿 Word 的「最小行高」。
#let footnote-style(font: font-song, label-font: font-hei, size: none, line-height: none, body) = {
  show footnote: set text(font: label-font)
  // footnote.entry 的 gap 在註腳區之外解析，所以 em 以內文字級計算；size 有值時改用它。
  let entry-gap = if line-height == none { none } else { line-height - if size != none { size } else { 1em } }
  set footnote.entry(gap: entry-gap) if line-height != none

  show footnote.entry: it => {
    set text(font: font, weight: "regular")
    set text(size: size) if size != none
    // 行盒固定為 1em（CJK 的字身框），再以行距補足行高；較高的行內內容仍會撐開該行。
    set text(top-edge: 0.88em, bottom-edge: -0.12em) if line-height != none
    let leading = if line-height == none { 0.9em } else { line-height - 1em }
    set par(leading: leading, spacing: leading)

    let loc = it.note.location()
    let label = text(font: label-font)[#super[#counter(footnote).display(at: loc)]]

    // 以 grid 切兩欄實現懸掛縮排；以 block 的 bottom inset 控制註腳間距。
    // 編號欄寬 1.25em；編號較寬（例如四位數或四個以上的星號）時，改為編號寬度加 0.2em，
    // 以免編號壓到內文；三位數與三個星號以內仍為 1.25em，版面不變。
    // 不用 auto：auto 會使各則內文的起點隨編號位數而不同。
    context block(
      width: 100%,
      inset: (bottom: if line-height == none { 0.6em } else { 0pt }),
      grid(
        columns: (calc.max(1.25em.to-absolute(), measure(label).width + 0.2em.to-absolute()), 1fr),
        // Left: number, right: 內文
        label, strip-cjk-break(it.note.body),
      ),
    )
  }

  body
}

// 標題：編號見 heading-number；外觀如下
//   - large: 是否在最上層多加一層「Ch. 1」，供分章的長篇文件使用
//   - weight: 標題粗細，預設粗體；例如期刊要求標楷體不加粗時傳入 "regular"
//   - sizes: 各層字級的陣列，第一個元素為第一層，例如 (18pt, 14pt)；未列出或為 none 的層級
//            沿用 Typst 預設（第一層 1.4em、第二層 1.2em、其餘同內文；large 時，有編號的章
//            另外放大 1.25 倍）。以 show-set 規則實作，
//            所以其後另寫的 show heading 轉換規則（例如改寫某個標題）仍會套用這些字級。
//   - 第一層：置中，有無編號皆同；large 時第一層為「章」，另起新頁，有編號者字級大一號
//   - 其餘層級：靠左
//   - 間距：標題下方的間距等於內文段距（par.spacing）。標題後接內文時與原本相同；
//     標題緊接下一個標題時（例如「壹、」之後直接是「一、」），兩者之間也有一個段距。
//   - 標題內的註腳：請用 hfn 而非 footnote，否則目次會再產生一個註腳（見 heading.typ）。
//     本函式於 outline 前後記錄「位於目次內」，hfn 據此在目次中不輸出。
//
// 段距在套用 heading-style 之處以當時的內文字級換算為絕對長度，否則 em 會以標題字級
// 計算。因此請在 text-style、par-style 之後套用（common-style 即是如此）；其後才改的
// 字級或段距不會反映在標題間距上。
#let heading-style(font: font-hei, large: false, weight: "bold", sizes: (), body) = context {
  assert(
    type(sizes) == array and sizes.all(s => s == none or type(s) == length),
    message: "heading-style: sizes must be an array of lengths or none, e.g. (18pt, 14pt)",
  )
  show heading: set text(font: font, weight: weight)
  show heading: set block(below: par.spacing.to-absolute())

  set heading(numbering: if large { heading-numbering-large } else { heading-numbering })

  // 供 hfn 判斷是否位於目次內；包在 outline 外層，故不受 outline.entry 的自訂影響
  show outline: it => {
    in-outline.update(true)
    it
    in-outline.update(false)
  }

  show heading: it => {
    let numbered = it.numbering != none
    // 只輸出編號與標題文字，不交回 it：交回 it 會改用 Typst 內建的標題排版，
    // 標題下方的間距較小，其後第一段也會失去首行縮排。
    let displayed = {
      if numbered { counter(heading).display(it.numbering) }
      it.body
    }
    set par(first-line-indent: 0em)
    if it.level == 1 {
      if large { pagebreak(weak: true) }
      set text(size: 1.25em) if large and numbered
      set align(center)
      displayed
    } else {
      set align(left)
      displayed
    }
  }

  // 各層字級：逐層包上 show-set 規則
  sizes
    .enumerate()
    .fold(body, (acc, (i, size)) => {
      if size == none { return acc }
      show heading.where(level: i + 1): set text(size: size)
      acc
    })
}

// 交互參照：
//   - @label 指向採 yuhina 編號的標題時，輸出完整層級路徑，例如「壹、二、(三)」；
//     以 @label[見] 傳入的補充文字會接在路徑前面。
//     是否有「Ch. 1」一層，由該標題的編號函式判斷，不必另行指定 large。
//   - @label 指向註腳時，輸出「註」加上該註的編號，例如「註5」；@label[前揭註] 以方括號
//     內容取代「註」。編號依該註的 numbering 輸出（星號註輸出「註**」）。
//     Typst 預設輸出上標的註號，在中文行文中容易誤認為另一個註腳。
// 在 heading-style 之後自訂編號的標題（如 set heading(numbering: "1.1")）、頁碼參照
// ref(form: "page") 與其餘參照（含文獻引用）原樣交回，採 Typst 預設的格式。
#let ref-style(body) = {
  show ref: it => {
    if it.form != "normal" { return it }
    let el = it.element
    if el == none { return it }
    if el.func() == footnote {
      let supplement = if it.supplement == auto { [註] } else { it.supplement }
      let number = numbering(el.numbering, ..counter(footnote).at(el.location()))
      return link(el.location(), [#supplement#number])
    }
    if el.func() != heading { return it }
    let large = if el.numbering == heading-numbering { false } else if el.numbering == heading-numbering-large {
      true
    } else { return it }
    let path = heading-path(counter(heading).at(el.location()), large: large)
    let supplement = if it.supplement == auto { none } else { it.supplement }
    link(el.location(), [#supplement#path])
  }
  body
}

// ============================================================
// § 基本排版規則（全部套用）
//
//   以 `show: common-style.with(...)` 套用。入口檔可在其後再寫
//   set 規則覆寫（例如段落縮排），較內層的 set 規則優先；
//   需要更細的控制時，改為個別套用上列函式。
//
//   - large: 是否在最上層多加一層「Ch. 1」，供分章的長篇文件使用
//   - fonts: 覆寫字型的 dictionary，可用的鍵為 song、hei、kai，值為字型清單；
//            未列出的鍵使用預設。例如 fonts: (song: ("Libertinus Serif", "Noto Serif CJK TC"))。
//            song 用於內文與註腳，hei 用於標題與註腳編號，kai 用於區塊引用與圖說。
//            若要保留預設的降級順序，只在前面加字型：("My Font", ..font-song)。
//            title-block 與 inquote 不經過 common-style，請另以各自的 font 參數指定。
//   - page、text、par、footnote、heading: 轉交給同名規則的其他參數，例如
//            par: (first-line-indent: 2em)、footnote: (size: 9pt, line-height: 12pt)。
//            字型一律經由 fonts 指定（footnote 的 label-font 除外），large 經由 large 指定，
//            所以這些 dictionary 不收 font 與 large；寫了不接受的鍵會直接報錯。
//            衍生模板因此不必為了調整參數而自行重寫上列的套用順序。
// ============================================================
#let common-style(
  title: "",
  authors: (),
  large: false,
  fonts: (:),
  page: (:),
  text: (:),
  par: (:),
  footnote: (:),
  heading: (:),
  body,
) = {
  // 檢查轉交的參數：必須是 dictionary，且只含該規則接受的鍵
  let check(name, options, allowed) = {
    assert(
      type(options) == dictionary,
      message: "common-style: " + name + " must be a dictionary, e.g. " + name + ": (" + allowed.first() + ": ...)",
    )
    for key in options.keys() {
      assert(
        key in allowed,
        message: "common-style: unknown key `" + key + "` in " + name + "; expected " + allowed.join(", "),
      )
    }
  }
  check("fonts", fonts, ("song", "hei", "kai"))
  check("page", page, ("paper", "margin"))
  check("text", text, ("size",))
  check("par", par, ("first-line-indent", "leading", "spacing"))
  check("footnote", footnote, ("label-font", "size", "line-height"))
  check("heading", heading, ("weight", "sizes"))

  let song = fonts.at("song", default: font-song)
  let hei = fonts.at("hei", default: font-hei)
  let kai = fonts.at("kai", default: font-kai)

  show: document-style.with(title: title, authors: authors)
  show: page-style.with(..page)
  show: text-style.with(font: song, ..text)
  show: par-style.with(..par)
  show: quote-style.with(font: kai)
  show: list-style
  show: figure-style.with(font: kai)
  show: footnote-style.with(font: song, label-font: hei, ..footnote)
  show: heading-style.with(font: hei, large: large, ..heading)
  show: ref-style
  body
}

// ============================================================
// § 移除超連結樣式
//
//   引用（Typst 原生 cite，或衍生模板所用 citrus 的 cite）會被包成
//   指向參考文獻的 link，在註腳中顯示為超連結。以 `show: plain-links` 套用後，
//   其後內容的連結一律只輸出文字。請在 outline 之後才套用，
//   以免目錄失去頁內跳轉。
// ============================================================
#let plain-links(body) = {
  show link: it => it.body
  body
}

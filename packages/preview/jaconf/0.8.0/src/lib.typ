// import third-party packages
#import "@preview/codly:2.0.0" as codly
#import "@preview/ctheorems:2.0.0": thm, thm-state
#import "@preview/cjk-unbreak:0.2.3": remove-cjk-break-space

// Theorem environments
// ctheorems の thm-rules は使わず、必要な規則だけを jaconf() で設定する。
// thm-rules は数式にも show rule を入れ、番号なしの数式が式番号を消費したり、
// 利用者の数式の show rule と組み合わせると show rule の深さの上限に達したりするため。
#let heading-font-text(body) = context {
  let fonts = query(<heading-font>)
  // jaconf() を使わない文書では、見出しフォントが決まっていないので本文のフォントのままにする
  if fonts.len() > 0 { text(font: fonts.first().value, body) } else { body }
}
// 見出しと本文の組み方。ctheorems の thm-fmt-block は見出しを box で囲み、
// 両端揃えの行で見出しの後の空白幅が変わるため、同じ組み方を自前で持つ。
#let thm-fmt(thm, name-fmt: name => emph[(#name)], body-fmt: body => body, separator: [#h(0.5em)]) = {
  let name = if thm.name != none { [ #name-fmt(thm.name)] } else { [] }
  let title = thm.supplement
  if thm.number != none { title += [ #thm.number] }
  block(width: 100%, ..thm.args, [#strong(title)#name#separator#body-fmt(thm.body)])
}
// 定理などの呼び名。jaconf() の language が "en" なら英語にする
#let thm-supplement(ja, en) = heading-font-text(context {
  let languages = query(<jaconf-language>)
  if languages.len() > 0 and languages.first().value == "en" { en } else { ja }
})
#let thmja(counter, supplement) = thm.with(
  supplement: supplement,
  counter: counter,
  base: none,
  fmt: thm-fmt,
  // 参照は「定理 1」全体をリンクにする
  ref-fmt: thm => {
    let supplement = if thm.ref-supplement != none { thm.ref-supplement } else { thm.supplement }
    link(thm.loc, [#supplement~#thm.number])
  },
)
#let definition = thmja("definition", thm-supplement([定義], [Definition]))
#let lemma = thmja("lemma", thm-supplement([補題], [Lemma]))
#let theorem = thmja("theorem", thm-supplement([定理], [Theorem]))
#let corollary = thmja("corollary", thm-supplement([系], [Corollary]))

// Proof: 末尾に □ をつける。#qedhere を置いた証明では、その位置に □ を出して末尾には出さない。
#let qed-done = state("jaconf-qed-done", ())
#let qed-mark = {
  $square$
  qed-done.update(stack => if stack.len() > 0 { stack.slice(0, -1) + (true,) } else { stack })
}
#let qedhere = {
  h(1fr)
  qed-mark
}
#let proof-body(body) = {
  qed-done.update(stack => stack + (false,))
  body
  context if qed-done.get().last() == false {
    h(1fr)
    qed-mark
  }
  qed-done.update(stack => stack.slice(0, -1))
}
#let proof = thm.with(
  supplement: thm-supplement([証明], [Proof]),
  counter: "proof",
  numbering: none,
  fmt: thm-fmt.with(name-fmt: emph, body-fmt: proof-body, separator: [#h(0.9em)]),
)

// 見出しを参照で出す時に使う文字。ラベルや脚注まで複製すると、ラベルの重複で止まったり脚注が増えたりするので除く
#let reference-text(it) = {
  if type(it) == str { it }
  else if it.func() in (footnote, metadata, hide) { none }
  else if it.func() == math.equation { math.equation(it.body) }
  else if it.func() == linebreak or it == [ ] { [ ] }
  else if it.has("children") { it.children.map(reference-text).join() }
  else if it.has("child") { reference-text(it.child) }
  else if it.has("text") { it.text }
  else if it.has("body") { reference-text(it.body) }
  else { it }
}

// abstract-margin・keywords-margin の既定値。省略されたキーを補うのにも使う
#let default-block-margin = (top: 1em, bottom: 1em, left: 0.7cm, right: 0.7cm)

// 既定値が auto の引数は、language によって値が変わる
#let jaconf(
  // 基本 Basic
  language: "ja",  // 原稿の言語。"ja" or "en"
  title: [タイトル],
  title-en: [Title in English],
  authors: [著者],
  authors-en: [Authors in English],
  abstract: none,
  keywords: (),
  // フォント名 Font family
  font-heading: auto,  // ja: "Noto Sans CJK JP"、en: font-latin。サンセリフ体、ゴシック体などの指定を推奨
  font-main: auto,  // ja: "Noto Serif CJK JP"、en: font-latin。セリフ体、明朝体などの指定を推奨
  font-latin: "New Computer Modern",
  font-math: "New Computer Modern Math",
  // 外観 Appearance
  paper-margin: (top: 20mm, bottom: 27mm, left: 20mm, right: 20mm),
  paper-columns: 2,  // 1: single column, 2: double column
  page-number: none,  // e.g. "1/1"
  column-gutter: 4%+0pt,
  spacing-heading: 1.2em,
  front-matter-order: auto,  // ja: ("title", "authors", "title-en", "authors-en", "abstract", "keywords")、en: 和文の "title" と "authors" を除いたもの。独自コンテンツの追加も可能
  front-matter-spacing: 1.5em,
  front-matter-margin: 2.0em,
  abstract-margin: default-block-margin,  // 一部のキーだけの指定も可能
  abstract-language: "en",  // "ja" or "en"
  keywords-margin: default-block-margin,  // 一部のキーだけの指定も可能
  keywords-language: "en",  // "ja" or "en"
  bibliography-style: "sice.csl",  // "sice.csl", "rsj.csl", "ieee", etc.
  // 見出し Headings
  heading-abstract: [*Abstract--*],
  heading-keywords: [*Keywords*: ],
  heading-bibliography: auto,  // ja: [参　考　文　献]、en: [References]
  heading-appendix: auto,  // ja: [付　録]、en: [Appendix]
  // フォントサイズ Font size
  font-size-title: 16pt,
  font-size-title-en: 12pt,
  font-size-authors: 12pt,
  font-size-authors-en: 12pt,
  font-size-abstract: 10pt,
  font-size-heading: 12pt,
  font-size-main: 10pt,
  font-size-bibliography: 9pt,
  // 補足語 Supplement
  supplement-image: auto,  // ja: [図]、en: [Fig.]
  supplement-table: auto,  // ja: [表]、en: [Table]
  supplement-separator: [: ],
  supplement-equation: [],  // 式、Eq. など
  // 番号付け Numbering
  numbering-headings: "1.1",
  numbering-equation: "(1)",
  numbering-appendix: "A.1",
  // 本文
  body
) = {
  assert(language in ("ja", "en"), message: "language must be \"ja\" or \"en\"")
  let en = language == "en"
  let default(value, ja: none, en: none) = if value != auto { value } else if language == "en" { en } else { ja }
  // 英文では、引用符やダッシュの前の空白まで消えてしまうので適用しない
  let remove-break-space = if en { it => it } else { remove-cjk-break-space }
  // 英文原稿でも、和文の文献などのために和文フォントを後ろに足す
  let font-heading = default(font-heading, ja: "Noto Sans CJK JP", en: (font-latin, "Noto Sans CJK JP").flatten())
  let font-main = default(font-main, ja: "Noto Serif CJK JP", en: (font-latin, "Noto Serif CJK JP").flatten())
  let front-matter-order = default(
    front-matter-order,
    ja: ("title", "authors", "title-en", "authors-en", "abstract", "keywords"),
    en: ("title-en", "authors-en", "abstract", "keywords"),
  )
  let heading-bibliography = default(heading-bibliography, ja: [参　考　文　献], en: [References])
  let heading-appendix = default(heading-appendix, ja: [付　録], en: [Appendix])
  let supplement-image = default(supplement-image, ja: [図], en: [Fig.])
  let supplement-table = default(supplement-table, ja: [表], en: [Table])

  // Set metadata.
  [#metadata(language) <jaconf-language>]
  [#metadata(font-heading) <heading-font>]
  [#metadata(heading-appendix) <appendix-heading>]
  [#metadata(numbering-appendix) <appendix-numbering>]

  // Enable packages.
  show figure.where(kind: "thm-env"): it => {
    set block(breakable: true)
    set align(start)
    it.body
  }
  show raw.where(block: true): codly.new

  // Set document metadata.
  set document(title: if en { title-en } else { title })

  // Configure the page.
  set page(
    paper: "a4",
    margin: paper-margin,
    numbering: page-number
  )
  set text(font-size-main, font: font-main, lang: language)
  set par(leading: 0.5em, justify: true, spacing: 0.6em, first-line-indent: (amount: 1em, all: true))

  // Configure equations.
  set math.equation(numbering: numbering-equation)
  show math.equation: it => {
    set text(font: font-math)
    it
  }

  // Configure appearance of references
  show ref: it => {
    // Equation -> (n).
    // See https://typst.app/docs/reference/model/ref/
    let eq = math.equation
    let el = it.element
    if el != none and el.func() == eq {
      let num = numbering(el.numbering, ..counter(eq).at(el.location()))
      link(el.location(), if supplement-equation in (none, [], "") { [#num] } else { [#supplement-equation #num] })
    }
    // Sections -> n章m節l項. (en: Section n.m.l)
    // Appendix -> 付録A. (en: Appendix A)
    else if el != none and el.func() == heading {
      let sec-cnt = counter(heading).at(el.location())
      // appendix() の始まりと終わりの間にあれば、付録の見出し
      let count-before(label) = query(selector(label).before(el.location())).len()
      let in-appendix = count-before(<appendix-start>) > count-before(<appendix-end>)
      if el.numbering == none {
        // 番号のない見出し (謝辞など) は見出しの文字を出す
        link(el.location(), reference-text(el.body))
      } else if en {
        // "1." のように末尾に点のある体裁では、点を除く
        let num = numbering(el.numbering, ..sec-cnt)
        if type(num) == str { num = num.trim(".", at: end) }
        // @sec[Sec.] のように補足語が指定されていれば、それを使う
        let supplement = if it.supplement != auto { it.supplement }
          else if in-appendix { [Appendix] }
          else { [Section] }
        link(el.location(), if supplement in (none, [], "") { [#num] } else { [#supplement~#num] })
      } else if not in-appendix {
        if el.depth == 1 {
          link(el.location(), [#sec-cnt.at(0)章])
        } else if el.depth == 2{
          link(el.location(), [#sec-cnt.at(0)章#sec-cnt.at(1)節])
        } else if el.depth == 3{
          link(el.location(), [#sec-cnt.at(0)章#sec-cnt.at(1)節#sec-cnt.at(2)項])
        } else {
          // 4 階層目以降は呼び名がないので、見出しの番号をそのまま出す
          link(el.location(), [#numbering(el.numbering, ..sec-cnt)])
        }
      } else {
        link(el.location(), [
          付録#numbering(el.numbering, ..sec-cnt)
        ])
      }
    }
    // Theorems -> 定理 n.
    else if el != none and el.func() == figure and el.kind == "thm-env" {
      let meta = query(selector(<meta:thm-env-counter>).after(el.location())).first()
      let thm = thm-state.thm-stored.at(meta.location()).last()
      (thm.ref-fmt)(thm + (ref-supplement: it.citation.supplement))
    } else {
      it
    }
  }

  // Configure lists.
  set enum(indent: 1em)
  set list(indent: 1em)

  // Configure headings.
  set heading(numbering: numbering-headings)
  show heading: set block(spacing: spacing-heading)
  show heading: set text(size: font-size-main, font: font-heading, weight: "bold")
  show heading.where(level: 1): set text(size: font-size-heading)

  // Configure figures.
  show figure.where(kind: table): set figure(placement: top, supplement: supplement-table)
  show figure.where(kind: table): set figure.caption(position: top, separator: supplement-separator)
  show figure.where(kind: image): set figure(placement: top, supplement: supplement-image)
  show figure.where(kind: image): set figure.caption(position: bottom, separator: supplement-separator)

  // 単一要素を文字列で渡された場合 (例: front-matter-order: ("abstract")) は配列に変換する
  let front-matter-order = if type(front-matter-order) == str {
    (front-matter-order,)
  } else {
    front-matter-order
  }
  // keywords を配列に正規化する。配列以外 (str や content) は単一要素配列として扱い、後段の join でエラーにならないようにする。
  // none と空 (空の配列・文字列・content) は none にし、ブロックごと非表示の判定に使う。
  let keywords = if keywords in (none, (), "", []) {
    none
  } else if type(keywords) != array {
    (keywords,)
  } else {
    keywords
  }
  for item in front-matter-order {
    if item == "title" {
      if title != none and title != [] {
        // Display the paper's title.
        align(center, text(font-size-title, title, weight: "bold", font: font-heading))
        v(front-matter-spacing, weak: true)
      }
    } else if item == "authors" {
      if authors != none and authors != [] {
        // Display the authors list.
        align(center, text(font-size-authors, authors, font: font-main))
        v(front-matter-spacing, weak: true)
      }
    } else if item == "title-en" {
      if title-en != none and title-en != [] {
        // Display the paper's title in English.
        align(center, text(font-size-title-en, title-en, weight: "bold", font: font-latin))
        v(front-matter-spacing, weak: true)
      }
    } else if item == "authors-en" {
      if authors-en != none and authors-en != [] {
        // Display the authors list in English.
        align(center, text(font-size-authors-en, authors-en, font: font-latin))
        v(front-matter-spacing, weak: true)
      }
    } else if item == "abstract" {
      if abstract not in (none, [], "") {
        // Display abstract.
        // 和文の文字が無い要旨では、引用符やダッシュの前の空白を残すため、空白を除く処理をしない
        let abstract = if repr(abstract).contains(regex("[\\p{Hiragana}\\p{Katakana}\\p{Han}]")) { remove-break-space(abstract) } else { abstract }
        let abstract-margin = default-block-margin + abstract-margin
        v(abstract-margin.top, weak: true)
        grid(
          columns: (abstract-margin.left, 1fr, abstract-margin.right),
          [],
          {
            set par(first-line-indent: 0em)
            set text(
              font-size-abstract,
              font: if abstract-language == "ja" { font-main }
                else { font-latin }
            )
            [#heading-abstract #h(0.5em) #abstract]
          },
          []
        )
        v(abstract-margin.bottom, weak: true)
      }
    } else if item == "keywords" {
      if keywords != none {
        // Display index terms as keywords.
        let keywords-margin = default-block-margin + keywords-margin
        v(keywords-margin.top, weak: true)
        grid(
          columns: (keywords-margin.left, 1fr, keywords-margin.right),
          [],
          {
            set par(first-line-indent: 0em)
            set text(
              font-size-abstract,
              font: if keywords-language == "ja" { font-main }
                else { font-latin }
            )
            [#heading-keywords #h(0.5em) #keywords.join(", ")]
          },
          []
        )
        v(keywords-margin.bottom, weak: true)
      }
    } else {
      item
    }
  }

  v(front-matter-margin, weak: true)

  // Start two column mode and configure paragraph properties.
  show: columns.with(paper-columns, gutter: column-gutter)

  // Configure Bibliography.
  set bibliography(title: text(size: font-size-heading, heading-bibliography), style: bibliography-style)
  show bibliography: it => {
    set text(font-size-bibliography, lang: "en")
    show regex("[0-9a-zA-Z]"): set text(font: font-latin)
    it
  }

  // Display the paper's contents.
  remove-break-space(body)
}

// 文献データから英語の言語指定 (YAML の language、BibTeX の langid・language) を取り除く。
// CSL では language の有無しか調べられず、英語の指定があると和文の体裁になるため。
// 使い方: #bibliography(drop-english-language(read("refs.yml")))
#let drop-english-language(data) = {
  let data = if type(data) == bytes { str(data) } else { data }
  let yaml = "[\"']?language[\"']?[ \\t]*:[ \\t]*[\"']?(?:eng?(?:[-_][a-z0-9]+)*|english)[\"']?"
  let name = "(?:american|australian|british|canadian|english|newzealand|ukenglish|usenglish)"
  let bib = "(?:langid|language)\\s*=\\s*(?:\\{\\s*" + name + "\\s*\\}|\"\\s*" + name + "\\s*\")"
  // YAML で 1 行に 1 項目を書く形
  data = data.replace(regex("(?im)^[ \\t]*" + yaml + "[ \\t]*(?:#.*)?\\r?$"), "")
  // {language: en, title: ...} の形と BibTeX (項目の間の % のコメントは読み飛ばす)。langid と language が続くと 1 回では片方しか消えないので、2 回行う
  for _ in range(2) {
    data = data.replace(
      regex("(?i)([{,](?:\\s|%[^\\n]*\\n)*)(?:" + yaml + "|" + bib + ")\\s*([,}])"),
      it => {
        let (before, after) = it.captures
        if after == "," { before } else { "}" }
      },
    )
  }
  bytes(data)
}

// Appendix
// jaconf() に渡した numbering-appendix で番号を付ける
#let numbering-from-jaconf(..n) = numbering(query(<appendix-numbering>).first().value, ..n)
// numbering-appendix を渡すと、jaconf() に渡した値より優先する
#let appendix(numbering-appendix: auto, body) = {
  let numbering-appendix = if numbering-appendix == auto { numbering-from-jaconf } else { numbering-appendix }
  [#metadata(none) <appendix-start>]
  counter(heading).update(0)
  // 利用者が kind を付けた図 (アルゴリズムなど) も数え直す。定理環境は章をまたいで数えるので除く
  let reset-figures = context {
    for kind in query(figure).map(it => it.kind).dedup() {
      if kind != "thm-env" { counter(figure.where(kind: kind)).update(0) }
    }
  }
  reset-figures
  // 図表番号は付録の章ごとに数え直す。最初の章より前に置いた図表は最初の章の番号に含める。
  show heading.where(level: 1): it => {
    it
    if it.numbering != none and counter(heading).get().first() > 1 {
      reset-figures
    }
  }
  set heading(numbering: numbering-appendix)
  set figure(numbering: it => {
    let chapter = numbering(numbering-appendix, calc.max(counter(heading).get().first(), 1))
    // "A.1." のように末尾に点のある体裁では、点が二重にならないようにする
    if type(chapter) == str { chapter = chapter.trim(".", at: end) }
    [#chapter.#it]
  })
  context{
    heading(
      numbering: none,
      query(<appendix-heading>).first().value
    )
  }
  body
  [#metadata(none) <appendix-end>]
}

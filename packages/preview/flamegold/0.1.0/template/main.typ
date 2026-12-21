// SPDX-License-Identifier: MIT-0
// 本檔由 flamegold 範本產生，可自由修改、使用與散布，無須保留本授權聲明。
// 編譯：typst compile main.typ

#import "@preview/flamegold:0.1.0": *

#show: paper.with(
  preset: "NTULJ", // "NTULJ"（臺大法學論叢）、"TULR"（臺北大學法學論叢）或 none（泛用格式）
  bib: path("refs.bib"),
  // 最小可行的引註格式，只支援中、英文文獻，詳見該檔開頭的說明。
  // 可換成其他 note 式、不輸出結尾句號的 CSL。
  csl: read("flamegold-minimal.csl"),
  title: "論大清法院如何編制",
  subtitle: "藉外國法比較以改進中國法的探討",
  title-en: "The Organization of the Courts of the Great Qing Dynasty",
  authors: (name: "范進", thanks: "倚參堡大學法律學系碩士生，廣東鄉試第七名亞元。"),
  authors-en: (
    name: "Chin Fan",
    thanks: "LL.M. student, Department of Law, Example University. Ranked 7th in the Guangdong Provincial Examination.",
  ),
  even-header: "課程名稱",
  abstract-zh: [本報告旨在奏請制定《法院編制法》，主張司法獨立應以規範明定制度保障，並參酌中外法制，擬定十五章、一百四十條的條文。其中，考量大清國情，對法官員額、巡迴審判、司法官員休假及終審法院得設置分院等制度作出變通，以兼顧審判效能、地域廣袤的現實及傳統政制。如果皇帝同意，作者請皇帝轉飭憲政編查館審核後頒行。],
  keywords-zh: "法院編制法、法院組織法、憲政編查館",
  abstract-en: [
    This report argues that judicial independence should be safeguarded through explicit statutory provisions. Drawing on both Chinese and foreign legal systems, it proposes the _Court Organization Act_, comprising fifteen chapters and 140 articles. Taking into account the particular circumstances of the Great Qing Empire, the proposed legislation introduces adaptations concerning judicial staffing levels, circuit courts, leave entitlements for judicial officers, and the possibility of establishing branches of the court of final instance. These adaptations seek to balance judicial efficiency with the practical realities of the Empire's vast territory and its traditional political and administrative structures.
  ],
  keywords-en: "Court Organization Act, court organization law, Commission for Studying Constitutional Government",
)

= 緒論 <issue>

東西方各國憲政的萌芽，都以司法獨立為根本；單一引註以 `ncitef` 輸出註腳，並自動加上句號#ncitef("zhangsan2022", "45")。而司法獨立，實際上又有賴法律制度加以維護；引註前後需要加上文字，或一則註腳引用多筆文獻時，則在註腳內使用 `ncite`#footnote[
  參#ncite("lisi2020", "12-15")；
  #ncite(prefix: "不同見解，見", "zhangsan2022", "50")。
]。兩者彼此密切關聯，如同影子與形體一般，互相依存，缺一不可。

= 制定緣起

#keyword[重點]以粗體標示，「#inquote[行內引用]」以楷體標示。外文文獻的句號可改為半形#ncitef("chiang2018", "33", period: ".")。

= 與外國不同處

== 設置分院

同一文獻再次引用時改為前註格式#ncitef("chiang2018", "40", period: ".")。若有較長的引文，可使用區塊引用：

#quote(block: true)[
  大理本古官，逮後厥名互更，要皆專司決劾奏獄，與今日東西各國大審院、帝國裁判所、最高法院等之審理終審事件者，階級相等。顧名思義，乃全國唯一之最高法庭，宜設於京師首善之地，斯崇體制。惟各省幅員廣袤，什倍外國，茲擬折衷德制，凡距京較遠等省，即於高等審判廳內附設大理分院，各庭推事強半之數，由大理院遴派，餘由該廳推事兼充。
]

== 分析

標題加上標籤後即可交互參照（前述@issue）。雖屬各國之通則，而於今日之實際及中國之風習，未宜因襲者，厥有數事：

+ 定額。查各國審判制度，分初級審判、地方審判、高等審判、最高審判為四級。
+ 巡審，即巡迴裁判。
+ 休假，約在中曆自八月迨十月之間。
  + 其制仿於德國，於此時期適值收刈小麥、葡萄，故停止裁判。

= 結論

在此撰寫結論。

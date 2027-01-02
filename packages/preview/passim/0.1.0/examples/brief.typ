#import "@preview/passim:0.1.0": authority, cited, table-of-authorities

#set page("us-letter", margin: 1in, numbering: "i")
#set text(12pt)
#set par(justify: true)

// Real authorities, in an invented argument.
#let marbury = authority(
  "cases",
  [_Marbury v. Madison_, 5 U.S. (1 Cranch) 137 (1803)],
  principal: true,
)
#let mcculloch = authority(
  "cases",
  [_McCulloch v. Maryland_, 17 U.S. (4 Wheat.) 316 (1819)],
)
#let erie = authority("cases", [_Erie R.R. Co. v. Tompkins_, 304 U.S. 64 (1938)])
#let article-three = authority("constitutions", [U.S. Const. art. III, § 2])
#let removal = authority("statutes", [28 U.S.C. § 1441])
#let federal-question = authority("statutes", [28 U.S.C. § 1331])
#let dismissal = authority("rules", [Fed. R. Civ. P. 12(b)(1)])
#let federalist = authority(
  "other",
  [The Federalist No. 78 (Alexander Hamilton)],
  sort-as: "Federalist",
)

#outline(title: [Table of Contents])
#pagebreak()
#table-of-authorities()

#set page(numbering: "1")
#counter(page).update(1)

= Argument

== The Court has jurisdiction under #cited(federal-question)

It is for the courts "to say what the law is." #cited(marbury). The judicial
power reaches this case, #cited(article-three), and Congress has conferred it.
#cited(federal-question).#footnote[See also #cited(federalist).]

#pagebreak()

== Removal was proper

Defendant removed under #cited(removal). Nothing in
#cited(erie)[_Erie_, 304 U.S. at 78], disturbs that result, and
#cited(marbury)[_Marbury_, 5 U.S. at 177], supports it. The motion under
#cited(dismissal)[Rule 12(b)(1)] should be denied.

#pagebreak()

== The statute is within the power of Congress

"Let the end be legitimate." #cited(mcculloch). That settles the question, as
#cited(marbury)[_Marbury_] foresaw.

# pzai-thesis-unofficial

This is an **unofficial** template for a PhD thesis at the [ Promotionszentrum Angewandte Informatik (PZAI)](https://www.oth-regensburg.de/forschen/promotion/promotionszentren/pzai). 

LaTeX template can be found on [GitHub](https://github.com/th-nuernberg/phd-thesis-template/tree/main)

## Usage

``` typst
#import "pzai-thesis-unofficial.typ": appendix, pzai-thesis-unofficial, universities

#show: pzai-thesis-unofficial.with(
  main-title: [A fancy and very good title],
  translated-title: [A fancy and very good translated title],
  degree: "Doktor der Ingenieurwissenschaften (Dr.-Ing.)",
  author: [Mulmus Autorus],
  birth-info: "geboren am 01.01.2000 in Mulmburg",
  exam-date: datetime.today().display(),
  evaluators: (
    "Prof. Dr. Vorname Nachname",
    "Prof. Dr. Vorname Nachname",
  ),
  university: universities.HM,
)
```

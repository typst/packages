# jilid-artikel

Unofficial article layouts for Indonesian university journals.

| Function | Journal | Publisher |
| --- | --- | --- |
| `cakrawala-pendidikan` | [Cakrawala Pendidikan](https://journal.uny.ac.id/index.php/cp) | Universitas Negeri Yogyakarta |
| `jnteti` | [Jurnal Nasional Teknik Elektro dan Teknologi Informasi](https://jurnal.ugm.ac.id/v3/JNTETI) | Universitas Gadjah Mada |
| `jsinbis` | [Jurnal Sistem Informasi Bisnis](https://ejournal.undip.ac.id/index.php/jsinbis) | Universitas Diponegoro |
| `khazanah-informatika` | [Khazanah Informatika](https://journals2.ums.ac.id/khif) | Universitas Muhammadiyah Surakarta |

No journal listed here made or approved this package. Check with your journal
whether it accepts a PDF made with Typst before you submit.

For reports, proposals and theses, use
[jilid](https://typst.app/universe/package/jilid).

## Quick start

```sh
typst init @preview/jilid-artikel
```

Typst creates a folder with a short sample article in Indonesian. Replace its
text with yours.

To use an existing file, add this at its top:

```typ no-run
#import "@preview/jilid-artikel:0.1.1": jnteti

#show: jnteti.with(
  title: [Judul Artikel],
  authors: (
    (
      name: "Nama Penulis",
      affiliation: [Departemen, Universitas, Kota, Indonesia],
      email: "penulis@example.com",
    ),
  ),
  abstract: [Isi abstrak.],
  keywords: ("Satu", "Dua", "Tiga", "Empat"),
  bibliography: bibliography("refs.bib"),
)

= Pendahuluan
```

## Change journals

Every journal takes these same options. Replace `jnteti` in your import and
your show rule with another function name:

```typ no-run
#import "@preview/jilid-artikel:0.1.1": jsinbis

#show: jsinbis.with(
  // keep your options here.
)
```

JSINBIS prints its abstract in English and Indonesian. Give both, and each
other journal picks whichever matches `lang`:

```typ no-run
#show: jsinbis.with(
  abstract: (id: [Isi abstrak.], en: [Abstract text.]),
  keywords: (id: ("Satu", "Dua"), en: ("One", "Two")),
)
```

## Options

- `title`, `short-title`: article title, and a shorter one for running text at
  page edges. `jnteti` and `khazanah-informatika` print it.
- `authors`: each author's `name`, `affiliation` and optional `email`. Use a
  list for several affiliations. Numbers are added for you.
- `abstract`, `keywords`: text and list shown under your title.
- `issue`: `volume`, `number`, `date`, `first-page` and `doi`.
  `khazanah-informatika` prints no DOI.
- `dates`: `received`, `revised`, `accepted` and `published`. Each journal
  prints those it uses.
- `notice`: small text above your title, such as a licence. Only `jnteti` has
  this option.
- `conflicts`, `contributions`, `acknowledgments`: closing sections. Headings
  are added for you.
- `bibliography`, `appendix`: references, then any extra content.
- `lang`: `"id"` for Indonesian or `"en"` for English. This changes every
  label. `cakrawala-pendidikan` starts with `"en"`, all others with `"id"`.
- `fonts`: `body`, plus `heading` for `jnteti` or `header` for `jsinbis` and
  `khazanah-informatika`.

To let a table or figure span both columns, add `scope: "parent"` to its
`figure`.

## Fonts

| Function | Fonts |
| --- | --- |
| `cakrawala-pendidikan` | Times New Roman |
| `jnteti` | Times New Roman, Arial |
| `jsinbis` | Times New Roman, Cambria |
| `khazanah-informatika` | Garamond, Times New Roman |

Where a font is missing, such as in Typst's web app, upload it to your project
or choose another. EB Garamond is a free stand-in for Garamond.

```typ no-run
#import "@preview/jilid-artikel:0.1.1": jnteti

#show: jnteti.with(
  fonts: (body: "TeX Gyre Termes", heading: "TeX Gyre Heros"),
  // add your title, authors and other options here.
)
```

## Limits

- `jsinbis` follows its official Word template. Its recent issues had no public
  PDF to compare with. All other layouts were compared with 2026 articles.
- References follow each journal's own habit. In Indonesian articles, `jnteti`
  writes "dan", "hal." and "dkk.", and `jsinbis` writes "dan" between two
  authors. `khazanah-informatika` keeps English words, as its published
  articles do.
- `cakrawala-pendidikan` keeps English words in references, because no recent
  article in Indonesian was available to compare with.
- Journal logos are left out.

## Licence

Code is [MIT](LICENSE). Files in `template/` are MIT-0, which lets you use
them without attribution.

`src/jnteti.csl` and `src/jsinbis.csl` adapt
[IEEE and Elsevier Harvard citation styles](https://github.com/citation-style-language/styles)
and stay under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

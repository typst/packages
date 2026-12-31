# conic-english

Typst package for **Vietnamese high-school English tests** (THPT, *Global Success* textbooks):
write the questions once, then compile the **student paper**, the **answer + explanation**
version, an **answer key** and **16:9 classroom slides** from the same file.

*Gói Typst soạn đề kiểm tra Tiếng Anh THPT: viết đề một lần, xuất ra bản học sinh, bản lời giải,
bảng đáp án và slide trình chiếu 16:9 từ cùng một file.*

| Student paper (`dethi`) | Answers (`loigiai`) | Slides (`beamer`) |
|---|---|---|
| ![First page of a student test paper with header, exam code and multiple-choice questions](assets/dethi.png) | ![The same test page with correct answers highlighted and explanations](assets/loigiai.png) | ![A 16:9 slide showing a notice on the left and one question with options A to D on the right](assets/beamer.png) |

## Quick start

```typ
#import "@preview/conic-english:0.1.1": *

#show: de-anh.with(
  so-gd: "SỞ GD&ĐT AN GIANG",
  truong: "TRƯỜNG THPT MẪU",
  ky-thi: "KIỂM TRA CUỐI KỲ I",
  nam-hoc: "2026 – 2027",
  lop: 12,
  thoi-gian: "45 phút",
  ma-de: "1201",
  tron-pa: true,   // shuffle options of every question per exam code
  co-chu: 10.5pt,  // font size (default 10.5pt)
  gian-dong: 1.0,  // line-spacing factor (default 1.0)
)

#phan(yeu-cau: "Mark the letter A, B, C or D on your answer sheet to indicate the correct answer to each of the following questions.")
#cau-mc(so: 1, hoi: "She ______ a book when the lights went out.",
  pa: ("reads", "is reading", True("was reading"), "has read"),
  giai: "Past continuous: an action in progress interrupted by another action.")
#cau-mc(so: 2, hoi: "My brother ______ the washing-up every evening.",
  pa: (True("does"), "makes", "takes"))   // 3 options are fine too

#het()
#bang-dap-an()
```

Choose the output with `--input ho-so=…`:

```sh
typst compile --input ho-so=dethi   test.typ student.pdf
typst compile --input ho-so=loigiai test.typ answers.pdf
typst compile --input ho-so=dapan   test.typ key.pdf
typst compile --input ho-so=beamer  test.typ slides.pdf
```

## Marking the correct answer

Wrap the correct option in `True(...)` (alias `Dung(...)`), anywhere in the list.
Because the answer travels with the option text, shuffling never breaks the key:

```typ no-run
#cau-mc(so: 3, pa: ("h#u[ea]d", "br#u[ea]d", True("m#u[ea]t"), "thr#u[ea]d"))
```

With `de-anh(tron-pa: true)` the options of every question are shuffled deterministically
from the exam code (`ma-de`), so codes 1201, 1202 … get different orders and matching keys.
Add `khoa-pa: true` to a question to keep its order (e.g. "All of the above").

## Question types

| Function | Use |
|---|---|
| `cau-mc` | multiple choice (3 or 4 options), pronunciation, stress, vocabulary, grammar, dialogue |
| `cau-sx` | arrange sentences / utterances (`cac-cau:` + options `a – c – b – d`) |
| `cau-ls` | error identification — mark the four parts with `#g[...]` (labels A–D appear below) |
| `cau-ds` | True / False / Not given |
| `cau-nd` | intonation — type ↗ / ↘ in the sentence; students get an empty box for each arrow |
| `ghep-doi` | matching (column A ↔ column B) |
| `dien-tu` | word / word-form completion (`goi-y:` for the word in brackets) |
| `viet-lai` | sentence transformation (`mo-dau:` for the given beginning; `tu-khoa:` + `ket-thuc:` for key word transformation) |
| `tu-luan` | essay / paragraph writing with answer lines |
| `chum` | grouped items sharing one text: passages, notices, leaflets (`khung: true`), listening (`am-thanh:`); numbered blanks with `#o(n)` |

### Intonation

Write the correct arrows where they belong. There is no separate answer to keep in step:

```typ no-run
#cau-nd(so: 4, hoi: "Would you like tea ↗ or coffee ↘?",
  giai: "Choice question: rise on the first option, fall on the last.")
```

The student paper shows an empty box in place of each arrow; `loigiai`, the slides and
`#bang-dap-an()` show the arrows. Use `\n` in the string for a dialogue.

Structure and helpers:

| Function | Use |
|---|---|
| `de-anh` | document setup: header, exam code, profile, fonts, colours |
| `phan` | a PART with its instruction (auto-numbered) |
| `het` | the "THE END" line |
| `bang-dap-an` | answer table collected automatically from all questions |
| `len-giong`, `xuong-giong` | rising / falling arrow |
| `u`, `g`, `o`, `blank`, `md` | underline, labelled underline, numbered blank, `______`, mini-markup |

## Layout

- A4, **Times New Roman 10.5 pt** (falls back to Liberation Serif), narrow margins — a typical
  40-question test fits on 4 pages. Change with `de-anh(co-chu: 12pt, gian-dong: 1.2, phong: "…")` — see below.
- "Question n." in purple, option letters **A. B. C. D.** in blue, PART titles in navy;
  colours via `mau:` / `mau-cau:`.
- Options are laid out automatically in 4 / 2 / 1 columns depending on their length.
- Footer "Trang x / y – Mã đề …"; the header shows "(Đề thi có N trang)".
- `beamer`: one question per slide, the passage on the left, the current blank highlighted.

A complete example with every question type is in [`examples/de-mau.typ`](examples/de-mau.typ).

### Fitting the paper: font size and line spacing

Two `de-anh` parameters let you squeeze a test that runs a few lines onto an extra page,
or give a short test more air:

| Parameter | Default | Effect |
|---|---|---|
| `co-chu` | `10.5pt` | Body font size. Everything (options, passages, tables) scales with it. |
| `gian-dong` | `1.0` | Line-spacing factor, applied to the space between lines, paragraphs, options and questions. `0.85`–`0.9` = tighter, `1.2` = roomier. |

```typ no-run
#show: de-anh.with(ma-de: "1201", co-chu: 10pt, gian-dong: 0.9)
```

*Tiếng Việt:* đề lố sang trang mới vài dòng thì giảm `gian-dong` (vd. `0.9`) hoặc `co-chu` (vd. `10pt`);
muốn chữ to, thoáng thì tăng (vd. `co-chu: 12pt, gian-dong: 1.2`).

## Companion apps

This package is the typesetting engine of a question-bank system (YAML question bank, exam
generation with several codes, Word export, online tests). Those apps are separate; the package
works on its own.

## License

MIT © Thutran1891

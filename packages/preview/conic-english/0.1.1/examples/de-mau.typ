// File thử: gọi TAY mọi dạng câu của conic-english.
// Biên dịch: typst compile --input ho-so=loigiai de-mau.typ
// Phương án ĐÚNG bọc True(...) (như conic-toan). tron-pa: true ⇒ gói tự trộn phương án theo mã đề.
#import "@preview/conic-english:0.1.1": *

#show: de-anh.with(
  so-gd: "Sở GD&ĐT Thành phố",
  truong: "Trường THPT Mẫu",
  ky-thi: "Đề kiểm tra thử các dạng",
  nam-hoc: "2026 – 2027",
  lop: 12,
  thoi-gian: "50 phút",
  ma-de: "1201",
  tron-pa: true,   // trộn phương án các câu có True(...) theo mã đề (đổi ma-de ⇒ thứ tự khác)
)

#phan(yeu-cau: "Read the following advertisement and mark the letter A, B, C or D on your answer sheet to indicate the option that best fits each of the numbered blanks.")
#chum(tieu-de: "VOLUNTEERS NEEDED FOR GREEN CITY PROJECT!", khung: true, dong: true,
  ngu-lieu: "Are you passionate about the environment? Join us this weekend!
- Help plant trees in the local #o(1, da: \"park\").
- Free lunch and T-shirts will be #o(2, da: \"provided\") to all participants.
Contact: green@city.org; price $0!")[
  #cau-mc(so: 1, pa: (True("park"), "parking", "parked", "parks"), giai: "Cần danh từ: _the local park_.")
  #cau-mc(so: 2, pa: ("bought", True("provided"), "taken", "hidden"))
]

#phan(yeu-cau: "Mark the letter A, B, C or D to indicate the word whose underlined part differs from the other three in pronunciation.")
#cau-mc(so: 3, pa: ("h#u[ea]d", "br#u[ea]d", True("m#u[ea]t"), "thr#u[ea]d"), giai: "_meat_ /iː/, còn lại /e/.")
#cau-mc(so: 4, hoi: "She ______ a book when the lights went out.", pa: ("reads", "is reading", True("was reading"), "has read"))

#phan(yeu-cau: "Mark the letter A, B, C or D to indicate the correct arrangement of the sentences.")
#cau-sx(so: 5, cac-cau: ("Finally, I went to sleep at 11 PM.", "I had a very busy day yesterday.", "After that, I did my homework for two hours.", "First, I went to school and had five lessons."),
  pa: (True("b – d – c – a"), "d – c – b – a", "a – c – d – b", "b – c – d – a"), khoa-pa: true)

#phan(yeu-cau: "Mark the letter A, B, C or D to indicate the underlined part that needs correction.")
#cau-ls(so: 6, hoi: "She #g[have] lived here #g[since] 2010, and she #g[is] very #g[happily] with her job.", dap-an: "D", sua: "happy")

#phan(yeu-cau: "Read: _Peter works in a bank in London. He has lived there for 5 years._ Decide T / F / NG.")
#cau-ds(so: 7, hoi: "Peter was born in London.", dap-an: "NG", giai: "Bài chỉ nói anh sống ở đó 5 năm.")

#phan(yeu-cau: "Match the words in Column A with their definitions in Column B.")
#ghep-doi(so-dau: 8, trai: ("Environment", "Conservation", "Deforestation"),
  phai: ("The act of cutting down or burning the trees in an area.", "The natural world in which people, animals and plants live.", "The protection of the natural environment."),
  dap-an: ("B", "C", "A"))

#phan(yeu-cau: "Complete the sentences.")
#dien-tu(so: 11, hoi: "The meeting will start at ______.", dap-an: ("9 AM", "nine a.m."))
#dien-tu(so: 12, hoi: "Her ______ in the exam surprised everyone.", goi-y: "SUCCEED", dap-an: "success")
#viet-lai(so: 13, hoi: "They built this house in 1990.", mo-dau: "This house", dap-an: ("was built in 1990.",))
#tu-luan(so: 14, hoi: "Write a paragraph (about 120 words) about the benefits of green living.", dong: 5, giai: "Học sinh nêu 2–3 lợi ích, có ví dụ.")

#viet-lai(so: 15, hoi: "I started learning English five years ago.", tu-khoa: "FOR",
  mo-dau: "I have", ket-thuc: "five years.", dap-an: "been learning English for")

#phan(yeu-cau: "Mark the intonation. Put ↗ (rising) or ↘ (falling) in each box.")
#cau-nd(so: 16, hoi: "Are you from Australia? ↗", giai: "Câu hỏi Yes/No: lên giọng.")
#cau-nd(so: 17, hoi: "We can see Mars ↗, Venus ↗, Jupiter ↗ and Saturn ↘.")
#cau-nd(so: 18, hoi: "A: Would you like tea ↗ or coffee ↘?\nB: Coffee, please. ↘", giai: "Câu hỏi lựa chọn: lên ↗ rồi xuống ↘.")

#het()
#bang-dap-an()

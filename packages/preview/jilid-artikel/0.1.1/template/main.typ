#import "@preview/jilid-artikel:0.1.1": jnteti

#show: jnteti.with(
  title: [Judul Artikel yang Ringkas, Spesifik, dan Informatif],
  short-title: [Judul Artikel yang Informatif],
  authors: (
    (
      name: "Nama Penulis Pertama",
      affiliation: [
        Departemen Pertama, Fakultas Pertama, Universitas Pertama, Kota
        Pertama, Kode Pos Pertama, Indonesia
      ],
      email: "penulis@example.com",
    ),
    (
      name: "Nama Penulis Kedua",
      affiliation: [
        Departemen Kedua, Fakultas Kedua, Universitas Kedua, Kota
        Kedua, Kode Pos Kedua, Indonesia
      ],
    ),
  ),
  abstract: [
    Abstrak diawali dengan latar belakang yang menjelaskan konteks
    penelitian dan alasan topik tersebut penting. Setelah itu, nyatakan
    masalah yang hendak dijawab dan sebutkan dampaknya pada bidang yang
    dikaji. Rumuskan tujuan penelitian agar pembaca memahami sasaran
    kajian. Ringkas metode yang digunakan, termasuk sumber data dan
    cara analisis yang berkaitan langsung dengan tujuan. Sajikan hasil
    utama dengan menyebutkan temuan yang paling relevan untuk menjawab
    masalah. Akhiri dengan simpulan yang menjelaskan jawaban atas
    masalah dan arti temuan bagi bidang tersebut. Tulis seluruh uraian
    dalam satu paragraf yang dapat dipahami secara mandiri. Abstrak
    tidak memuat sitasi atau persamaan.
  ],
  keywords: (
    "Topik utama",
    "Objek kajian",
    "Metode penelitian",
    "Variabel utama",
    "Bidang penerapan",
  ),
  issue: (volume: 1, number: 1, date: "Januari 2026", first-page: 1),
  dates: (
    received: "1 Januari 2026",
    revised: "1 Februari 2026",
    accepted: "1 Maret 2026",
  ),
  conflicts: [
    Para penulis menyatakan tidak ada konflik kepentingan.
  ],
  contributions: [
    Penulis pertama merumuskan konsep, menyusun metode, dan menulis
    draf, sedangkan penulis kedua menganalisis data dan menelaah
    naskah.
  ],
  acknowledgments: [
    Penulis mengucapkan terima kasih kepada pihak yang mendanai
    penelitian atau membantu pelaksanaannya.
  ],
  bibliography: bibliography("refs.bib"),
  // appendix: [ ... ],
  // lang: "en",
)

= Pendahuluan

Pendahuluan membuka pembahasan dengan menggambarkan kondisi yang
melatarbelakangi penelitian. Jelaskan konteks penerapan dan sebutkan
pihak, proses, atau sistem yang terdampak. Uraikan masalah yang muncul
dalam kondisi tersebut beserta akibatnya. Batasi pembahasan pada
masalah yang akan dikaji agar pembaca memahami mengapa masalah itu
perlu diteliti.

Ringkas temuan penelitian terdahulu yang berkaitan langsung dengan
masalah tersebut. Jelaskan aspek yang masih belum terjawab, misalnya
kondisi penerapan yang belum dikaji. Nyatakan tujuan artikel sebagai
jawaban atas celah tersebut. Dasar bagi tujuan ini dapat ditunjukkan
melalui kajian terdahulu yang paling relevan @contoh-artikel.

= Metodologi

Bagian metode menjelaskan prosedur penelitian dari tahap persiapan
hingga pengolahan hasil. Sebutkan bahan, perangkat, dan pengaturan yang
memengaruhi pelaksanaan. Uraikan langkah sesuai urutan pengerjaan,
termasuk cara menetapkan kondisi uji dan mencatat hasilnya. Sertakan
rincian yang diperlukan agar peneliti lain dapat mengulang prosedur
dalam kondisi yang sama.

== Pengumpulan Data

Uraikan asal data, kriteria pemilihan sumber, serta kondisi
pengumpulan. Sebutkan perangkat atau instrumen yang digunakan untuk
memperoleh data. Jelaskan cara mencatat dan memeriksa data sebelum
analisis, termasuk kriteria untuk menentukan data yang dapat digunakan.

== Analisis Data

Nilai rata-rata dihitung dengan membagi jumlah seluruh nilai pengamatan
dengan banyaknya pengamatan, sebagaimana ditunjukkan pada persamaan
berikut.

$ macron(x) = 1/n sum_(i=1)^n x_i $

Pada persamaan tersebut, $macron(x)$ menyatakan nilai rata-rata, $n$
menyatakan jumlah pengamatan, dan $x_i$ menyatakan nilai tiap
pengamatan.

= Hasil dan Pembahasan

Paparkan temuan utama sesuai urutan pertanyaan penelitian. Arahkan
pembaca ke @gambar-pola untuk melihat pola data dan ke @tabel-ringkasan
untuk memeriksa rincian yang mendukung temuan tersebut. Setelah
memaparkan temuan, jelaskan arti pola atau perbedaan yang diamati serta
kaitannya dengan masalah yang dikaji.

#figure(
  image("gambar.svg", width: 80%),
  caption: [Pola perubahan nilai pengamatan.],
) <gambar-pola>

#figure(
  table(
    columns: (1fr, 2fr, 2fr),
    table.header([*Kolom 1*], [*Kolom 2*], [*Kolom 3*]),
    lorem(2), lorem(8), lorem(6),
    lorem(3), lorem(5), lorem(9),
    lorem(2), lorem(7), lorem(5),
  ),
  caption: [Ringkasan nilai pengamatan],
) <tabel-ringkasan>

= Kesimpulan

Simpulan menjawab tujuan penelitian dengan menyatakan apa yang
ditunjukkan oleh temuan. Jelaskan arti temuan bagi masalah yang dikaji
tanpa mengulang uraian dalam abstrak. Akhiri dengan usulan penelitian
lanjutan yang sesuai, misalnya pengujian pada kondisi yang belum
tercakup dalam penelitian ini.

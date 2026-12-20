#set page(
  paper: "a4",
  margin: (x: 2.2cm, y: 2.2cm),
  numbering: "1",
)
#set text(lang: "id", size: 10.5pt)
#set par(justify: true, leading: 0.68em)
#set heading(numbering: "1.")

#let accent = rgb("#1F4E79")
#let muted = rgb("#5A6672")
#let soft = rgb("#F2F5F8")
#let warn = rgb("#FDF3E7")
#let warnline = rgb("#B45309")

#show heading.where(level: 1): it => block(above: 1.5em, below: 0.85em)[
  #set text(size: 13.5pt, weight: "bold", fill: accent)
  #it
]
#show heading.where(level: 2): it => block(above: 1.05em, below: 0.45em)[
  #set text(size: 11pt, weight: "bold", fill: accent)
  #it
]
#show heading.where(level: 3): it => block(above: 0.9em, below: 0.35em)[
  #set text(size: 10.5pt, weight: "bold")
  #it
]

#let box(body) = block(
  width: 100%,
  fill: soft,
  inset: (x: 12pt, y: 9pt),
  radius: 3pt,
  stroke: (left: 3pt + accent),
  body,
)

#let alert(body) = block(
  width: 100%,
  fill: warn,
  inset: (x: 12pt, y: 9pt),
  radius: 3pt,
  stroke: (left: 3pt + warnline),
  body,
)

#let script(body) = block(
  width: 100%,
  fill: soft,
  inset: (x: 10pt, y: 8pt),
  radius: 3pt,
  stroke: (left: 2.5pt + luma(150)),
  body,
)

// ------------------------------------------------------------------ JUDUL
#align(center)[
  #text(
    size: 9.5pt,
    fill: muted,
  )[PROYEK AKHIR — PENGOLAHAN CITRA DAN VISI KOMPUTER]
  #v(0.35em)
  #text(size: 19pt, weight: "bold")[Materi Presentasi Progres]
  #v(0.2em)
  #text(size: 11.5pt)[Verifikasi Dataset dan Praproses Citra SIPaKMeD]
  #v(0.6em)
  #text(size: 9.5pt, fill: muted)[Semester 5 · 25 November 2026]
]

#v(0.4em)
#line(length: 100%, stroke: 0.6pt + luma(180))
#v(0.6em)

#box[
  *Isi dokumen ini tiga bagian:* (1) ringkasan status pekerjaan, (2) konsep dasar
  verifikasi dataset dan praproses beserta alasan pemilihannya dan bukti apakah
  ia cocok dengan dataset ini, (3) rancangan slide beserta kalimat yang perlu
  diucapkan per slide.

  *Satu hal yang perlu dibaca lebih dulu:* pada bagian 4.4 ada temuan bahwa
  median filter — yang semula dipilih sebagai varian utama — ternyata tidak
  didukung data. Ini bukan kesalahan yang perlu disembunyikan, tetapi justru
  bahan presentasi yang kuat karena menunjukkan kalian mengukur, bukan mengira.
]

= Ringkasan Status

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, 1fr, auto),
  inset: (x: 7pt, y: 5.5pt),
  align: (left, left, left),
  stroke: none,
  table.header([*Tahap*], [*Isi pekerjaan*], [*Status*]),
  [M12],
  [Verifikasi dataset: jumlah, integritas, keseimbangan, risiko leakage],
  [*selesai*],

  [M13],
  [Praproses: grayscale, resize, CLAHE, median filter — 4 varian terukur],
  [*selesai*],

  [M14], [Ekstraksi fitur tekstur: GLCM dan LBP], [*selesai*],
  [M15],
  [Klasifikasi SVM, pembanding kNN, dua skenario perbandingan],
  [*selesai*],

  [M16],
  [Evaluasi (sensitivity, specificity, F1, confusion matrix) + demo citra baru],
  [*selesai*],
)

= Dataset

== Angka kunci

#grid(
  columns: (1.5fr, 1fr),
  column-gutter: 16pt,
  align: top,
  table(
    fill: (x, y) => if y == 0 { accent },
    columns: (1fr, auto),
    inset: (x: 7pt, y: 5pt),
    align: (left, right),
    stroke: none,
    table.header([*Aspek*], [*Nilai*]),
    [Jumlah citra sel tunggal], [4.049],
    [Jumlah kelas], [5],
    [Format], [BMP],
    [Ukuran total], [562,2 MB],
    [Rentang resolusi], [62×48 – 531×553 px],
    [Resolusi median], [188×166 px],
    [Rasio kelas terbesar ÷ terkecil], [1,056 : 1],
    [Status keseimbangan], [seimbang],
    [File tidak terbaca], [0],
  ),
  table(
    fill: (x, y) => if y == 0 { accent },
    columns: (1fr, auto),
    inset: (x: 7pt, y: 5pt),
    align: (left, right),
    stroke: none,
    table.header([*Kelas*], [*Jumlah*]),
    [Superficial-Intermediate], [831],
    [Koilocytotic], [825],
    [Dyskeratotic], [813],
    [Metaplastic], [793],
    [Parabasal], [787],
  ),
)

== Dua hal yang perlu dijelaskan kalau ditanya

*Kenapa 4.049, bukan 5.015?* SIPaKMeD aslinya berisi dua populasi citra yang
berbeda. Selain 4.049 sel tunggal, ada 966 citra klaster berukuran penuh
(2048×1536, total 9,1 GB) yang merupakan foto satu sediaan berisi banyak sel.
Proyek ini mengklasifikasi *morfologi sel tunggal*, sehingga hanya folder
`CROPPED/` yang dipakai. Angka 5.015 muncul kalau kedua populasi dijumlah tanpa
dipisah — itu kesalahan hitung, bukan tambahan data.

*Kenapa sumbernya mirror, bukan situs resmi?* Situs University of Ioannina
masih menyediakan berkasnya, tetapi kecepatan unduhnya terukur sekitar 36 KB/s,
tidak realistis untuk 562 MB. Penggantinya mirror HuggingFace. Untuk
membuktikan isinya sama, 10 file (2 per kelas) dibandingkan SHA-256-nya dengan
rilis resmi: *10 dari 10 identik*. Sitasi di laporan tetap mengacu ke Plissiti
et al. (2018).

= Verifikasi Dataset: Konsep dan Alasan

Verifikasi bukan sekadar menghitung jumlah file. Ada tujuh pemeriksaan, dan
tiap pemeriksaan menjawab satu pertanyaan yang berbeda tentang kelayakan data.

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (1fr, 1fr, auto),
  inset: (x: 7pt, y: 5pt),
  align: (left, left, left),
  stroke: none,
  table.header([*Pemeriksaan*], [*Cara*], [*Hasil*]),
  [Kelengkapan jumlah],
  [hitung berkas `CROPPED/` per kelas],
  [4.049, cocok 5/5],

  [Integritas berkas], [`verify()` tiap berkas], [0 rusak],
  [Keaslian sumber], [SHA-256 10 berkas vs rilis resmi], [10/10 identik],
  [Duplikat], [SHA-256 seluruh 4.049 berkas], [0 duplikat],
  [Keseimbangan kelas], [rasio kelas terbesar ÷ terkecil], [1,056 : 1],
  [Resolusi], [baca header tiap berkas], [62×48 – 531×553],
  [Identitas klaster], [pola nama berkas], [966 klaster, 0 yatim],
)

== Kelengkapan Jumlah

=== Kenapa diperiksa

Kalau satu kelas gagal terunduh sebagian, jumlah total tetap terlihat wajar
(sekitar empat ribu) tetapi satu kelas jadi timpang. Tanpa pembanding, kesalahan
ini tidak akan terlihat sampai tahap pelatihan — dan pada saat itu sudah sulit
dilacak apakah masalahnya di data atau di model.

=== Cara dan hasil

Jumlah berkas per kelas dibandingkan dengan angka resmi Plissiti et al. (2018).
Hasilnya cocok kelima-limanya: Dyskeratotic 813, Koilocytotic 825, Metaplastic
793, Parabasal 787, Superficial-Intermediate 831.

Angka ini juga yang menjelaskan kekeliruan 5.015 pada versi awal: `rglob('*.bmp')`
menghitung dua populasi sekaligus, 4.049 sel tunggal ditambah 966 citra klaster.
Karena yang dihitung harus satu populasi saja, pencarian dibatasi ke `CROPPED/`.

== Integritas Berkas

=== Kenapa diperiksa

Satu berkas rusak bisa menghentikan proses ekstraksi fitur di tengah jalan —
setelah berjalan lama. Kalau itu terjadi pada citra ke-3.000 dari 4.049, seluruh
pekerjaan harus diulang. Lebih baik diperiksa sekali di awal, biayanya sekitar
satu menit.

=== Cara dan hasil

Tiap berkas dibuka dengan `PIL.Image.verify()`, yang memeriksa struktur header
dan kelengkapan data tanpa harus men-dekode seluruh piksel. Hasilnya: *0 berkas
rusak dari 4.049*.

Yang perlu dipahami: `verify()` memastikan berkasnya *tidak rusak*, bukan
memastikan isinya *citra sel yang benar*. Berkas yang sah tetapi isinya salah
tidak akan tertangkap di sini — itu urusan pemeriksaan berikutnya.

== SHA-256: Kenapa Hash Bisa Membuktikan Keaslian

Ini bagian yang paling sering ditanya, karena proyek ini mengambil data dari
mirror, bukan situs resmi.

=== Apa itu SHA-256

SHA-256 adalah fungsi hash kriptografis. Masukannya berkas apa pun, keluarannya
selalu 256 bit yang ditulis sebagai 64 karakter heksadesimal. Tiga sifatnya yang
penting:

+ *Satu arah.* Dari hash tidak bisa direkonstruksi isi berkasnya.
+ *Efek avalanche.* Perubahan satu bit pada masukan mengubah keluarannya secara
  total. Diuji langsung pada `001_01.bmp`: berkas asli menghasilkan
  `5843e96a9d12d0f3…`, setelah *satu byte* diubah nilainya hasilnya menjadi
  `6fe552cfc772d6d6…`. Tidak ada kemiripan sama sekali.
+ *Tahan tabrakan.* Sulit menemukan dua berkas berbeda yang hash-nya sama.
  Peluangnya sekitar $1\/2^256$.

=== Kenapa itu membuktikan keaslian

Karena sifat kedua, dua berkas dengan hash identik hampir pasti berisi byte yang
identik. Jadi kalau hash berkas dari mirror sama dengan hash berkas dari rilis
resmi, isinya memang sama — bukan "mirip", bukan "hasil konversi ulang".

Ini penting khusus untuk format BMP. BMP *tidak dikompresi*, sehingga siapa pun
yang membuka lalu menyimpan ulang berkasnya akan mengubah byte-nya, dan hash-nya
langsung berbeda. Hash yang identik berarti berkas itu tidak pernah disentuh
proses apa pun sejak dirilis.

=== Hasil dan batasannya

Sepuluh berkas (dua per kelas) dibandingkan: *10 dari 10 identik*.

#alert[
  *Batasan yang harus disebut kalau ditanya:* sepuluh berkas membuktikan mirror
  ini *bukan dataset lain* dan bukan hasil konversi ulang — itu kesimpulan yang
  sah. Tetapi sepuluh berkas tidak menguji keempat ribu berkas satu per satu.
  Yang menutup celah itu adalah pemeriksaan lain: jumlah per kelas cocok
  seluruhnya, nol berkas rusak, dan nol duplikat.
]

== Duplikat

=== Kenapa diperiksa

Citra yang sama muncul dua kali dengan label berbeda adalah *label noise*:
model menerima dua jawaban yang bertentangan untuk masukan yang identik. Kalau
duplikatnya justru berada di data latih dan data uji sekaligus, akurasi menjadi
tidak sah — persis masalah yang sama dengan kebocoran per klaster.

=== Cara dan hasil

Seluruh 4.049 berkas di-hash, lalu hash-nya dihitung yang unik. Hasilnya:
*4.049 hash unik, 0 duplikat*. Tidak ada satu pun berkas yang isinya kembar.

Pemeriksaan ini murah — hanya sekali baca seluruh data — tetapi menutup satu
jenis kesalahan yang tidak akan terlihat dari statistik mana pun.

== Keseimbangan Kelas

=== Kenapa diperiksa

Kalau komposisi kelas timpang, akurasi menjadi metrik yang menyesatkan. Pada
kasus ekstrem 90 banding 10, model yang selalu menebak kelas mayoritas sudah
mencapai akurasi 90% tanpa belajar apa pun. Jadi keseimbangan menentukan *apakah
akurasi masih layak dipakai sebagai ukuran*.

=== Cara dan hasil

Rasio kelas terbesar (831) dibagi terkecil (787) adalah *1,056 : 1*. Selisih
mutlaknya hanya 44 citra. Ini masuk kategori seimbang, sehingga:

+ Penanganan imbalance seperti SMOTE atau *class weight* tidak diperlukan.
+ Akurasi bisa dipakai sebagai salah satu metrik utama, tanpa harus langsung
  beralih ke *balanced accuracy*.
+ Pembagian 5 fold bisa dibuat hampir sama besar tanpa mengorbankan proporsi
  kelas.

== Resolusi

=== Kenapa diperiksa

Resolusi menentukan keputusan praproses, jadi harus diketahui sebelum praproses
dirancang — bukan sesudahnya.

=== Cara dan hasil

Rentangnya 62×48 sampai 531×553 piksel, median 188×166. Dari sini muncul dua
konsekuensi yang keduanya masuk laporan:

+ *Resize wajib.* Rentang sebesar itu membuat jumlah piksel per citra berbeda
  hingga puluhan kali, sehingga fitur tekstur tidak sebanding antar citra.
+ *Ukuran 224 ternyata lebih besar daripada data.* Karena median hanya 188×166,
  sekitar 61% citra justru diperbesar. Ini keterbatasan yang sudah dibahas di
  bagian praproses.

Perhatikan bahwa statistik ini harus dihitung *terpisah* untuk sel tunggal dan
citra klaster. Versi awal mencampur keduanya sehingga muncul rentang janggal
"80×70 sampai 2048×1536" — padahal 2048×1536 hanya milik citra klaster yang
tidak dipakai.

== Identitas Klaster

=== Kenapa diperiksa

Karena inilah yang menentukan keabsahan pembagian data. Kalau sel dari satu
sediaan mikroskop bisa masuk data latih dan data uji sekaligus, akurasi akan
terlihat lebih tinggi daripada kenyataan. Pemeriksaan ini memastikan ID klaster
tersedia dan bisa dipakai sebagai kunci grup.

=== Cara dan hasil

Nama berkas berpola `NNN_MM.bmp`, dengan `NNN` nomor klaster. Ditemukan bahwa
penomoran *dimulai ulang di setiap kelas*, sehingga klaster `012` di Dyskeratotic
dan klaster `012` di Parabasal adalah dua sediaan berbeda. Kalau nomor klaster
dipakai sendirian sebagai kunci, hanya terbentuk 271 grup padahal klaster
sebenarnya 966.

Karena itu kunci grup dibuat `kelas/nomor_klaster`. Hasil akhirnya: 966 klaster,
tidak ada sel yang kehilangan klaster asalnya. Rincian pembagian 5 fold ada di
bagian tersendiri setelah ini.

== Yang Tidak Bisa Diverifikasi

Bagian ini sengaja ditulis supaya batasnya jelas.

+ *Kebenaran label.* Label kelima kelas ditetapkan ahli sitologi pada publikasi
  aslinya. Proyek ini memakainya apa adanya dan tidak punya dasar untuk menilai
  ulang. Kalau ada label yang keliru, kesalahan itu tidak akan terdeteksi di sini.
+ *Identitas pasien.* Dataset tidak menyediakannya. Akibatnya independensi
  antar-pasien tidak bisa dipastikan; yang bisa ditekan hanya kebocoran
  antar-sediaan lewat ID klaster.
+ *Kepatuhan lisensi di luar sitasi.* Dataset dinyatakan untuk penelitian dan
  wajib menyitasi Plissiti et al. (2018). Karena itu dataset tidak dimasukkan ke
  repository.

= Konsep Dasar Praproses dan Alasan Pemilihannya

Empat tahap dipakai: grayscale, resize, CLAHE, dan median filter. Untuk tiap
tahap dijelaskan tiga hal: *cara kerjanya*, *kenapa dipilih*, dan *apakah ia
cocok dengan dataset ini* — yang terakhir dijawab dengan angka hasil pengukuran
pada 4.049 citra, bukan dengan asumsi.

== Grayscale

=== Cara kerja

Tiap piksel RGB diubah menjadi satu nilai intensitas dengan pembobotan
persepsi mata: $0,299 R + 0,587 G + 0,114 B$. Kanal hijau paling berpengaruh
karena mata manusia paling sensitif pada panjang gelombang itu.

=== Kenapa dipilih

+ *GLCM dan LBP didefinisikan pada satu kanal.* LBP membandingkan intensitas
  piksel dengan delapan tetangganya; GLCM menghitung pasangan nilai
  kuantisasi. Keduanya tidak punya definisi baku untuk tiga kanal. Kalau
  dipaksakan, fitur menjadi tiga kali lipat dan maknanya kabur.
+ *Biaya komputasi turun tiga kali lipat.* Praproses 4.049 citra dikali empat
  varian menjadi jauh lebih ringan.
+ *Warna bukan ciri yang stabil di dataset ini.* Kecerahan rata-rata antar
  citra terukur berkisar 48 sampai 232 level abu-abu — rentang 185 level. Itu
  tanda kondisi pewarnaan dan pencahayaan mikroskop tidak seragam antar
  sediaan. Memakai warna mentah berisiko membuat model belajar *kondisi
  pewarnaan*, bukan morfologi sel.

=== Cocok dengan data?

Ya. Alasan ketiga justru menguntungkan: dengan membuang warna, satu sumber
variasi yang tidak relevan ikut terbuang.

== Resize ke 224 × 224

=== Cara kerja

Citra diskalakan ke 224 × 224 piksel. Interpolasi dipilih otomatis: `INTER_AREA`
saat memperkecil (merata-ratakan area, tidak menimbulkan aliasing) dan
`INTER_CUBIC` saat memperbesar (kubik, lebih halus daripada linear).

=== Kenapa dipilih

+ *Fitur tekstur berbasis histogram butuh skala yang sama.* Jumlah piksel yang
  masuk ke histogram LBP atau matriks GLCM harus sebanding antar citra, kalau
  tidak fiturnya tidak bisa dibandingkan secara adil.
+ *Ukuran 224 mengikuti literatur acuan* (A3 memakai 227×227), sehingga hasil
  bisa dibandingkan dengan penelitian sebelumnya.
+ *224 adalah kelipatan 32.* Tidak berpengaruh untuk GLCM/LBP, tetapi menyiapkan
  jalan kalau nanti dibutuhkan arsitektur CNN sebagai pembanding.

=== Cocok dengan data?

Sebagian, dan ini harus diakui. Ukuran asli citra sangat beragam: 62×48 sampai
531×553 piksel, median 188×166. Konsekuensinya:

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (1fr, auto),
  inset: (x: 7pt, y: 4.5pt),
  align: (left, right),
  stroke: none,
  table.header([*Kondisi*], [*Proporsi*]),
  [Tinggi dan lebar ≤ 224 px → diperbesar `INTER_CUBIC`], [61,1%],
  [Ada sisi > 224 px → diperkecil `INTER_AREA`], [38,9%],
  [Orientasi landscape (lebar > tinggi)], [69,0%],
  [Orientasi portrait (tinggi > lebar)], [30,2%],
  [Rasio aspek, dari 0,28 sampai 1,00], [—],
)

#v(0.3em)

Artinya untuk *61,1% data* (2.472 dari 4.049 citra), fitur tekstur dihitung pada piksel hasil
interpolasi, bukan piksel asli. Ini keterbatasan yang harus ditulis di laporan.

Untuk orientasi: citra dipaksa persegi sehingga bentuk sel terdistorsi. Ini
*dapat diterima* karena GLCM dan LBP mengukur tekstur, bukan bentuk. Tetapi
kalau nanti ditambahkan fitur bentuk (Hu moments, rasio nukleus/sitoplasma),
distorsi itu merusak. Karena itu fungsi praproses sudah menyediakan opsi
`jaga_aspek=True` yang memberi padding alih-alih memaksa persegi.

== CLAHE

=== Cara kerja

CLAHE (*Contrast Limited Adaptive Histogram Equalization*) menyamakan histogram
secara *lokal*, bukan global. Citra dibagi menjadi kisi tile — di sini 8 × 8 =
64 tile, masing-masing berukuran 28 × 28 piksel pada citra 224 × 224. Tiap tile
disamakan histogramnya sendiri. Bagian "contrast limited": puncak histogram
dipotong pada `clip_limit` × rata-rata (di sini 2,0) dan kelebihannya disebar
merata ke bin lain.

Pemotongan itulah yang membedakan CLAHE dari `equalizeHist` biasa. Tanpa
pemotongan, penyamaan histogram akan menguatkan derau dan membuat bintik kecil
terlihat seperti struktur.

=== Kenapa dipilih

+ *Pencahayaan tidak merata di dalam satu citra.* Diukur dari sebaran
  kecerahan antar tile 32 × 32 dalam satu citra: simpangan bakunya *22 level
  abu-abu*. Pencahayaan yang rata seharusnya mendekati 0. Angka ini
  menjelaskan kenapa penyamaan *global* tidak cocok: satu kurva global akan
  membuat bagian terang jenuh dan bagian gelap tetap gelap.
+ *Kontras awal rendah.* Simpangan baku intensitas dalam citra hanya 28,1 level
  (median). Inti sel gelap, sitoplasma terang, selisihnya kecil pada sebagian
  citra.
+ *Mengurangi risiko model belajar kecerahan, bukan morfologi.* Rata-rata
  kecerahan per kelas berbeda cukup jauh sebelum praproses:

#v(0.2em)

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (1fr, auto, auto, auto),
  inset: (x: 7pt, y: 4.5pt),
  align: (left, right, right, right),
  stroke: none,
  table.header([*Kelas*], [*Mentah (V0)*], [*CLAHE (V1)*], [*Selisih*]),
  [Dyskeratotic], [106], [116], [+10],
  [Metaplastic], [121], [129], [+8],
  [Koilocytotic], [141], [144], [+3],
  [Parabasal], [144], [151], [+7],
  [Superficial-Intermediate], [165], [165], [0],
  [*Rentang antar kelas*], [*59*], [*49*], [*−10*],
)

#v(0.2em)

Selisih kecerahan antar kelas menyempit dari 59 menjadi 49 level. Tidak hilang,
tetapi berkurang. Ini penting karena kalau kecerahan tetap berbeda jauh antar
kelas, pengklasifikasi bisa mencapai akurasi tinggi hanya dengan menebak dari
terang-gelap citra, tanpa melihat tekstur sama sekali.

=== Cocok dengan data?

Ya, dan ini tahap yang paling jelas manfaatnya. Pengaruh terukurnya: ketajaman
(variansi Laplacian) naik dari *9,67 menjadi 58,60* — sekitar enam kali.

Satu pemeriksaan tambahan yang menunjukkan `clip_limit = 2,0` tidak berlebihan:
persentil 1 dan 99 intensitas setelah CLAHE adalah *65,5 dan 212,4*. Kalau
keduanya mendekati 0 dan 255, berarti banyak piksel jenuh — tanda batas potong
terlalu tinggi. Di sini masih ada ruang di kedua ujung, jadi tidak terjadi
penjenuhan.

== Median Filter

Bagian ini perlu dibaca hati-hati, karena hasil pengukurannya tidak sesuai
dugaan awal.

=== Cara kerja

Tiap piksel diganti nilai *median* dari tetangganya dalam jendela 3 × 3 (sembilan
piksel). Median adalah statistik urutan: nilai-nilai diurutkan lalu diambil yang
di tengah.

Sifat pentingnya: satu piksel ekstrem tidak menggeser median. Inilah sebabnya
median filter dipakai untuk membuang *salt-and-pepper noise* (bintik hitam-putih
acak) dan lebih baik daripada Gaussian blur dalam mempertahankan tepi, karena
Gaussian merata-ratakan sehingga tepi ikut kabur.

=== Kenapa semula dipilih

Alasan yang lazim: citra mikroskop sering mengandung debris dan bintik derau
sensor, dan tepi nukleus adalah ciri pembeda utama antar kelas sehingga tidak
boleh dikaburkan. Median filter secara teori memenuhi keduanya.

=== Kenapa alasan itu tidak berlaku di dataset ini

Diukur pada citra SIPaKMeD, ternyata *tidak ada derau yang perlu dibuang*:

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (1fr, auto),
  inset: (x: 7pt, y: 4.5pt),
  align: (left, right),
  stroke: none,
  table.header([*Ukuran*], [*Hasil*]),
  [Selisih rata-rata piksel terhadap median 3 × 3], [0,67 level],
  [Selisih maksimum yang pernah muncul], [7 level],
  [Piksel menyimpang > 10 level dari median 3 × 3], [0,00%],
  [Piksel menyimpang > 30 level], [0,00%],
)

#v(0.3em)

Sebagai pembanding, citra yang sama diberi derau garam 1% secara buatan, dan
langsung terdeteksi 0,90% piksel menyimpang. Artinya pengukuran ini memang bisa
menangkap derau kalau ada — dan pada data asli hasilnya nol. Citra SIPaKMeD
sudah sangat halus.

Kalau tidak ada derau, median filter hanya berfungsi sebagai pelicin. Terbukti
dari angka: ketajaman turun *58,60 menjadi 25,30* (turun 57%), sedangkan entropi
praktis tidak berubah (6,91 menjadi 6,89). Yang hilang adalah detail halus,
bukan informasi intensitas.

=== Uji pendahuluan: apakah median membantu?

Karena alasan teoretisnya gugur, diuji langsung: 60 citra per kelas (300 citra),
fitur LBP dan GLCM dihitung dengan dan tanpa median filter, lalu diukur
keterpisahan kelasnya dengan pengklasifikasi *nearest centroid* dan pembagian
acak 5-fold.

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, auto, auto, auto),
  inset: (x: 7pt, y: 4.5pt),
  align: (left, right, right, right),
  stroke: none,
  table.header([*Fitur*], [*CLAHE saja*], [*+ median*], [*Selisih*]),
  [LBP], [49,7%], [48,0%], [−1,7 poin],
  [GLCM], [42,7%], [37,7%], [−5,0 poin],
)

#v(0.3em)

Keduanya *turun*, bukan naik. Median filter membuang detail halus yang justru
menjadi bahan LBP (pola lokal biner dibentuk dari perbandingan intensitas
tetangga) dan mengubah statistik pasangan nilai yang dibaca GLCM.

#alert[
  *Kesimpulan yang jujur:* varian V2 (CLAHE + median) tidak lebih baik daripada
  V1 (CLAHE saja) pada dataset ini, dan alasan "menghilangkan derau" tidak bisa
  dipakai karena deraunya tidak ada.

  *Yang perlu dilakukan:* V1 dijadikan acuan, dan median filter dipindahkan
  statusnya dari "varian utama" menjadi *ablasi yang diuji ulang di M14* dengan
  pengklasifikasi sebenarnya (SVM), bukan nearest centroid. Kalau hasilnya tetap
  tidak membantu, median dikeluarkan dari pipeline.

  *Kenapa ini bukan masalah:* ini justru bukti bahwa pemilihan praproses
  dilakukan dengan pengukuran. Menemukan bahwa satu tahap tidak berguna adalah
  hasil, bukan kegagalan.
]

#alert[
  *Catatan kejujuran ilmiah:* uji di atas memakai pembagian acak, bukan per
  klaster, dan pengklasifikasi sederhana. Angkanya *indikatif*, bukan hasil
  final. Yang bisa disimpulkan dengan aman hanya arahnya: median tidak
  memperbaiki, dan paling mungkin merugikan.
]

== Ringkasan: Tahap Mana yang Dipertahankan

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, 1fr, auto),
  inset: (x: 7pt, y: 5pt),
  align: (left, left, left),
  stroke: none,
  table.header([*Tahap*], [*Alasan*], [*Status*]),
  [Grayscale],
  [GLCM/LBP butuh satu kanal; warna tidak stabil antar sediaan],
  [*dipakai*],

  [Resize 224], [menyamakan skala histogram; mengikuti literatur], [*dipakai*],
  [CLAHE],
  [pencahayaan tidak merata (std antar tile 22 level); ketajaman naik 6×],
  [*dipakai*],

  [Median],
  [tidak ada derau (0,00% piksel menyimpang); uji pilot menurunkan keterpisahan],
  [*diuji ulang*],
)

#v(0.3em)

#box[
  *Varian acuan menjadi V1 (resize + grayscale + CLAHE)*, bukan V2. Median tetap
  dihitung sebagai V2 dan V3 supaya perbandingannya terdokumentasi.
]

= Hasil Pengukuran Praproses

Empat varian disusun bertingkat supaya pengaruh tiap langkah bisa dibuktikan,
bukan diklaim. Aturannya: satu varian hanya berbeda *satu langkah* dari varian
sebelumnya.

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, 1fr, auto, auto),
  inset: (x: 7pt, y: 5pt),
  align: (left, left, right, right),
  stroke: none,
  table.header([*Varian*], [*Langkah*], [*Ketajaman*], [*Entropi*]),
  [V0], [resize + grayscale (dasar)], [9,67], [6,46],
  [V1], [V0 + CLAHE], [58,60], [6,91],
  [V2], [V1 + median filter], [25,30], [6,89],
  [V3], [V0 + median + CLAHE (uji urutan)], [32,36], [6,90],
)

#v(0.5em)

*Pengaruh tiap langkah:*

+ *CLAHE menaikkan ketajaman sekitar enam kali* (9,67 → 58,60).
+ *Median filter menurunkan ketajaman 57%* (58,60 → 25,30) tanpa mengubah entropi
  (6,91 → 6,89). Yang dibuang detail halus, bukan informasi intensitas.
+ *Urutan langkah berpengaruh* (V2 = 25,30 vs V3 = 32,36). Median sesudah CLAHE
  memberi hasil lebih halus daripada sebelum CLAHE, karena CLAHE memperkuat
  kontras lebih dulu.

#box[
  *Kaitannya ke slide M11:* syarat "minimal satu tahap PCVK dengan pengaruh
  yang dijelaskan" terpenuhi secara kuantitatif. Tahap yang dipakai sebagai
  bukti utama adalah CLAHE, karena pengaruhnya paling besar dan paling jelas.
]

= Pembagian Data

Ini bagian yang paling mungkin ditanya, karena menyangkut keabsahan angka
akurasi nanti.

== Temuan: nomor klaster berulang di setiap kelas

Nama file berpola `NNN_MM.bmp`, dengan `NNN` nomor klaster asal dan `MM` nomor
sel di dalamnya. Masalahnya, penomoran klaster *dimulai ulang dari 001 di setiap
kelas*. Klaster `012` di Dyskeratotic dan klaster `012` di Parabasal adalah dua
sediaan yang sama sekali berbeda.

Kalau nomor klaster dipakai sendirian sebagai kunci grup, hasilnya hanya *271
grup*, padahal klaster sebenarnya *966*. Sel dari kelas berbeda akan ikut
tergabung dalam satu grup. Karena itu kunci grup dibuat `kelas/nomor_klaster`.

== Kenapa harus per klaster

Sel-sel yang berasal dari satu sediaan mikroskop yang sama sangat mirip secara
visual. Kalau sediaan yang sama muncul di data latih *dan* data uji, model
seolah-olah sudah pernah melihat jawabannya, dan akurasi terlihat lebih tinggi
daripada kenyataan. Pembagian karena itu dilakukan per klaster, bukan per citra.

== Hasil pembagian 5 fold

#block(breakable: false, table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, auto, auto, auto),
  inset: (x: 8pt, y: 5pt),
  align: center,
  stroke: none,
  table.header(
    [*Fold*], [*Jumlah citra*], [*Jumlah klaster*], [*Selisih proporsi kelas*]
  ),
  [0], [812], [190], [0,06 poin],
  [1], [811], [194], [0,06 poin],
  [2], [810], [194], [0,05 poin],
  [3], [808], [193], [0,05 poin],
  [4], [808], [195], [0,05 poin],
))

#v(0.4em)

Pembagian memakai algoritma *greedy* yang deterministik, bukan
`StratifiedGroupKFold` bawaan pustaka. Alasannya: hasil `StratifiedGroupKFold`
berubah tergantung versi pustaka — pada data yang sama, satu versi menghasilkan
fold 809–810 citra, versi lain 760–858 citra. Untuk proyek yang angkanya harus
bisa direproduksi orang lain, perilaku seperti itu tidak bisa dipakai.

= Rencana Tahap Berikutnya

#box[
  *Status: seluruh tahap di bawah ini sudah dieksekusi.* Hasil lengkapnya
  ada di bagian "Hasil M15–M16": segmentasi (K1) terbukti menurunkan
  akurasi, median filter tidak memberi manfaat terukur, dan SVM RBF
  C=100 dipilih sebagai model final (akurasi out-of-fold 78,86%).
]

+ *M14 — Ekstraksi fitur.* Dua pendekatan tekstur yang berbeda secara prinsip:
  GLCM (statistik hubungan antar piksel berdekatan) dan LBP (pola lokal biner).
+ *M15 — Klasifikasi dan perbandingan.* Skenario 1: GLCM → SVM. Skenario 2:
  LBP → SVM. Ditambah kNN sebagai pembanding.
+ *M16 — Evaluasi dan demo.* sensitivity, specificity, F1, dan confusion matrix,
  ditutup program yang menerima citra baru tanpa mengubah kode.

#box[
  *Alasan memilih SVM:* jumlah data sedang (4.049 citra) dengan dimensi fitur
  yang relatif tinggi. Pada kondisi seperti ini SVM umumnya lebih stabil
  daripada pengklasifikasi yang butuh banyak data. kNN dipakai sebagai pembanding
  supaya pilihan itu bisa dipertanggungjawabkan, bukan diasumsikan.
]

= Hasil M15–M16: Klasifikasi, Evaluasi, dan Demo

#box[
  *Design eksperimen:* semua perbandingan memakai GroupKFold 5 fold per
  klaster yang identik, sehingga prediksi tiap citra berpasangan dan uji
  McNemar sah. Model final: SVM RBF, C=100, gamma=scale — hasil grid search
  9 kandidat (45 fit).
]

== Perbandingan K0 vs K1: segmentasi menurunkan performa

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, auto, auto, auto),
  inset: (x: 7pt, y: 5.5pt),
  align: (left, right, right, right),
  stroke: none,
  table.header([*Model*], [*K0 tanpa mask*], [*K1 dengan mask*], [*McNemar p*]),
  [SVM RBF], [78,04% / F1 0,780], [74,04% / F1 0,737], [$1.7 times 10^(-8)$],
  [kNN k=5], [74,14% / F1 0,739], [67,62% / F1 0,670], [$2.9 times 10^(-16)$],
)

K1 konsisten lebih rendah di kedua model dan selisihnya signifikan. Yang
paling terkorban Metaplastic (sensitivitas SVM 67% menjadi 53%) dan
Koilocytotic — kelas yang paling bergantung pada tekstur halus di area
nukleus-sitoplasma. Mask mem-nol-kan latar sehingga banyak baris-kolom GLCM
kosong, dan krop bbox memindahkan skala fitur. Kesimpulan: untuk fitur
tekstur, segmentasi membuang informasi, bukan derau. K0 dipilih sebagai
pipeline final; K1 dilaporkan sebagai temuan negatif yang terukur.

== Uji ulang median filter (menutup janji slide 6)

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, auto, auto),
  inset: (x: 7pt, y: 5.5pt),
  align: (left, right, right),
  stroke: none,
  table.header([*Varian*], [*Akurasi SVM*], [*McNemar p*]),
  [V1 tanpa median], [78,04%], [---],
  [V2 dengan median], [77,40%], [0,23],
)

Dengan model sungguhan, selisih median filter hanya 0,6 poin dan *tidak
signifikan* (koreksi atas angka "turun 5 poin" yang berbasis uji fitur,
bukan uji model). Median tetap dibuang dengan alasan parsimoni: satu langkah
ekstra tanpa manfaat terukur.

== Tuning SVM dan hasil final

Grid $C in {1, 10, 100} times gamma in {"scale", 10^(-3), 10^(-2)}$:
terbaik *C=100, gamma=scale*, CV 78,86%. Verifikasi out-of-fold memberi
*akurasi 78,86%, macro-F1 0,789* (naik 0,8 poin dari C=10; McNemar
p = 0,053 — kenaikan marginal, dilaporkan apa adanya).

== Evaluasi per kelas (model final, SVM K0)

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, auto, auto, auto),
  inset: (x: 7pt, y: 5.5pt),
  align: (left, right, right, right),
  stroke: none,
  table.header([*Kelas*], [*Precision*], [*Sensitivity*], [*Specificity*]),
  [Dyskeratotic], [0,73], [0,76], [0,93],
  [Koilocytotic], [0,71], [0,71], [0,93],
  [Metaplastic], [0,70], [0,67], [0,93],
  [Parabasal], [0,83], [0,86], [0,96],
  [Superficial-Intermediate], [0,92], [0,90], [0,98],
)

Confusion matrix lengkap ada di `outputs/klasifikasi_k0k1_confusion_*.csv`.

== Program demo (M16)

`scripts/demo.py` menerima citra BMP baru tanpa mengubah kode:

#raw(block: true, lang: "console", "python scripts/demo.py path/citra.bmp")

Model final (4049 citra, praproses V1, 28 fitur) dilatih oleh
`scripts/latih_final.py` dan tersimpan di `outputs/model_final.joblib`.
Demo hanya memuat model dan mendelegasikan praproses + fitur ke modul yang
sama dengan eksperimen — tidak ada salinan logika yang bisa menyimpang.

= Keterbatasan yang Harus Diakui

+ *Tidak ada ID pasien.* Dataset hanya menyediakan ID klaster. Pembagian per
  pasien tidak mungkin dilakukan, sehingga potensi kebocoran antar-sediaan
  ditekan tetapi tidak bisa dihilangkan sepenuhnya.
+ *Ukuran input 224×224 mengikuti literatur, bukan dataset.* Resolusi median
  citra hanya 188×166, sehingga sekitar 61% citra justru *diperbesar*. Fitur
  tekstur untuk sebagian besar data dihitung pada piksel hasil interpolasi.
+ *Median filter belum terbukti membantu* dan perlu diuji ulang dengan SVM.
+ *Ruang lingkup.* Ini klasifikasi morfologi sel, bukan diagnosis kanker.
+ *Dataset hanya untuk penelitian*, wajib menyitasi Plissiti et al. (2018) dan
  tidak boleh didistribusikan ulang.

#pagebreak()

= Rancangan Slide

Sembilan slide, total sekitar 7 menit. Kalau waktu dipotong, lihat catatan di
akhir bagian ini.

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, 1fr, auto),
  inset: (x: 7pt, y: 5pt),
  align: (left, left, right),
  stroke: none,
  table.header([*No*], [*Judul slide*], [*Durasi*]),
  [1], [Judul dan ruang lingkup], [0:30],
  [2], [Dataset SIPaKMeD], [0:45],
  [3], [Verifikasi: bukti data layak], [1:15],
  [4], [Praproses: konsep dan alasan], [1:00],
  [5], [Bukti kuantitatif praproses], [0:45],
  [6], [Temuan median filter], [0:45],
  [7], [Pembagian data per klaster], [0:45],
  [8], [Rencana M14–M16], [0:45],
  [9], [Keterbatasan dan penutup], [0:30],
)

== Slide 1 — Judul dan Ruang Lingkup

*Visual:* judul, nama anggota, satu baris kalimat lingkup.

#script[
  *Diomongkan:* "Kami mengerjakan klasifikasi morfologi sel Pap smear ke dalam
  lima kelas menggunakan fitur tekstur yang dihitung manual, GLCM dan LBP,
  lalu diklasifikasi dengan SVM. Perlu saya tegaskan di awal: ini klasifikasi
  morfologi sel, bukan diagnosis kanker. Model tidak menyimpulkan status
  penyakit pasien."

  *Kenapa dibuka begini:* batasan lingkup yang disampaikan lebih dulu mencegah
  pertanyaan yang menyita waktu di akhir.
]

== Slide 2 — Dataset SIPaKMeD

*Visual:* tabel angka kunci + grafik `distribusi_sipakmed.png` + contoh citra
`sample_citra_sipakmed.png`.

#script[
  *Diomongkan:* "Datasetnya SIPaKMeD dari University of Ioannina, 4.049 citra
  sel tunggal dalam lima kelas, format BMP, total 562 MB. Distribusinya
  seimbang — kelas terbesar 831, terkecil 787, rasio 1,056. Karena seimbang,
  kami tidak perlu penanganan imbalance seperti SMOTE."

  *Kalau ditanya "kenapa 4.049, bukan 5.015?":* "SIPaKMeD berisi dua populasi.
  Selain 4.049 sel tunggal, ada 966 citra klaster berukuran penuh yang
  merupakan foto satu sediaan berisi banyak sel. Proyek kami mengklasifikasi
  sel tunggal, jadi hanya folder CROPPED yang dipakai. 5.015 itu kedua populasi
  dijumlah — kesalahan hitung, bukan data tambahan."
]

== Slide 3 — Verifikasi: Bukti Data Layak

*Visual:* tabel tujuh pemeriksaan dengan kolom Hasil (semua hijau), lalu satu
kotak kecil berisi dua hash yang berbeda.

#script[
  *Diomongkan:* "Sebelum dipakai, data kami verifikasi dengan tujuh pemeriksaan.
  Jumlah per kelas cocok dengan angka resmi. Nol berkas rusak dari 4.049. Nol
  duplikat — jadi tidak ada citra kembar yang bisa menjadi label ganda. Rasio
  kelas 1,056, jadi seimbang dan SMOTE tidak perlu.

  Yang terakhir soal keaslian sumber. Situs resmi University of Ioannina hanya
  memberi kecepatan 36 kilobyte per detik, jadi kami ambil dari mirror
  HuggingFace. Untuk membuktikan isinya sama, 10 berkas kami bandingkan nilai
  SHA-256-nya dengan rilis resmi — sepuluh dari sepuluh identik."

  *Kalau ditanya apa itu SHA-256:* "Sidik jari digital berkas, 64 karakter.
  Sifatnya, satu byte saja berubah maka seluruh hasilnya berubah. Contohnya
  berkas yang sama, aslinya berawalan 5843e96a, setelah satu byte kami ubah jadi
  6fe552cf — tidak ada kemiripan. Karena itu dua berkas dengan hash sama hampir
  pasti isinya identik. Dan karena BMP tidak dikompresi, siapa pun yang menyimpan
  ulang berkasnya akan mengubah byte-nya. Hash yang sama berarti berkas itu tidak
  pernah disentuh."

  *Kalau ditanya kenapa cuma 10 berkas:* "Sepuluh berkas membuktikan mirror ini
  bukan dataset lain dan bukan hasil konversi ulang — itu kesimpulan yang sah.
  Tapi memang tidak menguji keempat ribu berkas satu per satu. Yang menutup celah
  itu pemeriksaan lain: jumlah cocok seluruhnya, nol rusak, nol duplikat."

  *Kalau ditanya soal lisensi:* "Dataset ini hanya untuk penelitian dan wajib
  menyitasi Plissiti et al. 2018. Karena itu dataset tidak kami masukkan ke
  repository."
]

== Slide 4 — Praproses: Konsep dan Alasan

*Visual:* diagram alur empat tahap, dengan satu baris keterangan di bawah tiap
tahap.

#script[
  *Diomongkan:* "Ada empat tahap. Grayscale karena GLCM dan LBP butuh satu
  kanal. Resize ke 224 supaya skala histogram sebanding antar citra. CLAHE
  untuk menaikkan kontras lokal. Median filter untuk meredam derau."

  *Lalu jelaskan CLAHE sedikit lebih dalam, karena ini tahap andalannya:*
  "CLAHE itu penyamaan histogram yang dikerjakan per bagian kecil citra — kami
  pakai 64 tile — bukan satu kurva untuk seluruh citra. Alasannya, pencahayaan
  dalam satu citra tidak merata: simpangan baku kecerahan antar bagian terukur
  22 level abu-abu. Kalau pakai penyamaan global, bagian terang jadi jenuh dan
  bagian gelap tetap gelap."

  *Kalau ditanya bedanya dengan equalizeHist:* "equalizeHist menguatkan derau
  karena tidak ada batas. CLAHE memotong puncak histogram di 2 kali rata-rata
  lalu menyebar kelebihannya, jadi penguatannya terkendali."
]

== Slide 5 — Bukti Kuantitatif Praproses

*Visual:* tabel V0–V3 dengan kolom ketajaman dan entropi.

#script[
  *Diomongkan:* "Kami tidak mengklaim praprosesnya bagus, tapi mengukurnya.
  Empat varian disusun bertingkat, tiap varian hanya beda satu langkah. Hasilnya
  CLAHE menaikkan ketajaman dari 9,67 ke 58,60 — sekitar enam kali. Median
  filter menurunkannya ke 25,30, tapi entropinya hampir tidak berubah, 6,91 ke
  6,89. Artinya yang dibuang detail halus, bukan informasi intensitas."

  *Pesan yang ingin ditinggalkan:* "Ini yang kami maksud pengaruh tahap PCVK
  yang terukur, bukan sekadar deskripsi."
]

== Slide 6 — Temuan: Median Filter Tidak Didukung Data

*Visual:* tabel bukti tidak ada derau + tabel hasil uji LBP/GLCM.

#script[
  *Diomongkan:* "Di sini kami menemukan sesuatu yang mengubah rencana awal.
  Median filter biasanya dipakai untuk membuang derau. Tapi setelah kami ukur,
  citra SIPaKMeD ternyata tidak punya derau: nol persen piksel menyimpang lebih
  dari sepuluh level dari median tetangganya. Sebagai kontrol, kami tambahkan
  derau buatan satu persen, dan langsung terdeteksi.

  Karena tidak ada derau, median hanya berfungsi sebagai pelicin. Kami uji
  langsung: fitur LBP turun 1,7 poin, GLCM turun 5 poin. Jadi varian V2 yang
  semula kami pilih sebagai varian utama ternyata tidak lebih baik. Kami
  jadikan V1 sebagai acuan, dan median akan diuji ulang dengan SVM di M14."

  *Kenapa slide ini ada:* ini yang membedakan kerja yang mengukur dari kerja
  yang mengasumsikan. Sampaikan dengan tenang, bukan seperti mengaku salah.
]

== Slide 7 — Pembagian Data per Klaster

*Visual:* skema nama file `001_07.bmp`, tabel fold, dan satu kotak
penjelasan leakage.

#script[
  *Diomongkan:* "Nama file berpola nomor klaster lalu nomor sel, jadi 001_07
  berarti sel ketujuh dari klaster 001. Ini penting karena sel dari satu sediaan
  yang sama sangat mirip. Kalau sediaan yang sama masuk data latih dan data uji
  sekaligus, akurasi akan terlihat lebih tinggi daripada kenyataan.

  Karena itu pembagian kami lakukan per klaster, bukan per citra. Hasilnya lima
  fold dengan jumlah citra 808 sampai 812 dan selisih proporsi kelas paling
  besar 0,06 poin."

  *Kalau ditanya soal StratifiedGroupKFold:* "Kami sempat pakai itu, tapi
  hasilnya berubah tergantung versi pustaka — di satu versi 809 citra per fold,
  di versi lain 760 sampai 858. Untuk angka yang harus bisa direproduksi, itu
  tidak bisa dipakai. Kami ganti dengan algoritma greedy yang deterministik."

  *Kalau ditanya soal ID pasien:* "Dataset tidak menyediakan ID pasien, hanya
  ID klaster. Jadi pembagian per pasien tidak mungkin. Kami nyatakan itu sebagai
  keterbatasan."
]

== Slide 8 — Rencana M14–M16

*Visual:* tiga kotak: ekstraksi fitur, klasifikasi, evaluasi. Dua panah
perbandingan GLCM→SVM dan LBP→SVM.

#script[
  *Diomongkan:* "Berikutnya ekstraksi fitur dengan dua pendekatan yang berbeda
  secara prinsip: GLCM menangkap hubungan statistik antar piksel berdekatan,
  LBP menangkap pola lokal biner. Keduanya jadi dua skenario perbandingan,
  masing-masing dengan SVM, ditambah kNN sebagai pembanding.

  Evaluasinya tidak berhenti di akurasi: sensitivity, specificity, F1, dan
  confusion matrix. Ditutup dengan program yang bisa menerima citra baru tanpa
  mengubah kode."

  *Kalau ditanya kenapa SVM:* "Jumlah data sedang, sekitar empat ribu, dengan
  dimensi fitur relatif tinggi. Di kondisi seperti ini SVM biasanya lebih stabil
  daripada metode yang butuh banyak data. kNN kami pakai supaya pilihan itu
  punya pembanding."
]

== Slide 9 — Keterbatasan dan Penutup

*Visual:* empat poin keterbatasan, satu kalimat penutup.

#script[
  *Diomongkan:* "Empat keterbatasan yang kami sadari. Pertama, tidak ada ID
  pasien sehingga kebocoran antar-sediaan ditekan tapi tidak hilang sepenuhnya.
  Kedua, ukuran 224 mengikuti literatur, padahal resolusi median citra hanya
  188 kali 166 — jadi sekitar 61 persen citra justru diperbesar, dan fitur
  teksturnya dihitung pada piksel interpolasi. Ketiga, median filter belum
  terbukti membantu. Keempat, ini klasifikasi morfologi, bukan diagnosis.

  Kesimpulannya: data sudah terverifikasi, praproses sudah terukur, dan dua
  temuan sudah kami dapatkan sebelum masuk ke pemodelan."
]

#pagebreak()

== Kalau Waktu Dipotong

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, 1fr),
  inset: (x: 7pt, y: 5pt),
  align: (left, left),
  stroke: none,
  table.header([*Waktu tersedia*], [*Slide yang dipakai*]),
  [7 menit], [semua, 1 sampai 9],
  [3 menit], [1, 2, 5, 7, 8 — lewati 3, 4, 6, 9],
  [1 menit], [1, 2, 7 — lingkup, angka dataset, pembagian per klaster],
)

#v(0.4em)

#box[
  *Tiga angka yang paling kuat untuk diingat dosen:*

  + *10 dari 10 hash identik* dengan rilis resmi — menjawab keraguan soal mirror
    sebelum ditanya.
  + *Ketajaman 9,67 → 58,60* dari CLAHE, dan *0,00% piksel menyimpang* yang
    membuktikan median tidak punya derau untuk dibersihkan.
  + *271 versus 966 grup* — temuan bahwa nomor klaster berulang di tiap kelas,
    yang menunjukkan data benar-benar dibaca.
]


== Daftar Periksa Sebelum Presentasi

#table(
  fill: (x, y) => if y == 0 { accent },
  columns: (auto, 1fr),
  inset: (x: 7pt, y: 5pt),
  align: (center, left),
  stroke: none,
  table.header([*✓*], [*Yang disiapkan*]),
  [#rect(width: 8pt, height: 8pt, stroke: 0.6pt + luma(110))],
  [Grafik `distribusi_sipakmed.png` dan `sample_citra_sipakmed.png` dibuka, bukan dicari saat presentasi],

  [#rect(width: 8pt, height: 8pt, stroke: 0.6pt + luma(110))],
  [Tabel V0–V3 diingat angkanya: 9,67 → 58,60 → 25,30],

  [#rect(width: 8pt, height: 8pt, stroke: 0.6pt + luma(110))],
  [Siap ditanya median filter — jawab dengan angka 0,00%, bukan dengan alasan teoretis],

  [#rect(width: 8pt, height: 8pt, stroke: 0.6pt + luma(110))],
  [Siap ditanya "kenapa mirror" — jawab dengan hash 10/10, bukan dengan alasan kecepatan saja],

  [#rect(width: 8pt, height: 8pt, stroke: 0.6pt + luma(110))],
  [Angka 4.049 dan 966 dihafal, beserta alasan bedanya],

  [#rect(width: 8pt, height: 8pt, stroke: 0.6pt + luma(110))],
  [Tahu siapa menjawab bagian mana, supaya tidak saling tunjuk],

  [#rect(width: 8pt, height: 8pt, stroke: 0.6pt + luma(110))],
  [Coba sekali di laptop yang dipakai presentasi, termasuk PDF-nya terbuka benar],
)

#v(0.4em)

#alert[
  *Satu hal yang paling menentukan:* kalau dosen bertanya dan kalian tidak tahu,
  jawab "belum kami ukur" — bukan menebak. Dokumen ini kuat justru karena semua
  angkanya terukur. Satu tebakan yang keliru akan merusak itu, sedangkan satu
  jawaban "belum diukur" tidak.
]

#v(0.3em)
#line(length: 100%, stroke: 0.5pt + luma(190))
#v(0.3em)
#text(size: 9pt, fill: muted)[
  Sumber angka: `verifikasi_dataset.csv`, `ringkasan_dataset.json`,
  `outputs/statistik_praproses.csv`, `outputs/rekap_fold.csv`, dan pengukuran
  tambahan pada 4.049 citra (kecerahan, derau, sebaran antar tile, uji
  pendahuluan LBP/GLCM). Seluruh angka dihitung ulang dari data asli, bukan
  diambil dari literatur.
]

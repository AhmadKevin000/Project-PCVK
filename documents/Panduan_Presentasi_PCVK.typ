#set page(paper: "a4", margin: 2.5cm)
#set text(lang: "id", size: 11pt)
#set heading(numbering: "1.")
#set par(justify: true)
#show heading.where(level: 1): it => v(0.4em) + it + v(0.2em)

#align(center)[
  #text(size: 18pt, weight: "bold")[Panduan Presentasi Proyek Akhir PCVK]
  #v(0.3em)
  #text(
    size: 11pt,
  )[Klasifikasi Morfologi Sel Pap Smear — deck *PPT_Demo_PCVK_SIPaKMeD_v5* (14 slide)]
  #v(0.2em)
  #text(
    size: 10pt,
    fill: gray,
  )[Ahmad Kevin Malik Zakaria · Radita Yoga Anugrah · Yulike Dwi Nurcahyani]
]

= Pembagian tugas

#table(
  columns: (auto, auto, auto),
  align: (center, left, left),
  inset: 0.6em,
  [*Presenter*], [*Slide*], [*Isi*],
  [Ike], [1 -- 3, 14], [Pembuka: judul, dataset, contoh data + penutup],
  [Radita], [4 -- 5], [Verifikasi data + praproses (V0--V2)],
  [Kevin],
  [6 -- 7],
  [Segmentasi diuji + bukti visual (diuji dengan model klasifikasi)],

  [Kevin],
  [9 -- 13],
  [Klasifikasi ML, evaluasi per kelas, uji tambahan, demo, rekap],
)

Total 14 slide, durasi ideal ±15--18 menit (1--1,5 menit per slide) ditambah demo langsung ±1,5 menit. Transisi antar presenter: slide 4 (Ike → Radita), slide 6 (Radita → Kevin), slide 8 (Kevin menyambung sendiri dari fitur ke klasifikasi), slide 14 (Kevin → Ike).

= Panduan per slide

== Slide 1 — Judul *(Ike)*

*Yang disampaikan:* satu kalimat pembuka — proyek ini membangun pipeline lengkap dari citra mentah sampai keluaran kelas, dan setiap tahapnya diuji apakah benar berpengaruh. Sebut tiga nama, lalu langsung lanjut ke slide 2. *Jangan membaca judul.*

== Slide 2 — Dataset SIPaKMeD *(Ike)*

*Angka kunci:* 4.049 citra sel tunggal · 966 klaster sediaan · 5 kelas morfologi.

- Tabel per kelas: Superficial-Intermediate 831/126, Koilocytotic 825/238, Dyskeratotic 813/223, Metaplastic 793/271, Parabasal 787/108.
- Poin utama: *klaster = sediaan asal*, dipakai sebagai unit pembagian data — sel dari sediaan yang sama tidak boleh muncul di latih dan uji sekaligus, kalau tidak akurasi bisa naik palsu.

*Q\&A:* kalau ditanya kenapa 966 — itu jumlah klaster pada metadata resmi SIPaKMeD; 108 klaster Parabasal memang lebih kecil, itu wajar untuk dataset ini.

== Slide 3 — Contoh data *(Ike)*

*Yang disampaikan:* perkenalkan ciri visual tiap kelas secara singkat (Dyskeratotic: sitoplasma oranye pekat; Koilocytotic: halo perinuklear; Metaplastic: biru-hijau pucat; Parabasal: biru padat inti besar; Superficial-Intermediate: gepeng inti piknotik).

*Poin penting:* warna di sini hanya untuk kejelasan — pipeline memakai grayscale, jadi informasi warna tidak dipakai model. Jika ditanya kenapa: pewarnaan Papanicolaou memang membawa informasi, tetapi fokus tugas ini adalah fitur tekstur, dan grayscale membuat GLCM serta LBP lebih konsisten antar citra.

== Slide 4 — Verifikasi data *(Radita)*

*Angka kunci:* 4.049 cocok dengan rilis resmi · SHA-256 per berkas · 0 duplikat · 5 kelas sesuai.

*Pesan:* dataset yang diunduh ulang bisa berbeda isi; tanpa hash dan hitungan jumlah, hasil eksperimen tidak bisa dibandingkan dengan rilis resmi. Pemeriksaan ini bukan syarat tugas, tetapi tanpa itu angka hasil tidak bisa dipertanggungjawabkan.

- Berkas diunduh otomatis dari Hugging Face — program bisa jalan di mesin lain.
- Bukti mentah: `verifikasi_dataset.txt`, `verifikasi_dataset.csv`, `ringkasan_dataset.json` (di root repo).
- *Keterbatasan yang diakui di slide:* resolusi median 188×166 piksel, 61% citra di-upscale saat resize 224.

== Slide 5 — Praproses *(Radita)*

*Tiga varian:* V0 grayscale + resize 224 (baseline) · V1 = V0 + CLAHE (dipakai) · V2 = V1 + median 3×3 (diuji, tidak dipakai).

*Efek CLAHE pada 300 citra sampel:* simpangan baku 29,9 → 36,3; entropi 6,46 → 6,91; ketajaman (variasi Laplacian) 10 → 59. Kontras lokal naik tajam, sebaran nilai melebar — itulah alasan V1 dipakai.

*Teknis:* satu fungsi `preprocess(img)` untuk semua varian, jadi beda hasil murni dari variannya. Tunjuk kolom V1 vs V2 pada gambar: mata melihat V2 lebih halus, tetapi angka menyatakan tidak berbeda berarti (dibuktikan di slide 11).

*Q\&A:* kalau ditanya kenapa median dibuang — jangan bilang "median jelek", bilang "tidak terbukti membantu secara statistik".

== Slide 6 — Segmentasi diuji *(Kevin)*

*Yang diuji (K1):* Otsu → komponen terbesar → tutup lubang → krop bbox persegi → resize 224 → CLAHE → fitur dihitung dengan mask.

*Angka kunci:*

#table(
  columns: (auto, auto, auto),
  align: (left, center, center),
  inset: 0.6em,
  [*Kondisi*], [*Akurasi*], [*Macro F1*],
  [K0 tanpa segmentasi], [0,7804], [0,7797],
  [K1 dengan segmentasi], [0,7404], [0,7370],
)

*Bukti pendukung:* McNemar p < 0,001 (penurunan konsisten di dua model); 28 dari 28 fitur berubah signifikan (Wilcoxon); proporsi area foreground median 0,405 — Otsu ikut mengambil latar, bukan hanya sel.

*Pesan:* segmentasi dibuang karena datanya tidak mendukung, bukan karena lupa dikerjakan. Ini hasil, bukan kegagalan — sampaikan tanpa defensif. Urutan jawab bila ditanya: apa yang diuji → angkanya → uji statistiknya → kenapa.

== Slide 7 — Bukti visual segmentasi *(Kevin)*

*Yang disampaikan:* tunjuk dua contoh mask yang berantakan (baris Metaplastic dan Parabasal — mask berlubang dan melebar ke luar sel). Otsu bersifat global sehingga bergantung kontras tiap citra; sitoplasma pucat sering hilang, latar ikut masuk.

*Pesan:* akibatnya fitur tekstur dihitung dari area yang salah — itulah sebabnya 28/28 fitur berubah signifikan. Angka dan gambar sepakat, jadi temuan ini sulit dibantah.

== Slide 8 — Ekstraksi fitur *(Kevin, transisi dari Radita)*

*Angka kunci:* 28 fitur × 4.049 citra = 113.372 angka; GLCM dan LBP disimpan sebagai CSV terpisah agar bisa diuji sendiri-sendiri.

*Kenapa GLCM + LBP (jawab siap-siap):* GLCM membaca tekstur antarpiksel (6 properti × 3 jarak), LBP pola lokal 8 tetangga (uniform P=8, R=1 → 10 bin). Boxplot di slide menunjukkan distribusinya berbeda antar kelas. Pilihan fitur mengikuti studi literatur Pap smear kelompok.

*Q\&A:* kenapa bukan deep learning — tugas menuntut tahap PCVK yang bisa dijelaskan satu per satu; fitur tangan lebih mudah dipertanggungjawabkan dan jadi pembanding yang adil. Angka di gambar dihitung ulang dari citra asli dan cocok dengan CSV eksperimen sampai 3 desimal.

== Slide 9 — Klasifikasi: dua model, dua kondisi *(Kevin)*

*Angka kunci:* SVM p = 1,67e-08 · kNN p = 2,86e-16 (McNemar antar kondisi).

*Pembagian data:* GroupKFold 5 fold, dikelompokkan per klaster sediaan; fold sama dipakai untuk semua model dan kondisi, jadi perbandingan setara.

*Pesan:* SVM selalu di atas kNN, dan K0 selalu di atas K1 — arah konsisten di dua model berbeda, jadi bukan kebetulan satu model. *Sekaligus sebut eksplisit:* perbandingan dua model × dua kondisi ini memenuhi syarat minimal dua skenario.

== Slide 10 — Evaluasi per kelas *(Kevin)*

*Angka kunci (SVM, K0):* spesifisitas semua kelas > 0,92 — model jarang salah menandai kelas lain.

- Superficial-Intermediate: presisi 0,9168 · recall 0,9013
- Parabasal: 0,8282 · 0,8577 — Dyskeratotic: 0,7351 · 0,7577
- Koilocytotic: 0,7138 · 0,7103 — Metaplastic: 0,7045 · *0,6734*

*Kelemahan:* Metaplastic recall 0,6734, paling sering tertukar dengan Koilocytotic dan Dyskeratotic (dua sel paling gelap di luar diagonal heatmap).

*Q\&A:* siapkan jawaban Metaplastic — bentuk selnya mirip Parabasal dan Dyskeratotic pada grayscale, fitur teksturnya bertumpang tindih. *Jangan* bilang datasetnya salah.

== Slide 11 — Dua uji tambahan *(Kevin)*

*Tuning SVM:* C=10 → 0,7804 ; C=100 → 0,7886 ; McNemar p = 0,0528 — *belum signifikan*, tetap dipakai karena skor validasi tertinggi, ditulis apa adanya.

*Uji ulang median:* V1 0,7804 vs V2 0,7740 ; p = 0,229 — tidak ada perbedaan berarti; median menurunkan ketajaman ±57% tanpa manfaat terukur.

*Pesan:* dua uji ini menunjukkan hal yang sama — angka yang terlihat naik belum tentu nyata. Sebut terang-terangan bahwa peningkatan tuning belum signifikan; itu yang membedakan proyek ini dari proyek yang hanya mengejar angka.

== Slide 12 — Demo: output dan margin *(Kevin)*

*Isi slide:* `python scripts/demo.py sipakmed/im_Metaplastic/CROPPED/001_01.bmp` → Metaplastic dengan margin +4,31 (Dyskeratotic +3,24; Superficial-Intermediate satu-satunya negatif). Model dan seluruh parameter dibaca dari `outputs/model_final_meta.json` — skrip demo tidak menyimpan satu pun angka konfigurasi. Klaster 001 dikeluarkan dari data latih.

*Eksekusi langsung di sini (±60--90 detik):* jalankan di Colab bagian 29b (form upload: klik *Choose Files* → prediksi muncul). Kalau demo gagal, jangan diam — sebutkan perintah yang benar dan tunjuk gambar di slide (hasil run nyata, model yang sama: SVM RBF C=100, 28 fitur, praproses V1).

== Slide 13 — Rekap *(Kevin)*

*Tabel keputusan:* praproses V1/CLAHE (terbukti di data) · segmentasi dibuang (p < 0,001) · median dibuang (p = 0,229) · model SVM RBF C=100 (skor validasi tertinggi) · fitur 28 (GLCM 18 + LBP 10, dua CSV).

*Yang belum:* laporan akhir, `.joblib` belum masuk repo (di-ignore git), logika praproses masih tersebar di beberapa file.

*Batas kemampuan:* 0,7886 pada validasi out-of-fold dengan fitur tangan dan pembagian per klaster; literatur yang melaporkan 0,96 ke atas umumnya memakai deep learning atau pembagian per citra. Bukan klaim siap pakai untuk skrining. Menyebut kekurangan lebih dulu membuat pertanyaan sulit kehilangan tenaga.

== Slide 14 — Penutup *(Ike)*

*Tiga hal yang perlu diingat:* (1) pipeline lengkap jalan dari citra mentah sampai label dan bisa dijalankan ulang di mesin lain; (2) segmentasi diuji dan terbukti merugikan, dibuang dengan bukti; (3) semua keputusan tercatat beserta angkanya, termasuk yang belum signifikan.

*Tutup dalam ±20 detik* — jangan mengulang presentasi. Setelah ini langsung demo atau buka sesi tanya jawab, sesuai permintaan penguji.

= Catatan umum

- *Konsistensi angka:* semua angka di slide bersumber dari `outputs/` (rekap, per kelas, McNemar, tuning, uji median). Kalau ditanya sumber, jawab: CSV di folder `outputs/`.
- *Waspada angka 5.015:* itu sel tunggal + citra klaster dijumlah — kesalahan hitung, bukan data tambahan. Data yang dipakai 4.049 sel tunggal.
- *Kalau ada yang bilang "akurasi 0,78 kok rendah":* jawab dengan batas kemampuan di slide 13 (fitur tangan, split per klaster anti-leakage, literatur 0,96+ pakai deep learning / split per citra).
- *Slide paling berisiko ditanya:* slide 6--7 (segmentasi). Kuasai urutan jawabannya: apa yang diuji → angka → uji statistik → mekanisme kenapa (mask membuang konteks piksel yang justru sumber informasi tekstur).

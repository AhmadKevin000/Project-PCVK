// build_deck.js v2 — deck pitching PCVK (13 slide, 16:9), desain hangat
// Palet: espresso gelap + terracotta + sage; serif Cambria untuk judul, Calibri isi.
const pptxgen = require("pptxgenjs");

const BG = "FFFFFF", INK = "3A2E28", ACC = "B85042", SAGE = "7D9B84",
      MUT = "8A7A70", CARD = "F7F1EC", DARK = "2A1F1C", DKTXT = "F5EFE9", DKMUT = "B9A99E";

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE"; // 13.33 x 7.5
pres.theme = { headFontFace: "Cambria", bodyFontFace: "Calibri" };

// ---- layout frames --------------------------------------------------------
pres.defineSlideMaster({
  title: "Terang",
  background: { color: BG },
  objects: [
    { text: { text: "PCVK Proyek Akhir — Kelompok Pap Smear", options: {
        x: 0.7, y: 7.08, w: 6, h: 0.3, fontSize: 9, fontFace: "Calibri",
        color: MUT, margin: 0, isTextBox: true } } },
  ],
  slideNumber: { x: 12.3, y: 7.08, w: 0.5, h: 0.3, fontSize: 9, color: MUT },
});
pres.defineSlideMaster({
  title: "Gelap",
  background: { color: DARK },
  objects: [],
  slideNumber: { x: 12.3, y: 7.08, w: 0.5, h: 0.3, fontSize: 9, color: DKMUT },
});

// ---- helpers --------------------------------------------------------------
const judul = (s, teks, sub, x = 0.7, w = 11.9) => {
  s.addText(teks, { x, y: 0.52, w, h: 0.75, fontSize: 32, bold: true,
    fontFace: "Cambria", color: INK, margin: 0, isTextBox: true });
  if (sub) s.addText(sub, { x, y: 1.28, w, h: 0.42, fontSize: 14,
    color: MUT, margin: 0, isTextBox: true });
};

// lingkaran berisi ikon/glyph — motif visual deck
const bulat = (s, glyph, x, y, d, warna, teks) => {
  s.addShape("ellipse", { x, y, w: d, h: d, fill: { color: warna } });
  s.addText(glyph, { x, y: y - 0.02, w: d, h: d, fontSize: teks || 16, bold: true,
    color: "FFFFFF", align: "center", valign: "middle", margin: 0, isTextBox: true });
};

const kartu = (s, x, y, w, h, warna) =>
  s.addShape("roundedRect", { x, y, w, h, fill: { color: warna || CARD }, rectRadius: 0.09 });

// ===========================================================================
let s;

// ---- 1 — Judul (gelap + foto setengah kanan) -------------------------------
pres.addSection({ title: "Pembuka" });
s = pres.addSlide({ masterName: "Gelap", sectionTitle: "Pembuka" });
kartu(s, 8.55, 0.85, 4.15, 5.8, DARK === "2A1F1C" ? "3B2E29" : "3B2E29");
s.addImage({ path: "../../sample_citra_sipakmed.png",
  x: 8.75, y: 1.05, w: 3.75, h: 5.4 }); // ratio 0.61 → 3.75/5.4 = 0.69, dekat
s.addText("Klasifikasi Morfologi\nSel Pap Smear", {
  x: 0.8, y: 1.9, w: 7.4, h: 1.9, fontSize: 40, bold: true, fontFace: "Cambria",
  color: DKTXT, margin: 0, isTextBox: true });
s.addText("SIPaKMeD  ·  GLCM + LBP  →  SVM", {
  x: 0.8, y: 3.9, w: 7.4, h: 0.5, fontSize: 17, color: DKMUT, margin: 0, isTextBox: true });
s.addText([
  { text: "Ahmad Kevin Malik Zakaria   ·   Radita Yoga Anugrah   ·   Yulike Dwi Nurcahyani",
    options: { breakLine: true } },
  { text: "Proyek Akhir PCVK — Case Method", options: {} },
], { x: 0.8, y: 5.15, w: 7.4, h: 0.85, fontSize: 13, color: DKMUT,
  margin: 0, isTextBox: true, paraSpaceAfter: 4 });
s.addText("Klasifikasi kategori morfologi sel — bukan diagnosis kanker", {
  x: 0.8, y: 6.35, w: 7.4, h: 0.5, fontSize: 14, italic: true, color: ACC,
  margin: 0, isTextBox: true });
s.addNotes("Buka dengan batasan lingkup: ini klasifikasi morfologi sel, bukan diagnosis kanker. Tegaskan di awal agar tidak menjadi bahan debat di akhir.");

// ---- 2 — Dataset -----------------------------------------------------------
pres.addSection({ title: "Data" });
s = pres.addSlide({ masterName: "Terang", sectionTitle: "Data" });
judul(s, "Dataset SIPaKMeD", "University of Ioannina — sel tunggal, format BMP");
s.addText("4.049", { x: 0.7, y: 1.75, w: 5.2, h: 1.6, fontSize: 88, bold: true,
  fontFace: "Cambria", color: ACC, margin: 0, isTextBox: true });
s.addText("citra sel tunggal (folder CROPPED).\n966 citra klaster tidak dipakai — jangan\ntertukar dengan angka 5.015.", {
  x: 0.7, y: 3.5, w: 5.2, h: 1.5, fontSize: 14, color: INK, margin: 0, isTextBox: true });
const kelas = [["Superf-Int", "831"], ["Koilocyto", "825"], ["Dyskerat", "813"],
  ["Metaplast", "793"], ["Parabasal", "787"]];
kelas.forEach(([k, n], i) => {
  const x = 6.35 + (i % 2) * 2.3, y = 1.8 + Math.floor(i / 2) * 1.75;
  kartu(s, x, y, 2.05, 1.55);
  s.addText(n, { x, y: y + 0.15, w: 2.05, h: 0.6, fontSize: 26, bold: true,
    fontFace: "Cambria", color: INK, align: "center", margin: 0, isTextBox: true });
  s.addText(k, { x, y: y + 0.85, w: 2.05, h: 0.4, fontSize: 11, color: MUT,
    align: "center", margin: 0, isTextBox: true });
});
kartu(s, 0.7, 5.1, 5.2, 1.3, SAGE);
s.addText("Rasio kelas 1.056 — seimbang,\ntanpa SMOTE / penanganan imbalance", {
  x: 0.95, y: 5.35, w: 4.7, h: 0.85, fontSize: 13, color: "FFFFFF",
  margin: 0, isTextBox: true });
s.addNotes("4049 sel tunggal, seimbang. Kalau ditanya 5015: itu sel tunggal + citra klaster dijumlah — kesalahan hitung, bukan data tambahan.");

// ---- 3 — Verifikasi --------------------------------------------------------
s = pres.addSlide({ masterName: "Terang", sectionTitle: "Data" });
judul(s, "Data terverifikasi sebelum dipakai", "Tujuh pemeriksaan — semua lolos");
const cek = [
  "Jumlah per kelas = angka resmi (813 · 825 · 793 · 787 · 831)",
  "0 berkas rusak dari 4.049",
  "0 duplikat — tidak ada label ganda",
  "Distribusi seimbang → SMOTE tidak perlu",
  "ID klaster teridentifikasi → split per klaster, anti-leakage",
  "Resolusi tercatat: median 188×166, 61% di-upscale (diakui)",
  "SHA-256: 10/10 berkas mirror identik dengan rilis resmi",
];
cek.forEach((t, i) => {
  const kol = i % 2, bar = Math.floor(i / 2);
  const y = 1.95 + bar * 1.45;
  bulat(s, "✓", 0.75 + kol * 6.35, y, 0.5, i === 6 ? ACC : SAGE);
  s.addText(t, { x: 1.45 + kol * 6.35, y, w: 5.25, h: 1.2, fontSize: 14.5,
    color: INK, valign: "top", margin: 0, isTextBox: true });
});
s.addText("Satu byte berubah → seluruh hash berubah. Hash sama = berkas tidak pernah tersentuh.", {
  x: 0.75, y: 6.3, w: 11.9, h: 0.45, fontSize: 12.5, italic: true, color: MUT,
  margin: 0, isTextBox: true });
s.addNotes("SHA-256 itu sidik jari digital berkas. 10 berkas membuktikan mirror bukan dataset lain; jumlah cocok + 0 rusak + 0 duplikat menutup sisanya.");

// ---- 4 — Praproses ---------------------------------------------------------
s = pres.addSlide({ masterName: "Terang", sectionTitle: "Data" });
judul(s, "Empat tahap praproses — dan alasannya", "");
const tahap = [
  ["Resize 224", "Skala histogram sebanding antar citra", false],
  ["Grayscale", "GLCM & LBP butuh satu kanal", false],
  ["CLAHE", "Kontras lokal terkendali (64 tile) — tahap andalan", true],
  ["Median", "Diuji dengan model → gugur (slide berikut)", false],
];
tahap.forEach(([t, d, utama], i) => {
  const x = 0.7 + i * 3.12;
  kartu(s, x, 2.0, 2.82, 2.75, utama ? INK : CARD);
  bulat(s, String(i + 1), x + 0.25, 2.25, 0.55, utama ? ACC : MUT, 18);
  s.addText(t, { x: x + 0.25, y: 3.0, w: 2.35, h: 0.5, fontSize: 19, bold: true,
    fontFace: "Cambria", color: utama ? DKTXT : INK, margin: 0, isTextBox: true });
  s.addText(d, { x: x + 0.25, y: 3.55, w: 2.35, h: 1.1, fontSize: 11.5,
    color: utama ? DKMUT : MUT, margin: 0, isTextBox: true });
});
s.addText("CLAHE: penyamaan histogram per 64 tile, puncak dipotong di 2× rata-rata — penguatan terkendali, tidak menguatkan derau seperti equalizeHist global.", {
  x: 0.7, y: 5.35, w: 11.9, h: 0.95, fontSize: 14, color: INK, margin: 0, isTextBox: true });
s.addNotes("Jelaskan CLAHE lebih dalam — tahap andalan. Median dipakai dulu sesuai kebiasaan, lalu diuji dan digugurkan.");

// ---- 5 — Bukti praproses ---------------------------------------------------
s = pres.addSlide({ masterName: "Terang", sectionTitle: "Data" });
judul(s, "Pengaruh praproses diukur, bukan diasumsikan", "");
s.addText("6×", { x: 0.7, y: 1.8, w: 4.6, h: 1.7, fontSize: 100, bold: true,
  fontFace: "Cambria", color: ACC, margin: 0, isTextBox: true });
s.addText("kenaikan ketajaman oleh CLAHE\n(variansi Laplacian: 9.67 → 58.60)", {
  x: 0.7, y: 3.6, w: 4.9, h: 1.1, fontSize: 14, color: INK, margin: 0, isTextBox: true });
s.addTable([
  [{ text: "Varian", options: { bold: true, color: "FFFFFF", fill: { color: INK } } },
   { text: "Ketajaman", options: { bold: true, color: "FFFFFF", fill: { color: INK } } },
   { text: "Entropi", options: { bold: true, color: "FFFFFF", fill: { color: INK } } }],
  ["V0 resize + grayscale", "9.67", "6.46"],
  ["V1 + CLAHE (final)", "58.60", "6.91"],
  ["V2 + median", "25.30", "6.89"],
], { x: 5.9, y: 1.95, w: 6.7, h: 2.7, fontSize: 13.5, color: INK,
     fill: { color: CARD }, border: { type: "solid", color: "E8DFD6", pt: 1 },
     colW: [3.1, 1.8, 1.8], rowH: 0.62, margin: 0.1 });
kartu(s, 5.9, 5.05, 6.7, 1.25);
s.addText("Median meredam detail halus, bukan informasi intensitas\n(entropi stabil: 6.91 → 6.89).", {
  x: 6.2, y: 5.3, w: 6.2, h: 0.8, fontSize: 13.5, color: INK, margin: 0, isTextBox: true });
s.addNotes("Pesan: kerja yang mengukur, bukan kerja yang mengasumsikan. Entropi nyaris tidak berubah = yang hilang detail halus, bukan informasi.");

// ---- 6 — Fitur -------------------------------------------------------------
s = pres.addSlide({ masterName: "Terang", sectionTitle: "Data" });
judul(s, "Fitur: GLCM dan LBP — dua sisi tekstur", "");
s.addText("28", { x: 0.7, y: 1.7, w: 2.6, h: 1.3, fontSize: 72, bold: true,
  fontFace: "Cambria", color: ACC, margin: 0, isTextBox: true });
s.addText("fitur per citra:\nGLCM 18 + LBP 10", {
  x: 0.7, y: 3.0, w: 2.9, h: 1.0, fontSize: 13, color: INK, margin: 0, isTextBox: true });
s.addImage({ path: "assets/boxplot_glcm.png", x: 3.75, y: 1.9, w: 5.5, h: 2.46 }); // 2.24
s.addImage({ path: "assets/lbp_hist.png", x: 9.35, y: 1.9, w: 3.35, h: 1.84 }); // 1.82
s.addText([
  { text: "GLCM", options: { bold: true, color: ACC, fontSize: 13, breakLine: true } },
  { text: "6 properti (contrast, dissimilarity, homogeneity, energy, correlation, ASM) × 3 jarak, 4 sudut dirata-rata.",
    options: { color: INK, fontSize: 12 } },
], { x: 3.75, y: 4.55, w: 5.5, h: 1.3, margin: 0, isTextBox: true, paraSpaceAfter: 3 });
s.addText([
  { text: "LBP", options: { bold: true, color: ACC, fontSize: 13, breakLine: true } },
  { text: "Uniform P=8, R=1 → histogram 10 bin pola lokal.", options: { color: INK, fontSize: 12 } },
], { x: 9.35, y: 4.0, w: 3.35, h: 1.6, margin: 0, isTextBox: true, paraSpaceAfter: 3 });
s.addText("Kedua fitur membedakan kelas — bukti visualnya di atas (boxplot per kelas & histogram rata-rata).", {
  x: 0.7, y: 6.15, w: 11.9, h: 0.5, fontSize: 13, color: MUT, margin: 0, isTextBox: true });
s.addNotes("Kalau ditanya cara kerja: GLCM menghitung frekuensi pasangan level abu-abu bersebelahan; LBP mengubah tiap piksel jadi kode pola 8 tetangga.");

// ---- 7 — Divider hasil -----------------------------------------------------
pres.addSection({ title: "Hasil terukur" });
s = pres.addSlide({ masterName: "Gelap", sectionTitle: "Hasil terukur" });
s.addText("Hasil terukur", { x: 0.8, y: 1.6, w: 11.7, h: 1.0, fontSize: 44, bold: true,
  fontFace: "Cambria", color: DKTXT, margin: 0, isTextBox: true });
s.addText("Tiga keputusan, tiga bukti statistik", { x: 0.8, y: 2.7, w: 11.7, h: 0.5,
  fontSize: 16, color: DKMUT, margin: 0, isTextBox: true });
const bukti = [["p = 0.23", "median gugur"], ["p = 1.7e-08", "segmentasi gugur"], ["78.86%", "model final"]];
bukti.forEach(([a, b], i) => {
  const x = 0.8 + i * 4.15;
  s.addText(a, { x, y: 3.9, w: 3.7, h: 0.9, fontSize: 40, bold: true,
    fontFace: "Cambria", color: i === 2 ? ACC : DKTXT, margin: 0, isTextBox: true });
  s.addText(b, { x, y: 4.85, w: 3.7, h: 0.45, fontSize: 14, color: DKMUT,
    margin: 0, isTextBox: true });
});
s.addNotes("Jembatan: sekarang masuk hasil eksperimen M15-M16. Tiga angka ini yang akan dijelaskan.");

// ---- 8 — Median gugur ------------------------------------------------------
s = pres.addSlide({ masterName: "Terang", sectionTitle: "Hasil terukur" });
judul(s, "Median filter: diuji dengan model, gugur", "");
s.addText([
  { text: "Tidak membantu.\n", options: { fontSize: 38, bold: true, fontFace: "Cambria", color: INK, breakLine: true } },
  { text: "Akurasi turun 0.6 poin — McNemar p = 0.23, tidak signifikan.", options: { fontSize: 15, color: MUT } },
], { x: 0.7, y: 1.95, w: 7.5, h: 2.2, margin: 0, isTextBox: true });
kartu(s, 8.6, 1.95, 4.05, 3.55);
s.addText("V1 tanpa median", { x: 8.95, y: 2.15, w: 3.4, h: 0.35, fontSize: 12.5, color: MUT, margin: 0, isTextBox: true });
s.addText("78.04%", { x: 8.95, y: 2.5, w: 3.4, h: 0.6, fontSize: 28, bold: true,
  fontFace: "Cambria", color: INK, margin: 0, isTextBox: true });
s.addText("V2 dengan median", { x: 8.95, y: 3.3, w: 3.4, h: 0.35, fontSize: 12.5, color: MUT, margin: 0, isTextBox: true });
s.addText("77.40%", { x: 8.95, y: 3.65, w: 3.4, h: 0.6, fontSize: 28, bold: true,
  fontFace: "Cambria", color: "6B5A50", margin: 0, isTextBox: true });
s.addText("Δ −0.6 poin — tidak signifikan (p = 0.23)", { x: 8.95, y: 4.45, w: 3.4, h: 0.7,
  fontSize: 12, color: MUT, margin: 0, isTextBox: true });
s.addText("SIPaKMeD ternyata tidak berderau (0% piksel menyimpang dari median tetangganya) — median hanya menjadi pelicin. Keputusan: dibuang, karena satu langkah tanpa manfaat terukur tidak layak dipertahankan (parsimoni).", {
  x: 0.7, y: 5.75, w: 11.9, h: 1.15, fontSize: 14, color: INK, margin: 0, isTextBox: true });
s.addNotes("Slide 6 dokumen dulu berjanji 'median diuji ulang dengan SVM'. Ini eksekusinya. Angka di praproses menyebut 5 poin — itu berbasis fitur, bukan model; sampaikan koreksinya dengan tenang.");

// ---- 9 — Segmentasi gugur --------------------------------------------------
s = pres.addSlide({ masterName: "Terang", sectionTitle: "Hasil terukur" });
judul(s, "Segmentasi mask: juga gugur — dan ini kenapa",
  "K0 = fitur seluruh citra · K1 = Otsu + mask + krop");
s.addChart(pres.charts.BAR, [{
    name: "K0 tanpa mask", labels: ["SVM", "kNN"], values: [0.7804, 0.7414] }, {
    name: "K1 dengan mask", labels: ["SVM", "kNN"], values: [0.7404, 0.6762] }], {
  x: 0.7, y: 1.9, w: 6.5, h: 4.15, barDir: "col",
  chartColors: [INK, ACC], valAxisMinVal: 0.5, valAxisMaxVal: 0.85,
  showValue: true, dataLabelFormatCode: "0.0%", dataLabelPosition: "outEnd",
  showLegend: true, legendPos: "b", legendFontSize: 11,
  catAxisLabelColor: INK, valAxisLabelColor: MUT, valAxisLabelFormatCode: "0%",
  valGridLine: { color: "E8DFD6", size: 1 }, catGridLine: { style: "none" },
  showTitle: false, barGapWidthPct: 60 });
s.addText("McNemar: p = 1.7×10⁻⁸ (SVM) dan p = 2.9×10⁻¹⁶ (kNN) — bukan kebetulan.", {
  x: 0.7, y: 6.15, w: 6.5, h: 0.45, fontSize: 12, color: MUT, margin: 0, isTextBox: true });
s.addImage({ path: "../../contoh_mask_segmentasi.png", x: 7.65, y: 1.9, w: 5.0, h: 4.32 }); // 1.16
s.addText("Mask menolkan latar → pasangan piksel GLCM hilang. Metaplastic −14 poin, Koilocytotic −15 poin: kelas yang paling bergantung tekstur.", {
  x: 7.65, y: 6.25, w: 5.05, h: 0.7, fontSize: 11, color: INK, margin: 0, isTextBox: true });
s.addNotes("K1 turun signifikan di kedua model. Mekanisme: mask membuang konteks piksel yang justru sumber informasi tekstur, bukan derau.");

// ---- 10 — Model final ------------------------------------------------------
pres.addSection({ title: "Klasifikasi & Evaluasi" });
s = pres.addSlide({ masterName: "Terang", sectionTitle: "Klasifikasi & Evaluasi" });
judul(s, "Model final: SVM RBF, hasil grid search", "");
s.addText("78.86%", { x: 0.7, y: 1.75, w: 7.0, h: 1.75, fontSize: 100, bold: true,
  fontFace: "Cambria", color: ACC, margin: 0, isTextBox: true });
s.addText("akurasi out-of-fold  ·  macro-F1 0.789  ·  GroupKFold 5 fold per klaster", {
  x: 0.7, y: 3.6, w: 7.4, h: 0.5, fontSize: 14, color: INK, margin: 0, isTextBox: true });
kartu(s, 8.5, 1.8, 4.15, 3.55);
s.addText("Grid search", { x: 8.8, y: 2.05, w: 3.6, h: 0.35, fontSize: 12.5, color: MUT, margin: 0, isTextBox: true });
s.addText("9 kandidat", { x: 8.8, y: 2.4, w: 3.6, h: 0.55, fontSize: 26, bold: true,
  fontFace: "Cambria", color: INK, margin: 0, isTextBox: true });
s.addText("C × gamma · 5 fold", { x: 8.8, y: 3.0, w: 3.6, h: 0.4, fontSize: 12.5, color: MUT, margin: 0, isTextBox: true });
s.addText("Terbaik", { x: 8.8, y: 3.6, w: 3.6, h: 0.35, fontSize: 12.5, color: MUT, margin: 0, isTextBox: true });
s.addText("C = 100, γ = scale", { x: 8.8, y: 3.95, w: 3.6, h: 0.55, fontSize: 20, bold: true,
  fontFace: "Cambria", color: ACC, margin: 0, isTextBox: true });
s.addText("SVM mengungguli kNN di semua kondisi (78.04% vs 74.14% pada K0) — pilihan SVM terbukti sendiri, bukan asumsi dari artikel. Kenaikan dari tuning +0.8 poin (McNemar p = 0.053, marginal — dilaporkan apa adanya).", {
  x: 0.7, y: 5.6, w: 11.9, h: 1.15, fontSize: 14, color: INK, margin: 0, isTextBox: true });
s.addNotes("SVM > kNN sejalan dengan artikel A4 dan A2 yang disitasi. Tuning memberi kenaikan marginal; sampaikan jujur.");

// ---- 11 — Evaluasi per kelas ------------------------------------------------
s = pres.addSlide({ masterName: "Terang", sectionTitle: "Klasifikasi & Evaluasi" });
judul(s, "Evaluasi per kelas — lebih dari akurasi",
  "Sensitivity, specificity, confusion matrix (SVM K0, out-of-fold)");
s.addImage({ path: "assets/confusion.png", x: 0.7, y: 1.9, w: 4.75, h: 4.02 }); // 1.18
s.addTable([
  [{ text: "Kelas", options: { bold: true, color: "FFFFFF", fill: { color: INK } } },
   { text: "Sens.", options: { bold: true, color: "FFFFFF", fill: { color: INK } } },
   { text: "Spec.", options: { bold: true, color: "FFFFFF", fill: { color: INK } } }],
  ["Superficial-Int", "0.90", "0.98"],
  ["Parabasal", "0.86", "0.96"],
  ["Dyskeratotic", "0.76", "0.93"],
  ["Koilocytotic", "0.71", "0.93"],
  ["Metaplastic", "0.67", "0.93"],
], { x: 5.75, y: 1.9, w: 3.8, h: 3.8, fontSize: 12.5, color: INK,
     fill: { color: CARD }, border: { type: "solid", color: "E8DFD6", pt: 1 },
     colW: [2.0, 0.9, 0.9], rowH: 0.58, margin: 0.08 });
kartu(s, 9.85, 1.9, 2.8, 3.8, INK);
s.addText([
  { text: "Sulit:\n", options: { fontSize: 12, color: DKMUT, breakLine: true } },
  { text: "Metaplastic &\nKoilocytotic\n\n", options: { fontSize: 16, bold: true, fontFace: "Cambria", color: DKTXT, breakLine: true } },
  { text: "sering tertukar satu sama lain — bergantung tekstur halus",
    options: { fontSize: 11, color: DKMUT } },
], { x: 10.1, y: 2.15, w: 2.3, h: 3.3, margin: 0, isTextBox: true });
s.addText("Diagonal confusion matrix dominan. Angka lengkap: outputs/klasifikasi_k0k1_per_kelas.csv", {
  x: 0.7, y: 6.15, w: 11.9, h: 0.45, fontSize: 12, color: MUT, margin: 0, isTextBox: true });
s.addNotes("Tunjukkan heatmap: diagonal dominan. Kelas sulit itu yang menjelaskan kenapa mask merugikan.");

// ---- 12 — Demo -------------------------------------------------------------
s = pres.addSlide({ masterName: "Terang", sectionTitle: "Klasifikasi & Evaluasi" });
judul(s, "Demo — citra baru, tanpa mengubah kode", "");
const langkah = [
  ["1", "Tombol upload", "Choose Files → pilih citra BMP dari komputer (atau citra uji dosen)"],
  ["2", "Prediksi + margin", "Kelas morfologi + margin keputusan — tampil seketika"],
  ["3", "Model yang sama", "SVM C=100, praproses V1, 28 fitur — satu sumber dengan eksperimen"],
];
langkah.forEach(([n, t, d], i) => {
  const y = 1.95 + i * 1.5;
  bulat(s, n, 0.75, y, 0.6, ACC, 18);
  s.addText(t, { x: 1.55, y, w: 4.2, h: 0.55, fontSize: 17, bold: true,
    fontFace: "Cambria", color: INK, margin: 0, isTextBox: true });
  s.addText(d, { x: 1.55, y: y + 0.55, w: 5.2, h: 0.8, fontSize: 13,
    color: MUT, margin: 0, isTextBox: true });
});
kartu(s, 7.3, 1.95, 5.35, 3.9, INK);
s.addText([
  { text: "Contoh keluaran\n\n", options: { fontSize: 12, color: DKMUT, breakLine: true } },
  { text: "berkas            prediksi       margin\n", options: { fontSize: 12, color: DKMUT, breakLine: true } },
  { text: "001_01.bmp        Metaplastic    4.31\n\n", options: { fontSize: 15, color: DKTXT, breakLine: true } },
  { text: "margin besar = prediksi jauh\ndari batas antar kelas", options: { fontSize: 11, color: DKMUT } },
], { x: 7.6, y: 2.25, w: 4.75, h: 3.3, margin: 0, isTextBox: true });
s.addText("Syarat wajib slide proyek: program adaptif yang menerima citra baru — bukan path yang di-hardcode.", {
  x: 0.7, y: 6.45, w: 11.9, h: 0.5, fontSize: 13, color: INK, margin: 0, isTextBox: true });
s.addNotes("Demo live di Colab, TugasAkhir bagian 29b: klik tombol, pilih foto, prediksi muncul. Siapkan 2-3 citra uji dari kelas berbeda.");

// ---- 13 — Penutup ----------------------------------------------------------
pres.addSection({ title: "Penutup" });
s = pres.addSlide({ masterName: "Gelap", sectionTitle: "Penutup" });
s.addText("Semua keputusan punya bukti terukur", { x: 0.8, y: 0.85, w: 11.7, h: 0.85,
  fontSize: 32, bold: true, fontFace: "Cambria", color: DKTXT, margin: 0, isTextBox: true });
const keputusan = [
  ["Praproses", "V1: resize + grayscale + CLAHE", "median gugur — p = 0.23"],
  ["Segmentasi", "Tidak dipakai (K0)", "mask menurunkan akurasi — p = 1.7e-08"],
  ["Classifier", "SVM RBF C=100, γ=scale", "SVM > kNN · grid 9 kandidat"],
  ["Evaluasi", "78.86% OOF · macro-F1 0.789", "sensitivity, specificity, McNemar"],
];
keputusan.forEach(([a, b, c], i) => {
  const y = 2.05 + i * 1.0;
  s.addText(a, { x: 0.8, y, w: 2.4, h: 0.85, fontSize: 16, bold: true, color: ACC,
    margin: 0, isTextBox: true, valign: "top" });
  s.addText(b, { x: 3.4, y, w: 4.7, h: 0.85, fontSize: 15, color: DKTXT,
    margin: 0, isTextBox: true, valign: "top" });
  s.addText(c, { x: 8.3, y, w: 4.4, h: 0.85, fontSize: 12, color: DKMUT,
    margin: 0, isTextBox: true, valign: "top" });
});
s.addText("Keterbatasan diakui: tanpa ID pasien · 61% citra di-upscale · satu dataset · klasifikasi morfologi, bukan diagnosis", {
  x: 0.8, y: 6.45, w: 11.7, h: 0.55, fontSize: 12, color: DKMUT, margin: 0, isTextBox: true });
s.addNotes("Tutup dengan tabel keputusan. Keterbatasan disebut tenang — tanda kerja jujur.");

// ---- tulis + tema ----------------------------------------------------------
const { applyTheme } = require("/Users/kevin/.agents/skills/pptx/scripts/apply_theme.js");
const THEME = {
  name: "PCVK Hangat",
  headFontFace: "Cambria",
  bodyFontFace: "Calibri",
  colors: { dk1: "3A2E28", lt1: "FFFFFF", dk2: "6B5A50", lt2: "F7F1EC",
    accent1: "B85042", accent2: "7D9B84", accent3: "C2410C", accent4: "3B2E29",
    accent5: "E8DFD6", accent6: "8A7A70", hlink: "B85042", folHlink: "6B5A50" },
};
(async () => {
  await pres.writeFile({ fileName: "presensi_proyek_pcvk.pptx" });
  await applyTheme("presensi_proyek_pcvk.pptx", THEME);
  console.log("OK");
})();

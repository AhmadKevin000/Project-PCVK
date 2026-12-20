"""
segmentasi.py
=============
Segmentasi sel pada citra CROPPED SIPaKMeD untuk kondisi K1.

K0 (baseline) menghitung fitur pada seluruh citra, termasuk latar hitam.
K1 memisahkan sel dari latar dengan Otsu, lalu fitur hanya dihitung pada
area sel. Fungsi di sini dipakai notebook 03_segmentasi_ablation.ipynb.

Kondisi gagal harus terdeteksi, bukan menghasilkan mask yang salah diam-diam:
foreground < 5% berarti threshold salah, > 95% berarti citra hampir penuh sel
dan mask tidak informatif. Keduanya ditandai lewat status agar bisa
dikeluarkan dari perbandingan atau diperiksa manual.
"""

from __future__ import annotations

import cv2
import numpy as np

# Batas proporsi foreground terhadap total piksel. Di luar rentang ini
# segmentasi dianggap gagal.
AMBAANG_FOREGROUND = (0.05, 0.95)


def mask_otsu(abu: np.ndarray) -> tuple[np.ndarray, float, str]:
    """Buat mask boolean sel dari citra grayscale.

    Sel lebih terang daripada latar pada citra CROPPED, jadi Otsu dipakai
    langsung tanpa inversi. Komponen terbesar dipertahankan untuk membuang
    debris dan potongan sel tetangga; lubang kecil di dalam sel ditutup karena
    nukleus gelap tidak boleh bolong di tengah.

    Mengembalikan (mask, proporsi_foreground, status). Status "ok" saat
    proporsi masuk ambang, "foreground_sedikit" atau "foreground_berlebih"
    bila tidak.
    """
    _, biner = cv2.threshold(abu, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
    biner = biner.astype(np.uint8)

    # Komponen terbesar: sel yang diukur adalah satu objek, bukan puing.
    jumlah, label, stat, _ = cv2.connectedComponentsWithStats(biner)
    mask = np.zeros_like(biner, dtype=bool)
    if jumlah > 1:
        terbesar = 1 + int(np.argmax(stat[1:, cv2.CC_STAT_AREA]))
        mask[label == terbesar] = True

    # Tutup lubang interior (nukleus gelap) tanpa menambah area luar.
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))
    mask = cv2.morphologyEx(mask.astype(np.uint8), cv2.MORPH_CLOSE, kernel).astype(bool)

    proporsi = float(mask.mean())
    bawah, atas = AMBAANG_FOREGROUND
    if proporsi < bawah:
        status = "foreground_sedikit"
    elif proporsi > atas:
        status = "foreground_berlebih"
    else:
        status = "ok"
    return mask, proporsi, status


def krop_bbox(abu: np.ndarray, mask: np.ndarray, pad: float = 0.05) -> tuple[np.ndarray, tuple[int, int, int, int]]:
    """Krop citra pada bounding box sel dengan padding proporsional.

    Padding menjaga tepi sel tidak menempel ke tepi frame setelah resize,
    karena GLCM pada tepi frame akan menghasilkan pasangan piksel artifisial.

    Mengembalikan (citra_terkrop, (y0, y1, x0, x1)) dengan koordinat krop
    pada citra asli, supaya mask bisa dipotong dengan irisan yang sama.
    """
    ys, xs = np.where(mask)
    if ys.size == 0:
        raise ValueError("Mask kosong, tidak ada bounding box.")
    y0, y1 = ys.min(), ys.max() + 1
    x0, x1 = xs.min(), xs.max() + 1

    sisi = max(y1 - y0, x1 - x0)  # persegi agar aspek sel tidak berubah saat resize
    cy, cx = (y0 + y1) // 2, (x0 + x1) // 2
    setengah = int(sisi * (0.5 + pad))

    ya, yb = max(cy - setengah, 0), min(cy + setengah, abu.shape[0])
    xa, xb = max(cx - setengah, 0), min(cx + setengah, abu.shape[1])
    krop = abu[ya:yb, xa:xb]
    return krop, (int(ya), int(yb), int(xa), int(xb))

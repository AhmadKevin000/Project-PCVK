"""
latih_final.py
==============
Melatih model final untuk aplikasi demo M16 dan menyimpannya.

Desain (semua keputusan mengikuti bukti eksperimen sebelumnya):
- Fitur   : GLCM (3 jarak) + LBP uniform, gabungan — kondisi K0.
- Praproses: V1 (resize 224 + grayscale + CLAHE), tanpa median filter
            (uji McNemar p=0.23: median tidak membantu).
- Model   : SVM RBF C=100, gamma=scale (hasil grid search 9 kandidat,
            CV 78.86%; McNemar C10 vs C100 p=0.053, kenaikan marginal
            tapi konsisten di atas).
- Data    : seluruh 4049 citra, TANPA split — model demo boleh melihat
            semua data yang ada karena evaluasi kuantitatif sudah
            dilakukan out-of-fold di eksperimen terpisah.

Output: outputs/model_final.joblib dan outputs/model_final_meta.json
Dipakai oleh scripts/demo.py. Jika eksperimen berubah, jalankan ulang
skrip ini supaya model demo tidak berbeda dari angka yang dilaporkan.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import cv2
import numpy as np
import pandas as pd
import joblib
from skimage.feature import graycomatrix, graycoprops, local_binary_pattern
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

AKAR = Path(__file__).resolve().parent.parent
if str(AKAR) not in sys.path:
    sys.path.insert(0, str(AKAR))

from src.preprocessing import terapkan_clahe, ubah_ukuran

OUT = AKAR / "outputs"

KELAS_RESMI = {
    "im_Dyskeratotic": 813, "im_Koilocytotic": 825, "im_Metaplastic": 793,
    "im_Parabasal": 787, "im_Superficial-Intermediate": 831,
}
KELAS_LIST = list(KELAS_RESMI)
TOTAL_RESMI = sum(KELAS_RESMI.values())

UKURAN = 224
LEVEL_GLCM = 32
JARAK = [1, 2, 3]
SUDUT = [0, np.pi / 4, np.pi / 2, 3 * np.pi / 4]
PROPS = ["contrast", "dissimilarity", "homogeneity", "energy", "correlation", "ASM"]
LBP_P, LBP_R = 8, 1
LBP_BIN = LBP_P + 2
NAMA_GLCM = [f"glcm_{p}_d{d}" for d in JARAK for p in PROPS]
NAMA_LBP = [f"lbp_{i}" for i in range(LBP_BIN)]


def praproses(abu: np.ndarray) -> np.ndarray:
    """V1: resize + CLAHE. Input sudah grayscale, sama dengan eksperimen."""
    abu = ubah_ukuran(abu, ukuran=UKURAN)
    return terapkan_clahe(abu)


def fitur(abu: np.ndarray) -> np.ndarray:
    kuant = (abu.astype(np.uint16) * LEVEL_GLCM // 256).astype(np.uint8)
    glcm = graycomatrix(kuant, JARAK, SUDUT, levels=LEVEL_GLCM,
                        symmetric=True, normed=True)
    v_glcm = []
    for d_idx in range(len(JARAK)):
        for p in PROPS:
            v_glcm.append(float(np.mean(graycoprops(glcm, p)[d_idx])))
    lbp = local_binary_pattern(abu, LBP_P, LBP_R, method="uniform")
    hist, _ = np.histogram(lbp.ravel(), bins=np.arange(LBP_BIN + 1))
    v_lbp = hist / max(hist.sum(), 1)
    return np.concatenate([v_glcm, v_lbp])


def main():
    root = AKAR / "sipakmed"
    pola = re.compile(r"^(\d+)_(\d+)$")
    paths, y = [], []
    for nama in KELAS_LIST:
        kls = nama.replace("im_", "")
        for f in sorted((root / nama / "CROPPED").glob("*.bmp")):
            m = pola.match(f.stem)
            assert m, f"Nama file tidak sesuai pola: {f.name}"
            paths.append(f)
            y.append(kls)
    assert len(paths) == TOTAL_RESMI

    X = np.array([fitur(praproses(cv2.imread(str(p), cv2.IMREAD_GRAYSCALE)))
                  for p in paths])
    y = np.array(y)

    model = make_pipeline(StandardScaler(), SVC(kernel="rbf", C=100, gamma="scale"))
    model.fit(X, y)
    akurasi_latih = model.score(X, y)
    print(f"Model final dilatih: {len(y)} citra, akurasi latih {akurasi_latih:.4f}")

    joblib.dump(model, OUT / "model_final.joblib")
    (OUT / "model_final_meta.json").write_text(json.dumps({
        "model": "SVM RBF C=100 gamma=scale (hasil grid search)",
        "praproses": "V1: resize 224 + grayscale + CLAHE (tanpa median)",
        "fitur": "GLCM 3 jarak x 6 properti (18) + LBP uniform P=8 R=1 (10)",
        "keluaran_fitur": 28,
        "n_citra": len(y),
        "akurasi_oof_referensi": 0.7886,
        "catatan": "akurasi_oof_referensi dari evaluasi out-of-fold, "
                   "bukan akurasi latih model ini",
    }, indent=2))
    print(f"Tersimpan: {OUT / 'model_final.joblib'}")


if __name__ == "__main__":
    main()

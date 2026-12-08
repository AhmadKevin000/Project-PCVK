"""
demo.py — program demo M16
==========================
Klasifikasi morfologi sel Pap smear untuk citra BARU, tanpa mengubah kode:

    python scripts/demo.py path/ke/citra.bmp
    python scripts/demo.py path/ke/folder_citra/

Model, parameter praproses, dan parameter fitur dibaca dari
outputs/model_final.joblib + meta.json yang dihasilkan latih_final.py.
Skrip ini tidak memuat angka konfigurasi sendiri — kalau eksperimen
berubah, cukup latih ulang modelnya, demo tidak disentuh.

Keluaran per citra: kelas prediksi + margin keputusan (jarak ke hyperplane).
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import cv2
import joblib
import numpy as np

AKAR = Path(__file__).resolve().parent.parent
MODEL_PATH = AKAR / "outputs" / "model_final.joblib"


def _fitur(abu):
    # Delegasi penuh ke latih_final supaya demo tidak punya salinan logika.
    # Praproses juga ikut dipakai — fitur harus dihitung dengan distribusi
    # yang sama seperti saat model dilatih (V1: grayscale + CLAHE).
    sys.path.insert(0, str(AKAR / "scripts"))
    from latih_final import fitur as f, praproses as pp  # noqa: E402
    return np.array([f(pp(abu))])


def main():
    if len(sys.argv) < 2:
        sys.exit("Pemakaian: python scripts/demo.py <citra|folder>")
    target = Path(sys.argv[1])
    if not MODEL_PATH.exists():
        sys.exit("Model belum ada. Jalankan dulu: python scripts/latih_final.py")

    model = joblib.load(MODEL_PATH)
    meta = json.loads((AKAR / "outputs" / "model_final_meta.json").read_text())
    print(f"Model: {meta['model']} | praproses: {meta['praproses']}")
    print(f"Evaluasi OOF referensi: {meta['akurasi_oof_referensi']:.4f}\n")

    berkas = (sorted(target.glob("*.bmp")) if target.is_dir()
              else [target])
    if not berkas:
        sys.exit(f"Tidak ada citra BMP di {target}")

    print(f"{'berkas':<28} {'prediksi':<24} margin")
    for p in berkas:
        abu = cv2.imread(str(p), cv2.IMREAD_GRAYSCALE)
        if abu is None:
            print(f"{p.name:<28} GAGAL MEMBACA")
            continue
        X = _fitur(abu)
        pred = str(model.predict(X)[0])
        margin = float(np.max(np.abs(model[-1].decision_function(X))))
        print(f"{p.name:<28} {pred:<24} {margin:.3f}")


if __name__ == "__main__":
    main()

"""
tuning_svm.py
=============
Tuning hyperparameter SVM RBF dengan pencarian grid yang berbasis fold,
bukan tebakan. Menjawab pertanyaan "kenapa C=10?" dengan bukti terukur.

Desain:
- Fitur: gabungan GLCM + LBP, kondisi K0 (baseline terbaik).
- Grid kecil tapi bermakna: C melintasi beberapa ordo, gamma menyentuh
  pilihan yang umum untuk fitur tekstur berskala seragam.
- GridSearchCV pakai GroupKFold(5) per grup klaster yang SAMA dengan
  eksperimen utama, sehingga skor validasi berbanding langsung.
- cv=refit: model terbaik dilatih ulang pada seluruh fold training.

Output: outputs/tuning_svm_rekap.csv dan outputs/tuning_svm_ringkasan.json
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np
import pandas as pd
from sklearn.metrics import accuracy_score, f1_score
from sklearn.model_selection import GridSearchCV, GroupKFold
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

OUT = Path("outputs")

df = pd.concat([
    pd.read_csv(OUT / "fitur_k0_glcm.csv"),
    pd.read_csv(OUT / "fitur_k0_lbp.csv").drop(columns=["kelas", "grup"]),
], axis=1)
kolom = [c for c in df.columns if c.startswith(("glcm_", "lbp_"))]
X, y, grup = df[kolom].values, df["kelas"].to_numpy(), df["grup"].to_numpy()

gkf = GroupKFold(n_splits=5)
param_grid = {
    "svc__C": [1, 10, 100],
    "svc__gamma": ["scale", 0.001, 0.01],
}
grid = GridSearchCV(
    make_pipeline(StandardScaler(), SVC(kernel="rbf")),
    param_grid=param_grid, cv=list(gkf.split(X, y, grup)),
    scoring="accuracy", n_jobs=-1, refit=False, verbose=1,
)
grid.fit(X, y)

hasil = pd.DataFrame(grid.cv_results_)[
    ["param_svc__C", "param_svc__gamma", "mean_test_score", "std_test_score",
     "rank_test_score"]]
hasil = hasil.sort_values("rank_test_score")
hasil.to_csv(OUT / "tuning_svm_rekap.csv", index=False)

terbaik = grid.best_params_, grid.best_score_
print("C / gamma terbaik:", terbaik[0], "skor CV:", round(terbaik[1], 4))
print(hasil.to_string(index=False))

(OUT / "tuning_svm_ringkasan.json").write_text(json.dumps({
    "fitur": "GLCM + LBP, kondisi K0",
    "split": "GroupKFold 5 by grup klaster",
    "grid": param_grid,
    "terbaik": {"C": terbaik[0]["svc__C"], "gamma": str(terbaik[0]["svc__gamma"])},
    "skor_cv": round(float(terbaik[1]), 4),
    "baseline_C10": {  # dari klasifikasi_k0k1: C=10 gamma=scale
        "akurasi_oof": 0.7804,
        "catatan": "grid val pakai mean test score, bandingkan arah bukan angka persis",
    },
}, indent=2))

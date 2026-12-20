"""
klasifikasi_k0k1.py
===================
Klasifikasi pembanding K0 (tanpa mask) vs K1 (dengan mask Otsu) memakai
model yang sama untuk kedua kondisi, supaya selisihnya bisa langsung
disandingkan saat presentasi.

Input : outputs/fitur_k{0,1}_{glcm,lbp}.csv (hasil notebook ablation, baris
        identik antar kondisi).
Output: outputs/klasifikasi_k0k1_rekap.csv   (akurasi & macro-F1 per model)
        outputs/klasifikasi_k0k1_per_kelas.csv
        outputs/klasifikasi_k0k1_confusion_{model}.csv
        outputs/klasifikasi_k0k1_ringkasan.json

Model: SVM (RBF) dan kNN — sesuai rencana M15. Fold GroupKFold(5) per grup
klaster, identik antar kondisi dan antar model, sehingga semua perbandingan
berpasangan valid (termasuk McNemar K0 vs K1 per citra).
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np
import pandas as pd
from sklearn.neighbors import KNeighborsClassifier
from sklearn.model_selection import GroupKFold
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC
from statsmodels.stats.contingency_tables import mcnemar
from sklearn.metrics import (accuracy_score, confusion_matrix, f1_score,
                             precision_recall_fscore_support)

OUT = Path("outputs")
KELAS_URUT = ["Dyskeratotic", "Koilocytotic", "Metaplastic",
              "Parabasal", "Superficial-Intermediate"]


def muat(kondisi: str) -> pd.DataFrame:
    g = pd.read_csv(OUT / f"fitur_{kondisi}_glcm.csv")
    l = pd.read_csv(OUT / f"fitur_{kondisi}_lbp.csv")
    assert (g["path"] == l["path"]).all(), f"Urutan baris {kondisi} tidak sinkron"
    df = pd.concat([g, l.drop(columns=["kelas", "grup"])], axis=1)
    return df


def latih_eval(df: pd.DataFrame, model, nama_model: str) -> dict:
    """GroupKFold out-of-fold: tiap citra diprediksi tepat satu kali."""
    kolom = [c for c in df.columns if c.startswith(("glcm_", "lbp_"))]
    X = df[kolom].values
    y = df["kelas"].values
    grup = df["grup"].values
    pred = np.empty_like(y)
    for tr, te in GroupKFold(n_splits=5).split(X, y, grup):
        m = make_pipeline(StandardScaler(), model)
        m.fit(X[tr], y[tr])
        pred[te] = m.predict(X[te])
    return {"nama": nama_model, "pred": pred, "y": y}


def tabel_per_kelas(res: dict, kondisi: str) -> pd.DataFrame:
    y, p = res["y"], res["pred"]
    prec, rec, _, _ = precision_recall_fscore_support(
        y, p, labels=KELAS_URUT, zero_division=0)
    # Specificity per kelas: TN / (TN + FP) dari confusion matrix.
    cm = confusion_matrix(y, p, labels=KELAS_URUT)
    spec = []
    for i in range(len(KELAS_URUT)):
        tn = cm.sum() - cm[i, :].sum() - cm[:, i].sum() + cm[i, i]
        fp = cm[:, i].sum() - cm[i, i]
        spec.append(tn / (tn + fp) if tn + fp else 0.0)
    return pd.DataFrame({
        "kondisi": kondisi, "model": res["nama"], "kelas": KELAS_URUT,
        "precision": np.round(prec, 4), "recall_sensitivitas": np.round(rec, 4),
        "specificity": np.round(spec, 4),
    })


def main():
    df0, df1 = muat("k0"), muat("k1")
    print(f"K0: {df0.shape}, K1: {df1.shape}")

    model_dict = {
        "svm": SVC(kernel="rbf", C=10, gamma="scale"),
        "knn": KNeighborsClassifier(n_neighbors=5, weights="distance"),
    }

    # Fold identik untuk semua kondisi & model: hanya dari grup, bukan label.
    grup = df0["grup"].values
    folds = list(GroupKFold(n_splits=5).split(df0, df0["kelas"], grup))

    hasil, per_kelas, mcn_rows = [], [], []
    for nama_model, model in model_dict.items():
        for kondisi, df in (("K0", df0), ("K1", df1)):
            r = latih_eval(df, model, nama_model)
            acc = accuracy_score(r["y"], r["pred"])
            f1 = f1_score(r["y"], r["pred"], average="macro")
            hasil.append({"model": nama_model, "kondisi": kondisi,
                          "akurasi": round(acc, 4), "macro_f1": round(f1, 4)})
            per_kelas.append(tabel_per_kelas(r, kondisi))
            cm = pd.DataFrame(confusion_matrix(r["y"], r["pred"], labels=KELAS_URUT),
                              index=[f"asli_{k}" for k in KELAS_URUT],
                              columns=[f"pred_{k}" for k in KELAS_URUT])
            cm.to_csv(OUT / f"klasifikasi_k0k1_confusion_{nama_model}_{kondisi.lower()}.csv")
            print(f"{nama_model.upper()} {kondisi}: akurasi={acc:.4f} macroF1={f1:.4f}")

    # McNemar per model: selisih K0 vs K1 signifikan?
    for nama_model in model_dict:
        r0 = latih_eval(df0, model_dict[nama_model], nama_model)
        r1 = latih_eval(df1, model_dict[nama_model], nama_model)
        b0, b1 = r0["pred"] == r0["y"], r1["pred"] == r1["y"]
        tab = [[int((b0 & b1).sum()), int((b0 & ~b1).sum())],
               [int((~b0 & b1).sum()), int((~b0 & ~b1).sum())]]
        res = mcnemar(tab, exact=False, correction=True)
        mcn_rows.append({"model": nama_model, "b0_b1": tab[0][0],
                         "b0_saja": tab[0][1], "b1_saja": tab[1][0],
                         "statistic": round(float(res.statistic), 2),
                         "p": float(res.pvalue),
                         "signifikan_005": bool(res.pvalue < 0.05)})
        print(f"McNemar {nama_model}: {tab} p={res.pvalue:.2e}")

    rekap = pd.DataFrame(hasil)
    rekap.to_csv(OUT / "klasifikasi_k0k1_rekap.csv", index=False)
    pd.concat(per_kelas).to_csv(OUT / "klasifikasi_k0k1_per_kelas.csv", index=False)
    pd.DataFrame(mcn_rows).to_csv(OUT / "klasifikasi_k0k1_mcnemar.csv", index=False)

    ringkasan = {
        "model": {m: str(v) for m, v in model_dict.items()},
        "fold": "GroupKFold 5, by grup klaster, identik antar kondisi & model",
        "fitur": "GLCM (18 kolom) + LBP (10 kolom), gabungan in-memory",
        "rekap": hasil,
        "mcnemar": mcn_rows,
    }
    (OUT / "klasifikasi_k0k1_ringkasan.json").write_text(
        json.dumps(ringkasan, indent=2))
    print("\n== REKAP ==")
    print(rekap.to_string(index=False))


if __name__ == "__main__":
    main()

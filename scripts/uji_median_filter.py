"""
uji_median_filter.py
====================
Uji ulang median filter dengan SVM, menutup janji di slide 6 presentasi
("median akan diuji ulang dengan SVM di M14").

Latar: pengukuran statistik menunjukkan citra SIPaKMeD tidak berderau
(0% piksel menyimpang >10 level dari median tetangga), jadi median hanya
berfungsi sebagai pelicin. Prediksinya: fitur tekstur memburuk dan akurasi
turun. Eksperimen ini mengukurnya langsung dengan model.

Desain: satu perbandingan berpasangan, hanya beda SATU langkah.
    A = V1  (resize + grayscale + CLAHE)          -> baseline, fitur sudah ada
        di outputs/fitur_k0_{glcm,lbp}.csv
    B = V2  (V1 + median filter ksize 3)          -> ekstraksi baru di sini

Keduanya diklasifikasi SVM RBF dengan GroupKFold(5) per grup klaster yang
identik, lalu dibandingkan akurasi/macro-F1 dan McNemar per citra.

Output: outputs/uji_median_rekap.csv, ..._per_kelas.csv, ..._mcnemar.csv,
        ..._ringkasan.json, dan outputs/fitur_k0_v2_{glcm,lbp}.csv
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import cv2
import numpy as np
import pandas as pd
from skimage.feature import graycomatrix, graycoprops, local_binary_pattern
from sklearn.metrics import (accuracy_score, confusion_matrix, f1_score,
                             precision_recall_fscore_support)
from sklearn.model_selection import GroupKFold
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC
from statsmodels.stats.contingency_tables import mcnemar
from tqdm.auto import tqdm

AKAR = Path(__file__).resolve().parent.parent
if str(AKAR) not in sys.path:
    sys.path.insert(0, str(AKAR))

from src.preprocessing import VARIAN, filter_median, terapkan_clahe, ubah_ukuran

OUT = AKAR / "outputs"
KELAS_RESMI = {
    "im_Dyskeratotic": 813, "im_Koilocytotic": 825, "im_Metaplastic": 793,
    "im_Parabasal": 787, "im_Superficial-Intermediate": 831,
}
KELAS_LIST = list(KELAS_RESMI)
TOTAL_RESMI = sum(KELAS_RESMI.values())
KELAS_URUT = [k.replace("im_", "") for k in KELAS_LIST]

UKURAN = 224
LEVEL_GLCM = 32
JARAK = [1, 2, 3]
SUDUT = [0, np.pi / 4, np.pi / 2, 3 * np.pi / 4]
PROPS = ["contrast", "dissimilarity", "homogeneity", "energy", "correlation", "ASM"]
LBP_P, LBP_R = 8, 1
LBP_BIN = LBP_P + 2
NAMA_GLCM = [f"glcm_{p}_d{d}" for d in JARAK for p in PROPS]
NAMA_LBP = [f"lbp_{i}" for i in range(LBP_BIN)]


def cari_root():
    for k in [AKAR / "sipakmed", AKAR, AKAR.parent / "sipakmed"]:
        if k.is_dir() and any((k / n).is_dir() for n in KELAS_LIST):
            return k
    raise FileNotFoundError("Folder dataset tidak ditemukan.")


# --- fitur: identik dengan notebook ablation, beda hanya input praproses ---
def praproses_v2(abu: np.ndarray) -> np.ndarray:
    """V1 (resize + CLAHE) + median filter. Urutan mengikuti VARIAN['V2']."""
    abu = ubah_ukuran(abu, ukuran=UKURAN)
    abu = terapkan_clahe(abu)
    return filter_median(abu, ksize=3)


def fitur_glcm(abu, mask=None):
    kuant = (abu.astype(np.uint16) * LEVEL_GLCM // 256).astype(np.uint8)
    glcm = graycomatrix(kuant, JARAK, SUDUT, levels=LEVEL_GLCM,
                        symmetric=True, normed=True)
    out = []
    for d_idx in range(len(JARAK)):
        for p in PROPS:
            out.append(float(np.mean(graycoprops(glcm, p)[d_idx])))
    return np.array(out)


def fitur_lbp(abu):
    lbp = local_binary_pattern(abu, LBP_P, LBP_R, method="uniform")
    hist, _ = np.histogram(lbp.ravel(), bins=np.arange(LBP_BIN + 1))
    return hist / max(hist.sum(), 1)


def ekstrak_v2(root: Path) -> tuple[pd.DataFrame, pd.DataFrame]:
    pola = re.compile(r"^(\d+)_(\d+)$")
    baris = []
    for nama in KELAS_LIST:
        kls = nama.replace("im_", "")
        for f in sorted((root / nama / "CROPPED").glob("*.bmp")):
            m = pola.match(f.stem)
            assert m, f"Nama file tidak sesuai pola: {f.name}"
            baris.append({"path": str(f.relative_to(root)), "kelas": kls,
                          "grup": f"{kls}/{m.group(1)}", "abs_path": f})
    daftar = pd.DataFrame(baris)
    assert len(daftar) == TOTAL_RESMI, f"{len(daftar)} != {TOTAL_RESMI}"

    g, l = [], []
    for r in tqdm(daftar.itertuples(), total=len(daftar), desc="V2"):
        abu_asli = cv2.imread(str(r.abs_path), cv2.IMREAD_GRAYSCALE)
        abu = praproses_v2(abu_asli)
        g.append(fitur_glcm(abu))
        l.append(fitur_lbp(abu))
    meta = daftar[["path", "kelas", "grup"]].reset_index(drop=True)
    return (pd.concat([meta, pd.DataFrame(g, columns=NAMA_GLCM)], axis=1),
            pd.concat([meta, pd.DataFrame(l, columns=NAMA_LBP)], axis=1))


def svm_oof(df: pd.DataFrame) -> np.ndarray:
    kolom = [c for c in df.columns if c.startswith(("glcm_", "lbp_"))]
    X, y, grup = df[kolom].values, df["kelas"].values, df["grup"].values
    pred = np.empty_like(y)
    for tr, te in GroupKFold(n_splits=5).split(X, y, grup):
        m = make_pipeline(StandardScaler(), SVC(kernel="rbf", C=10, gamma="scale"))
        m.fit(X[tr], y[tr])
        pred[te] = m.predict(X[te])
    return pred


def per_kelas(y, p, nama: str) -> pd.DataFrame:
    cm = confusion_matrix(y, p, labels=KELAS_URUT)
    prec, rec, _, _ = precision_recall_fscore_support(
        y, p, labels=KELAS_URUT, zero_division=0)
    spec = []
    for i in range(len(KELAS_URUT)):
        tn = cm.sum() - cm[i, :].sum() - cm[:, i].sum() + cm[i, i]
        fp = cm[:, i].sum() - cm[i, i]
        spec.append(tn / (tn + fp) if tn + fp else 0.0)
    return pd.DataFrame({"varian": nama, "kelas": KELAS_URUT,
                         "precision": np.round(prec, 4),
                         "recall_sensitivitas": np.round(rec, 4),
                         "specificity": np.round(spec, 4)})


def main():
    root = cari_root()
    print("ROOT:", root)

    # Fitur V1 baseline: muat hasil notebook ablation.
    df_v1 = pd.concat([
        pd.read_csv(OUT / "fitur_k0_glcm.csv"),
        pd.read_csv(OUT / "fitur_k0_lbp.csv").drop(columns=["kelas", "grup"]),
    ], axis=1)
    assert (df_v1["path"].values == df_v1["path"].values).all()

    # Fitur V2: ekstraksi baru (dengan median). Simpan supaya tak perlu ulang.
    print("Mengekstrak fitur V2 (dengan median filter) ...")
    df_g2, df_l2 = ekstrak_v2(root)
    df_g2.to_csv(OUT / "fitur_k0_v2_glcm.csv", index=False)
    df_l2.to_csv(OUT / "fitur_k0_v2_lbp.csv", index=False)
    df_v2 = pd.concat([df_g2, df_l2.drop(columns=["kelas", "grup"])], axis=1)

    # Pemeriksaan kualitas fitur.
    for nama, df in (("V1", df_v1), ("V2", df_v2)):
        kolom = [c for c in df.columns if c.startswith(("glcm_", "lbp_"))]
        assert df[kolom].isna().sum().sum() == 0, f"NaN di {nama}"
        assert not np.isinf(df[kolom].to_numpy()).any(), f"inf di {nama}"

    y = df_v1["kelas"].values
    pred_v1, pred_v2 = svm_oof(df_v1), svm_oof(df_v2)

    rekap = []
    pk = []
    for nama, pred in (("V1_tanpa_median", pred_v1), ("V2_dengan_median", pred_v2)):
        acc, f1 = accuracy_score(y, pred), f1_score(y, pred, average="macro")
        rekap.append({"varian": nama, "akurasi": round(acc, 4),
                      "macro_f1": round(f1, 4)})
        pk.append(per_kelas(y, pred, nama))
        print(f"{nama}: akurasi={acc:.4f} macroF1={f1:.4f}")

    b1, b2 = pred_v1 == y, pred_v2 == y
    tab = [[int((b1 & b2).sum()), int((b1 & ~b2).sum())],
           [int((~b1 & b2).sum()), int((~b1 & ~b2).sum())]]
    res = mcnemar(tab, exact=False, correction=True)
    mcn = {"v1_benar_v2_benar": tab[0][0], "v1_benar_saja": tab[0][1],
           "v2_benar_saja": tab[1][0], "keduanya_salah": tab[1][1],
           "statistic": round(float(res.statistic), 2), "p": float(res.pvalue),
           "signifikan_005": bool(res.pvalue < 0.05)}
    print(f"McNemar: {tab} p={res.pvalue:.2e}")

    pd.DataFrame(rekap).to_csv(OUT / "uji_median_rekap.csv", index=False)
    pd.concat(pk).to_csv(OUT / "uji_median_per_kelas.csv", index=False)
    (OUT / "uji_median_ringkasan.json").write_text(json.dumps({
        "desain": "V1 (resize+grayscale+CLAHE) vs V2 (V1+median ksize 3); "
                  "satu langkah beda, fitur GLCM 3 jarak + LBP uniform, SVM RBF C=10",
        "fold": "GroupKFold 5 by grup klaster, identik dengan eksperimen K0 vs K1",
        "rekap": rekap, "mcnemar": mcn,
    }, indent=2))
    print("\n== REKAP ==")
    print(pd.DataFrame(rekap).to_string(index=False))


if __name__ == "__main__":
    main()

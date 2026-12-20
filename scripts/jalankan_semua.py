"""
jalankan_semua.py — orkestrator tahap M15-M16
=============================================
Satu perintah untuk menjalankan seluruh pipeline klasifikasi, dengan
checkpointing otomatis: tahap yang outputnya sudah ada dilewati, jadi
runtime Colab yang reset tidak memaksa kerja mahal diulang.

Pemakaian:
    python scripts/jalankan_semua.py              # semua tahap otomatis
    python scripts/jalankan_semua.py klasifikasi  # tahap tertentu saja
    python scripts/jalankan_semua.py tuning --paksa  # ulang walau sudah ada

Tahap dan kebutuhannya:
    klasifikasi : butuh outputs/fitur_k{0,1}_{glcm,lbp}.csv (ikut repo)
                  -> klasifikasi_k0k1.py (SVM & kNN K0 vs K1, McNemar)
    median      : butuh dataset di sipakmed/ -> uji_median_filter.py
    tuning      : butuh outputs/fitur_k0_*.csv -> tuning_svm.py
    final       : butuh dataset -> latih_final.py (model untuk demo)
    demo        : butuh model + citra -> demo.py <path>
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

AKAR = Path(__file__).resolve().parent.parent

# Urutan tetap: klasifikasi & tuning bisa jalan tanpa dataset karena fitur
# sudah tersimpan; median & final butuh citra asli.
TAHAP = {
    "klasifikasi": (["outputs/klasifikasi_k0k1_ringkasan.json"],
                    ["scripts", "klasifikasi_k0k1.py"], []),
    "median": (["outputs/uji_median_ringkasan.json"],
               ["scripts", "uji_median_filter.py"], []),
    "tuning": (["outputs/tuning_svm_verifikasi.json"],
               ["scripts", "tuning_svm.py"], []),
    "final": (["outputs/model_final_meta.json", "outputs/model_final.joblib"],
              ["scripts", "latih_final.py"], []),
}
DEMO = "demo"


def selesai(nama: str) -> bool:
    keluaran, _, _ = TAHAP[nama]
    return all((AKAR / f).exists() for f in keluaran)


def jalankan(nama: str, paksa: bool) -> int:
    if nama != DEMO and selesai(nama) and not paksa:
        print(f"[skip] {nama}: keluaran sudah ada ({TAHAP[nama][0]})")
        return 0
    skrip = TAHAP[nama][1]
    cmd = [sys.executable, str(AKAR / Path(*skrip))] + TAHAP[nama][2]
    print(f"[jalan] {nama}: {' '.join(skrip)}")
    kode = subprocess.call(cmd, cwd=AKAR)
    if kode != 0:
        sys.exit(f"Tahap {nama} gagal (exit {kode}). Hentikan pipeline.")
    return kode


def main():
    args = [a for a in sys.argv[1:] if a != "--paksa"]
    paksa = "--paksa" in sys.argv
    if not args or args[0] == "semua":
        urutan = ["klasifikasi", "median", "tuning", "final"]
    else:
        urutan = args
        for a in urutan:
            if a != DEMO and a not in TAHAP:
                sys.exit(f"Tahap tak dikenal: {a}. Pilihan: {list(TAHAP)} | {DEMO} | semua")

    # Demo memerlukan model; kalau model belum ada dan final belum selesai,
    # jalankan final dulu secara otomatis.
    if DEMO in urutan and not (AKAR / "outputs/model_final.joblib").exists():
        urutan = ["final"] + [u for u in urutan if u != DEMO]

    print(f"Tahap: {' -> '.join(urutan)} (paksa={paksa})\n")
    for nama in urutan:
        if nama == DEMO:
            if len(args) < 2:
                sys.exit(f"Pemakaian demo: {sys.argv[0]} demo <citra|folder>")
            kode = subprocess.call(
                [sys.executable, str(AKAR / "scripts" / "demo.py"), args[1]],
                cwd=AKAR)
            sys.exit(kode)
        jalankan(nama, paksa)
    print("\nPipeline selesai.")


if __name__ == "__main__":
    main()

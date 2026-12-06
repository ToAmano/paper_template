#!/bin/bash
# 【役割】fig03 のデータを原本（data/raw/）から作る（2026-12-06）。図（zfs_supercell_convergence.tex）はここで作った CSV だけを読む。
#   1. 研究用のリポジトリ（Research-SpinPhonon）の tools/extract_pyzfs.py で、全部の pyzfs.out を 1 つの CSV に
#      -> data/zfs_supercell_convergence.csv（テンソル、固有値、主軸、D、E、擬ポテンシャル、カットオフ、原子数、元のファイル）
#   2. pgfplots が読みやすいように系列ごとの小さい CSV に分ける -> data/series_*.csv（列：n_cell nat D_MHz absE_MHz、|E| = |Dx − Dy| / 2）
#   3. 使ったスクリプトの版（研究用のリポジトリの commit とスクリプトの sha256）を data/PROVENANCE.txt に
#   使い方（fig03/ で）: bash make_data.sh   （RESEARCH = 研究用のリポジトリの場所、PY = numpy の入った python）
#   その後: tectonic zfs_supercell_convergence.tex
set -e
cd "$(dirname "$0")"
RESEARCH=${RESEARCH:-$(cd ../../../.. && pwd)/Research-SpinPhonon}
PY=${PY:-/Users/amano/anaconda3/envs/ase/bin/python}
EX=$RESEARCH/tools/extract_pyzfs.py
[ -f "$EX" ] || { echo "not found: $EX (set RESEARCH=...)"; exit 1; }
bash fetch_raw.sh > /dev/null || { echo "raw data do not match data/MANIFEST.tsv (bash fetch_raw.sh で確かめる)"; exit 1; }
"$PY" "$EX" data/raw -o data/zfs_supercell_convergence.csv
"$PY" - <<'EOF'
import csv
rows = list(csv.DictReader(open("data/zfs_supercell_convergence.csv")))
def series(name, cond):
    rs = sorted((r for r in rows if cond(r)), key=lambda r: int(r["n_cell"]))
    with open(f"data/series_{name}.csv", "w") as fo:
        fo.write("n_cell,nat,D_MHz,absE_MHz\n")
        for r in rs:
            # |E| は pyzfs の "Scalar ... E =" が 0.01 MHz で丸めているので、全桁の Dx, Dy から |Dx - Dy| / 2
            fo.write(f"{r['n_cell']},{r['nat']},{float(r['D_MHz']):.3f},{abs(float(r['Dx_MHz']) - float(r['Dy_MHz'])) / 2:.6f}\n")
    print(f"data/series_{name}.csv: {len(rs)} rows")
# NC：pyzfs の --ae は NC では効かない（333 で同じ値）ので、--ae False の行だけ
series("nc", lambda r: r["pseudo_type"] == "NC" and r["pyzfs_ae"] != "True")
series("paw_ecut80", lambda r: r["pseudo_type"] == "PAW" and float(r["ecutwfc_Ry"]) == 80)
series("paw_ecut100", lambda r: r["pseudo_type"] == "PAW" and float(r["ecutwfc_Ry"]) == 100)
EOF
{
  echo "made by fig03/make_data.sh on $(date '+%Y-%m-%d %H:%M')"
  echo "extract_pyzfs.py: $EX"
  echo "  sha256 $(shasum -a 256 "$EX" | cut -d' ' -f1)"
  echo "  Research-SpinPhonon commit $(git -C "$RESEARCH" rev-parse HEAD 2>/dev/null)$(git -C "$RESEARCH" diff --quiet HEAD -- tools/extract_pyzfs.py 2>/dev/null || echo ' (extract_pyzfs.py has uncommitted changes)')"
  echo "raw data: data/MANIFEST.tsv (checked by fetch_raw.sh)"
} > data/PROVENANCE.txt
cat data/PROVENANCE.txt

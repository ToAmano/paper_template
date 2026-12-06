# fig03：ZFS のスーパーセルの収束（NC・PAW）

| ファイル | 中身 |
|---|---|
| `zfs_supercell_convergence.tex` → `.pdf` | 図の雛形（pgfplots）。(a) D、(b) \|E\| = \|Dx − Dy\|/2。`data/series_*.csv` だけを読む |
| `make_data.sh` | 原本 → CSV。研究用のリポジトリの `tools/extract_pyzfs.py` を呼び、使った版を `data/PROVENANCE.txt` に書く |
| `fetch_raw.sh` | 原本の sha256 を `data/MANIFEST.tsv` と照合（`--fetch` で ohtaka2 から取り直す） |
| `data/raw/<擬ポテンシャル>_<n>n<n>_supercell[_ecut]/` | 原本：`pyzfs.out`、QE の入力（`*.in`）、投入スクリプト（`run*.sh`） |
| `data/MANIFEST.tsv` | 原本ごとの出どころ（ホスト:パス）、sha256、大きさ、取ってきた日 |
| `data/zfs_supercell_convergence.csv` | 全部の結果（テンソル 6 成分、固有値、主軸と [111] の角度、D、E、擬ポテンシャル、カットオフ、原子数） |

作り直し：`bash make_data.sh && tectonic zfs_supercell_convergence.tex`

注意
- 2×2×2（62 原子）は軸対称が崩れている（主軸が [111] から 34°、E = 459 MHz、D < 0）。(a) では範囲の外で注記だけ。
- PAW は 4×4×4 だけ（ecut 80・100 Ry）。2×2×2・3×3×3 の PAW を足すときは、`data/raw/paw_222_supercell/` のように置いて `MANIFEST.tsv` に行を足し、`make_data.sh` の系列を直す。
- 既存の `fig03.tex`・`zfs_convergence.tex` は誘電関数の例のまま（触っていない）。

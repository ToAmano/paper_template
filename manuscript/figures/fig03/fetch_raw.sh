#!/bin/bash
# 【役割】fig03（ZFS のスーパーセルの収束）の原本を、data/MANIFEST.tsv の source から取り直して sha256 を照合する（2026-12-06）。
#   使い方（fig03/ で）: bash fetch_raw.sh          -> 照合だけ（手元の原本の sha256 が MANIFEST と一致するか）
#                        bash fetch_raw.sh --fetch  -> source から scp で取り直してから照合（ohtaka2 への ssh が要る）
#   一致しない行があれば終了コード 1。原本を差し替えたら MANIFEST の sha256 と fetched の日付も直すこと。
cd "$(dirname "$0")/data" || exit 1
bad=0
while IFS=$'\t' read -r local src sha bytes fetched; do
  case "$local" in '#'* | local | '') continue ;; esac
  if [ "$1" = "--fetch" ]; then
    mkdir -p "$(dirname "$local")"
    scp -q "$src" "$local" || { echo "FETCH FAILED  $local <- $src"; bad=1; continue; }
  fi
  got=$(shasum -a 256 "$local" 2>/dev/null | cut -d' ' -f1)
  if [ "$got" = "$sha" ]; then echo "ok        $local"; else echo "MISMATCH  $local"; bad=1; fi
done < MANIFEST.tsv
exit $bad

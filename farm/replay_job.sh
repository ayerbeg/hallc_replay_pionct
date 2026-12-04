#!/bin/bash
# One pion CT coincidence replay (one run). This is what each farm job runs; you can also run it by hand on ifarm to test.
#   bash <replay>/farm/replay_job.sh RUN NEVENTS OUTDIR [RAWDIR]
# RAWDIR: folder with pionct_production_RUN.dat.N (default <replay>/raw, a link to the /cache raw folder).
# The raw files must already be on /cache (jcache get on ifarm beforehand; never jcache inside a job).
# Runs in a temporary folder on the node's local disk. At the end it copies the ROOT file, the reports and the log to
#   OUTDIR/ROOTfiles, OUTDIR/REPORT_OUTPUT, OUTDIR/logs     (OUTDIR on /volatile, not /work)
set -uo pipefail
RUN=${1:?usage: replay_job.sh RUN NEVENTS OUTDIR [RAWDIR]}; NEV=${2:?}; OUT=${3:?}
REPLAY=$(cd "$(dirname "$0")/.." && pwd)
RAW=${4:-$REPLAY/raw}
[ -f "$REPLAY/farm/env.sh" ] && source "$REPLAY/farm/env.sh"
echo "run $RUN, $NEV events, $(hostname), $(date)"
echo "replay $REPLAY @ $(git -C "$REPLAY" rev-parse --short HEAD 2>/dev/null) ($(git -C "$REPLAY" branch --show-current 2>/dev/null))"
command -v hcana || { echo "ERROR: hcana not found (edit farm/env.sh)"; exit 2; }

W=$(mktemp -d "${SLURM_TMPDIR:-${TMPDIR:-/tmp}}/pionct_${RUN}_XXXX") || exit 1
trap 'rm -rf "$W"' EXIT
for e in "$REPLAY"/*; do
    case $(basename "$e") in raw|cache|ROOTfiles|REPORT_OUTPUT|HISTOGRAMS|farm) ;; *) ln -s "$e" "$W/" ;; esac
done
mkdir -p "$W/ROOTfiles" "$W/REPORT_OUTPUT/COIN/PRODUCTION" "$W/raw"
n=0
for f in "$RAW"/pionct_production_${RUN}.dat.*; do [ -e "$f" ] && ln -sf "$(readlink -f "$f")" "$W/raw/" && n=$((n+1)); done
[ $n -gt 0 ] || { echo "ERROR: no $RAW/pionct_production_${RUN}.dat.* (on /cache? jcache get it first)"; exit 3; }
ls -lL "$W"/raw/

cd "$W"
log=replay_${RUN}_${NEV}.log
/usr/bin/time -v hcana -l -b -q "SCRIPTS/COIN/PRODUCTION/replay_production_coin_hElec_pProt.C(${RUN},${NEV})" > "$log" 2>&1
root=ROOTfiles/coin_replay_production_${RUN}_${NEV}.root
grep -E "Maximum resident|Elapsed" "$log"
mkdir -p "$OUT/ROOTfiles" "$OUT/REPORT_OUTPUT" "$OUT/logs"
cp "$log" "$OUT/logs/"
[ -s "$root" ] || { echo "FAILED: no $root"; tail -20 "$log"; exit 4; }
cp "$root" "$OUT/ROOTfiles/" && cp REPORT_OUTPUT/COIN/PRODUCTION/*_${RUN}_${NEV}.report "$OUT/REPORT_OUTPUT/" || exit 5
touch "$OUT/logs/replay_${RUN}_${NEV}.ok"
echo "OK: $OUT/$root ($(du -h "$root" | cut -f1)), $(date)"

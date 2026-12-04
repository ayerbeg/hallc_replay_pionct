#!/bin/bash
# Pion CT coincidence replay on the JLab farm: one Slurm array task = one run.
# Run it from the top of the replay (hallc_replay_pionct, branch pionct2026). Before that:
#   - hcana must be in PATH (the job inherits your environment at submission)
#   - raw -> the folder with pionct_production_<run>.dat.N (e.g. /cache/hallc/...; the files must be on disk)
#   - ROOTfiles, REPORT_OUTPUT -> your output area (e.g. /volatile/...)
#   - mkdir -p /farm_out/$USER/pionct_replay
# Submit:
#   sbatch --array=1-$(grep -cv '^#' farm/runs_test.txt) farm/replay.slurm farm/runs_test.txt 50000
#   arguments: RUNLIST [NEVENTS, default -1 = all]
#SBATCH --job-name=pionct_replay
#SBATCH --account=hallc
#SBATCH --partition=production
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=04:00:00
#SBATCH --gres=disk=1G
#SBATCH --output=/farm_out/%u/pionct_replay/%x_%A_%a.out
set -uo pipefail
RUNLIST=${1:?usage: sbatch --array=1-N farm/replay.slurm RUNLIST [NEVENTS]}
NEV=${2:--1}
TASK=${SLURM_ARRAY_TASK_ID:?not an array job}
run=$(grep -v '^#' "$RUNLIST" | sed -n "${TASK}p" | awk '{print $1}')
[ -n "$run" ] || { echo "no run at line $TASK of $RUNLIST"; exit 1; }

echo "run $run, $NEV events, on $(hostname), $(date)"
echo "replay: $(pwd), $(git rev-parse --short HEAD 2>/dev/null) on $(git branch --show-current 2>/dev/null)"
command -v hcana || { echo "ERROR: hcana not in PATH"; exit 2; }
ls -l raw/pionct_production_${run}.dat.* || { echo "ERROR: no raw file for $run in raw/"; exit 3; }

mkdir -p farm/logs
log=farm/logs/replay_${run}_${NEV}.log
hcana -l -b -q "SCRIPTS/COIN/PRODUCTION/replay_production_coin_hElec_pProt.C(${run},${NEV})" > "$log" 2>&1
out=ROOTfiles/coin_replay_production_${run}_${NEV}.root
if [ -s "$out" ]; then
    touch farm/logs/replay_${run}_${NEV}.ok; echo "OK: $out ($(du -h "$out" | cut -f1)), $(date)"
else
    echo "FAILED: no $out; see $log"; tail -20 "$log"; exit 4
fi

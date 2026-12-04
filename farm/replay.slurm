#!/bin/bash
# Pion CT replay on the farm, one array task = one run of RUNLIST (lines starting with '#' are ignored).
# From the replay folder on ifarm (outputs go to OUTDIR, on /volatile; job stdout to /farm_out/$USER/):
#   mkdir -p /farm_out/$USER/pionct_replay
#   sbatch --array=1-$(grep -cv '^#' farm/runs_test.txt) farm/replay.slurm farm/runs_test.txt 50000 /volatile/.../pionct_replay/test1
# Arguments: RUNLIST NEVENTS(-1 = all) OUTDIR [RAWDIR, default raw/ = link to the /cache raw folder]
# Quick test: add  --partition=priority  (4 h max) to the sbatch line.
#SBATCH --job-name=pionct_replay
#SBATCH --account=hallc
#SBATCH --partition=production
#SBATCH --constraint=el9
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=04:00:00
#SBATCH --gres=disk=2G
#SBATCH --output=/farm_out/%u/pionct_replay/%x_%A_%a.out
LIST=${1:?RUNLIST}; NEV=${2:?NEVENTS}; OUT=${3:?OUTDIR}
RUN=$(grep -v '^#' "$LIST" | sed -n "${SLURM_ARRAY_TASK_ID}p" | awk '{print $1}')
[ -n "$RUN" ] || { echo "no run at line $SLURM_ARRAY_TASK_ID of $LIST"; exit 1; }
exec bash farm/replay_job.sh "$RUN" "$NEV" "$OUT" ${4:-}

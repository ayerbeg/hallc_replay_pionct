# Pion CT 2026 replay (branch `pionct2026`)

Hall C replay for the pion Color Transparency experiment (E12-06-107, runs 29003–29099), electron in the HMS,
pion in the SHMS. This branch is the reference replay: all calibrations used in the analysis are here.
The changes with respect to the online (cdaq) replay are listed in [PIONCT_CHANGES.md](PIONCT_CHANGES.md).

## Get it

    git clone -b pionct2026 https://github.com/ayerbeg/hallc_replay_pionct.git

## Requirements

* hcana 1.5 (commit fcef8e2, Podd 1.7.19), the version used online. `farm/build_hcana.sh` builds an identical copy
  on ifarm; `farm/env.sh` sets up the environment (`source farm/env.sh`).
* The raw CODA files `pionct_production_RUN.dat.N`, in `raw/` (a link to the raw-data folder).

## Run

One run, interactively:

    hcana -l -b -q 'SCRIPTS/COIN/PRODUCTION/replay_production_coin_hElec_pProt.C(29006,-1)'

On the farm (Slurm array, one task per run, output to /volatile): see the header of `farm/replay.slurm`.

## How the calibrations are selected

The replay script loads `DBASE/COIN/standard.database` for the run number. For runs ≥ 29003 it selects
`DBASE/COIN/general_pionct2026.param`, which includes the detector parameters (DC, hodoscopes, reference times).
The HMS calorimeter gains are selected directly in `standard.database`, by run range (one set per HMS setting).
The pion CT calibration parameters are in the `PIONCT2026/` folders under `PARAM/HMS/CAL`, `PARAM/HMS/HODO` and
`PARAM/SHMS/HODO`. Each parameter file starts with a header giving author, date, data and method.

## Reproducibility

A replay of the same run with this branch and hcana 1.5 gives the same results within computing differences.
Checked on run 29006 (hcana 1.5, desktop build with ROOT 6.40 vs farm build with ROOT 6.36): 944 of the 946 tree
variables agree to 1e-6; 74 of them differ in the last digits (relative difference ≤ 3e-14, compiler/library effect).
The other two (`P.cal.nclusttrack`, `H.cal.eprtracknorm`) change in a few events even between two replays on the same
machine, because hcana orders calorimeter hits by memory address.

# Changes in branch `pionct2026` with respect to the online replay

Base: JeffersonLab/hallc_replay_pionct (`main`), plus the uncommitted and untracked changes of the cdaq working copy
(imported 2026-12-04). All changes below by C. Ayerbe (with Claude, Anthropic AI agent). Calibration reports available on request.

| Date | What | Files |
|---|---|---|
| 2026-12-04 | cdaq working copy imported as is: online DC, hodoscope and reference-time calibrations from run 29011 | many |
| 2026-12-04 | Beam energy set to 10.678 GeV for runs 29017–29038, 29042, 29049 (still 10.6/10.7); SHMS central momentum typo 5.1117825032 → 5.111 (runs 29003–29016) | `DBASE/COIN/standard.kinematics` |
| 2026-12-04 | Two syntax errors in cdaq calibration files fixed | `PARAM/HMS/HODO/hhodo_TWcalib_{29011,pionct}.param`, `PARAM/SHMS/CAL/pcal_cuts.param` |
| 2026-12-04 | Runs ≥ 29003 use `general_pionct2026.param` | `DBASE/COIN/standard.database` |
| 2026-12-04/05 | Farm scripts: Slurm replay, hcana 1.5 build, environment | `farm/` |
| 2026-12-09 | HMS hodoscope timing recalibrated on run 29006, fADC time walk (`htofusinginvadc` 1 → 0); replaces the online run-29011 parameters | `PARAM/HMS/HODO/PIONCT2026/hhodo_{TW,Vp}calib_pionct.param`, `hhodo_cuts.param`, `general_pionct2026.param` |
| 2026-12-09 | Typo `hodo_PosAdcTimeWindowMin` → `hhodo_PosAdcTimeWindowMin` (the HMS + PMT window minimum was not read and stayed at −1000) | `PARAM/HMS/HODO/hhodo_cuts.param` |
| 2026-12-10 | SHMS hodoscope timing recalibrated on run 29006 with pions (`ptofusinginvadc` 1 → 0); replaces the online run-29011 parameters | `PARAM/SHMS/HODO/PIONCT2026/phodo_{TW,Vp}calib_pionct.param`, `phodo_cuts.param`, `general_pionct2026.param` |
| 2026-12-10 | HMS calorimeter gains, one set per HMS setting (LH2+LD2 combined): runs 29003–29038 (5.371 GeV/c), 29039–29065 (3.772), 29066–29099 (2.707); replace the R-SIDIS gains | `PARAM/HMS/CAL/PIONCT2026/hcal_calib_*_pionct.param`, `standard.database` |

## Validation (summary)

* HMS hodoscope, 11 independent runs (all 3 HMS settings; LH2, LD2, C, Cu): β peak 1.001–1.003, width 0.025, β = 0 in < 0.07 % of events.
* SHMS hodoscope, 12 runs: β peak 0.985–0.995, width 0.045, β = 0 in 2–7 % (online flag 1 parameters: 29–39 %).
  Plane 2y is late by 0.05–0.11 ns (β low by up to 1.2 %); not corrected.
* HMS calorimeter: electron E/p peak 1.001–1.002 on events not used in the fit. With this branch, LH2 runs 29006, 29040,
  29073 give 1.002, 1.004, 1.007 (LH2 runs sit 0.2–0.7 % above LD2 with fixed gains).

## Not changed

* DC and reference-time calibrations: online, run 29011 (another expert).
* SHMS calorimeter: R-SIDIS gains (`PARAM/SHMS/CAL/RSIDIS_PHASEII/pcal_calib_5p154gev_5pass.param`); not recalibrated for pion CT.
* Calibration macros in `CALIBRATION/hms_hodo_calib` and `shms_hodo_calib`: the histogram-range and number-format bugs
  found during the hodoscope calibration are not fixed here (they affect producing new parameters, not the replay).
* Runs ≥ 29100 keep the R-SIDIS HMS calorimeter gains.

# Files that differ from the online replay

Files of branch `pionct2026` that differ from the online replay on cdaq (as of 2026-12-04) in a way that matters for
the analysis. Comment lines, parameter-file headers, documentation and `farm/` scripts are not listed.
C. Ayerbe, with Claude (Anthropic AI agent), 2026-12-10.

## Existing files that were changed

| File | Change |
|---|---|
| `DBASE/COIN/standard.database` | Added `29003-99999: g_ctp_parm_filename = "DBASE/COIN/general_pionct2026.param"`. In the cdaq copy this file existed but was not selected: runs ≥ 29003 got the R-SIDIS `general_rsidis_phaseII.param`. |
| | Added HMS calorimeter gains by run range (`g_ctp_hcal_calib_filename`): 29003–29038 → `PARAM/HMS/CAL/PIONCT2026/hcal_calib_5p371gev_pionct.param`; 29039–29065 → `..._3p772gev_pionct.param`; 29066–29099 → `..._2p707gev_pionct.param`. Before: R-SIDIS `hcal_calib_5p343gev_5pass.param`. |
| `DBASE/COIN/standard.kinematics` | `gpbeam = 10.6000` → `10.678` in the 22 blocks of runs 29017–29038, 29042, 29049. `ppcentral = 5.1117825032` → `5.111` in the 4 blocks of runs 29003–29016. |
| `DBASE/COIN/general_pionct2026.param` | The four hodoscope includes point to `PARAM/{HMS,SHMS}/HODO/PIONCT2026/{h,p}hodo_{TW,Vp}calib_pionct.param` instead of the online run-29011 `PARAM/{HMS,SHMS}/HODO/{h,p}hodo_{TW,Vp}calib_pionct.param`. |
| `PARAM/HMS/HODO/hhodo_cuts.param` | `htofusinginvadc=1` → `0`. Typo `hodo_PosAdcTimeWindowMin` → `hhodo_PosAdcTimeWindowMin` (with the wrong name it was not read; the + PMT window minimum stayed at −1000 ns). |
| `PARAM/SHMS/HODO/phodo_cuts.param` | `ptofusinginvadc=1` → `0`. Stray line `~` removed. |
| `PARAM/HMS/HODO/hhodo_TWcalib_29011.param`, `PARAM/HMS/HODO/hhodo_TWcalib_pionct.param` | Syntax error `hTDC_threshold=120.000000.` → `120.` (no longer included, kept). |
| `PARAM/SHMS/CAL/pcal_cuts.param` | Stray line `~` removed. |

## New files

| File | Content |
|---|---|
| `PARAM/HMS/HODO/PIONCT2026/hhodo_TWcalib_pionct.param` | HMS hodoscope time walk (flag 0), run 29006 |
| `PARAM/HMS/HODO/PIONCT2026/hhodo_Vpcalib_pionct.param` | HMS hodoscope speeds, cable offsets, resolutions, plane offsets (flag 0), run 29006 |
| `PARAM/SHMS/HODO/PIONCT2026/phodo_TWcalib_pionct.param` | SHMS hodoscope time walk (flag 0), run 29006, pions |
| `PARAM/SHMS/HODO/PIONCT2026/phodo_Vpcalib_pionct.param` | SHMS hodoscope speeds, cable offsets, resolutions, plane offsets (flag 0), run 29006, pions |
| `PARAM/HMS/CAL/PIONCT2026/hcal_calib_5p371gev_pionct.param` | HMS calorimeter gains, 5.371 GeV/c (29006 LH2, 29010 LD2) |
| `PARAM/HMS/CAL/PIONCT2026/hcal_calib_3p772gev_pionct.param` | HMS calorimeter gains, 3.772 GeV/c (29040 LH2; 29043–29045 LD2) |
| `PARAM/HMS/CAL/PIONCT2026/hcal_calib_2p707gev_pionct.param` | HMS calorimeter gains, 2.707 GeV/c (29073 LH2; 29081, 29083, 29084, 29086 LD2) |

## Files taken from the cdaq copy

Never committed to GitHub on cdaq; included here unchanged (except the fixes above). Used by the replay:
`DBASE/COIN/general_pionct2026.param` and the online run-29011 calibrations it includes:
`PARAM/{HMS,SHMS}/DC/{h,p}dc_calib_pionct.param`, `PARAM/{HMS,SHMS}/DC/{h,p}dc_tzero_per_wire_pionct.param`,
`PARAM/HMS/GEN/h_reftime_cut_coindaq_pionct.param`, `PARAM/SHMS/GEN/p_reftime_cut_pionct.param`.

## To use these calibrations in another replay

Copy the three `PIONCT2026` folders, apply the changes above to `standard.database`, `general_pionct2026.param`,
`hhodo_cuts.param` and `phodo_cuts.param`, and use hcana 1.5. The kinematics corrections are independent of the calibrations.

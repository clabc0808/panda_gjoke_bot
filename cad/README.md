# CAD — Phase A skeleton (ready to print)

Phase A is the panda's internal frame: leg brackets, trunk shelves, head
plate. Independently verified 2026-12-05 (see
`verification-report-redesign-2026-12-05.md`); thigh/shin plates refit
and re-verified 2026-12-06 — **ready to print**.
The outer panda shells (head shell, trunk shell — the look) are later
phases and are not in this folder yet.

## Sources

OpenSCAD (2021.01 AppImage works headless; STL export with
`QT_QPA_PLATFORM=offscreen`, PNG renders with `xvfb-run -a`):

- `skeleton.scad` — full assembly (home + zero poses), reference only
- `leg-brackets.scad` — thigh/shin plates, spacers, roll_to_pitch cheeks
- `trunk-mount-plate.scad` — trunk lower/mid/upper shelves
- `head-mount-plate.scad` — head plate (K230 standoffs + ear pockets)
- `sts3215.scad` — servo model (from Feetech's vendor STEP)
- `panda-dimensions.scad` — shared dimensions

STLs are generated from these sources (the print zip in the project files
holds them). They are not committed here — the sources are the truth.

## Print list

- thigh_plate ×2, thigh_plate_in ×2, shin_plate_out ×2, shin_plate_in ×2
- cross_spacer ×4, cross_spacer_thigh ×2
- roll_to_pitch ×1, roll_to_pitch_r ×1
- head-mount-plate ×1, trunk-mid-shelf ×1, trunk-upper-shelf ×1,
  trunk-lower-shelf ×1

**Do NOT print:** thigh_link, shin_link, leg_assembly, skeleton-home,
skeleton-zero (reference only). **Ear lugs on the head plate are DO NOT
PRINT** — the MG90S ear servos are unmeasured (skipped 2026-12-05).

The D1.0 shelf holes print undersize — ream with a 1.0 mm bit in a pin
vise. Plate pockets clear the servo's raised label part by 0.10 mm, so a
plate may seat ≤0.1 mm proud — benign.

## Documents

- `panda-cad-final-checklist-2026-11-30.md` — the corrected measurement
  checklist (supersedes the 2026-11-19 physics check: 78.65 mm links,
  70 mm hip spacing, ~390 mm head top, dynamic machine, no static margin)
- `panda-bench-measurement-sheet-2026-12-04.md` — bench measurements,
  all closed 2026-12-05 (K230, CR3520, IP2326, INA226, STS3215)
- `fold-in-log-2026-12-05.md` + `verification-report-fold-in-2026-12-05.md`
  — the fold-in, which FAILED verification (bracket plates fouled the
  servo's raised label part by up to 2.60 mm)
- `redesign-log-2026-12-05.md` + `verification-report-redesign-2026-12-05.md`
  — the bracket redesign (pocket + through-window), which PASSED
- `thigh-counterbore-log-2026-12-06.md`,
  `thigh-inboard-fix-log-2026-12-06.md`, `shin-fix-log-2026-12-06.md`,
  `thigh-plate-v2-fix-log-2026-12-06.md`,
  `thigh-window-correction-log-2026-12-06.md`,
  `thigh-strip-fix-log-2026-12-06.md`,
  `thigh-window-lengthen-log-2026-12-06.md` + matching
  `verification-report-*.md` — the Dec 6 thigh/shin fit fixes
  (counterbore, socket cutouts + M2 screws, window widened left/right
  only, corner fillet; the strip-fix slots were rejected and replaced by
  a 1 mm lengthening of the hip window at its far end only), each
  independently verified
- `fix-log-2026-12-02.md` + `verification-report-3.md` — the earlier fix
  pass (axis swap, bracket redesign, trunk layout fixes)

## Watch items (not fixed — later phases)

- Neck servos pile up ~24,314 mm³ net (Phase C orientation redesign)
- Through-range joint sweep still owed (clearances are zero-pose only)
- roll_to_pitch clearances tight (thigh-plate sweep 2.00 mm, pitch-body
  top corners 1.03 mm worst at pitch −50.7°; pitch beyond ≈ −51° touches)
- Bracket passes through the trunk side wall (Phase C must slot the wall)
- Ankle servo ∩ foot overlap ~3,654 mm³/foot (Phase D foot must cut a
  recess for the ankle servo's lower 10.11 mm + horn sweep)
- Optional: deepen plate pockets 1.6 → 1.8 mm for 0.30 mm clearance

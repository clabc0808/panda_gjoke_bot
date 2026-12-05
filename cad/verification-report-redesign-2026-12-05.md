# Verification report — panda bracket redesign (2026-12-05)

**Verdict: PASS — ready to print.**

Date: 2026-12-05 (evening). Verifier: independent second check, verify-only, no CAD files edited.
Scope: the bracket redesign (`redesign-log-2026-12-05.md`) that fixes the three blocking issues of the fold-in verification FAIL (`verification-report-fold-in-2026-12-05.md`), against the verified fix-pass baseline (`verification-report-3.md`).

**Bottom line:** all three fold-in blocking issues are fixed. The servo model now carries the true +2.60 mesa / +1.50 strips / 35.70 depth from Feetech's own STEP (re-derived independently here, not taken from the builder). The pocket + through-window clear the boss on all three plate types while preserving the 0.40 mm spline engagement, the blind horn pilots, and the 0.67 mm window-to-pilot wall. Both of the builder's deviations are accepted (adjudicated in §4). All 17 packaged STLs are mesh-identical to my own re-exports from the current sources. Minor notes only (§7).

Nothing in this report blocks printing. The ear lugs remain DO NOT PRINT (MG90S unmeasured).

---

## 1. Method (independent re-measurement, not the builder's numbers)

- Re-exported all 17 STLs from the current `.scad` sources with the OpenSCAD AppImage (`QT_QPA_PLATFORM=offscreen`) and compared every packaged STL mesh-for-mesh (triangle counts, volumes, bboxes, vertex sets). All 17 are mesh-identical to my re-exports (symdiff 0, dvol 0.00).
- Parsed Feetech's vendor STEP (`sts3215-vendor-step-20200328.stp`, 80,367 entities) with a parser written fresh for this verification (balanced-paren scanner, complex-entity handling) and measured the top-case and bottom-case Y-normal plane levels and footprints from the file itself.
- Probed the exported STLs with a ray-cast harness written fresh for this verification (ray along the plate thickness / servo Z; off-centre probes where the exact centreline hits a mesh edge — a known ray-caster artifact, also seen by the builder).
- Re-measured the ankle∩foot overlap with an OpenSCAD `intersection()` harness written fresh (left-leg home-pose chain replicated from `skeleton.scad`, ankle servo ∩ placeholder foot).
- Read the redesign log, the fold-in verification report, the fold-in log, `verification-report-3.md`, the README and the three changed `.scad` files in full. Compared the four parts that must be unchanged against the fix-pass zip (`panda-cad-phase-a-fixed-2026-12-03.zip`, extracted to `/tmp/v2zip3/`).

---

## 2. Servo model corrections — PASS

Re-derived from the vendor STEP (top case solid #9894, bbox X −35.50..9.50, Y −2.20..7.50, Z −12.25..12.25; shaft at X −25.50):

| Feature | STEP level (Y) | Height above main face | CAD value |
|---|---|---|---|
| Main top face | +4.90 | 0 (reference) | Z 0 ✓ |
| Side strips (X −19.27..8.66, Z ±6.96..±11.38) | +6.40 | **+1.50** | +1.50 ✓ |
| Smaller rectangle inside mesa (16×11) | +7.35 | +2.45 | — (sub-feature, not modelled) |
| **Label mesa (X −15.93..8.17, Z ±6.72)** | **+7.50** | **+2.60** | +2.60 ✓ |

- Mesa footprint 24.11×13.44 (shaft-relative X +9.57..+33.67, Z ±6.72) ✓; strips 27.93×4.42 (shaft-relative X +6.23..+34.16, Z ±6.96..±11.38) ✓. Both match `sts_boss_mesa_*` / `sts_boss_strip_*` in `panda-dimensions.scad` exactly.
- The builder's §7 note is resolved: its extraction picked up the +7.35 16×11 sub-rectangle; the true mesa top at +7.50 is 24.11×13.44, confirmed here. The redesign correctly uses the larger (conservative) footprints.
- Bottom case (solid #20820): lowest face Y −28.20, 2.84×5.50 small protrusion ✓; large bottom face Y −25.60 ✓. Total depth 7.50 − (−28.20) = **35.70** ✓. Bottom boss 1.50→1.10 ✓ (modelled as a full-length cube at Z −33.10..−32 — conservative vs the real small protrusion, and the inboard plate clears it by 1.90, see §4).
- Mesh probes of my own `sts3215_body()` export (924 tris, 37,008.5 mm³ — matches the log's "body alone"; full assembly 2,296 tris, **38,358.8 mm³**, bbox Z −37.20..+6.30, exactly the log's claim):
  - Mesa centre (21.62, 0): Z −33.10..+2.60 ✓; mesa far corner (33, 6): −32.00..+2.60 ✓.
  - Strip centres (20.20, ±9.17): Z −33.10..+1.50 ✓; strip near-edge (7, 9.17) and mesa-near (10, 6) read −33.10..−0.10 — inside the D25.6 ring cut (r 11.5–11.7 < 12.8), expected, see §7 note 3.
  - Spline (0.5/1/2, 0): Z −37.20..+3.40 ✓ — spline stub intact to +3.40, back shaft to −37.20.
  - Main face (−8, 11): Z −29.00..0.00 ✓ (output-end step on the bottom face).
  - Ring clearance extended to +2.7 (source Z −0.1..+2.7) ✓.

## 3. Plates — pocket + window — PASS

All probes are my own, on the packaged STLs (which match my re-exports exactly).

### 3.1 Thigh outboard plate (`thigh_plate.stl`, 372 tris, 4,007.2 mm³)
- Hip window centre (0, −21.62): no material — through ✓. Hip strip pockets (±9.17, −20.20): material Y +0.10..+1.50 — 1.6-deep pocket, floor at +0.10 ✓.
- Knee window centre (0, −57.03): through ✓. Knee pockets (±9.17, −58.45): Y +0.10..+1.50 ✓.
- Full thickness outside pockets (13, −20.20), (13, −57.03), (0, −36), (0, −42), (0, −8): Y −1.50..+1.50 ✓.
- Edge checks (mine): pocket reaches the plate bottom (9.17, −63.0) → Y +0.10..+1.50 ✓; pocket at the mesa far edge (9.17, −45.5) ✓; window covers the mesa to its far edge (0, −45.0) through, and just past it (0, −44.3) full thickness ✓ (window far edge −44.475, mesa far edge −44.98 — 0.5 clearance); window width (7.0, −21.62) through, just outside it (7.5, −21.62) pocket ✓ (window half-width 7.22); window reaches the plate bottom (0, −63.0) through ✓.
- Bbox X ±15, Y ±1.5, Z −63.15..15.00 ✓ (top restored after the §3 bug fix — Z max 15.00, not 13.13).
- `thigh_plate_in.stl` (256 tris, 6,630.9 mm³) is PLAIN: full thickness at all window/pocket locations, off-centre probes clean ✓. It is vertex-identical (symdiff 0) to the fix-pass `thigh_plate.stl` — the inboard plate IS the plain fix-pass plate ✓.

### 3.2 Shin outboard plate (`shin_plate_out.stl`, 780 tris, 7,075.6 mm³)
- Knee window centre (0, +12): through ✓ (clipped by the rounded top; Z max 13.13, the remaining circle at X ±7.22 reaches 13.15 by geometry, 0.02 faceting — the window legitimately cuts the top).
- Knee strip pockets (±9.17, +10): Y +0.10..+1.50 ✓. Knee pilot (0, +7): Y −1.50..−0.50 — the 2.0-deep blind pilot is INTACT (1.0 mm of material remains) ✓.
- Window-to-pilot wall: (0, +8.7), (0, +8.8), (0, +8.9), (0, +9.0) all full thickness Y −1.50..+1.50 — the **0.67 mm wall** between the pilot edge (8.4) and the window edge (9.07) is present ✓.
- Ankle window centre (0, −57.03): through ✓. Ankle pockets (±9.17, −58.45): Y +0.10..+1.50 ✓.
- Pilots (0, −7), (±7, 0): exact-centre probes return the degenerate ray-caster pattern (also seen by the builder); diagonal off-centre probes (7.3, 0.3), (6.7, −0.3), (−7.3, 0.3), (−6.7, −0.3), (0.5, ±7) all give clean Y −1.50..−0.50 — all pilots INTACT ✓.
- Edge checks (mine): (7.0, +12) window through, (7.5, +12) pocket, (7.5, +10) pocket, (0, +9.5) window through — window/pocket boundaries exactly as designed ✓.
- `shin_plate_in.stl` (500 tris, 8,973.3 mm³) is PLAIN: full thickness at all window/pocket/pilot locations ✓.

### 3.3 Roll cheek (`roll_to_pitch.stl`, 796 tris, 21,227.2 mm³; mirrored `_r` identical)
- Window centre (0, −10.5): through ✓. Strip pockets (±9.17, −8.86): X 1.65..3.05 — 1.6-deep pocket from the inner face (0.05), floor at 1.65 ✓.
- Pilot (0, −7): X 0.05..0.55 — the 2.5-deep blind pilot is INTACT (0.5 mm remains) ✓ (off-centre probes (0.5, −7), (−0.5, −7) confirm).
- Full thickness (0, +10): X 0.05..3.05 ✓. Wall (0, −8.7): full thickness — the 0.67 mm wall is present ✓.
- Edge checks (mine): (0, −9.5) and (0, −11.5) window through (window reaches the cheek bottom −12) ✓; (7.5, −8.86) and (7.5, −10.5) pocket (outside the window half-width 7.22, inside the strip pockets) ✓; (0, −12.5) no material (below the cheek) ✓.
- Bbox X −48..3.05, Y −12..85.15, Z −13..20 ✓.

### 3.4 STL count and identity
- 17 STLs in `stl/` ✓ (16 + the new `thigh_plate_in.stl`). `thigh_plate.stl` is the OUTBOARD (pocketed) plate; `thigh_plate_in.stl` is the INBOARD (plain) plate ✓.

## 4. Clearances — re-measured, adjudicated for FDM

| Clearance | Nominal | Measured | Verdict |
|---|---|---|---|
| Strips (+1.50) vs pocket floor (+1.60) | 0.10 mm | Pocket floor at plate-local +0.10 (probes §3.1–3.3) → **0.10** ✓ | Marginal but sufficient — see reasoning below |
| Mesa top (+2.60) vs plate outer face (+3.0) | 0.40 below | Window is a through-cut; mesa sits inside it, 0.40 below the outer face ✓ | Sufficient |
| Spline engagement (tip +3.4 − outer face +3.0) | 0.40 mm | Unchanged — plates did not move ✓ | Pre-existing, sufficient (see below) |
| Blind pilots intact (shin 2.0 deep, roll 2.5 deep) | ≥0.5 mm web | Shin 1.0 mm remains, roll 0.5 mm remains ✓ | Sufficient |
| Window-to-pilot wall (pilot edge 8.4 → window edge 9.07) | 0.67 mm | Present at full thickness (probes §3.2–3.3) ✓ | Sufficient |

**0.10 mm pocket-floor clearance — tolerance reasoning.** 0.10 mm is half a 0.2 mm layer, so it is tight for FDM. It is sufficient because the failure mode is benign: the strips are injection-moulded (±0.05 mm) and the pocket floor is a horizontal printed face (±0.05–0.10 mm). If the clearance closes to zero, the plate still seats — the contact is inside the pocket and cannot push the plate outboard unless the floor lands *below* the strip tops (pocket >0.10 mm shallow), which would cost at most ~0.10 mm of spline engagement (0.40 → 0.30 mm) with the horn still bolted via 4× M3. There is no print failure and no assembly failure in any plausible tolerance stack. Deepening the pockets to 1.8 mm (0.30 clearance, 1.2 mm web) would be a free robustness improvement — no pilot sits under the strip recesses (§4.1), so it is safe — but it is a recommendation, not a requirement. Not a blocker.

**0.40 mm spline engagement — pre-existing.** Unchanged from the fix pass (plates did not move). Thin (2 layers) but the 4× M3 screws carry the joint torque in shear at r=7 and the spline only locates the horn concentrically (design note already in the source). Not a redesign regression. Not a blocker.

**0.67 mm window-to-pilot wall.** ~1.7 nozzle widths (0.4 mm nozzle); printable, and non-load-bearing (it only keeps the blind pilot from breaking into the window). Verified present at full thickness in the mesh. Not a blocker.

## 5. Deviation adjudication

### 5.1 DEVIATION 1 — two strip recesses instead of a solid 28×23 pocket: ACCEPTED
- The builder's claim is correct: a solid 1.6-deep pocket over the full proud region would break the blind horn pilots. The shin knee pilot at plate (0, +7) and the roll pilot at cheek (0, −7) both fall inside the solid-rectangle footprint (plate X ±11.38, Z +6.23..+34.16 / cheek Z −34.16..−6.23). Pocket 1.6 + pilot 2.0/2.5 = 3.6/4.1 mm in a 3.0 mm plate — it breaks through. Verified geometrically from the source coordinates.
- The two-recess form leaves nothing proud uncovered: the only +1.50 features are the strips, fully covered by the recesses (28.93 long × 5.42 wide, 0.5 clearance all round — verified against the STEP footprints in §2); the mesa is cleared by the through-window (25.11×14.44, 0.5 clearance); the 0.24 mm sliver of main face between the mesa edge (6.72) and the strip inner edge (6.96) is at Z 0 and needs no pocket. The pilots sit in the low centre at full thickness (verified intact, §3.2–3.3).
- No full-rectangle pocket with a pilot island is needed: the recesses already are that, with the island being the whole low centre.

### 5.2 DEVIATION 2 — sandwich gap and centre UNCHANGED (35 / −17.5): ACCEPTED
- The builder's stop-condition reasoning is correct. Growing the gap to ≥35.70 centred on the true body span (−33.10..+2.60, centre −15.25) puts the outboard inner face at +3.10 (with ~1 mm total clearance) and spline engagement at 3.4 − 3.10 − 3.0 = **−2.70 mm** — the spline would not reach the horn at all. Growing without re-centring makes the mis-centring worse. Moving only the inboard plate inboard does not fix the outboard foul. So a plate move is not an alternative to the pocket/window; the pocket/window are the fix.
- The body fits without moving the plates: outboard, the mesa (+2.60) goes through the window and the strips (+1.50) into the 1.6 pockets (verified §3); inboard, the bottom boss (−33.10) clears the inboard plate (−35) by **1.90** (verified from the servo-body probes, §2). The small bottom protrusion is at the same −33.10 (full-cube model is conservative), so it also clears by 1.90.
- The 2.25 mm mis-centring (body centre −15.25 vs gap centre −17.5) is a location matter, not a foul: the body is located by the two shaft pivots (output shaft in the outboard 6 mm hole, back shaft in the inboard 6 mm hole), not by gap fill. The 1.90 inboard gap means the inboard plate does not bear on the bottom boss, but the outboard plate bears on the main face and the shafts constrain the body. No foul, no location failure.

## 6. Small fixes — PASS

- **`skeleton-front.png` is a true front view.** Different md5 from `skeleton-angle.png` (958c5c89… vs fc6120d8…). Viewed: symmetric, front-on, head at top, trunk centre, legs mirrored left/right, both eye-lens outlines visible on the head front face. Not a duplicate ✓.
- **Pi port comment X −12 → −9.9** in `trunk-mount-plate.scad` ✓ (the 9.1 mm clearance is unchanged and correct).
- **README trunk-top clearance 0.93 → 1.07 mm** ✓; **ankle∩foot overlap ~7,335 → ~7,307 mm³** ✓ — re-measured here (see §7).
- **Ankle∩foot overlap re-measured: 3,653.5 mm³ per foot, ≈7,307 both feet** (own OpenSCAD `intersection()` harness, left leg, home pose; bbox X −51.66..−31.66, Y 85.70..113.65, Z 31.24..39.00 — identical bbox and volume to the fold-in verification's 3,653.5). The bottom-boss change (1.50→1.10) did not move the figure. README's "~7,307" is correct ✓.

## 7. No regressions

- **All 17 packaged STLs mesh-identical to my independent re-exports** (symdiff 0, dvol 0.00) — the packaged set is a faithful export of the current sources.
- **Five fold-in items unchanged:** mid shelf 31,674.2 mm³, upper shelf 31,802.3 mm³, head plate 46,974.2 mm³ (1,100 tris), lower shelf 36,346.6 mm³ — all exactly the fold-in values; `panda-dimensions.scad` still carries the verified CR3520 (42×24, holes 38×18 D1.0), IP2326 (31.2×18.1×1.0, holes 28.5×15 D1.0), INA226 (21.5×25, holes 18.5 D2.0), K230 (88×55, holes 78×49 D3.0) and STS3215 rects (top 20.70×20.50, bottom 24.45×20.50, 8.30 from axis).
- **Unchanged parts vs the fix-pass zip:** `cross_spacer`, `cross_spacer_thigh`, `shin_plate_in`, `trunk-lower-shelf` are vertex-identical (symdiff 0). `head-mount-plate` differs only by the K230 standoff move (symdiff 512, exactly the fold-in log's figure). `thigh_plate_in` is vertex-identical to the fix-pass `thigh_plate` (the plain plate).
- **Skeleton:** home bbox Z 0.00..428.77 (feet flat, turret top 428.77 — unchanged); zero bbox Z −3.07..461.27 (unchanged). Volume 4,020,409.0 (home) / 4,020,418.4 (zero), +2,282 vs the fold-in — the net of the servo-model growth minus the pocket/window removal, consistent with the verified source changes (not independently decomposed; the packaged STL matches my re-export exactly, so the figure is whatever the verified sources produce).
- **MG90S ear lugs still DO NOT PRINT and untouched** ("DO NOT PRINT the lugs" still in `head-mount-plate.scad` and the README; `mg90_hole_spacing` 27.5 and `mg90_hole_d` 2.2 still flagged GUESS). No Phase C/D work (no new files; only the redesign log and this report added).
- **Probe harnesses deleted:** my `v2_servo_body.scad`, `v2_servo_full.scad`, `v2_overlap.scad` were removed from the CAD directory after use. Scratch scripts live in `/tmp` (`v2_step_topo.py`, `v2_stl.py`, `v2_probe.py`, `v2_export.sh`).

## 8. Minor notes (not blocking)

1. **Pocket floor clearance 0.10 mm is tight** (§4). Recommend deepening the strip pockets to 1.8 mm (0.30 clearance, 1.2 mm web — no pilot conflict) as an optional robustness improvement. Not required for printing.
2. **Servo-model ring cut vs physical boss.** Probes at (10, 6) and (7, 9.17) read −33.10..−0.10: the D25.6 ring clearance cuts mesa/strip material where the ring overlaps them, although the physical mesa/strip exists there at +2.60/+1.50 (the STEP mesa is a full rectangle). This is a model-accuracy quirk, not a bracket problem — the window/pockets are sized for the FULL footprints, so the physical boss is cleared. It makes the skeleton's collision check slightly optimistic in that small overlap region. Consider noting it in `sts3215.scad`; do not change the bracket for it.
3. **0.40 mm spline engagement is pre-existing and thin** (§4). Already flagged as a fit risk in the design notes (counterbore the plate outer face if the spline slips). Not a redesign issue.
4. **0.67 mm window-to-pilot wall** (§4) is thin but printable and non-load-bearing.
5. The `skeleton-front.png` render is a true front view, but the eye lenses render faint (ghosted, 0.5 alpha) — cosmetic only.

# Verification report — panda CAD fold-in (2026-12-05)

**Verdict: FAIL — not ready to print.**

Date: 2026-12-05 (evening). Verifier: independent second check, verify-only, no CAD files edited.
Scope: the fold-in of the five closed bench measurements (2026-12-05) into the Phase A fixed CAD, against the verified fix-pass baseline (`verification-report-3.md`, 2026-12-03).

**Bottom line:** all five fold-in items verified correctly — the CR3520 bosses, IP2326 dims, INA226, K230 and STS3215 numbers are right in the meshes and the sources. The failure is the bracket conflict the builder reported, now confirmed **worse than stated**: the leg plates and the roll cheek foul the physical servo's label boss by up to **2.60 mm**, not 1.5 mm, because the CAD's +1.50 boss understates the true boss height from Feetech's own STEP. None of the builder's three suggested fixes (pocket / thinner plates / counterbore) works at the true boss height in a 3 mm plate while preserving spline engagement. The redesign scope is in §6.

Nothing in this report authorises printing. The ear lugs remain DO NOT PRINT (MG90S unmeasured).

---

## 1. Method (independent re-measurement, not the builder's numbers)

- Re-exported every STL from the current `.scad` sources with the OpenSCAD AppImage (`QT_QPA_PLATFORM=offscreen`) and compared all 16 packaged STLs mesh-for-mesh (triangle counts, volumes, bounding boxes). All 16 are mesh-identical to my own re-exports (dvol 0.00, dbbox 0.0000), so the packaged STLs are a faithful export of the current sources.
- Compared every STL against the fix-pass zip (extracted to `/tmp/vfold/zip3/`) by vertex set. Only the five claimed files changed: `head-mount-plate`, `trunk-mid-shelf`, `trunk-upper-shelf`, `skeleton-home`, `skeleton-zero`. All 10 bracket/spacer parts + the trunk-lower-shelf are vertex-identical (symdiff 0).
- Located every standoff in the meshes by Z-slice ring finding (inner/outer radii at the standoff heights), and recomputed every clearance from the verified centres.
- Parsed Feetech's vendor STEP (`sts3215-vendor-step-20200328.stp`, 80,367 entities) independently with a streaming parser and measured the top case, middle case, bottom case, mounting holes, case-screw holes, boss topography and case stack from the file itself — not from the builder's log or any doc.
- Probed the servo model with OpenSCAD `intersection()` harnesses placed **in the CAD directory** (OpenSCAD `include` resolves relative to the including file, not the working directory; harnesses in /tmp silently failed with "Can't open include file"). OpenSCAD exit 1 on an empty export is the signal a probe is void (a successful cut). Probe harnesses (`verify-*.scad`) are scratch and were deleted after verification.
- Read the measurement sheet, the fold-in log, the fix-pass verification report and the README in full.

---

## 2. The five fold-in items — all PASS

### 2.1 CR3520 buck bosses — PASS
- Board 42×24, holes 18×38 centre-to-centre, diameter 1.0 — confirmed in `panda-dimensions.scad` (`cr3520_x=42`, `cr3520_y=24`, `cr3520_hole_rect=[38,18]`, `cr3520_hole_d=1.0`, `cr3520_hole_xy=[[2,3],[40,3],[2,21],[40,21]]` → 40−2=38, 21−3=18 ✓).
- Buck #2 (mid shelf, rotated 90°, lower-left (−43,12)): standoffs verified in the mesh at (−40,14), (−40,52), (−22,14), (−22,52), inner radius 0.49 (D1.0) ✓.
- Buck #1 (upper shelf, unrotated, lower-left (−42,−52)): standoffs at (−40,−49), (−2,−49), (−40,−31), (−2,−31), inner radius 0.49 ✓.
- Clearance to the shelf corner holes (needs 4.7 mm for D6 standoff + D3.4 hole): buck #2 to corner hole (−45,50) = √29 = **5.39 mm** ✓; buck #1 to corner hole (−45,−50) = √26 = **5.10 mm** ✓. Both match the builder's claims.
- Other clearances recomputed from the verified centres: INA226 to corner hole 10.82 mm, to Flex standoff 10.5 mm; buck #1 to Flex standoff 9.06 mm; buck #2 to Pi port edge 9.1 mm. All clear.
- No standoffs at the old placeholder positions. ✓

### 2.2 IP2326 charger — PASS (dims-only, correct)
- 31.2×18.1×1.0, holes 15×28.5 diameter 1.0, USB-C overhang to 32 — confirmed in `panda-dimensions.scad` (`ip2326_x=31.2`, `ip2326_y=18.1`, thickness 1.0, `len_usb=32`, `hole_d=1.0`, rect 28.5×15, `hole_xy=[[1.35,1.55],[29.85,1.55],[1.35,16.55],[29.85,16.55]]` → 29.85−1.35=28.5, 16.55−1.55=15 ✓, insets 1.35/1.55 ✓). Matches the measurement sheet.
- Dims-only is correct: the lower shelf mesh is vertex-identical to the fix-pass set (no bosses drawn anywhere), and the source comment records the rear-wall mount as Phase C. ✓

### 2.3 INA226 — PASS
- Board 21.5×25, mounting holes 18.5 apart, diameter 2.0 — confirmed in `panda-dimensions.scad` (`ina226_x=21.5`, `ina226_y=25`, `hole_xy=[[10.75,3.25],[10.75,21.75]]` → 21.75−3.25=18.5 ✓, 3.25 from each short end ✓, centreline x=10.75=21.5/2 ✓).
- Standoffs verified in the mesh at (−34.25,30.25) and (−34.25,48.75), inner radius 0.98 (D2.0) ✓.
- **The 2 LARGE gold holes are NOT used as screw holes anywhere.** Only 2 INA226 standoffs exist in the mesh; no D3.25-sized holes anywhere in any shelf. The source carries the live-terminal warning ("the 2 LARGE gold holes beside V+ and V− are the CURRENT TERMINALS — live, part of the shunt path. NEVER put a metal screw through them"). ✓

### 2.4 K230 — PASS
- Holes diameter 3.0, spacing 78×49, outline 88×55 — confirmed in `panda-dimensions.scad` (`k230_x=88`, `k230_y=55`, `k230_hole_rect=[78,49]`, `k230_hole_d=3.0`). Matches the measurement sheet.
- Standoffs verified in the mesh at X 29.5/107.5, Y 17.5/66.5 — moved 1.5 mm inward from 31/109 as claimed (78×49 spacing ✓).
- Nothing else changed: head-mount-plate is 1100 tris, 46,974.2 mm³, bbox 140×108×11.6 — identical to the fix-pass set; the vertex comparison shows only the standoff positions moved (same vertex count, symdiff 512). ✓

### 2.5 STS3215 — PASS (rects, holes, spline, and both claimed fixes)
All numbers below were re-derived from the vendor STEP itself, not taken from the builder:
- **Top mounting rect 20.70×20.50** ✓ (D1.6 pilots at (−17.20,±10.25) and (+3.50,±10.25) → 3.50−(−17.20)=20.70, 10.25−(−10.25)=20.50).
- **Bottom mounting rect 24.45×20.50** ✓ (pilots at (−17.20,±10.25) and (+7.25,±10.25) → 7.25−(−17.20)=24.45).
- **Shaft centre (−25.50, 0.00)**, confirmed by the r=12.80 boss cylinders and the r=9.10/6.25/5.00 cylinders. **Shaft to nearest hole pair = 8.30 mm** on both faces (−17.20−(−25.50)=8.30 ✓).
- **Mounting holes are the D1.6 M2 self-tapping pilots** ✓ (STEP r=0.80). The bracket API (`sts_top_holes` / `sts_bot_holes`) uses only these positions.
- **The D2.0 holes at the case ends are case-screw clearances, NOT bracket holes** ✓ (STEP r=1.00 at (−32.60,±9.35) and (+7.25,±10.00)). `leg-brackets.scad` cuts NO M2 body-bolt holes. ✓
- **Label boss in the model: +1.50 proud with a D25.6 ring clearance; spline intact Z 0..3.4** ✓ (mesh probes: annulus void at Z 0..1.5, spline probe vol 8.0 at Z 0.7–2.7, tip vol 1.6 at Z 3.0–3.4, body bbox Z max 3.40; full servo vol 38,105.2, bbox Z −37.60..6.30 — exactly the log's claim).
- **Both builder-claimed fixes confirmed in the current files:**
  - The dropped `//` comment markers: present on the K230 header continuation lines in `head-mount-plate.scad`; the file parses and exports cleanly (my re-export matched the packaged STL exactly). ✓
  - The solid D25.6 cylinder that cut the spline is genuinely fixed to a **ring**: the annulus probe is void at Z 0..1.5 and the spline is intact (see probe results above). ✓
- **BUT — the model's +1.50 boss understates the true boss (see §4).** The rects/holes/spline are right; the boss height is not.

---

## 3. Boss height resolution — the STEP settles it: +2.60, not +1.50

Measured from the vendor STEP top-case solid (top-case frame: X = case length 45.23, Z = width 24.73, Y = height; hole axes = ±Y):

| Feature | Level (Y) | Height above main face |
|---|---|---|
| Main top face (spline area, large face X −35.17..−14.70, Z ±11.92) | +4.90 | 0 (reference) |
| Side strips (X −19.27..8.66, Z ±6.96..±11.38) | +6.40 | **+1.50** |
| Smaller rectangle inside the mesa (16×11) | +7.35 | +2.45 |
| **Label mesa — highest central rectangle (24.11×13.44, X −15.93..8.17, Z ±6.72)** | **+7.50** | **+2.60** |

- The drawing's 1.5 mm matches the **side strips**, not the label mesa. The label mesa — the branding-sticker plateau, the part the builder called "the label boss" — stands **+2.60** above the main/spline face.
- The shaft (−25.50, 0) sits in the LOW main-face region, 9.57 mm from the mesa's near edge (mesa at shaft-relative X +9.57..+33.67, Z ±6.72). The spline area is NOT under the mesa.
- The drawing's total depth 35 is 0.70 short of the STEP's 35.70. Case stack (all three parts share one Y frame): top −2.20..+7.50 (9.70), middle −15.10..−1.20 (13.90), bottom −28.20..−14.10 (14.10); **total depth 35.70 mm, not 35.0**. The body is exactly 32.00 between the side-strip level (+6.40) and the large bottom face (−25.60).
- **Conclusion: the CAD's +1.50 understates the highest point by 1.10 mm. The redesign must be dimensioned for +2.60.** A single caliper measurement on the physical unit (step from the spline-area face up to the label plateau) is cheap confirmation, not a blocker for redesigning on +2.60 — the STEP is Feetech's own model and the mesa is unambiguous in it.

---

## 4. Adjudication — the label-boss / bracket conflict is REAL and worse than stated

### 4.1 Is the conflict real? Yes.
- The leg plates and the `roll_to_pitch` cheek sit on the Z=0 plane (the servo main-face plane through the joint axis). The label mesa stands **+2.60** above that plane and the side strips **+1.50**.
- The plate footprint fully covers the boss: the mesa (shaft-relative X +9.57..+33.67, Z ±6.72) lies within the 30-wide plate spanning the full servo length, at every joint (hip, knee, ankle, roll). The outboard plate fouls the boss by up to **2.60 mm** (mesa) / 1.50 mm (strips). The builder's "1.5 mm foul" understates the worst case by 1.10 mm.
- The sandwich is also mis-centred by 1.5 mm relative to the true body span (gap Y −35..0 vs body −33.5..+1.5 in the model): the inboard plate has a 1.5 mm gap to the bottom boss while the outboard plate fouls.
- The total depth shortfall compounds it: the model's gap is 35 mm but the true body is 35.70 mm (see §3), a 0.70 mm shortfall. And the small bottom protrusion (lowest face −28.20, 2.84×5.5 near the shaft, corners at r=3.87 from the shaft — beyond the 6 mm shaft hole) would foul the inboard plate by 0.70 mm at the corners if the plates are re-centred.

### 4.2 Is the spline-engagement math right? Yes, and worse at the true boss height.
- Spline tip is 3.40 above the main face (drawing + model + mesh probes all agree; no source disputes 3.40). Plate thickness 3.00. Current engagement (plate on the main face) = 3.4 − 3.0 = **0.40 mm**.
- Builder's −1.1 mm is correct **for a 1.5 boss**: 3.4 − 1.5 − 3 = −1.1.
- With the **true +2.60 mesa**: 3.4 − 2.6 − 3 = **−2.2 mm** if the plates are moved outboard to bear on the mesa top. The spline would be 2.2 mm short of the horn.

### 4.3 Which fix works? Evaluated at the TRUE +2.60 boss height.
The key geometric fact the builder's three suggestions miss: the mesa is **not over the shaft** — it is 9.57 mm from the shaft centre (shaft-relative X +9.57..+33.67), while the horn (D19.95) and the M3 screws (Ø14 PCD) are around the shaft. So the boss clearance and the horn/spline interface are in **separate regions** and can be handled separately.

| Fix | Verdict at +2.60 | Why |
|---|---|---|
| **Pocket the inner faces** (2.7 mm deep over the mesa, in the 3 mm plate) | **NOT viable** | Leaves a 0.3–0.4 mm web — too thin to print reliably or to hold clamping load. (At the wrong +1.5 it would have left 1.5 mm and been marginal-but-viable; at +2.60 it is dead.) |
| **Thinner plates** (1.5 mm, shifted outboard 1.5 mm) | **NOT viable** | Preserving any spline engagement needs a plate ≤0.8 mm thick (3.4−2.6=0.8), ≤0.4 mm for the current 0.4 mm engagement. Not a structural plate. (At +1.5 a 1.5 mm plate gave 0.4 engagement but with 8× stiffness loss; at +2.60 it is dead.) |
| **Counterbore the outer face for the horn** | **NOT viable** | Needs a 2.2–2.6 mm counterbore in a 3 mm plate, leaving a 0.4–0.8 mm web; and it cascades at the hip joint (horn is on the spine there, not the plate) and the blind M3 pilots would punch through the thin web. |
| **Recommended: pocket + through-window** (see §4.4) | **Viable** | Clears the boss without a thin web, preserves the 3 mm plates, the stack-up and the 0.4 mm spline engagement. |

### 4.4 Recommended fix (not implemented — for the builder)
A **local recess + through-window** in each plate/cheek, dimensioned for the true boss:
- **Pocket (recess) 1.6 mm deep** on the inner face over the full proud region — shaft-relative X +6.23..+34.16 × Z ±11.38 (28×23, the side strips + mesa footprint, plus clearance) — to clear the **+1.50 side strips**. Leaves a 1.4 mm web over the strips: viable.
- **Through-window** over the label mesa only — 24.11×13.44 (shaft-relative X +9.57..+33.67, Z ±6.72, plus ~0.5 mm clearance) — to clear the **+2.60 mesa**. A through-cut has no web at all, so the 2.60 height is no problem. The mesa top (+2.60) sits 0.40 below the plate's outer face (+3.0), so nothing pokes through.
- The horn/spline interface is untouched: the horn still bears on the plate's outer face at the shaft (Z=+3.0), engagement stays **0.40 mm**.
- Detailing note: keep the window's shaft-side clearance small (≤0.5 mm) and verify the M3 blind pilots (Ø14 PCD, r=7.0; pilot edge to X=8.4) do not break into the window — the gap between the nearest pilot edge and the window edge is under 1 mm, so check it in the CAD.
- Alternative if the window is judged too weakening: thicker plates (5 mm) with a full pocket (leaves a 2.3 mm web) + a counterbore for the horn — but that changes the sandwich and needs a full re-check of the horn/spine/spacer stack. Not preferred.

### 4.5 Scope of the redesign
- **Pockets/windows in:** thigh plates (hip boss + knee boss), shin plates (ankle boss), `roll_to_pitch` cheek (roll boss). No plate/horn/spine moves; spline engagement stays 0.40 mm.
- **Sandwich gap:** 35 → **≥35.70 + clearance** (the true body depth), re-centred on the true body span (−33.10..+2.60 relative to the main face).
- **Bottom protrusion:** clear the small bottom protrusion (2.84×5.5 near the shaft, lowest −28.20) on the inboard plate — it fouls by 0.70 mm at the corners if the plates are re-centred.
- **Boss height settled first:** dimension everything for **+2.60** (STEP), with a caliper check on the physical unit as confirmation.
- Re-verify after the redesign (independent check again — the bracket is the load path, do not print on the builder's word alone).

---

## 5. D1.0 holes — printable with post-processing, not a blocker

- The D1.0 holes are the 8 CR3520 standoff holes (4 per buck × 2 bucks). They are **blind holes, 7 mm deep, open at the top only** (hole cylinder Z 2.5..9.5 in `board_standoffs`; solid plate below Z=2.5). The IP2326's D1.0 holes are in the PCB, not printed — not a print concern.
- A 1.0 mm hole is at the FDM print limit with a 0.4 mm nozzle: it will typically print undersize (0.7–0.9 mm) and a 7 mm-deep blind hole is harder to keep clear than a through-hole. That is **not a print-blocker** because: (a) a 1.0 mm drill bit in a pin vise reaches 7 mm easily — ream from the top after printing (the builder's note, already in the README, `panda-dimensions.scad` and the source comments, is the right mitigation); (b) the screws are M1-class self-tappers, which can cut into an undersize as-printed pilot (0.7–0.8 mm is a suitable pilot for M1); (c) the D6 boss has 2.5 mm of wall around the hole, so there is no strength concern.
- No CAD change needed. Keep the holes modelled at 1.0 mm (the true size) and drill/ream after printing if the printer cannot hold 1.0 mm.

---

## 6. Blocking issues (priority order, with the exact fix)

1. **Bracket fouls the label boss by up to 2.60 mm.** The leg plates and roll cheek as drawn sit on the Z=0 plane and WILL foul the physical servo's label mesa (+2.60) and side strips (+1.50). **Fix:** add a 1.6 mm-deep pocket over the full proud region (28×23) plus a through-window over the label mesa (24.11×13.44) in the thigh plates (hip + knee), shin plates (ankle) and roll cheek (roll), per §4.4. Do not print the plates/roll cheek as a final assembly until this is done and re-verified.
2. **Boss height understated in the CAD (1.50 vs the true 2.60).** The model's label boss is +1.50; the STEP shows the label mesa at +2.60. **Fix:** dimension the pocket/window (issue 1) for **+2.60**, and correct the model's boss height / the `sts3215.scad` label-boss comment. Confirm with one caliper measurement on the physical unit (step from the spline-area face up to the label plateau).
3. **Sandwich gap 0.70 mm too small (35 vs the true 35.70) + bottom protrusion.** The model's total depth is 35; the STEP's is 35.70. **Fix:** grow the gap to ≥35.70 + clearance, re-centred on the true body span (−33.10..+2.60 relative to the main face), and clear the small bottom protrusion (2.84×5.5, lowest −28.20) on the inboard plate. Do this as part of the issue-1 redesign.

---

## 7. Regressions vs verification-report-3 and other notes

- **Ankle∩foot overlap re-measured: 3,653.5 mm³ per foot, ≈7,307 both feet** (rebuilt CGAL script, left leg, home pose; bbox X −51.66..−31.66, Y 85.70..113.65, Z 31.24..39.00 — bbox matches round-3 exactly). Round-3 said 7,335.2; the 0.38% DECREASE is explained by the D25.6 ring's 0.1 mm overcut into the body top. No regression. The README's D4 "~7,335 mm³" is now 0.4% stale — trivial (the "~" covers it), but update the number.
- **skeleton-front.png is a duplicate of skeleton-angle.png** (byte-identical, md5 366e903666aee7758bbf7fa32cb14a9c) — the front camera was never recorded, as the builder admitted. Re-render with an explicit front camera.
- **README "0.93 mm" trunk-top clearance is pre-existing stale** (it is in the fix-pass zip's README too). Round-3 corrected it to **1.07 mm** in fix-notes-b2 and the fix-log but not the README. I derived 1.07 independently (top plate top at trunk Z 19.93, trunk top at +21). Not a fold-in regression; update the README to 1.07.
- **0.05 mm tangent touch is real but harmless.** Buck #2 standoff (−40,14) disc edge reaches Y=11.0; the amp board top edge is at Y=11.05 — a 0.05 mm planar gap at Z=9, not an overlap. Separate parts, no relative motion. Within FDM tolerance it may lightly rub on assembly — file the standoff edge if it does. No CAD change needed.
- **Minor doc error in the source:** `trunk-mount-plate.scad` says "Clearance to the Pi's far-right port edge (X=-12) is 9.1 mm" — the actual port edge is at **X=−9.9** (per the same file's header comment); the 9.1 mm clearance itself is correct. Fix the label.
- **Bottom case-screw size unresolved** (drawing PA3.0×5 vs STEP M2) — pre-existing, does not affect the bracket. Leave as is (per the user's direction to trust the drawing).
- The model's total depth "35" in the README/dimensions is the drawing value; the STEP says 35.70 (covered by blocking issue 3).
- Skeleton-home: 20,304 tris, vol 4,018,127.0, bbox Z 0.00..428.77 (feet flat, turret top 428.77). Skeleton-zero: 20,312 tris, vol 4,018,136.3, bbox Z −3.07..461.27. Both match the fix-pass values. No regression.

---

## 8. What verified correctly (for the record)

CR3520 bosses (both shelves, positions + clearances), IP2326 dims-only, INA226 (positions + the large gold holes not used), K230 (holes, spacing, standoff move, nothing else changed), STS3215 rects/holes/shaft/spline, and both builder-claimed fixes (the `//` comment markers; the solid D25.6 cylinder now a ring with the spline intact). The five fold-in items are sound. The failure is confined to the bracket conflict in §4 and the gap in §6 issue 3 — both pre-existing geometry the fold-in exposed, not errors the fold-in introduced.
